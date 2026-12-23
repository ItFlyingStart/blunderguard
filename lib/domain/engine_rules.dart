import 'dart:math';

import 'package:dartchess/dartchess.dart';

/// Stockfish ends the whole app when it is given a position or move it does not
/// accept, so everything sent to it has to pass these two functions.

/// Writes castling the way standard chess engines do: `e1g1`, not king takes
/// rook (`e1h1`), which dartchess uses as well. Other moves stay as they are.
Move standardMove(Position position, Move move) {
  if (move is! NormalMove) return move;
  final board = position.board;
  if (board.roleAt(move.from) != Role.king ||
      board.pieceAt(move.to) != Piece(color: position.turn, role: Role.rook)) {
    return move;
  }
  return NormalMove(
    from: move.from,
    to: Square.fromCoords(
      move.to.file > move.from.file ? File.g : File.c,
      move.from.rank,
    ),
  );
}

/// Whether Stockfish can work with [position], which must be valid for
/// dartchess already.
bool engineAccepts(Position position) {
  final board = position.board;
  for (final side in Side.values) {
    int count(Role role) => board.piecesOf(side, role).size;
    int promoted(Role role, int normal) => max(0, count(role) - normal);
    // Every extra piece must once have been a pawn.
    final pawns =
        count(Role.pawn) +
        promoted(Role.knight, 2) +
        promoted(Role.bishop, 2) +
        promoted(Role.rook, 2) +
        promoted(Role.queen, 1);
    if (pawns > 8) return false;
  }
  // Chess960 castling needs another notation, and is another game.
  for (final side in Side.values) {
    for (final wing in CastlingSide.values) {
      final rook = position.castles.rookOf(side, wing);
      if (rook == null) continue;
      final corner = wing == CastlingSide.king ? File.h : File.a;
      if (rook.file != corner || board.kingOf(side)?.file != File.e) {
        return false;
      }
    }
  }
  return true;
}
