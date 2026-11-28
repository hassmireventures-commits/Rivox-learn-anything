import 'dart:ui' show PlatformDispatcher;

import '../../data/local/isar_service.dart';
import '../../data/local/repositories/learner_repository.dart';
import '../../data/local/repositories/provider_repository.dart';
import '../../data/local/repositories/quiz_repository.dart';
import '../../data/secure/secure_key_storage.dart';
import '../network/network_service.dart';
import 'learning_fact_service.dart';
import 'learning_news.dart';
import 'llm_manager.dart';
import 'notification_service.dart';
import 'reminder_preferences.dart';

/// Sends today's news line when it is due: the switch is on, it is past the
/// chosen hour, nothing was sent today, and a fresh, unseen story exists for
/// one of the learner's topics. At most one a day; never a repeat; nothing at
/// all (rather than filler) when there is no real news. Runs at app start and
/// from the periodic background task, in either isolate. Returns whether a
/// notification was sent.
Future<bool> sendLearningNewsIfDue({
  DateTime? now,
  LearningNewsFetcher? fetcher,
}) async {
  final at = now ?? DateTime.now();
  await ReminderPreferencesStore.instance.load();
  final prefs = ReminderPreferencesStore.instance.current;
  if (!prefs.newsEnabled || at.hour < prefs.newsHour) return false;

  final sent = await LearningNewsStore.instance.load();
  final today = LearningNewsStore.dayKey(at);
  if (sent.lastDay == today) return false;
  if (!await NetworkService.instance.hasConnection()) return false;

  final isar = IsarService.instance;
  final topics = await LearningFactService(
    llm: LlmManager(
      providerRepository: ProviderRepository(isar, SecureKeyStorage()),
    ),
    learnerRepository: LearnerRepository(isar),
    quizRepository: QuizRepository(isar),
  ).studyTopics();
  if (topics.isEmpty) return false;

  final locale = PlatformDispatcher.instance.locale;
  final source = fetcher ?? LearningNewsFetcher();
  for (final topic in topics.take(4)) {
    final items = await source.fetch(
      topic,
      country: (locale.countryCode ?? 'US').toUpperCase(),
      language: locale.languageCode.isEmpty ? 'en' : locale.languageCode,
    );
    final pick = LearningNewsText.pickFresh(
      items,
      seenKeys: sent.keys,
      now: at,
    );
    if (pick == null) continue;
    await NotificationService.instance.showLearningNews(pick);
    await LearningNewsStore.instance.markSent(pick.key, today);
    return true;
  }
  return false;
}
