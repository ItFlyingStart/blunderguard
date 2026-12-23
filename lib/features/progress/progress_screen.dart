import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/async_view.dart';
import '../../app/empty_state.dart';
import '../../app/providers.dart';
import '../../l10n/app_localizations.dart';

class ProgressScreen extends ConsumerWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return AsyncView(
      value: ref.watch(summaryProvider),
      onRetry: () => ref.invalidate(summaryProvider),
      builder: (summary) {
        if (summary.attempts == 0) {
          return EmptyState(icon: Icons.bar_chart, message: l10n.progressEmpty);
        }
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _Stat(l10n.statRating, '${summary.trainingRating}'),
            _Stat(l10n.statSolved, '${summary.attempts}'),
            _Stat(
              l10n.statUnaided,
              l10n.percent((100 * summary.unaided / summary.attempts).round()),
            ),
            _Stat(
              l10n.statMastered,
              l10n.ofTotal(summary.mastered, summary.cards),
              help: l10n.statMasteredHelp,
            ),
            Card(
              child: ListTile(
                leading: const Icon(Icons.local_fire_department_outlined),
                title: Text(l10n.dayStreak(summary.dayStreak)),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat(this.label, this.value, {this.help});

  final String label;
  final String value;
  final String? help;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: MergeSemantics(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label),
              Text(
                value,
                style: theme.textTheme.headlineMedium?.copyWith(
                  color: theme.colorScheme.primary,
                ),
              ),
              if (help != null) Text(help!, style: theme.textTheme.bodySmall),
            ],
          ),
        ),
      ),
    );
  }
}
