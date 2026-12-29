import 'dart:convert';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import '../data/catalogue.dart';
import '../data/catalogue_loader.dart';
import '../data/database.dart';
import '../data/game_repository.dart';
import '../data/open_database.dart';
import '../data/plan_repository.dart';
import '../data/progress_repository.dart';
import '../data/trainer_repository.dart';
import '../data/trend_repository.dart';
import '../domain/achievement.dart';
import '../domain/champions.dart';
import '../domain/lesson.dart';
import '../domain/notation.dart';
import '../domain/pattern_quiz.dart';
import '../domain/puzzle.dart';
import '../domain/skill.dart';
import '../domain/trainer_lesson.dart';
import '../domain/trainer_progress.dart';
import '../domain/training_plan.dart';
import '../domain/trend.dart';
import '../domain/woodpecker.dart';
import '../engine/engine_service.dart';
import '../engine/stockfish_transport.dart';

/// Where a damaged database was moved to, if that happened at this start.
final damagedDataProvider = NotifierProvider<DamagedData, String?>(
  DamagedData.new,
);

class DamagedData extends Notifier<String?> {
  @override
  String? build() => null;

  void report(String path) => state = path;
  void dismiss() => state = null;
}

final databaseProvider = Provider<AppDatabase>((ref) {
  final database = AppDatabase(
    openUserDatabase(
      getApplicationSupportDirectory,
      onDamaged: (path) => ref.read(damagedDataProvider.notifier).report(path),
    ),
  );
  ref.onDispose(database.close);
  return database;
});

/// The engine process itself starts with the first search.
final engineProvider = Provider<EngineService>((ref) {
  final service = EngineService(StockfishTransport.start);
  ref.onDispose(service.dispose);
  return service;
});

/// The chosen language code, or null to follow the device.
final languageProvider = StreamProvider<String?>(
  (ref) => ref.watch(databaseProvider).watchSetting(SettingKey.language),
);

final catalogueProvider = FutureProvider<Catalogue>((ref) async {
  final directory = await getApplicationSupportDirectory();
  final catalogue = await openCatalogue(directory, rootBundle);
  ref.onDispose(catalogue.close);
  return catalogue;
});

final lessonsProvider = FutureProvider<List<Lesson>>(
  (ref) async => Lesson.parseAll(
    await rootBundle.loadString('assets/content/lessons.json'),
  ),
);

/// World title matches, the latest first.
final championsProvider = FutureProvider<List<ChampionMatch>>((ref) async {
  // loadString would start an isolate for a file of this size.
  final data = await rootBundle.load('assets/content/champions.json');
  return ChampionMatch.parseAll(utf8.decode(Uint8List.sublistView(data)));
});

/// Results on key moments, by [ChampionMatch.momentKey].
final momentResultsProvider = StreamProvider<Map<String, bool>>(
  (ref) => ref.watch(progressProvider).watchMoments(),
);

/// Replaced in tests.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

final progressProvider = Provider<ProgressRepository>(
  (ref) =>
      ProgressRepository(ref.watch(databaseProvider), ref.watch(clockProvider)),
);

final gamesProvider = Provider<GameRepository>(
  (ref) =>
      GameRepository(ref.watch(databaseProvider), ref.watch(clockProvider)),
);

final gameListProvider = StreamProvider<List<Game>>(
  (ref) => ref.watch(gamesProvider).watchAll(),
);

final gameProvider = StreamProvider.autoDispose.family<Game?, int>(
  (ref, id) => ref.watch(gamesProvider).watch(id),
);

final mistakesProvider = StreamProvider.autoDispose.family<List<Mistake>, int>(
  (ref, gameId) => ref.watch(gamesProvider).watchMistakes(gameId),
);

/// Changes after every exercise, and so refreshes what depends on it.
final _progressChangesProvider = StreamProvider<int>((ref) {
  var count = 0;
  return ref.watch(progressProvider).watchChanges().map((_) => ++count);
});

final summaryProvider = FutureProvider<ProgressSummary>((ref) {
  ref.watch(_progressChangesProvider);
  return ref.watch(progressProvider).summary();
});

final skillsProvider = FutureProvider<Map<PuzzleTopic, Skill>>((ref) async {
  ref.watch(_progressChangesProvider);
  final progress = ref.watch(progressProvider);
  return progress.skills(await ref.watch(catalogueProvider.future));
});

/// Whether the player gets better, by each [Measure].
final trendsProvider = FutureProvider<List<Trend>>((ref) async {
  ref.watch(_progressChangesProvider);
  return TrendRepository(
    ref.watch(databaseProvider),
    ref.watch(progressProvider),
    ref.watch(gamesProvider),
  ).trends(await ref.watch(catalogueProvider.future));
});

final achievementsProvider = FutureProvider<List<Achievement>>((ref) async {
  ref.watch(_progressChangesProvider);
  final progress = ref.watch(progressProvider);
  return progress.achievements(await ref.watch(catalogueProvider.future));
});

typedef DailyPlan = ({List<Puzzle> puzzles, int reviews});

final dailyPlanProvider = FutureProvider<DailyPlan>((ref) async {
  ref.watch(_progressChangesProvider);
  final progress = ref.watch(progressProvider);
  final puzzles = await progress.dailyPuzzles(
    await ref.watch(catalogueProvider.future),
  );
  final seen = await progress.seenCards();
  return (
    puzzles: puzzles,
    reviews: puzzles.where((p) => seen.contains(p.cardId)).length,
  );
});

final plansProvider = Provider<PlanRepository>(
  (ref) => PlanRepository(
    ref.watch(databaseProvider),
    ref.watch(progressProvider),
    ref.watch(clockProvider),
  ),
);

final _planTextProvider = StreamProvider<String?>(
  (ref) => ref.watch(databaseProvider).watchSetting(SettingKey.plan),
);

/// The training plan and today's part of it. Null when there is none.
final planProvider = FutureProvider<PlanProgress?>((ref) async {
  ref.watch(_progressChangesProvider);
  if (await ref.watch(_planTextProvider.future) == null) return null;
  final lessons = await ref.watch(lessonsProvider.future);
  return ref
      .watch(plansProvider)
      .today(await ref.watch(catalogueProvider.future), lessons.length);
});

/// What a new plan would be based on.
final playerStateProvider = FutureProvider.autoDispose<PlayerState>((
  ref,
) async {
  final lessons = await ref.watch(lessonsProvider.future);
  return ref
      .watch(plansProvider)
      .player(await ref.watch(catalogueProvider.future), lessons.length);
});

final completedLessonsProvider = StreamProvider<Set<String>>(
  (ref) => ref.watch(progressProvider).watchCompletedLessons(),
);

/// A single mistake to try again. Empty if its game was deleted.
final mistakeSessionProvider = FutureProvider.autoDispose
    .family<List<Puzzle>, int>((ref, id) async {
      final puzzle = await ref.read(gamesProvider).mistakePuzzle(id);
      return [?puzzle];
    });

/// What a training session consists of: a topic, or null for the daily plan.
final sessionProvider = FutureProvider.autoDispose
    .family<List<Puzzle>, PuzzleTopic?>((ref, topic) async {
      // Read once: the list must not change while it is being solved.
      final catalogue = await ref.read(catalogueProvider.future);
      final progress = ref.read(progressProvider);
      if (topic == null) {
        final daily = await progress.dailyPuzzles(catalogue);
        if (daily.isNotEmpty) return daily;
      }
      return progress.newPuzzles(
        catalogue,
        topics: topic == null ? PuzzleTopic.values : [topic],
        count: dailyGoal,
      );
    });

final trainerRepositoryProvider = Provider<TrainerRepository>(
  (ref) =>
      TrainerRepository(ref.watch(databaseProvider), ref.watch(clockProvider)),
);

/// How far the player is in the calculation trainer.
final trainerProvider = FutureProvider<TrainerProgress>((ref) async {
  final trainer = ref.watch(trainerRepositoryProvider);
  ref.watch(_trainerChangesProvider);
  return trainer.progress(await ref.watch(catalogueProvider.future));
});

final _trainerChangesProvider = StreamProvider<int>((ref) {
  var count = 0;
  return ref
      .watch(trainerRepositoryProvider)
      .watchChanges()
      .map((_) => ++count);
});

/// The lessons of a session, chosen once.
final trainerSessionProvider = FutureProvider.autoDispose
    .family<List<TrainerLesson>, TrainerSession>((ref, session) async {
      final catalogue = await ref.read(catalogueProvider.future);
      if (session case RealGames(:final moves)) {
        final puzzles = await ref
            .read(progressProvider)
            .calculationPuzzles(catalogue, moves: moves, count: 5);
        return puzzles.map(TrainerLesson.fromPuzzle).toList();
      }
      return ref
          .read(trainerRepositoryProvider)
          .lessons(catalogue, session, ref.read(randomProvider));
    });

/// Replaced in tests.
final randomProvider = Provider<Random>((ref) => Random());

final patternQuizProvider = FutureProvider.autoDispose<List<PatternQuestion>>((
  ref,
) async {
  final catalogue = await ref.read(catalogueProvider.future);
  return patternQuiz(
    {
      for (final topic in quizTopics)
        topic: [
          // Short and easy: the question is which pattern it is.
          for (final puzzle in await catalogue.byTopic(topic, maxRating: 1200))
            if (puzzle.moves.length <= 4) puzzle,
        ],
    },
    ref.read(randomProvider),
    count: 8,
  );
});

final notationStarsProvider = StreamProvider<Map<NotationLevel, int>>(
  (ref) => ref.watch(progressProvider).watchNotationStars(),
);

final notationProvider = FutureProvider.autoDispose
    .family<List<NotationQuestion>, NotationLevel>((ref, level) async {
      final matches = await ref.read(championsProvider.future);
      final catalogue = await ref.read(catalogueProvider.future);
      return notationQuestions(
        level,
        games: [for (final match in matches) ...match.games],
        mates: await catalogue.byTopic(PuzzleTopic.mateIn1, maxRating: 1000),
        random: ref.read(randomProvider),
      );
    });

final _woodpeckerChangesProvider = StreamProvider<int>((ref) {
  var count = 0;
  return ref.watch(progressProvider).watchWoodpecker().map((_) => ++count);
});

/// Null when no set was started.
final woodpeckerProvider = FutureProvider<WoodpeckerProgress?>((ref) async {
  ref.watch(_woodpeckerChangesProvider);
  final progress = ref.watch(progressProvider);
  return progress.woodpecker(await ref.watch(catalogueProvider.future));
});

typedef WoodpeckerSession = ({
  WoodpeckerProgress progress,
  List<Puzzle> puzzles,
});

/// What is left of the current round, read once.
final woodpeckerSessionProvider =
    FutureProvider.autoDispose<WoodpeckerSession?>((ref) async {
      final catalogue = await ref.read(catalogueProvider.future);
      final progress = await ref.read(progressProvider).woodpecker(catalogue);
      if (progress == null) return null;
      return (
        progress: progress,
        puzzles: [
          for (final id in progress.remaining) ?await catalogue.puzzle(id),
        ],
      );
    });
