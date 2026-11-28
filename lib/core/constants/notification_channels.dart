/// Android notification channels — one product surface per channel.
///
/// When changing [importance] or behavior, bump the channel id suffix (`_v2` → `_v3`).
/// Android treats channel settings as immutable after first create.
abstract final class NotificationChannels {
  static const quickQuestion = 'quick_question_v2';
  static const streakSaver = 'streak_saver';
  static const quizOfTheDay = 'quiz_of_the_day_v2';
  static const learningFact = 'learning_fact';
  static const learningNews = 'learning_news';
}
