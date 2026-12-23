/// Compares the tactic finder with the themes Lichess gives its puzzles.
///
/// Usage: dart run tool/coaching/measure_tactics.dart sample.csv [show]
///
/// Each row is `id,fen,moves,themes`. The first half is for tuning and the
/// second half for judging. With a pattern name as second argument, prints
/// disagreements from the first half.
library;

import 'dart:io';

import 'package:blunderguard/domain/tactics.dart';
import 'package:dartchess/dartchess.dart' hide File;

/// A pattern has to be right at least this often to be shown.
const required = 0.9;

const _themes = {
  TacticPattern.backRankMate: ['backRankMate'],
  TacticPattern.checkmate: ['mate'],
  TacticPattern.fork: ['fork'],
  TacticPattern.skewer: ['skewer'],
  TacticPattern.discoveredAttack: [
    'discoveredAttack',
    'discoveredCheck',
    'doubleCheck',
  ],
  TacticPattern.capturingDefender: ['capturingDefender'],
  TacticPattern.trappedPiece: ['trappedPiece'],
  TacticPattern.pin: ['pin'],
  TacticPattern.hangingPiece: ['hangingPiece'],
};

void main(List<String> args) {
  final rows = File(args.first).readAsLinesSync();
  final half = rows.length ~/ 2;
  final show = args.length > 1 ? args[1] : null;
  var shown = 0;
  for (final (name, part) in [
    ('tuning', rows.take(half)),
    ('judging', rows.skip(half)),
  ]) {
    final right = {for (final p in TacticPattern.values) p: 0};
    final wrong = {for (final p in TacticPattern.values) p: 0};
    final tagged = {for (final p in TacticPattern.values) p: 0};
    // What the player would actually see: the first pattern found.
    final chosenRight = {for (final p in TacticPattern.values) p: 0};
    final chosenWrong = {for (final p in TacticPattern.values) p: 0};
    for (final row in part) {
      final [id, fen, movesText, themesText] = row.split(',');
      final themes = themesText.split(' ').toSet();
      final moves = movesText.split(' ');
      final setup = Move.parse(moves.first)!;
      final before = Chess.fromSetup(Setup.parseFen(fen));
      final start = before.play(setup);
      final finder = TacticFinder(
        start,
        moves.sublist(1),
        previous: setup,
        beforePrevious: before,
      );
      TacticPattern? chosen;
      for (final pattern in TacticPattern.values) {
        final matches = _themes[pattern]!.any(themes.contains);
        if (matches) tagged[pattern] = tagged[pattern]! + 1;
        if (finder.check(pattern) == null) continue;
        final counts = matches ? right : wrong;
        counts[pattern] = counts[pattern]! + 1;
        if (chosen == null) {
          chosen = pattern;
          final counts = matches ? chosenRight : chosenWrong;
          counts[pattern] = counts[pattern]! + 1;
        }
        if (!matches && pattern.name == show && shown < 12) {
          shown++;
          stdout.writeln('$id  ${start.fen}  ${moves.skip(1).join(' ')}');
          stdout.writeln('    $themesText');
        }
      }
    }
    if (show != null) return;
    stdout.writeln(name);
    for (final pattern in TacticPattern.values) {
      String share(int a, int b) =>
          b == 0 ? '-' : (100 * a / b).toStringAsFixed(1);
      final all = right[pattern]! + wrong[pattern]!;
      final chosen = chosenRight[pattern]! + chosenWrong[pattern]!;
      stdout.writeln(
        '  ${pattern.name.padRight(18)} '
        'right ${share(right[pattern]!, all).padLeft(5)}% of $all, '
        'when shown ${share(chosenRight[pattern]!, chosen).padLeft(5)}% '
        'of $chosen, finds ${share(right[pattern]!, tagged[pattern]!)}% '
        'of ${tagged[pattern]}',
      );
      if (name == 'judging' &&
          chosen > 0 &&
          chosenRight[pattern]! / chosen < required) {
        exitCode = 1;
      }
    }
  }
}
