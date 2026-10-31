import '../../data/local/repositories/knowledge_repository.dart';
import '../../data/local/repositories/learner_repository.dart';
import '../../data/local/repositories/quiz_repository.dart';
import '../../data/vector/knowledge_vector_store.dart';
import '../services/agentic/goal_content_validation_agent.dart';
import '../services/goal_topic_resolver.dart';
import '../services/topic_goal_relevance.dart';
import 'learner_knowledge_snapshot.dart';
import 'topic_candidate.dart';
import 'topic_pick_result.dart';

class LearnerKnowledgeGraphService {
  LearnerKnowledgeGraphService({
    required LearnerRepository learnerRepository,
    required KnowledgeRepository knowledgeRepository,
    required QuizRepository quizRepository,
    required KnowledgeVectorStore vectorStore,
    GoalContentValidationAgent? validationAgent,
  })  : _learner = learnerRepository,
        _knowledge = knowledgeRepository,
        _quiz = quizRepository,
        _vectorStore = vectorStore,
        _validator = validationAgent ?? GoalContentValidationAgent();

  final LearnerRepository _learner;
  final KnowledgeRepository _knowledge;
  final QuizRepository _quiz;
  final KnowledgeVectorStore _vectorStore;
  final GoalContentValidationAgent _validator;

  static const _cacheTtl = Duration(minutes: 7);

  LearnerKnowledgeSnapshot? _cached;
  String? _cacheKey;
  DateTime? _cachedAt;

  void invalidate() {
    _cached = null;
    _cacheKey = null;
    _cachedAt = null;
  }

  Future<LearnerKnowledgeSnapshot> build({
    String? focusTopic,
    String? pathId,
    List<String> recentDailyTopics = const [],
  }) async {
    final profile = await _learner.getOrCreateProfile();
    final goals = _learner.goalsOf(profile);
    if (goals.isEmpty) {
      return LearnerKnowledgeSnapshot(
        primaryGoal: '',
        goals: const [],
        goalContext: profile.goalContext,
        goalMode: profile.goalMode,
      );
    }

    final primary = goals.first;
    final activePath = await _resolveActivePath(pathId);
    final pathHash = activePath == null
        ? 'none'
        : '${activePath.pathId}:${activePath.currentIndex}';
    final libraryVersion = await _knowledge.documentChunkCount();
    final key =
        '${profile.updatedAt.millisecondsSinceEpoch}|$pathHash|$libraryVersion|${goals.join(',')}';
    final now = DateTime.now();
    if (_cached != null &&
        _cacheKey == key &&
        _cachedAt != null &&
        now.difference(_cachedAt!) < _cacheTtl) {
      return _applyFocus(_cached!, focusTopic);
    }

    final weakNodes = await _learner.weakTopics(limit: 8);
    final wrongQuestions = await _quiz.getWrongQuestions(limit: 12);
    final recentQuizTopics = await _quiz.recentQuizTopics(limit: 6);
    final enabledSources = await _knowledge.enabledSourceUuids(profile.goalMode);
    final sourceTypes = await _knowledge.enabledSourceTypes(profile.goalMode);
    final hasLibrary = enabledSources.isNotEmpty;

    final labels = <String, _LabelEntry>{};
    void seed(String raw, _Seed s) {
      final t = raw.trim();
      if (t.isEmpty) return;
      final k = t.toLowerCase();
      final existing = labels[k];
      if (existing == null) {
        labels[k] = _LabelEntry(display: t, seed: s);
      } else {
        labels[k] = _LabelEntry(
          display: existing.display.length >= t.length ? existing.display : t,
          seed: existing.seed.merge(s),
        );
      }
    }

    for (final g in goals) {
      seed(g, const _Seed(reasons: {TopicCandidateReason.onGoal}));
    }
    final rotationGoal = goals[DateTime.now().day % goals.length];
    seed(rotationGoal, const _Seed(reasons: {TopicCandidateReason.goalRotation}));

    if (activePath != null) {
      if (activePath.currentModuleTitle != null) {
        seed(
          activePath.currentModuleTitle!,
          const _Seed(
            reasons: {TopicCandidateReason.currentModule},
            moduleBoost: 100,
          ),
        );
      }
      if (activePath.nextModuleTitle != null) {
        seed(
          activePath.nextModuleTitle!,
          const _Seed(
            reasons: {TopicCandidateReason.nextModule},
            moduleBoost: 40,
          ),
        );
      }
    }

    for (final node in weakNodes) {
      seed(
        node.topic,
        _Seed(
          reasons: {TopicCandidateReason.weakOnGoal},
          weakStrength: node.strength,
        ),
      );
    }

    for (final q in wrongQuestions) {
      final text = q.text.trim();
      if (text.length > 120) continue;
      seed(text, const _Seed(reasons: {TopicCandidateReason.recentWrong}));
    }

    if (focusTopic != null && focusTopic.trim().isNotEmpty) {
      seed(
        focusTopic,
        const _Seed(
          reasons: {TopicCandidateReason.focusTopic},
          moduleBoost: 60,
        ),
      );
    }

    final dailySet = recentDailyTopics.map((t) => t.toLowerCase()).toSet();
    final quizSet = recentQuizTopics.map((t) => t.toLowerCase()).toSet();

    final candidates = <TopicCandidate>[];
    for (final entry in labels.entries) {
      final label = entry.value.display;
      final seed = entry.value.seed;
      final relevance = TopicGoalRelevanceGate.evaluate(
        topic: label,
        goalLabel: primary,
        goalTopics: goals,
      );
      if (relevance.level == TopicGoalRelevance.offGoal) continue;

      var score = 10.0;
      final reasons = <TopicCandidateReason>{TopicCandidateReason.onGoal};
      reasons.addAll(seed.reasons);

      score += seed.moduleBoost;
      if (seed.weakStrength != null) {
        score += 50 * (1 - seed.weakStrength!.clamp(0, 1));
      }
      if (reasons.contains(TopicCandidateReason.recentWrong)) {
        score += 30;
      }
      if (reasons.contains(TopicCandidateReason.goalRotation)) {
        score += 5;
      }

      if (dailySet.contains(entry.key)) {
        score -= 80;
        reasons.add(TopicCandidateReason.recentDailyPenalty);
      }
      if (quizSet.contains(entry.key)) {
        score -= 60;
        reasons.add(TopicCandidateReason.recentQuizPenalty);
      }

      var chunkIds = <String>[];
      if (hasLibrary) {
        final chunks = await _vectorStore.retrieve(
          query: label,
          sourceUuids: enabledSources,
          sourceTypes: sourceTypes,
          limit: 2,
          maxTokens: 400,
          semantic: false,
        );
        if (chunks.isNotEmpty && chunks.first.score > 0.12) {
          score += 40;
          reasons.add(TopicCandidateReason.libraryChunk);
          chunkIds = chunks.map((c) => c.chunkId).toList();
        }
      }

      candidates.add(
        TopicCandidate(
          label: label,
          score: score,
          reasons: reasons.toList(),
          libraryChunkIds: chunkIds,
          weakStrength: seed.weakStrength,
        ),
      );
    }

    candidates.sort((a, b) => b.score.compareTo(a.score));

    final snapshot = LearnerKnowledgeSnapshot(
      primaryGoal: primary,
      goals: goals,
      goalContext: profile.goalContext,
      goalMode: profile.goalMode,
      activePath: activePath,
      candidates: candidates,
      recentDailyTopics: recentDailyTopics,
      recentQuizTopics: recentQuizTopics,
      hasLibrarySources: hasLibrary,
    );

    _cached = snapshot;
    _cacheKey = key;
    _cachedAt = now;
    return _applyFocus(snapshot, focusTopic);
  }

  LearnerKnowledgeSnapshot _applyFocus(
    LearnerKnowledgeSnapshot snapshot,
    String? focusTopic,
  ) {
    if (focusTopic == null || focusTopic.trim().isEmpty) return snapshot;
    final focus = focusTopic.trim();
    final boosted = snapshot.candidates.map((c) {
      if (c.label.toLowerCase() == focus.toLowerCase()) {
        return c.copyWith(
          score: c.score + 60,
          reasons: [...c.reasons, TopicCandidateReason.focusTopic],
        );
      }
      return c;
    }).toList()
      ..sort((a, b) => b.score.compareTo(a.score));
    return LearnerKnowledgeSnapshot(
      primaryGoal: snapshot.primaryGoal,
      goals: snapshot.goals,
      goalContext: snapshot.goalContext,
      goalMode: snapshot.goalMode,
      activePath: snapshot.activePath,
      candidates: boosted,
      recentDailyTopics: snapshot.recentDailyTopics,
      recentQuizTopics: snapshot.recentQuizTopics,
      hasLibrarySources: snapshot.hasLibrarySources,
    );
  }

  Future<ActivePathSnapshot?> _resolveActivePath(String? pathId) async {
    final path = pathId != null
        ? await _learner.getPath(pathId)
        : await _learner.primaryActivePath();
    if (path == null) return null;
    final steps = await _learner.pathStepsAsync(path);
    if (steps.isEmpty) return null;
    final idx = path.currentIndex.clamp(0, steps.length - 1);
    final current = steps[idx].title;
    final next = idx + 1 < steps.length ? steps[idx + 1].title : null;
    return ActivePathSnapshot(
      pathId: path.uuid,
      title: path.title,
      currentIndex: idx,
      currentModuleTitle: current,
      nextModuleTitle: next,
      completedCount: idx,
      moduleCount: steps.length,
    );
  }

  /// Daily pack topic selection with validation gate.
  Future<TopicPickResult> pickTopicForDailyPack({
    List<String> recentDailyTopics = const [],
  }) async {
    final snapshot = await build(recentDailyTopics: recentDailyTopics);
    return pickValidatedTopic(snapshot);
  }

  /// Validates ranked candidates from [snapshot] (used by daily pack and tests).
  TopicPickResult pickValidatedTopic(LearnerKnowledgeSnapshot snapshot) =>
      pickValidatedTopicWithAgent(snapshot, _validator);

  /// Shared validation loop (static for unit tests with a custom agent).
  static TopicPickResult pickValidatedTopicWithAgent(
    LearnerKnowledgeSnapshot snapshot,
    GoalContentValidationAgent validator,
  ) {
    if (!snapshot.hasGoals) {
      return TopicPickResult(
        topic: '',
        snapshot: snapshot,
        validationMessage: 'No goals',
      );
    }

    final ranked = snapshot.topCandidates;
    if (ranked.isEmpty) {
      final fallback = GoalTopicResolver.deterministicFallback(snapshot.primaryGoal);
      return TopicPickResult(
        topic: fallback.effectiveTopic,
        snapshot: snapshot,
        usedFallback: true,
        validationMessage: 'No on-goal candidates; deterministic fallback',
      );
    }

    for (final candidate in ranked.take(12)) {
      final check = validator.validateGenerationTopic(
        goal: snapshot.primaryGoal,
        topic: candidate.label,
        goalTopics: snapshot.goals,
      );
      if (check.approved) {
        return TopicPickResult(
          topic: candidate.label,
          snapshot: snapshot,
          validationMessage: check.reason,
        );
      }
    }

    final fb = GoalTopicResolver.deterministicFallback(snapshot.primaryGoal);
    return TopicPickResult(
      topic: fb.effectiveTopic,
      snapshot: snapshot,
      usedFallback: true,
      validationMessage: 'Validation failed for ranked candidates',
    );
  }

  String promptBlock(
    LearnerKnowledgeSnapshot snapshot, {
    required String task,
  }) =>
      snapshot.promptBlock(task: task);
}

class _LabelEntry {
  const _LabelEntry({required this.display, required this.seed});

  final String display;
  final _Seed seed;
}

class _Seed {
  const _Seed({
    this.reasons = const {},
    this.moduleBoost = 0,
    this.weakStrength,
  });

  final Set<TopicCandidateReason> reasons;
  final double moduleBoost;
  final double? weakStrength;

  _Seed merge(_Seed other) {
    return _Seed(
      reasons: {...reasons, ...other.reasons},
      moduleBoost: moduleBoost > other.moduleBoost ? moduleBoost : other.moduleBoost,
      weakStrength: weakStrength ?? other.weakStrength,
    );
  }
}
