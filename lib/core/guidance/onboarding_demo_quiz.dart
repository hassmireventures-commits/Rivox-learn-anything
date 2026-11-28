import '../constants/product_experience_flags.dart';
import 'guidance_preferences_store.dart';

/// Whether finishing onboarding should open the offline demo quiz (once per install).
bool shouldOfferOnboardingDemoQuiz(GuidancePreferences prefs) {
  return ProductExperienceFlags.demoQuizImmediatelyAfterOnboarding &&
      prefs.onboardingDemoQuizCompletedAt == null;
}
