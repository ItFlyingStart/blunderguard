/// Lets neighbouring opponent levels play each other, to check that each one is
/// stronger than the one below.
///
/// Usage: dart run tool/engine/level_match.dart stockfish.exe [games per pair]
/// [first pair] [last pair]
library;

import 'dart:io' show Platform, exitCode, stdout;
import 'dart:math';

import 'package:blunderguard/domain/game.dart';
import 'package:blunderguard/domain/opponent.dart';
import 'package:blunderguard/domain/win_chance.dart';
import 'package:blunderguard/engine/engine_service.dart';
import 'package:blunderguard/engine/search.dart';
import 'package:dartchess/dartchess.dart';

import '../content/process_transport.dart';

const maxPlies = 160;

/// Shorter than in the app, because a computer is several times faster than a
/// phone.
const moveTime = Duration(milliseconds: 100);

/// A game between strong levels stops once it has been decided this long.
const decidedPlies = 8;

Future<void> main(List<String> args) async {
  final games = args.length > 1 ? int.parse(args[1]) : 20;
  final first = args.length > 2 ? int.parse(args[2]) - 1 : 0;
  final last = args.length > 3
      ? int.parse(args[3]) - 1
      : OpponentLevel.values.length - 2;
  final engines = [
    for (var i = 0; i < max(1, Platform.numberOfProcessors ~/ 2); i++)
      EngineService(() => ProcessTransport.start(args.first)),
  ];
  final jobs = [
    for (var pair = first; pair <= last; pair++)
      for (var i = 0; i < games; i++) (pair, i),
  ];
  final scores = List.filled(OpponentLevel.values.length - 1, 0.0);
  final played = List.filled(scores.length, 0);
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
      var decided = 0;
      while (game.end == null &&
          game.moves.length < maxPlies &&
          decided < decidedPlies) {
        final level = game.position.turn == strongSide ? strong : weak;
        final request = level.request(Chess.initial.fen, [
          for (final move in game.moves) move.uci,
        ]);
        final result = await engine
            .search(
              request.moveTime == null
                  ? request
                  : SearchRequest(
                      fen: request.fen,
                      moves: request.moves,
                      moveTime: moveTime,
                      elo: request.elo,
                    ),
            )
            .result;
        final chance = winChance(result.lines.first);
        white = game.position.turn == Side.white ? chance : 1 - chance;
        decided = weak.carelessness == null && (white - 0.5).abs() > 0.45
            ? decided + 1
            : 0;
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
      if (++played[pair] == games) {
        stdout.writeln(
          'level ${pair + 2} against ${pair + 1}: ${scores[pair]} / $games',
        );
      }
    }
  }

  await Future.wait(engines.map(work));
  await Future.wait(engines.map((e) => e.dispose()));
  for (var pair = first; pair <= last; pair++) {
    final score = scores[pair];
    if (score <= games * 0.6) exitCode = 1;
  }
  stdout.writeln(ends);
}
