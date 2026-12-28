import 'package:dartchess/dartchess.dart';

/// Something that can be seen on the board about a move, without an engine.
enum FactKind {
  takes,
  check,
  castles,

  /// The piece that moves was in danger, and is safe now.
  saves,

  /// Another piece was in danger, and is safe now.
  protects,
  threatens,
  develops,
  centre,
  openFile,
  passedPawn,
  activeKing,
  room,

  /// What speaks against a move.
  loses,
  noCastling,
}

class MoveFact {
  const MoveFact(
    this.kind, {
    this.role = Role.pawn,
    this.square,
    this.before = 0,
    this.after = 0,
  });

  final FactKind kind;
  final Role role;
  final Square? square;

  /// How many squares a piece could go to, for [FactKind.room].
  final int before;
  final int after;
}

/// Where a line of moves ends up.
class LineOutcome {
  const LineOutcome({
    required this.start,
    required this.moves,
    required this.sans,
    required this.positions,
    required this.points,
    required this.mate,
  });

  final Position start;
  final List<NormalMove> moves;
  final List<String> sans;

  /// The start and the position after each move.
  final List<Position> positions;

  /// Material won by the side that starts, counted in pawns. Null when the
  /// line ends before that is clear.
  final int? points;
  final bool mate;

  /// `12. Nf3 Nc6 13. O-O`
  String get text => numberedMoves(start, sans);
}

/// Moves as they are written down: `12… Nc6 13. O-O`.
String numberedMoves(Position start, Iterable<String> sans) {
  var number = start.fullmoves;
  var white = start.turn == Side.white;
  final words = <String>[];
  for (final san in sans) {
    if (white) {
      words.add('$number.');
    } else if (words.isEmpty) {
      words.add('$number…');
    }
    words.add(san);
    if (!white) number++;
    white = !white;
  }
  return words.join(' ');
}

int _value(Role role) => switch (role) {
  Role.pawn => 1,
  Role.knight || Role.bishop => 3,
  Role.rook => 5,
  Role.queen => 9,
  Role.king => 100,
};

int _balance(Position position, Side side) {
  var total = 0;
  for (final (_, piece) in position.board.pieces) {
    if (piece.role == Role.king) continue;
    total += piece.color == side ? _value(piece.role) : -_value(piece.role);
  }
  return total;
}

/// Plays [line] from [start]. Material is only counted when the line ends
/// quietly, because counting in the middle of a trade would give a wrong idea.
LineOutcome followLine(Position start, List<String> line) {
  final moves = <NormalMove>[];
  final sans = <String>[];
  final positions = [start];
  for (final uci in line) {
    final move = Move.parse(uci);
    if (move is! NormalMove || !positions.last.isLegal(move)) break;
    final (next, san) = positions.last.makeSan(move);
    moves.add(move);
    sans.add(san);
    positions.add(next);
  }
  final end = positions.last;
  // What has just been taken may be taken back.
  final open =
      moves.isNotEmpty &&
      positions[moves.length - 1].board.pieceAt(moves.last.to) != null &&
      end.legalMoves.values.any((squares) => squares.has(moves.last.to));
  return LineOutcome(
    start: start,
    moves: moves,
    sans: sans,
    positions: positions,
    // One move says nothing about how it ends.
    points: moves.length > 1 && !open && _quiet(end)
        ? _balance(end, start.turn) - _balance(start, start.turn)
        : null,
    mate: end.isCheckmate,
  );
}

/// Whether nothing is about to be won. One piece in danger can still go away
/// when it is its turn, but two cannot.
bool _quiet(Position position) =>
    !position.isCheck &&
    _winnable(position, pawns: true).isEmpty &&
    _winnable(_passed(position)).length < 2;

/// The pieces that the side to move can win at once: by a lesser piece, or
/// because nothing can take back. Only legal moves count, so a pinned piece
/// does not attack anything.
Map<Square, Role> _winnable(Position? position, {bool pawns = false}) {
  if (position == null) return const {};
  final result = <Square, Role>{};
  for (final MapEntry(key: from, value: targets)
      in position.legalMoves.entries) {
    final attacker = position.board.roleAt(from)!;
    for (final to in targets.squares) {
      final target = position.board.pieceAt(to);
      if (target == null ||
          target.color == position.turn ||
          (_value(target.role) < 3 && !pawns) ||
          result.containsKey(to)) {
        continue;
      }
      final last = to.rank == Rank.first || to.rank == Rank.eighth;
      final after = position.play(
        NormalMove(
          from: from,
          to: to,
          promotion: attacker == Role.pawn && last ? Role.queen : null,
        ),
      );
      if (_value(attacker) < _value(target.role) ||
          !after.legalMoves.values.any((squares) => squares.has(to))) {
        result[to] = target.role;
      }
    }
  }
  return result;
}

/// The same position with the other side to move, or null during a check.
Position? _passed(Position position) {
  if (position.isCheck || position.isGameOver) return null;
  try {
    return Chess.fromSetup(
      Setup(
        board: position.board,
        turn: position.turn.opposite,
        castlingRights: position.castles.castlingRights,
        halfmoves: position.halfmoves,
        fullmoves: position.fullmoves,
      ),
    );
  } on PositionSetupException {
    return null;
  }
}

/// Castling is written as a king that goes two files, or to its own rook.
bool _castles(Position position, NormalMove move) =>
    position.board.roleAt(move.from) == Role.king &&
    (position.board.pieceAt(move.to)?.color == position.turn ||
        (move.from.file.value - move.to.file.value).abs() == 2);

const _centre = [Square.d4, Square.e4, Square.d5, Square.e5];

/// The opening ends about here, for advice on quick development.
const _openingMoves = 12;

/// What is good about [move], most important first.
List<MoveFact> goodFacts(Position start, NormalMove move) {
  final after = start.play(move);
  final us = start.turn;
  final board = start.board;
  final role = board.roleAt(move.from)!;
  final target = board.pieceAt(move.to);
  final castles = _castles(start, move);
  final opening = start.fullmoves <= _openingMoves;
  final facts = <MoveFact>[];

  if (target != null && target.color != us) {
    facts.add(MoveFact(FactKind.takes, role: target.role, square: move.to));
  }
  if (after.isCheck) facts.add(const MoveFact(FactKind.check));
  if (castles) facts.add(const MoveFact(FactKind.castles));

  final wasInDanger = _winnable(_passed(start), pawns: true);
  final inDanger = _winnable(after, pawns: true);
  if (wasInDanger.containsKey(move.from) && !inDanger.containsKey(move.to)) {
    facts.add(MoveFact(FactKind.saves, role: role, square: move.from));
  }
  final helped = [
    for (final piece in wasInDanger.entries)
      if (piece.key != move.from && !inDanger.containsKey(piece.key)) piece,
  ]..sort((a, b) => _value(b.value).compareTo(_value(a.value)));
  if (helped.firstOrNull case MapEntry(key: final square, value: final piece)) {
    facts.add(MoveFact(FactKind.protects, role: piece, square: square));
  }
  final before = _winnable(start, pawns: true);
  final threats = [
    for (final threat in _winnable(_passed(after), pawns: true).entries)
      if (!before.containsKey(threat.key)) threat,
  ]..sort((a, b) => _value(b.value).compareTo(_value(a.value)));
  if (threats.firstOrNull case MapEntry(
    key: final square,
    value: final piece,
  )) {
    facts.add(MoveFact(FactKind.threatens, role: piece, square: square));
  }

  if (castles) return facts;
  final home = us == Side.white ? Rank.first : Rank.eighth;
  final minor = role == Role.knight || role == Role.bishop;
  if (opening && minor && move.from.rank == home && move.to.rank != home) {
    facts.add(MoveFact(FactKind.develops, role: role));
  }
  if (opening && role == Role.pawn && _centre.contains(move.to)) {
    facts.add(const MoveFact(FactKind.centre));
  }
  final ownPawns = board.piecesOf(us, Role.pawn).squares;
  if (role == Role.rook &&
      move.from.file != move.to.file &&
      ownPawns.any((p) => p.file == move.from.file) &&
      !ownPawns.any((p) => p.file == move.to.file)) {
    facts.add(const MoveFact(FactKind.openFile));
  }
  if (role == Role.pawn && move.promotion == null) {
    int ahead(Square square) => us == Side.white
        ? square.rank.value - move.to.rank.value
        : move.to.rank.value - square.rank.value;
    final stopped = after.board
        .piecesOf(us.opposite, Role.pawn)
        .squares
        .any(
          (p) => (p.file.value - move.to.file.value).abs() <= 1 && ahead(p) > 0,
        );
    if (!stopped) facts.add(const MoveFact(FactKind.passedPawn));
  }
  final fewPieces = Side.values.every(
    (side) =>
        board
            .bySide(side)
            .squares
            .map((s) => board.roleAt(s)!)
            .where((r) => r != Role.pawn && r != Role.king)
            .fold(0, (sum, r) => sum + _value(r)) <=
        8,
  );
  if (role == Role.king && fewPieces) {
    int away(Square square) => [
      for (final middle in _centre)
        [
          (square.file.value - middle.file.value).abs(),
          (square.rank.value - middle.rank.value).abs(),
        ].reduce((a, b) => a > b ? a : b),
    ].reduce((a, b) => a < b ? a : b);
    if (away(move.to) < away(move.from)) {
      facts.add(const MoveFact(FactKind.activeKing));
    }
  }
  if (minor || role == Role.rook) {
    int room(Board board, Square square) => attacks(
      Piece(color: us, role: role),
      square,
      board.occupied,
    ).squares.where((s) => board.pieceAt(s)?.color != us).length;
    final had = room(board, move.from);
    final has = room(after.board, move.to);
    if (has >= had + 4) {
      facts.add(MoveFact(FactKind.room, role: role, before: had, after: has));
    }
  }
  return facts;
}

/// What is wrong with [move]. A piece only counts as lost when [reply], the
/// answer of the engine, really takes it.
List<MoveFact> badFacts(Position start, NormalMove move, String? reply) {
  final after = start.play(move);
  final facts = <MoveFact>[];
  final answer = reply == null ? null : Move.parse(reply);
  if (answer case NormalMove(:final to)) {
    if (_winnable(after, pawns: true)[to] case final role?) {
      facts.add(MoveFact(FactKind.loses, role: role, square: to));
    }
  }
  bool canCastle(Position position) => position.castles.castlingRights.squares
      .any((rook) => position.board.pieceAt(rook)?.color == start.turn);
  if (!_castles(start, move) && canCastle(start) && !canCastle(after)) {
    facts.add(const MoveFact(FactKind.noCastling));
  }
  return facts;
}
