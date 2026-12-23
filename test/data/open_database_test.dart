import 'dart:io';

import 'package:blunderguard/data/database.dart';
import 'package:blunderguard/data/open_database.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Directory folder;
  setUp(() => folder = Directory.systemTemp.createTempSync('blunderguard'));
  tearDown(() => folder.deleteSync(recursive: true));

  test('progress survives a restart', () async {
    var db = AppDatabase(openUserDatabase(() async => folder));
    await db.setSetting(SettingKey.language, 'nl');
    await db.close();
    db = AppDatabase(
      openUserDatabase(
        () async => folder,
        onDamaged: (_) => fail('the file is healthy'),
      ),
    );
    expect(await db.readSetting(SettingKey.language), 'nl');
    await db.close();
  });

  test('a damaged file is kept aside and the app starts fresh', () async {
    final file = File('${folder.path}/blunderguard.sqlite')
      ..writeAsStringSync('this is not a database, but it is long enough' * 50);
    final before = file.readAsBytesSync();
    String? aside;
    final db = AppDatabase(
      openUserDatabase(() async => folder, onDamaged: (path) => aside = path),
    );
    await db.setSetting(SettingKey.language, 'en');
    expect(await db.readSetting(SettingKey.language), 'en');
    expect(File(aside!).readAsBytesSync(), before);
    await db.close();
  });
}
