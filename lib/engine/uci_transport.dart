import 'package:multistockfish/multistockfish.dart';

/// A running UCI engine process, reduced to lines in and lines out.
///
/// The real implementation only works on Android and iOS. Tests on the host use
/// a scripted fake instead.
abstract interface class UciTransport {
  /// Lines written by the engine. Closes when the engine stops.
  Stream<String> get lines;

  /// Sends one command. Throws if the engine is no longer running.
  void send(String command);

  Future<void> dispose();
}

typedef UciTransportFactory = Future<UciTransport> Function();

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
