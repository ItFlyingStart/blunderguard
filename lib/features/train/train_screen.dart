import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/artwork.dart';
import '../../app/async_view.dart';
import '../../app/providers.dart';
import '../../app/router.dart';
import '../../app/theme.dart';
import '../../domain/lesson.dart';
import '../../domain/puzzle.dart';
import '../../l10n/app_localizations.dart';

class TrainScreen extends ConsumerWidget {
  const TrainScreen({super.key});

  static Widget _symbol(PuzzleTopic topic) => switch (topic) {
    PuzzleTopic.hangingPiece ||
    PuzzleTopic.trappedPiece ||
    PuzzleTopic.defensiveMove => const RoundIcon(
      Icons.shield,
      color: AppColors.emerald,
    ),
    PuzzleTopic.mateIn1 ||
    PuzzleTopic.mateIn2 ||
    PuzzleTopic.backRankMate ||
    PuzzleTopic.exposedKing ||
    PuzzleTopic.kingsideAttack => const RoundIcon(
      Icons.gps_fixed,
      color: AppColors.flame,
    ),
    PuzzleTopic.fork ||
    PuzzleTopic.pin ||
    PuzzleTopic.skewer ||
    PuzzleTopic.discoveredAttack ||
    PuzzleTopic.capturingDefender ||
    PuzzleTopic.deflection ||
    PuzzleTopic.attraction => const RoundIcon(
      Icons.bolt,
      color: AppColors.gold,
    ),
    PuzzleTopic.promotion ||
    PuzzleTopic.pawnEndgame ||
    PuzzleTopic.rookEndgame ||
    PuzzleTopic.queenEndgame ||
    PuzzleTopic.minorPieceEndgame => const RoundIcon(
      Icons.flag,
      color: AppColors.sky,
    ),
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final completed = ref.watch(completedLessonsProvider).value ?? const {};
    final heading = Theme.of(context).textTheme.titleLarge;
    return AsyncView(
      value: ref.watch(lessonsProvider),
      onRetry: () => ref.invalidate(lessonsProvider),
      builder: (lessons) => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          PictureBanner(Artwork.train, l10n.careShort),
          const SizedBox(height: 16),
          Text(l10n.basics, style: heading),
          Card(
            clipBehavior: Clip.antiAlias,
            child: ListTile(
              leading: const RoundIcon(Icons.abc, color: AppColors.emerald),
              title: Text(l10n.notation),
              subtitle: Text(l10n.notationHelp),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push(Routes.notation),
            ),
          ),
          const SizedBox(height: 24),
          Text(l10n.lessons, style: heading),
          for (final section in LessonSection.values)
            Card(
              clipBehavior: Clip.antiAlias,
              child: ExpansionTile(
                key: ValueKey(section),
                shape: const Border(),
                leading: switch (section) {
                  LessonSection.threats => const RoundIcon(
                    Icons.visibility,
                    color: AppColors.flame,
                  ),
                  LessonSection.middlegame => const RoundIcon(
                    Icons.bolt,
                    color: AppColors.gold,
                  ),
                  LessonSection.endgame => const RoundIcon(
                    Icons.flag,
                    color: AppColors.emerald,
                  ),
                  LessonSection.review => const RoundIcon(
                    Icons.psychology,
                    color: AppColors.sky,
                  ),
                  LessonSection.traps => const RoundIcon(
                    Icons.pest_control_rodent,
                    color: AppColors.gold,
                  ),
                },
                title: Text(switch (section) {
                  LessonSection.threats => l10n.sectionThreats,
                  LessonSection.middlegame => l10n.sectionMiddlegame,
                  LessonSection.endgame => l10n.sectionEndgame,
                  LessonSection.review => l10n.sectionReview,
                  LessonSection.traps => l10n.sectionTraps,
                }),
                children: [
                  for (final lesson in lessons)
                    if (lesson.section == section)
                      ListTile(
                        title: Text(lesson.title.forLanguage(language)),
                        trailing: completed.contains(lesson.id)
                            ? Icon(
                                Icons.check_circle,
                                color: AppColors.emerald,
                                semanticLabel: l10n.completed,
                              )
                            : const Icon(Icons.chevron_right),
                        onTap: () => context.push(Routes.lesson(lesson.id)),
                      ),
                ],
              ),
            ),
          const SizedBox(height: 24),
          Text(l10n.repetition, style: heading),
          Card(
            clipBehavior: Clip.antiAlias,
            child: ListTile(
              leading: const RoundIcon(Icons.repeat, color: AppColors.flame),
              title: Text(l10n.woodpecker),
              subtitle: Text(l10n.woodpeckerHelp),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push(Routes.woodpecker),
            ),
          ),
          const SizedBox(height: 24),
          Text(l10n.thinkAhead, style: heading),
          for (final moves in [2, 3, 4])
            Card(
              key: ValueKey(moves),
              clipBehavior: Clip.antiAlias,
              child: ListTile(
                leading: const RoundIcon(
                  Icons.visibility_off,
                  color: AppColors.sky,
                ),
                title: Text(l10n.calculate(moves)),
                subtitle: moves == 2 ? Text(l10n.calculateHelp) : null,
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push(Routes.calculate(moves)),
              ),
            ),
          Card(
            clipBehavior: Clip.antiAlias,
            child: ListTile(
              leading: const RoundIcon(Icons.lightbulb, color: AppColors.gold),
              title: Text(l10n.patternQuiz),
              subtitle: Text(l10n.patternQuizHelp),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push(Routes.patterns),
            ),
          ),
          const SizedBox(height: 24),
          Text(l10n.champions, style: heading),
          Card(
            clipBehavior: Clip.antiAlias,
            child: ListTile(
              leading: const RoundIcon(
                Icons.emoji_events,
                color: AppColors.gold,
              ),
              title: Text(l10n.championGames),
              subtitle: Text(l10n.championGamesHelp),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push(Routes.champions),
            ),
          ),
          const SizedBox(height: 24),
          Text(l10n.puzzlesByTopic, style: heading),
          for (final topic in PuzzleTopic.values)
            Card(
              clipBehavior: Clip.antiAlias,
              child: ListTile(
                leading: _symbol(topic),
                title: Text(l10n.topicName(topic.name)),
                subtitle: Text(l10n.topicRule(topic.name)),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push(Routes.topic(topic)),
              ),
            ),
        ],
      ),
    );
  }
}
