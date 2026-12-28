import 'dart:math' show max;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/artwork.dart';
import '../../app/async_view.dart';
import '../../app/empty_state.dart';
import '../../app/providers.dart';
import '../../app/theme.dart';
import '../../domain/achievement.dart';
import '../../l10n/app_localizations.dart';
import 'improvement_card.dart';

class ProgressScreen extends ConsumerWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return AsyncView(
      value: ref.watch(summaryProvider),
      onRetry: () => ref.invalidate(summaryProvider),
      builder: (summary) {
        final compared = (ref.watch(trendsProvider).value ?? const []).any(
          (trend) => trend.direction != null,
        );
        if (summary.attempts == 0 && !compared) {
          return EmptyState(
            artwork: Artwork.progress,
            message: l10n.progressEmpty,
          );
        }
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Padding(padding: EdgeInsets.all(4), child: ImprovementCard()),
            _Stat(l10n.statRating, '${summary.trainingRating}'),
            _Stat(l10n.statSolved, '${summary.attempts}'),
            _Stat(
              l10n.statUnaided,
              l10n.percent(
                (100 * summary.unaided / max(1, summary.attempts)).round(),
              ),
            ),
            _Stat(
              l10n.statMastered,
              l10n.ofTotal(summary.mastered, summary.cards),
              help: l10n.statMasteredHelp,
            ),
            Card(
              child: ListTile(
                leading: const RoundIcon(
                  Icons.local_fire_department,
                  color: AppColors.flame,
                ),
                title: Text(l10n.dayStreak(summary.dayStreak)),
              ),
            ),
            const _Patterns(),
            const _Achievements(),
          ],
        );
      },
    );
  }
}

/// Every pattern with enough evidence, weakest first.
class _Patterns extends ConsumerWidget {
  const _Patterns();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final known =
        (ref.watch(skillsProvider).value ?? const {}).entries
            .where((e) => e.value.evidence >= 3)
            .toList()
          ..sort((a, b) => a.value.score.compareTo(b.value.score));
    if (known.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.all(4),
      child: CoachCard(
        title: l10n.patternsTitle,
        children: [
          Text(l10n.patternsHelp),
          for (final MapEntry(key: topic, value: skill) in known)
            _Bar(
              label: l10n.topicName(topic.name),
              detail: l10n.skillLevel(
                skill.isWeak
                    ? 'weak'
                    : skill.isStrong
                    ? 'strong'
                    : 'growing',
              ),
              value: skill.score,
            ),
        ],
      ),
    );
  }
}

class _Achievements extends ConsumerWidget {
  const _Achievements();

  static IconData _symbol(AchievementGoal goal) => switch (goal) {
    AchievementGoal.firstLesson => Icons.school,
    AchievementGoal.allLessons => Icons.menu_book,
    AchievementGoal.tenMastered => Icons.star,
    AchievementGoal.hundredMastered => Icons.workspace_premium,
    AchievementGoal.allTopics => Icons.extension,
    AchievementGoal.ownMistakesFixed => Icons.build,
    AchievementGoal.comeback => Icons.replay,
    AchievementGoal.weekStreak => Icons.local_fire_department,
    AchievementGoal.gamesReviewed => Icons.search,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final achievements = ref.watch(achievementsProvider).value ?? const [];
    return Padding(
      padding: const EdgeInsets.all(4),
      child: CoachCard(
        title: l10n.achievementsTitle,
        children: [
          for (final achievement in achievements)
            Row(
              spacing: 12,
              children: [
                ShieldBadge(
                  _symbol(achievement.goal),
                  earned: achievement.earned,
                ),
                Expanded(
                  child: _Bar(
                    label: l10n.achievement(achievement.goal.name),
                    detail: achievement.earned
                        ? l10n.earned
                        : l10n.ofTotal(
                            achievement.value,
                            achievement.goal.target,
                          ),
                    value: achievement.value / achievement.goal.target,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({required this.label, required this.detail, required this.value});

  final String label;
  final String detail;
  final double value;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 4,
      children: [
        Text(label),
        ExcludeSemantics(
          child: LinearProgressIndicator(value: value.clamp(0, 1)),
        ),
        Text(detail, style: Theme.of(context).textTheme.bodySmall),
      ],
    ),
  );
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
