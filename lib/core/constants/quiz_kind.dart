class QuizKind {
  QuizKind._();

  static const quick = 'quick';
  static const module = 'module';
  static const multiplayer = 'multiplayer';
  static const daily = 'daily';

  /// A daily quiz written ahead of time and waiting to be claimed as today's.
  /// Hidden from history and Home until claimed (it becomes [daily]).
  static const dailyReady = 'daily_ready';
  static const demo = 'demo';
  static const mock = 'mock';
  static const interview = 'interview';
}

/// Whether the native ad is shown on the results of this quiz kind. Mock exams,
/// interviews and multiplayer rounds stay ad free.
bool quizKindShowsAds(String? quizKind) {
  if (quizKind == QuizKind.mock || quizKind == QuizKind.interview) return false;
  if (quizKind == QuizKind.multiplayer) return false;
  return true;
}
