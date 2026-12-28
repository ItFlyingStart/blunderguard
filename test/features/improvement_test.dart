import 'package:blunderguard/data/database.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support.dart';

void main() {
  /// Reviews of one exercise: ten that failed, then [right] of ten that did
  /// not.
  Future<void> reviews(TestApp app, int right) async {
    for (var i = 0; i <= 20; i++) {
      await app.db
          .into(app.db.attempts)
          .insert(
            AttemptsCompanion.insert(
              cardId: 'puzzle:fork',
              attemptedAt: app.now.subtract(Duration(days: 40 - i)),
              correctFirstTry: i > 10 && i <= 10 + right,
              durationMs: 1000,
              scheduled: true,
            ),
          );
    }
  }

  testWidgets('a new player is not asked to look at empty numbers', (
    tester,
  ) async {
    await TestApp().pump(tester);
    expect(find.text('Am I getting better?'), findsNothing);
  });

  testWidgets('home shows the answer and leads to the details', (tester) async {
    await tester.binding.setSurfaceSize(const Size(411, 2400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final app = TestApp();
    await reviews(app, 9);
    await app.pump(tester);
    expect(find.text('Yes, you are getting better!'), findsOneWidget);
    expect(find.textContaining('Memory: From 0% to 90%'), findsOneWidget);
    expect(find.textContaining('6 more analysed games needed'), findsOneWidget);
    await tester.tap(find.text('See my progress'));
    await tester.pumpAndSettle();
    expect(find.text('From 0% to 90%'), findsOneWidget);
    expect(find.textContaining('Memory: better'), findsOneWidget);
  });

  testWidgets('a small change is not called progress', (tester) async {
    await tester.binding.setSurfaceSize(const Size(411, 2400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final app = TestApp();
    await reviews(app, 1);
    await app.pump(tester);
    expect(find.text('You are holding your level so far.'), findsOneWidget);
    expect(find.textContaining('Memory: about the same'), findsOneWidget);
  });
}
