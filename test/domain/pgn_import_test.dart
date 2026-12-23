import 'dart:convert';
import 'dart:math';

import 'package:blunderguard/domain/pgn_import.dart';
import 'package:dartchess/dartchess.dart' show Side;
import 'package:flutter_test/flutter_test.dart';

const annotated = r'''
[Event "Club \"A\""]
[Date "2025.03.09"]
[White "Anna"]
[Black "Bram"]
[Result "1-0"]

1. e4 {best by test} e5 2. Qh5 $6 (2. Nf3 Nc6 (2... d6)) 2... Nc6
3. Bc4 Nf6?? 4. Qxf7# 1-0
''';

const second = '''
[White "Cas"]
[Black "Anna"]
[Date "2025.??.??"]
[Result "*"]

1. d4 d5 *
''';

void main() {
  test('reads comments, variations and annotations', () {
    final game = importPgn(annotated).games.single;
    expect(game.sans, ['e4', 'e5', 'Qh5', 'Nc6', 'Bc4', 'Nf6', 'Qxf7#']);
    expect((game.white, game.black, game.result), ('Anna', 'Bram', '1-0'));
    expect(game.date, DateTime(2025, 3, 9));
    expect(game.sideOf('Bram'), Side.black);
    expect(game.moveLabel(5), '3… Nf6');
    expect(game.moveLabel(6), '4. Qxf7#');
  });

  test('reads several games, whatever the line endings', () {
    final text = '\uFEFF$annotated\n$second';
    for (final pgn in [
      text,
      text.replaceAll('\n', '\r\n'),
      text.replaceAll('\n', '\r'),
    ]) {
      final result = importPgn(pgn);
      expect(result.games, hasLength(2));
      expect(result.skipped, 0);
      expect(result.names, ['Anna', 'Bram', 'Cas']);
      expect(result.games.last.date, isNull);
    }
  });

  test('reads bare moves and a custom starting position', () {
    expect(importPgn('1. e4 e5 2. Nf3').games.single.white, '?');
    final endgame = importPgn(
      '[SetUp "1"]\n[FEN "8/8/8/8/8/4k3/4p3/4K3 b - - 0 60"]\n\n60... Kd3 *',
    ).games.single;
    expect(endgame.moveLabel(0), '60… Kd3');
    expect(
      ParsedGame.fromPgn(endgame.toPgn()).positions.last.fen,
      endgame.positions.last.fen,
    );
  });

  test('stores castling the way engines write it', () {
    final game = importPgn('1. e4 e5 2. Nf3 Nc6 3. Bc4 Bc5 4. O-O Nf6 *')
        .games
        .single;
    expect(game.moves[6].uci, 'e1g1');
    expect(game.sans[6], 'O-O');
  });

  test('skips games it cannot trust and keeps the rest', () {
    for (final bad in [
      '[White "X"]\n\n1. e4 e5 2. Ke3 *',
      '[White "X"]\n[Variant "Atomic"]\n\n1. e4 *',
      '[White "X"]\n[FEN "nonsense"]\n\n1. e4 *',
      '[White "X"]\n\n*',
      '[White "X"]\n[FEN "7k/pppppppp/pppppppp/8/8/PPPPPPPP/PPPPPPPP/K7 w - - 0 1"]\n\n1. Kb1 *',
    ]) {
      final result = importPgn('$bad\n\n$annotated');
      expect(result.games.single.white, 'Anna', reason: bad);
      expect(result.skipped, 1, reason: bad);
    }
  });

  test('never throws on damaged text', () {
    final random = Random(3);
    const source = '$annotated\n$second';
    for (var i = 0; i < 2000; i++) {
      final units = source.codeUnits.toList();
      for (var edits = random.nextInt(8); edits >= 0; edits--) {
        final at = random.nextInt(units.length);
        switch (random.nextInt(3)) {
          case 0:
            units.removeAt(at);
          case 1:
            units[at] = 32 + random.nextInt(95);
          default:
            units.insert(at, r'(){}[]"\$;%'.codeUnitAt(random.nextInt(11)));
        }
      }
      final text = String.fromCharCodes(units);
      for (final game in importPgn(text).games) {
        // Whatever is accepted must survive being stored.
        expect(ParsedGame.fromPgn(game.toPgn()).sans, game.sans);
      }
    }
    for (final text in ['', ' \n', '[', '{', '((((', '\u0000', '[White "']) {
      expect(importPgn(text).games, isEmpty, reason: text);
    }
  });

  test('limits size and number of games', () {
    expect(importPgn('x' * (maxPgnLength + 1)).games, isEmpty);
    final many = importPgn(List.filled(103, second).join('\n'));
    expect((many.games.length, many.skipped), (maxGamesPerImport, 3));
  });

  test('reads headers without the moves', () {
    expect(headersOf(annotated), (white: 'Anna', black: 'Bram', result: '1-0'));
    expect(headersOf('1. e4 *').white, '?');
  });

  test('decodes UTF-8 and older Latin-1 files', () {
    expect(decodePgn(utf8.encode('Zoë')), 'Zoë');
    expect(decodePgn(latin1.encode('Zoë')), 'Zoë');
  });
}
