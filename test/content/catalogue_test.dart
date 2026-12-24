import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:blunderguard/data/catalogue.dart';
import 'package:blunderguard/data/catalogue_loader.dart';
import 'package:blunderguard/domain/puzzle.dart';
import 'package:blunderguard/domain/woodpecker.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../tool/content/puzzle_csv.dart';

/// Reads assets straight from the project folder.
class FolderBundle extends CachingAssetBundle {
  String? version;

  @override
  Future<ByteData> load(String key) async {
    if (key.endsWith('manifest.json') && version != null) {
      return ByteData.sublistView(
        utf8.encode(jsonEncode({'version': version})),
      );
    }
    return ByteData.sublistView(File(key).readAsBytesSync());
  }
}

void main() {
  late Directory directory;
  late Catalogue catalogue;

  setUp(() async {
    directory = Directory.systemTemp.createTempSync('blunderguard');
    catalogue = await openCatalogue(directory, FolderBundle());
  });
  tearDown(() async {
    await catalogue.close();
    directory.deleteSync(recursive: true);
  });

  test('holds exactly the verified puzzles, and all replay legally', () async {
    final source = {
      for (final row in readPuzzles('tool/content/puzzles.csv'))
        row.puzzle.id: row.puzzle,
    };
    expect(source.length, greaterThan(7000));
    var seen = 0;
    for (final topic in PuzzleTopic.values) {
      for (final puzzle in await catalogue.byTopic(topic)) {
        seen++;
        puzzle.replay();
        final original = source[puzzle.id]!;
        expect(
          [puzzle.topic, puzzle.setupFen, puzzle.rating, ...puzzle.moves],
          [
            original.topic,
            original.setupFen,
            original.rating,
            ...original.moves,
          ],
        );
      }
    }
    expect(seen, source.length);
  });

  test('every topic has puzzles at every level', () async {
    final counts = await catalogue.countByTopic();
    expect(counts.keys.toSet(), PuzzleTopic.values.toSet());
    for (final topic in PuzzleTopic.values) {
      for (final rating in [600, 900, 1200, 1500, 1800, 2100]) {
        final puzzles = await catalogue.byTopic(
          topic,
          minRating: rating,
          maxRating: rating + 299,
        );
        expect(puzzles.length, greaterThan(15), reason: '$topic $rating');
      }
    }
  });

  test('has enough puzzles for the largest set at every difficulty', () async {
    for (final level in WoodpeckerLevel.values) {
      final set = woodpeckerSet(
        {
          for (final topic in PuzzleTopic.values)
            topic: await catalogue.byTopic(
              topic,
              minRating: level.minRating,
              maxRating: level.maxRating - 1,
            ),
        },
        woodpeckerDays.keys.last,
        Random(1),
      );
      expect(set, hasLength(woodpeckerDays.keys.last), reason: level.name);
    }
  });

  test('finds one puzzle, and none for an unknown id', () async {
    final first = (await catalogue.byTopic(PuzzleTopic.fork, limit: 1)).single;
    expect((await catalogue.puzzle(first.id))!.moves, first.moves);
    expect(await catalogue.puzzle('missing'), isNull);
  });

  test('cannot be changed', () async {
    await expectLater(
      catalogue.delete(catalogue.puzzles).go(),
      throwsA(anything),
    );
  });

  test('matches the manifest', () {
    final manifest = jsonDecode(
      File('assets/content/manifest.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    final bytes = File('assets/content/catalogue.db').readAsBytesSync();
    expect(manifest['version'], contentVersion(bytes));
  });

  test('a new version replaces the old copy', () async {
    await catalogue.close();
    File('${directory.path}/unrelated.db').writeAsStringSync('keep');
    File('${directory.path}/catalogue_x.db.partial').writeAsStringSync('cut');
    catalogue = await openCatalogue(directory, FolderBundle()..version = 'new');
    expect(await catalogue.countByTopic(), isNotEmpty);
    final names = directory.listSync().map((f) => f.uri.pathSegments.last);
    expect(names.toSet(), {'catalogue_new.db', 'unrelated.db'});
  });
}
