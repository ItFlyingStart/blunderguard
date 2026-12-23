import 'package:blunderguard/engine/engine_service.dart';
import 'package:blunderguard/engine/search.dart';
import 'package:blunderguard/engine/stockfish_transport.dart';
import 'package:dartchess/dartchess.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  test('finds a mate in one', () async {
    final service = EngineService(StockfishTransport.start);
    final result = await service
        .search(SearchRequest(fen: '7k/8/5KQ1/8/8/8/8/8 w - - 0 1', depth: 8))
        .result;
    expect(result.bestMove, 'g6g7');
    expect(result.lines.first.mateIn, 1);
    await service.dispose();
  });

  test('returns several legal lines and handles a finished game', () async {
    final service = EngineService(StockfishTransport.start);
    final result = await service
        .search(SearchRequest(fen: Chess.initial.fen, depth: 8, multiPv: 3))
        .result;
    expect(result.lines, hasLength(3));
    for (final line in result.lines) {
      expect(Chess.initial.isLegal(Move.parse(line.moves.first)!), isTrue);
    }
    final mated = await service
        .search(SearchRequest(fen: '7k/6Q1/5K2/8/8/8/8/8 b - - 0 1', depth: 5))
        .result;
    expect(mated.bestMove, isNull);
    await service.dispose();
  });

  test('cancels a long search promptly and lets play interrupt', () async {
    final service = EngineService(StockfishTransport.start);
    SearchRequest long() => SearchRequest(
      fen: Chess.initial.fen,
      moveTime: const Duration(seconds: 40),
    );
    final cancelled = service.search(long());
    await Future<void>.delayed(const Duration(milliseconds: 500));
    final clock = Stopwatch()..start();
    cancelled.cancel();
    final analysis = service.search(long());
    await Future<void>.delayed(const Duration(milliseconds: 300));
    final play = await service
        .search(
          SearchRequest(
            fen: Chess.initial.fen,
            moveTime: const Duration(milliseconds: 100),
            elo: 1400,
            priority: SearchPriority.play,
          ),
        )
        .result;
    expect(play.bestMove, isNotNull);
    expect(clock.elapsed, lessThan(const Duration(seconds: 5)));
    analysis.cancel();
    await service.dispose();
  });

  test('restarts repeatedly', () async {
    for (var i = 0; i < 5; i++) {
      final service = EngineService(StockfishTransport.start);
      final result = await service
          .search(SearchRequest(fen: Chess.initial.fen, depth: 4))
          .result;
      expect(result.bestMove, isNotNull);
      await service.dispose();
    }
  });

  testWidgets('accepts castling, however it is written', (tester) async {
    // An unaccepted move would close the app, and this test with it.
    final service = EngineService(StockfishTransport.start);
    addTearDown(service.dispose);
    for (final castling in ['e1g1', 'e1h1']) {
      final result = await service
          .search(
            SearchRequest(
              fen: Chess.initial.fen,
              moves: [...'e2e4 e7e5 g1f3 b8c6 f1c4 f8c5'.split(' '), castling],
              depth: 4,
            ),
          )
          .result;
      expect(result.bestMove, isNotNull);
    }
  });
}
