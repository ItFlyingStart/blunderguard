import 'dart:math';

/// How well a pattern is recognised, from results in the order they happened.
class Skill {
  const Skill({required this.score, required this.evidence});

  /// Recent results count most. One good and one bad result are assumed at the
  /// start, so a few attempts cannot give an extreme score.
  factory Skill.from(List<bool> results) {
    var good = 1.0;
    var total = 2.0;
    for (final (i, result) in results.indexed) {
      final weight = pow(_memory, results.length - 1 - i).toDouble();
      total += weight;
      if (result) good += weight;
    }
    return Skill(score: good / total, evidence: results.length);
  }

  static const unknown = Skill(score: 0.5, evidence: 0);
  static const _memory = 0.9;

  /// From 0 to 1.
  final double score;
  final int evidence;

  bool get isWeak => evidence >= 3 && score < 0.45;
  bool get isStrong => evidence >= 3 && score > 0.7;
}

/// Divides [count] exercises over topics, given in order of preference for
/// equal scores. Weak ones come first and can come back.
List<T> planTopics<T>(Map<T, Skill> skills, int count) {
  final picked = {for (final topic in skills.keys) topic: 0};
  final plan = <T>[];
  while (plan.length < count && skills.isNotEmpty) {
    double need(T topic) =>
        pow(1 - skills[topic]!.score, 2) / (1 + picked[topic]!);
    final next = skills.keys.reduce((a, b) => need(b) > need(a) ? b : a);
    picked[next] = picked[next]! + 1;
    plan.add(next);
  }
  return plan;
}
