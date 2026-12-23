import 'package:blunderguard/app/providers.dart';
import 'package:blunderguard/domain/notation.dart';
import 'package:dartchess/dartchess.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support.dart';

MoveQuestion _question(
  String fen,
  String san, {
  List<String> options = const [],
}) {
  final position = Chess.fromSetup(Setup.parseFen(fen));
  return MoveQuestion(
    position: position,
    move: position.parseSan(san)!,
    san: san,
    options: options,
  );
}

const _start = 'rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1';
const _capture = 'rnbqkbnr/ppp1pppp/8/3p4/4P3/8/PPPP1PPP/RNBQKBNR w KQkq - 0 2';

void main() {
  Future<void> openLevel(
    WidgetTester tester,
    NotationLevel level,
    String title,
    List<NotationQuestion> questions,
  ) async {
    await TestApp().pump(
      tester,
      overrides: [notationProvider(level).overrideWith((ref) => questions)],
    );
    await tester.tap(navigation(1));
    await tester.pumpAndSettle();
    await tapText(tester, 'Read and write moves');
    await tester.pumpAndSettle();
    await tapText(tester, title);
    await tester.pumpAndSettle();
    await tapText(tester, 'Let’s play');
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, String square) async {
    await tapSquare(tester, square);
    await tester.pumpAndSettle();
  }

  testWidgets('finds squares and earns stars', (tester) async {
    await openLevel(tester, NotationLevel.squares, 'Find the address', const [
      SquareQuestion(Square.e4, coordinates: true),
      SquareQuestion(Square.b7, coordinates: false),
    ]);
    expect(find.text('Tap e4'), findsOne);
    await tap(tester, 'd4');
    expect(find.textContaining('That was d4'), findsOne);
    await tap(tester, 'e4');
    expect(find.text('Tap b7'), findsOne);
    await tap(tester, 'b7');
    expect(find.textContaining('1 mistake'), findsOne);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.star), findsNWidgets(2));
  });

  testWidgets('plays a move from its notation', (tester) async {
    await openLevel(tester, NotationLevel.pieces, 'Who is moving?', [
      _question(_start, 'Nf3'),
    ]);
    expect(find.text('Play Nf3'), findsOne);
    await tap(tester, 'e2');
    await tap(tester, 'e4');
    expect(find.text('Not that one. It means: Knight to f3.'), findsOne);
    await tap(tester, 'g1');
    await tap(tester, 'f3');
    expect(find.text('Yes! Knight to f3.'), findsOne);
  });

  testWidgets('chooses the notation of a move', (tester) async {
    await openLevel(tester, NotationLevel.name, 'Crack the code', [
      _question(_capture, 'exd5', options: ['e5', 'exd5', 'd4', 'd3']),
    ]);
    expect(find.text('From e4 to d5'), findsNothing);
    expect(find.bySemanticsLabel('From e4 to d5'), findsOne);
    await tapText(tester, 'exd5');
    await tester.pumpAndSettle();
    expect(find.text('Yes! Pawn from the e-file takes on d5.'), findsOne);
  });

  testWidgets('writes a move piece by piece', (tester) async {
    await openLevel(tester, NotationLevel.write, 'Write it yourself', [
      _question(_capture, 'exd5'),
    ]);
    Future<void> press(String key) async {
      await tapText(tester, key);
      await tester.pumpAndSettle();
    }

    Future<void> pressIcon(String tooltip) async {
      await tester.ensureVisible(find.byTooltip(tooltip));
      await tester.tap(find.byTooltip(tooltip));
      await tester.pumpAndSettle();
    }

    for (final key in ['e', 'd', '5']) {
      await press(key);
    }
    await pressIcon('Check your answer');
    expect(find.textContaining('Something is taken'), findsOne);
    for (final key in ['x', 'd', '4']) {
      await press(key);
    }
    await pressIcon('Erase the last sign');
    await press('5');
    expect(find.text('exd5'), findsOne);
    await pressIcon('Check your answer');
    expect(find.text('Yes! Pawn from the e-file takes on d5.'), findsOne);
    await press('Next');
    expect(find.textContaining('1 mistake'), findsOne);
  });
}
