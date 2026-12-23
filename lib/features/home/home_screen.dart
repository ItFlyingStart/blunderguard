import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/async_view.dart';
import '../../app/providers.dart';
import '../../app/router.dart';
import '../../l10n/app_localizations.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final streak = ref.watch(summaryProvider).value?.dayStreak ?? 0;
    // The weakest pattern, if there is enough evidence that it needs work.
    final weak =
        (ref.watch(skillsProvider).value ?? const {}).entries
            .where((e) => e.value.isWeak)
            .toList()
          ..sort((a, b) => a.value.score.compareTo(b.value.score));
    return AsyncView(
      value: ref.watch(dailyPlanProvider),
      onRetry: () => ref
        ..invalidate(catalogueProvider)
        ..invalidate(dailyPlanProvider),
      builder: (plan) => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            l10n.tagline,
            style: theme.textTheme.labelLarge?.copyWith(
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(height: 16),
          if (ref.watch(damagedDataProvider) != null) ...[
            MaterialBanner(
              content: Text(l10n.damagedData),
              actions: [
                TextButton(
                  onPressed: ref.read(damagedDataProvider.notifier).dismiss,
                  child: const Text('OK'),
                ),
              ],
            ),
            const SizedBox(height: 16),
          ],
          CoachCard(
            title: l10n.homeTitle,
            children: [
              if (plan.puzzles.isEmpty)
                Text(l10n.dailyDone)
              else ...[
                Text(l10n.dailyReviews(plan.reviews)),
                Text(l10n.dailyNew(plan.puzzles.length - plan.reviews)),
                if (weak.isNotEmpty)
                  Text(
                    l10n.extraAttention(l10n.topicName(weak.first.key.name)),
                  ),
              ],
              Text(l10n.dayStreak(streak)),
              FilledButton.icon(
                onPressed: () => context.push(Routes.daily),
                icon: const Icon(Icons.play_arrow),
                label: Text(
                  plan.puzzles.isEmpty
                      ? l10n.extraPractice
                      : l10n.startTraining,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          CoachCard(
            title: l10n.careTitle,
            children: [
              Text(l10n.careChecks),
              Text(l10n.careAttacks),
              Text(l10n.careReplies),
              Text(l10n.careEvaluate),
            ],
          ),
        ],
      ),
    );
  }
}
