import 'package:blunderguard/domain/puzzle.dart';
import 'package:blunderguard/domain/skill.dart';
import 'package:blunderguard/domain/training_plan.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const beginner = PlayerState(rating: 500, lessonsLeft: 5, notationLeft: true);
  const strong = PlayerState(rating: 1900, hasGames: true);

  test('every session fits the time and has something to do', () {
    for (final goal in PlanGoal.values) {
      for (final minutes in PlanChoices.minuteOptions) {
        for (final player in [beginner, strong]) {
          final choices = PlanChoices(goal: goal, minutes: minutes);
          final seen = <Activity>{};
          for (var session = 0; session < 28; session++) {
            final steps = choices.steps(player, session);
            final reason = '$goal $minutes $session: $steps';
            final time = steps.fold(0, (sum, s) => sum + s.activity.minutes);
            expect(steps, isNotEmpty, reason: reason);
            expect(time, lessThanOrEqualTo(minutes), reason: reason);
            expect(time, greaterThanOrEqualTo(minutes - 10), reason: reason);
            final kinds = {for (final step in steps) step.activity};
            expect(kinds, hasLength(steps.length), reason: reason);
            seen.addAll(kinds);
            for (final step in steps) {
              expect('${PlanStep.tryParse('$step')}', '$step');
            }
          }
          expect(seen, contains(Activity.daily));
          if (minutes >= 20) expect(seen, contains(Activity.play));
          if (player == strong) {
            expect(seen, isNot(contains(Activity.lesson)));
            expect(seen, isNot(contains(Activity.notation)));
          } else {
            expect(seen, isNot(contains(Activity.review)));
          }
        }
      }
    }
  });

  test('follows the goal, the level and the weakest pattern', () {
    const choices = PlanChoices(goal: PlanGoal.endgames, minutes: 45);
    final player = PlayerState(
      rating: 1900,
      skills: {
        PuzzleTopic.rookEndgame: Skill.from([false, false, false, false]),
        PuzzleTopic.fork: Skill.from([false, false, false, false, false]),
      },
    );
    final first = choices.steps(player, 0);
    final topic = first.firstWhere((s) => s.activity == Activity.topic);
    expect(topic.topic, PuzzleTopic.rookEndgame);
    final play = first.firstWhere((s) => s.activity == Activity.play);
    expect(play.number, 4);
    expect(beginner.opponentLevel, 1);
  });

  test('keeps the days, also when one is missed', () {
    // The 1st of May 2026 is a Friday.
    final start = DateTime(2026, 5);
    var plan = TrainingPlan(
      choices: const PlanChoices(),
      start: start,
      startRating: 800,
    );
    final friday = DateTime(2026, 5, 1, 9);
    expect(plan.wantsSteps(friday), isTrue);
    plan = plan.withSteps(beginner, friday).finishedToday(friday);
    expect(plan.wantsSteps(friday), isFalse);
    expect(plan.nextSession(friday), DateTime(2026, 5, 4));

    final tuesday = DateTime(2026, 5, 5);
    PlanDay status(int day) => plan.status(DateTime(2026, 5, day), tuesday);
    expect(
      [for (var day = 1; day <= 7; day++) status(day)],
      [
        PlanDay.done,
        PlanDay.rest,
        PlanDay.rest,
        PlanDay.missed,
        PlanDay.rest,
        PlanDay.coming,
        PlanDay.rest,
      ],
    );
    // Wednesday continues with the second session.
    final wednesday = DateTime(2026, 5, 6);
    expect(
      '${plan.withSteps(beginner, wednesday).steps}',
      '${plan.choices.steps(beginner, 1)}',
    );
    expect(plan.week(DateTime(2026, 5, 7)), 1);
    expect(plan.week(DateTime(2026, 5, 8)), 2);
    expect(plan.isOver(DateTime(2026, 5, 28)), isFalse);
    expect(plan.isOver(DateTime(2026, 5, 29)), isTrue);
    expect(plan.wantsSteps(DateTime(2026, 5, 29)), isFalse);
    expect(plan.plannedBefore(DateTime(2026, 7)), 12);

    final saved = TrainingPlan.tryParse(plan.toJson())!;
    expect(saved.toJson(), plan.toJson());
    for (final broken in [null, '', '{}', '[]', '{"days":[9]}']) {
      expect(TrainingPlan.tryParse(broken), isNull);
    }
  });

  test('knows when a step is finished', () {
    const work = DayWork(
      topics: {PuzzleTopic.fork: 5, PuzzleTopic.pin: 4},
      trainer: 10,
      moments: 1,
      games: 1,
    );
    bool finished(String step) => work.finished(PlanStep.tryParse(step)!);
    expect(finished('topic:fork'), isTrue);
    expect(finished('topic:pin'), isFalse);
    // Plans from before the trainer had a number of moves here.
    expect(finished('calculate:3'), isTrue);
    expect(
      const DayWork(trainer: 9).finished(const PlanStep(Activity.calculate)),
      isFalse,
    );
    expect(finished('champions'), isFalse);
    expect(finished('play:2'), isTrue);
    expect(finished('daily'), isFalse);
    expect(PlanStep.tryParse('topic:nonsense'), isNull);
  });
}
