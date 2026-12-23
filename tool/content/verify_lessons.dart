/// Proves what the lessons teach, and records the evidence for the unit tests.
///
/// Usage: dart run tool/content/verify_lessons.dart stockfish.exe
///
/// Positions with up to seven pieces are looked up in the Lichess tablebase,
/// which is exact. Larger ones are checked with Stockfish.
library;

import 'dart:convert';
import 'dart:io' show HttpClient, HttpException, exitCode, stdout;
import 'dart:io' as io show File;

import 'package:blunderguard/domain/lesson.dart';
import 'package:blunderguard/domain/win_chance.dart';
import 'package:blunderguard/engine/engine_service.dart';
import 'package:blunderguard/engine/search.dart';
import 'package:dartchess/dartchess.dart';

import 'process_transport.dart';

const _evidence = 'tool/content/tablebase.json';

Future<void> main(List<String> args) async {
  final lessons = Lesson.parseAll(
    io.File('assets/content/lessons.json').readAsStringSync(),
  );
  final engine = EngineService(() => ProcessTransport.start(args.single));
  final client = HttpClient();
  final tablebase = <String, Map<String, dynamic>>{};
  var failed = false;
  void report(Lesson lesson, String fen, String problem) {
    failed = true;
    stdout.writeln('${lesson.id}: $problem\n  $fen');
  }

  /// Verdict and moves by verdict, all for the side to move.
  Future<Map<String, dynamic>> lookUp(Position position) async {
    final cached = tablebase[position.fen];
    if (cached != null) return cached;
    final request = await client.getUrl(
      Uri.https('tablebase.lichess.ovh', '/standard', {'fen': position.fen}),
    );
    final response = await request.close();
    final body = await response.transform(utf8.decoder).join();
    if (response.statusCode != 200) {
      throw HttpException('Tablebase: ${response.statusCode} $body');
    }
    await Future<void>.delayed(const Duration(milliseconds: 200));
    final json = jsonDecode(body) as Map<String, dynamic>;
    // A move's category is given for the opponent, who is then to move.
    const flipped = {'win': 'loss', 'loss': 'win', 'draw': 'draw'};
    final moves = <String, List<String>>{};
    for (final move in json['moves'] as List<dynamic>) {
      final {'uci': String uci, 'category': String category} =
          move as Map<String, dynamic>;
      moves.putIfAbsent(flipped[category] ?? category, () => []).add(uci);
    }
    for (final list in moves.values) {
      list.sort();
    }
    return tablebase[position.fen] = {
      'verdict': json['category'],
      'moves': moves,
    };
  }

  for (final lesson in lessons) {
    for (final step in lesson.steps) {
      final claim = step.claim;
      if (claim == null) continue;
      if (claim == LessonClaim.sound) {
        Future<double> chance(List<String> moves) async => winChance(
          (await engine
                  .search(
                    SearchRequest(fen: step.fen, moves: moves, nodes: 5000000),
                  )
                  .result)
              .lines
              .first,
        );
        final best = await chance(const []);
        for (final move in step.accept) {
          final after = 1 - await chance([move]);
          stdout.writeln(
            '${lesson.id}: $move ${after.toStringAsFixed(2)}, '
            'best ${best.toStringAsFixed(2)}',
          );
          if (after < best - 0.05 || after < 0.4) {
            report(lesson, step.fen, '$move is not sound');
          }
        }
        continue;
      }
      if (claim == LessonClaim.best) {
        final good = {...step.accept, ...step.alsoWorks};
        final result = await engine
            .search(
              SearchRequest(
                fen: step.fen,
                nodes: 3000000,
                multiPv: good.length + 1,
              ),
            )
            .result;
        final top = result.lines.take(good.length);
        final gap = winChance(top.last) - winChance(result.lines.last);
        final same = top.map((l) => l.moves.first).toSet();
        if (!same.containsAll(good) || gap < 0.15) {
          report(lesson, step.fen, 'Stockfish: $same, gap $gap');
        } else if (winChance(top.last) < 0.65) {
          report(lesson, step.fen, 'the solution gives no clear advantage');
        }
        continue;
      }
      final entry = await lookUp(step.position);
      if (entry['verdict'] != claim.name) {
        report(lesson, step.fen, 'is a ${entry['verdict']}, not ${claim.name}');
      }
      final moves = entry['moves'] as Map<String, List<String>>;
      final right = {...?moves[claim.name]};
      if (step.goal == LessonGoal.move &&
          right.difference({...step.accept, ...step.alsoWorks}).isNotEmpty) {
        report(lesson, step.fen, 'also ${claim.name}: $right');
      }
      if (step.goal == LessonGoal.move &&
          !right.containsAll([...step.accept, ...step.alsoWorks])) {
        report(lesson, step.fen, 'moves that ${claim.name}: $right');
      }
      // The side being taught must never let its result slip in a line.
      var position = step.position;
      for (final (i, uci) in step.line.indexed) {
        if (i.isEven) {
          final now = await lookUp(position);
          final good = (now['moves'] as Map<String, List<String>>)[claim.name];
          if (!(good ?? const []).contains(uci)) {
            report(lesson, position.fen, '$uci spoils the ${claim.name}');
          }
        }
        position = position.play(Move.parse(uci)!);
      }
    }
  }
  await engine.dispose();
  client.close();
  if (failed) {
    exitCode = 1;
    return;
  }
  io.File(_evidence).writeAsStringSync(
    '${const JsonEncoder.withIndent(' ').convert(tablebase)}\n',
  );
  stdout.writeln('All claims hold. ${tablebase.length} tablebase positions.');
}
