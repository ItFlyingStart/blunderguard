import 'dart:math';

import 'package:blunderguard/data/database.dart';
import 'package:blunderguard/data/progress_repository.dart';
import 'package:blunderguard/data/trainer_repository.dart';
import 'package:blunderguard/domain/trainer_lesson.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support.dart';

void main() {
  test('results decide what comes next', () async {
    final db = AppDatabase(memoryDatabase());
    addTearDown(db.close);
    final catalogue = await memoryCatalogue(
      const [],
      trainer: [
        for (var i = 1; i <= 30; i++) 'S1-${'$i'.padLeft(4, '0')}',
        for (var i = 1; i <= 10; i++) 'S2-${'$i'.padLeft(4, '0')}',
      ],
    );
    addTearDown(catalogue.close);
    var now = DateTime(2026, 5, 1, 12);
    final trainer = TrainerRepository(db, () => now);
    Future<List<TrainerLesson>> choose(TrainerSession session) =>
        trainer.lessons(catalogue, session, Random(1));

    final first = await choose(const DailySession());
    expect(first, hasLength(10));
    for (final (i, lesson) in first.indexed) {
      await trainer.record(
        lesson.id,
        right: i > 0,
        hint: false,
        duration: const Duration(seconds: 3),
        wrongMove: i > 0 ? null : 1,
      );
    }
    final missed = first.first.id;
    final attempt = await (db.select(
      db.attempts,
    )..where((a) => a.wrongMove.equals(1))).getSingle();
    expect(attempt.cardId, 'trainer:$missed');
    // The trainer has a schedule of its own.
    expect(await db.select(db.reviews).get(), isEmpty);
    expect(await ProgressRepository(db, () => now).doneToday(), 0);

    now = DateTime(2026, 5, 2, 12);
    final second = await choose(const DailySession());
    expect(second.first.id, missed);
    expect(
      second.skip(1).map((l) => l.id).toSet().intersection({
        for (final lesson in first) lesson.id,
      }),
      isEmpty,
    );

    await trainer.report(missed);
    expect(
      (await choose(const DailySession())).map((lesson) => lesson.id),
      isNot(contains(missed)),
    );
    expect((await trainer.progress(catalogue)).reported, {missed});
    await trainer.clearReports();
    expect((await trainer.progress(catalogue)).reported, isEmpty);

    await trainer.startAt(TrainerStage.walk);
    expect((await trainer.progress(catalogue)).stage, TrainerStage.walk);
    final walk = await choose(const StageSession(TrainerStage.walk));
    expect(walk.map((lesson) => lesson.stage).toSet(), {TrainerStage.walk});
  });
}
