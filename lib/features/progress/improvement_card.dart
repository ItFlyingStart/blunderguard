import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/artwork.dart';
import '../../app/async_view.dart';
import '../../app/providers.dart';
import '../../app/router.dart';
import '../../app/theme.dart';
import '../../domain/trend.dart';
import '../../l10n/app_localizations.dart';

(IconData, Color) _look(Direction? direction) => switch (direction) {
  Direction.better => (Icons.trending_up, AppColors.emerald),
  Direction.same => (Icons.trending_flat, AppColors.sky),
  Direction.worse => (Icons.trending_down, AppColors.flame),
  null => (Icons.hourglass_empty, AppColors.sky),
};

extension on Trend {
  String number(AppLocalizations l10n, double value) => switch (measure) {
    Measure.puzzles => '${value.round()}',
    Measure.games => l10n.oneDecimal(value),
    Measure.memory => l10n.percent(value.round()),
  };

  bool get changed =>
      direction == Direction.better || direction == Direction.worse;

  String status(AppLocalizations l10n) => direction == null
      ? l10n.trendMissing(measure.name, missing)
      : l10n.trendDirection(direction!.name);

  String change(AppLocalizations l10n) => l10n.trendChange(
    number(l10n, points.first.value),
    number(l10n, points.last.value),
  );
}

/// The answer in short, for the home screen. Hidden until there is one, or
/// until the player has something to look forward to.
class ImprovementSummary extends ConsumerWidget {
  const ImprovementSummary({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final trends = ref.watch(trendsProvider).value ?? const [];
    final verdict = Verdict.of(trends);
    final started = (ref.watch(summaryProvider).value?.attempts ?? 0) > 0;
    if (trends.isEmpty || verdict == Verdict.early && !started) {
      return const SizedBox.shrink();
    }
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: CoachCard(
        title: l10n.improvementTitle,
        children: [
          Text(l10n.improvementVerdict(verdict.name)),
          for (final trend in trends)
            if (_look(trend.direction) case (final icon, final color))
              IconLine(
                icon,
                '${l10n.trendName(trend.measure.name)}: '
                '${trend.changed ? trend.change(l10n) : trend.status(l10n)}',
                color: color,
              ),
          OutlinedButton(
            onPressed: () => context.go(Routes.progress),
            child: Text(l10n.improvementMore),
          ),
        ],
      ),
    );
  }
}

/// Every measure with its line from the first results to the latest.
class ImprovementCard extends ConsumerWidget {
  const ImprovementCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final trends = ref.watch(trendsProvider).value ?? const [];
    if (trends.isEmpty) return const SizedBox.shrink();
    final theme = Theme.of(context);
    return CoachCard(
      title: l10n.improvementTitle,
      children: [
        Text(
          l10n.improvementVerdict(Verdict.of(trends).name),
          style: theme.textTheme.titleMedium,
        ),
        Text(l10n.improvementHelp, style: theme.textTheme.bodySmall),
        for (final trend in trends) ...[const Divider(), _TrendView(trend)],
      ],
    );
  }
}

class _TrendView extends StatelessWidget {
  const _TrendView(this.trend);

  final Trend trend;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final small = Theme.of(context).textTheme.bodySmall;
    final date = MaterialLocalizations.of(context).formatShortDate;
    final name = trend.measure.name;
    final (icon, color) = _look(trend.direction);
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 6,
        children: [
          IconLine(
            icon,
            '${l10n.trendName(name)}: ${trend.status(l10n)}',
            color: color,
          ),
          if (trend.points.isNotEmpty) ...[
            Text(
              trend.change(l10n),
              style: Theme.of(context).textTheme.titleLarge,
            ),
            if (trend.points.length > 1) ...[
              SizedBox(
                height: 64,
                child: CustomPaint(
                  painter: _Line([for (final p in trend.points) p.value]),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                spacing: 12,
                children: [
                  Flexible(
                    child: Text(date(trend.points.first.day), style: small),
                  ),
                  Flexible(
                    child: Text(date(trend.points.last.day), style: small),
                  ),
                ],
              ),
            ],
          ],
          Text(l10n.trendHelp(name), style: small),
        ],
      ),
    );
  }
}

/// The numbers beside it say what the first and last points are.
class _Line extends CustomPainter {
  const _Line(this.values);

  final List<double> values;

  @override
  void paint(Canvas canvas, Size size) {
    const edge = 6.0;
    final low = values.reduce((a, b) => a < b ? a : b);
    final high = values.reduce((a, b) => a > b ? a : b);
    final range = high - low;
    Offset at(int i) => Offset(
      edge + (size.width - 2 * edge) * i / (values.length - 1),
      range == 0
          ? size.height / 2
          : edge + (size.height - 2 * edge) * (high - values[i]) / range,
    );
    // Where the player started, to compare the rest with.
    canvas.drawLine(
      Offset(edge, at(0).dy),
      Offset(size.width - edge, at(0).dy),
      Paint()..color = Colors.white24,
    );
    final path = Path()..moveTo(at(0).dx, at(0).dy);
    for (var i = 1; i < values.length; i++) {
      path.lineTo(at(i).dx, at(i).dy);
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = AppColors.gold
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeJoin = StrokeJoin.round,
    );
    for (final i in [0, values.length - 1]) {
      canvas
        ..drawCircle(at(i), 6, Paint()..color = AppColors.panel)
        ..drawCircle(at(i), 4, Paint()..color = AppColors.gold);
    }
  }

  @override
  bool shouldRepaint(_Line old) => old.values != values;
}
