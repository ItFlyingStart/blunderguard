/// Builds the bundled catalogue from the verified puzzle list and the lessons
/// of the calculation trainer.
///
/// Usage: dart run tool/content/build_catalogue.dart
library;

import 'dart:convert';
import 'dart:io';

import 'package:blunderguard/data/catalogue.dart';
import 'package:blunderguard/domain/trainer_lesson.dart';
import 'package:drift/native.dart';

import 'puzzle_csv.dart';

const _source = 'tool/content/puzzles.csv';
const _lessons = 'plan/Trainer/chess-calculation-trainer/lessons';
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
  final lessons = _trainerLessons();
  await catalogue.batch(
    (batch) => batch.insertAll(catalogue.trainerLessons, lessons),
  );
  await catalogue.customStatement('VACUUM');
  await catalogue.close();

  final manifest = {
    'version': contentVersion(file.readAsBytesSync()),
    'puzzles': rows.length,
    'source': 'https://database.lichess.org/#puzzles',
    'licence': 'CC0-1.0',
    'trainerLessons': lessons.length,
  };
  File('$_target/manifest.json').writeAsStringSync(
    '${const JsonEncoder.withIndent('  ').convert(manifest)}\n',
  );
  stdout.writeln('$manifest, ${file.lengthSync()} bytes');
}

List<TrainerLessonsCompanion> _trainerLessons() {
  // `mate-in-1` becomes `mateIn1`.
  String name(String text) =>
      text.replaceAllMapped(RegExp('-(.)'), (match) => match[1]!.toUpperCase());
  dynamic read(String file) =>
      jsonDecode(File('$_lessons/$file').readAsStringSync());

  final index = read('index.json') as Map<String, dynamic>;
  return [
    for (final stage in index['stages'] as List<dynamic>)
      for (final lesson in read(
        (stage as Map<String, dynamic>)['file'] as String,
      ) as List<dynamic>)
        if (lesson case {
          'id': final String id,
          'stage': final String stage,
          'type': final String type,
          'difficulty': final int difficulty,
        })
          TrainerLessonsCompanion.insert(
            id: id,
            stage: TrainerStage.values.byName(name(stage)),
            type: TrainerType.values.byName(name(type)),
            difficulty: difficulty,
            content: jsonEncode({
              for (final MapEntry(:key, :value)
                  in (lesson as Map<String, dynamic>).entries)
                if (!const {'id', 'stage', 'type', 'difficulty'}.contains(key))
                  key: value,
            }),
          )
        else
          throw FormatException('Unusable lesson', lesson),
  ];
}
