/// Product UX gates from the 2026 premium / agentic upgrade (see docs/PREMIUM_AGENTIC_UPGRADE.md).
abstract final class ProductExperienceFlags {
  /// Exam syllabus % and career readiness % are heuristic — hide until models are trustworthy.
  static const bool showHeuristicGoalPercentages = false;

  /// Home shows one ranked banner (rate limit, provider, chat intro) instead of stacking all.
  static const bool homeSingleBannerQueue = true;

  /// AI Study Pulse merges into [SessionDirector] on Home — no duplicate card.
  static const bool collapseAiPulseIntoSessionDirector = true;

  /// No full-screen interstitials on Settings or Support (trust surfaces).
  static const bool interstitialOnTrustSurfaces = false;

  /// After onboarding, open the offline demo quiz before Home (disabled: learners start on Home/Ask).
  static const bool demoQuizImmediatelyAfterOnboarding = false;

  /// Shell uses Today / Ask / Library / You (see shell routes in app_router.dart).
  static const bool agenticFourTabShell = true;

  /// Today: next session + daily pick + progress sheet (no carousels / duplicate stats).
  static const bool minimalTodayHome = true;

  /// Cold start lands on Ask with a starter prompt (returning users after splash).
  static const bool openAskAfterColdStart = true;

  /// Bottom nav + key chrome use [RivoxIcons] (single outlined family).
  static const bool useRivoxIconSet = true;

  /// Settings opens as Study / Account / AI hubs from You (full settings still at /settings).
  static const bool settingsHubSplit = true;
}
