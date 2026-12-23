import 'package:blunderguard/domain/scheduler.dart';
import 'package:blunderguard/domain/training_rating.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final start = DateTime(2026, 3, 20, 21, 30);
  ReviewState pass(ReviewState? s, DateTime now) =>
      reviewAfter(s, unaided: true, now: now);

  test('spaces unaided successes by 1, 3, 7, 14, 30 and 30 days', () {
    ReviewState? state;
    var now = start;
    final intervals = <int>[];
    for (var i = 0; i < 6; i++) {
      state = pass(state, now);
      intervals.add(state.intervalDays);
      now = state.dueAt;
    }
    expect(intervals, [1, 3, 7, 14, 30, 30]);
    expect(state!.streak, 6);
  });

  test('is due from the start of the day, also across a clock change', () {
    // Clocks go forward on 29 March 2026 in most of Europe.
    final state = pass(
      pass(null, DateTime(2026, 3, 27, 23)),
      DateTime(2026, 3, 28, 8),
    );
    expect(state.dueAt, DateTime(2026, 3, 31));
    expect(state.isDue(DateTime(2026, 3, 30, 23, 59)), isFalse);
    expect(state.isDue(DateTime(2026, 3, 31)), isTrue);
  });

  test('repeating a card at once does not raise the streak', () {
    final first = pass(null, start);
    final again = pass(first, start.add(const Duration(minutes: 5)));
    expect(again, same(first));
  });

  test('any failure brings the card back tomorrow', () {
    var state = pass(null, start);
    state = pass(state, state.dueAt);
    final failed = reviewAfter(
      state,
      unaided: false,
      now: state.lastReviewedAt.add(const Duration(hours: 1)),
    );
    expect(failed.streak, 0);
    expect(failed.intervalDays, 1);
  });

  test('a review dated in the future is due again', () {
    final state = pass(null, DateTime(2030));
    expect(state.isDue(DateTime(2026)), isTrue);
    // A small correction or a flight west must not matter.
    expect(state.isDue(DateTime(2029, 12, 31, 14)), isFalse);
  });

  test('the training rating moves towards results and stays in range', () {
    expect(updateTrainingRating(800, 800, won: true), 820);
    expect(updateTrainingRating(800, 800, won: false), 780);
    expect(
      updateTrainingRating(800, 1400, won: true),
      greaterThan(updateTrainingRating(800, 900, won: true)),
    );
    expect(updateTrainingRating(400, 600, won: false), 400);
  });
}
