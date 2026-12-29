import 'package:dartchess/dartchess.dart';

import 'engine_rules.dart';
import 'puzzle.dart';

/// The steps of the calculation trainer. The names are stored in the catalogue
/// and in the settings.
enum TrainerStage {
  crawl,
  walk,
  run,
  longWalk,
  longRun,
  runFaster,

  /// Trained beside the other stages; its types open one after another.
  endgames;

  /// The stages that follow each other.
  static final path = values.sublist(0, endgames.index);
}

enum TrainerType {
  squareColour,
  sameColour,
  knightJumps,
  slidePath,
  knightRoute,
  trackPieces,
  mateIn1,
  loosePieces,
  freePiece,
  findChecks,
  twoMoves,
  longLine,
  compare,
  timedTactic,
  twoRooks(TrainerStage.walk),
  kingQueen(TrainerStage.walk),
  kingRook(TrainerStage.run),
  ruleOfSquare(TrainerStage.run),
  kingPawnWin(TrainerStage.longWalk),
  kingPawnHold(TrainerStage.longWalk),
  lucena(TrainerStage.longRun),
  philidor(TrainerStage.longRun);

  const TrainerType([this.opensWith]);

  /// For endgames: the stage that also opens this type.
  final TrainerStage? opensWith;

  static final endgames = [
    for (final type in values)
      if (type.opensWith != null) type,
  ];
}

/// How much the frozen board shows of the moves entered so far.
enum TrainerAid { trailsAndGhosts, ghosts, text, none }

/// What the trainer has to know to choose a lesson.
typedef TrainerEntry = ({
  String id,
  TrainerStage stage,
  TrainerType type,
  int difficulty,
});

sealed class TrainerAnswer {
  const TrainerAnswer();

  static TrainerAnswer _fromJson(Map<String, dynamic> json) {
    List<String> texts(String key) =>
        (json[key] as List<dynamic>? ?? const []).cast<String>();
    Square square(String key) => Square.fromName(json[key] as String);
    return switch (json['mode']) {
      'choice' => ChoiceAnswer(texts('accept').toSet()),
      'squares' => SquaresAnswer(texts('accept').map(Square.fromName).toSet()),
      'moves' => MovesAnswer(texts('accept').toSet()),
      'route' => RouteAnswer(
        from: square('from'),
        to: square('to'),
        hops: json['hops'] as int,
        example: texts('example').map(Square.fromName).toList(),
      ),
      'line' => LineAnswer(texts('uci'), texts('finalAccept').toSet()),
      'play' => PlayAnswer(
        win: json['goal'] == 'win',
        firstMoves: texts('firstMoves').toSet(),
        firstMovesComplete: json['firstMovesComplete'] as bool,
        parMoves: json['parMoves'] as int?,
        sample: texts('sampleLine'),
      ),
      final mode => throw FormatException('Unknown answer', mode),
    };
  }
}

class ChoiceAnswer extends TrainerAnswer {
  const ChoiceAnswer(this.accept);
  final Set<String> accept;

  bool isRight(String choice) => accept.contains(choice);
}

class SquaresAnswer extends TrainerAnswer {
  const SquaresAnswer(this.accept);
  final Set<Square> accept;

  bool isRight(Set<Square> squares) =>
      squares.length == accept.length && accept.containsAll(squares);
}

class MovesAnswer extends TrainerAnswer {
  const MovesAnswer(this.accept);

  /// In UCI notation.
  final Set<String> accept;

  bool isRight(Set<String> moves) =>
      moves.length == accept.length && accept.containsAll(moves);
}

/// A way for a knight, of which [example] is one of several.
class RouteAnswer extends TrainerAnswer {
  const RouteAnswer({
    required this.from,
    required this.to,
    required this.hops,
    required this.example,
  });

  final Square from;
  final Square to;
  final int hops;
  final List<Square> example;

  /// Whether [landings], without the start, is a shortest way.
  bool isRight(List<Square> landings) {
    if (landings.length != hops || landings.last != to) return false;
    var at = from;
    for (final next in landings) {
      if (!knightAttacks(at).has(next)) return false;
      at = next;
    }
    return true;
  }
}

/// Moves to enter without seeing them: the player's and the replies in turn.
class LineAnswer extends TrainerAnswer {
  const LineAnswer(this.moves, this.finalAccept);

  /// In UCI notation, starting and ending with the player.
  final List<String> moves;

  /// Every last move that is right.
  final Set<String> finalAccept;
}

/// A position to play out against the computer.
class PlayAnswer extends TrainerAnswer {
  const PlayAnswer({
    required this.win,
    required this.firstMoves,
    required this.firstMovesComplete,
    required this.parMoves,
    required this.sample,
  });

  /// Whether to win, instead of holding a draw.
  final bool win;

  /// First moves that keep the result.
  final Set<String> firstMoves;

  /// Whether every other first move is a mistake.
  final bool firstMovesComplete;

  /// The number of moves with best play, if that is known.
  final int? parMoves;
  final List<String> sample;
}

/// Best first in every lesson.
enum CandidateGrade { green, yellow, red }

/// A first move that was looked at, and why it is good or bad.
class TrainerCandidate {
  const TrainerCandidate({
    required this.move,
    required this.san,
    required this.grade,
    required this.line,
    required this.because,
  });

  factory TrainerCandidate.fromJson(Map<String, dynamic> json) =>
      TrainerCandidate(
        move: json['move'] as String,
        san: json['san'] as String,
        grade: CandidateGrade.values.byName(json['colour'] as String),
        line: json['line'] as String,
        because: json['because'] as String,
      );

  final String move;
  final String san;
  final CandidateGrade grade;

  /// In normal notation. Move numbers count from the player's first move.
  final String line;
  final String because;

  /// The moves of [line] from [start].
  List<Move> movesFrom(Position start) {
    final moves = <Move>[];
    var position = start;
    for (final word in line.split(' ')) {
      final san = word.replaceFirst(RegExp(r'^\d+\.+'), '');
      final move = position.parseSan(san);
      if (move == null) throw FormatException('Illegal move $san', line);
      moves.add(move);
      position = position.play(move);
    }
    return moves;
  }
}

/// An exercise of the calculation trainer. Its texts are in English; see
/// `trainerDutch`.
class TrainerLesson {
  const TrainerLesson({
    required this.id,
    required this.stage,
    required this.type,
    required this.answer,
    this.aid = TrainerAid.none,
    this.position,
    this.side = Side.white,
    this.prompt = '',
    this.hint = '',
    this.choices = const [],
    this.candidates = const [],
    this.explanation,
    this.picture,
    this.hiddenMoves = const [],
    this.timeLimit,
    this.puzzle,
  });

  /// Reads what tool/content/build_catalogue.dart stored.
  factory TrainerLesson.fromJson(
    TrainerEntry entry,
    Map<String, dynamic> json,
  ) {
    List<T> list<T>(String key) =>
        (json[key] as List<dynamic>? ?? const []).cast<T>();
    final fen = json['fen'] as String?;
    final seconds = json['timeLimitSec'] as int?;
    return TrainerLesson(
      id: entry.id,
      stage: entry.stage,
      type: entry.type,
      aid: switch (json['aid']) {
        'trails+ghosts' => TrainerAid.trailsAndGhosts,
        final aid => TrainerAid.values.byName(aid as String),
      },
      position: fen == null ? null : trainerPosition(fen),
      side: json['side'] == 'black' ? Side.black : Side.white,
      prompt: json['prompt'] as String,
      hint: json['hint'] as String,
      answer: TrainerAnswer._fromJson(json['answer'] as Map<String, dynamic>),
      choices: list('choices'),
      candidates: [
        for (final candidate in list<Map<String, dynamic>>('candidates'))
          TrainerCandidate.fromJson(candidate),
      ],
      explanation: json['explanation'] as String?,
      picture: json['picture'] as String?,
      hiddenMoves: list('hiddenMoves'),
      timeLimit: seconds == null ? null : Duration(seconds: seconds),
    );
  }

  /// A puzzle from a real game, to solve on a frozen board as well.
  factory TrainerLesson.fromPuzzle(Puzzle puzzle) {
    final start = puzzle.replay()[1];
    return TrainerLesson(
      id: puzzle.id,
      stage: TrainerStage.longWalk,
      type: TrainerType.longLine,
      aid: TrainerAid.text,
      position: start,
      side: start.turn,
      answer: LineAnswer(puzzle.moves.sublist(1), {
        puzzle.moves.last,
        ...puzzle.acceptable,
      }),
      puzzle: puzzle,
    );
  }

  /// Unique within the trainer.
  final String id;
  final TrainerStage stage;
  final TrainerType type;
  final TrainerAid aid;

  /// Null when the player has to do without a board. The smallest exercises
  /// have no kings.
  final Position? position;
  final Side side;
  final String prompt;
  final String hint;
  final TrainerAnswer answer;

  /// What to choose from: words, or moves in UCI notation.
  final List<String> choices;
  final List<TrainerCandidate> candidates;
  final String? explanation;

  /// The line as a strange little story.
  final String? picture;

  /// The moves to imagine, for [TrainerType.trackPieces].
  final List<String> hiddenMoves;
  final Duration? timeLimit;

  /// Where this came from, if it is not one of the trainer's own lessons.
  final Puzzle? puzzle;
}

Position trainerPosition(String fen) {
  final setup = Setup.parseFen(fen);
  final board = setup.board;
  if (Side.values.every((side) => board.kingOf(side) != null)) {
    return Chess.fromSetup(setup);
  }
  return Chess(
    board: board,
    turn: setup.turn,
    castles: Castles.empty,
    halfmoves: setup.halfmoves,
    fullmoves: setup.fullmoves,
  );
}

/// The way lessons write [move], so that castling can be compared.
String trainerUci(Position position, Move move) =>
    standardMove(position, move).uci;
