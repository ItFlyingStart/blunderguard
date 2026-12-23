import 'dart:io';
import 'dart:math';

import 'package:blunderguard/domain/champions.dart';
import 'package:blunderguard/domain/notation.dart';
import 'package:blunderguard/features/notation/move_words.dart';
import 'package:blunderguard/l10n/app_localizations_en.dart';
import 'package:blunderguard/l10n/app_localizations_nl.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support.dart';

void main() {
  final games = [
    for (final match in ChampionMatch.parseAll(
      File('assets/content/champions.json').readAsStringSync(),
    ))
      ...match.games,
  ];
  List<NotationQuestion> level(NotationLevel level, [int seed = 1]) =>
      notationQuestions(
        level,
        games: games,
        mates: const [blackMatePuzzle],
        random: Random(seed),
      );

  test('every level has exercises, each with a legal move', () {
    const counts = {
      NotationLevel.squares: 10,
      NotationLevel.pieces: 6,
      NotationLevel.signs: 6,
      NotationLevel.special: 5,
      NotationLevel.name: 8,
      NotationLevel.write: 10,
      NotationLevel.game: 33,
    };
    for (final MapEntry(key: name, value: count) in counts.entries) {
      for (var seed = 0; seed < 5; seed++) {
        final questions = level(name, seed);
        expect(questions, hasLength(count), reason: name.name);
        for (final question in questions.whereType<MoveQuestion>()) {
          expect(question.position.isLegal(question.move), isTrue);
          expect(question.position.makeSan(question.move).$2, question.san);
        }
      }
    }
  });

  test('the opera game ends in mate', () {
    final last = level(NotationLevel.game).last as MoveQuestion;
    expect(last.position.play(last.move).isCheckmate, isTrue);
  });

  test('the right notation is one of four different choices', () {
    for (final question in level(NotationLevel.name).cast<MoveQuestion>()) {
      expect(question.options.toSet(), hasLength(4));
      expect(question.options, contains(question.san));
    }
  });

  test('writing hints follow the notation', () {
    List<String> hints(String san) => [
      for (var i = 0; i <= notationKeys(san).length; i++) writingHint(san, i),
    ];
    expect(hints('Nxf3+'), [
      'piece',
      'takes',
      'square',
      'square',
      'check',
      'enough',
    ]);
    expect(hints('exd5'), ['pawnTakes', 'takes', 'square', 'square', 'enough']);
    expect(hints('Nbd2'), ['piece', 'which', 'square', 'square', 'enough']);
    expect(hints('e8=Q#'), [
      'pawn',
      'square',
      'promotion',
      'promotion',
      'mate',
      'enough',
    ]);
    expect(hints('O-O-O'), ['castle', 'enough']);
  });

  test('stars drop with mistakes', () {
    expect([0, 1, 2, 3, 9].map(starsFor), [3, 2, 2, 1, 1]);
  });

  test('moves are read aloud in both languages', () {
    final en = AppLocalizationsEn();
    final nl = AppLocalizationsNl();
    expect(moveInWords(en, 'e4'), 'Pawn to e4');
    expect(moveInWords(en, 'Nxf3+'), 'Knight takes on f3, check');
    expect(moveInWords(en, 'exd5'), 'Pawn from the e-file takes on d5');
    expect(moveInWords(en, 'R1e2'), 'Rook from row 1 to e2');
    expect(
      moveInWords(en, 'bxa8=Q#'),
      'Pawn from the b-file takes on a8, becomes a queen, checkmate',
    );
    expect(moveInWords(en, 'O-O-O'), 'Castles on the queen’s side');
    expect(moveInWords(nl, 'Qxf7#'), 'Dame slaat op f7, schaakmat');
    for (final san in {for (final game in games) ...game.sans}) {
      expect(moveInWords(en, san), isNot(san));
    }
  });
}
