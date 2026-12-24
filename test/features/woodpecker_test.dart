import 'package:dartchess/dartchess.dart' show Side;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support.dart';

void main() {
  const delay = Duration(milliseconds: 700);

  Future<void> tapAndSettle(WidgetTester tester, String text) async {
    await tapText(tester, text);
    await tester.pumpAndSettle(delay);
  }

  Future<void> move(
    WidgetTester tester,
    String uci, {
    Side orientation = Side.white,
  }) async {
    await playMove(tester, uci, orientation: orientation);
    await tester.pumpAndSettle(delay);
  }

  testWidgets('solves a set twice', (tester) async {
    final app = TestApp();
    await app.pump(tester);
    await tester.tap(navigation(1));
    await tester.pumpAndSettle();
    await tapAndSettle(tester, 'Woodpecker training');
    expect(find.text('5 rounds, in days: 7, 4, 2, 1, 1'), findsOne);
    await tapAndSettle(tester, 'Start round 1');
    expect(find.text('0 of 2 puzzles done'), findsOne);
    expect(find.text('7 days left: about 1 a day'), findsOne);

    // The fork is found at once, the mate only after a wrong move.
    await tapAndSettle(tester, 'Start round 1');
    await move(tester, 'd5e7');
    await move(tester, 'e7c8');
    expect(find.text('Correct, without any help!'), findsOne);
    await tapAndSettle(tester, 'Next');
    await move(tester, 'e8d8', orientation: Side.black);
    expect(find.textContaining('Missed.'), findsOne);
    await move(tester, 'e8e1', orientation: Side.black);
    expect(find.textContaining('counts as missed'), findsOne);
    await tapAndSettle(tester, 'Finish');

    expect(find.text('Round 1 finished!'), findsOne);
    expect(find.textContaining('1 of 2 correct'), findsOne);
    await tapAndSettle(tester, 'Start round 2');
    expect(find.text('4 days left: about 1 a day'), findsOne);
    app.now = app.now.add(const Duration(days: 5));

    // Leaving halfway keeps what was done.
    await tapAndSettle(tester, 'Start round 2');
    await move(tester, 'd5e7');
    await move(tester, 'e7c8');
    expect(find.textContaining('Last round:'), findsOne);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('1 of 2 puzzles done'), findsOne);
    expect(find.textContaining('No problem'), findsOne);
    await tapAndSettle(tester, 'Continue round 2');
    await tapAndSettle(tester, 'Show the move');
    await move(tester, 'e8e1', orientation: Side.black);
    await tapAndSettle(tester, 'Finish');
    expect(find.text('Round 2 finished!'), findsOne);
  });

  testWidgets('stopping asks first', (tester) async {
    await TestApp().pump(tester);
    await tester.tap(navigation(1));
    await tester.pumpAndSettle();
    await tapAndSettle(tester, 'Woodpecker training');
    await tapAndSettle(tester, 'Start round 1');
    await tapAndSettle(tester, 'Stop with this set');
    await tapAndSettle(tester, 'Cancel');
    expect(find.text('0 of 2 puzzles done'), findsOne);
    await tapAndSettle(tester, 'Stop with this set');
    await tapAndSettle(tester, 'Stop');
    expect(find.text('How many puzzles?'), findsOne);
  });
}
