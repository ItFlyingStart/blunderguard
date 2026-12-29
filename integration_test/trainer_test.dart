import 'package:blunderguard/app/providers.dart';
import 'package:blunderguard/domain/trainer_lesson.dart';
import 'package:blunderguard/domain/trainer_solver.dart';
import 'package:blunderguard/engine/endgame_opponent.dart';
import 'package:dartchess/dartchess.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  test('good play passes every kind of endgame, bad play fails', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final catalogue = await container.read(catalogueProvider.future);
    final opponent = EngineOpponent(container.read(engineProvider));
    final entries = await catalogue.trainerEntries();
    for (final type in TrainerType.endgames) {
      // This one is a question.
      if (type == TrainerType.ruleOfSquare) continue;
      final lessons = await catalogue.trainer([
        entries.lastWhere((entry) => entry.type == type).id,
      ]);
      final clock = Stopwatch()..start();
      final play = EndgamePlay(lessons.single);
      play.play(Move.parse(play.answer.firstMoves.first)!);
      // The engine plays both sides.
      while (play.end == null) {
        final (:move, :score) = await opponent.reply(
          play.positions.first,
          play.moves,
        );
        play.playerToMove ? play.play(move) : play.reply(move, score: score);
      }
      final each = clock.elapsedMilliseconds ~/ play.moves.length;
      expect(each, lessThan(1000), reason: type.name);
      expect(play.end!.passed, isTrue, reason: '${type.name}: ${play.end}');
    }

    // Lucena: giving the rook away does not win.
    final lucena = await catalogue.trainer([
      entries.firstWhere((entry) => entry.type == TrainerType.lucena).id,
    ]);
    final play = EndgamePlay(lucena.single)..play(Move.parse('f5f1')!);
    final reply = await opponent.reply(play.positions.first, play.moves);
    play.reply(reply.move, score: reply.score);
    expect(play.end, EndgameEnd.winGone);
  }, timeout: const Timeout(Duration(minutes: 3)));
}
