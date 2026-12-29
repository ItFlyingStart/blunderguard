import 'dart:math';

import 'package:chessground/chessground.dart';
import 'package:dartchess/dartchess.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/engine_rules.dart';
import '../../domain/trainer_text.dart';

/// Every piece is always the same character with the same colour.
const trailColours = {
  Role.pawn: Color(0xfff2cf3a),
  Role.knight: Color(0xff3fae4c),
  Role.bishop: Color(0xff2f7fe0),
  Role.rook: Color(0xffdb3b3b),
  Role.queen: Color(0xff9546d6),
  Role.king: Color(0xffffffff),
};

const right = Color(0xff3fae4c);
const wrong = Color(0xffdb3b3b);

/// A lesson's text in the language of the app.
String lessonText(BuildContext context, String english) =>
    Localizations.localeOf(context).languageCode == 'nl'
    ? trainerDutch(english)
    : english;

/// The trail of [move]. A frog only leaves slime where it lands.
Shape? trail(Position before, Move move) {
  final standard = standardMove(before, move);
  if (standard is! NormalMove) return null;
  final role = before.board.roleAt(standard.from);
  final colour = trailColours[role];
  if (colour == null) return null;
  return role == Role.knight
      ? Circle(color: colour, orig: standard.to)
      : Arrow(color: colour, orig: standard.from, dest: standard.to);
}

/// See-through copies of the pieces that stand elsewhere than on the board.
Set<Shape> ghosts(Position shown, Position actual) => {
  for (final (square, piece) in actual.board.pieces)
    if (shown.board.pieceAt(square) != piece)
      PieceShape(
        piece: piece,
        orig: square,
        pieceAssets: PieceSet.cburnett.assets,
        opacity: 0.6,
      ),
};

/// The nervous egg: it shakes in check and cracks at mate.
Set<Shape> egg(Position position) {
  final king = position.board.kingOf(position.turn);
  if (king == null || !position.isCheck) return const {};
  return {
    CustomShape(
      orig: king,
      child: _Egg(cracked: position.isCheckmate),
    ),
  };
}

class _Egg extends StatelessWidget {
  const _Egg({required this.cracked});

  final bool cracked;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topRight,
    child: FractionallySizedBox(
      widthFactor: 0.42,
      heightFactor: 0.5,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 1, end: 0),
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 900),
        builder: (_, left, child) =>
            Transform.rotate(angle: sin(left * 30) * left * 0.5, child: child),
        child: CustomPaint(painter: _EggPainter(cracked: cracked)),
      ),
    ),
  );
}

class _EggPainter extends CustomPainter {
  const _EggPainter({required this.cracked});

  final bool cracked;

  @override
  void paint(Canvas canvas, Size size) {
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.09
      ..strokeJoin = StrokeJoin.round
      ..color = const Color(0xff3a2a20);
    final shell = Rect.fromLTWH(
      size.width * 0.1,
      size.height * 0.05,
      size.width * 0.8,
      size.height * 0.9,
    );
    canvas
      ..drawOval(shell, Paint()..color = const Color(0xfffff6e0))
      ..drawOval(shell, line);
    if (!cracked) return;
    final crack = Path()..moveTo(shell.left, size.height * 0.5);
    for (var i = 1; i <= 5; i++) {
      crack.lineTo(
        shell.left + shell.width * i / 5,
        size.height * (i.isOdd ? 0.36 : 0.58),
      );
    }
    canvas.drawPath(crack, line);
  }

  @override
  bool shouldRepaint(_EggPainter old) => old.cracked != cracked;
}

/// [moves] in normal notation. The numbers count from the player's first move,
/// also for Black.
String numberedLine(Position start, List<Move> moves) {
  final words = <String>[];
  var position = start;
  for (final (i, move) in moves.indexed) {
    final (next, san) = position.makeSan(move);
    words.add(i.isEven ? '${i ~/ 2 + 1}.$san' : san);
    position = next;
  }
  return words.join(' ');
}
