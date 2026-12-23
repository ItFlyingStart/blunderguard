import 'dart:convert';

import 'package:dartchess/dartchess.dart';

enum LessonSection { threats, middlegame, endgame, review, traps }

/// A text in every app language.
class LocalizedText {
  LocalizedText.fromJson(Map<String, dynamic> json)
    : _texts = json.cast<String, String>();

  final Map<String, String> _texts;

  Set<String> get languages => _texts.keys.toSet();

  /// Falls back to English.
  String forLanguage(String code) => _texts[code] ?? _texts['en']!;
}

/// What counts as solving a lesson step.
enum LessonGoal {
  /// Play one of [LessonStep.accept].
  move,

  /// Give checkmate, in any way.
  mate,

  /// Leave the opponent without a mate in one.
  stopMate,

  /// Nothing to solve: [LessonStep.line] is played out.
  watch,
}

enum LessonAnswer { solved, alsoWorks, wrong }

/// What a step teaches as fact. Checked by tool/content/verify_lessons.dart.
enum LessonClaim {
  win,
  draw,
  best,

  /// About as good as any other move, even against the best reply.
  sound,
}

class LessonStep {
  LessonStep.fromJson(Map<String, dynamic> json)
    : fen = json['fen'] as String,
      goal = LessonGoal.values.byName(json['goal'] as String),
      claim = switch (json['claim']) {
        final String name => LessonClaim.values.byName(name),
        _ => null,
      },
      accept = [...?(json['accept'] as List<dynamic>?)?.cast<String>()],
      alsoWorks = [...?(json['alsoWorks'] as List<dynamic>?)?.cast<String>()],
      line = [...?(json['line'] as List<dynamic>?)?.cast<String>()],
      text = LocalizedText.fromJson(json['text'] as Map<String, dynamic>),
      success = switch (json['success']) {
        final Map<String, dynamic> text => LocalizedText.fromJson(text),
        _ => null,
      };

  final String fen;
  final LessonGoal goal;
  final LessonClaim? claim;
  final List<String> accept;

  /// Moves that reach the same result without the lesson's idea. The player
  /// should hear that they are right, and be asked to find the idea too.
  final List<String> alsoWorks;
  final List<String> line;
  final LocalizedText text;

  /// Shown after a correct answer. Null only for [LessonGoal.watch].
  final LocalizedText? success;

  Position get position => Chess.fromSetup(Setup.parseFen(fen));

  LessonAnswer judge(Move move) {
    final position = this.position;
    if (!position.isLegal(move)) return LessonAnswer.wrong;
    final solved = switch (goal) {
      LessonGoal.move => accept.contains(move.uci),
      LessonGoal.mate => position.play(move).isCheckmate,
      LessonGoal.stopMate => !hasMateInOne(position.play(move)),
      LessonGoal.watch => false,
    };
    if (solved) return LessonAnswer.solved;
    return alsoWorks.contains(move.uci)
        ? LessonAnswer.alsoWorks
        : LessonAnswer.wrong;
  }
}

class Lesson {
  Lesson.fromJson(Map<String, dynamic> json)
    : id = json['id'] as String,
      section = LessonSection.values.byName(json['section'] as String),
      title = LocalizedText.fromJson(json['title'] as Map<String, dynamic>),
      rule = LocalizedText.fromJson(json['rule'] as Map<String, dynamic>),
      steps = [
        for (final step in json['steps'] as List<dynamic>)
          LessonStep.fromJson(step as Map<String, dynamic>),
      ];

  final String id;
  final LessonSection section;
  final LocalizedText title;

  /// The one sentence to remember.
  final LocalizedText rule;
  final List<LessonStep> steps;

  static List<Lesson> parseAll(String json) => [
    for (final lesson in jsonDecode(json) as List<dynamic>)
      Lesson.fromJson(lesson as Map<String, dynamic>),
  ];
}

/// Every legal move, with each promotion choice listed separately.
Iterable<NormalMove> legalMoves(Position position) sync* {
  for (final MapEntry(key: from, value: targets)
      in position.legalMoves.entries) {
    for (final to in targets.squares) {
      final promotes =
          position.board.roleAt(from) == Role.pawn &&
          (to.rank == Rank.first || to.rank == Rank.eighth);
      if (promotes) {
        for (final role in [Role.queen, Role.rook, Role.bishop, Role.knight]) {
          yield NormalMove(from: from, to: to, promotion: role);
        }
      } else {
        yield NormalMove(from: from, to: to);
      }
    }
  }
}

bool hasMateInOne(Position position) =>
    legalMoves(position).any((move) => position.play(move).isCheckmate);
