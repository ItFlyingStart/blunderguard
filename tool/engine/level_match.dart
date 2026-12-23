/// Lets neighbouring opponent levels play each other, to check that each one is
/// stronger than the one below.
///
/// Usage: dart run tool/engine/level_match.dart stockfish.exe [games per pair]
library;

import 'dart:io' show Platform, exitCode, stdout;
import 'dart:math';

import 'package:blunderguard/domain/game.dart';
import 'package:blunderguard/domain/opponent.dart';
import 'package:blunderguard/domain/win_chance.dart';
import 'package:blunderguard/engine/engine_service.dart';
import 'package:dartchess/dartchess.dart';

import '../content/process_transport.dart';

const maxPlies = 160;

Future<void> main(List<String> args) async {
  final games = args.length > 1 ? int.parse(args[1]) : 20;
  final engines = [
    for (var i = 0; i < max(1, Platform.numberOfProcessors ~/ 2); i++)
      EngineService(() => ProcessTransport.start(args.first)),
  ];
  final jobs = [
    for (var pair = 0; pair < OpponentLevel.values.length - 1; pair++)
      for (var i = 0; i < games; i++) (pair, i),
  ];
  final scores = List.filled(OpponentLevel.values.length - 1, 0.0);
  final ends = <String, int>{};

  Future<void> work(EngineService engine) async {
    while (jobs.isNotEmpty) {
      final (pair, number) = jobs.removeLast();
      final weak = OpponentLevel.values[pair];
      final strong = OpponentLevel.values[pair + 1];
      final strongSide = number.isEven ? Side.white : Side.black;
      final random = Random(1000 * pair + number);
      var game = ComputerGame(playerSide: strongSide, level: weak);
      // White's chances in the last position searched.
      var white = 0.5;
      while (game.end == null && game.moves.length < maxPlies) {
        final level = game.position.turn == strongSide ? strong : weak;
        final request = level.request(Chess.initial.fen, [
          for (final move in game.moves) move.uci,
        ]);
        final result = await engine.search(request).result;
        final chance = winChance(result.lines.first);
        white = game.position.turn == Side.white ? chance : 1 - chance;
        game = game.play(Move.parse(level.choose(result, random)!)!);
      }
      ends.update(game.end?.name ?? 'long', (n) => n + 1, ifAbsent: () => 1);
      // Weak levels can win everything and still not find a mate, so an
      // unfinished game goes to whoever is clearly winning.
      final winner = game.end != null
          ? game.winner
          : white > 0.85
          ? Side.white
          : white < 0.15
          ? Side.black
          : null;
      scores[pair] += switch (winner) {
        null => 0.5,
        final side => side == strongSide ? 1 : 0,
      };
    }
  }

  await Future.wait(engines.map(work));
  await Future.wait(engines.map((e) => e.dispose()));
  for (final (pair, score) in scores.indexed) {
    stdout.writeln('level ${pair + 2} against ${pair + 1}: $score / $games');
    if (score <= games * 0.6) exitCode = 1;
  }
  stdout.writeln(ends);
}
