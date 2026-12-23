import 'package:blunderguard/app/providers.dart';
import 'package:blunderguard/domain/champions.dart';
import 'package:dartchess/dartchess.dart' show Side;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support.dart';

/// Scholar's mate, with a moment the player found and one they missed.
ChampionMatch _match() => ChampionMatch.fromJson({
  'id': 'test',
  'year': 2024,
  'women': false,
  'place': {'en': 'Utrecht', 'nl': 'Utrecht'},
  'players': ['Anna', 'Bram'],
  'story': {'en': 'A short match.', 'nl': 'Een korte match.'},
  'games': [
    {
      'round': 1,
      'white': 'Anna',
      'black': 'Bram',
      'result': '1-0',
      'opening': 'Italian Game',
      'moves': 'e4 e5 Qh5 Nc6 Bc4 Nf6 Qxf7#',
      'chances': [52, 52, 53, 45, 46, 47, 100, 100],
      'moments': [
        {
          'ply': 5,
          'best': ['g7g6', 'd8e7'],
          'line': ['g7g6', 'h5f3', 'g8f6'],
          'loss': 40,
        },
        {
          'ply': 6,
          'best': ['h5f7'],
          'line': ['h5f7'],
          'loss': 50,
        },
      ],
      'note': {'en': 'A classic trap.', 'nl': 'Een klassieke val.'},
    },
  ],
});

void main() {
  Future<void> openGame(WidgetTester tester) async {
    await TestApp().pump(
      tester,
      overrides: [
        championsProvider.overrideWith((ref) => [_match()]),
      ],
    );
    await tester.tap(navigation(1));
    await tester.pumpAndSettle();
    await tapText(tester, 'World championship games');
    await tester.pumpAndSettle();
    expect(find.textContaining('1–0 in Utrecht'), findsOne);
    await tester.tap(find.text('Anna – Bram'));
    await tester.pumpAndSettle();
    expect(find.text('A short match.'), findsOne);
    await tester.tap(find.text('Game 1 · 1–0'));
    await tester.pumpAndSettle();
  }

  testWidgets('replays a game and jumps to a key moment', (tester) async {
    await openGame(tester);
    expect(find.text('A classic trap.'), findsOne);
    await tester.tap(find.byTooltip('Next move'));
    await tester.pumpAndSettle();
    expect(find.text('1. e4'), findsOne);
    await tapText(tester, 'Move 4, White to play');
    await tester.pumpAndSettle();
    expect(find.text('3… Nf6'), findsOne);
    expect(find.text("White's winning chances: 100%"), findsOne);
  });

  testWidgets('asks for the key moves', (tester) async {
    await openGame(tester);
    await tapText(tester, 'Find the key moves yourself');
    await tester.pumpAndSettle();
    expect(find.text('Bram is to move. What would you play?'), findsOne);
    await playMove(tester, 'a7a6', orientation: Side.black);
    expect(find.textContaining('not the best move'), findsOne);
    // Any of the good moves is right.
    await playMove(tester, 'd8e7', orientation: Side.black);
    expect(find.textContaining('You found what Bram missed!'), findsOne);
    expect(find.text('Best play: 3… g6 4. Qf3 Nf6'), findsOne);
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    await playMove(tester, 'h5f7');
    expect(find.text('You played the same move as Anna!'), findsOne);
    expect(find.text('1 of 2 solved without help'), findsOne);
    await tester.tap(find.text('Finish'));
    await tester.pumpAndSettle();
    expect(find.text('Find the key moves yourself'), findsOne);

    // The first took two tries, the second none; both are remembered.
    expect(find.byIcon(Icons.replay), findsOne);
    expect(find.byIcon(Icons.check_circle), findsOne);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.textContaining('1 of 2 key moves found'), findsOne);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.textContaining('1 of 2 key moves found'), findsOne);
  });

  testWidgets('shows the move after giving up', (tester) async {
    await openGame(tester);
    await tapText(tester, 'Find the key moves yourself');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Show the move'));
    await tester.pumpAndSettle();
    expect(
      find.text('The best move was 3… g6. Bram missed it and played 3… Nf6.'),
      findsOne,
    );
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Show the move'));
    await tester.pumpAndSettle();
    expect(find.text('Anna found 4. Qxf7#.'), findsOne);
    expect(find.text('0 of 2 solved without help'), findsOne);
  });
}
