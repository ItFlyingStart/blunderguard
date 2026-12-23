import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app/app.dart';

const _credits = '''
Puzzles: Lichess puzzle database, https://database.lichess.org, released under CC0 1.0.

World championship games: Lichess broadcasts and studies, https://lichess.org/page/world-championships. Broadcasts are licensed under CC BY-SA 4.0, https://creativecommons.org/licenses/by-sa/4.0/. Comments and clock times were removed; evaluations and key moments were added for Blunder Guard.

Chess pieces: cburnett set by Colin M.L. Burnett, licensed under the GNU General Public License, version 2 or later.''';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks([
      'Blunder Guard',
    ], await rootBundle.loadString('LICENSE'));
    yield const LicenseEntryWithLineBreaks([
      'Lichess puzzles and broadcasts',
      'cburnett chess pieces',
    ], _credits);
  });
  runApp(const ProviderScope(child: BlunderGuardApp()));
}
