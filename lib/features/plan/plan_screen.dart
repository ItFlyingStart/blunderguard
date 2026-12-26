import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/artwork.dart';
import '../../app/async_view.dart';
import '../../app/providers.dart';
import '../../app/theme.dart';
import '../../data/plan_repository.dart';
import '../../domain/training_plan.dart';
import '../../l10n/app_localizations.dart';
import 'plan_widgets.dart';

/// Proposes a training plan, or shows the one that was chosen.
class PlanScreen extends ConsumerStatefulWidget {
  const PlanScreen({super.key});

  @override
  ConsumerState<PlanScreen> createState() => _PlanScreenState();
}

class _PlanScreenState extends ConsumerState<PlanScreen> {
  /// Whether the current plan is being replaced.
  bool _changing = false;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(AppLocalizations.of(context).planTitle)),
    body: SafeArea(
      child: AsyncView(
        value: ref.watch(planProvider),
        onRetry: () => ref.invalidate(planProvider),
        builder: (progress) => progress == null || _changing
            ? _Proposal(
                current: progress?.plan.choices,
                onStarted: () => setState(() => _changing = false),
              )
            : _Overview(
                progress: progress,
                onChange: () => setState(() => _changing = true),
              ),
      ),
    ),
  );
}

class _Proposal extends ConsumerStatefulWidget {
  const _Proposal({required this.current, required this.onStarted});

  final PlanChoices? current;
  final VoidCallback onStarted;

  @override
  ConsumerState<_Proposal> createState() => _ProposalState();
}

class _ProposalState extends ConsumerState<_Proposal> {
  late PlanChoices _choices = widget.current ?? const PlanChoices();
  PlanLevel _level = PlanLevel.casual;

  /// After this many exercises, results say more than the player's own guess.
  static const _enough = 10;

  Future<void> _start({required bool useLevel}) async {
    if (useLevel) await ref.read(progressProvider).startAt(_level.rating);
    await ref.read(plansProvider).start(_choices);
    if (mounted) widget.onStarted();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AsyncView(
      value: ref.watch(playerStateProvider),
      onRetry: () => ref.invalidate(playerStateProvider),
      builder: (known) {
        final attempts = ref.watch(summaryProvider).value?.attempts ?? 0;
        final guess = attempts < _enough;
        final player = guess
            ? PlayerState(
                rating: _level.rating,
                skills: known.skills,
                lessonsLeft: known.lessonsLeft,
                notationLeft: known.notationLeft,
                hasGames: known.hasGames,
              )
            : known;
        final now = ref.read(clockProvider)();
        final days = [
          for (var i = 0; i < 7; i++)
            DateTime(now.year, now.month, now.day + i),
        ];
        final sessions = days
            .where((day) => _choices.days.contains(day.weekday))
            .toList();
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(l10n.planIntro),
            const SizedBox(height: 16),
            if (guess)
              _Question(
                title: l10n.planLevelQuestion,
                children: [
                  for (final level in PlanLevel.values)
                    ChoiceChip(
                      label: Text(l10n.planLevel(level.name)),
                      selected: level == _level,
                      onSelected: (_) => setState(() => _level = level),
                    ),
                ],
              )
            else
              CoachCard(
                title: l10n.planLevelKnown,
                children: [Text(l10n.planLevelFrom(attempts, known.rating))],
              ),
            const SizedBox(height: 16),
            _Question(
              title: l10n.planGoalQuestion,
              children: [
                for (final goal in PlanGoal.values)
                  ChoiceChip(
                    label: Text(l10n.planGoal(goal.name)),
                    selected: goal == _choices.goal,
                    onSelected: (_) => setState(
                      () => _choices = _choices.copyWith(goal: goal),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            _Question(
              title: l10n.planDaysQuestion,
              children: [
                // The 1st of January 2024 was a Monday.
                for (var day = 1; day <= 7; day++)
                  FilterChip(
                    label: Text(weekdayTitle(context, DateTime(2024, 1, day))),
                    selected: _choices.days.contains(day),
                    onSelected: (on) => setState(() {
                      final days = {..._choices.days};
                      on ? days.add(day) : days.remove(day);
                      _choices = _choices.copyWith(days: days);
                    }),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            _Question(
              title: l10n.planTimeQuestion,
              children: [
                for (final minutes in PlanChoices.minuteOptions)
                  ChoiceChip(
                    label: Text(l10n.planMinutes(minutes)),
                    selected: minutes == _choices.minutes,
                    onSelected: (_) => setState(
                      () => _choices = _choices.copyWith(minutes: minutes),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 24),
            Semantics(
              header: true,
              child: Text(
                l10n.planFirstWeek,
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            const SizedBox(height: 8),
            if (sessions.isEmpty) Text(l10n.planNoDays),
            for (final (index, day) in sessions.indexed) ...[
              CoachCard(
                title: weekdayTitle(context, day),
                children: [
                  for (final step in _choices.steps(player, index))
                    StepTile(step: step, why: index == 0),
                ],
              ),
              const SizedBox(height: 12),
            ],
            Text(l10n.planAdapts),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: sessions.isEmpty
                  ? null
                  : () => unawaited(_start(useLevel: guess)),
              child: Text(l10n.planStart),
            ),
            if (widget.current != null)
              TextButton(
                onPressed: widget.onStarted,
                child: Text(l10n.planKeep),
              ),
          ],
        );
      },
    );
  }
}

class _Question extends StatelessWidget {
  const _Question({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => CoachCard(
    title: title,
    children: [Wrap(spacing: 8, runSpacing: 8, children: children)],
  );
}

class _Overview extends ConsumerWidget {
  const _Overview({required this.progress, required this.onChange});

  final PlanProgress progress;
  final VoidCallback onChange;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final PlanProgress(:plan, :now) = progress;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        TodayCard(progress: progress, details: true),
        const SizedBox(height: 16),
        if (!plan.isOver(now)) ...[
          CoachCard(
            title: l10n.planThisWeek,
            children: [
              for (final day in plan.weekDays(now))
                _DayLine(day: day, status: plan.status(day, now)),
              if (plan
                  .weekDays(now)
                  .any((day) => plan.status(day, now) == PlanDay.missed))
                Text(l10n.planMissed),
            ],
          ),
          const SizedBox(height: 16),
        ],
        CoachCard(
          title: l10n.planGoal(plan.choices.goal.name),
          children: [
            IconLine(
              Icons.event_available,
              l10n.planSessions(plan.done.length),
              color: AppColors.emerald,
            ),
            IconLine(
              Icons.trending_up,
              l10n.planRating(plan.startRating, progress.rating),
              color: AppColors.sky,
            ),
          ],
        ),
        const SizedBox(height: 16),
        OutlinedButton(
          onPressed: onChange,
          child: Text(plan.isOver(now) ? l10n.planNew : l10n.planChange),
        ),
        TextButton(
          onPressed: () => unawaited(_confirmStop(context, ref)),
          child: Text(l10n.planStop),
        ),
      ],
    );
  }

  Future<void> _confirmStop(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        content: Text(l10n.planStopConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.planStop),
          ),
        ],
      ),
    );
    if (confirmed ?? false) await ref.read(plansProvider).stop();
  }
}

class _DayLine extends StatelessWidget {
  const _DayLine({required this.day, required this.status});

  final DateTime day;
  final PlanDay status;

  @override
  Widget build(BuildContext context) {
    final (icon, color) = switch (status) {
      PlanDay.done => (Icons.check, AppColors.emerald),
      PlanDay.today => (Icons.play_arrow, AppColors.gold),
      PlanDay.coming => (Icons.schedule, AppColors.sky),
      PlanDay.missed => (Icons.remove, AppColors.flame),
      PlanDay.rest => (Icons.bedtime_outlined, Colors.blueGrey),
    };
    return IconLine(
      icon,
      '${weekdayTitle(context, day)}: '
      '${AppLocalizations.of(context).planDay(status.name)}',
      color: color,
    );
  }
}
