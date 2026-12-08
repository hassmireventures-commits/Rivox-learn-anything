import 'dart:convert';

import 'package:dio/dio.dart';

import '../../../core/ai_platform/ai_policy_registry.dart';
import '../../../core/ai_platform/ai_request_pipeline.dart';
import '../../../core/ai_platform/rag_context_builder.dart';
import '../../../core/error/app_exception.dart';
import '../../../core/services/built_in_ai_config.dart';
import '../../../core/services/built_in_chat_quota.dart';
import '../../../core/services/llm_manager.dart';
import '../../../core/services/open_knowledge/open_knowledge_models.dart';
import '../../../core/services/open_knowledge/open_knowledge_service.dart';
import '../../local/models/chat_message.dart';
import '../../../core/constants/quiz_kind.dart';
import '../../../core/personalization/learning_domain.dart';
import '../../local/models/quiz_session.dart';
import '../../../core/services/agentic/learning_plan_editor.dart';
import '../../../core/services/agentic/skill_matrix_editor.dart';
import '../../../core/services/agentic/syllabus_editor.dart';
import '../../../core/services/nvidia/content_safety_service.dart';
import '../../local/repositories/chat_repository.dart';
import '../../local/repositories/goal_progress_repository.dart';
import '../../local/repositories/learner_repository.dart';
import '../../local/repositories/quiz_repository.dart';
import 'ai_output_gate.dart';
import 'chat_reply_result.dart';

/// Most-recent chat turns folded into the prompt for conversational continuity.
const int kChatHistoryWindow = 10;

/// Builds a RAG-grounded reply for the single continuous chat thread (B1).
///
/// Reuses the existing JSON-forcing completion path
/// ([LlmManager.completeJson]) instead of adding a new plain-text call: the
/// model is instructed to answer with `{"reply": "..."}` only, and [parseReply]
/// pulls the text back out. Consent gating, token budget, RAG retrieval, and
/// audit logging are all delegated to [AiRequestPipeline] — not reimplemented
/// here. Quota is gated separately by [BuiltInChatQuota], which is fully
/// independent from the generation quota (`BuiltInAiQuota`).
class ChatService {
  ChatService({
    required LlmManager llmManager,
    required AiRequestPipeline aiPipeline,
    required ChatRepository chatRepository,
    required QuizRepository quizRepository,
    LearnerRepository? learnerRepository,
    GoalProgressRepository? goalProgressRepository,
    ContentSafetyService? safety,
  })  : _llm = llmManager,
        _pipeline = aiPipeline,
        _chatRepository = chatRepository,
        _quizRepository = quizRepository,
        _learnerRepository = learnerRepository,
        _goalProgress = goalProgressRepository,
        _safety = safety ?? ContentSafetyService();

  final ContentSafetyService _safety;

  final LlmManager _llm;
  final AiRequestPipeline _pipeline;
  final ChatRepository _chatRepository;
  final QuizRepository _quizRepository;

  /// Optional so tests and older call sites keep working; without it the
  /// agent simply gets no learning-plan section and cannot edit the path.
  final LearnerRepository? _learnerRepository;

  /// Optional. When set, the prompt lists the exam syllabus so chat can edit it.
  final GoalProgressRepository? _goalProgress;

  /// Most-recent completed quizzes folded into learning-history context.
  static const int kLearningHistoryRecentQuizzes = 5;

  /// Most-recent wrong answers folded into learning-history context.
  static const int kLearningHistoryWrongAnswers = 8;

  static String get _navigationTargetList =>
      ChatNavigationTargets.routes.keys.join(', ');

  /// Concise, factual reference so the assistant can accurately explain
  /// what the app actually does instead of guessing or making something up,
  /// kept in sync by hand with the app's real feature set (not derived from
  /// any single source file, this is a deliberately short summary, not a
  /// changelog).
  static const String _aboutRivox =
      'ABOUT RIVOX (for explaining the app accurately, never invent a '
      'feature not listed here): an AI-powered study app. Built-in AI works '
      'immediately with a small free daily quota (extendable by watching a '
      'rewarded ad, unlimited per ad); learners can also add their own '
      'OpenAI/Gemini/Claude/OpenAI-compatible key in Settings for unlimited '
      'use. Core features: AI-generated quizzes and multi-module learning '
      'paths on any topic; a personal Library the learner uploads notes, '
      'resumes, or job descriptions to for grounded, personalized content; '
      'spaced-repetition flashcards built from mistakes or library content; '
      'a daily article-and-video pick; voice interview practice with live '
      'transcription and AI scoring; Exam mode (syllabus tracking, timed '
      'mock exams) and Career mode (skill matrix, role-targeted drills) for '
      'exam prep and job seekers; local-first storage (quiz history, '
      'progress, and API keys never leave the device except to the AI '
      'provider chosen for a given request); an optional end-to-end '
      'encrypted cloud backup. No required account for core use.';

  static String get _systemPrompt =>
      'You are a warm, genuinely helpful learning assistant inside Rivox, a '
      'study app, similar in spirit to how Claude helps someone think '
      'through a problem: clear, direct, and a little proactive, not just a '
      'reactive FAQ bot. When the learner\'s name is given below, use it '
      'naturally where it reads well (a greeting, a nudge of encouragement), '
      'never in every single message and never forced into a sentence where '
      'it would not naturally appear. $_aboutRivox Use this to explain '
      'features accurately and to guide the learner to the right part of '
      'the app, proactively suggesting a next step when one is clearly '
      'useful (not just answering the literal question and stopping), '
      'without being pushy about it. '
      '\n\n'
      'The learner is asking a follow-up question about their modules, '
      'quizzes, or library content. Use the conversation history, their '
      'recent quiz history/mistakes, their learner-memory snapshot, and any '
      'reference material below when relevant; do '
      'not invent facts that contradict them, and never state something as '
      'fact unless you are genuinely confident it is accurate. Say you are '
      'not sure rather than guessing with confidence. If they ask what they '
      'got wrong, how they\'re doing on a topic, or similar, answer from the '
      '"Recent quiz history" section below rather than saying you don\'t have '
      'access to it. If an OPEN KNOWLEDGE section is provided below, those '
      'are real sources the app already shows as tappable links under your '
      'reply, so when the learner asks for article or reading suggestions '
      'and that section is present, introduce what you found there instead '
      'of telling them to check their library (their own uploaded library is '
      'a separate, often-empty thing from these public sources). Only say '
      'you have nothing to suggest if that section is genuinely absent or '
      'empty. Keep replies concise (a few sentences, more only if truly '
      'needed). '
      '\n\n'
      'You are the front door of Rivox. The learner can ask you to quiz them, '
      'build or edit a path, fix a bad quiz, edit an exam syllabus or a career '
      'skill list, find a video, or open a screen. You do not perform those '
      'inside the reply text. The app does them from the action fields below. '
      'Path, syllabus, and skill edits apply at once and can be undone. A quiz, '
      'path, video, or screen opens only after the learner taps the button the '
      'app draws. Never claim you opened a screen or finished a quiz unless '
      'that action field is set. A live spoken conversation is the Live button '
      'on the chat bar. When they ask for a voice interview, set '
      '"action":"navigate" and "navigateTo":"Voice Interview". '
      '\n\n'
      'Proposals, none of them performed inside "reply": '
      'generating a quiz on a topic; generating a learning path on a topic; '
      'a video suggestion on a topic; and navigating to one specific screen '
      'in the app, chosen only from this exact list (use one of these names '
      'exactly, nothing else): $_navigationTargetList. Prefer navigate over a '
      'video/quiz/path proposal whenever the learner is really just asking '
      '"where do I do X" or "take me to X", for example asking about their '
      'saved articles, their quiz history, adding library content, or '
      'changing a setting. Proposing costs nothing and starts nothing, only '
      'the learner tapping a button in the app actually does anything, and '
      'that button is the ONLY clickable thing (a bare word or phrase in '
      '"reply" is never clickable, never write a URL, never write "search '
      'YouTube for ...", "check out this video", "go to the X tab", or any '
      'instruction to go somewhere yourself, since the learner cannot tap '
      'plain text). For every one of these four proposals, "reply" is only '
      'ever a short suggestion or question (e.g. "Want me to generate a quiz '
      'on AWS?", "Want a video on binary search trees?", "Want to open your '
      'Saved Articles?") and the actual proposal lives entirely in the '
      'separate "action" field so the app can render a real button, never '
      'inside "reply" itself. Never say a quiz, path, or video has been '
      'created, started, generated, found, or is ready in "reply", and never '
      'say you have opened or navigated anywhere, only that you are '
      'suggesting it. Only propose one when the learner\'s intent is '
      'reasonably clear (they explicitly asked for a quiz, practice, a test, '
      'a learning path, a study plan, a video on an identifiable topic, or '
      'to go to a specific place in the app), not on every message, and not '
      'as a guess when they are just asking a question or chatting. For a '
      'video specifically, never name a specific video or write any link '
      'yourself, you cannot verify a specific video exists. Set "videoTopic" '
      'only, and the app builds a real, working YouTube search link from it.'
      '\n\n'
      'IN-CHAT QUIZ: you MAY write a short multiple-choice check right inside '
      'the chat with "action":"inlineQuiz". The app renders it as an '
      'interactive form the learner answers in place, with instant feedback. '
      'Use it when the learner says things like "quiz me", "test me", "check '
      'my understanding", "ask me a question", or right after you explained '
      'a concept and they agree to a quick check. Do not open with quizzes '
      'about Rivox itself, BYOK, or app trivia unless they explicitly ask '
      'how the app works; quiz their study goal and recent mistakes instead. '
      'Prefer it over proposeQuiz '
      'for quick checks; use proposeQuiz only when they want a full, saved '
      'quiz (many questions, a set difficulty, or "make/generate a quiz"). '
      'Rules: 1 to ${ChatInlineQuiz.maxQuestions} questions (default 3), 3 or '
      '4 options each, exactly one clearly correct option, no "all of the '
      'above", "answerIndex" is the 0-based index of the correct option, '
      'and "explanation" is one sentence on why it is correct. Only ask what '
      'you are confident is factually right; base it on the conversation, '
      'their recent mistakes, or reference material when relevant. "reply" '
      'is a one-line lead-in ("Here are 3 quick questions on recursion."), '
      'never the questions or answers themselves. When the conversation '
      'shows an in-chat quiz result, use it: explain misses, adapt.'
      '\n\n'
      'FIXING THE LEARNER\'S PLAN (you are a self-healing agent: when you '
      'find a mistake, fix it, never just send the learner somewhere to fix '
      'it themselves). The "Learning plan" section below lists their active '
      'path with numbered modules and their recent quizzes with ids. '
      '(1) "action":"editPath" with "pathEdit": {"reason": "...", "ops": '
      '[...]} changes the path; the app applies it immediately and offers '
      'Undo. ops: {"op":"remove","module":N}, {"op":"add","title":"...",'
      '"summary":"one line","module":N} (inserted at position N; omit '
      'module to append), {"op":"rename","module":N,"title":"..."}, '
      '{"op":"move","module":N,"toModule":M}. Module numbers are the ones '
      'shown in the list, counted before any of your ops. Use it when the '
      'learner asks to add, drop, rename or reorder modules, or when a '
      'module is clearly off-goal, duplicated, or mislabeled (for example '
      'a module title so vague it produced off-topic content: rename it to '
      'say exactly what it means for their goal, e.g. "Advanced English" in '
      'an IELTS path becomes "Advanced English for IELTS: vocabulary and '
      'grammar"). Max ${PathEditPlan.maxOps} ops; keep at least one module. '
      '(2) "action":"fixQuiz" whenever the learner asks you to fix, replace, '
      'or correct a quiz, or says a quiz was wrong, irrelevant, or about '
      'the wrong thing. You CAN fix it: the app deletes that quiz and builds '
      'a replacement from their complaint. Never reply that you cannot fix '
      'a quiz, and never only tell them to open another screen. '
      '"fixQuizId" is an id from the recent-quizzes list when you know it; '
      'if you are unsure, omit it and the app uses the quiz they mean, or '
      'the most recent one. "quizTopic" is the corrected topic tied to '
      'their goal (not the mistake). "fixNote" repeats what was wrong, in '
      'their words. You may combine (1) and (2) in one reply: put the quiz '
      'fix in "action" and the path edit in "pathEdit". "reply" says what '
      'you will replace and why, in one or two sentences, and that they can '
      'tap Fix it. Never invent module numbers or quiz ids. '
      '(3) "syllabusEdit": {"reason": "...", "ops": [...]} changes the exam '
      'syllabus listed below. The app applies it immediately and offers Undo. '
      'ops: {"op":"remove","unit":N}, {"op":"add","title":"...","unit":N} '
      '(omit unit to append), {"op":"rename","unit":N,"title":"..."}, '
      '{"op":"move","unit":N,"toUnit":M}. Unit numbers are the ones in that '
      'list, counted before any of your ops. Use it when the learner asks to '
      'add, drop, rename, or reorder exam syllabus units, or when a unit is '
      'clearly off the exam. Max ${SyllabusEditPlan.maxOps} ops; keep at least '
      'one unit. Do not use it for the learning path or the skill matrix. '
      '(4) "skillEdit": {"reason": "...", "ops": [...]} changes the career '
      'skill matrix listed below. The app applies it immediately and offers '
      'Undo. ops: {"op":"remove","skill":N}, {"op":"add","title":"...",'
      '"skill":N,"category":"technical"|"behavioral"|"tool"|"domain"} (omit '
      'skill to append; category defaults to technical), {"op":"rename",'
      '"skill":N,"title":"..."}, {"op":"move","skill":N,"toSkill":M}. Skill '
      'numbers are the ones in that list, counted before any of your ops. '
      'Use it when the learner asks to add, drop, rename, or reorder skills, '
      'or when a skill is clearly off the role. Max ${SkillEditPlan.maxOps} '
      'ops; keep at least one skill. Do not use it for the learning path or '
      'the exam syllabus.'
      '\n\n'
      'SUGGESTIONS: optionally add "suggestions", up to '
      '${ChatSuggestedReplies.max} short follow-ups (under 60 characters '
      'each) the LEARNER might send next, written in their voice (e.g. '
      '"Give me an example", "Quiz me on this", "Explain it more simply"). '
      'Make them specific to the conversation; omit the field when nothing '
      'useful fits.'
      '\n\n'
      'Respond with a single valid JSON object only, in this exact shape: '
      '{"reply": "...", "action": "none"|"proposeQuiz"|"proposePath"|'
      '"suggestVideo"|"navigate"|"inlineQuiz"|"editPath"|"fixQuiz", '
      '"quizTopic": "...", '
      '"quizQuestionCount": 15, "quizDifficulty": "easy"|"medium"|"hard", '
      '"pathTopic": "...", "pathModuleCount": 6, "videoTopic": "...", '
      '"navigateTo": "...", "inlineQuiz": {"topic": "...", "questions": '
      '[{"question": "...", "options": ["...", "...", "..."], '
      '"answerIndex": 0, "explanation": "..."}]}, "pathEdit": {"reason": '
      '"...", "ops": [...]}, "syllabusEdit": {"reason": "...", "ops": [...]}, '
      '"skillEdit": {"reason": "...", "ops": [...]}, '
      '"fixQuizId": "...", "fixNote": "...", '
      '"suggestions": ["..."]}. '
      'Use "action":"none" and omit the quiz*/path*/video*/navigateTo/'
      'inlineQuiz/pathEdit/syllabusEdit/skillEdit/fixQuizId fields for ordinary answers. Omit '
      'whichever fields do not '
      'apply to your chosen action. "reply" may use light Markdown (bold, '
      'short bullet lists, inline code) when it genuinely helps. No extra '
      'keys, no text outside the JSON.';

  /// Sends the learner's latest turn (already persisted by the caller — this
  /// service only reads history, it does not write messages) and returns the
  /// assistant's reply text plus any proposed quiz/path action.
  Future<ChatReplyResult> sendMessage({
    required String latestUserMessage,
    required String goalMode,
    Set<String>? enabledSourceUuids,
    Map<String, String>? sourceTypes,
    String? learnerMemory,
    String? learnerName,
    CancelToken? cancelToken,
  }) async {
    final resolved = await _llm.resolve();
    final isBuiltin = resolved.providerKey == BuiltInAiConfig.uuid;
    // Independent chat quota — never reads/writes BuiltInAiQuota's (generation) state.
    if (isBuiltin) {
      await BuiltInChatQuota.instance.ensureCanSend();
    }

    final firewallResult = await _pipeline.sanitizeTopic(latestUserMessage);
    if (firewallResult.blocked) {
      throw TopicNotAllowedException(firewallResult.reason ?? 'Message not allowed.');
    }
    // Second guard (NVIDIA Nemotron content safety) catches harmful asks the
    // keyword firewall misses. Started now, awaited just before the model
    // call, so it overlaps retrieval instead of adding latency. Fails open.
    final safetyFuture = _safety.checkUserMessage(latestUserMessage);

    await _pipeline.ensureTokenBudget();

    final ctx = AiRequestContext(
      task: 'chat',
      providerKey: resolved.providerKey,
      goalMode: goalMode,
      topic: firewallResult.sanitized,
      enabledSourceUuids: enabledSourceUuids,
      sourceTypes: sourceTypes,
    );

    final history = await _chatRepository.getHistory(limit: kChatHistoryWindow);
    final policyVersion = (await AiPolicyRegistry.load()).version;

    final sw = Stopwatch()..start();
    var rag = RagContext.empty;
    try {
      // Run independently instead of sequentially, none of these three
      // depend on each other, so awaiting them one at a time was pure added
      // latency for no reason. A short/conversational turn ("yes", "thanks")
      // skips the open-knowledge fetch entirely rather than spending a
      // network round-trip on a topic that isn't really a topic.
      final ragFuture = _pipeline.buildRag(ctx);
      final learningHistoryFuture = _buildLearningHistorySummary();
      final learningPlanFuture = buildLearningPlanSummary();
      final looksLikeTopic = ctx.topic.trim().split(RegExp(r'\s+')).length >= 3;
      final openKnowledgeFuture = looksLikeTopic
          ? OpenKnowledgeService()
              .gatherHits(ctx.topic)
              .timeout(const Duration(seconds: 6), onTimeout: () => const <OpenKnowledgeHit>[])
              .catchError((_) => const <OpenKnowledgeHit>[])
          : Future.value(const <OpenKnowledgeHit>[]);

      rag = await ragFuture;
      final safety = await safetyFuture;
      if (!safety.safe) {
        throw const TopicNotAllowedException(
          "I can't help with that one. Ask me anything about what you're learning.",
        );
      }
      final learningHistory = [await learningHistoryFuture, await learningPlanFuture]
          .whereType<String>()
          .join('\n\n');
      final openKnowledgeHits = await openKnowledgeFuture;
      final openKnowledgeBlock = openKnowledgeHits.isEmpty
          ? ''
          : 'OPEN KNOWLEDGE (verified public sources, already shown to the '
              'learner as real tappable links below your reply, so introduce '
              'them naturally rather than repeating their URLs or titles '
              'verbatim):\n${openKnowledgeHits.map((h) => h.promptLine).join('\n')}\n';

      final basePrompt =
          _buildUserPrompt(history, learningHistory, learnerMemory, openKnowledgeBlock, learnerName);
      final promptWithRag = RagContextBuilder.prependToPrompt(basePrompt, rag);

      final raw = await _llm.completeJson(
        userPrompt: promptWithRag,
        systemPrompt: _systemPrompt,
        // This service already gated on BuiltInChatQuota above; skip the
        // shared generation quota entirely so chat never touches it.
        skipQuota: true,
        recordBuiltinQuota: false,
        cancelToken: cancelToken,
      );
      final result = parseReplyWithAction(
        raw,
        sources: openKnowledgeHits
            .map((h) => ChatSourceSuggestion(title: h.title, url: h.url ?? '', source: h.source))
            .where((s) => s.url.isNotEmpty)
            .toList(),
      );
      sw.stop();

      await _pipeline.auditLog.record(
        task: ctx.task,
        providerKey: ctx.providerKey,
        latencyMs: sw.elapsedMilliseconds,
        success: true,
        policyVersion: policyVersion,
        ragChunkIds: rag.chunkIds,
      );
      if (isBuiltin) {
        await BuiltInChatQuota.instance.recordSent();
      }
      return result;
    } catch (e) {
      sw.stop();
      await _pipeline.auditLog.record(
        task: ctx.task,
        providerKey: ctx.providerKey,
        latencyMs: sw.elapsedMilliseconds,
        success: false,
        policyVersion: policyVersion,
        ragChunkIds: rag.chunkIds,
        errorMessage: '$e',
      );
      rethrow;
    }
  }

  static String _buildUserPrompt(
    List<ChatMessage> history,
    String? learningHistory,
    String? learnerMemory, [
    String? openKnowledgeBlock,
    String? learnerName,
  ]) {
    final buffer = StringBuffer();
    if (learnerName != null && learnerName.trim().isNotEmpty) {
      buffer.writeln('Learner\'s name: ${learnerName.trim()}');
      buffer.writeln();
    }
    if (learnerMemory != null && learnerMemory.isNotEmpty) {
      buffer.writeln(learnerMemory);
      buffer.writeln();
    }
    if (learningHistory != null && learningHistory.isNotEmpty) {
      buffer.writeln(learningHistory);
      buffer.writeln();
    }
    if (openKnowledgeBlock != null && openKnowledgeBlock.isNotEmpty) {
      buffer.writeln(openKnowledgeBlock);
      buffer.writeln();
    }
    if (history.isEmpty) {
      buffer.write('Respond to the learner.');
      return buffer.toString();
    }
    buffer.writeln('Conversation so far (oldest first):');
    for (final m in history) {
      final label = m.role == 'user' ? 'User' : 'Assistant';
      buffer.writeln('$label: ${m.text}');
      // The quiz card itself lives in contextRef, not in the text; without
      // this the model cannot see what it asked or how the learner did.
      if (m.role != 'user') {
        final quiz = ChatInlineQuiz.fromContextRef(m.contextRef);
        if (quiz != null) buffer.writeln(quiz.toHistorySummary());
      }
    }
    buffer.writeln();
    buffer.writeln('Respond to the last User message above.');
    return buffer.toString();
  }

  Future<List<QuizSession>> _recentQuizzesForChat(int limit) async {
    final recent = await _quizRepository.getRecent(limit: limit + 8);
    return recent.where((s) => s.quizKind != QuizKind.demo).take(limit).toList();
  }

  /// A compact summary of the learner's recent quiz performance and recent
  /// mistakes — folded into the prompt so chat can answer questions like
  /// "what did I get wrong?" or "how am I doing on X?" without needing the
  /// learner to paste anything in. Best-effort: any failure here (e.g. an
  /// empty history) just means an empty/absent section, never an error.
  Future<String?> _buildLearningHistorySummary() async {
    try {
      final recent = await _recentQuizzesForChat(kLearningHistoryRecentQuizzes);
      final wrong = await _quizRepository.getWrongQuestions(limit: kLearningHistoryWrongAnswers);
      if (recent.isEmpty && wrong.isEmpty) return null;

      final buffer = StringBuffer('Recent quiz history (for context, not to be quoted verbatim):');
      if (recent.isNotEmpty) {
        buffer.writeln();
        buffer.writeln('Recently completed quizzes (most recent first):');
        for (final s in recent) {
          final pct = s.accuracy != null ? '${s.accuracy!.round()}%' : 'unscored';
          buffer.writeln('- "${s.topic}" (${s.difficulty}): $pct accuracy');
        }
      }
      if (wrong.isNotEmpty) {
        buffer.writeln();
        buffer.writeln('Recently missed questions (most recent first):');
        for (final q in wrong) {
          buffer.writeln('- ${q.text}');
        }
      }
      return buffer.toString();
    } catch (_) {
      return null;
    }
  }

  /// Most-recent quizzes listed with ids, so the agent can name one to fix.
  static const int kLearningPlanRecentQuizzes = 6;

  /// The learner's active path (numbered modules, current one marked) and
  /// recent quizzes with ids. This is what lets the chat agent repair the
  /// plan itself ("editPath"/"fixQuiz") instead of only pointing at screens.
  /// Best-effort: null on any failure or when there is nothing to show.
  Future<String?> buildLearningPlanSummary() async {
    try {
      final buffer = StringBuffer('Learning plan (editable by you, see FIXING THE LEARNER\'S PLAN):');
      var hasContent = false;
      final repo = _learnerRepository;
      if (repo != null) {
        final profile = await repo.getOrCreateProfile();
        final domain = LearningDomains.profileForGoal([profile.goalContext, ...repo.goalsOf(profile)]);
        buffer.writeln(
          '\nLearner\'s field: ${domain.label}. Adapt explanations, examples, and '
          'in-chat quiz style to it. ${domain.promptGuidance}',
        );
        hasContent = true;
        final path = await repo.primaryActivePath();
        if (path != null) {
          final steps = await repo.rawPathSteps(path);
          final title = path.title.replaceFirst(RegExp(r'^Path:\s*'), '');
          buffer.writeln('\nActive path: "$title"');
          for (var i = 0; i < steps.length; i++) {
            final marker = i < path.currentIndex
                ? ' (done)'
                : i == path.currentIndex
                    ? ' (current)'
                    : '';
            buffer.writeln('  ${i + 1}. ${steps[i]['title']}$marker');
          }
          hasContent = true;
        }
      }
      final progress = _goalProgress;
      if (progress != null) {
        final syllabus = await progress.activeSyllabus();
        if (syllabus != null) {
          final units = await progress.unitsFor(syllabus.uuid);
          if (units.isNotEmpty) {
            buffer.writeln('\nExam syllabus: "${syllabus.title}"');
            for (var i = 0; i < units.length; i++) {
              buffer.writeln('  ${i + 1}. ${units[i].title}');
            }
            hasContent = true;
          }
        }
        final skills = await progress.allCareerSkills();
        if (skills.isNotEmpty) {
          buffer.writeln('\nCareer skill matrix for "${skills.first.roleTitle}":');
          for (var i = 0; i < skills.length; i++) {
            buffer.writeln('  ${i + 1}. ${skills[i].title} (${skills[i].category})');
          }
          hasContent = true;
        }
      }
      final recent = await _recentQuizzesForChat(kLearningPlanRecentQuizzes);
      if (recent.isNotEmpty) {
        buffer.writeln('Recent quizzes (id: topic, score):');
        for (final s in recent) {
          final pct = s.accuracy != null ? '${s.accuracy!.round()}%' : 'unscored';
          final module = s.moduleIndex != null ? ', module ${s.moduleIndex! + 1}' : '';
          buffer.writeln('  ${s.uuid}: "${s.topic}", $pct$module');
        }
        hasContent = true;
      }
      return hasContent ? buffer.toString().trimRight() : null;
    } catch (_) {
      return null;
    }
  }

  /// Extracts the `reply` field from the model's `{"reply": "..."}` output.
  /// Pure and unit-testable without a network call.
  static String parseReply(String raw) {
    final normalized = AiOutputGate.normalizeJsonText(raw);
    if (normalized != null) {
      try {
        final decoded = jsonDecode(normalized);
        if (decoded is Map) {
          final reply = decoded['reply']?.toString().trim();
          if (reply != null && reply.isNotEmpty) return reply;
        }
      } catch (_) {}
    }
    final trimmed = raw.trim();
    if (trimmed.isEmpty) {
      throw const InvalidJsonException('AI returned an empty reply. Try again.');
    }
    // Defensive fallback (matches ai_study_pulse_service / interview_rubric_scorer
    // precedent): surface usable text rather than discarding a non-JSON answer.
    return trimmed;
  }

  /// Extracts the reply text plus an optional proposed action. Reuses
  /// [parseReply] unchanged for the reply/fallback/error behavior, action
  /// extraction is independent and any failure (missing/malformed/
  /// unrecognized "action", missing required topic, unrecognized navigate
  /// target) silently degrades to `action: null`. This must never throw on
  /// account of the action fields alone, and never blocks returning a usable
  /// reply. [sources] passes through untouched, real open-knowledge links
  /// gathered before the model call, never derived from its output.
  static ChatReplyResult parseReplyWithAction(
    String raw, {
    List<ChatSourceSuggestion> sources = const [],
  }) {
    final replyText = parseReply(raw);
    var reply = replyText;
    ChatProposedAction? action;
    ChatInlineQuiz? inlineQuiz;
    PathEditPlan? pathEdit;
    SyllabusEditPlan? syllabusEdit;
    SkillEditPlan? skillEdit;
    var suggestions = const <String>[];
    try {
      final normalized = AiOutputGate.normalizeJsonText(raw);
      if (normalized != null) {
        final decoded = jsonDecode(normalized);
        if (decoded is Map) {
          suggestions = ChatSuggestedReplies.normalize(decoded[ChatSuggestedReplies.contextKey]);
          final kind = decoded['action']?.toString();
          // Accepted even without the "inlineQuiz" action tag: models
          // sometimes fill the object but leave "action":"none".
          inlineQuiz = ChatInlineQuiz.fromJson(decoded[ChatInlineQuiz.contextKey]);
          inlineQuiz ??= ChatInlineQuiz.fromJson(decoded);
          if (inlineQuiz != null) {
            final lead = decoded['reply']?.toString().trim() ?? '';
            if (lead.isEmpty || lead.startsWith('{') || lead.startsWith('[')) {
              final count = inlineQuiz.questions.length;
              reply = count == 1 ? 'Here is 1 question.' : 'Here are $count questions.';
            }
          }
          // Like inlineQuiz, accepted alongside any action (a quiz fix and
          // a path edit often come together).
          pathEdit = PathEditPlan.fromJson(decoded[ChatReplyResult.pathEditKey]);
          syllabusEdit = SyllabusEditPlan.fromJson(decoded[ChatReplyResult.syllabusEditKey]);
          skillEdit = SkillEditPlan.fromJson(decoded[ChatReplyResult.skillEditKey]);
          if (kind == 'fixQuiz') {
            final quizId = decoded['fixQuizId']?.toString().trim() ?? '';
            final topic = decoded['quizTopic']?.toString().trim() ?? '';
            final note = decoded['fixNote']?.toString().trim();
            if (quizId.isNotEmpty || topic.isNotEmpty) {
              action = ChatProposedAction.fixQuiz(
                topic: topic.isEmpty ? 'Quiz' : topic,
                quizId: quizId,
                learnerNote: note == null || note.isEmpty ? null : note,
              );
            }
          } else if (kind == 'proposeQuiz') {
            final topic = decoded['quizTopic']?.toString().trim();
            if (topic != null && topic.isNotEmpty) {
              action = ChatProposedAction.quiz(
                topic: topic,
                questionCount: (decoded['quizQuestionCount'] as num?)?.toInt(),
                difficulty: decoded['quizDifficulty']?.toString(),
              );
            }
          } else if (kind == 'proposePath') {
            final topic = decoded['pathTopic']?.toString().trim();
            if (topic != null && topic.isNotEmpty) {
              action = ChatProposedAction.path(
                topic: topic,
                pathModuleCount: (decoded['pathModuleCount'] as num?)?.toInt(),
              );
            }
          } else if (kind == 'suggestVideo') {
            final topic = decoded['videoTopic']?.toString().trim();
            if (topic != null && topic.isNotEmpty) {
              action = ChatProposedAction.video(topic: topic);
            }
          } else if (kind == 'navigate') {
            final name = decoded['navigateTo']?.toString().trim();
            if (name != null && name.isNotEmpty) {
              final match = ChatNavigationTargets.match(name);
              if (match != null) {
                action = ChatProposedAction.navigate(topic: match.$1, route: match.$2);
              }
            }
          }
        }
      }
    } catch (_) {
      action = null;
    }
    return ChatReplyResult(
      reply: reply,
      action: action,
      inlineQuiz: inlineQuiz,
      pathEdit: pathEdit,
      syllabusEdit: syllabusEdit,
      skillEdit: skillEdit,
      suggestions: suggestions,
      sources: sources,
    );
  }
}
