import 'dart:async';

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

/// The lessons, with a check mark on those that are completed.
class LessonsScreen extends ConsumerWidget {
  const LessonsScreen({super.key});

  static (IconData, Color) _symbol(LessonSection section) => switch (section) {
    LessonSection.threats => (Icons.visibility, AppColors.flame),
    LessonSection.middlegame => (Icons.bolt, AppColors.gold),
    LessonSection.endgame => (Icons.flag, AppColors.emerald),
    LessonSection.review => (Icons.psychology, AppColors.sky),
    LessonSection.traps => (Icons.pest_control_rodent, AppColors.gold),
  };

  static String _title(AppLocalizations l10n, LessonSection section) =>
      switch (section) {
        LessonSection.threats => l10n.sectionThreats,
        LessonSection.middlegame => l10n.sectionMiddlegame,
        LessonSection.endgame => l10n.sectionEndgame,
        LessonSection.review => l10n.sectionReview,
        LessonSection.traps => l10n.sectionTraps,
      };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final completed = ref.watch(completedLessonsProvider).value ?? const {};
    return Scaffold(
      appBar: AppBar(title: Text(l10n.lessons)),
      body: SafeArea(
        child: AsyncView(
          value: ref.watch(lessonsProvider),
          onRetry: () => ref.invalidate(lessonsProvider),
          builder: (lessons) => ListView(
            padding: const EdgeInsets.all(16),
            children: [
              PictureBanner(
                Artwork.lessons,
                l10n.trainMotto(Artwork.lessons.name),
              ),
              for (final section in LessonSection.values)
                _Group(
                  symbol: _symbol(section),
                  title: _title(l10n, section),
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
                          onTap: () =>
                              unawaited(context.push(Routes.lesson(lesson.id))),
                        ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The puzzle topics, grouped by what they are about.
class TopicsScreen extends StatelessWidget {
  const TopicsScreen({super.key});

  static IconData _icon(PuzzleTopic topic) => switch (topic) {
    PuzzleTopic.hangingPiece => Icons.back_hand,
    PuzzleTopic.trappedPiece => Icons.lock,
    PuzzleTopic.defensiveMove => Icons.shield,
    PuzzleTopic.mateIn1 => Icons.looks_one,
    PuzzleTopic.mateIn2 => Icons.looks_two,
    PuzzleTopic.backRankMate => Icons.horizontal_rule,
    PuzzleTopic.exposedKing => Icons.gpp_bad,
    PuzzleTopic.kingsideAttack => Icons.local_fire_department,
    PuzzleTopic.fork => Icons.call_split,
    PuzzleTopic.pin => Icons.push_pin,
    PuzzleTopic.skewer => Icons.double_arrow,
    PuzzleTopic.discoveredAttack => Icons.flash_on,
    PuzzleTopic.capturingDefender => Icons.remove_moderator,
    PuzzleTopic.deflection => Icons.alt_route,
    PuzzleTopic.attraction => Icons.adjust,
    PuzzleTopic.promotion => Icons.upgrade,
    PuzzleTopic.pawnEndgame => Icons.directions_walk,
    PuzzleTopic.rookEndgame => Icons.fort,
    PuzzleTopic.queenEndgame => Icons.auto_awesome,
    PuzzleTopic.minorPieceEndgame => Icons.change_history,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.puzzlesByTopic)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            PictureBanner(Artwork.topics, l10n.trainMotto(Artwork.topics.name)),
            for (final (group, icon, color) in const [
              (TopicGroup.safety, Icons.shield, AppColors.emerald),
              (TopicGroup.mate, Icons.gps_fixed, AppColors.flame),
              (TopicGroup.tactics, Icons.bolt, AppColors.gold),
              (TopicGroup.endgame, Icons.flag, AppColors.sky),
            ])
              _Group(
                symbol: (icon, color),
                title: l10n.topicGroup(group.name),
                children: [
                  for (final topic in PuzzleTopic.values)
                    if (topic.group == group)
                      ListTile(
                        leading: RoundIcon(_icon(topic), color: color),
                        title: Text(l10n.topicName(topic.name)),
                        subtitle: Text(l10n.topicRule(topic.name)),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () =>
                            unawaited(context.push(Routes.topic(topic))),
                      ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

/// Calculating without moving the pieces, and naming patterns.
class AheadScreen extends StatelessWidget {
  const AheadScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.thinkAhead)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            PictureBanner(Artwork.ahead, l10n.trainMotto(Artwork.ahead.name)),
            const SizedBox(height: 16),
            Text(l10n.calculateHelp),
            const SizedBox(height: 8),
            for (final (moves, icon) in const [
              (2, Icons.looks_two),
              (3, Icons.looks_3),
              (4, Icons.looks_4),
            ])
              Card(
                key: ValueKey(moves),
                clipBehavior: Clip.antiAlias,
                child: ListTile(
                  leading: RoundIcon(icon, color: AppColors.sky),
                  title: Text(l10n.calculate(moves)),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => unawaited(context.push(Routes.calculate(moves))),
                ),
              ),
            Card(
              clipBehavior: Clip.antiAlias,
              child: ListTile(
                leading: const RoundIcon(
                  Icons.lightbulb,
                  color: AppColors.gold,
                ),
                title: Text(l10n.patternQuiz),
                subtitle: Text(l10n.patternQuizHelp),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => unawaited(context.push(Routes.patterns)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A heading with a symbol, and one card with the rows below it.
class _Group extends StatelessWidget {
  const _Group({
    required this.symbol,
    required this.title,
    required this.children,
  });

  final (IconData, Color) symbol;
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final (icon, color) = symbol;
    return Padding(
      padding: const EdgeInsets.only(top: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 4,
        children: [
          Row(
            spacing: 12,
            children: [
              RoundIcon(icon, color: color),
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
              ),
            ],
          ),
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(children: children),
          ),
        ],
      ),
    );
  }
}
