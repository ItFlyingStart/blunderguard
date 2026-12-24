import 'package:dartchess/dartchess.dart';

/// What a puzzle trains. The names are stored in the puzzle catalogue.
enum TopicGroup { safety, mate, tactics, endgame }

enum PuzzleTopic {
  hangingPiece(TopicGroup.safety),
  trappedPiece(TopicGroup.safety),
  defensiveMove(TopicGroup.safety),
  mateIn1(TopicGroup.mate),
  mateIn2(TopicGroup.mate),
  backRankMate(TopicGroup.mate),
  fork(TopicGroup.tactics),
  pin(TopicGroup.tactics),
  skewer(TopicGroup.tactics),
  discoveredAttack(TopicGroup.tactics),
  capturingDefender(TopicGroup.tactics),
  deflection(TopicGroup.tactics),
  attraction(TopicGroup.tactics),
  exposedKing(TopicGroup.mate),
  kingsideAttack(TopicGroup.mate),
  promotion(TopicGroup.endgame),
  pawnEndgame(TopicGroup.endgame),
  rookEndgame(TopicGroup.endgame),
  queenEndgame(TopicGroup.endgame),
  minorPieceEndgame(TopicGroup.endgame);

  const PuzzleTopic(this.group);

  final TopicGroup group;
}

enum PuzzleSource { catalogue, mistake }

class Puzzle {
  const Puzzle({
    required this.id,
    required this.topic,
    required this.setupFen,
    required this.moves,
    required this.rating,
    required this.themes,
    this.acceptable = const [],
    this.source = PuzzleSource.catalogue,
    this.playedInstead,
  });

  final String id;

  /// Null for a mistake whose pattern is unknown.
  final PuzzleTopic? topic;

  /// The position *before* the opponent's move that creates the puzzle.
  final String setupFen;

  /// UCI moves from [setupFen]: the opponent's first, then alternating between
  /// the player and the opponent, ending with the player.
  final List<String> moves;
  final int rating;
  final List<String> themes;

  /// Other final moves that count as solving the puzzle.
  final List<String> acceptable;
  final PuzzleSource source;

  /// The player's own wrong move, in normal notation.
  final String? playedInstead;

  String get cardId => switch (source) {
    PuzzleSource.catalogue => 'puzzle:$id',
    PuzzleSource.mistake => 'mistake:$id',
  };

  /// Every position in the puzzle, from before the opponent's first move to
  /// after the player's last. Throws a [FormatException] if the puzzle is not
  /// valid chess.
  List<Position> replay() {
    if (moves.length < 2 || moves.length.isOdd) {
      throw FormatException('$id: a puzzle must end with a player move');
    }
    final Position start;
    try {
      start = Chess.fromSetup(Setup.parseFen(setupFen));
    } on Exception catch (e) {
      throw FormatException('$id: invalid position ($e)');
    }
    final positions = [start];
    for (final uci in moves) {
      final move = Move.parse(uci);
      if (move == null || !positions.last.isLegal(move)) {
        throw FormatException('$id: illegal move $uci');
      }
      positions.add(positions.last.play(move));
    }
    for (final theme in themes) {
      final length = theme.startsWith('mateIn')
          ? int.tryParse(theme.substring(6))
          : null;
      if (length != null && length != moves.length ~/ 2) {
        throw FormatException('$id: is not $theme');
      }
      if ((theme == 'mate' || length != null) && !positions.last.isCheckmate) {
        throw FormatException('$id: does not end in checkmate');
      }
    }
    return positions;
  }
}
