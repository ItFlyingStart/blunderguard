import 'dart:math';

import 'package:blunderguard/domain/trainer_lesson.dart';
import 'package:blunderguard/domain/trainer_progress.dart';
import 'package:blunderguard/domain/trainer_solver.dart';
import 'package:dartchess/dartchess.dart';
import 'package:flutter_test/flutter_test.dart';

/// 1.Bd3+ Kf6 2.Bxh7, where the king has five other replies.
final bishopLine = LineSolver(
  trainerPosition('1k6/7R/2P5/1b1P1K2/8/1r6/8/8 b - - 0 61'),
  const LineAnswer(['b5d3', 'f5f6', 'd3h7'], {'d3h7'}),
);

Move uci(String text) => Move.parse(text)!;

TrainerLesson endgame(
  String fen, {
  TrainerType type = TrainerType.kingPawnWin,
  Side side = Side.white,
  bool win = true,
  Set<String> first = const {},
  bool complete = false,
}) => TrainerLesson(
  id: 'E',
  stage: TrainerStage.endgames,
  type: type,
  side: side,
  position: trainerPosition(fen),
  answer: PlayAnswer(
    win: win,
    firstMoves: first,
    firstMovesComplete: complete,
    parMoves: null,
    sample: const [],
  ),
);

TrainerEntry entry(
  String id, {
  TrainerStage stage = TrainerStage.crawl,
  TrainerType type = TrainerType.squareColour,
  int difficulty = 1,
}) => (id: id, stage: stage, type: type, difficulty: difficulty);

void main() {
  group('a line', () {
    test('is solved in the head, while the board stays the same', () {
      final solver = bishopLine;
      final shown = solver.shown.fen;
      expect(solver.enter(uci('b5a1')), LineStep.illegal);
      expect(solver.actual.fen, shown);
      expect(solver.enter(uci('b5d3')), LineStep.right);
      expect(solver.predicting, isTrue);
      expect(solver.reply, 'Kf6');
      // Possible as well, so it is no mistake.
      expect(solver.enter(uci('f5e5')), LineStep.otherReply);
      expect(solver.wrongMove, isNull);
      expect(solver.moves.last, uci('f5f6'));
      expect(solver.enter(uci('d3h7')), LineStep.solved);
      expect(solver.shown.fen, shown);
    });

    test('stops at the first wrong move', () {
      final solver = LineSolver(bishopLine.shown, bishopLine.answer)
        ..enter(uci('b5d3'))
        ..playReply();
      expect(solver.enter(uci('b8c8')), LineStep.wrong);
      expect((solver.wrongMove, solver.wrongAnswer), (1, uci('b8c8')));
      expect(solver.finished, isTrue);
    });

    test('accepts every good last move, with the right promotion', () {
      LineStep last(String move) => LineSolver(
        trainerPosition('7k/4P3/6K1/8/8/8/8/8 w - - 0 1'),
        const LineAnswer(['e7e8q'], {'e7e8q', 'e7e8r'}),
      ).enter(uci(move));
      expect(last('e7e8q'), LineStep.solved);
      expect(last('e7e8r'), LineStep.solved);
      expect(last('e7e8n'), LineStep.wrong);
    });
  });

  test('squares and routes have to be exact', () {
    final squares = SquaresAnswer({Square.b2, Square.c3});
    expect(squares.isRight({Square.c3, Square.b2}), isTrue);
    expect(squares.isRight({Square.b2}), isFalse);
    expect(squares.isRight({Square.b2, Square.c3, Square.d4}), isFalse);

    const route = RouteAnswer(
      from: Square.c2,
      to: Square.e2,
      hops: 2,
      example: [Square.c2, Square.d4, Square.e2],
    );
    expect(route.isRight([Square.d4, Square.e2]), isTrue);
    // Not in the lesson, but just as short.
    expect(route.isRight([Square.c3, Square.e2]), isFalse);
    expect(route.isRight([Square.e1, Square.e2]), isFalse);
    expect(route.isRight([Square.e2]), isFalse);
    const other = RouteAnswer(
      from: Square.a1,
      to: Square.d4,
      hops: 2,
      example: [Square.a1, Square.b3, Square.d4],
    );
    expect(other.isRight([Square.c2, Square.d4]), isTrue);
  });

  group('an endgame', () {
    test('fails at once after a wrong first move', () {
      const fen = '8/8/8/8/5P2/K1k5/8/8 w - - 0 1';
      final play = EndgamePlay(endgame(fen, first: {'f4f5'}, complete: true))
        ..play(uci('a3a4'));
      expect(play.end, EndgameEnd.wrongStart);
      final other = EndgamePlay(endgame(fen, first: {'f4f5'}))
        ..play(uci('a3a4'));
      expect(other.end, isNull);
    });

    test('is won by mate, or with a new piece that is safe', () {
      final mate = EndgamePlay(
        endgame('k7/8/1K6/8/8/8/8/7R w - - 0 1', type: TrainerType.kingRook),
      )..play(uci('h1h8'));
      expect(mate.end, EndgameEnd.checkmate);
      final safe = EndgamePlay(endgame('8/4P1k1/8/8/8/8/8/K7 w - - 0 1'))
        ..play(uci('e7e8q'));
      expect(safe.end, EndgameEnd.promoted);
      final lost = EndgamePlay(endgame('8/4P1k1/8/8/8/8/8/K7 w - - 0 1'))
        ..play(uci('a1a2'))
        ..reply(uci('g7f7'), score: 0);
      expect(lost.end, EndgameEnd.winGone);
    });

    test('is lost by stalemate', () {
      final play = EndgamePlay(
        endgame('k7/8/1K6/8/8/8/2Q5/8 w - - 0 1', type: TrainerType.kingQueen),
      )..play(uci('c2c7'));
      expect(play.end, EndgameEnd.drawnInstead);
    });

    test('is held by a draw, or for twenty moves', () {
      final drawn = EndgamePlay(
        endgame('8/8/8/8/8/2k5/2P5/K7 b - - 0 1', side: Side.black, win: false),
      )..play(uci('c3c2'));
      expect(drawn.end, EndgameEnd.draw);
      final held = EndgamePlay(
        endgame(
          '6k1/8/8/7r/P7/8/8/K7 b - - 0 1',
          side: Side.black,
          win: false,
          type: TrainerType.philidor,
        ),
      );
      // The king walks along three rows, so that nothing repeats.
      final walk = [
        for (final row in ['abcdefg1', 'gfedcba2', 'abcdefg3'])
          for (final file in row.substring(0, 7).split('')) '$file${row[7]}',
      ];
      const rook = ['h5', 'h8', 'h7', 'h6'];
      for (var i = 0; i < 20; i++) {
        expect(held.end, isNull);
        held
          ..play(uci('${rook[i % 4]}${rook[(i + 1) % 4]}'))
          ..reply(uci('${walk[i]}${walk[i + 1]}'), score: 0);
      }
      expect(held.end, EndgameEnd.held);
      final gone = EndgamePlay(
        endgame('6k1/8/8/8/P7/8/8/K7 b - - 0 1', side: Side.black, win: false),
      )..play(uci('g8f8'));
      gone.reply(uci('a4a5'), score: 700);
      expect(gone.end, EndgameEnd.drawGone);
    });

    test('of Lucena is also won with the last rook', () {
      final play = EndgamePlay(
        endgame('1K6/1P1k4/8/8/8/8/r1R5/8 w - - 0 1', type: TrainerType.lucena),
      )..play(uci('c2a2'));
      expect(play.end, isNull);
      play.reply(uci('d7d6'), score: -900);
      expect(play.end, EndgameEnd.wonRook);
    });
  });

  group('progress', () {
    DateTime day(int day) => DateTime(2026, 5, day, 12);
    var number = 0;

    List<TrainerResult> session(
      int at, {
      int right = 10,
      int size = 10,
      bool hint = false,
      TrainerStage stage = TrainerStage.crawl,
    }) => [
      for (var i = 0; i < size; i++)
        TrainerResult(
          lesson: entry('S${number++}', stage: stage),
          at: day(at),
          right: i < right,
          hint: hint,
        ),
    ];

    test('opens a stage after two good training days', () {
      TrainerProgress of(List<List<TrainerResult>> days) =>
          TrainerProgress([for (final day in days) ...day]);
      final one = of([session(1), session(1)]);
      expect((one.stage, one.goodDays), (TrainerStage.crawl, 1));
      // Rest days between them do not matter.
      final two = of([session(1, right: 8), session(5, right: 8)]);
      expect((two.stage, two.goodDays), (TrainerStage.walk, 0));
      expect(
        of([session(1), session(2, right: 7), session(3)]).stage,
        TrainerStage.crawl,
      );
      // With hints ten lessons are only half right.
      expect(of([session(1, hint: true), session(2)]).goodDays, 1);
      expect(of([session(1), session(2, size: 3, right: 0)]).goodDays, 1);
      // Mistakes later on close nothing.
      expect(
        of([
          session(1),
          session(2),
          for (var i = 3; i < 9; i++) session(i, right: 0),
        ]).stage,
        TrainerStage.walk,
      );
    });

    test('gets harder and easier', () {
      int level(List<TrainerResult> results) =>
          TrainerProgress(results).level(TrainerStage.crawl);
      expect(level(session(1, size: 9, right: 9)), 1);
      expect(level(session(1, right: 8)), 2);
      expect(level([...session(1), ...session(2)]), 3);
      expect(level([...session(1), ...session(2, right: 4)]), 1);
      expect(level([...session(1), ...session(2, right: 6)]), 2);
    });

    test('brings a missed lesson back after 1, 3, 7 and 21 days', () {
      final results = <TrainerResult>[];
      void answer(int at, {required bool right, bool hint = false}) =>
          results.add(
            TrainerResult(
              lesson: entry('X'),
              at: day(at),
              right: right,
              hint: hint,
            ),
          );
      bool due(int at) => TrainerProgress(results).due(day(at)).isNotEmpty;
      answer(1, right: false);
      expect((due(1), due(2)), (false, true));
      answer(2, right: true);
      expect((due(4), due(5)), (false, true));
      answer(5, right: false);
      expect((due(5), due(6)), (false, true));
      answer(6, right: true, hint: true);
      expect((due(6), due(7)), (false, true));
      answer(7, right: true);
      answer(10, right: true);
      expect((due(16), due(17)), (false, true));
      answer(17, right: true);
      expect((due(37), due(38)), (false, true));
      answer(38, right: true);
      expect(due(300), isFalse);
    });

    test('learns an endgame from three different wins in a row', () {
      TrainerProgress after(List<(String, bool)> games) => TrainerProgress([
        for (final (id, right) in games)
          TrainerResult(
            lesson: entry(
              id,
              stage: TrainerStage.endgames,
              type: TrainerType.twoRooks,
            ),
            at: day(1),
            right: right,
          ),
      ]);
      const type = TrainerType.twoRooks;
      expect(after([('a', true), ('b', true), ('b', true)]).wins(type), 2);
      expect(after([('a', true), ('b', false), ('c', true)]).wins(type), 1);
      final learned = after([
        ('a', true),
        ('b', true),
        ('c', true),
        ('d', false),
      ]);
      expect(learned.learned, {type});
    });

    test(
      'fills a session with reviews, warm-up, new lessons and an endgame',
      () {
        final entries = [
          for (final (stage, type) in [
            (TrainerStage.crawl, TrainerType.squareColour),
            (TrainerStage.crawl, TrainerType.sameColour),
            (TrainerStage.walk, TrainerType.mateIn1),
            (TrainerStage.walk, TrainerType.findChecks),
            (TrainerStage.endgames, TrainerType.twoRooks),
            (TrainerStage.endgames, TrainerType.lucena),
          ])
            for (var i = 0; i < 20; i++)
              entry('${type.name}$i', stage: stage, type: type),
        ];
        final missed = [
          for (var i = 0; i < 5; i++)
            TrainerResult(lesson: entries[i], at: day(1), right: false),
        ];
        final progress = TrainerProgress(missed, start: TrainerStage.walk);
        final ids = TrainerPicker(progress, entries, Random(1)).session(day(2));
        int count(String name) => ids.where((id) => id.startsWith(name)).length;
        expect(ids.toSet(), hasLength(10));
        expect(ids.take(3), [
          'squareColour0',
          'squareColour1',
          'squareColour2',
        ]);
        expect(count('squareColour') + count('sameColour'), 5);
        expect((count('mateIn1'), count('findChecks')), (2, 2));
        expect((count('twoRooks'), count('lucena')), (1, 0));

        // Without anything else, the current stage fills the session.
        final first = TrainerPicker(
          TrainerProgress(const []),
          entries,
          Random(1),
        ).session(day(1));
        expect(first, hasLength(10));
        expect(first.where((id) => id.endsWith('Rooks')), isEmpty);
      },
    );

    test('repeats nothing until a kind is used up', () {
      final entries = [for (var i = 0; i < 12; i++) entry('$i')];
      final done = [
        for (final entry in entries.take(9))
          TrainerResult(lesson: entry, at: day(1), right: true),
      ];
      final picker = TrainerPicker(
        TrainerProgress(done, reported: {'11'}),
        entries,
        Random(1),
      );
      final ids = picker.ofStage(TrainerStage.crawl, 10);
      expect(ids.take(2).toSet(), {'9', '10'});
      expect(ids.toSet(), hasLength(10));
      expect(ids, isNot(contains('11')));
    });
  });
}
