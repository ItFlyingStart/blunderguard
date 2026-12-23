/// Days until the next review after 1, 2, 3, … unaided successes in a row.
const reviewIntervals = [1, 3, 7, 14, 30];

/// Unaided successes in a row before a card counts as mastered.
const masteredStreak = 3;

class ReviewState {
  const ReviewState({
    required this.streak,
    required this.intervalDays,
    required this.lastReviewedAt,
    required this.dueAt,
  });

  final int streak;
  final int intervalDays;
  final DateTime lastReviewedAt;
  final DateTime dueAt;

  bool isDue(DateTime now) =>
      !now.isBefore(dueAt) ||
      // The clock was ahead when this was reviewed, so the date is wrong.
      lastReviewedAt.isAfter(now.add(const Duration(days: 1)));
}

/// The schedule after an attempt. Extra practice before the due date cannot
/// raise the streak, but a failure always brings the card back tomorrow.
ReviewState reviewAfter(
  ReviewState? previous, {
  required bool unaided,
  required DateTime now,
}) {
  if (unaided && previous != null && !previous.isDue(now)) return previous;
  final streak = unaided ? (previous?.streak ?? 0) + 1 : 0;
  final index = streak == 0 ? 0 : streak - 1;
  final days = reviewIntervals[index.clamp(0, reviewIntervals.length - 1)];
  return ReviewState(
    streak: streak,
    intervalDays: days,
    lastReviewedAt: now,
    // Cards fall due at the start of a day, not at the hour of the last review.
    dueAt: DateTime(now.year, now.month, now.day + days),
  );
}
