import 'package:blunderguard/data/database.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support.dart';

void main() {
  late TestApp app;
  setUp(() => app = TestApp());
  AppDatabase db() => app.db;
  Future<void> pumpApp(WidgetTester tester) => app.pump(tester);

  Future<void> openEverySection(WidgetTester tester) async {
    for (var i = 0; i < 5; i++) {
      await tester.tap(find.byType(NavigationDestination).at(i));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
  }

  testWidgets('every section opens', (tester) async {
    await pumpApp(tester);
    expect(find.text('Your daily practice'), findsOneWidget);
    await openEverySection(tester);
    expect(
      find.text(
        'No results yet. Finish your first exercise to see your progress.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('follows a Dutch device', (tester) async {
    tester.platformDispatcher.localesTestValue = const [Locale('nl', 'NL')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    await pumpApp(tester);
    expect(find.text('Je dagelijkse training'), findsOneWidget);
  });

  testWidgets('a chosen language applies at once and is stored', (
    tester,
  ) async {
    await pumpApp(tester);
    await tester.tap(find.byType(PopupMenuButton<void>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Nederlands'));
    await tester.pumpAndSettle();
    expect(find.text('Instellingen'), findsOneWidget);
    // A plain query: awaiting a stream never completes on the fake clock.
    final saved = await db().select(db().settings).get();
    expect(saved.firstWhere((s) => s.key == 'language').value, 'nl');
  });

  testWidgets('fits a small screen with double-size text in both languages', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await pumpApp(tester);
    await openEverySection(tester);
    await db().setSetting(SettingKey.language, 'nl');
    await tester.pumpAndSettle();
    await openEverySection(tester);
  });

  testWidgets('meets contrast, tap size and label guidelines', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpApp(tester);
    await expectLater(tester, meetsGuideline(textContrastGuideline));
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    semantics.dispose();
  });

  testWidgets('closes from the menu', (tester) async {
    final calls = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        calls.add(call.method);
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await pumpApp(tester);
    await tester.tap(find.byType(PopupMenuButton<void>));
    await tester.pumpAndSettle();
    expect(calls, isNot(contains('SystemNavigator.pop')));
    await tester.tap(find.text('Close app'));
    await tester.pumpAndSettle();
    expect(calls, contains('SystemNavigator.pop'));
  });
}
