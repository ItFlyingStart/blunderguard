import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/artwork.dart';
import '../../app/async_view.dart';
import '../../app/providers.dart';
import '../../app/router.dart';
import '../../app/theme.dart';
import '../../l10n/app_localizations.dart';
import '../plan/plan_widgets.dart';
import '../progress/improvement_card.dart';
import '../tour/tour_screen.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final streak = ref.watch(summaryProvider).value?.dayStreak ?? 0;
    final hasPlan = ref.watch(planProvider).value != null;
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
          PictureBanner(Artwork.home, l10n.tagline),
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
          const TourCard(),
          // A plan leads the day; the offer to make one can wait below.
          if (hasPlan) ...[const PlanCard(), const SizedBox(height: 16)],
          CoachCard(
            title: l10n.homeTitle,
            children: [
              if (plan.puzzles.isEmpty)
                IconLine(Icons.check, l10n.dailyDone, color: AppColors.emerald)
              else ...[
                IconLine(
                  Icons.replay,
                  l10n.dailyReviews(plan.reviews),
                  color: AppColors.emerald,
                ),
                IconLine(
                  Icons.extension,
                  l10n.dailyNew(plan.puzzles.length - plan.reviews),
                  color: AppColors.gold,
                ),
                if (weak.isNotEmpty)
                  IconLine(
                    Icons.track_changes,
                    l10n.extraAttention(l10n.topicName(weak.first.key.name)),
                    color: AppColors.sky,
                  ),
              ],
              IconLine(
                Icons.local_fire_department,
                l10n.dayStreak(streak),
                color: AppColors.flame,
              ),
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
          const ImprovementSummary(),
          if (!hasPlan) ...[const PlanCard(), const SizedBox(height: 16)],
          CoachCard(
            title: l10n.careTitle,
            children: [
              for (final (icon, text, color) in [
                (Icons.bolt, l10n.careChecks, AppColors.gold),
                (Icons.gps_fixed, l10n.careAttacks, AppColors.flame),
                (Icons.reply, l10n.careReplies, AppColors.sky),
                (Icons.balance, l10n.careEvaluate, AppColors.emerald),
              ])
                IconLine(icon, text, color: color),
            ],
          ),
        ],
      ),
    );
  }
}
