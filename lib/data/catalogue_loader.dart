import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;

import 'catalogue.dart';

const _assets = 'assets/content';

/// SQLite needs a real file, so the bundled catalogue is copied to [directory]
/// the first time each version is used. Older copies are then removed.
Future<Catalogue> openCatalogue(Directory directory, AssetBundle bundle) async {
  final manifest = jsonDecode(
    await bundle.loadString('$_assets/manifest.json'),
  ) as Map<String, dynamic>;
  final name = 'catalogue_${manifest['version']}.db';
  final file = File(p.join(directory.path, name));

  if (!file.existsSync()) {
    await directory.create(recursive: true);
    final data = await bundle.load('$_assets/catalogue.db');
    // Renaming last means an interrupted copy is never opened.
    final partial = File('${file.path}.partial');
    await partial.writeAsBytes(
      data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
      flush: true,
    );
    await partial.rename(file.path);
  }
  for (final other in directory.listSync().whereType<File>()) {
    final otherName = p.basename(other.path);
    if (otherName.startsWith('catalogue_') && otherName != name) {
      await other.delete();
    }
  }

  return Catalogue(
    NativeDatabase.createInBackground(
      file,
      setup: (db) => db.execute('PRAGMA query_only = ON'),
    ),
  );
}
