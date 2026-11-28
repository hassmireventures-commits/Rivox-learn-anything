import 'dart:convert';

import 'package:collection/collection.dart';
import 'package:isar_community/isar.dart';

import '../../../core/constants/quiz_kind.dart';
import '../../../core/ai_platform/ai_consent_gate.dart';
import '../../../core/ai_platform/ai_request_pipeline.dart';
import '../../../core/ai_platform/rag_context_builder.dart';
import '../../../core/error/app_exception.dart';
import '../../../core/network/network_service.dart';
import '../../../core/services/built_in_ai_config.dart';
import '../../../core/services/built_in_ai_quota.dart';
import '../../../core/services/goal_topic_resolver.dart';
import '../../../core/personalization/learning_domain.dart';
import '../../../core/services/language_exam_resources.dart';
import '../../../core/services/question_dedupe.dart';
import '../../../core/knowledge_graph/learner_knowledge_graph_service.dart';
import '../../../core/knowledge_graph/learner_knowledge_snapshot.dart';
import '../../../core/services/learning_context.dart';
import '../../local/models/learner_profile.dart';
import '../../../core/services/skill_articles.dart';
import 'language_exam_prompt.dart';
import '../../../core/services/open_knowledge/open_knowledge_service.dart';
import '../../../core/services/topic_goal_relevance.dart';
import '../../../core/services/llm_manager.dart';
import '../../../core/services/app_logger.dart';
import '../../../core/healing/provider_router.dart';
import '../../../core/locale/locale_utils.dart';
import '../../../core/healing/circuit_breaker.dart';
import '../../../core/healing/health_monitor.dart';
import '../../../core/models/ai_usage_result.dart';
import '../../../core/telemetry/llm_telemetry_recorder.dart';
import '../../../core/healing/resilient_ai_provider.dart';
import '../../../core/telemetry/telemetry_service.dart';
import '../../local/isar_service.dart';
import '../../local/models/prompt_strategy.dart';
import '../../local/repositories/learner_repository.dart';
import '../../local/repositories/profile_repository.dart';
import '../../local/repositories/provider_repository.dart';
import '../../local/repositories/quiz_repository.dart';
import '../../ml/recommendation_engine.dart';
import '../../local/repositories/knowledge_repository.dart';
import '../../vector/knowledge_vector_store.dart';
import 'ai_provider_factory.dart';
import 'models/learning_pattern_context.dart';
import 'models/generated_quiz.dart';
import 'models/quiz_generation_request.dart';
import 'path_json_parser.dart';
import 'resource_link_validator.dart';
import 'path_prompt_builder.dart';
import 'orchestrator_decision.dart';
export 'orchestrator_decision.dart';
import 'youtube_transcript_fetcher.dart';

class LearningOrchestrator {
  LearningOrchestrator({
    required this.isarService,
    required this.learnerRepository,
    required this.profileRepository,
    required this.providerRepository,
    required this.quizRepository,
    required this.recommendationEngine,
    required this.vectorStore,
    required this.knowledgeRepository,
    required this.aiPipeline,
    required this.telemetry,
    required this.circuitBreaker,
    required this.healthMonitor,
    required this.llmManager,
    this.llmTelemetry,
    this.knowledgeGraphService,
  });

  final IsarService isarService;
  final LearnerRepository learnerRepository;
  final ProfileRepository profileRepository;
  final ProviderRepository providerRepository;
  final QuizRepository quizRepository;
  final RecommendationEngine recommendationEngine;
  final KnowledgeVectorStore vectorStore;
  final KnowledgeRepository knowledgeRepository;
  final AiRequestPipeline aiPipeline;
  final TelemetryService telemetry;
  final CircuitBreaker circuitBreaker;
  final HealthMonitor healthMonitor;
  final LlmManager llmManager;
  final LlmTelemetryRecorder? llmTelemetry;
  final LearnerKnowledgeGraphService? knowledgeGraphService;

  Isar get _db => isarService.db;

  Future<void> ensureStrategies() async {
    final existing = await _db.promptStrategys.where().findAll();
    if (existing.isNotEmpty) return;
    final defaults = [
      ('standard', 'Standard quiz prompt'),
      ('simplified', 'Simplified JSON-focused prompt'),
      ('remedial', 'Remedial focus on weak areas'),
    ];
    await _db.writeTxn(() async {
      for (final d in defaults) {
        await _db.promptStrategys.put(
          PromptStrategy()
            ..strategyId = d.$1
            ..label = d.$2
            ..weight = 1
            ..attempts = 0
            ..successes = 0
            ..successRate = 0.5
            ..updatedAt = DateTime.now(),
        );
      }
    });
  }

  Future<OrchestratorDecision> decideNext() async {
    await recommendationEngine.refreshRecommendations();
    final recs = await learnerRepository.activeRecommendations();
    final activePath = await learnerRepository.primaryActivePath();
    const studyKinds = {'remedial', 'next_topic', 'path', 'nudge', 'mock', 'interview'};
    final study = recs.where((r) {
      if (r.kind == 'layout' || !studyKinds.contains(r.kind)) return false;
      if (r.kind == 'path' || r.kind == 'nudge') return true;
      final topic = (r.topic ?? '').trim();
      return topic.isNotEmpty && topic.toLowerCase() != 'practice';
    }).toList()
      ..sort((a, b) => b.score.compareTo(a.score));
    if (study.isEmpty) {
      if (activePath != null) {
        return OrchestratorDecision(
          action: LearningAction.openPathModule,
          reason: 'Continue the module you are on',
          pathId: activePath.uuid,
          moduleIndex: activePath.currentIndex,
        );
      }
      return const OrchestratorDecision(
        action: LearningAction.generateQuiz,
        reason: 'Start a fresh learning session',
        topic: 'General knowledge',
      );
    }

    final top = study.first;
    await learnerRepository.markRecommendationShown(top.uuid);

    return switch (top.kind) {
      'break' => OrchestratorDecision(
          action: LearningAction.encourageBreak,
          reason: top.reason,
        ),
      'remedial' => activePath != null
          ? OrchestratorDecision(
              action: LearningAction.openPathModule,
              reason: top.reason,
              pathId: activePath.uuid,
              moduleIndex: activePath.currentIndex,
            )
          : OrchestratorDecision(
              action: LearningAction.remedialQuiz,
              reason: top.reason,
              topic: top.topic ?? 'Review',
              questionCount: 5,
              difficulty: 'easy',
            ),
      'path' => OrchestratorDecision(
          action: LearningAction.suggestPath,
          reason: top.reason,
          topic: top.topic,
        ),
      'next_topic' => OrchestratorDecision(
          action: LearningAction.generateQuiz,
          reason: top.reason,
          topic: top.topic,
          questionCount: 5,
        ),
      'nudge' => activePath != null
          ? OrchestratorDecision(
              action: LearningAction.openPathModule,
              reason: top.reason,
              pathId: activePath.uuid,
              moduleIndex: activePath.currentIndex,
            )
          : OrchestratorDecision(
              action: LearningAction.generateQuiz,
              reason: top.reason,
              topic: top.topic ?? 'Quick practice',
              questionCount: 5,
            ),
      _ => activePath != null
          ? OrchestratorDecision(
              action: LearningAction.openPathModule,
              reason: top.reason,
              pathId: activePath.uuid,
              moduleIndex: activePath.currentIndex,
            )
          : OrchestratorDecision(
              action: LearningAction.generateQuiz,
              reason: top.reason,
              topic: top.topic ?? 'Practice',
            ),
    };
  }

  Future<String> generatePathTopics(String focus) async {
    try {
      return await generateLearningPathWithLlm(focus: focus);
    } catch (_) {
      return _generateVectorPath(focus);
    }
  }

  Future<String> generateLearningPathWithLlm({
    String? focus,
    int moduleCount = 6,
    String? generationMode,
  }) async {
    try {
      await NetworkService.instance.ensureConnected();
    } on NoInternetException {
      rethrow;
    } catch (_) {
      // Unexpected platform error from connectivity check: skip the gate.
    }
    await ensureStrategies();
    await AiConsentGate.instance.load();
    final profile = await learnerRepository.getOrCreateProfile();
    final goals = learnerRepository.goalsOf(profile);
    final weak = await learnerRepository.weakTopics(limit: 5);
    final weakNames = weak.map((e) => e.topic).toList();
    final primaryGoal = goals.firstOrNull ?? 'Foundations';
    final onGoalWeak = weakNames.where((name) {
      final relevance = TopicGoalRelevanceGate.evaluate(
        topic: name,
        goalLabel: primaryGoal,
        goalTopics: goals,
      );
      return relevance.level != TopicGoalRelevance.offGoal;
    }).toList();
    final rawFocus = focus ?? primaryGoal;

    final firewallResult = await aiPipeline.sanitizeTopic(rawFocus);
    if (firewallResult.blocked) {
      throw TopicNotAllowedException(firewallResult.reason ?? 'Topic not allowed.');
    }

    final topicResolutionFuture = _resolveTopicForGeneration(firewallResult.sanitized);
    final enabledSourcesFuture =
        knowledgeRepository.enabledSourceUuids(profile.goalMode);
    final sourceTypesFuture =
        knowledgeRepository.enabledSourceTypes(profile.goalMode);
    final openKnowledgeFuture = OpenKnowledgeService()
        .gatherPromptContext(firewallResult.sanitized)
        .timeout(const Duration(seconds: 6), onTimeout: () => '');
    final topicResolution = await topicResolutionFuture;
    final effectiveFocus = topicResolution.topic;
    final enabledSources = await enabledSourcesFuture;
    final sourceTypes = await sourceTypesFuture;
    final pathMode = generationMode ??
        (enabledSources.isNotEmpty ? 'grounded' : null);
    final ragFuture = aiPipeline.buildRag(
      AiRequestContext(
        task: 'path',
        providerKey: 'pending',
        goalMode: profile.goalMode,
        topic: effectiveFocus,
        enabledSourceUuids: enabledSources,
        sourceTypes: sourceTypes,
        generationMode: pathMode,
      ),
    );
    final graphFuture = knowledgeGraphService?.build(focusTopic: effectiveFocus) ??
        Future<LearnerKnowledgeSnapshot?>.value(null);
    final pathContext = await Future.wait<Object?>([
      ragFuture,
      openKnowledgeFuture.catchError((_) => ''),
      graphFuture,
    ]);
    final rag = pathContext[0]! as RagContext;
    final openKnowledgeBlock = pathContext[1]! as String;
    final graphSnapshot = pathContext[2] as LearnerKnowledgeSnapshot?;
    final knowledgeGraphBlock = graphSnapshot != null
        ? knowledgeGraphService!.promptBlock(graphSnapshot, task: 'path')
        : '';

    await aiPipeline.ensureTokenBudget();
    final resolved = await llmManager.resolve();

    final settings = await profileRepository.getSettings();
    final languageName = aiLanguageName(settings.language);

    final pathWeakFromGraph = graphSnapshot?.weakTopicLabels(limit: 5) ?? const <String>[];
    final mergedWeak = {
      ...onGoalWeak,
      ...pathWeakFromGraph,
    }.toList();

    final prompt = PathPromptBuilder.build(
      goals: goals,
      weakTopics: mergedWeak,
      skillLevel: profile.skillLevel,
      dailyMinutes: profile.dailyMinutesGoal ?? 15,
      focus: effectiveFocus,
      language: languageName,
      moduleCount: moduleCount,
      ragContextBlock: rag.promptBlock,
      knowledgeGraphBlock: knowledgeGraphBlock,
      topicResolutionBlock: [
        _domainGuidance([profile.goalContext, ...goals, effectiveFocus]),
        topicResolution.resolutionBlock,
        openKnowledgeBlock,
      ].where((s) => s.isNotEmpty).join('\n'),
    );

    final sw = Stopwatch()..start();
    try {
      final raw = await llmManager.completeJson(
        userPrompt: prompt,
        recordBuiltinQuota: false,
        validateContent: (content) {
          try {
            PathJsonParser.parse(content);
            return true;
          } catch (_) {
            return false;
          }
        },
      );
      final usage = LastAiUsage.consume();
      final parsed = PathJsonParser.parse(raw);
      final generated = await ResourceLinkValidator.verifyYouTubeEmbeds(
        parsed,
        pathGoal: effectiveFocus,
      );
      final stepsJson = generated.steps
          .map((s) => s.toJson())
          .toList();
      final path = await learnerRepository.savePath(
        title: generated.title,
        topics: generated.steps.map((s) => s.title).toList(),
        source: 'ai',
        steps: stepsJson,
      );
      if (resolved.providerKey == BuiltInAiConfig.uuid) {
        await BuiltInAiQuota.instance.recordGeneration();
      }
      sw.stop();
      await llmTelemetry?.recordCall(
        providerKey: resolved.providerKey,
        task: 'path_generation',
        latencyMs: sw.elapsedMilliseconds,
        success: true,
        promptTokens: usage?.promptTokens ?? 0,
        completionTokens: usage?.completionTokens ?? 0,
      );
      for (final step in generated.steps) {
        final lookup = LearningContext.compose(
          topic: step.title,
          goal: effectiveFocus,
          pathTitle: generated.title,
          isModule: true,
        ).generationTopic;
        await vectorStore.upsertTopic(lookup);
      }
      await telemetry.emit('path_created', {'uuid': path.uuid, 'focus': effectiveFocus, 'source': 'ai'});
      return path.uuid;
    } catch (e) {
      sw.stop();
      await llmTelemetry?.recordCall(
        providerKey: resolved.providerKey,
        task: 'path_generation',
        latencyMs: sw.elapsedMilliseconds,
        success: false,
        errorKind: e.runtimeType.toString(),
      );
      rethrow;
    }
  }

  Future<String> _generateVectorPath(String focus) async {
    final related = await vectorStore.similar(focus, limit: 4);
    final topics = [focus, ...related.map((e) => e.topic)];
    final path = await learnerRepository.savePath(
      title: 'Path: $focus',
      topics: topics,
      source: 'ml',
    );
    await telemetry.emit('path_created', {'uuid': path.uuid, 'focus': focus});
    return path.uuid;
  }

  /// Ensures the user-chosen engine (local or cloud) is ready before generation.
  Future<void> validateQuizProviders() async {
    await llmManager.validateReady();
  }

  Future<String> runQuizGeneration({
    required String topic,
    int questionCount = 20,
    String difficulty = 'medium',
    String questionType = 'mcq',
    String? language,
    bool explanations = true,
    bool randomizeQuestions = true,
    bool randomizeOptions = true,
    int? timerSeconds,
    LearningPatternContext? learningPattern,
    String quizKind = QuizKind.quick,
    String? pathId,
    int? moduleIndex,
    int? examDurationSeconds,
    int? passPercent,
    String? syllabusUuid,
    List<String>? unitFilter,
    int? attemptNumber,
    String? generationMode,
    bool countBuiltinQuota = true,
    String? interviewPersona,
    bool voiceInterviewOnly = false,
    List<String>? syllabusUnitTitles,
    String? groundingText,

    /// Question texts already asked recently; the model is told not to repeat
    /// or rephrase them.
    List<String>? avoidQuestions,
  }) async {
    try {
      await NetworkService.instance.ensureConnected();
    } on NoInternetException {
      rethrow;
    } catch (_) {
      // Unexpected platform error from connectivity check: skip the gate.
    }
    await ensureStrategies();
    await AiConsentGate.instance.load();
    final settings = await profileRepository.getSettings();
    final profile = await learnerRepository.getOrCreateProfile();
    final effectiveLanguage = language ?? aiLanguageName(settings.language);

    var effectiveQuestionCount = questionCount;

    final firewallResult = await aiPipeline.sanitizeTopic(topic);
    if (firewallResult.blocked) {
      throw TopicNotAllowedException(firewallResult.reason ?? 'Topic not allowed.');
    }
    await aiPipeline.ensureTokenBudget();

    // Connect goal -> path -> module BEFORE any lookup or prompt, so an
    // ambiguous module title ("Advanced English") is never grounded or
    // generated on its own (see LearningContext).
    final learningContext = await _composeLearningContext(
      topic: firewallResult.sanitized,
      profile: profile,
      pathId: pathId,
      isModule: pathId != null || quizKind == QuizKind.module,
    );
    final topicResolution = await _resolveTopicForGeneration(learningContext.generationTopic);
    final effectiveTopic = topicResolution.topic;
    final contextBlock = [
      learningContext.promptBlock,
      _domainGuidance([learningContext.goal, learningContext.pathFocus, learningContext.topic]),
      topicResolution.resolutionBlock,
    ].where((s) => s.isNotEmpty).join('\n');

    final enabledSources = await knowledgeRepository.enabledSourceUuids(profile.goalMode);
    final sourceTypes = await knowledgeRepository.enabledSourceTypes(profile.goalMode);
    final effectiveMode = generationMode ??
        (enabledSources.isNotEmpty ? 'grounded' : null);
    // Kicked off alongside the library RAG lookup (not after it) so this
    // never adds net latency; a slow/unreachable open-knowledge API degrades
    // to no extra context instead of stalling generation.
    final examName = _languageExamName(profile, learningContext);
    final languageExamQuiz = LanguageExamPrompt.appliesTo(
      topic: effectiveTopic,
      examName: examName,
    );
    // Encyclopedia pages describe the brand. They pull items toward
    // "what does this stand for" and add a network wait. Skip them for
    // language exams, coding, and other exams or certifications.
    final openKnowledgeFuture = languageExamQuiz ||
            SkillArticles.isPracticeTopic(effectiveTopic)
        ? Future<String>.value('')
        : OpenKnowledgeService()
            .gatherPromptContext(effectiveTopic)
            .timeout(const Duration(seconds: 6), onTimeout: () => '');
    final ragFuture = aiPipeline.buildRag(
      AiRequestContext(
        task: 'quiz',
        providerKey: 'pending',
        goalMode: profile.goalMode,
        topic: effectiveTopic,
        enabledSourceUuids: enabledSources,
        sourceTypes: sourceTypes,
        generationMode: effectiveMode,
      ),
    );
    final graphFuture = knowledgeGraphService?.build(
          focusTopic: effectiveTopic,
          pathId: pathId,
        ) ??
        Future<LearnerKnowledgeSnapshot?>.value(null);
    final results = await Future.wait<Object?>([
      ragFuture,
      openKnowledgeFuture.catchError((_) => ''),
      graphFuture,
    ]);
    final rag = results[0]! as RagContext;
    final openKnowledgeBlock = results[1]! as String;
    final graphSnapshot = results[2] as LearnerKnowledgeSnapshot?;
    final graphBlock = graphSnapshot != null
        ? knowledgeGraphService!.promptBlock(graphSnapshot, task: 'quiz')
        : '';
    // Most quizzes have no uploaded library content, so ragContextBlock is
    // usually empty and the model free-recalls with no grounding at all,
    // which is what let a factually wrong "correct" answer through (reported
    // hallucination). Real, verified public-source snippets (Wikipedia and
    // friends, see OpenKnowledgeService) give it something to check itself
    // against even when the learner never uploaded anything.
    final extra = groundingText?.trim() ?? '';
    final clipped = extra.length > 6000 ? extra.substring(0, 6000) : extra;
    final avoid = (avoidQuestions ?? const <String>[])
        .map((q) => q.trim())
        .where((q) => q.isNotEmpty)
        .take(30)
        .toList();
    final combinedRagBlock = [
      if (avoid.isNotEmpty)
        'ALREADY ASKED RECENTLY (write different questions: do not repeat, reword or test the same fact):\n- ${avoid.join('\n- ')}',
      if (clipped.isNotEmpty)
        'LEARNER SOURCE (every question must be answerable from this, and must correct any problem it names):\n$clipped',
      rag.promptBlock,
      openKnowledgeBlock,
      graphBlock,
    ].where((s) => s.isNotEmpty).join('\n\n');

    final strategy = await _pickStrategy();
    final resolved = await llmManager.resolve();

    ProviderFactory? fallbackFactory;
    String? fallbackKey;
    {
      final providers = await providerRepository.getAll();
      final router =
          ProviderRouter(circuitBreaker: circuitBreaker, usageTracker: llmTelemetry?.usageTracker);
      final pick = await router.pickProviders(providers: providers, task: 'quiz');
      final fallback = pick.fallbacks.isNotEmpty ? pick.fallbacks.first : null;
      if (fallback != null) {
        final key = await providerRepository.getApiKey(fallback.uuid);
        if (key != null && key.isNotEmpty) {
          fallbackKey = fallback.uuid;
          fallbackFactory = () => AiProviderFactory.create(config: fallback, apiKey: key);
        }
      }
    }

    final resilient = ResilientAiProvider(
      primaryKey: resolved.providerKey,
      primaryFactory: () => resolved.quizProvider,
      fallbackKey: fallbackKey,
      fallbackFactory: fallbackFactory,
      circuitBreaker: circuitBreaker,
      healthMonitor: healthMonitor,
      telemetry: telemetry,
      llmTelemetry: llmTelemetry,
    );

    final useSimplified = strategy.strategyId == 'simplified';
    if (useSimplified) {
      resilient.useSimplifiedStrategy();
    }

    LearningPatternContext? pattern = learningPattern;
    if (pattern == null) {
      final node = await learnerRepository.allTopics();
      final match = node.where((n) => n.topic.toLowerCase() == topic.toLowerCase()).firstOrNull;
      if (match != null) {
        final accuracy = match.attempts > 0 ? match.correctCount / match.attempts : null;
        pattern = LearningPatternContext(
          moduleTitle: topic,
          priorAccuracy: accuracy,
        );
      }
    }
    if (pattern != null && graphSnapshot != null) {
      final weakSubs = graphSnapshot.weakTopicLabels(limit: 4);
      if (weakSubs.isNotEmpty) {
        pattern = LearningPatternContext(
          moduleTitle: pattern.moduleTitle,
          pathPosition: pattern.pathPosition,
          pathLength: pattern.pathLength,
          priorAccuracy: pattern.priorAccuracy,
          weakSubtopics: weakSubs,
        );
      }
    } else if (pattern == null && graphSnapshot != null) {
      final weakSubs = graphSnapshot.weakTopicLabels(limit: 4);
      if (weakSubs.isNotEmpty) {
        pattern = LearningPatternContext(
          moduleTitle: effectiveTopic,
          weakSubtopics: weakSubs,
        );
      }
    }

    final request = QuizGenerationRequest(
      topic: effectiveTopic,
      questionCount: effectiveQuestionCount,
      difficulty: difficulty,
      questionType: questionType,
      language: effectiveLanguage,
      randomizeQuestions: randomizeQuestions,
      randomizeOptions: randomizeOptions,
      generateExplanations: explanations && strategy.strategyId != 'simplified',
      timerSeconds: timerSeconds,
      learningPattern: pattern,
      ragContextBlock: combinedRagBlock,
      citationChunkIds: rag.chunkIds,
      learnerGoals: learnerRepository.goalsOf(profile),
      skillLevel: profile.skillLevel,
      interviewPersona: interviewPersona,
      voiceInterviewOnly: voiceInterviewOnly,
      goalMode: profile.goalMode,
      examType: profile.examType,
      examName: examName,
      syllabusUnitTitles: syllabusUnitTitles ?? const [],
      topicResolutionBlock: contextBlock,
    );

    await telemetry.emit('quiz_started', {
      'topic': topic,
      'strategy': strategy.strategyId,
      'ragChunks': rag.chunkIds.length,
    });
    AppLogger.debug('Orchestrator', 'Generating quiz - topic: $topic, provider: ${resolved.providerLabel}, strategy: ${strategy.strategyId}');
    try {
      final builtinPrimary = resolved.providerKey == BuiltInAiConfig.uuid;
      if (builtinPrimary && countBuiltinQuota) {
        final snap = await BuiltInAiQuota.instance.load();
        if (!snap.canGenerate) {
          if (fallbackFactory == null || fallbackKey == null) {
            throw const BuiltInQuotaExceededException();
          }
          // Prefer BYOK fallback instead of blocking when Built-in quota is exhausted.
          resilient.skipPrimary = true;
        }
      }
      var generated = await resilient.generateQuiz(request);
      if (avoid.isNotEmpty) {
        generated = await _withoutRepeats(
          generated,
          avoid: avoid,
          request: request,
          resilient: resilient,
        );
      }
      AppLogger.debug('Orchestrator', 'Quiz generated - ${generated.questions.length} questions');
      var quizToSave = generated;
      if (voiceInterviewOnly) {
        final openOnly = generated.questions.where(_isVoiceOpenQuestion).toList();
        if (openOnly.isNotEmpty) {
          quizToSave = GeneratedQuiz(questions: openOnly);
        }
      }
      if (quizKind == QuizKind.interview &&
          await knowledgeRepository.hasIndexedType(profile.goalMode, 'resume')) {
        const selfIntro = GeneratedQuestion(
          text: 'Tell me about yourself.',
          options: ['__open__'],
          correctIndex: 0,
          type: 'behavioral',
          explanation:
              'Structure a 60–90 second pitch using your resume: current role, relevant achievements, '
              'and why this opportunity fits your goals. Reference specific experience from your uploaded resume.',
        );
        quizToSave = GeneratedQuiz(questions: [selfIntro, ...generated.questions]);
      }
      final usage = LastAiUsage.consume();
      final session = await quizRepository.saveGeneratedQuiz(
        request: request,
        generated: quizToSave,
        quizKind: quizKind,
        pathId: pathId,
        moduleIndex: moduleIndex,
        promptTokens: usage?.promptTokens,
        completionTokens: usage?.completionTokens,
        examDurationSeconds: examDurationSeconds,
        passPercent: passPercent,
        syllabusUuid: syllabusUuid,
        unitFilter: unitFilter,
        attemptNumber: attemptNumber,
        citationChunkIds: request.citationChunkIds,
      );
      if (countBuiltinQuota &&
          resilient.lastSucceededProviderKey == BuiltInAiConfig.uuid) {
        await BuiltInAiQuota.instance.recordGeneration();
      }
      await _recordStrategy(strategy.strategyId, success: true);
      await vectorStore.upsertTopic(topic);
      await healthMonitor.persist();
      return session.uuid;
    } catch (e, st) {
      AppLogger.error('Orchestrator', 'Quiz generation failed', e, st);
      await _recordStrategy(strategy.strategyId, success: false);
      await healthMonitor.persist();
      rethrow;
    }
  }

  /// Drops questions that repeat one asked recently and asks once more for the
  /// missing ones. A quiz is never failed by this check: with too few new
  /// questions left it keeps enough of the originals to stay a real quiz.
  Future<GeneratedQuiz> _withoutRepeats(
    GeneratedQuiz first, {
    required List<String> avoid,
    required QuizGenerationRequest request,
    required ResilientAiProvider resilient,
  }) async {
    String textOf(GeneratedQuestion q) => q.text;
    var kept = QuestionDedupe.fresh<GeneratedQuestion>(first.questions, textOf, avoid);
    final wanted = request.questionCount;
    if (kept.length >= wanted) {
      return GeneratedQuiz(questions: kept.take(wanted).toList());
    }
    final rejected = first.questions
        .where((q) => !kept.contains(q))
        .map((q) => q.text.trim())
        .toList();
    if (rejected.isNotEmpty) {
      try {
        final more = await resilient.generateQuiz(
          request.copyWith(
            questionCount: wanted - kept.length,
            ragContextBlock: [
              request.ragContextBlock,
              'REJECTED, these repeat earlier quizzes (write new questions on different facts, not rewordings):\n- ${rejected.join('\n- ')}',
            ].where((s) => s.isNotEmpty).join('\n\n'),
          ),
        );
        kept = QuestionDedupe.fresh<GeneratedQuestion>(
          [...kept, ...more.questions],
          textOf,
          avoid,
        );
      } catch (_) {
        // The first attempt stands.
      }
    }
    final floor = wanted < 3 ? wanted : 3;
    if (kept.length < floor) {
      for (final q in first.questions) {
        if (kept.length >= floor) break;
        if (!kept.contains(q)) kept = [...kept, q];
      }
    }
    return GeneratedQuiz(questions: kept.take(wanted).toList());
  }

  Future<PromptStrategy> _pickStrategy() async {
    final all = await _db.promptStrategys.where().findAll();
    all.sort((a, b) => (b.weight * b.successRate).compareTo(a.weight * a.successRate));
    return all.first;
  }

  Future<void> _recordStrategy(String id, {required bool success}) async {
    final row = await _db.promptStrategys.filter().strategyIdEqualTo(id).findFirst();
    if (row == null) return;
    row
      ..attempts += 1
      ..successes += success ? 1 : 0
      ..successRate = row.successes / row.attempts
      ..weight = (row.weight + (success ? 0.05 : -0.05)).clamp(0.2, 2.0)
      ..updatedAt = DateTime.now();
    await _db.writeTxn(() async {
      await _db.promptStrategys.put(row);
    });
  }

  Future<String> summarizeWeaknesses() async {
    final weak = await learnerRepository.weakTopics(limit: 5);
    if (weak.isEmpty) return 'No weak topics yet. Take a quiz to build your profile.';
    final lines = weak
        .map((t) => '• ${t.topic} (mastery ${(t.strength * 100).round()}%)')
        .join('\n');
    return 'Focus areas:\n$lines';
  }

  /// Structured notes for a path module. Prefers YouTube transcript; falls back to titles/links.
  Future<ModuleNotesResult> summarizeModule({
    required String moduleTitle,
    required String moduleSummary,
    String? youtubeVideoId,
    List<PathResourceData> resources = const [],
    String? learnerNote,
    String? pathId,
  }) async {
    await NetworkService.instance.ensureConnected();
    await aiPipeline.ensureTokenBudget();

    var transcript = '';
    final videoId = youtubeVideoId?.trim();
    if (videoId != null && videoId.isNotEmpty) {
      transcript = await YoutubeTranscriptFetcher.fetchTranscript(videoId);
    }
    final usedTranscript = transcript.isNotEmpty;

    var articleText = '';
    if (!usedTranscript) {
      for (final r in resources) {
        if (r.type == 'video' || r.url.trim().isEmpty) continue;
        articleText = await ResourceLinkValidator.fetchArticleText(r.url);
        if (articleText.isNotEmpty) break;
      }
    }

    final resourceBlock = resources.isEmpty
        ? '(none)'
        : resources
            .map((r) => '- ${r.title} [${r.domain}] ${r.url}')
            .join('\n');

    final String sourceBlock;
    final String groundingRules;
    if (usedTranscript) {
      groundingRules =
          'PRIMARY SOURCE: the video transcript below. Ground EVERY fact, definition, '
          'and example ONLY in that transcript. You may use the module title to name '
          'sections. Do NOT invent content from resource links. Do NOT mention whether '
          'a transcript was used inside the notes body.';
      sourceBlock = '\nVideo transcript:\n$transcript';
    } else if (articleText.isNotEmpty) {
      groundingRules =
          'PRIMARY SOURCE: the article excerpt below. Ground notes in that text plus the module title. '
          'Do NOT invent facts. Do NOT mention source metadata inside the notes body.';
      sourceBlock = '\nArticle excerpt:\n$articleText';
    } else {
      groundingRules =
          'No video captions or reachable article text. Use the module summary and resource titles only. '
          'If those are empty, write a short beginner outline of the module title itself. '
          'Do NOT claim a transcript was used. Do NOT mention source metadata inside the notes body.';
      sourceBlock = '';
    }

    var senseBlock = '';
    var subject = moduleTitle;
    try {
      final profile = await learnerRepository.getOrCreateProfile();
      final sense = await _composeLearningContext(
        topic: moduleTitle,
        profile: profile,
        pathId: pathId,
        isModule: true,
      );
      senseBlock = sense.notesBlock;
      if (sense.generationTopic.isNotEmpty) subject = sense.generationTopic;
    } catch (_) {}

    final userPrompt = '''
Write structured study notes for this learning module as Markdown.
$groundingRules

Use this Markdown structure:
# Module overview
## Key takeaways
- bullet points
## Concepts
### Subtopic (as needed)
- bullets; include fenced code blocks with language tags when helpful
## What to practice next
- short actionable bullets

Return a single JSON object only:
{"notes":"# Module overview\\n..."}

${senseBlock}Module title: $subject
Existing summary: ${moduleSummary.isEmpty ? '(empty)' : moduleSummary}
${usedTranscript ? '' : 'Resources:\n$resourceBlock'}
$sourceBlock
''';

    final complaint = learnerNote?.trim() ?? '';
    final prompt = complaint.isEmpty
        ? userPrompt
        : '$userPrompt\n\nThe learner said this module has a problem: $complaint\n'
            'Rewrite the notes so that problem is fixed. Stay on "$subject".';
    try {
      final raw = await llmManager.completeJson(
        userPrompt: prompt,
        systemPrompt:
            'You are a study coach. Respond with a single valid JSON object only. No markdown fences around the JSON.',
        recordBuiltinQuota: true,
      );
      return ModuleNotesResult(
        notes: _notesFromModel(raw, subject, moduleSummary),
        usedTranscript: usedTranscript,
      );
    } on NoInternetException {
      rethrow;
    } on BuiltInQuotaExceededException {
      rethrow;
    } catch (_) {
      return ModuleNotesResult(
        notes: _fallbackNotes(subject, moduleSummary),
        usedTranscript: false,
      );
    }
  }

  static String _notesFromModel(String raw, String title, String summary) {
    final parsed = _parseModuleNotesResult(raw);
    if (parsed != null && parsed.notes.length >= 40) return parsed.notes;
    final stripped = _stripLeakage(raw).trim();
    if (stripped.startsWith('#') && stripped.length >= 40) return stripped;
    return _fallbackNotes(title, summary);
  }

  static String _fallbackNotes(String title, String summary) {
    final cleanTitle = title.trim().isEmpty ? 'This module' : title.trim();
    final body = summary.trim().isEmpty
        ? '$cleanTitle is the lesson. Watch the video in this module, then take the quiz.'
        : summary.trim();
    return '''
# Module overview
$body

## Key takeaways
- Stay on $cleanTitle.
- Use the video in this module, then check yourself with the quiz.

## What to practice next
- Pause the video once and write one example in your own words.
- Take the module quiz.
''';
  }

  static ModuleNotesResult? _parseModuleNotesResult(String raw) {
    try {
      final start = raw.indexOf('{');
      final end = raw.lastIndexOf('}');
      if (start < 0 || end <= start) return null;
      final map = jsonDecode(raw.substring(start, end + 1));
      if (map is! Map || map['notes'] == null) return null;
      final notes = _stripLeakage(map['notes'].toString().trim());
      if (notes.isEmpty) return null;
      // usedTranscript is decided by the caller from the fetch result, not the LLM.
      return ModuleNotesResult(notes: notes, usedTranscript: false);
    } catch (_) {
      return null;
    }
  }

  static String _stripLeakage(String notes) {
    return notes
        .replaceAll(RegExp(r'usedTranscript\s*[:=]\s*(true|false)', caseSensitive: false), '')
        .replaceAll(RegExp(r'"usedTranscript"\s*:\s*(true|false),?'), '')
        .replaceAll(RegExp(r'"source"\s*:\s*"(transcript|titles)",?'), '')
        .replaceAll(RegExp(r'source\s*[:=]\s*(transcript|titles)', caseSensitive: false), '')
        .trim();
  }

  static bool _isVoiceOpenQuestion(GeneratedQuestion q) {
    final t = q.type.toLowerCase();
    if (t == 'short_answer' || t == 'behavioral' || t == 'open') return true;
    return q.options.length == 1 && q.options.first == '__open__';
  }

  /// "PRACTICE STYLE" block for the learner's domain (fitness, DIY, art,
  /// coding, ...), so generation adapts to any kind of skill. Empty for the
  /// general domain only when there is no text to classify.
  static String _domainGuidance(Iterable<String> texts) {
    final nonEmpty = texts.where((t) => t.trim().isNotEmpty).toList();
    if (nonEmpty.isEmpty) return '';
    final profile = LearningDomains.profileForGoal(nonEmpty);
    return 'PRACTICE STYLE (${profile.label}): ${profile.promptGuidance} '
        'Any passage, dialogue, or code a question depends on goes in that question\'s "stimulus" field (kind passage or transcript; code as kind passage), never inside "text". A question must not say "read", "listen to", or "the code below" unless that material is in its stimulus.';
  }

  /// Exam label for paper-style quizzes. Prefer the exam field, then a goal
  /// that names IELTS or a similar test, so a submodule such as
  /// "Advanced English" is still written as that paper.
  String? _languageExamName(LearnerProfile profile, LearningContext context) {
    final named = profile.goalContext.trim();
    if (named.isNotEmpty) return named;
    if (LanguageExamResources.matches(context.goal)) return context.goal;
    for (final goal in learnerRepository.goalsOf(profile)) {
      if (LanguageExamResources.matches(goal)) return goal;
    }
    return null;
  }

  Future<LearningContext> _composeLearningContext({
    required String topic,
    required LearnerProfile profile,
    String? pathId,
    bool isModule = false,
  }) async {
    final goals = learnerRepository.goalsOf(profile);
    final goal = profile.goalContext.trim().isNotEmpty
        ? profile.goalContext.trim()
        : (goals.isNotEmpty ? goals.first : '');
    String? pathTitle;
    if (pathId != null) {
      try {
        pathTitle = (await learnerRepository.getPath(pathId))?.title;
      } catch (_) {}
    }
    return LearningContext.compose(
      topic: topic,
      goal: goal,
      pathTitle: pathTitle,
      isModule: isModule,
    );
  }

  Future<({String topic, String resolutionBlock})> _resolveTopicForGeneration(
    String topic,
  ) async {
    final resolver = GoalTopicResolver(llmManager: llmManager);
    final resolved = await resolver.resolve(topic);
    if (resolved == null) {
      return (topic: topic, resolutionBlock: '');
    }
    return (
      topic: resolved.effectiveTopic,
      resolutionBlock: resolved.promptBlock,
    );
  }
}

class ModuleNotesResult {
  const ModuleNotesResult({
    required this.notes,
    required this.usedTranscript,
  });

  final String notes;
  final bool usedTranscript;
}
