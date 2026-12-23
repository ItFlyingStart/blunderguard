/// Goals that reward learning. Progress always follows from the stored
/// results, so nothing can be lost or awarded twice.
enum AchievementGoal {
  firstLesson(1),
  allLessons(17),
  tenMastered(10),
  hundredMastered(100),
  allTopics(20),
  ownMistakesFixed(5),
  comeback(10),
  weekStreak(7),
  gamesReviewed(5);

  const AchievementGoal(this.target);

  final int target;
}

class Achievement {
  const Achievement(this.goal, this.value);

  final AchievementGoal goal;
  final int value;

  bool get earned => value >= goal.target;
}
