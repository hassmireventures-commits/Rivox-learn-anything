import 'package:ai_quiz_app/core/guidance/guidance_preferences_store.dart';
import 'package:ai_quiz_app/core/guidance/onboarding_demo_quiz.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('does not offer demo quiz when product flag is off', () {
    expect(shouldOfferOnboardingDemoQuiz(GuidancePreferences()), isFalse);
    expect(
      shouldOfferOnboardingDemoQuiz(
        GuidancePreferences(onboardingDemoQuizCompletedAt: DateTime(2026, 1, 1)),
      ),
      isFalse,
    );
  });

  test('guidance prefs round-trip includes onboarding demo completion', () {
    final at = DateTime.utc(2026, 10, 31, 12);
    final prefs = GuidancePreferences(onboardingDemoQuizCompletedAt: at);
    final json = prefs.toJson();
    final restored = GuidancePreferences.fromJson(json);
    expect(restored.onboardingDemoQuizCompletedAt, at);
  });
}
