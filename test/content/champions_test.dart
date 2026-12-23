import 'dart:io' as io;

import 'package:blunderguard/domain/champions.dart';
import 'package:blunderguard/domain/engine_rules.dart';
import 'package:dartchess/dartchess.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final matches = ChampionMatch.parseAll(
    io.File('assets/content/champions.json').readAsStringSync(),
  );

  test('has every title match, with its known result', () {
    String score(ChampionMatch m, {bool tieBreak = false}) =>
        [for (final player in m.players) m.points(player, tieBreak: tieBreak)]
            .join('-');
    expect(
      {
        for (final m in matches)
          m.id: [
            m.players.first,
            score(m),
            if (m.hasTieBreak) score(m, tieBreak: true),
          ],
      },
      {
        '2026-gukesh-sindarov': ['Sindarov', '7.5-5.5'],
        'w2025-ju-tan': ['Ju', '6.5-2.5'],
        '2024-ding-gukesh': ['Gukesh', '7.5-6.5'],
        'w2023-ju-lei': ['Ju', '6.5-5.5'],
        '2023-ding-nepomniachtchi': ['Ding', '7.0-7.0', '2.5-1.5'],
        '2021-carlsen-nepomniachtchi': ['Carlsen', '7.5-3.5'],
        'w2020-ju-goryachkina': ['Ju', '6.0-6.0', '2.5-1.5'],
        '2018-carlsen-caruana': ['Carlsen', '6.0-6.0', '3.0-0.0'],
        'w2018-tan-ju': ['Ju', '5.5-4.5'],
        '2016-carlsen-karjakin': ['Carlsen', '6.0-6.0', '3.0-1.0'],
        'w2016-muzychuk-hou': ['Hou', '6.0-3.0'],
      },
    );
  });

  for (final match in matches) {
    test('${match.id} is sound', () {
      expect(match.games.any((game) => game.note != null), isTrue);
      for (final text in [
        match.story,
        match.place,
        for (final game in match.games) ?game.note,
      ]) {
        expect(text.languages, {'en', 'nl'});
        expect(text.forLanguage('en'), isNotEmpty);
        expect(text.forLanguage('nl'), isNotEmpty);
      }
      for (final game in match.games) {
        expect({game.white, game.black}, match.players.toSet());
        final (:positions, :moves) = game.replay();
        expect(game.whiteChances, hasLength(positions.length));
        expect(game.whiteChances, everyElement(inInclusiveRange(0, 100)));
        for (final moment in game.moments) {
          var position = positions[moment.ply];
          expect(moment.ply, lessThan(moves.length));
          expect(moment.loss, greaterThanOrEqualTo(12));
          expect(moment.best, hasLength(inInclusiveRange(1, 2)));
          for (final uci in moment.best) {
            final move = Move.parse(uci)!;
            expect(position.isLegal(move), isTrue);
            // The answer is compared in this notation.
            expect(standardMove(position, move).uci, uci);
          }
          expect(moment.line.first, moment.best.first);
          for (final uci in moment.line) {
            position = position.play(Move.parse(uci)!);
          }
        }
      }
    });
  }
}
