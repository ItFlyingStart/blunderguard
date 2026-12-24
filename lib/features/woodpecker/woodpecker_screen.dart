import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/artwork.dart';
import '../../app/async_view.dart';
import '../../app/providers.dart';
import '../../app/router.dart';
import '../../app/theme.dart';
import '../../domain/woodpecker.dart';
import '../../l10n/app_localizations.dart';

/// Choosing a set of puzzles, and afterwards the rounds through it.
class WoodpeckerScreen extends ConsumerWidget {
  const WoodpeckerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    appBar: AppBar(title: Text(AppLocalizations.of(context).woodpecker)),
    body: SafeArea(
      child: AsyncView(
        value: ref.watch(woodpeckerProvider),
        onRetry: () => ref.invalidate(woodpeckerProvider),
        builder: (progress) =>
            progress == null ? const _NewSet() : _Rounds(progress),
      ),
    ),
  );
}

class _NewSet extends ConsumerStatefulWidget {
  const _NewSet();

  @override
  ConsumerState<_NewSet> createState() => _NewSetState();
}

class _NewSetState extends ConsumerState<_NewSet> {
  int _size = woodpeckerDays.keys.first;

  /// Null until the player chooses; then the training rating no longer does.
  WoodpeckerLevel? _level;
  bool _starting = false;

  Future<void> _start(WoodpeckerLevel level) async {
    setState(() => _starting = true);
    final progress = ref.read(progressProvider);
    final random = ref.read(randomProvider);
    try {
      await progress.startWoodpecker(
        await ref.read(catalogueProvider.future),
        level: level,
        size: _size,
        random: random,
      );
    } finally {
      if (mounted) setState(() => _starting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final rating = ref.watch(summaryProvider).value?.trainingRating ?? 0;
    final level = _level ?? WoodpeckerLevel.forRating(rating);
    final days = woodpeckerDays[_size]!;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        PictureBanner(
          Artwork.woodpecker,
          l10n.trainMotto(Artwork.woodpecker.name),
        ),
        const SizedBox(height: 16),
        Text(l10n.woodpeckerIntro),
        const SizedBox(height: 16),
        CoachCard(
          title: l10n.woodpeckerSize,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final size in woodpeckerDays.keys)
                  ChoiceChip(
                    label: Text('$size'),
                    selected: size == _size,
                    onSelected: (_) => setState(() => _size = size),
                  ),
              ],
            ),
            Text(l10n.woodpeckerSchedule(days.length, days.join(', '))),
          ],
        ),
        const SizedBox(height: 16),
        CoachCard(
          title: l10n.woodpeckerDifficulty,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final option in WoodpeckerLevel.values)
                  ChoiceChip(
                    label: Text(l10n.woodpeckerLevel(option.name)),
                    selected: option == level,
                    onSelected: (_) => setState(() => _level = option),
                  ),
              ],
            ),
            Text(l10n.woodpeckerRatings(level.minRating, level.maxRating)),
          ],
        ),
        const SizedBox(height: 16),
        IconLine(Icons.psychology, l10n.woodpeckerTips, color: AppColors.sky),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: _starting ? null : () => unawaited(_start(level)),
          child: Text(l10n.woodpeckerStart),
        ),
        const SizedBox(height: 16),
        Text(
          l10n.woodpeckerCredit,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}

class _Rounds extends ConsumerWidget {
  const _Rounds(this.progress);

  final WoodpeckerProgress progress;

  Future<void> _stop(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        content: Text(l10n.woodpeckerStopConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.woodpeckerStopYes),
          ),
        ],
      ),
    );
    if (confirmed ?? false) await ref.read(progressProvider).stopWoodpecker();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final WoodpeckerProgress(:current, :plan, :rounds, :complete) = progress;
    final now = ref.watch(clockProvider)();
    final repository = ref.read(progressProvider);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        PictureBanner(
          Artwork.woodpecker,
          l10n.trainMotto(Artwork.woodpecker.name),
        ),
        const SizedBox(height: 16),
        CoachCard(
          title: current.finished
              ? l10n.woodpeckerRoundDone(current.number)
              : l10n.woodpeckerRound(current.number, plan.days.length),
          children: [
            if (complete)
              Text(l10n.woodpeckerComplete)
            else if (current.finished)
              Text(l10n.woodpeckerNextHelp(plan.days[current.number]))
            else ...[
              ExcludeSemantics(
                child: LinearProgressIndicator(
                  value: current.done / current.size,
                ),
              ),
              Text(l10n.woodpeckerDone(current.done, current.size)),
              Text(
                current.daysLeft(now) < 1
                    ? l10n.woodpeckerLate
                    : l10n.woodpeckerDaysLeft(
                        current.daysLeft(now),
                        current.perDay(now),
                      ),
              ),
            ],
            FilledButton(
              onPressed: () => unawaited(
                complete
                    ? repository.stopWoodpecker()
                    : current.finished
                    ? repository.nextWoodpeckerRound(progress)
                    : context.push(Routes.woodpeckerRound),
              ),
              child: Text(
                complete
                    ? l10n.woodpeckerNewSet
                    : current.finished
                    ? l10n.woodpeckerNextRound(current.number + 1)
                    : current.done == 0
                    ? l10n.woodpeckerNextRound(current.number)
                    : l10n.woodpeckerContinue(current.number),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        for (final round in rounds.reversed)
          if (round.done > 0)
            Card(
              child: ListTile(
                leading: RoundIcon(
                  round.finished ? Icons.check : Icons.repeat,
                  color: round.finished ? AppColors.emerald : AppColors.flame,
                ),
                title: Text(
                  l10n.woodpeckerRound(round.number, plan.days.length),
                ),
                subtitle: Text(
                  '${l10n.woodpeckerScore(round.correct, round.done)}\n'
                  '${l10n.woodpeckerPace(round.secondsEach)}',
                ),
              ),
            ),
        const SizedBox(height: 16),
        IconLine(Icons.psychology, l10n.woodpeckerTips, color: AppColors.sky),
        if (!complete)
          TextButton(
            onPressed: () => unawaited(_stop(context, ref)),
            child: Text(l10n.woodpeckerStop),
          ),
      ],
    );
  }
}
