import 'package:blunderguard/app/app.dart';
import 'package:blunderguard/app/providers.dart';
import 'package:blunderguard/data/database.dart';
import 'package:blunderguard/data/open_database.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';

/// Uses the real database file, unlike the widget tests.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('a setting survives reopening the database', (tester) async {
    final first = AppDatabase(openUserDatabase(getApplicationSupportDirectory));
    await first.setSetting(SettingKey.language, 'nl');
    await first.close();

    final second = AppDatabase(
      openUserDatabase(getApplicationSupportDirectory),
    );
    addTearDown(second.close);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(second)],
        child: const BlunderGuardApp(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Je dagelijkse training'), findsOneWidget);
    for (var i = 0; i < 5; i++) {
      await tester.tap(find.byType(NavigationDestination).at(i));
      await tester.pumpAndSettle();
    }
    await second.setSetting(SettingKey.language, null);
    await tester.pumpWidget(const SizedBox());
  });
}
