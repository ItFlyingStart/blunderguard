import 'dart:convert';
import 'dart:io';

import 'package:integration_test/integration_test_driver.dart';

/// Saves the pictures that `integration_test/pictures.dart` makes.
Future<void> main() => integrationDriver(
  responseDataCallback: (data) async {
    final folder = Directory(Platform.environment['OUT'] ?? 'build/pictures');
    await folder.create(recursive: true);
    for (final MapEntry(:key, :value) in (data ?? {}).entries) {
      final bytes = base64Decode(value as String);
      final name = key.contains('.') ? key : '$key.png';
      await File('${folder.path}/$name').writeAsBytes(bytes);
      stdout.writeln('${folder.path}/$name');
    }
  },
);
