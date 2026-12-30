import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../data/trainer_repository.dart';
import '../domain/notation.dart';
import '../domain/puzzle.dart';
import '../domain/trainer_lesson.dart';
import '../features/board3d/look_screen.dart';
import '../features/champions/champion_game_screen.dart';
import '../features/champions/matches_screen.dart';
import '../features/home/home_screen.dart';
import '../features/lesson/lesson_screen.dart';
import '../features/notation/notation_level_screen.dart';
import '../features/notation/notation_screen.dart';
import '../features/plan/plan_screen.dart';
import '../features/play/play_screen.dart';
import '../features/progress/progress_screen.dart';
import '../features/review/game_screen.dart';
import '../features/review/import_screen.dart';
import '../features/review/review_screen.dart';
import '../features/settings/privacy_screen.dart';
import '../features/settings/settings_screen.dart';
import '../features/sound/sound_screen.dart';
import '../features/tour/tour_screen.dart';
import '../features/train/category_screens.dart';
import '../features/train/pattern_quiz_screen.dart';
import '../features/train/puzzle_screen.dart';
import '../features/train/train_screen.dart';
import '../features/trainer/trainer_screen.dart';
import '../features/trainer/trainer_session_screen.dart';
import '../features/woodpecker/woodpecker_runner.dart';
import '../features/woodpecker/woodpecker_screen.dart';
import 'shell.dart';

abstract final class Routes {
  static const home = '/home';
  static const train = '/train';
  static const play = '/play';
  static const review = '/review';
  static const progress = '/progress';
  static const settings = '/settings';
  static const daily = '/training';
  static const import = '/import';
  static String game(int id) => '/game/$id';
  static String mistake(int id) => '/mistake/$id';
  static String topic(PuzzleTopic topic) => '/training/${topic.name}';
  static String calculate(int moves) => '/calculate/$moves';
  static const look = '/look';
  static const sound = '/sound';
  static const privacy = '/privacy';
  static const plan = '/plan';
  static const tour = '/tour';
  static const lessons = '/lessons';
  static const topics = '/topics';
  static const ahead = '/ahead';
  static const trainerSession = '/ahead/session';
  static String trainerStage(TrainerStage stage) =>
      '/ahead/stage/${stage.name}';
  static String trainerEndgame(TrainerType type) =>
      '/ahead/endgame/${type.name}';
  static const patterns = '/patterns';
  static const woodpecker = '/woodpecker';
  static const woodpeckerRound = '/woodpecker/round';
  static const notation = '/notation';
  static String notationLevel(NotationLevel level) => '/notation/${level.name}';
  static const champions = '/champions';
  static String match(String id) => '/champions/$id';
  static String championGame(String match, int index) =>
      '/champions/$match/$index';
  static String lesson(String id) => '/lesson/$id';
}

final routerProvider = Provider<GoRouter>((ref) {
  StatefulShellBranch branch(String path, Widget screen) => StatefulShellBranch(
    routes: [GoRoute(path: path, builder: (_, _) => screen)],
  );

  final router = GoRouter(
    initialLocation: Routes.home,
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => AppShell(shell: shell),
        branches: [
          branch(Routes.home, const HomeScreen()),
          branch(Routes.train, const TrainScreen()),
          branch(Routes.play, const PlayScreen()),
          branch(Routes.review, const ReviewScreen()),
          branch(Routes.progress, const ProgressScreen()),
        ],
      ),
      GoRoute(
        path: Routes.daily,
        builder: (_, _) => const PuzzleScreen(topic: null),
      ),
      GoRoute(
        path: '/training/:topic',
        builder: (_, state) => PuzzleScreen(
          topic: PuzzleTopic.values.asNameMap()[state.pathParameters['topic']],
        ),
      ),
      GoRoute(
        path: '/calculate/:moves',
        builder: (_, state) => TrainerSessionScreen(
          session: RealGames(int.tryParse(state.pathParameters['moves']!) ?? 2),
        ),
      ),
      GoRoute(path: Routes.look, builder: (_, _) => const LookScreen()),
      GoRoute(path: Routes.plan, builder: (_, _) => const PlanScreen()),
      GoRoute(path: Routes.tour, builder: (_, _) => const TourScreen()),
      GoRoute(path: Routes.privacy, builder: (_, _) => const PrivacyScreen()),
      GoRoute(path: Routes.sound, builder: (_, _) => const SoundScreen()),
      GoRoute(path: Routes.lessons, builder: (_, _) => const LessonsScreen()),
      GoRoute(path: Routes.topics, builder: (_, _) => const TopicsScreen()),
      GoRoute(path: Routes.ahead, builder: (_, _) => const TrainerScreen()),
      GoRoute(
        path: Routes.trainerSession,
        builder: (_, _) => const TrainerSessionScreen(session: DailySession()),
      ),
      GoRoute(
        path: '/ahead/stage/:stage',
        builder: (_, state) => TrainerSessionScreen(
          session: StageSession(
            TrainerStage.values.asNameMap()[state.pathParameters['stage']] ??
                TrainerStage.crawl,
          ),
        ),
      ),
      GoRoute(
        path: '/ahead/endgame/:type',
        builder: (_, state) => TrainerSessionScreen(
          session: EndgameSession(
            TrainerType.values.asNameMap()[state.pathParameters['type']] ??
                TrainerType.twoRooks,
          ),
        ),
      ),
      GoRoute(
        path: Routes.patterns,
        builder: (_, _) => const PatternQuizScreen(),
      ),
      GoRoute(
        path: Routes.woodpecker,
        builder: (_, _) => const WoodpeckerScreen(),
      ),
      GoRoute(
        path: Routes.woodpeckerRound,
        builder: (_, _) => const WoodpeckerRunnerScreen(),
      ),
      GoRoute(path: Routes.notation, builder: (_, _) => const NotationScreen()),
      GoRoute(
        path: '/notation/:level',
        builder: (_, state) => NotationLevelScreen(
          level:
              NotationLevel.values.asNameMap()[state.pathParameters['level']] ??
              NotationLevel.squares,
        ),
      ),
      GoRoute(path: Routes.champions, builder: (_, _) => const MatchesScreen()),
      GoRoute(
        path: '/champions/:id',
        builder: (_, state) => MatchScreen(id: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/champions/:id/:game',
        builder: (_, state) => ChampionGameScreen(
          matchId: state.pathParameters['id']!,
          index: int.tryParse(state.pathParameters['game']!) ?? 0,
        ),
      ),
      GoRoute(
        path: '/lesson/:id',
        builder: (_, state) => LessonScreen(id: state.pathParameters['id']!),
      ),
      GoRoute(
        path: Routes.import,
        builder: (_, state) => ImportScreen(
          shared: switch (state.extra) {
            final String text => text,
            _ => null,
          },
        ),
      ),
      GoRoute(
        path: '/game/:id',
        builder: (_, state) =>
            GameScreen(id: int.tryParse(state.pathParameters['id']!) ?? 0),
      ),
      GoRoute(
        path: '/mistake/:id',
        builder: (_, state) => PuzzleScreen.mistake(
          int.tryParse(state.pathParameters['id']!) ?? 0,
        ),
      ),
      GoRoute(path: Routes.settings, builder: (_, _) => const SettingsScreen()),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
