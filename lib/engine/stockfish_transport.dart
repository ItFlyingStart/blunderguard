import 'package:multistockfish/multistockfish.dart';

import 'uci_transport.dart';

/// Stockfish with its small embedded network, so it needs no download.
class StockfishTransport implements UciTransport {
  StockfishTransport._(this._engine);

  final Stockfish _engine;

  static Future<UciTransport> start() async =>
      StockfishTransport._(await Stockfish.create());

  @override
  Stream<String> get lines => _engine.stdout;

  @override
  void send(String command) => _engine.stdin = command;

  @override
  Future<void> dispose() => _engine.dispose();
}
