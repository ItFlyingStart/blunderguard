/// Checks what is inside a release APK for one processor type.
///
/// Usage: dart run tool/release/check_apk.dart app-arm64-v8a-release.apk
library;

import 'dart:convert';
import 'dart:io';

const maxMegabytes = 40;

const _required = [
  'assets/flutter_assets/LICENSE',
  'assets/flutter_assets/assets/content/catalogue.db',
  'assets/flutter_assets/assets/content/champions.json',
  'assets/flutter_assets/assets/content/lessons.json',
  'assets/flutter_assets/assets/images/home.webp',
  'flutter_scene_generated/scene.army_classic.',
  'libmultistockfish_light.so',
  'piece_sets/cburnett/',
];

final _forbidden = [
  RegExp('piece_sets/(?!cburnett/)'),
  RegExp('chessground/assets/boards/'),
  RegExp('royal_esplanade'),
  RegExp('libmultistockfish_(?!light)'),
];

void main(List<String> args) {
  final bytes = File(args.single).readAsBytesSync();
  final names = _fileNames(bytes);
  final megabytes = bytes.length / 1e6;
  final problems = [
    for (final part in _required)
      if (!names.any((n) => n.contains(part))) 'missing: $part',
    for (final pattern in _forbidden)
      if (names.where(pattern.hasMatch).firstOrNull case final name?)
        'should have been left out: $name',
    if (megabytes >= maxMegabytes) 'larger than $maxMegabytes MB',
  ];
  stdout.writeln('${names.length} files, ${megabytes.toStringAsFixed(1)} MB');
  problems.forEach(stdout.writeln);
  if (problems.isNotEmpty) exitCode = 1;
}

/// The names in the zip file's central directory.
List<String> _fileNames(List<int> bytes) {
  final names = <String>[];
  int word(int at, int length) =>
      [for (var i = 0; i < length; i++) bytes[at + i] << (8 * i)]
          .reduce((a, b) => a | b);
  var end = bytes.length - 22;
  while (word(end, 4) != 0x06054b50) {
    end--;
  }
  var at = word(end + 16, 4);
  while (word(at, 4) == 0x02014b50) {
    final length = word(at + 28, 2);
    names.add(utf8.decode(bytes.sublist(at + 46, at + 46 + length)));
    at += 46 + length + word(at + 30, 2) + word(at + 32, 2);
  }
  return names;
}
