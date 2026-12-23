import 'package:blunderguard/domain/skill.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('needs evidence before it judges', () {
    expect(Skill.from([]).score, 0.5);
    expect(Skill.from([false]).isWeak, isFalse);
    expect(Skill.from([false, false, false]).isWeak, isTrue);
    expect(Skill.from([true, true, true, true]).isStrong, isTrue);
  });

  test('recent results count most', () {
    final improving = Skill.from([
      ...List.filled(10, false),
      ...List.filled(10, true),
    ]);
    final declining = Skill.from([
      ...List.filled(10, true),
      ...List.filled(10, false),
    ]);
    expect(improving.score, greaterThan(0.6));
    expect(declining.score, lessThan(0.4));
  });

  test('plans more of what is weak, but keeps variety', () {
    const average = Skill.unknown;
    final plan = planTopics({
      'a': average,
      'weak': const Skill(score: 0.2, evidence: 9),
      'strong': const Skill(score: 0.9, evidence: 9),
      for (var i = 0; i < 9; i++) '$i': average,
    }, 10);
    expect(plan, hasLength(10));
    expect(plan.first, 'weak');
    expect(plan.where((t) => t == 'weak').length, inInclusiveRange(2, 3));
    expect(plan, isNot(contains('strong')));
    expect(planTopics(<String, Skill>{}, 5), isEmpty);
  });
}
