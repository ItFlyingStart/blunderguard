import 'package:blunderguard/app/app.dart';
import 'package:blunderguard/app/providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

import '../test/support.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('solves the first puzzle of a real daily training', (
    tester,
  ) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final db = container.read(databaseProvider);
    await db.delete(db.reviews).go();
    await db.delete(db.attempts).go();
    final puzzle = (await container.read(dailyPlanProvider.future))
        .puzzles
        .first;

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const BlunderGuardApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 1));
    final side = puzzle.replay()[1].turn;
    for (var i = 1; i < puzzle.moves.length; i += 2) {
      await playMove(tester, puzzle.moves[i], orientation: side);
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
    }
    // Drawing on and on, for example because of a sound, empties the battery.
    expect(tester.binding.hasScheduledFrame, isFalse);
    expect(find.byIcon(Icons.lightbulb_outline), findsNothing);
    final review = await container.read(progressProvider).review(puzzle.cardId);
    expect(review!.streak, 1);
    await tester.pumpWidget(const SizedBox());
  });
}
