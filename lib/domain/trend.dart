import 'dart:math';

/// What shows whether a player gets better. The number of exercises and the
/// share solved do not: puzzles get harder as the player does.
enum Measure {
  /// Level of the new puzzles the player can solve. The first puzzles only
  /// find that level, so they are left out.
  puzzles(warmUp: 20, least: 20, most: 20),

  /// Serious mistakes in 40 moves of the player's own games.
  games(least: 3, most: 10, lowerIsBetter: true),

  /// Percentage of earlier exercises solved without help when they came back.
  memory(least: 10, most: 30);

  const Measure({
    required this.least,
    required this.most,
    this.warmUp = 0,
    this.lowerIsBetter = false,
  });

  final int warmUp;

  /// Results needed at the start and again at the end, and how many are used
  /// when there are plenty.
  final int least;
  final int most;
  final bool lowerIsBetter;
}

/// One result: [value] happened in [amount] chances.
typedef Result = ({DateTime day, double value, double amount});

enum Direction { better, same, worse }

/// The player's first results compared with the latest ones.
class Trend {
  const Trend._(this.measure, this.points, this.missing, this.direction);

  factory Trend.of(Measure measure, List<Result> all) {
    final results = all.skip(measure.warmUp).toList();
    final size = min(measure.most, results.length ~/ 2);
    if (size < measure.least) {
      final needed = measure.warmUp + 2 * measure.least;
      return Trend._(measure, const [], needed - all.length, null);
    }
    final first = _Group.of(results.take(size));
    final last = _Group.of(results.skip(results.length - size));
    final change = last.average - first.average;
    final Direction direction;
    if (change.abs() < _luck(measure, first, last) || change == 0) {
      direction = Direction.same;
    } else {
      direction = (change < 0) == measure.lowerIsBetter
          ? Direction.better
          : Direction.worse;
    }
    final scale = switch (measure) {
      Measure.puzzles => 1,
      Measure.games => 40,
      Measure.memory => 100,
    };
    return Trend._(
      measure,
      [
        for (var end = size; end <= results.length; end++)
          (
            day: results[end - 1].day,
            value: scale * _Group.of(results.getRange(end - size, end)).average,
          ),
      ],
      0,
      direction,
    );
  }

  final Measure measure;

  /// Averages of a group of results that moves from the first to the latest.
  /// Empty while there are too few results.
  final List<({DateTime day, double value})> points;

  /// Results still needed for a fair comparison.
  final int missing;

  /// Null while there are too few results.
  final Direction? direction;

  /// A change smaller than this could well be chance.
  static double _luck(Measure measure, _Group a, _Group b) {
    switch (measure) {
      case Measure.puzzles:
        // The level itself goes up and down by about this much.
        return 60;
      case Measure.games:
        // Mistakes are rare events, whose spread is the root of their number.
        return 1.5 *
            sqrt(a.value / pow(a.amount, 2) + b.value / pow(b.amount, 2));
      case Measure.memory:
        final share = (a.value + b.value) / (a.amount + b.amount);
        return 1.5 * sqrt(share * (1 - share) * (1 / a.amount + 1 / b.amount));
    }
  }
}

class _Group {
  const _Group(this.value, this.amount);

  factory _Group.of(Iterable<Result> results) {
    var value = 0.0;
    var amount = 0.0;
    for (final result in results) {
      value += result.value;
      amount += result.amount;
    }
    return _Group(value, amount);
  }

  final double value;
  final double amount;

  double get average => value / amount;
}

enum Verdict {
  early,
  better,
  same,
  mixed,
  worse;

  static Verdict of(Iterable<Trend> trends) {
    final known = {for (final trend in trends) ?trend.direction};
    if (known.isEmpty) return early;
    if (known.contains(Direction.better)) {
      return known.contains(Direction.worse) ? mixed : better;
    }
    return known.contains(Direction.worse) ? worse : same;
  }
}
