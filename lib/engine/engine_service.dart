import 'dart:async';

import 'search.dart';
import 'uci_transport.dart';

/// A search that has been queued. [result] fails with [SearchCancelled] after
/// [cancel], or [EngineFailure] if the engine could not finish it.
class SearchHandle {
  SearchHandle._(this._service, this.request);

  final EngineService _service;
  final SearchRequest request;
  final _completer = Completer<SearchResult>();
  int _attempts = 0;

  Future<SearchResult> get result => _completer.future;

  void cancel() => _service._cancel(this);
}

/// Shares the single engine process between play and analysis.
///
/// Searches run one at a time. A play search interrupts a running analysis,
/// which is put back at the front of the analysis queue and starts over.
class EngineService {
  EngineService(
    this._start, {
    this.stopTimeout = const Duration(seconds: 5),
    this.searchTimeout = const Duration(seconds: 60),
  });

  final UciTransportFactory _start;

  /// How long the engine gets to answer `stop` before it is restarted.
  final Duration stopTimeout;

  /// Longest a search may take beyond its own time limit.
  final Duration searchTimeout;

  final _queues = {for (final p in SearchPriority.values) p: <SearchHandle>[]};

  UciTransport? _transport;
  StreamSubscription<String>? _subscription;
  SearchHandle? _active;
  Completer<SearchResult?>? _finish;
  Map<int, EngineLine> _lines = {};
  Timer? _watchdog;
  bool _searching = false;
  bool _stopping = false;
  bool _disposed = false;
  Future<void>? _loop;

  SearchHandle search(SearchRequest request) {
    if (_disposed) throw StateError('The engine service is disposed.');
    final handle = SearchHandle._(this, request);
    _queues[request.priority]!.add(handle);
    final active = _active;
    if (active != null &&
        request.priority.index < active.request.priority.index) {
      _stopActive();
    }
    _loop ??= _run();
    return handle;
  }

  /// Fails every outstanding search and stops the engine.
  Future<void> dispose() async {
    if (_disposed) return _loop;
    _disposed = true;
    for (final queue in _queues.values) {
      for (final handle in queue) {
        _fail(handle, const SearchCancelled());
      }
      queue.clear();
    }
    final active = _active;
    if (active != null) {
      _fail(active, const SearchCancelled());
      _stopActive();
    }
    await _loop;
    await _closeTransport();
  }

  void _cancel(SearchHandle handle) {
    if (handle._completer.isCompleted) return;
    _fail(handle, const SearchCancelled());
    _queues[handle.request.priority]!.remove(handle);
    if (identical(handle, _active)) _stopActive();
  }

  void _fail(SearchHandle handle, Object error) {
    if (handle._completer.isCompleted) return;
    // A caller that cancels often no longer listens for the result.
    handle._completer.future.ignore();
    handle._completer.completeError(error);
  }

  SearchHandle? _next() {
    for (final priority in SearchPriority.values) {
      final queue = _queues[priority]!;
      if (queue.isNotEmpty) return queue.removeAt(0);
    }
    return null;
  }

  Future<void> _run() async {
    // Let the caller finish queueing before the first search is chosen.
    await Future<void>.value();
    for (var handle = _next(); handle != null; handle = _next()) {
      _active = handle;
      _stopping = false;
      handle._attempts++;
      SearchResult? result;
      Object? error;
      try {
        result = await _execute(handle.request);
      } catch (e) {
        error = e;
        await _closeTransport();
      }
      _active = null;
      if (handle._completer.isCompleted) continue;
      if (error != null) {
        // One fresh engine is worth trying; a second failure is reported.
        if (handle._attempts < 2) {
          _queues[handle.request.priority]!.insert(0, handle);
        } else {
          _fail(handle, EngineFailure('$error'));
        }
      } else if (result == null) {
        // Interrupted by a more urgent search, which is not its own fault.
        handle._attempts--;
        _queues[handle.request.priority]!.insert(0, handle);
      } else {
        handle._completer.complete(result);
      }
    }
    _loop = null;
  }

  /// Returns null if the search was stopped before it finished.
  Future<SearchResult?> _execute(SearchRequest request) async {
    final transport = await _ensureTransport();
    if (_stopping) return null;
    final finish = _finish = Completer<SearchResult?>();
    // The engine can die while a command is being sent, before the await below.
    finish.future.ignore();
    _lines = {};
    try {
      transport
        ..send('setoption name MultiPV value ${request.multiPv}')
        ..send('setoption name UCI_LimitStrength value ${request.elo != null}');
      if (request.elo case final elo?) {
        transport.send('setoption name UCI_Elo value $elo');
      }
      transport
        ..send(request.positionCommand)
        ..send(request.goCommand);
      _searching = true;
      _watch((request.moveTime ?? Duration.zero) + searchTimeout);
      return await finish.future;
    } finally {
      _searching = false;
      _watchdog?.cancel();
      _finish = null;
    }
  }

  void _stopActive() {
    if (_stopping) return;
    _stopping = true;
    if (!_searching) return;
    try {
      _transport?.send('stop');
      _watch(stopTimeout);
    } catch (e) {
      _abort(e);
    }
  }

  void _watch(Duration limit) {
    _watchdog?.cancel();
    _watchdog = Timer(limit, () => _abort('The engine stopped responding.'));
  }

  void _abort(Object error) {
    final finish = _finish;
    if (finish != null && !finish.isCompleted) finish.completeError(error);
  }

  Future<UciTransport> _ensureTransport() async {
    if (_transport case final running?) return running;
    final transport = await _start();
    _transport = transport;
    _subscription = transport.lines.listen(
      _onLine,
      onError: _abort,
      onDone: () {
        if (!identical(_transport, transport)) return;
        _transport = null;
        _subscription = null;
        _abort('The engine exited.');
        unawaited(transport.dispose());
      },
    );
    return transport;
  }

  Future<void> _closeTransport() async {
    final transport = _transport;
    _transport = null;
    await _subscription?.cancel();
    _subscription = null;
    await transport?.dispose();
  }

  void _onLine(String line) {
    final finish = _finish;
    if (finish == null || finish.isCompleted) return;
    if (line.startsWith('bestmove')) {
      if (_stopping) {
        finish.complete(null);
        return;
      }
      final words = line.trim().split(RegExp(r'\s+'));
      final move = words.length < 2 || words[1] == '(none)' ? null : words[1];
      final ranks = _lines.keys.toList()..sort();
      finish.complete(
        SearchResult(
          bestMove: move,
          lines: [for (final r in ranks) _lines[r]!],
        ),
      );
      return;
    }
    if (EngineLine.tryParse(line) case final parsed?) {
      _lines[parsed.rank] = parsed;
    }
  }
}
