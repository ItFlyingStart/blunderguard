import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' show DateFormat, toBeginningOfSentenceCase;
import 'package:material_ui/material_ui.dart';

import '../../app/artwork.dart';
import '../../app/async_view.dart';
import '../../app/providers.dart';
import '../../app/router.dart';
import '../../app/theme.dart';
import '../../data/plan_repository.dart';
import '../../domain/training_plan.dart';
import '../../l10n/app_localizations.dart';

const _icons = {
  Activity.daily: Icons.replay,
  Activity.notation: Icons.abc,
  Activity.lesson: Icons.menu_book,
  Activity.topic: Icons.extension,
  Activity.calculate: Icons.visibility,
  Activity.woodpecker: Icons.repeat,
  Activity.champions: Icons.emoji_events,
  Activity.play: Icons.sports_esports,
  Activity.review: Icons.manage_search,
};

String stepTitle(AppLocalizations l10n, PlanStep step) => l10n.planStep(
  step.activity.name,
  step.topic == null ? '' : l10n.topicName(step.topic!.name),
  step.number,
);

/// A day such as "Monday", in the language of the app.
String weekday(BuildContext context, DateTime day) =>
    DateFormat.EEEE(Localizations.localeOf(context).languageCode).format(day);

/// The same at the start of a line. Dutch writes days without a capital.
String weekdayTitle(BuildContext context, DateTime day) =>
    toBeginningOfSentenceCase(weekday(context, day));

/// Opens the part of the app where [step] is done.
void openStep(BuildContext context, WidgetRef ref, PlanStep step) {
  final route = switch (step.activity) {
    Activity.daily => Routes.daily,
    Activity.notation => Routes.notation,
    Activity.lesson => _nextLesson(ref),
    Activity.topic => Routes.topic(step.topic!),
    Activity.calculate => Routes.calculate(step.number),
    Activity.woodpecker => Routes.woodpecker,
    Activity.champions => Routes.champions,
    Activity.play => Routes.play,
    Activity.review => Routes.review,
  };
  if (route == Routes.play || route == Routes.review) {
    context.go(route);
  } else {
    unawaited(context.push(route));
  }
}

String _nextLesson(WidgetRef ref) {
  final done = ref.read(completedLessonsProvider).value ?? const {};
  final next = (ref.read(lessonsProvider).value ?? const [])
      .where((lesson) => !done.contains(lesson.id))
      .firstOrNull;
  return next == null ? Routes.lessons : Routes.lesson(next.id);
}

/// One line of a session. It opens the exercise when [onTap] is set.
class StepTile extends StatelessWidget {
  const StepTile({
    required this.step,
    this.finished = false,
    this.why = false,
    this.onTap,
    super.key,
  });

  final PlanStep step;
  final bool finished;

  /// Also tells what the step is good for.
  final bool why;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: RoundIcon(
        finished ? Icons.check : _icons[step.activity]!,
        color: finished ? AppColors.emerald : AppColors.gold,
      ),
      title: Text(stepTitle(l10n, step)),
      subtitle: Text(
        finished
            ? l10n.planStepDone
            : why
            ? '${l10n.planMinutes(step.activity.minutes)} · '
                  '${l10n.planWhy(step.activity.name)}'
            : l10n.planMinutes(step.activity.minutes),
      ),
      trailing: onTap == null ? null : const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }
}

/// What today asks for, on the home screen and on the plan's own screen.
class TodayCard extends ConsumerWidget {
  const TodayCard({required this.progress, this.details = false, super.key});

  final PlanProgress progress;
  final bool details;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final PlanProgress(:plan, :work, :now, :steps) = progress;
    final over = plan.isOver(now);
    final next = plan.nextSession(now);
    final done = steps.where(work.finished).length;
    return CoachCard(
      title: over
          ? l10n.planOver
          : l10n.planWeek(plan.week(now), TrainingPlan.weeks),
      children: [
        if (over)
          Text(
            l10n.planResult(
              plan.done.length,
              plan.plannedBefore(now),
              plan.startRating,
              progress.rating,
            ),
          )
        else if (steps.isEmpty)
          Text(l10n.planRest)
        else ...[
          Text(
            done == steps.length
                ? l10n.planDoneToday
                : l10n.planToday(done, steps.length),
          ),
          for (final step in steps)
            StepTile(
              step: step,
              finished: work.finished(step),
              why: details,
              onTap: () => openStep(context, ref, step),
            ),
        ],
        if (!over && next != null && (steps.isEmpty || done == steps.length))
          Text(l10n.planNext(weekday(context, next))),
        if (!over && steps.isEmpty)
          OutlinedButton(
            onPressed: () async {
              final catalogue = await ref.read(catalogueProvider.future);
              final lessons = await ref.read(lessonsProvider.future);
              await ref
                  .read(plansProvider)
                  .trainToday(catalogue, lessons.length);
            },
            child: Text(l10n.planAnyway),
          ),
        if (!details)
          TextButton(
            onPressed: () => unawaited(context.push(Routes.plan)),
            child: Text(over ? l10n.planNew : l10n.planOpen),
          ),
      ],
    );
  }
}

/// Offers to make a plan, or shows how today is going.
class PlanCard extends ConsumerWidget {
  const PlanCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return switch (ref.watch(planProvider)) {
      AsyncValue(hasValue: true, value: final progress?) => TodayCard(
        progress: progress,
      ),
      AsyncValue(hasValue: true) => CoachCard(
        title: l10n.planTitle,
        children: [
          Text(l10n.planOffer),
          OutlinedButton.icon(
            onPressed: () => unawaited(context.push(Routes.plan)),
            icon: const Icon(Icons.event_available),
            label: Text(l10n.planMake),
          ),
        ],
      ),
      _ => const SizedBox.shrink(),
    };
  }
}
