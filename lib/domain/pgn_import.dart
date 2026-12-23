import 'dart:convert';
import 'dart:typed_data';

import 'package:dartchess/dartchess.dart' hide File;

import 'engine_rules.dart';

/// The largest text accepted, so that a wrong file cannot freeze the app.
const maxPgnLength = 2 * 1024 * 1024;
const maxGamesPerImport = 100;

/// A standard chess game with only legal moves. Variations and comments in the
/// source are left out.
class ParsedGame {
  ParsedGame._(this.headers, this.positions, this.moves, this.sans);

  /// Throws a [FormatException] if [game] is not a legal standard game.
  factory ParsedGame.from(PgnGame<PgnNodeData> game) {
    final positions = <Position>[];
    final moves = <Move>[];
    final sans = <String>[];
    try {
      if (Rule.fromPgn(game.headers['Variant']) != Rule.chess) {
        throw const FormatException('Not a standard chess game');
      }
      positions.add(PgnGame.startingPosition(game.headers));
    } on FormatException {
      rethrow;
    } on Exception catch (e) {
      throw FormatException('Invalid starting position: $e');
    }
    if (!engineAccepts(positions.first)) {
      throw const FormatException('Position cannot be analysed');
    }
    for (final node in game.moves.mainline()) {
      final move = positions.last.parseSan(node.san);
      if (move == null) throw FormatException('Illegal move', node.san);
      final (next, san) = positions.last.makeSan(move);
      moves.add(standardMove(positions.last, move));
      sans.add(san);
      positions.add(next);
    }
    if (moves.isEmpty) throw const FormatException('No moves');
    return ParsedGame._(game.headers, positions, moves, sans);
  }

  factory ParsedGame.fromPgn(String pgn) =>
      ParsedGame.from(PgnGame.parsePgn(pgn));

  final PgnHeaders headers;

  /// The start and the position after each move.
  final List<Position> positions;
  final List<Move> moves;
  final List<String> sans;

  String _header(String name) {
    final value = headers[name]?.trim() ?? '';
    return value.isEmpty ? '?' : value;
  }

  String get white => _header('White');
  String get black => _header('Black');
  String get result => _header('Result');

  /// The date played, if the PGN gives a complete and real one.
  DateTime? get date {
    final parts = (headers['UTCDate'] ?? headers['Date'] ?? '')
        .split('.')
        .map(int.tryParse)
        .toList();
    if (parts case [final year?, final month?, final day?]) {
      final date = DateTime(year, month, day);
      if (date.month == month && date.day == day) return date;
    }
    return null;
  }

  Side? sideOf(String name) => name == white
      ? Side.white
      : name == black
      ? Side.black
      : null;

  String toPgn() {
    final root = PgnNode<PgnNodeData>();
    var node = root;
    for (final san in sans) {
      final child = PgnChildNode(PgnNodeData(san: san));
      node.children.add(child);
      node = child;
    }
    return PgnGame(headers: headers, moves: root, comments: const []).makePgn();
  }

  /// `12. Nf3` or `12… Nf6`.
  String moveLabel(int ply) {
    final position = positions[ply];
    final dots = position.turn == Side.white ? '.' : '…';
    return '${position.fullmoves}$dots ${sans[ply]}';
  }
}

class PgnImport {
  const PgnImport({required this.games, required this.skipped});

  final List<ParsedGame> games;

  /// Games that could not be read, or that came after the limit.
  final int skipped;

  /// Player names, most frequent first.
  List<String> get names {
    final counts = <String, int>{};
    for (final game in games) {
      for (final name in {game.white, game.black}) {
        if (name != '?') counts.update(name, (n) => n + 1, ifAbsent: () => 1);
      }
    }
    return counts.keys.toList()
      ..sort((a, b) => counts[b]!.compareTo(counts[a]!));
  }
}

/// PGN files should be UTF-8, but older ones are often Latin-1.
String decodePgn(Uint8List bytes) {
  try {
    return utf8.decode(bytes);
  } on FormatException {
    return latin1.decode(bytes);
  }
}

/// Just the names and result, which is much cheaper than reading every move.
({String white, String black, String result}) headersOf(String pgn) {
  String header(String name) =>
      RegExp('^\\[$name "(.*)"\\]', multiLine: true)
          .firstMatch(pgn)
          ?.group(1)
          ?.replaceAllMapped(RegExp(r'\\(.)'), (m) => m[1]!) ??
      '?';
  return (
    white: header('White'),
    black: header('Black'),
    result: header('Result'),
  );
}

/// Reads every game in [text]. Never throws: unreadable games are counted.
PgnImport importPgn(String text) {
  if (text.length > maxPgnLength) return const PgnImport(games: [], skipped: 1);
  final normalised = text
      .replaceFirst('\uFEFF', '')
      .replaceAll('\r\n', '\n')
      .replaceAll('\r', '\n');
  final List<PgnGame<PgnNodeData>> parsed;
  try {
    parsed = PgnGame.parseMultiGamePgn(normalised.trim());
  } catch (_) {
    return const PgnImport(games: [], skipped: 1);
  }
  final games = <ParsedGame>[];
  var skipped = 0;
  for (final game in parsed) {
    if (games.length == maxGamesPerImport) {
      skipped++;
      continue;
    }
    try {
      games.add(ParsedGame.from(game));
    } catch (_) {
      skipped++;
    }
  }
  return PgnImport(games: games, skipped: skipped);
}
