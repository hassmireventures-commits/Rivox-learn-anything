import 'package:ai_quiz_app/core/services/gamification/achievement_copy.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('celebration copy avoids generic unlock phrasing', () {
    expect(AchievementCopy.celebrationLead('streak_7'), 'A full week');
    expect(
      AchievementCopy.celebrationBody('streak_7'),
      isNot(contains('Achievement')),
    );
  });
}
