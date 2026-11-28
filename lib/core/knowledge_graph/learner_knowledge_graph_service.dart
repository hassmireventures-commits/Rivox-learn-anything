import '../../data/local/repositories/knowledge_repository.dart';
import '../../data/local/repositories/learner_repository.dart';
import '../../data/local/repositories/quiz_repository.dart';
import '../../data/vector/knowledge_vector_store.dart';
import '../services/agentic/goal_content_validation_agent.dart';
import '../services/agentic/goal_content_validation_result.dart';
import '../services/goal_topic_resolver.dart';
import '../services/topic_goal_relevance.dart';
import 'content_theme_store.dart';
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
    Future<List<ContentTheme>> Function()? contentThemes,
  })  : _learner = learnerRepository,
        _knowledge = knowledgeRepository,
        _quiz = quizRepository,
        _vectorStore = vectorStore,
        _validator = validationAgent ?? GoalContentValidationAgent(),
        _contentThemes =
            contentThemes ?? (() => ContentThemeStore.instance.topThemes(limit: 10));

  final LearnerRepository _learner;
  final KnowledgeRepository _knowledge;
  final QuizRepository _quiz;
  final KnowledgeVectorStore _vectorStore;
  final GoalContentValidationAgent _validator;

  /// Themes of the articles and news the learner was shown (see
  /// [ContentThemeStore]). Replaceable so tests need no storage.
  final Future<List<ContentTheme>> Function() _contentThemes;

  Future<List<ContentTheme>> _loadThemes() async {
    try {
      return await _contentThemes();
    } catch (_) {
      return const [];
    }
  }

  /// Same topic with different case, punctuation or plural endings is one
  /// label ("Repo rates" and "repo rate").
  static String labelKey(String raw) {
    final words = raw
        .toLowerCase()
        .split(RegExp(r'[^a-z0-9]+'))
        .where((w) => w.isNotEmpty)
        .map((w) => w.length > 3 && w.endsWith('s') && !w.endsWith('ss') ? w.substring(0, w.length - 1) : w);
    return words.join(' ');
  }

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
    // These change as the learner studies, so they are part of the cache key:
    // before, a finished quiz or a new article did not show until the cache
    // expired.
    final weakNodes = await _learner.weakTopics(limit: 8);
    final recentQuizTopics = await _quiz.recentQuizTopics(limit: 6);
    final themes = await _loadThemes();
    final weakSignature =
        weakNodes.map((n) => '${n.topic}:${(n.strength * 100).round()}').join(',');
    final themeSignature = themes.map((t) => '${t.term}:${t.mentions}').join(',');
    final key =
        '${profile.updatedAt.millisecondsSinceEpoch}|$pathHash|$libraryVersion|${goals.join(',')}'
        '|$weakSignature|${recentQuizTopics.join(',')}|${recentDailyTopics.join(',')}|$themeSignature';
    final now = DateTime.now();
    if (_cached != null &&
        _cacheKey == key &&
        _cachedAt != null &&
        now.difference(_cachedAt!) < _cacheTtl) {
      return _applyFocus(_cached!, focusTopic);
    }

    final wrongQuestions = await _quiz.getWrongQuestions(limit: 12);
    final enabledSources = await _knowledge.enabledSourceUuids(profile.goalMode);
    final sourceTypes = await _knowledge.enabledSourceTypes(profile.goalMode);
    final hasLibrary = enabledSources.isNotEmpty;

    final labels = <String, _LabelEntry>{};
    void seed(String raw, _Seed s) {
      final t = raw.trim();
      if (t.isEmpty) return;
      final k = labelKey(t);
      if (k.isEmpty) return;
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
      // A topic not practised for a week or more, and not yet strong, is
      // fading: it ranks higher the longer it has been left.
      final seen = node.lastSeenAt;
      final idleDays = seen == null ? 0 : now.difference(seen).inDays;
      final fading = node.strength < 0.85 && idleDays >= 7
          ? (idleDays - 6).clamp(0, 20).toDouble()
          : 0.0;
      seed(
        node.topic,
        _Seed(
          reasons: {TopicCandidateReason.weakOnGoal},
          weakStrength: node.strength,
          staleBoost: fading,
        ),
      );
    }

    // A wrong answer points at the topic of its quiz, not at the question text
    // (a whole question is not a topic, and was dropped as off-goal).
    final wrongQuizzes = <String>{};
    for (final q in wrongQuestions) {
      if (!wrongQuizzes.add(q.quizUuid)) continue;
      final topic = (await _quiz.getSession(q.quizUuid))?.topic.trim() ?? '';
      if (topic.isEmpty) continue;
      seed(topic, const _Seed(reasons: {TopicCandidateReason.recentWrong}));
    }

    // What the learner has been reading: themes from the articles and news
    // they were shown. Those items were checked against the goal when they
    // were chosen, so the themes are on-goal and skip the topic gate below.
    for (final theme in themes.take(8)) {
      seed(
        theme.term,
        _Seed(
          reasons: {TopicCandidateReason.contentTheme},
          contentBoost: (12 + 10 * theme.mentions).clamp(0, 45).toDouble(),
        ),
      );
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

    final dailySet = recentDailyTopics.map(labelKey).toSet();
    final quizSet = recentQuizTopics.map(labelKey).toSet();

    final candidates = <TopicCandidate>[];
    for (final entry in labels.entries) {
      final label = entry.value.display;
      final seed = entry.value.seed;
      final fromContent = seed.reasons.contains(TopicCandidateReason.contentTheme);
      if (!fromContent) {
        final relevance = TopicGoalRelevanceGate.evaluate(
          topic: label,
          goalLabel: primary,
          goalTopics: goals,
        );
        if (relevance.level == TopicGoalRelevance.offGoal) continue;
      }

      var score = 10.0;
      final reasons = <TopicCandidateReason>{TopicCandidateReason.onGoal};
      reasons.addAll(seed.reasons);

      score += seed.moduleBoost;
      score += seed.contentBoost;
      score += seed.staleBoost;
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
      contentThemes: themes.take(8).map((t) => t.term).toList(),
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
      contentThemes: snapshot.contentThemes,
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
      // A theme of content already shown (and checked against the goal) is
      // trusted, except for org and domain goals where name drift is the risk.
      final trusted = candidate.reasons.contains(TopicCandidateReason.contentTheme) &&
          !GoalTopicResolver.needsResolution(snapshot.primaryGoal);
      final check = trusted
          ? GoalContentValidationResult.approved('Theme of content shown to the learner')
          : validator.validateGenerationTopic(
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
    this.contentBoost = 0,
    this.staleBoost = 0,
  });

  final Set<TopicCandidateReason> reasons;
  final double moduleBoost;
  final double? weakStrength;

  /// From themes of the articles and news the learner was shown.
  final double contentBoost;

  /// For a weak topic left unpractised for a week or more.
  final double staleBoost;

  _Seed merge(_Seed other) {
    return _Seed(
      reasons: {...reasons, ...other.reasons},
      moduleBoost: moduleBoost > other.moduleBoost ? moduleBoost : other.moduleBoost,
      weakStrength: weakStrength ?? other.weakStrength,
      contentBoost: contentBoost > other.contentBoost ? contentBoost : other.contentBoost,
      staleBoost: staleBoost > other.staleBoost ? staleBoost : other.staleBoost,
    );
  }
}
