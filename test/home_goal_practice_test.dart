import 'package:ai_quiz_app/features/dashboard/presentation/home_goal_practice.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Today goal practice: voice for career, mock for exam, none for learning', () {
    expect(homeGoalPracticeKindFor('career'), HomeGoalPracticeKind.voiceInterview);
    expect(homeGoalPracticeRoute(HomeGoalPracticeKind.voiceInterview), '/career/voice-interview');

    expect(homeGoalPracticeKindFor('exam_prep'), HomeGoalPracticeKind.mockExam);
    expect(homeGoalPracticeRoute(HomeGoalPracticeKind.mockExam), '/exam/mock/create');

    expect(homeGoalPracticeKindFor('learning'), HomeGoalPracticeKind.none);
  });
}
