/// Keeps the candidates that follow the rules of chess and have one clearly
/// best solution according to Stockfish.
///
/// A topic and rating band that the target file already has stays as it is, so
/// that players keep their progress. Delete the file to check everything.
///
/// Usage: dart run tool/content/verify_puzzles.dart stockfish.exe
///            candidates.csv tool/content/puzzles.csv
library;

import 'dart:io';
import 'dart:math';

import 'package:blunderguard/domain/puzzle.dart';
import 'package:blunderguard/domain/win_chance.dart';
import 'package:blunderguard/engine/engine_service.dart';
import 'package:blunderguard/engine/search.dart';
import 'package:dartchess/dartchess.dart' show Position;

import 'process_transport.dart';
import 'puzzle_csv.dart';

int nodes(int band) => band < 1800 ? 150000 : 500000;

/// How much better than the second-best move a solution must be.
const minimumGap = 0.15;

/// About 7,500 puzzles over 20 topics and 6 rating bands.
int quota(int band) => band == 600 || band == 1200 ? 63 : 62;

Future<void> main(List<String> args) async {
  final [stockfish, source, target] = args;
  final cells = <(PuzzleTopic, int), List<PuzzleRow>>{};
  for (final row in readPuzzles(source)) {
    cells.putIfAbsent((row.puzzle.topic!, row.band), () => []).add(row);
  }

  final approved = <(PuzzleTopic, int), List<PuzzleRow>>{};
  if (File(target).existsSync()) {
    for (final row in readPuzzles(target)) {
      approved.putIfAbsent((row.puzzle.topic!, row.band), () => []).add(row);
    }
  }

  final engines = [
    for (var i = 0; i < max(1, Platform.numberOfProcessors ~/ 2); i++)
      EngineService(() => ProcessTransport.start(stockfish)),
  ];
  var next = 0;
  Future<SearchResult> search(String fen, int nodes) =>
      engines[next++ % engines.length]
          .search(SearchRequest(fen: fen, nodes: nodes, multiPv: 2))
          .result;

  final rejected = <String, int>{};
  var checked = 0;

  Future<List<PuzzleRow>> fill((PuzzleTopic, int) cell) async {
    if (approved[cell] case final rows?) return rows;
    final candidates = cells[cell]!;
    final wanted = quota(cell.$2);
    final kept = <PuzzleRow>[];
    // Batches are judged in rank order, so the outcome is repeatable.
    for (var i = 0; i < candidates.length && kept.length < wanted;) {
      final batch = candidates.skip(i).take(wanted - kept.length).toList();
      i += batch.length;
      final problems = await Future.wait([
        for (final row in batch)
          _problem(row.puzzle, (fen) => search(fen, nodes(cell.$2))),
      ]);
      for (final (index, problem) in problems.indexed) {
        checked++;
        if (problem == null) {
          kept.add(batch[index]);
        } else {
          rejected.update(problem, (n) => n + 1, ifAbsent: () => 1);
        }
      }
    }
    return kept;
  }

  final keys = cells.keys.toList();
  final results = await Future.wait(keys.map(fill));
  await Future.wait(engines.map((e) => e.dispose()));

  final lines = [
    for (final rows in results)
      for (final row in rows) row.line,
  ];
  File(target).writeAsStringSync('${[puzzleHeader, ...lines].join('\n')}\n');
  stdout.writeln(
    '${lines.length} puzzles; checked $checked, rejected $rejected',
  );
  for (final (i, key) in keys.indexed) {
    if (results[i].length < quota(key.$2)) {
      stdout.writeln('SHORT ${key.$1.name} ${key.$2}: ${results[i].length}');
    }
  }
}

Future<String?> _problem(
  Puzzle puzzle,
  Future<SearchResult> Function(String fen) search,
) async {
  final List<Position> positions;
  try {
    positions = puzzle.replay();
  } on FormatException catch (e) {
    stdout.writeln(e.message);
    return 'invalid';
  }
  for (var i = 1; i < puzzle.moves.length; i += 2) {
    // The app accepts any checkmate, so a mating move needs no comparison.
    if (positions[i + 1].isCheckmate) continue;
    final result = await search(positions[i].fen);
    if (result.bestMove != puzzle.moves[i]) return 'another move is better';
    if (result.lines.length < 2) continue; // The only legal move.
    final [best, second, ...] = result.lines;
    final onlyMate = (best.mateIn ?? 0) > 0 && (second.mateIn ?? 0) <= 0;
    if (!onlyMate && winChance(best) - winChance(second) < minimumGap) {
      return 'a second move is nearly as good';
    }
  }
  return null;
}
