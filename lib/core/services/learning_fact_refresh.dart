import '../../data/local/isar_service.dart';
import '../../data/local/repositories/learner_repository.dart';
import '../../data/local/repositories/provider_repository.dart';
import '../../data/local/repositories/quiz_repository.dart';
import '../../data/secure/secure_key_storage.dart';
import 'learning_fact_service.dart';
import 'llm_manager.dart';
import 'notification_service.dart';
import 'reminder_preferences.dart';

/// Tops up the queue of "did you know" facts when the switch is on, then
/// schedules them. Runs at app start and from the daily background task, in
/// the main isolate or a background one (everything is built from [IsarService]).
Future<void> refreshLearningFacts() async {
  await ReminderPreferencesStore.instance.load();
  if (!ReminderPreferencesStore.instance.current.learningFactEnabled) {
    await NotificationService.instance.scheduleLearningFacts();
    return;
  }
  final isar = IsarService.instance;
  final llm = LlmManager(
    providerRepository: ProviderRepository(isar, SecureKeyStorage()),
  );
  await LearningFactService(
    llm: llm,
    learnerRepository: LearnerRepository(isar),
    quizRepository: QuizRepository(isar),
  ).refillIfNeeded();
  await NotificationService.instance.scheduleLearningFacts();
}
