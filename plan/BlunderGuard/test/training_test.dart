import 'package:flutter_test/flutter_test.dart';
import 'package:chess/chess.dart' as chess;
import 'package:blunderguard/training.dart';
void main() {
  test('review intervals and reset', () {
    final now=DateTime(2026,1,1);
    final first=schedule(null,true,now);
    expect(first.successes,1);
    expect(first.dueMillis,now.add(const Duration(days:1)).millisecondsSinceEpoch);
    final second=schedule(first,true,now);
    expect(second.dueMillis,now.add(const Duration(days:3)).millisecondsSinceEpoch);
    expect(schedule(second,false,now).successes,0);
  });
  for(final p in puzzles){
    test('${p.id} target is legal mate',(){
      final game=chess.Chess.fromFEN(p.fen);
      final result=game.move({'from':p.answer.substring(0,2),'to':p.answer.substring(2,4)});
      expect(result,isNotNull);
      expect(game.in_checkmate,isTrue);
    });
  }
}
