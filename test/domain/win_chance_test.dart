import 'package:blunderguard/domain/win_chance.dart';
import 'package:blunderguard/engine/search.dart';
import 'package:flutter_test/flutter_test.dart';

EngineLine line({int? cp, int? mate}) =>
    EngineLine(rank: 1, depth: 1, moves: [], centipawns: cp, mateIn: mate);

void main() {
  test('is even at zero and symmetrical', () {
    expect(winChance(line(cp: 0)), 0.5);
    expect(
      winChance(line(cp: 150)) + winChance(line(cp: -150)),
      closeTo(1, 1e-9),
    );
  });

  test('a pawn matters less in a won position', () {
    double loss(int from) =>
        winChance(line(cp: from)) - winChance(line(cp: from - 100));
    expect(loss(100), greaterThan(4 * loss(900)));
  });

  test('mate is decisive for either side', () {
    expect(winChance(line(mate: 3)), 1);
    expect(winChance(line(mate: -3)), 0);
    // The side to move is already mated.
    expect(winChance(line(mate: 0)), 0);
  });
}
