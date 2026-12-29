import 'dart:io' as io;

import 'package:blunderguard/data/catalogue.dart';
import 'package:blunderguard/domain/engine_rules.dart';
import 'package:blunderguard/domain/lesson.dart' show legalMoves;
import 'package:blunderguard/domain/trainer_lesson.dart';
import 'package:blunderguard/domain/trainer_text.dart';
import 'package:dartchess/dartchess.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

int perft(Position position, int depth) {
  if (depth == 0) return 1;
  var count = 0;
  for (final move in legalMoves(position)) {
    count += perft(position.play(move), depth - 1);
  }
  return count;
}

Position replay(Position start, Iterable<String> moves) =>
    moves.fold(start, (position, uci) {
      final move = Move.parse(uci)!;
      expect(position.isLegal(move), isTrue, reason: 'illegal move $uci');
      return position.play(move);
    });

int balance(Position position, Side side) {
  int points(Side side) =>
      [
        (Role.pawn, 1),
        (Role.knight, 3),
        (Role.bishop, 3),
        (Role.rook, 5),
        (Role.queen, 9),
      ].fold(0, (sum, role) {
        final (kind, value) = role;
        return sum + position.board.piecesOf(side, kind).size * value;
      });
  return points(side) - points(side.opposite);
}

/// The legal moves for which [test] holds, in the way of the lessons.
Set<String> movesWhere(Position position, bool Function(Position) test) => {
  for (final move in legalMoves(position))
    if (test(position.play(move))) trainerUci(position, move),
};

void check(TrainerLesson lesson) {
  final TrainerLesson(:position, :type, :prompt, :answer) = lesson;
  final white = prompt.contains("do White's") || prompt.contains('White piece');
  switch (answer) {
    case ChoiceAnswer(:final accept):
      expect(lesson.choices.toSet().containsAll(accept), isTrue);
      expect(accept, hasLength(1));
    case SquaresAnswer(:final accept) when type == TrainerType.trackPieces:
      final end = replay(position!, lesson.hiddenMoves);
      final side = white ? Side.white : Side.black;
      expect(accept, end.board.bySide(side).squares.toSet());
    case SquaresAnswer(:final accept) when type == TrainerType.loosePieces:
      final board = position!.board;
      final side = white ? Side.white : Side.black;
      expect(accept, {
        for (final square in board.bySide(side).squares)
          if (board.roleAt(square) != Role.pawn &&
              board.roleAt(square) != Role.king &&
              board.attacksTo(square, side).isEmpty)
            square,
      });
    case SquaresAnswer(:final accept) when type == TrainerType.knightJumps:
      final knight = position!.board.occupied.squares.single;
      expect(accept, knightAttacks(knight).squares.toSet());
    case SquaresAnswer(:final accept):
      final [from, to] = [
        for (final match in RegExp(
          '(?:from|to) ([a-h][1-8])',
        ).allMatches(prompt))
          Square.fromName(match[1]!),
      ];
      expect(accept, between(from, to).squares.toSet());
    case MovesAnswer(:final accept):
      expect(accept, movesWhere(position!, (after) => after.isCheck));
    case RouteAnswer(:final example, :final from):
      expect(example.first, from);
      expect(answer.isRight(example.sublist(1)), isTrue);
    case LineAnswer(:final moves, :final finalAccept):
      expect(moves.length.isOdd && finalAccept.contains(moves.last), isTrue);
      final end = replay(position!, moves);
      final last = replay(position, moves.sublist(0, moves.length - 1));
      if (prompt.contains('mate in')) {
        expect(end.isCheckmate, isTrue);
        expect(finalAccept, movesWhere(last, (after) => after.isCheckmate));
      } else {
        expect(
          balance(end, lesson.side) - balance(position, lesson.side),
          greaterThanOrEqualTo(2),
        );
      }
    case PlayAnswer(:final firstMoves, :final sample):
      expect(engineAccepts(position!), isTrue);
      replay(position, sample);
      expect(firstMoves, contains(sample.first));
      for (final move in firstMoves) {
        replay(position, [move]);
      }
  }
  if (type == TrainerType.compare) {
    expect({
      for (final candidate in lesson.candidates) candidate.move,
    }, lesson.choices.toSet());
    expect([
      for (final candidate in lesson.candidates) candidate.grade,
    ], CandidateGrade.values);
  }
  for (final candidate in lesson.candidates) {
    final moves = candidate.movesFrom(position!);
    expect(trainerUci(position, moves.first), candidate.move);
  }
  if (position != null &&
      position.board.kings.size == 2 &&
      (answer is! SquaresAnswer)) {
    expect(position.turn, lesson.side);
  }
  for (final text in [
    prompt,
    lesson.hint,
    lesson.explanation ?? '',
    lesson.picture ?? '',
    for (final candidate in lesson.candidates) candidate.because,
  ]) {
    expect(trainerUntranslated(text), isEmpty);
  }
}

void main() {
  test('the chess rules find every position', () {
    expect(
      [for (var depth = 1; depth <= 4; depth++) perft(Chess.initial, depth)],
      [20, 400, 8902, 197281],
    );
    final hard = Chess.fromSetup(
      Setup.parseFen(
        'r3k2r/p1ppqpb1/bn2pnp1/3PN3/1p2P3/2N2Q1p/PPPBBPPP/R3K2R '
        'w KQkq - 0 1',
      ),
    );
    expect(
      [for (var depth = 1; depth <= 3; depth++) perft(hard, depth)],
      [48, 2039, 97862],
    );
  });

  group('the lessons', () {
    late Catalogue catalogue;
    late List<TrainerEntry> entries;

    setUpAll(() async {
      catalogue = Catalogue(
        NativeDatabase(io.File('assets/content/catalogue.db')),
      );
      entries = await catalogue.trainerEntries();
    });
    tearDownAll(() => catalogue.close());

    test('are all there', () {
      expect(entries, hasLength(10000));
      final counts = <TrainerStage, int>{};
      for (final entry in entries) {
        counts.update(entry.stage, (n) => n + 1, ifAbsent: () => 1);
      }
      expect(counts, {
        TrainerStage.crawl: 2000,
        TrainerStage.walk: 2500,
        TrainerStage.run: 1365,
        TrainerStage.longWalk: 835,
        TrainerStage.longRun: 1000,
        TrainerStage.runFaster: 1300,
        TrainerStage.endgames: 1000,
      });
    });

    for (final stage in TrainerStage.values) {
      test('of ${stage.name} are right, and have a Dutch text', () async {
        final ids = [
          for (final entry in entries)
            if (entry.stage == stage) entry.id,
        ];
        final lessons = await catalogue.trainer(ids);
        expect(lessons, hasLength(ids.length));
        for (final lesson in lessons) {
          try {
            check(lesson);
          } on Object catch (error) {
            fail('${lesson.id}: $error');
          }
          expect(
            lesson.timeLimit,
            stage == TrainerStage.runFaster ? isNotNull : isNull,
          );
        }
      });
    }
  });
}
