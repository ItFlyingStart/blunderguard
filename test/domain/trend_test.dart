import 'package:blunderguard/domain/trend.dart';
import 'package:flutter_test/flutter_test.dart';

List<Result> results(Iterable<num> values, {double amount = 1}) => [
  for (final (i, value) in values.indexed)
    (day: DateTime(2026, 1, 1 + i), value: value.toDouble(), amount: amount),
];

/// [right] of every ten are right.
List<int> tens(int count, int right) => [
  for (var i = 0; i < 10 * count; i++) i % 10 < right ? 1 : 0,
];

void main() {
  test('says how many results are still needed', () {
    expect(Trend.of(Measure.puzzles, const []).missing, 60);
    expect(Trend.of(Measure.puzzles, results([1, 2, 3])).missing, 57);
    expect(Trend.of(Measure.memory, results(tens(1, 5))).missing, 10);
    final games = Trend.of(Measure.games, results([1, 2, 3, 4, 5]));
    expect((games.missing, games.direction), (1, null));
    expect(games.points, isEmpty);
  });

  test('fewer mistakes in games is better, more is worse', () {
    Trend games(List<num> mistakes) =>
        Trend.of(Measure.games, results(mistakes, amount: 40));
    final better = games([6, 6, 6, 2, 2, 2]);
    expect(better.direction, Direction.better);
    expect(better.points.first.value, 6);
    expect(better.points.last.value, 2);
    expect(better.points.last.day, DateTime(2026, 1, 6));
    expect(games([2, 2, 2, 6, 6, 6]).direction, Direction.worse);
    expect(games([4, 4, 4, 3, 4, 3]).direction, Direction.same);
    expect(games([0, 0, 0, 0, 0, 0]).direction, Direction.same);
  });

  test('long and short games count by their moves', () {
    final trend = Trend.of(Measure.games, [
      ...results([0, 0], amount: 5),
      ...results([4], amount: 70),
      ...results([1, 1, 1], amount: 40),
    ]);
    expect(trend.points.first.value, 40 * 4 / 80);
  });

  test('finding the level at the start is not improvement', () {
    final settled = [
      for (var i = 0; i < 20; i++) 800 + 30 * i,
      for (var i = 0; i < 40; i++) 1400,
    ];
    final same = Trend.of(Measure.puzzles, results(settled));
    expect((same.direction, same.points.first.value), (Direction.same, 1400));
    final better = Trend.of(
      Measure.puzzles,
      results([...settled, for (var i = 0; i < 20; i++) 1500]),
    );
    expect(better.direction, Direction.better);
  });

  test('a small difference in memory can be luck', () {
    Trend memory(int first, int last) => Trend.of(
      Measure.memory,
      results([...tens(3, first), ...tens(3, last)]),
    );
    expect(memory(5, 6).direction, Direction.same);
    expect(memory(5, 8).direction, Direction.better);
    expect(memory(8, 5).direction, Direction.worse);
    expect(memory(5, 8).points.last.value, 80);
  });

  test('the verdict weighs every measure', () {
    final early = Trend.of(Measure.memory, const []);
    final better = Trend.of(
      Measure.memory,
      results([...tens(3, 4), ...tens(3, 9)]),
    );
    final worse = Trend.of(
      Measure.memory,
      results([...tens(3, 9), ...tens(3, 4)]),
    );
    final same = Trend.of(Measure.memory, results(tens(6, 5)));
    expect(Verdict.of([early]), Verdict.early);
    expect(Verdict.of([early, better, same]), Verdict.better);
    expect(Verdict.of([better, worse]), Verdict.mixed);
    expect(Verdict.of([worse, same]), Verdict.worse);
    expect(Verdict.of([same, early]), Verdict.same);
  });
}
