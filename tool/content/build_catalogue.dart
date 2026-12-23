/// Builds the bundled catalogue from the verified puzzle list.
///
/// Usage: dart run tool/content/build_catalogue.dart
library;

import 'dart:convert';
import 'dart:io';

import 'package:blunderguard/data/catalogue.dart';
import 'package:drift/native.dart';

import 'puzzle_csv.dart';

const _source = 'tool/content/puzzles.csv';
const _target = 'assets/content';

Future<void> main() async {
  final rows = readPuzzles(_source);
  final file = File('$_target/catalogue.db');
  if (file.existsSync()) file.deleteSync();

  final catalogue = Catalogue(NativeDatabase(file));
  await catalogue.batch((batch) {
    batch.insertAll(catalogue.puzzles, [
      for (final (band: _, line: _, :puzzle) in rows)
        PuzzlesCompanion.insert(
          id: puzzle.id,
          topic: puzzle.topic!,
          setupFen: puzzle.setupFen,
          moves: puzzle.moves.join(' '),
          rating: puzzle.rating,
          themes: puzzle.themes.join(' '),
        ),
    ]);
  });
  await catalogue.customStatement('VACUUM');
  await catalogue.close();

  final manifest = {
    'version': contentVersion(file.readAsBytesSync()),
    'puzzles': rows.length,
    'source': 'https://database.lichess.org/#puzzles',
    'licence': 'CC0-1.0',
  };
  File('$_target/manifest.json').writeAsStringSync(
    '${const JsonEncoder.withIndent('  ').convert(manifest)}\n',
  );
  stdout.writeln('$manifest, ${file.lengthSync()} bytes');
}
