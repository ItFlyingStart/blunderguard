import 'dart:async';

import 'package:dartchess/dartchess.dart' show Role;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/artwork.dart';
import '../../app/async_view.dart';
import '../../app/providers.dart';
import '../../app/router.dart';
import '../../app/theme.dart';
import '../../domain/trainer_lesson.dart';
import '../../domain/trainer_progress.dart';
import '../../l10n/app_localizations.dart';
import '../train/category_group.dart';
import 'trainer_visuals.dart';

/// The calculation trainer: today's lessons, the stages, endgames, puzzles
/// from real games and the pattern quiz.
class TrainerScreen extends ConsumerWidget {
  const TrainerScreen({super.key});

  static const _icons = {
    TrainerStage.crawl: Icons.visibility,
    TrainerStage.walk: Icons.looks_one,
    TrainerStage.run: Icons.looks_two,
    TrainerStage.longWalk: Icons.looks_3,
    TrainerStage.longRun: Icons.balance,
    TrainerStage.runFaster: Icons.timer,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.trainer)),
      body: SafeArea(
        child: AsyncView(
          value: ref.watch(trainerProvider),
          onRetry: () => ref.invalidate(trainerProvider),
          builder: (progress) => ListView(
            padding: const EdgeInsets.all(16),
            children: [
              PictureBanner(Artwork.ahead, l10n.trainMotto(Artwork.ahead.name)),
              const SizedBox(height: 16),
              Text(l10n.trainerIntro),
              const SizedBox(height: 16),
              _Now(progress, due: progress.due(ref.watch(clockProvider)())),
              CategoryGroup(
                symbol: (Icons.stairs, AppColors.sky),
                title: l10n.trainerStages,
                children: [
                  for (final stage in TrainerStage.path)
                    _stage(context, ref, progress, stage),
                ],
              ),
              CategoryGroup(
                symbol: (Icons.flag, AppColors.emerald),
                title: l10n.trainerStage(TrainerStage.endgames.name),
                children: [
                  for (final type in TrainerType.endgames)
                    _endgame(context, progress, type),
                ],
              ),
              CategoryGroup(
                symbol: (Icons.groups, AppColors.gold),
                title: l10n.trainerRealGames,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                    child: Text(l10n.trainerRealGamesHelp),
                  ),
                  for (final (moves, icon) in const [
                    (2, Icons.looks_two),
                    (3, Icons.looks_3),
                    (4, Icons.looks_4),
                  ])
                    ListTile(
                      key: ValueKey(moves),
                      leading: RoundIcon(icon, color: AppColors.gold),
                      title: Text(l10n.calculate(moves)),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () =>
                          unawaited(context.push(Routes.calculate(moves))),
                    ),
                  ListTile(
                    leading: const RoundIcon(
                      Icons.lightbulb,
                      color: AppColors.gold,
                    ),
                    title: Text(l10n.patternQuiz),
                    subtitle: Text(l10n.patternQuizHelp),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => unawaited(context.push(Routes.patterns)),
                  ),
                ],
              ),
              CategoryGroup(
                symbol: (Icons.theater_comedy, AppColors.flame),
                title: l10n.trainerCharacters,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      spacing: 12,
                      children: [
                        Text(l10n.trainerCharactersHelp),
                        for (final MapEntry(key: role, value: colour)
                            in trailColours.entries)
                          IconLine(
                            _pieceIcon(role),
                            l10n.trainerCharacter(role.name),
                            color: colour,
                          ),
                      ],
                    ),
                  ),
                ],
              ),
              if (progress.reported.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 16),
                  child: TextButton.icon(
                    onPressed: () =>
                        unawaited(_showReported(context, ref, progress)),
                    icon: const Icon(Icons.flag_outlined),
                    label: Text(l10n.trainerReported(progress.reported.length)),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  static IconData _pieceIcon(Role role) => switch (role) {
    Role.pawn => Icons.local_fire_department,
    Role.knight => Icons.water_drop,
    Role.bishop => Icons.downhill_skiing,
    Role.rook => Icons.train,
    Role.queen => Icons.auto_awesome,
    Role.king => Icons.egg,
  };

  Widget _stage(
    BuildContext context,
    WidgetRef ref,
    TrainerProgress progress,
    TrainerStage stage,
  ) {
    final l10n = AppLocalizations.of(context);
    final open = progress.isOpen(stage);
    return ListTile(
      key: ValueKey(stage),
      leading: RoundIcon(
        open ? _icons[stage]! : Icons.lock,
        color: open ? AppColors.sky : Colors.grey,
      ),
      title: Text(l10n.trainerStage(stage.name)),
      subtitle: Text(
        [
          l10n.trainerSkill(stage.name),
          open ? l10n.trainerLevel(progress.level(stage)) : l10n.trainerLocked,
        ].join('\n'),
      ),
      trailing: open ? const Icon(Icons.chevron_right) : null,
      onTap: () => unawaited(
        open
            ? context.push(Routes.trainerStage(stage))
            : _offerStart(context, ref, stage),
      ),
    );
  }

  Widget _endgame(
    BuildContext context,
    TrainerProgress progress,
    TrainerType type,
  ) {
    final l10n = AppLocalizations.of(context);
    final open = progress.isTypeOpen(type);
    final learned = progress.learned.contains(type);
    return ListTile(
      key: ValueKey(type),
      enabled: open,
      leading: RoundIcon(
        !open
            ? Icons.lock
            : learned
            ? Icons.check
            : Icons.flag,
        color: open ? AppColors.emerald : Colors.grey,
      ),
      title: Text(l10n.trainerEndgame(type.name)),
      subtitle: Text(
        !open
            ? l10n.trainerOpensWith(l10n.trainerStage(type.opensWith!.name))
            : learned
            ? l10n.trainerLearned
            : l10n.trainerWins(progress.wins(type)),
      ),
      trailing: open ? const Icon(Icons.chevron_right) : null,
      onTap: () => unawaited(context.push(Routes.trainerEndgame(type))),
    );
  }

  Future<void> _offerStart(
    BuildContext context,
    WidgetRef ref,
    TrainerStage stage,
  ) async {
    final l10n = AppLocalizations.of(context);
    final start = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.trainerSkip(l10n.trainerStage(stage.name))),
        content: Text(l10n.trainerSkipHelp),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.trainerSkipYes),
          ),
        ],
      ),
    );
    if (start ?? false) {
      await ref.read(trainerRepositoryProvider).startAt(stage);
    }
  }

  Future<void> _showReported(
    BuildContext context,
    WidgetRef ref,
    TrainerProgress progress,
  ) async {
    final l10n = AppLocalizations.of(context);
    final clear = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.trainerReported(progress.reported.length)),
        content: SingleChildScrollView(
          child: SelectableText(
            '${l10n.trainerReportedHelp}\n\n${progress.reported.join(', ')}',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.trainerReportedClear),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context),
            child: Text(MaterialLocalizations.of(context).closeButtonLabel),
          ),
        ],
      ),
    );
    if (clear ?? false) {
      await ref.read(trainerRepositoryProvider).clearReports();
    }
  }
}

/// Where the player is, and the button for today's lessons.
class _Now extends StatelessWidget {
  const _Now(this.progress, {required this.due});

  final TrainerProgress progress;
  final List<String> due;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final stage = progress.stage;
    return CoachCard(
      title: l10n.trainerNow(l10n.trainerStage(stage.name)),
      children: [
        Text(l10n.trainerSkill(stage.name)),
        Text(l10n.trainerLevel(progress.level(stage))),
        Text(
          stage == TrainerStage.path.last
              ? l10n.trainerLast
              : l10n.trainerNextStage(progress.goodDays),
        ),
        if (due.isNotEmpty) Text(l10n.trainerDue(due.length)),
        FilledButton(
          onPressed: () => unawaited(context.push(Routes.trainerSession)),
          child: Text(l10n.trainerStart),
        ),
      ],
    );
  }
}
