import 'package:dartchess/dartchess.dart';

typedef Travel = ({Square from, Square to, Piece piece, Piece arrives});

/// What one move does to the pieces: a castling move has two [travels], and a
/// pawn that promotes [Travel.arrives] as another piece.
class BoardChanges {
  const BoardChanges(this.travels, this.taken);

  final List<Travel> travels;

  /// Where a piece was captured, which for en passant is not where the pawn
  /// lands.
  final Square? taken;

  /// More happens than one piece going to another square.
  bool get busy =>
      taken != null ||
      travels.length > 1 ||
      travels.any((t) => t.piece != t.arrives);

  /// Null unless [move] leads from [before] to [after]. An undone move, a new
  /// game or a loaded one is shown at once, without motion.
  static BoardChanges? between(Position before, Position after, Move? move) {
    if (move is! NormalMove ||
        !before.isLegal(move) ||
        before.playUnchecked(move).fen != after.fen) {
      return null;
    }
    final gone = <Square, Piece>{};
    final come = <Square, Piece>{};
    for (final square in Square.values) {
      final old = before.board.pieceAt(square);
      final now = after.board.pieceAt(square);
      if (old == now) continue;
      if (old != null) gone[square] = old;
      if (now != null) come[square] = now;
    }
    final taken = gone.entries
        .where((e) => e.value.color != before.turn)
        .firstOrNull
        ?.key;
    gone.remove(taken);
    return BoardChanges([
      for (final MapEntry(key: to, value: arrives) in come.entries)
        if (gone.entries.where((e) => e.value == arrives).firstOrNull ??
                gone.entries.first
            case MapEntry(key: final from, value: final piece))
          (from: from, to: to, piece: piece, arrives: arrives),
    ], taken);
  }
}
