import 'dart:async';

import 'package:blunderguard/engine/engine_service.dart';
import 'package:blunderguard/engine/search.dart';
import 'package:blunderguard/engine/uci_transport.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeTransport implements UciTransport {
  final _out = StreamController<String>();
  final sent = <String>[];
  bool answersStop = true;
  bool disposed = false;

  int get searches => sent.where((c) => c.startsWith('go')).length;

  void emit(String line) => _out.add(line);
  void die() => unawaited(_out.close());

  @override
  Stream<String> get lines => _out.stream;

  @override
  void send(String command) {
    sent.add(command);
    if (command == 'stop' && answersStop) emit('bestmove a2a3');
  }

  @override
  Future<void> dispose() async {
    disposed = true;
    if (!_out.isClosed) unawaited(_out.close());
  }
}

/// A different position for each [name].
String fenOf(String name) =>
    '4k3/8/8/8/8/8/8/4K3 w - - 0 ${name.length}${name.codeUnits.first}';

SearchRequest request(
  String name, {
  SearchPriority priority = SearchPriority.analysis,
}) => SearchRequest(fen: fenOf(name), depth: 5, priority: priority);

void main() {
  late List<FakeTransport> engines;
  late EngineService service;
  FakeTransport engine() => engines.last;

  setUp(() {
    engines = [];
    service = EngineService(
      () async {
        engines.add(FakeTransport());
        return engines.last;
      },
      stopTimeout: const Duration(milliseconds: 30),
      searchTimeout: const Duration(milliseconds: 200),
    );
  });
  tearDown(() => service.dispose());

  test('returns the latest line for each rank', () async {
    final search = service.search(request('one'));
    await pumpEventQueue();
    engine()
      ..emit('info depth 1 multipv 1 score cp 10 pv a2a3')
      ..emit('info depth 2 multipv 2 score mate -3 pv b2b3')
      ..emit('info depth 2 multipv 1 score cp 25 pv e2e4 e7e5')
      ..emit('info depth 3 multipv 1 score cp 99 lowerbound pv h2h4')
      ..emit('bestmove e2e4 ponder e7e5');
    final result = await search.result;
    expect(result.bestMove, 'e2e4');
    expect(result.lines.first.centipawns, 25);
    expect(result.lines.first.moves, ['e2e4', 'e7e5']);
    expect(result.lines.last.mateIn, -3);
  });

  test('reports no move for a finished game', () async {
    final search = service.search(request('mated'));
    await pumpEventQueue();
    engine()
      ..emit('info depth 0 score mate 0')
      ..emit('bestmove (none)');
    final result = await search.result;
    expect(result.bestMove, isNull);
    expect(result.lines.single.mateIn, 0);
  });

  test('cancel stops the search and ignores its late answer', () async {
    final first = service.search(request('one'));
    final second = service.search(request('two'));
    await pumpEventQueue();
    first.cancel();
    await expectLater(first.result, throwsA(isA<SearchCancelled>()));
    await pumpEventQueue();
    expect(engine().sent.last, 'go depth 5');
    expect(engine().sent, contains('position fen ${fenOf('two')}'));
    engine().emit('bestmove d2d4');
    expect((await second.result).bestMove, 'd2d4');
  });

  test('cancelling a queued search never sends it', () async {
    final first = service.search(request('one'));
    final second = service.search(request('two'))..cancel();
    await expectLater(second.result, throwsA(isA<SearchCancelled>()));
    await pumpEventQueue();
    engine().emit('bestmove d2d4');
    await first.result;
    await pumpEventQueue();
    expect(engine().searches, 1);
  });

  test('play interrupts analysis, which then runs again', () async {
    final analysis = service.search(request('analysis'));
    await pumpEventQueue();
    final play = service.search(request('play', priority: SearchPriority.play));
    await pumpEventQueue();
    engine().emit('bestmove g1f3');
    expect((await play.result).bestMove, 'g1f3');
    await pumpEventQueue();
    engine().emit('bestmove d2d4');
    expect((await analysis.result).bestMove, 'd2d4');
    expect(engine().searches, 3);
  });

  test('restarts once after a crash', () async {
    final search = service.search(request('one'));
    await pumpEventQueue();
    engine().die();
    await pumpEventQueue();
    expect(engines, hasLength(2));
    engine().emit('bestmove d2d4');
    expect((await search.result).bestMove, 'd2d4');
  });

  test('reports a second crash and stays usable', () async {
    final search = service.search(request('one'));
    final failed = expectLater(search.result, throwsA(isA<EngineFailure>()));
    await pumpEventQueue();
    engine().die();
    await pumpEventQueue();
    engine().die();
    await failed;
    final next = service.search(request('two'));
    await pumpEventQueue();
    engine().emit('bestmove d2d4');
    expect((await next.result).bestMove, 'd2d4');
  });

  test('replaces an engine that ignores stop', () async {
    final first = service.search(request('one'));
    await pumpEventQueue();
    engine().answersStop = false;
    first.cancel();
    final second = service.search(request('two'));
    await Future<void>.delayed(const Duration(milliseconds: 60));
    expect(engines, hasLength(2));
    expect(engines.first.disposed, isTrue);
    engine().emit('bestmove d2d4');
    expect((await second.result).bestMove, 'd2d4');
  });

  test('dispose cancels everything and closes the engine', () async {
    final first = service.search(request('one'));
    final second = service.search(request('two'));
    await pumpEventQueue();
    await service.dispose();
    await expectLater(first.result, throwsA(isA<SearchCancelled>()));
    await expectLater(second.result, throwsA(isA<SearchCancelled>()));
    expect(engine().disposed, isTrue);
    expect(() => service.search(request('three')), throwsStateError);
  });

  test('rejects unlimited searches and injected commands', () {
    final fen = fenOf('one');
    expect(() => SearchRequest(fen: fen), throwsArgumentError);
    expect(
      () => SearchRequest(fen: '$fen\nquit', depth: 1),
      throwsArgumentError,
    );
  });

  group('never sends what would make Stockfish close the app', () {
    SearchRequest at(String fen, [String moves = '']) => SearchRequest(
      fen: fen,
      moves: moves.split(' ').where((m) => m.isNotEmpty).toList(),
      depth: 1,
    );
    const castling = 'r3k2r/8/8/8/8/8/8/R3K2R';

    test('castling is written as a king move', () {
      expect(at('$castling w KQkq - 0 1', 'e1h1 e8a8').moves, ['e1g1', 'e8c8']);
      expect(at('$castling w KQkq - 0 1', 'e1c1 e8g8').moves, ['e1c1', 'e8g8']);
      // Taking an enemy rook is not castling.
      expect(at('4k3/8/8/8/8/8/8/4Kr2 w - - 0 1', 'e1f1').moves, ['e1f1']);
    });

    test('other input is refused', () {
      const start = 'rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1';
      for (final (fen, moves) in [
        ('x', ''),
        (start, 'e2e5'),
        (start, 'e2e4 quit'),
        ('4k3/8/8/8/8/8/8/8 w - - 0 1', ''),
        ('4k3/8/8/8/8/8/8/1R2K1R1 w GB - 0 1', ''),
      ]) {
        expect(
          () => at(fen, moves),
          throwsArgumentError,
          reason: '$fen $moves',
        );
      }
    });

    // Tried out on Stockfish itself.
    for (final (board, accepted) in [
      ('NNNNNNNN/KNN5', true),
      ('NNNNNNNN/KNNN4', false),
      ('PPPPPPP1/KNNN4', true),
      ('PPPPPPP1/KNNNN3', false),
      ('PPPPPPPP/KQRRBBNN', true),
      ('PPPPPPPP/KBBB4', false),
      ('PPPPPPPP/KRRR4', false),
    ]) {
      test('$board is ${accepted ? 'accepted' : 'refused'}', () {
        expect(
          () => at('k7/pp6/8/8/8/8/$board w - - 0 1'),
          accepted ? returnsNormally : throwsArgumentError,
        );
      });
    }
  });
}
