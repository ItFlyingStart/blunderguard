import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:blunderguard/engine/uci_transport.dart';

/// Desktop Stockfish, for checking content on a computer.
class ProcessTransport implements UciTransport {
  ProcessTransport._(this._process);

  final Process _process;

  static Future<UciTransport> start(String executable) async {
    final process = await Process.start(executable, []);
    unawaited(process.stderr.drain<void>());
    return ProcessTransport._(process)..send('uci');
  }

  @override
  late final Stream<String> lines = _process.stdout
      .transform(utf8.decoder)
      .transform(const LineSplitter());

  @override
  void send(String command) {
    // Forget earlier positions, so results do not depend on search order.
    if (command.startsWith('position')) _process.stdin.writeln('ucinewgame');
    _process.stdin.writeln(command);
  }

  @override
  Future<void> dispose() async {
    _process.stdin.writeln('quit');
    await _process.exitCode.timeout(
      const Duration(seconds: 5),
      onTimeout: () {
        _process.kill();
        return -1;
      },
    );
  }
}
