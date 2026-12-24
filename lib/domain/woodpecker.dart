import 'dart:convert';
import 'dart:math';

import 'puzzle.dart';

/// How hard the puzzles in a set are, as Lichess ratings.
enum WoodpeckerLevel {
  easy(600, 1000),
  medium(1000, 1400),
  hard(1400, 1800),
  expert(1800, 2100),
  master(2100, 2400);

  const WoodpeckerLevel(this.minRating, this.maxRating);

  final int minRating;
  final int maxRating;

  static WoodpeckerLevel forRating(int rating) => values.lastWhere(
    (level) => rating >= level.minRating,
    orElse: () => easy,
  );
}

/// Days for each round, by the size of the set. Every round takes about half
/// as long as the one before.
const woodpeckerDays = {
  50: [7, 4, 2, 1, 1],
  100: [14, 7, 4, 2, 1, 1],
  200: [28, 14, 7, 4, 2, 1, 1],
};

/// Up to [size] puzzles with the patterns mixed, easiest first.
List<Puzzle> woodpeckerSet(
  Map<PuzzleTopic, List<Puzzle>> byTopic,
  int size,
  Random random,
) {
  final pools = [
    for (final puzzles in byTopic.values) [...puzzles]..shuffle(random),
  ];
  final result = <Puzzle>[];
  while (result.length < size && pools.any((pool) => pool.isNotEmpty)) {
    for (final pool in pools) {
      if (pool.isNotEmpty && result.length < size) {
        result.add(pool.removeLast());
      }
    }
  }
  return result..sort((a, b) => a.rating.compareTo(b.rating));
}

/// The fixed set of puzzles the player repeats.
class WoodpeckerPlan {
  const WoodpeckerPlan({
    required this.id,
    required this.puzzles,
    required this.days,
    required this.starts,
  });

  /// Tells the results of this set from those of earlier ones.
  final int id;
  final List<String> puzzles;
  final List<int> days;

  /// When each round so far was started.
  final List<DateTime> starts;

  /// Without puzzles that an update of the app has removed.
  WoodpeckerPlan keeping(bool Function(String puzzle) exists) => WoodpeckerPlan(
    id: id,
    puzzles: puzzles.where(exists).toList(),
    days: days,
    starts: starts,
  );

  WoodpeckerPlan nextRound(DateTime now) => WoodpeckerPlan(
    id: id,
    puzzles: puzzles,
    days: days,
    starts: [...starts, now],
  );

  String toJson() => jsonEncode({
    'id': id,
    'puzzles': puzzles,
    'days': days,
    'starts': [for (final start in starts) start.millisecondsSinceEpoch],
  });

  /// Null if [text] is not a usable plan.
  static WoodpeckerPlan? tryParse(String text) {
    try {
      final json = jsonDecode(text) as Map<String, dynamic>;
      final plan = WoodpeckerPlan(
        id: json['id'] as int,
        puzzles: (json['puzzles'] as List).cast<String>().toList(),
        days: (json['days'] as List).cast<int>().toList(),
        starts: [
          for (final start in json['starts'] as List)
            DateTime.fromMillisecondsSinceEpoch(start as int),
        ],
      );
      final usable =
          plan.puzzles.isNotEmpty &&
          plan.starts.isNotEmpty &&
          plan.starts.length <= plan.days.length;
      return usable ? plan : null;
    } on FormatException {
      return null;
    } on TypeError {
      return null;
    }
  }
}

typedef WoodpeckerResult = ({bool correct, Duration time});

/// One time through the whole set.
class WoodpeckerRound {
  const WoodpeckerRound({
    required this.number,
    required this.days,
    required this.start,
    required this.size,
    required this.results,
  });

  final int number;
  final int days;
  final DateTime start;
  final int size;

  /// By puzzle id.
  final Map<String, WoodpeckerResult> results;

  int get done => results.length;
  bool get finished => done >= size;
  int get correct => results.values.where((r) => r.correct).length;

  int get secondsEach => results.isEmpty
      ? 0
      : (results.values.fold(0, (sum, r) => sum + r.time.inMilliseconds) /
                results.length /
                1000)
            .round();

  /// Counting today; zero or less when the round is late.
  int daysLeft(DateTime now) {
    // In UTC every day has 24 hours.
    final first = DateTime.utc(start.year, start.month, start.day);
    final today = DateTime.utc(now.year, now.month, now.day);
    return days - today.difference(first).inDays;
  }

  /// Puzzles a day needed to finish in time.
  int perDay(DateTime now) => ((size - done) / max(1, daysLeft(now))).ceil();
}

class WoodpeckerProgress {
  WoodpeckerProgress(
    this.plan,
    Map<(int round, String puzzle), WoodpeckerResult> results,
  ) : rounds = [
        for (final (i, start) in plan.starts.indexed)
          WoodpeckerRound(
            number: i + 1,
            days: plan.days[i],
            start: start,
            size: plan.puzzles.length,
            results: {for (final id in plan.puzzles) id: ?results[(i + 1, id)]},
          ),
      ];

  final WoodpeckerPlan plan;

  /// The rounds started so far.
  final List<WoodpeckerRound> rounds;

  WoodpeckerRound get current => rounds.last;
  bool get complete => current.finished && rounds.length == plan.days.length;

  /// Still to solve in this round.
  List<String> get remaining => [
    for (final id in plan.puzzles)
      if (!current.results.containsKey(id)) id,
  ];

  /// The result on [puzzle] one round ago.
  WoodpeckerResult? previous(String puzzle) =>
      rounds.length < 2 ? null : rounds[rounds.length - 2].results[puzzle];
}
