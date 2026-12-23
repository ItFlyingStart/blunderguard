import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app/app.dart';

const _credits = '''
Puzzles: Lichess puzzle database, https://database.lichess.org, released under CC0 1.0.

Chess pieces: cburnett set by Colin M.L. Burnett, licensed under the GNU General Public License, version 2 or later.''';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks([
      'BlunderGuard',
    ], await rootBundle.loadString('LICENSE'));
    yield const LicenseEntryWithLineBreaks([
      'Lichess puzzles',
      'cburnett chess pieces',
    ], _credits);
  });
  runApp(const ProviderScope(child: BlunderGuardApp()));
}
