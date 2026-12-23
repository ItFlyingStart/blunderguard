import 'package:blunderguard/app/providers.dart';
import 'package:blunderguard/domain/puzzle.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  test('the bundled content opens on the device', () async {
    // The second round finds the copy made by the first.
    for (var i = 0; i < 2; i++) {
      final container = ProviderContainer();
      final catalogue = await container.read(catalogueProvider.future);
      final counts = await catalogue.countByTopic();
      expect(counts.keys.toSet(), PuzzleTopic.values.toSet());
      final puzzles = await catalogue.byTopic(PuzzleTopic.fork, limit: 5);
      expect(puzzles.first.replay(), isNotEmpty);
      expect(await container.read(lessonsProvider.future), isNotEmpty);
      container.dispose();
    }
  });
}
