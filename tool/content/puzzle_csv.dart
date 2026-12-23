import 'dart:io';

import 'package:blunderguard/domain/puzzle.dart';

const puzzleHeader = 'id,topic,band,fen,moves,rating,themes';

typedef PuzzleRow = ({int band, String line, Puzzle puzzle});

/// Reads the files written by select_candidates.py and verify_puzzles.dart.
/// No field contains a comma or a quote.
List<PuzzleRow> readPuzzles(String path) {
  final lines = File(path).readAsLinesSync();
  if (lines.first != puzzleHeader) {
    throw FormatException('$path: unexpected header ${lines.first}');
  }
  return [
    for (final line in lines.skip(1))
      if (line.split(',') case [
        final id,
        final topic,
        final band,
        final fen,
        final moves,
        final rating,
        final themes,
      ])
        (
          band: int.parse(band),
          line: line,
          puzzle: Puzzle(
            id: id,
            topic: PuzzleTopic.values.byName(topic),
            setupFen: fen,
            moves: moves.split(' '),
            rating: int.parse(rating),
            themes: themes.split(' '),
          ),
        )
      else
        throw FormatException('$path: bad row $line'),
  ];
}

/// A short fingerprint (FNV-1a) that changes whenever the catalogue does.
String contentVersion(List<int> bytes) {
  var hash = 0xcbf29ce484222325;
  for (final byte in bytes) {
    hash = (hash ^ byte) * 0x100000001b3;
  }
  // Dart integers are signed, so drop the top bit.
  return (hash & 0x7fffffffffffffff).toRadixString(16).padLeft(16, '0');
}
