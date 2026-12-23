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
