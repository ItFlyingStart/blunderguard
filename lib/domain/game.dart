import 'package:dartchess/dartchess.dart';

import 'engine_rules.dart';
import 'opponent.dart';

enum GameEnd {
  checkmate,
  stalemate,
  insufficientMaterial,
  repetition,
  fiftyMoves,
  resignation,
}

/// How a game with these [positions] ended by the rules, or null when it goes
/// on.
GameEnd? endOfGame(List<Position> positions) {
  final position = positions.last;
  if (position.isCheckmate) return GameEnd.checkmate;
  if (position.isStalemate) return GameEnd.stalemate;
  if (position.isInsufficientMaterial) return GameEnd.insufficientMaterial;
  if (position.halfmoves >= 100) return GameEnd.fiftyMoves;
  // The same pieces, turn, castling and en passant rights: all but the
  // two move counters.
  String key(Position p) => p.fen.split(' ').take(4).join(' ');
  final current = key(position);
  return positions.where((p) => key(p) == current).length >= 3
      ? GameEnd.repetition
      : null;
}

/// A game against the computer, from the normal starting position.
class ComputerGame {
  ComputerGame({
    required this.playerSide,
    required this.level,
    List<Move> moves = const [],
    this.resigned = false,
  }) : positions = _replay(moves),
       moves = List.unmodifiable(moves);

  /// Throws a [FormatException] if the saved game is unusable.
  factory ComputerGame.fromJson(Map<String, dynamic> json) {
    if (json case {
      'side': final String side,
      'level': final String level,
      'moves': final String moves,
    }) {
      final playerSide = Side.values.asNameMap()[side];
      final opponent = OpponentLevel.values.asNameMap()[level];
      if (playerSide != null && opponent != null) {
        return ComputerGame(
          playerSide: playerSide,
          level: opponent,
          moves: [
            for (final uci in moves.split(' ').where((m) => m.isNotEmpty))
              Move.parse(uci) ?? (throw FormatException('Bad move', uci)),
          ],
        );
      }
    }
    throw FormatException('Bad saved game', json);
  }

  final Side playerSide;
  final OpponentLevel level;
  final List<Move> moves;
  final bool resigned;

  /// The starting position and the position after each move.
  final List<Position> positions;

  /// The moves in normal notation.
  late final List<String> sans = [
    for (final (i, move) in moves.indexed) positions[i].makeSan(move).$2,
  ];

  Position get position => positions.last;
  bool get playerToMove => end == null && position.turn == playerSide;
  bool get computerToMove => end == null && position.turn != playerSide;

  Map<String, dynamic> toJson() => {
    'side': playerSide.name,
    'level': level.name,
    'moves': moves.map((m) => m.uci).join(' '),
  };

  static List<Position> _replay(List<Move> moves) {
    final positions = <Position>[Chess.initial];
    for (final move in moves) {
      if (!positions.last.isLegal(move)) {
        throw FormatException('Illegal move', move.uci);
      }
      positions.add(positions.last.play(move));
    }
    return positions;
  }

  ComputerGame _with({List<Move>? moves, bool resigned = false}) =>
      ComputerGame(
        playerSide: playerSide,
        level: level,
        moves: moves ?? this.moves,
        resigned: resigned,
      );

  ComputerGame play(Move move) =>
      _with(moves: [...moves, standardMove(position, move)]);
  ComputerGame resign() => _with(resigned: true);

  /// Moves to drop so that the player can choose again, or 0 if there is
  /// nothing of theirs to take back.
  int get _undoLength {
    final last = position.turn == playerSide ? 2 : 1;
    return moves.length >= last ? last : 0;
  }

  bool get canUndo => end == null && _undoLength > 0;

  ComputerGame undo() => canUndo
      ? _with(moves: moves.sublist(0, moves.length - _undoLength))
      : this;

  late final GameEnd? end = _findEnd();

  GameEnd? _findEnd() => resigned ? GameEnd.resignation : endOfGame(positions);

  /// Null for a draw, and while the game is going on.
  Side? get winner => switch (end) {
    GameEnd.checkmate => position.turn.opposite,
    GameEnd.resignation => playerSide.opposite,
    _ => null,
  };

  String get result => switch ((end, winner)) {
    (null, _) => '*',
    (_, Side.white) => '1-0',
    (_, Side.black) => '0-1',
    (_, null) => '1/2-1/2',
  };

  String toPgn(DateTime date) {
    String two(int n) => '$n'.padLeft(2, '0');
    final computer = 'Stockfish level ${level.number}';
    final headers = {
      'Event': 'Blunder Guard',
      'Site': '?',
      'Date': '${date.year}.${two(date.month)}.${two(date.day)}',
      'Round': '?',
      'White': playerSide == Side.white ? 'Player' : computer,
      'Black': playerSide == Side.black ? 'Player' : computer,
      'Result': result,
    };
    final root = PgnNode<PgnNodeData>();
    var node = root;
    for (final san in sans) {
      final child = PgnChildNode(PgnNodeData(san: san));
      node.children.add(child);
      node = child;
    }
    return PgnGame(headers: headers, moves: root, comments: const []).makePgn();
  }
}
