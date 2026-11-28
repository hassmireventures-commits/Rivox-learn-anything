/// Product UX gates from the 2026 premium / agentic upgrade (see docs/PREMIUM_AGENTIC_UPGRADE.md).
abstract final class ProductExperienceFlags {
  /// Exam syllabus % and career readiness % are heuristic — hide until models are trustworthy.
  static const bool showHeuristicGoalPercentages = false;

  /// No full-screen interstitials on Settings or Support (trust surfaces).
  static const bool interstitialOnTrustSurfaces = false;

  /// After onboarding, open the offline demo quiz before Home (disabled: learners start on Home/Ask).
  static const bool demoQuizImmediatelyAfterOnboarding = false;

  /// Cold start lands on Ask with a starter prompt (returning users after splash).
  static const bool openAskAfterColdStart = true;

  /// Bottom nav + key chrome use [RivoxIcons] (single outlined family).
  static const bool useRivoxIconSet = true;

  /// Settings opens as Study / Account / AI hubs from You (full settings still at /settings).
  static const bool settingsHubSplit = true;
}
