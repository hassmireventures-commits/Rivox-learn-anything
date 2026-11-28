import 'package:isar_community/isar.dart';

import '../../data/local/isar_service.dart';
import '../../data/local/models/quiz_session.dart';
import '../../data/local/repositories/learner_repository.dart';
import '../../data/local/repositories/quiz_repository.dart';
import '../../data/remote/ai/learning_orchestrator.dart';
import '../constants/quiz_kind.dart';
import '../knowledge_graph/topic_candidate.dart';
import '../error/app_exception.dart';
import 'learner_goal_guard.dart';
import 'topic_goal_relevance.dart';

/// Which topic a new daily quiz should cover, given what was used recently.
///
/// Pure, so it can be tested: take the knowledge graph's ranked candidates in
/// order and return the first that was not used in the last days, so a weak
/// topic cannot come back every day. If every candidate was used recently, the
/// one used longest ago wins.
String? pickFreshTopic({
  required List<String> ranked,
  required List<String> recentTopicsNewestFirst,
}) {
  String norm(String t) => t.trim().toLowerCase();
  final recent = {for (final t in recentTopicsNewestFirst) norm(t)};
  for (final c in ranked) {
    if (c.trim().isEmpty) continue;
    if (!recent.contains(norm(c))) return c.trim();
  }
  // All recently used: the least recently used candidate.
  String? best;
  var bestIndex = -1;
  for (final c in ranked) {
    final i = recentTopicsNewestFirst.indexWhere((t) => norm(t) == norm(c));
    if (i > bestIndex) {
      bestIndex = i;
      best = c.trim();
    }
  }
  return best;
}

/// A small stock of daily quizzes written ahead of time.
///
/// Each is a normal quiz saved with kind [QuizKind.dailyReady]: it is hidden
/// from history (only finished quizzes are listed) and from Home until it is
/// claimed as today's quiz. Topics come from the learner knowledge graph with
/// a cooldown so consecutive days differ, and each quiz is generated with the
/// questions already asked, so the model does not repeat them. Everything stays
/// on the device.
class DailyQuizPool {
  DailyQuizPool({
    required this.quizRepository,
    required this.learnerRepository,
    required this.orchestrator,
  });

  final QuizRepository quizRepository;
  final LearnerRepository learnerRepository;
  final LearningOrchestrator orchestrator;

  /// Quizzes kept ready (about three days).
  static const int targetReady = 3;

  /// A ready quiz older than this is dropped: the learner has moved on.
  static const Duration maxAge = Duration(days: 5);

  /// How many days back a topic counts as "recent".
  static const int cooldownDays = 14;

  Isar get _db => IsarService.instance.db;

  Future<List<QuizSession>> readyQuizzes() async {
    final all = await _db.quizSessions
        .filter()
        .quizKindEqualTo(QuizKind.dailyReady)
        .completedAtIsNull()
        .findAll();
    all.sort((a, b) => a.startedAt.compareTo(b.startedAt));
    return all;
  }

  /// Topics of daily and ready quizzes in the cooldown window, newest first.
  Future<List<String>> recentTopics() async {
    final since = DateTime.now().subtract(const Duration(days: cooldownDays));
    final all = await _db.quizSessions.where().findAll();
    final used =
        all
            .where(
              (s) =>
                  (s.quizKind == QuizKind.daily ||
                      s.quizKind == QuizKind.dailyReady) &&
                  s.startedAt.isAfter(since),
            )
            .toList()
          ..sort((a, b) => b.startedAt.compareTo(a.startedAt));
    return used.map((s) => s.topic).toList();
  }

  /// Question texts asked in recent daily quizzes (up to [limit]), so new ones
  /// differ.
  Future<List<String>> recentQuestions({int limit = 30}) async {
    final since = DateTime.now().subtract(const Duration(days: cooldownDays));
    final all = await _db.quizSessions.where().findAll();
    final sessions =
        all
            .where(
              (s) =>
                  (s.quizKind == QuizKind.daily ||
                      s.quizKind == QuizKind.dailyReady) &&
                  s.startedAt.isAfter(since),
            )
            .toList()
          ..sort((a, b) => b.startedAt.compareTo(a.startedAt));
    final out = <String>[];
    for (final s in sessions) {
      for (final q in await quizRepository.getQuestions(s.uuid)) {
        out.add(q.text.trim());
        if (out.length >= limit) return out;
      }
    }
    return out;
  }

  /// The next topic to cover: the knowledge graph's ranking minus recent use.
  Future<String?> nextTopic({List<String> alsoAvoid = const []}) async {
    final profile = await learnerRepository.getOrCreateProfile();
    if (!LearnerGoalGuard.hasUsableGoal(
      profile,
      learnerRepository: learnerRepository,
    )) {
      return null;
    }
    final recent = [...alsoAvoid, ...await recentTopics()];
    final graph = orchestrator.knowledgeGraphService;
    final goals = learnerRepository.goalsOf(profile);
    final ranked = <String>[];
    if (graph != null) {
      try {
        final snapshot = await graph.build(recentDailyTopics: recent);
        for (final c in snapshot.topCandidates) {
          // A theme of the articles and news the learner was shown was
          // checked against the goal when it was chosen, so it needs no second
          // topic check here.
          if (c.reasons.contains(TopicCandidateReason.contentTheme)) {
            ranked.add(c.label);
            continue;
          }
          final relevance = TopicGoalRelevanceGate.evaluate(
            topic: c.label,
            goalLabel: goals.isEmpty ? snapshot.primaryGoal : goals.first,
            goalTopics: goals.isEmpty ? snapshot.goals : goals,
          );
          if (relevance.level != TopicGoalRelevance.offGoal) {
            ranked.add(c.label);
          }
        }
      } catch (_) {}
    }
    if (ranked.isEmpty) {
      final weak = await learnerRepository.weakTopics(limit: 5);
      ranked
        ..addAll(weak.map((e) => e.topic))
        ..addAll(goals);
    }
    return pickFreshTopic(ranked: ranked, recentTopicsNewestFirst: recent);
  }

  /// Writes ahead until [targetReady] quizzes are stocked. Quiet on failure
  /// (offline, no provider, no goal); the next run tries again. Returns how
  /// many were added.
  Future<int> topUp({bool countBuiltinQuota = false}) async {
    await _dropStale();
    var added = 0;
    final ready = await readyQuizzes();
    final profile = await learnerRepository.getOrCreateProfile();
    final planned = ready.map((s) => s.topic).toList();
    for (var i = ready.length; i < targetReady; i++) {
      try {
        final topic = await nextTopic(alsoAvoid: planned);
        if (topic == null || topic.isEmpty) break;
        final avoid = await recentQuestions();
        await orchestrator.runQuizGeneration(
          topic: topic,
          questionCount: 5,
          difficulty: profile.skillLevel < 0.35 ? 'easy' : 'medium',
          questionType: 'mcq',
          quizKind: QuizKind.dailyReady,
          countBuiltinQuota: countBuiltinQuota,
          avoidQuestions: avoid,
        );
        planned.add(topic);
        added++;
      } on NoProviderConfiguredException {
        break;
      } catch (_) {
        break;
      }
    }
    return added;
  }

  /// Turns the oldest ready quiz into today's daily quiz and returns its uuid,
  /// or null when none is ready.
  Future<String?> claimNext() async {
    await _dropStale();
    final ready = await readyQuizzes();
    if (ready.isEmpty) return null;
    final session = ready.first;
    session
      ..quizKind = QuizKind.daily
      ..startedAt = DateTime.now();
    await _db.writeTxn(() => _db.quizSessions.put(session));
    return session.uuid;
  }

  Future<void> _dropStale() async {
    final cutoff = DateTime.now().subtract(maxAge);
    for (final s in await readyQuizzes()) {
      if (s.startedAt.isBefore(cutoff)) {
        await quizRepository.deleteQuiz(s.uuid);
      }
    }
  }
}
