import 'dart:convert';

class Puzzle {
  final String id, fen, answer, title, explanation;
  const Puzzle(this.id, this.fen, this.answer, this.title, this.explanation);
}

const puzzles = [
  Puzzle('mate1', '7k/8/5KQ1/8/8/8/8/8 w - - 0 1', 'g6g7',
      'Queen and king', 'The queen checks on g7. Your king on f6 protects her and covers g7.'),
  Puzzle('mate2', '7k/5Q2/6K1/8/8/8/8/8 w - - 0 1', 'f7f8',
      'Close the escape', 'The queen checks along the eighth rank. Your king covers g7 and h7.'),
];

class Review {
  final int successes;
  final int dueMillis;
  const Review(this.successes, this.dueMillis);
  Map<String, dynamic> toJson() => {'successes': successes, 'due': dueMillis};
  factory Review.fromJson(Map<String, dynamic> j) =>
      Review(j['successes'] as int, j['due'] as int);
}

// Simple, transparent interval ladder; a failed recall resets to tomorrow.
Review schedule(Review? previous, bool correct, DateTime now) {
  final successes = correct ? (previous?.successes ?? 0) + 1 : 0;
  const days = [1, 3, 7, 14, 30];
  final index = successes == 0 ? 0 : (successes - 1).clamp(0, days.length - 1);
  return Review(successes, now.add(Duration(days: days[index])).millisecondsSinceEpoch);
}

Map<String, Review> decodeReviews(String? raw) {
  if (raw == null) return {};
  try {
    final map = jsonDecode(raw) as Map<String, dynamic>;
    return map.map((k, v) => MapEntry(k, Review.fromJson(v as Map<String, dynamic>)));
  } catch (_) {
    return {};
  }
}
