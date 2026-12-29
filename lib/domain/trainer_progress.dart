import 'dart:math';

import 'trainer_lesson.dart';

/// Lessons in a normal session.
const trainerSessionSize = 10;

/// Days until a missed lesson returns, longer after every success.
const trainerIntervals = [1, 3, 7, 21];

/// Wins in a row, on different lessons, after which an endgame is learned.
const trainerWins = 3;

/// One try at a lesson.
class TrainerResult {
  const TrainerResult({
    required this.lesson,
    required this.at,
    required this.right,
    this.hint = false,
  });

  final TrainerEntry lesson;
  final DateTime at;
  final bool right;
  final bool hint;

  /// With a hint a lesson is half right.
  double get score => !right
      ? 0
      : hint
      ? 0.5
      : 1;
}

double _score(Iterable<TrainerResult> results) =>
    results.fold(0, (sum, result) => sum + result.score);

/// Where the player is, worked out from all earlier [TrainerResult]s.
class TrainerProgress {
  /// [results] must be in the order in which they happened. The stages up to
  /// [start] are open from the beginning.
  TrainerProgress(
    List<TrainerResult> results, {
    TrainerStage start = TrainerStage.crawl,
    this.reported = const {},
  }) {
    _findStage(results, start);
    final first = <TrainerStage, List<TrainerResult>>{};
    for (final result in results) {
      final (:id, :stage, :type, difficulty: _) = result.lesson;
      if (_seen.containsKey(id)) {
        _review(result);
      } else {
        (first[stage] ??= []).add(result);
        if (!result.right) _missed[id] = (step: 0, due: _in(1, result.at));
      }
      _seen[id] = result.at;
      if (stage == TrainerStage.endgames && !learned.contains(type)) {
        final wins = _wins[type] ??= {};
        if (!result.right) {
          wins.clear();
        } else if (!result.hint) {
          wins.add(id);
        }
        if (wins.length == trainerWins) learned.add(type);
      }
    }
    for (final MapEntry(key: stage, value: results) in first.entries) {
      _levels[stage] = _level(results);
    }
  }

  /// Lessons that the player does not want to see again.
  final Set<String> reported;

  /// The hardest stage that is open.
  late final TrainerStage stage;

  /// Training days in a row that count towards the next stage.
  late final int goodDays;

  static const daysToPass = 2;
  static const rightToPass = 8;

  /// Endgames that were won often enough.
  final learned = <TrainerType>{};
  final _wins = <TrainerType, Set<String>>{};
  final _levels = <TrainerStage, int>{};

  /// When each lesson was last tried.
  final _seen = <String, DateTime>{};
  final _missed = <String, ({int step, DateTime due})>{};

  bool isOpen(TrainerStage stage) => stage.index <= this.stage.index;
  bool isTypeOpen(TrainerType type) =>
      type.opensWith != null && isOpen(type.opensWith!);

  /// From 1 to 10.
  int level(TrainerStage stage) => _levels[stage] ?? 1;

  /// Wins in a row, up to [trainerWins].
  int wins(TrainerType type) =>
      learned.contains(type) ? trainerWins : _wins[type]?.length ?? 0;

  bool wasSeen(String id) => _seen.containsKey(id);

  /// Missed lessons to repeat now, the longest overdue first.
  List<String> due(DateTime now) => [
    for (final MapEntry(:key, :value)
        in _missed.entries.toList()
          ..sort((a, b) => a.value.due.compareTo(b.value.due)))
      if (!now.isBefore(value.due) && !reported.contains(key)) key,
  ];

  static DateTime _date(DateTime time) =>
      DateTime(time.year, time.month, time.day);
  static DateTime _in(int days, DateTime from) =>
      DateTime(from.year, from.month, from.day + days);

  /// A stage never closes again.
  void _findStage(List<TrainerResult> results, TrainerStage start) {
    final days = <DateTime, List<TrainerResult>>{};
    for (final result in results) {
      (days[_date(result.at)] ??= []).add(result);
    }
    var open = start;
    var good = 0;
    for (final day in days.values) {
      // Too little to judge, and no reason to start over either.
      if (day.length < trainerSessionSize || open == TrainerStage.path.last) {
        continue;
      }
      final last = day.sublist(day.length - trainerSessionSize);
      final passed =
          _score(last) >= rightToPass &&
          last.where((result) => result.lesson.stage == open).length >= 4;
      good = passed ? good + 1 : 0;
      if (good == daysToPass) {
        open = TrainerStage.values[open.index + 1];
        good = 0;
      }
    }
    stage = open;
    goodDays = good;
  }

  void _review(TrainerResult result) {
    final id = result.lesson.id;
    final missed = _missed[id];
    if (!result.right) {
      _missed[id] = (step: 0, due: _in(1, result.at));
    } else if (missed != null && !result.at.isBefore(missed.due)) {
      // Half right: try once more after the same time.
      final step = result.hint ? missed.step : missed.step + 1;
      if (step == trainerIntervals.length) {
        _missed.remove(id);
      } else {
        _missed[id] = (step: step, due: _in(trainerIntervals[step], result.at));
      }
    }
  }

  /// One harder after 8 of the last 10 right, one easier after fewer than 5.
  static int _level(List<TrainerResult> results) {
    var level = 1;
    var last = <TrainerResult>[];
    for (final result in results) {
      last.add(result);
      if (last.length > 10) last.removeAt(0);
      if (last.length < 10) continue;
      final score = _score(last);
      if (score >= 8 || score < 5) {
        level = (level + (score < 5 ? -1 : 1)).clamp(1, 10);
        last = [];
      }
    }
    return level;
  }
}

/// Chooses lessons that fit the player.
class TrainerPicker {
  TrainerPicker(this.progress, this._entries, this._random);

  final TrainerProgress progress;
  final List<TrainerEntry> _entries;
  final Random _random;
  final _chosen = <String>{};

  /// Up to three reviews, two lessons from an earlier stage, one endgame, and
  /// the rest from the current stage.
  List<String> session(DateTime now) {
    final due = progress.due(now).take(3).toList();
    _chosen.addAll(due);
    final earlier = [
      for (final stage in TrainerStage.path)
        if (stage.index < progress.stage.index) stage,
    ];
    final warmUp = earlier.isEmpty
        ? const <String>[]
        : ofStage(earlier[_random.nextInt(earlier.length)], 2);
    final endgame = _endgame();
    final room =
        trainerSessionSize - due.length - warmUp.length - endgame.length;
    return [...due, ...warmUp, ...ofStage(progress.stage, room), ...endgame];
  }

  /// The first endgame that still has to be learned, or any after that.
  List<String> _endgame() {
    final open = TrainerType.endgames.where(progress.isTypeOpen).toList();
    if (open.isEmpty) return const [];
    final type =
        open.where((type) => !progress.learned.contains(type)).firstOrNull ??
        open[_random.nextInt(open.length)];
    return ofType(type, 1);
  }

  List<String> ofType(TrainerType type, int count) =>
      _pick(_entries.where((entry) => entry.type == type), count);

  /// Mixes the types that fit the player's level.
  List<String> ofStage(TrainerStage stage, int count) =>
      _pick(_entries.where((entry) => entry.stage == stage), count);

  List<String> _pick(Iterable<TrainerEntry> entries, int count) {
    final pools = <TrainerType, List<TrainerEntry>>{};
    for (final entry in entries) {
      if (progress.reported.contains(entry.id)) continue;
      (pools[entry.type] ??= []).add(entry);
    }
    if (pools.isEmpty) return const [];
    final level = progress.level(entries.first.stage);
    int distance(TrainerEntry entry) => (entry.difficulty - level).abs();
    bool isNew(TrainerEntry entry) =>
        !progress.wasSeen(entry.id) && !_chosen.contains(entry.id);
    final types = pools.keys.toList()..shuffle(_random);
    final near = [
      for (final type in types)
        if (pools[type]!.any((e) => isNew(e) && distance(e) <= 2)) type,
    ];
    final order = near.isEmpty ? types : near;
    final result = <String>[];
    for (var i = 0; result.length < count && i < count * 4; i++) {
      final pool = pools[order[i % order.length]]!;
      final fresh = pool.where(isNew).toList();
      // Nothing returns by chance until everything of its kind was seen.
      final from = fresh.isNotEmpty
          ? fresh
          : pool.where((e) => !_chosen.contains(e.id)).toList();
      if (from.isEmpty) continue;
      final best = from.map(distance).reduce(min);
      final closest = from.where((e) => distance(e) == best).toList();
      final id = closest[_random.nextInt(closest.length)].id;
      _chosen.add(id);
      result.add(id);
    }
    return result;
  }
}
