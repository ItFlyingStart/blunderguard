/// Builds assets/content/champions.json from the title matches.
///
/// Usage: dart run tool/content/build_champions.dart stockfish.exe
///
/// Evaluations are kept in build/champions/, so that changing a text does not
/// repeat hours of processor time.
library;

import 'dart:convert';
import 'dart:io';
import 'dart:math' show min;

import 'package:blunderguard/domain/game_review.dart';
import 'package:blunderguard/domain/pgn_import.dart';
import 'package:blunderguard/domain/win_chance.dart';
import 'package:blunderguard/engine/engine_service.dart';
import 'package:blunderguard/engine/search.dart';
import 'package:dartchess/dartchess.dart' hide File;

import 'process_transport.dart';

const _source = 'tool/content/champions';
const _nodes = 300000;
const _deepNodes = 2000000;

/// Opening moves are a matter of memory, not of finding.
const _firstPly = 16;
const _maxMoments = 5;

Future<void> main(List<String> args) async {
  final info = jsonDecode(
    File('$_source/matches.json').readAsStringSync(),
  ) as List<dynamic>;
  final cache = Directory('build/champions')..createSync(recursive: true);
  final jobs = <(File, ParsedGame)>[];
  final matches = <Map<String, dynamic>>[];
  for (final match in info.cast<Map<String, dynamic>>()) {
    final id = match['id'] as String;
    final names = (match['names'] as Map<String, dynamic>)
        .cast<String, String>();
    final notes = match['notes'] as Map<String, dynamic>;
    final import = importPgn(File('$_source/$id.pgn').readAsStringSync());
    if (import.skipped > 0) throw FormatException('$id has unreadable games');
    final games = <Map<String, dynamic>>[];
    for (final (i, game) in import.games.indexed) {
      final file = File('${cache.path}/$id-${i + 1}.json');
      if (!file.existsSync()) jobs.add((file, game));
      final headers = game.headers;
      games.add({
        'round': int.parse(headers['Round']!),
        if (headers['Event']!.contains('Tie-break')) 'tieBreak': true,
        'white': names[game.white]!,
        'black': names[game.black]!,
        'result': game.result,
        'opening': headers['Opening'],
        'moves': game.sans.join(' '),
        'note': ?notes['${i + 1}'],
        'evaluation': (file, game),
      });
    }
    matches.add({
      'id': id,
      'year': match['year'],
      'women': match['women'],
      'place': match['place'],
      'players': names.values.toList(),
      'story': match['story'],
      'games': games,
    });
  }

  // Long games first, so that no single one is left running at the end.
  jobs.sort((a, b) => b.$2.moves.length.compareTo(a.$2.moves.length));
  final workers = Platform.numberOfProcessors * 2 ~/ 3;
  await Future.wait([
    for (var i = 0; i < workers; i++)
      () async {
        if (jobs.isEmpty) return;
        final engine = EngineService(() => ProcessTransport.start(args.single));
        while (jobs.isNotEmpty) {
          final (file, game) = jobs.removeAt(0);
          final result = await _evaluate(engine, game);
          file.writeAsStringSync(jsonEncode(result));
        }
        await engine.dispose();
      }(),
  ]);

  for (final match in matches) {
    for (final game in match['games'] as List<Map<String, dynamic>>) {
      final (file, parsed) = game.remove('evaluation') as (File, ParsedGame);
      final evaluation =
          jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
      game['chances'] = evaluation['chances'];
      game['moments'] = _choose(
        parsed,
        (evaluation['moments'] as List<dynamic>).cast<Map<String, dynamic>>(),
      );
    }
  }
  final lines = matches.map(jsonEncode).join(',\n');
  File('assets/content/champions.json').writeAsStringSync('[\n$lines\n]\n');
}

Future<Map<String, dynamic>> _evaluate(
  EngineService engine,
  ParsedGame game,
) async {
  Future<List<EngineLine>> search(int ply, int nodes, int multiPv) async {
    final known = knownEvaluation(game.positions[ply]);
    if (known != null) return [known];
    final result = await engine
        .search(
          SearchRequest(
            fen: game.positions[ply].fen,
            nodes: nodes,
            multiPv: multiPv,
          ),
        )
        .result;
    return result.lines;
  }

  final chances = <int>[];
  final candidates = <int>[];
  for (final (ply, position) in game.positions.indexed) {
    final lines = await search(ply, _nodes, 3);
    chances.add((whiteChance(position, lines.first) * 100).round());
    if (ply < game.moves.length && _worthFinding(game, ply, lines)) {
      candidates.add(ply);
    }
  }
  final moments = <Map<String, dynamic>>[];
  for (final ply in candidates) {
    final position = game.positions[ply];
    final lines = await search(ply, _deepNodes, 3);
    chances[ply] = (whiteChance(position, lines.first) * 100).round();
    if (!_worthFinding(game, ply, lines)) continue;
    final best = acceptableMoves(lines);
    moments.add({
      'ply': ply,
      'best': best,
      'line': lines.first.moves.take(5).toList(),
      'loss': (_gap(lines) * 100).round(),
    });
  }
  return {'chances': chances, 'moments': moments};
}

/// The most instructive of [moments], not too close together, in the order of
/// the game.
List<Map<String, dynamic>> _choose(
  ParsedGame game,
  List<Map<String, dynamic>> moments,
) {
  double value(Map<String, dynamic> moment) {
    final ply = moment['ply'] as int;
    final best = (moment['best'] as List<dynamic>).cast<String>();
    final position = game.positions[ply];
    final missed = !best.contains(game.moves[ply].uci);
    // Outside a pawn ending, a king move is mostly just stepping aside.
    final kingMove =
        position.board.roleAt((Move.parse(best.first)! as NormalMove).from) ==
        Role.king;
    final pawnEnding =
        position.board.occupied ==
        position.board.kings.union(position.board.pawns);
    return min(moment['loss'] as int, 30) / 100 +
        (missed ? 0.15 : 0) -
        (kingMove && !pawnEnding ? 0.2 : 0);
  }

  final sorted = [
    for (final moment in moments)
      if (value(moment) >= 0.12) moment,
  ]..sort((a, b) => value(b).compareTo(value(a)));
  final chosen = <Map<String, dynamic>>[];
  for (final moment in sorted) {
    if (chosen.length == _maxMoments) break;
    final ply = moment['ply'] as int;
    if (chosen.every((c) => ((c['ply'] as int) - ply).abs() >= 6)) {
      chosen.add(moment);
    }
  }
  return chosen..sort((a, b) => (a['ply'] as int).compareTo(b['ply'] as int));
}

/// What the best move that is not good enough gives away.
double _gap(List<EngineLine> lines) =>
    winChance(lines.first) - winChance(lines[acceptableMoves(lines).length]);

bool _worthFinding(ParsedGame game, int ply, List<EngineLine> lines) {
  if (ply < _firstPly || lines.length < 3) return false;
  // Few choices, so there is little to find.
  if (game.positions[ply].isCheck) return false;
  if (acceptableMoves(lines).length > 2 || _gap(lines) < 0.12) return false;
  // Finding the least bad move in a lost position teaches little.
  if (winChance(lines.first) < 0.4) return false;
  // Taking back is a reflex.
  final last = game.moves[ply - 1] as NormalMove;
  final captured = game.positions[ply - 1].board.occupied.has(last.to);
  final best = Move.parse(lines.first.moves.first)! as NormalMove;
  return !(captured && best.to == last.to);
}
