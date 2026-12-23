import 'package:blunderguard/domain/coach.dart';
import 'package:blunderguard/domain/puzzle.dart';
import 'package:blunderguard/domain/tactics.dart';
import 'package:blunderguard/engine/search.dart';
import 'package:dartchess/dartchess.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../tool/content/puzzle_csv.dart';

Position at(String fen) => Chess.fromSetup(Setup.parseFen('$fen 0 1'));

Tactic? find(String fen, String line) =>
    TacticFinder(at(fen), line.split(' ')).find();

/// A position and line that show the pattern, and one that nearly do.
const _cases = {
  TacticPattern.backRankMate: (
    ('6k1/5ppp/8/8/8/8/5PPP/R5K1 w - -', 'a1a8'),
    // Mate, but White's king does the guarding.
    ('6k1/8/6K1/8/8/8/8/R7 w - -', 'a1a8'),
  ),
  TacticPattern.fork: (
    ('2q3k1/5ppp/8/3N4/8/8/5PPP/6K1 w - -', 'd5e7 g8f8 e7c8'),
    // The bishop simply takes the knight.
    ('2q2bk1/5ppp/8/3N4/8/8/5PPP/6K1 w - -', 'd5e7 f8e7'),
  ),
  TacticPattern.skewer: (
    ('4q3/8/8/4k3/8/8/8/R5K1 w - -', 'a1e1 e5d6 e1e8'),
    // The piece behind the king is protected.
    ('4r2r/8/8/4k3/8/8/8/R5K1 w - -', 'a1e1 e5d6 e1e8 h8e8'),
  ),
  TacticPattern.discoveredAttack: (
    ('4q1k1/7p/8/8/4B3/8/8/4R1K1 w - -', 'e4h7 g8h7 e1e8'),
    // The line opens, but the queen steps away in time.
    ('4q1k1/8/8/7p/4B3/8/8/4R1K1 w - -', 'e4d5 g8g7 d5f3'),
  ),
  TacticPattern.capturingDefender: (
    ('6k1/1p3ppp/2n5/1B2b3/8/8/5PPP/4R1K1 w - -', 'b5c6 b7c6 e1e5'),
    // A pawn protects the bishop as well.
    ('6k1/1p3ppp/2np4/1B2b3/8/8/5PPP/4R1K1 w - -', 'b5c6 b7c6 e1e5 d6e5'),
  ),
  TacticPattern.trappedPiece: (
    ('8/8/6pk/8/8/2KP2P1/8/n7 w - -', 'c3b2 a1c2 b2c2'),
    // From c2 the knight could go on to b4.
    ('8/8/6pk/8/8/2KP2P1/8/1n6 w - -', 'c3b2 b1d2 b2c2'),
  ),
  TacticPattern.pin: (
    ('8/R7/4pp2/1b3k1p/8/4K3/7P/8 w - -', 'a7a5 f5g6 a5b5'),
    // The bishop is attacked, but the king is not behind it.
    ('8/R7/4pp2/1b4kp/8/4K3/7P/8 w - -', 'a7a5 b5c6 a5c5'),
  ),
  TacticPattern.hangingPiece: (
    ('6k1/5ppp/8/3r4/8/8/3Q1PPP/6K1 w - -', 'd2d5'),
    // A pawn takes back.
    ('6k1/5ppp/4p3/3r4/8/8/3Q1PPP/6K1 w - -', 'd2d5 e6d5'),
  ),
};

void main() {
  for (final MapEntry(key: pattern, value: (real, near)) in _cases.entries) {
    test('recognises ${pattern.name}, not a near miss', () {
      expect(find(real.$1, real.$2)?.pattern, pattern);
      expect(find(near.$1, near.$2)?.pattern, isNot(pattern));
    });
  }

  test('names the pieces involved', () {
    final fork = find('2q3k1/5ppp/8/3N4/8/8/5PPP/6K1 w - -', 'd5e7 g8f8 e7c8')!;
    expect(fork.actor, (square: Square.e7, role: Role.knight));
    expect(fork.targets.map((t) => t.role), [Role.king, Role.queen]);
    expect(find('6k1/8/6K1/8/8/8/8/R7 w - -', 'a1a8')!.mateIn, 1);
  });

  test('taking back is a trade, not a free piece', () {
    final before = at('3r2k1/5ppp/8/3R4/8/8/3Q1PPP/6K1 b - -');
    final capture = Move.parse('d8d5')!;
    Tactic? after({Position? beforePrevious}) => TacticFinder(
      before.play(capture),
      ['d2d5'],
      previous: capture,
      beforePrevious: beforePrevious,
    ).find();
    expect(after(beforePrevious: before), isNull);
    // Moving a rook to a square where it can be taken is a gift, however.
    final empty = at('3r2k1/5ppp/8/8/8/8/3Q1PPP/6K1 b - -');
    final gift = TacticFinder(
      empty.play(capture),
      ['d2d5'],
      previous: capture,
      beforePrevious: empty,
    ).find();
    expect(gift?.pattern, TacticPattern.hangingPiece);
  });

  test('copes with empty and illegal lines', () {
    expect(TacticFinder(Chess.initial, const []).find(), isNull);
    expect(TacticFinder(Chess.initial, const ['e2e5', 'x']).find(), isNull);
  });

  test('agrees with the themes of the bundled puzzles', () {
    const themes = {
      TacticPattern.backRankMate: 'backRankMate',
      TacticPattern.fork: 'fork',
      TacticPattern.skewer: 'skewer',
      TacticPattern.capturingDefender: 'capturingDefender',
      TacticPattern.trappedPiece: 'trappedPiece',
      TacticPattern.pin: 'pin',
      TacticPattern.hangingPiece: 'hangingPiece',
    };
    final right = <TacticPattern, int>{};
    final all = <TacticPattern, int>{};
    for (final (band: _, line: _, :puzzle) in readPuzzles(
      'tool/content/puzzles.csv',
    )) {
      final positions = puzzle.replay();
      final tactic = TacticFinder(
        positions[1],
        puzzle.moves.sublist(1),
        previous: Move.parse(puzzle.moves.first),
        beforePrevious: positions.first,
      ).find();
      final theme = themes[tactic?.pattern];
      if (tactic == null || theme == null) continue;
      all.update(tactic.pattern, (n) => n + 1, ifAbsent: () => 1);
      if (puzzle.themes.contains(theme)) {
        right.update(tactic.pattern, (n) => n + 1, ifAbsent: () => 1);
      }
    }
    for (final pattern in themes.keys) {
      expect(
        right[pattern]! / all[pattern]!,
        greaterThanOrEqualTo(0.95),
        reason: '${pattern.name}: ${right[pattern]} of ${all[pattern]}',
      );
    }
  });

  group('explains a mistake', () {
    EngineLine line(String moves, {int? cp, int? mate}) => EngineLine(
      rank: 1,
      depth: 9,
      moves: moves.split(' '),
      centipawns: cp,
      mateIn: mate,
    );

    MistakeReason? explain(
      String fen,
      String played,
      EngineLine a,
      EngineLine b,
    ) {
      final move = Move.parse(played)!;
      final start = at(fen);
      return explainMistake(
        positions: [start, start.play(move)],
        moves: [move],
        ply: 0,
        before: a,
        after: b,
      );
    }

    test('as a missed chance when a win was thrown away', () {
      final reason = explain(
        '2q3k1/5ppp/8/3N4/8/8/5PPP/6K1 w - -',
        'd5c3',
        line('d5e7 g8f8 e7c8', cp: 0),
        line('c8e8', cp: 700),
      );
      expect(reason?.category, 'missed:fork');
      expect(MistakeReason.topicOf(reason!.category), PuzzleTopic.fork);
    });

    test('as a gift when an equal game was lost', () {
      final reason = explain(
        '6k1/5ppp/8/8/3r4/8/5PPP/R2Q2K1 b - -',
        'd4d5',
        line('d4d1 a1d1', cp: 500),
        line('d1d5', cp: 900),
      );
      expect(reason?.category, 'allowed:hangingPiece');
    });

    test('and stays silent when it cannot prove a reason', () {
      final reason = explain(
        'rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq -',
        'g2g4',
        line('e2e4 e7e5', cp: 30),
        line('d7d5 h2h3', cp: 120),
      );
      expect(reason, isNull);
      expect(MistakeReason.topicOf(null), isNull);
    });
  });
}
