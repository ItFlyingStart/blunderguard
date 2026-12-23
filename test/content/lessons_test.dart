import 'dart:convert';
import 'dart:io' as io;

import 'package:blunderguard/domain/achievement.dart';
import 'package:blunderguard/domain/lesson.dart';
import 'package:blunderguard/domain/puzzle.dart';
import 'package:dartchess/dartchess.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final lessons = Lesson.parseAll(
    io.File('assets/content/lessons.json').readAsStringSync(),
  );
  final tablebase = jsonDecode(
    io.File('tool/content/tablebase.json').readAsStringSync(),
  ) as Map<String, dynamic>;

  test('the achievements know how much there is to learn', () {
    expect(AchievementGoal.allLessons.target, lessons.length);
    expect(AchievementGoal.allTopics.target, PuzzleTopic.values.length);
  });

  test('covers every section with unique lessons', () {
    expect(lessons.map((l) => l.section).toSet(), LessonSection.values.toSet());
    expect(lessons.map((l) => l.id).toSet(), hasLength(lessons.length));
  });

  for (final lesson in lessons) {
    test('${lesson.id} is sound', () {
      final texts = [
        lesson.title,
        lesson.rule,
        for (final step in lesson.steps) ...[step.text, ?step.success],
      ];
      for (final text in texts) {
        expect(text.languages, {'en', 'nl'});
      }
      expect(lesson.steps, isNotEmpty);

      for (final step in lesson.steps) {
        final position = step.position;
        final right = legalMoves(position)
            .where((m) => step.judge(m) == LessonAnswer.solved)
            .map((m) => m.uci)
            .toSet();

        if (step.goal == LessonGoal.watch) {
          expect(step.line, isNotEmpty);
          var current = position;
          for (final uci in step.line) {
            expect(current.isLegal(Move.parse(uci)!), isTrue, reason: uci);
            current = current.play(Move.parse(uci)!);
          }
        } else {
          expect(step.success, isNotNull);
          expect(right, isNotEmpty);
          expect(right.length, lessThan(legalMoves(position).length));
        }
        if (step.goal == LessonGoal.move) {
          expect(right, step.accept.toSet());
          expect(step.claim, isNotNull);
        }
        if (step.claim case LessonClaim.win || LessonClaim.draw) {
          final entry = tablebase[position.fen] as Map<String, dynamic>?;
          expect(entry, isNotNull, reason: 'run verify_lessons.dart again');
          expect(entry!['verdict'], step.claim!.name);
          if (step.goal == LessonGoal.move) {
            final moves = entry['moves'] as Map<String, dynamic>;
            expect({
              ...step.accept,
              ...step.alsoWorks,
            }, (moves[step.claim!.name] as List<dynamic>).toSet());
          }
        }
      }
    });
  }

  test('distinguishes the idea, another good move and a mistake', () {
    final step = lessons.firstWhere((l) => l.id == 'philidor').steps.first;
    LessonAnswer judge(String uci) => step.judge(Move.parse(uci)!);
    expect(judge('a3a6'), LessonAnswer.solved);
    expect(judge('a3a1'), LessonAnswer.alsoWorks);
    expect(judge('a3h3'), LessonAnswer.wrong);
    expect(judge('a3b8'), LessonAnswer.wrong);
  });

  test('every checkmate counts', () {
    final step = lessons.firstWhere((l) => l.id == 'queen-mate').steps.last;
    for (final uci in ['f7e8', 'f7f8', 'f7g7', 'f7h7']) {
      expect(step.judge(Move.parse(uci)!), LessonAnswer.solved);
    }
  });
}
