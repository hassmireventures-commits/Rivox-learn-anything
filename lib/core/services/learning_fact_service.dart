import '../../data/local/repositories/learner_repository.dart';
import '../../data/local/repositories/quiz_repository.dart';
import '../network/network_service.dart';
import 'learner_goal_guard.dart';
import 'learning_fact_store.dart';
import 'llm_manager.dart';

/// Keeps a small queue of fresh one-line learning facts for the "Did you know"
/// notification. A local notification's text is fixed when it is scheduled, so
/// facts are written ahead of time (one AI call fills several days) and the
/// notification service schedules them from the queue.
class LearningFactService {
  LearningFactService({
    required LlmManager llm,
    required LearnerRepository learnerRepository,
    required QuizRepository quizRepository,
  }) : _llm = llm,
       _learner = learnerRepository,
       _quizzes = quizRepository;

  final LlmManager _llm;
  final LearnerRepository _learner;
  final QuizRepository _quizzes;

  /// Facts requested per AI call.
  static const int batchSize = 5;

  /// Refill when fewer than this many unshown facts are queued.
  static const int lowWater = 3;

  /// Adds facts when the queue is low. Returns how many were added. Quiet on
  /// every failure (offline, no provider, bad reply): the notification simply
  /// has nothing new to send that day, it never sends a repeat or a filler.
  Future<int> refillIfNeeded() async {
    final stored = await LearningFactStore.instance.load();
    final now = DateTime.now();
    final waiting = stored.queue
        .where((f) => f.dueAt == null || f.dueAt!.isAfter(now))
        .length;
    if (waiting >= lowWater) return 0;

    try {
      if (!await NetworkService.instance.hasConnection()) return 0;
      final topics = await studyTopics();
      if (topics.isEmpty) return 0;
      final avoid = [
        ...stored.history.reversed.take(20),
        ...stored.queue.map((f) => f.text),
      ];
      final raw = await _llm.completeJson(
        systemPrompt:
            'You write one-line learning facts for a study app. Respond with a single valid JSON object only. No markdown.',
        userPrompt: _prompt(topics, avoid),
        // Small and daily: do not spend the learner's quiz quota on it.
        recordBuiltinQuota: false,
        skipQuota: true,
      );
      final fresh = LearningFactText.parse(raw);
      final seen = {
        ...stored.history.map(LearningFactText.key),
        ...stored.queue.map((f) => LearningFactText.key(f.text)),
      };
      final added = <LearningFact>[];
      for (final f in fresh) {
        if (seen.add(LearningFactText.key(f.text))) added.add(f);
      }
      if (added.isEmpty) return 0;
      await LearningFactStore.instance.save(
        queue: [...stored.queue, ...added],
        history: stored.history,
      );
      return added.length;
    } catch (_) {
      return 0;
    }
  }

  /// What the learner is studying, most relevant first: goals, recent quiz
  /// topics, weak topics. Used for facts and for news.
  Future<List<String>> studyTopics() async {
    final topics = <String>[];
    try {
      final profile = await _learner.getOrCreateProfile();
      if (LearnerGoalGuard.hasUsableGoal(
        profile,
        learnerRepository: _learner,
      )) {
        topics.addAll(_learner.goalsOf(profile));
        if (profile.goalContext.trim().isNotEmpty) {
          topics.add(profile.goalContext.trim());
        }
      }
    } catch (_) {}
    try {
      for (final s in await _quizzes.getRecent(limit: 5)) {
        topics.add(s.topic);
      }
    } catch (_) {}
    try {
      for (final w in await _learner.weakTopics(limit: 3)) {
        topics.add(w.topic);
      }
    } catch (_) {}
    final seen = <String>{};
    return [
      for (final t in topics)
        if (t.trim().isNotEmpty && seen.add(t.trim().toLowerCase())) t.trim(),
    ].take(6).toList();
  }

  static String _prompt(List<String> topics, List<String> avoid) =>
      '''
The learner is studying: ${topics.join('; ')}.

Write $batchSize different one-line facts they would enjoy learning, spread across those topics.
Each fact is ONE sentence, at most 120 characters: a clear definition, a key idea, a useful rule of thumb, or a notable development.
Only state things you are certain are true. Never invent dates, numbers, quotes or news. Prefer lasting ideas over recent claims.
Not a question, not a reminder, no emoji, no dashes (use a comma instead).
${avoid.isEmpty ? '' : 'Do not repeat or rephrase any of these:\n- ${avoid.join('\n- ')}\n'}
Respond with {"facts":[{"topic":"2 to 4 word topic","fact":"the sentence"}]}
''';
}
