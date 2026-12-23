import 'package:blunderguard/app/app.dart';
import 'package:blunderguard/app/providers.dart';
import 'package:blunderguard/data/database.dart';
import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late AppDatabase db;
  setUp(
    () => db = AppDatabase(
      DatabaseConnection(
        NativeDatabase.memory(),
        // Otherwise drift keeps a timer alive after the widget test ends.
        closeStreamsSynchronously: true,
      ),
    ),
  );
  tearDown(() => db.close());

  Future<void> pumpApp(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: const BlunderGuardApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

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
      find.text('Your results will appear here after your first exercise.'),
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
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Nederlands'));
    await tester.pumpAndSettle();
    expect(find.text('Instellingen'), findsOneWidget);
    // A plain query: awaiting a stream never completes on the fake clock.
    expect((await db.select(db.settings).get()).single.value, 'nl');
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
    await db.setSetting(SettingKey.language, 'nl');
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
}
