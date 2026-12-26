import 'dart:convert';

import 'puzzle.dart';
import 'skill.dart';

/// How well the player says they play, with the puzzle rating to start from.
enum PlanLevel {
  beginner(500),
  casual(800),
  club(1200),
  strong(1700);

  const PlanLevel(this.rating);

  final int rating;
}

/// What the player wants to get better at.
enum PlanGoal {
  allRound([
    Activity.topic,
    Activity.play,
    Activity.calculate,
    Activity.review,
    Activity.champions,
  ]),
  blunders([
    Activity.topic,
    Activity.play,
    Activity.review,
    Activity.calculate,
  ]),
  tactics([
    Activity.topic,
    Activity.woodpecker,
    Activity.calculate,
    Activity.topic,
    Activity.play,
  ]),
  calculation([
    Activity.calculate,
    Activity.champions,
    Activity.calculate,
    Activity.topic,
    Activity.play,
  ]),
  endgames([
    Activity.topic,
    Activity.play,
    Activity.topic,
    Activity.calculate,
    Activity.review,
  ]);

  const PlanGoal(this._rotation);

  /// What the sessions concentrate on, one after another.
  final List<Activity> _rotation;

  Iterable<PuzzleTopic> get _topics => PuzzleTopic.values.where(
    (topic) => switch (this) {
      blunders => topic.group == TopicGroup.safety,
      tactics =>
        topic.group == TopicGroup.tactics || topic.group == TopicGroup.mate,
      endgames => topic.group == TopicGroup.endgame,
      allRound || calculation => true,
    },
  );
}

enum Activity {
  daily(10),
  notation(5),
  lesson(5),
  topic(10),
  calculate(10),
  woodpecker(15),
  champions(15),
  play(20),
  review(10);

  const Activity(this.minutes);

  final int minutes;
}

/// One thing to do in a session.
class PlanStep {
  const PlanStep(this.activity, {this.topic, this.number = 0});

  /// Null when [text] was not written by [toString].
  static PlanStep? tryParse(String text) {
    final [name, ...rest] = text.split(':');
    final activity = Activity.values.asNameMap()[name];
    final topic = PuzzleTopic.values.asNameMap()[rest.firstOrNull];
    final number = int.tryParse(rest.firstOrNull ?? '') ?? 0;
    if (activity == null || (activity == Activity.topic && topic == null)) {
      return null;
    }
    return PlanStep(activity, topic: topic, number: number);
  }

  final Activity activity;
  final PuzzleTopic? topic;

  /// How many moves to calculate, or the level of the opponent.
  final int number;

  @override
  String toString() => '${activity.name}:${topic?.name ?? number}';
}

/// What a plan has to know about the player.
class PlayerState {
  const PlayerState({
    required this.rating,
    this.skills = const {},
    this.lessonsLeft = 0,
    this.notationLeft = false,
    this.hasGames = false,
  });

  final int rating;
  final Map<PuzzleTopic, Skill> skills;
  final int lessonsLeft;
  final bool notationLeft;
  final bool hasGames;

  int get _movesAhead => switch (rating) {
    < 1000 => 2,
    < 1500 => 3,
    _ => 4,
  };

  int get opponentLevel => switch (rating) {
    < 800 => 1,
    < 1300 => 2,
    < 1700 => 3,
    < 2000 => 4,
    < 2300 => 5,
    _ => 6,
  };
}

/// What the player wants.
class PlanChoices {
  const PlanChoices({
    this.goal = PlanGoal.allRound,
    this.days = const {DateTime.monday, DateTime.wednesday, DateTime.friday},
    this.minutes = 20,
  });

  static const minuteOptions = [10, 20, 30, 45];

  final PlanGoal goal;

  /// Days of the week, as in [DateTime.weekday].
  final Set<int> days;
  final int minutes;

  PlanChoices copyWith({PlanGoal? goal, Set<int>? days, int? minutes}) =>
      PlanChoices(
        goal: goal ?? this.goal,
        days: days ?? this.days,
        minutes: minutes ?? this.minutes,
      );

  /// What to do in a session, which is the first one when [session] is 0.
  ///
  /// A session has one main part that follows the goal, and what is left of
  /// the time goes to the daily exercises and to lessons.
  List<PlanStep> steps(PlayerState player, int session) {
    final rotation = goal._rotation;
    final short = minutes <= Activity.daily.minutes;
    // A short session is either the daily exercises or something else.
    final at = short ? session ~/ 2 : session;
    final main = _possible(rotation[at % rotation.length], player);
    final daily = short
        ? session.isEven || main.minutes > minutes
        : main.minutes > minutes ||
              minutes - main.minutes >= Activity.daily.minutes;
    final chosen = <Activity>[];
    var left = minutes;
    void add(Activity activity) {
      if (activity.minutes > left || chosen.contains(activity)) return;
      chosen.add(activity);
      left -= activity.minutes;
    }

    if (daily) add(Activity.daily);
    add(main);
    if (player.notationLeft && player.rating < 1000 && session.isEven) {
      add(Activity.notation);
    }
    if (player.lessonsLeft > 0) add(Activity.lesson);
    for (var i = 1; i < rotation.length; i++) {
      add(_possible(rotation[(at + i) % rotation.length], player));
    }
    // Learn first, and end with a game or its review.
    chosen.sort((a, b) => a.index.compareTo(b.index));
    return [for (final activity in chosen) _step(activity, player, at)];
  }

  static Activity _possible(Activity activity, PlayerState player) =>
      activity == Activity.review && !player.hasGames
      ? Activity.play
      : activity;

  PlanStep _step(Activity activity, PlayerState player, int session) {
    switch (activity) {
      case Activity.topic:
        // The weakest patterns come first and most often.
        final topics = planTopics({
          for (final topic in goal._topics)
            topic: player.skills[topic] ?? Skill.unknown,
        }, 6);
        return PlanStep(activity, topic: topics[session % topics.length]);
      case Activity.calculate:
        return PlanStep(activity, number: player._movesAhead);
      case Activity.play:
        return PlanStep(activity, number: player.opponentLevel);
      default:
        return PlanStep(activity);
    }
  }
}

/// What the player did on one day.
class DayWork {
  const DayWork({
    this.dailyFinished = false,
    this.topics = const {},
    this.lengths = const [],
    this.lessons = 0,
    this.notation = 0,
    this.woodpecker = 0,
    this.moments = 0,
    this.games = 0,
    this.reviews = 0,
  });

  final bool dailyFinished;
  final Map<PuzzleTopic, int> topics;

  /// The number of moves in each puzzle.
  final List<int> lengths;
  final int lessons;
  final int notation;
  final int woodpecker;
  final int moments;
  final int games;

  /// Games analysed and own mistakes practised.
  final int reviews;

  bool finished(PlanStep step) => switch (step.activity) {
    Activity.daily => dailyFinished,
    Activity.notation => notation > 0,
    Activity.lesson => lessons > 0,
    Activity.topic => (topics[step.topic] ?? 0) >= 5,
    Activity.calculate => lengths.where((n) => n >= step.number).length >= 3,
    Activity.woodpecker => woodpecker >= 5,
    Activity.champions => moments >= 2,
    Activity.play => games > 0,
    Activity.review => reviews > 0,
  };
}

enum PlanDay { rest, done, missed, today, coming }

DateTime _date(DateTime time) => DateTime(time.year, time.month, time.day);

/// Four weeks of training that the player agreed to.
class TrainingPlan {
  const TrainingPlan({
    required this.choices,
    required this.start,
    required this.startRating,
    this.done = const {},
    this.day,
    this.steps = const [],
  });

  /// Null when there is no plan, or when it cannot be read.
  static TrainingPlan? tryParse(String? text) {
    try {
      final json = jsonDecode(text!) as Map<String, dynamic>;
      DateTime date(Object? text) => DateTime.parse(text! as String);
      final days = {...(json['days'] as List).cast<int>()};
      final minutes = json['minutes'] as int;
      if (days.isEmpty ||
          days.any((day) => day < 1 || day > 7) ||
          !PlanChoices.minuteOptions.contains(minutes)) {
        return null;
      }
      return TrainingPlan(
        choices: PlanChoices(
          goal: PlanGoal.values.byName(json['goal'] as String),
          days: days,
          minutes: minutes,
        ),
        start: date(json['start']),
        startRating: json['startRating'] as int,
        done: {for (final day in json['done'] as List) date(day)},
        day: json['day'] == null ? null : date(json['day']),
        steps: [
          for (final step in json['steps'] as List)
            ?PlanStep.tryParse(step as String),
        ],
      );
    } on Object {
      return null;
    }
  }

  static const weeks = 4;

  final PlanChoices choices;
  final DateTime start;
  final int startRating;

  /// The days on which a whole session was finished.
  final Set<DateTime> done;

  /// The day that [steps] were made for. They stay the same all day, whatever
  /// the player learns meanwhile.
  final DateTime? day;
  final List<PlanStep> steps;

  /// Calendar days since the start, however long those days were.
  int _dayNumber(DateTime now) => DateTime.utc(
    now.year,
    now.month,
    now.day,
  ).difference(DateTime.utc(start.year, start.month, start.day)).inDays;

  /// From 1 to [weeks].
  int week(DateTime now) => (_dayNumber(now) ~/ 7 + 1).clamp(1, weeks);

  bool isOver(DateTime now) => _dayNumber(now) >= weeks * 7;

  bool _isSession(DateTime day) =>
      choices.days.contains(day.weekday) &&
      _dayNumber(day) >= 0 &&
      !isOver(day);

  bool hasStepsFor(DateTime now) => day == _date(now) && steps.isNotEmpty;

  bool wantsSteps(DateTime now) => !hasStepsFor(now) && _isSession(now);

  /// How [day] went or will go, seen from [now].
  PlanDay status(DateTime day, DateTime now) {
    final date = _date(day);
    final today = _date(now);
    if (done.contains(date)) return PlanDay.done;
    if (date == today && (hasStepsFor(now) || _isSession(now))) {
      return PlanDay.today;
    }
    if (!_isSession(date)) return PlanDay.rest;
    return date.isBefore(today) ? PlanDay.missed : PlanDay.coming;
  }

  /// The seven days of the plan's week that contains [now].
  List<DateTime> weekDays(DateTime now) => [
    for (var i = 0; i < 7; i++)
      DateTime(start.year, start.month, start.day + (week(now) - 1) * 7 + i),
  ];

  /// The next day with a session after today, if the plan has one.
  DateTime? nextSession(DateTime now) {
    for (var i = 1; i <= 7; i++) {
      final day = DateTime(now.year, now.month, now.day + i);
      if (_isSession(day)) return day;
    }
    return null;
  }

  /// Sessions planned until now, without today.
  int plannedBefore(DateTime now) {
    var count = 0;
    for (var i = 0; i < _dayNumber(now); i++) {
      final day = DateTime(start.year, start.month, start.day + i);
      if (_isSession(day)) count++;
    }
    return count;
  }

  /// A missed day skips nothing: the next session continues after the last one
  /// that was finished.
  TrainingPlan withSteps(PlayerState player, DateTime now) =>
      _copy(day: _date(now), steps: choices.steps(player, done.length));

  TrainingPlan finishedToday(DateTime now) =>
      _copy(done: {...done, _date(now)});

  TrainingPlan _copy({
    Set<DateTime>? done,
    DateTime? day,
    List<PlanStep>? steps,
  }) => TrainingPlan(
    choices: choices,
    start: start,
    startRating: startRating,
    done: done ?? this.done,
    day: day ?? this.day,
    steps: steps ?? this.steps,
  );

  String toJson() {
    String text(DateTime day) => day.toIso8601String().substring(0, 10);
    return jsonEncode({
      'goal': choices.goal.name,
      'days': choices.days.toList()..sort(),
      'minutes': choices.minutes,
      'start': text(start),
      'startRating': startRating,
      'done': [for (final day in done) text(day)],
      'day': day == null ? null : text(day!),
      'steps': [for (final step in steps) '$step'],
    });
  }
}
