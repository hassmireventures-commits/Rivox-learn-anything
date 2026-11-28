import 'package:ai_quiz_app/core/personalization/career_readiness.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('one quiz under 70% leaves role readiness at 0', () {
    final percent = CareerReadiness.percent(const [
      CareerSkillEvidence(
        currentLevel: 0.3,
        targetLevel: 0.8,
        weight: 1,
        attempts: 1,
        meanAccuracy: 0.3,
      ),
      CareerSkillEvidence(
        currentLevel: 0,
        targetLevel: 0.8,
        weight: 1,
        attempts: 0,
        meanAccuracy: 0,
      ),
    ]);
    expect(percent, 0);
  });

  test('three quizzes at 70% or better on one skill can raise readiness', () {
    final percent = CareerReadiness.percent(const [
      CareerSkillEvidence(
        currentLevel: 0.8,
        targetLevel: 0.8,
        weight: 1,
        attempts: 3,
        meanAccuracy: 0.8,
      ),
      CareerSkillEvidence(
        currentLevel: 0,
        targetLevel: 0.8,
        weight: 1,
        attempts: 0,
        meanAccuracy: 0,
      ),
    ]);
    expect(percent, greaterThan(0));
    expect(percent, 50);
  });
}
