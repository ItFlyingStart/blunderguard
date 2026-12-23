import 'package:dartchess/dartchess.dart';

import 'puzzle.dart';

/// A reason why a move is strong. In order of preference when several apply.
enum TacticPattern {
  backRankMate,
  checkmate,
  fork,
  skewer,
  discoveredAttack,
  capturingDefender,
  trappedPiece,
  pin,
  hangingPiece,
}

/// Something that can be proved about the first move of a line: [actor] is the
/// square the pattern works from, and [targets] are the pieces it wins or
/// threatens.
class Tactic {
  const Tactic({
    required this.pattern,
    required this.actor,
    this.targets = const [],
    this.mateIn,
  });

  final TacticPattern pattern;
  final ({Square square, Role role}) actor;
  final List<({Square square, Role role})> targets;

  /// Moves until mate, for the two mating patterns.
  final int? mateIn;

  /// The puzzles that train this pattern.
  PuzzleTopic? get topic => switch (pattern) {
    TacticPattern.backRankMate => PuzzleTopic.backRankMate,
    TacticPattern.checkmate => switch (mateIn) {
      1 => PuzzleTopic.mateIn1,
      2 => PuzzleTopic.mateIn2,
      _ => null,
    },
    TacticPattern.fork => PuzzleTopic.fork,
    TacticPattern.skewer => PuzzleTopic.skewer,
    TacticPattern.discoveredAttack => PuzzleTopic.discoveredAttack,
    TacticPattern.capturingDefender => PuzzleTopic.capturingDefender,
    TacticPattern.trappedPiece => PuzzleTopic.trappedPiece,
    TacticPattern.pin => PuzzleTopic.pin,
    TacticPattern.hangingPiece => PuzzleTopic.hangingPiece,
  };
}

int _value(Role role) => switch (role) {
  Role.pawn => 1,
  Role.knight || Role.bishop => 3,
  Role.rook => 5,
  Role.queen => 9,
  Role.king => 100,
};

/// Finds why the first move of [line] works for the side to move in [start].
///
/// Every pattern has to be carried out in the line itself, so a pattern that
/// is merely present on the board is not reported. [previous] is the move that
/// led to the start, from position [beforePrevious]: taking back what has just
/// captured something is a trade, not a free piece.
class TacticFinder {
  TacticFinder(
    this._start,
    List<String> line, {
    Move? previous,
    Position? beforePrevious,
  }) : _steps = _replay(_start, line),
       _lastCapture = switch (previous) {
         NormalMove(:final to) => switch (beforePrevious?.board.roleAt(to)) {
           final role? => (square: to, role: role),
           null => null,
         },
         _ => null,
       };

  final Position _start;

  /// What the opponent took with the previous move, if anything.
  final ({Square square, Role role})? _lastCapture;
  final List<({NormalMove move, Position after})> _steps;

  static List<({NormalMove move, Position after})> _replay(
    Position start,
    List<String> line,
  ) {
    final steps = <({NormalMove move, Position after})>[];
    var position = start;
    for (final uci in line) {
      final move = Move.parse(uci);
      if (move is! NormalMove || !position.isLegal(move)) break;
      position = position.play(move);
      steps.add((move: move, after: position));
    }
    return steps;
  }

  Side get _us => _start.turn;
  Side get _them => _us.opposite;
  NormalMove get _first => _steps.first.move;
  Position get _afterFirst => _steps.first.after;

  /// The best reason, or null when none can be proved.
  Tactic? find() {
    if (_steps.isEmpty) return null;
    for (final pattern in TacticPattern.values) {
      if (check(pattern) case final tactic?) return tactic;
    }
    return null;
  }

  Tactic? check(TacticPattern pattern) {
    if (_steps.isEmpty) return null;
    return switch (pattern) {
      TacticPattern.backRankMate => _backRankMate(),
      TacticPattern.checkmate => _checkmate(),
      TacticPattern.fork => _gains ? _fork() : null,
      TacticPattern.skewer => _gains ? _skewer() : null,
      TacticPattern.discoveredAttack => _gains ? _discoveredAttack() : null,
      TacticPattern.capturingDefender => _gains ? _capturingDefender() : null,
      TacticPattern.trappedPiece => _gains ? _trappedPiece() : null,
      TacticPattern.pin => _gains ? _pin() : null,
      TacticPattern.hangingPiece => _gains ? _hangingPiece() : null,
    };
  }

  int _balance(Position position) {
    var total = 0;
    for (final (_, piece) in position.board.pieces) {
      if (piece.role == Role.king) continue;
      total += piece.color == _us ? _value(piece.role) : -_value(piece.role);
    }
    return total;
  }

  /// Whether the line wins at least two pawns' worth.
  late final bool _gains =
      _steps.last.after.isCheckmate ||
      _balance(_steps.last.after) - _balance(_start) >= 2;

  /// The square and role after the first move, which may be a promotion.
  late final ({Square square, Role role}) _mover = (
    square: _first.to,
    role: _afterFirst.board.roleAt(_first.to) ?? Role.king,
  );

  ({Square square, Role role}) _piece(Board board, Square square) =>
      (square: square, role: board.roleAt(square)!);

  Iterable<Square> _their(Board board) =>
      board.bySide(_them).squares.where((s) => _value(board.roleAt(s)!) >= 3);

  /// Our second move, if the line has one.
  NormalMove? get _second => _steps.length < 3 ? null : _steps[2].move;

  /// The piece our second move takes, on the board it is played on.
  ({Square square, Role role})? get _won {
    final second = _second;
    if (second == null) return null;
    final board = _steps[1].after.board;
    return board.pieceAt(second.to)?.color == _them
        ? _piece(board, second.to)
        : null;
  }

  Tactic? _checkmate() {
    if (!_steps.last.after.isCheckmate || _steps.length.isEven) return null;
    return Tactic(
      pattern: TacticPattern.checkmate,
      actor: _mover,
      mateIn: (_steps.length + 1) ~/ 2,
    );
  }

  Tactic? _backRankMate() {
    final mate = _checkmate();
    if (mate == null) return null;
    final end = _steps.last.after;
    final king = end.board.kingOf(_them)!;
    final back = _them == Side.white ? Rank.first : Rank.eighth;
    if (king.rank != back) return null;
    final heavy = end.checkers.squares.any(
      (s) =>
          s.rank == back &&
          (end.board.roleAt(s) == Role.rook ||
              end.board.roleAt(s) == Role.queen),
    );
    if (!heavy) return null;
    // Shut in by its own pieces alone; otherwise it is another kind of mate.
    final shutIn = kingAttacks(king).squares
        .where((s) => s.rank != back)
        .every(
          (s) =>
              end.board.pieceAt(s)?.color == _them &&
              end.board.attacksTo(s, _us).isEmpty,
        );
    if (!shutIn) return null;
    return Tactic(
      pattern: TacticPattern.backRankMate,
      actor: _piece(end.board, _steps.last.move.to),
      targets: [_piece(end.board, king)],
      mateIn: mate.mateIn,
    );
  }

  /// One piece attacks two targets, and takes one of them next.
  Tactic? _fork() {
    if (_mover.role == Role.king) return null;
    final board = _afterFirst.board;
    if (_loses(board, _mover.square)) return null;
    final attacked = attacks(
      Piece(color: _us, role: _mover.role),
      _mover.square,
      board.occupied,
    );
    final targets = [
      for (final square in _their(board))
        if (attacked.has(square) &&
            (_value(board.roleAt(square)!) > _value(_mover.role) ||
                (!_defended(board, square, _them) &&
                    !board.attacksTo(_mover.square, _them).has(square))))
          _piece(board, square),
    ];
    if (targets.length < 2) return null;
    final second = _second;
    if (second == null ||
        second.from != _mover.square ||
        !targets.any((t) => t.square == second.to)) {
      return null;
    }
    targets.sort((a, b) => _value(b.role).compareTo(_value(a.role)));
    return Tactic(pattern: TacticPattern.fork, actor: _mover, targets: targets);
  }

  /// A valuable piece steps aside, and the one behind it is taken.
  Tactic? _skewer() {
    final won = _won;
    final second = _second;
    if (won == null || second == null || second.from != _mover.square) {
      return null;
    }
    if (_mover.role != Role.bishop &&
        _mover.role != Role.rook &&
        _mover.role != Role.queen) {
      return null;
    }
    final reply = _steps[1].move;
    final front = _afterFirst.board.roleAt(reply.from)!;
    if (!between(_mover.square, won.square).has(reply.from) ||
        reply.to == won.square ||
        _value(front) <= _value(won.role) ||
        _value(won.role) < 3 ||
        !_loses(_steps[1].after.board, won.square)) {
      return null;
    }
    return Tactic(
      pattern: TacticPattern.skewer,
      actor: _mover,
      targets: [(square: reply.from, role: front), won],
    );
  }

  /// The first move opens a line on which another piece then wins something.
  Tactic? _discoveredAttack() {
    final won = _won;
    final second = _second;
    if (won == null || second == null || second.from == _mover.square) {
      return null;
    }
    if (_value(won.role) < 3 ||
        !between(second.from, won.square).has(_first.from)) {
      return null;
    }
    // The target was there all along; the reply did not walk into the line.
    if (_steps[1].move.to == won.square || _first.to == won.square) return null;
    return Tactic(
      pattern: TacticPattern.discoveredAttack,
      actor: _piece(_afterFirst.board, second.from),
      targets: [won],
    );
  }

  /// Takes the only defender of a piece, and then that piece.
  Tactic? _capturingDefender() {
    final won = _won;
    final second = _second;
    if (won == null || second == null || _value(won.role) < 3) return null;
    final before = _start.board;
    if (before.pieceAt(_first.to)?.color != _them ||
        won.square == _first.to ||
        before.pieceAt(won.square)?.color != _them ||
        _steps[1].move.to == won.square ||
        second.from == _first.to ||
        _start.isCheck ||
        _afterFirst.isCheck) {
      return null;
    }
    final board = _steps[1].after.board;
    final capturer = board.roleAt(second.from)!;
    if (capturer == Role.king ||
        _value(won.role) > _value(capturer) ||
        _defended(board, won.square, _them)) {
      return null;
    }
    final defenders = before.attacksTo(won.square, _them);
    if (defenders.size != 1 || !defenders.has(_first.to)) return null;
    return Tactic(
      pattern: TacticPattern.capturingDefender,
      actor: _piece(before, _first.to),
      targets: [won],
    );
  }

  /// Whether [side] can take back on [square], including with a piece that
  /// stands behind the attacker on the same line.
  bool _defended(Board board, Square square, Side side) {
    if (board.attacksTo(square, side).isNotEmpty) return true;
    for (final attacker in board.attacksTo(square, side.opposite).squares) {
      final occupied = board.occupied.withoutSquare(attacker);
      if (board.attacksTo(square, side, occupied: occupied).isNotEmpty) {
        return true;
      }
    }
    return false;
  }

  /// Whether the piece on [square] can be taken for free or by a lesser one.
  bool _loses(Board board, Square square) {
    final Piece(:color, :role) = board.pieceAt(square)!;
    final attackers = board.attacksTo(square, color.opposite);
    if (attackers.isEmpty) return false;
    return !_defended(board, square, color) ||
        attackers.squares.any((s) => _value(board.roleAt(s)!) < _value(role));
  }

  /// A piece is attacked and every square it can go to loses it as well.
  Tactic? _trappedPiece() {
    final won = _won;
    if (won == null || _afterFirst.isCheck || _value(won.role) < 3) return null;
    final reply = _steps[1].move;
    final square = reply.to == won.square ? reply.from : won.square;
    final target = _afterFirst.board.pieceAt(square);
    if (target == null || target.color != _them || target.role != won.role) {
      return null;
    }
    final board = _afterFirst.board;
    if (!_loses(board, square) ||
        _pinnerOf(board, square, board.kingOf(_them)!) != null) {
      return null;
    }
    for (final to in _afterFirst.legalMovesOf(square).squares) {
      final captured = _afterFirst.board.roleAt(to);
      if (captured != null && _value(captured) >= _value(target.role)) {
        return null;
      }
      final moved = _afterFirst.play(NormalMove(from: square, to: to));
      if (!_loses(moved.board, to)) return null;
    }
    return Tactic(
      pattern: TacticPattern.trappedPiece,
      actor: _mover,
      targets: [(square: square, role: target.role)],
    );
  }

  /// A piece that shields its king is attacked and then taken.
  Tactic? _pin() {
    final won = _won;
    if (won == null || _value(won.role) < 3) return null;
    final board = _afterFirst.board;
    final king = board.kingOf(_them)!;
    if (board.pieceAt(won.square)?.color != _them ||
        board.roleAt(won.square) != won.role) {
      return null;
    }
    final pinner = _pinnerOf(board, won.square, king);
    if (pinner == null ||
        !(_value(won.role) > _value(board.roleAt(pinner)!) ||
            (!_defended(board, won.square, _them) &&
                !board.attacksTo(pinner, _them).has(won.square)))) {
      return null;
    }
    return Tactic(
      pattern: TacticPattern.pin,
      actor: _piece(board, pinner),
      targets: [won, _piece(board, king)],
    );
  }

  Square? _pinnerOf(Board board, Square pinned, Square king) {
    final without = board.occupied.withoutSquare(pinned);
    for (final square in board.bySide(_us).squares) {
      final role = board.roleAt(square)!;
      if (role != Role.bishop && role != Role.rook && role != Role.queen) {
        continue;
      }
      final piece = Piece(color: _us, role: role);
      if (between(square, king).has(pinned) &&
          attacks(piece, square, without).has(king)) {
        return square;
      }
    }
    return null;
  }

  /// Takes a piece that nothing can take back.
  Tactic? _hangingPiece() {
    final before = _start.board;
    final target = before.pieceAt(_first.to);
    if (target == null || target.color != _them || _value(target.role) < 3) {
      return null;
    }
    if (_lastCapture case final last?
        when last.square == _first.to &&
            _value(last.role) >= _value(target.role)) {
      return null;
    }
    final canTakeBack = _afterFirst.legalMoves.values.any(
      (targets) => targets.has(_first.to),
    );
    if (canTakeBack ||
        before.attacksTo(_first.to, _them).isNotEmpty ||
        _balance(_steps[_steps.length < 3 ? 0 : 2].after) <
            _balance(_afterFirst)) {
      return null;
    }
    return Tactic(
      pattern: TacticPattern.hangingPiece,
      actor: (square: _first.from, role: before.roleAt(_first.from)!),
      targets: [(square: _first.to, role: target.role)],
    );
  }
}
