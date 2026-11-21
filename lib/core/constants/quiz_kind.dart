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
