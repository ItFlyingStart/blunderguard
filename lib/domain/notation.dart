import 'dart:math';

import 'package:dartchess/dartchess.dart';

import 'champions.dart';
import 'lesson.dart' show legalMoves;
import 'puzzle.dart';

/// The steps of the notation course, in order.
enum NotationLevel {
  /// Tap a square by its name.
  squares,

  /// Play plain moves from their notation.
  pieces,

  /// The same with captures, checks and mate.
  signs,

  /// Castling, promotion and choosing between two pieces.
  special,

  /// See a move and choose its notation.
  name,

  /// See a move and write its notation, piece by piece.
  write,

  /// Play a complete game from its notation.
  game;

  /// The signs explained at the start, each with the name of its memory aid.
  List<(String, String)> get aids => switch (this) {
    squares => const [('e4', 'address')],
    pieces => const [
      ('K', 'king'),
      ('Q', 'queen'),
      ('R', 'rook'),
      ('B', 'bishop'),
      ('N', 'knight'),
      ('e4', 'pawn'),
    ],
    signs => const [
      ('x', 'takes'),
      ('+', 'check'),
      ('#', 'mate'),
      ('!', 'good'),
      ('?', 'bad'),
    ],
    special => const [
      ('O-O', 'castleShort'),
      ('O-O-O', 'castleLong'),
      ('Nbd2', 'which'),
      ('e8=Q', 'promotion'),
    ],
    name => const [('Nxf3+', 'read')],
    write => const [
      ('Nxf3+', 'write'),
      ('N', 'who'),
      ('x', 'whack'),
      ('f3', 'where'),
      ('+', 'wow'),
      ('exd5', 'pawnTakes'),
    ],
    game => const [('1. e4 e5', 'number')],
  };
}

/// Up to three, fewer with every mistake.
int starsFor(int mistakes) => mistakes == 0
    ? 3
    : mistakes <= 2
    ? 2
    : 1;

sealed class NotationQuestion {
  const NotationQuestion();
}

class SquareQuestion extends NotationQuestion {
  const SquareQuestion(this.square, {required this.coordinates});

  final Square square;

  /// Whether the letters and numbers on the edge of the board are shown.
  final bool coordinates;
}

class MoveQuestion extends NotationQuestion {
  const MoveQuestion({
    required this.position,
    required this.move,
    required this.san,
    this.lastMove,
    this.options = const [],
  });

  final Position position;
  final Move? lastMove;
  final Move move;
  final String san;

  /// Notations to choose from. Empty when the move has to be played.
  final List<String> options;
}

/// Paul Morphy against the Duke of Brunswick and Count Isouard, Paris 1858.
const operaGame =
    'e4 e5 Nf3 d6 d4 Bg4 dxe5 Bxf3 Qxf3 dxe5 Bc4 Nf6 Qb3 Qe7 Nc3 c6 Bg5 b5 '
    'Nxb5 cxb5 Bxb5+ Nbd7 O-O-O Rd8 Rxd7 Rxd7 Rd1 Qe6 Bxd7+ Nxd7 Qb8+ Nxb8 '
    'Rd8#';

/// One exercise for each kind of move in a level.
final _kinds = {
  NotationLevel.pieces: [
    for (final piece in ['', 'K', 'Q', 'R', 'B', 'N'])
      RegExp('^$piece[a-h][1-8]\$'),
  ],
  NotationLevel.signs: [
    RegExp(r'^[a-h]x[a-h][1-8]$'),
    RegExp(r'^[QRBN]x[a-h][1-8]$'),
    RegExp(r'^[QRBN]x[a-h][1-8]$'),
    RegExp(r'^[QRBN][a-h][1-8]\+$'),
    RegExp(r'^[QRBN]x[a-h][1-8]\+$'),
  ],
  NotationLevel.special: [
    RegExp(r'^O-O$'),
    RegExp(r'^O-O-O$'),
    RegExp(r'^N[a-h1-8][a-h][1-8]$'),
    RegExp(r'^R[a-h1-8][a-h][1-8]$'),
    RegExp(r'^[a-h][18]=Q'),
  ],
  NotationLevel.name: [
    RegExp(r'^[a-h][1-8]$'),
    RegExp(r'^N[a-h][1-8]$'),
    RegExp(r'^B[a-h][1-8]$'),
    RegExp(r'^[a-h]x[a-h][1-8]$'),
    RegExp(r'^[QRBN]x[a-h][1-8]$'),
    RegExp(r'^[QRBN]x?[a-h][1-8]\+$'),
    RegExp(r'^O-O$'),
    RegExp(r'^[NR][a-h1-8][a-h][1-8]$'),
  ],
  NotationLevel.write: [
    RegExp(r'^[a-h][1-8]$'),
    RegExp(r'^[KQRB][a-h][1-8]$'),
    RegExp(r'^N[a-h][1-8]$'),
    RegExp(r'^[a-h]x[a-h][1-8]$'),
    RegExp(r'^[QRBN]x[a-h][1-8]$'),
    RegExp(r'^[QRBN]x?[a-h][1-8]\+$'),
    RegExp(r'^O-O(-O)?$'),
    RegExp(r'^[NR][a-h1-8][a-h][1-8]$'),
    RegExp(r'^[a-h][18]=Q'),
  ],
};

/// The exercises of [level], with real moves from [games]. Mates come from
/// [mates], because champions resign before it gets that far.
List<NotationQuestion> notationQuestions(
  NotationLevel level, {
  required List<ChampionGame> games,
  required List<Puzzle> mates,
  required Random random,
}) {
  if (level == NotationLevel.squares) {
    final squares = [...Square.values]..shuffle(random);
    return [
      for (final (i, square) in squares.take(10).indexed)
        SquareQuestion(square, coordinates: i < 5),
    ];
  }
  if (level == NotationLevel.game) {
    final questions = <MoveQuestion>[];
    Position position = Chess.initial;
    for (final san in operaGame.split(' ')) {
      final question = _question(
        position,
        san,
        lastMove: questions.lastOrNull?.move,
      );
      questions.add(question);
      position = position.play(question.move);
    }
    return questions;
  }
  final questions = <MoveQuestion>[
    for (final kind in _kinds[level]!) ?_find(kind, games, random),
    if ((level == NotationLevel.signs || level == NotationLevel.write) &&
        mates.isNotEmpty)
      _mate(mates[random.nextInt(mates.length)]),
  ]..shuffle(random);
  if (level != NotationLevel.name) return questions;
  return [
    for (final question in questions)
      MoveQuestion(
        position: question.position,
        lastMove: question.lastMove,
        move: question.move,
        san: question.san,
        options: _options(question, random),
      ),
  ];
}

MoveQuestion _question(Position position, String san, {Move? lastMove}) =>
    MoveQuestion(
      position: position,
      lastMove: lastMove,
      move: position.parseSan(san)!,
      san: san,
    );

MoveQuestion? _find(RegExp kind, List<ChampionGame> games, Random random) {
  final found = [
    for (final game in games)
      for (final (ply, san) in game.sans.indexed)
        if (kind.hasMatch(san)) (game, ply),
  ];
  if (found.isEmpty) return null;
  final (game, ply) = found[random.nextInt(found.length)];
  final (:positions, :moves) = game.replay();
  return _question(
    positions[ply],
    game.sans[ply],
    lastMove: ply == 0 ? null : moves[ply - 1],
  );
}

MoveQuestion _mate(Puzzle puzzle) {
  final position = puzzle.replay()[1];
  final move = Move.parse(puzzle.moves[1])!;
  return _question(
    position,
    position.makeSan(move).$2,
    lastMove: Move.parse(puzzle.moves[0]),
  );
}

/// The right notation among three of other moves that look like it.
List<String> _options(MoveQuestion question, Random random) {
  final MoveQuestion(:position, :san) = question;
  String target(String san) =>
      RegExp('[a-h][1-8]').allMatches(san).lastOrNull?[0] ?? san;
  int likeness(String other) =>
      (other[0] == san[0] ? 1 : 0) + (target(other) == target(san) ? 1 : 0);
  final others = {
    for (final move in legalMoves(position)) position.makeSan(move).$2,
  }.where((other) => other != san).toList()..shuffle(random);
  others.sort((a, b) => likeness(b).compareTo(likeness(a)));
  return [san, ...others.take(3)]..shuffle(random);
}

/// The keys needed to write [san].
List<String> notationKeys(String san) => [
  for (final match in RegExp('O-O-O|O-O|.').allMatches(san)) match[0]!,
];

/// What the player should think of after writing the first [done] keys of
/// [san] correctly.
String writingHint(String san, int done) {
  final keys = notationKeys(san);
  if (done == keys.length) return 'enough';
  final key = keys[done];
  final isPiece = RegExp(r'^[KQRBN]$').hasMatch(key);
  if (key.startsWith('O')) return 'castle';
  if (key == 'x' || key == '+' || key == '#') {
    return const {'x': 'takes', '+': 'check', '#': 'mate'}[key]!;
  }
  if (key == '=' || (isPiece && done > 0)) return 'promotion';
  if (isPiece) return 'piece';
  if (done == 0) return keys.contains('x') ? 'pawnTakes' : 'pawn';
  // Between the piece and the square it goes to, a letter or number tells
  // two pieces apart.
  final target = RegExp('[a-h][1-8]').allMatches(san).last.start;
  return done < target ? 'which' : 'square';
}
