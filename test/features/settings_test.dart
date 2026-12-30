import 'dart:convert';
import 'dart:io';

import 'package:blunderguard/data/database.dart';
import 'package:blunderguard/features/settings/backup_section.dart';
import 'package:blunderguard/features/settings/privacy_screen.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support.dart';

void main() {
  testWidgets('shows the whole privacy policy, without internet', (
    tester,
  ) async {
    final policy = File('docs/PRIVACY.md').readAsStringSync();
    for (final dutch in [false, true]) {
      final blocks = policyBlocks(policy, dutch: dutch);
      expect(blocks.first, dutch ? 'Privacybeleid' : 'Privacy policy');
      expect(blocks.last, contains('@'));
      expect(blocks.join(), isNot(matches('[*<>#]')));
    }
    await TestApp().pump(tester);
    await tester.tap(find.byType(PopupMenuButton<void>));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pumpAndSettle();
    await tapText(tester, 'Privacy');
    await tester.pumpAndSettle();
    expect(find.text('Privacy policy'), findsOneWidget);
    expect(find.textContaining('• Offline.'), findsOneWidget);
  });

  testWidgets('saves, restores and refuses backups', (tester) async {
    final app = TestApp();
    Uint8List? file;
    var broken = false;
    await app.db.setSetting(SettingKey.playerName, 'Bram');
    await app.pump(
      tester,
      overrides: [
        saveFileProvider.overrideWithValue((name, bytes) async {
          expect(name, 'blunderguard-2026-05-01.json');
          if (broken) throw PlatformException(code: 'full');
          file = bytes;
          return true;
        }),
        pickBackupProvider.overrideWithValue(() async => file),
      ],
    );
    await tester.tap(find.byType(PopupMenuButton<void>));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pumpAndSettle();

    Future<void> tap(String text) async {
      ScaffoldMessenger.of(tester.element(find.byType(ListView)))
          .clearSnackBars();
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text(text),
        100,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.ensureVisible(find.text(text));
      await tester.pumpAndSettle();
      await tester.tap(find.text(text));
      await tester.pumpAndSettle();
    }

    await tap('Save a backup');
    expect(find.text('Backup saved.'), findsOneWidget);
    broken = true;
    await tap('Save a backup');
    expect(find.text('The backup could not be saved.'), findsOneWidget);

    await app.db.setSetting(SettingKey.playerName, 'Anna');
    await tap('Restore a backup');
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(await app.db.readSetting(SettingKey.playerName), 'Anna');
    await tap('Restore a backup');
    await tester.tap(find.text('Replace'));
    await tester.pumpAndSettle();
    expect(find.text('Your progress has been restored.'), findsOneWidget);
    expect(await app.db.readSetting(SettingKey.playerName), 'Bram');

    file = utf8.encode('nonsense');
    await tap('Restore a backup');
    await tester.tap(find.text('Replace'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Nothing was changed'), findsOneWidget);
  });

  testWidgets('offers the board and pieces, with 3D on or off', (tester) async {
    final app = TestApp();
    await app.db.setSetting(SettingKey.boardLook, 'winter,china,robots');
    await app.pump(tester);
    await tester.tap(find.byType(PopupMenuButton<void>));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pumpAndSettle();
    expect(
      find.text('Winter kingdom. White: Imperial China. Black: Robots.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Board and pieces'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Classic').first);
    await tester.pumpAndSettle();
    expect(
      await app.db.readSetting(SettingKey.boardLook),
      'classic,china,robots',
    );
  });
}
