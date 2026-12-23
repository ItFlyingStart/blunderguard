import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/async_view.dart';
import '../../app/providers.dart';
import '../../app/router.dart';
import '../../app/theme.dart';
import '../../domain/lesson.dart';
import '../../domain/puzzle.dart';
import '../../l10n/app_localizations.dart';

class TrainScreen extends ConsumerWidget {
  const TrainScreen({super.key});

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
          Text(l10n.lessons, style: heading),
          for (final section in LessonSection.values)
            Card(
              clipBehavior: Clip.antiAlias,
              child: ExpansionTile(
                key: ValueKey(section),
                shape: const Border(),
                title: Text(switch (section) {
                  LessonSection.threats => l10n.sectionThreats,
                  LessonSection.middlegame => l10n.sectionMiddlegame,
                  LessonSection.endgame => l10n.sectionEndgame,
                  LessonSection.review => l10n.sectionReview,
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
          Text(l10n.puzzlesByTopic, style: heading),
          for (final topic in PuzzleTopic.values)
            Card(
              clipBehavior: Clip.antiAlias,
              child: ListTile(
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
