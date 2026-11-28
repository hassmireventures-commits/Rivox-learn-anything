import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../constants/quiz_kind.dart';
import '../../error/app_exception.dart';
import '../generation_job_service.dart';
import '../../router/app_navigation.dart';
import '../../router/route_path_observer.dart';
import '../../../shared/widgets/api_limit_dialog.dart';
import '../../network/network_service.dart';
import '../../providers/ai_platform_providers.dart';
import '../../providers/app_providers.dart';
import '../../services/agentic/agent_autonomy_policy.dart';
import '../../services/agentic/goal_content_validation_agent.dart';
import '../../services/built_in_ai_quota.dart';
import '../../services/generation_sizing.dart';
import '../../services/goal_topic_resolver.dart';
import '../../services/learner_goal_guard.dart';
import '../../services/topic_goal_relevance.dart';
import '../../../data/remote/ai/chat_reply_result.dart';
import '../../../shared/widgets/built_in_quota_dialog.dart';
import '../../../shared/widgets/generation_preflight_sheet.dart';
import '../../../shared/widgets/goal_required_dialog.dart';

/// Shared execution path for chat chips and Home next-session (MoSCoW M2/M4/M5).
class ProposedActionRunner {
  ProposedActionRunner._();

  static Future<void> run(
    BuildContext context,
    WidgetRef ref,
    ChatProposedAction action, {
    bool skipGenerationPreflight = false,
    bool handOffToBackground = false,
  }) async {
    if (action.isVideo) {
      // In-app player first (VideoSearchScreen); it only offers the YouTube
      // app itself when no embeddable, on-topic video is found.
      if (!context.mounted) return;
      await context.push('/video?q=${Uri.encodeQueryComponent(action.topic)}');
      return;
    }

    if (action.isNavigate) {
      final route = action.route;
      if (route == null || !context.mounted) return;
      // Captured before navigating: a tab route is opened with `go`, which
      // tears down the calling screen (chat) and its context along with it.
      final messenger = ScaffoldMessenger.of(context);
      final router = GoRouter.of(context);
      final origin = currentRoutePath.value;
      final isTab = isShellTabRoute(route);
      openAppRoute(context, route);
      if (!AgentAutonomyPolicy.mayAutoExecute(action)) return;
      // Undo for a push is a pop. For a tab switch the origin screen is gone,
      // so undo re-opens it (only possible when it was a named, pushed route).
      final VoidCallback? undo = !isTab
          ? () {
              if (router.canPop()) router.pop();
            }
          : (origin != null && !isShellTabRoute(origin))
          ? () => router.push(origin)
          : null;
      messenger.showSnackBar(
        SnackBar(
          content: Text('Opened ${action.topic}'),
          duration: const Duration(seconds: 5),
          action: undo == null
              ? null
              : SnackBarAction(label: 'Undo', onPressed: undo),
        ),
      );
      return;
    }

    final job = ref.read(generationJobServiceProvider);
    if (job.isBusy) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'A generation is already running — try again once it finishes.',
          ),
        ),
      );
      return;
    }
    final pendingRoute = job.pendingReadyRoute;
    if (pendingRoute != null) {
      job.clearTerminalState();
      context.push(pendingRoute);
      return;
    }

    try {
      await NetworkService.instance.ensureConnected();
    } catch (e) {
      if (!context.mounted) return;
      await showAppErrorDialog(context, e);
      return;
    }

    final learnerRepository = ref.read(learnerRepositoryProvider);
    final profile = await learnerRepository.getOrCreateProfile();
    if (!context.mounted) return;
    if (!LearnerGoalGuard.hasUsableGoal(
      profile,
      learnerRepository: learnerRepository,
    )) {
      await showGoalRequiredDialog(context);
      return;
    }

    final firewallResult = await ref
        .read(aiRequestPipelineProvider)
        .sanitizeTopic(action.topic);
    if (firewallResult.blocked) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(firewallResult.reason ?? "That topic isn't allowed."),
        ),
      );
      return;
    }
    final sanitizedTopic = firewallResult.sanitized;

    final goals = learnerRepository.goalsOf(profile);
    final goalLabel = profile.goalContext.trim().isNotEmpty
        ? profile.goalContext.trim()
        : (goals.isNotEmpty ? goals.first : sanitizedTopic);
    final personalization = await ref.read(personalizationProvider.future);

    String? rejectionFor(String topic) {
      final validation = GoalContentValidationAgent().validateGenerationTopic(
        goal: goalLabel,
        topic: topic,
        goalTopics: goals,
      );
      if (!validation.approved) {
        return "That topic doesn't match your current goal, so Rivox won't generate it.";
      }
      final relevance = TopicGoalRelevanceGate.evaluate(
        topic: topic,
        goalLabel: personalization.goalContextLabel,
        goalTopics: personalization.primaryTopics,
      );
      if (relevance.level == TopicGoalRelevance.offGoal) {
        return "That looks off-goal for your current focus, so I won't start it — "
            'you can still create it manually from the Create tab.';
      }
      return null;
    }

    var generationTopic = sanitizedTopic;
    final proposedRejection = rejectionFor(generationTopic);
    if (proposedRejection != null) {
      // A fix must still run. If the corrected title fails the goal check,
      // rebuild the quiz the learner already has, and put their complaint
      // in the prompt so the new questions are not the broken ones.
      var usedStoredTopic = false;
      if (action.isFixQuiz && (action.quizId?.isNotEmpty ?? false)) {
        final stored = await ref
            .read(quizRepositoryProvider)
            .getSession(action.quizId!);
        final storedTopic = stored?.topic.trim() ?? '';
        if (storedTopic.isNotEmpty && rejectionFor(storedTopic) == null) {
          generationTopic = storedTopic;
          usedStoredTopic = true;
        }
      }
      if (!usedStoredTopic) {
        if (!context.mounted) return;
        // The learner asked for this in chat, so a topic outside the goal is
        // theirs to allow: ask, instead of the old dead end that made chat
        // look unable to create a path or quiz. An org or domain goal keeps
        // the hard stop, because name drift is the risk there.
        final orgGoal =
            goals.any(GoalTopicResolver.needsResolution) ||
            GoalTopicResolver.needsResolution(goalLabel);
        final canOverride = !action.isFixQuiz && !orgGoal;
        if (!canOverride) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(proposedRejection)));
          return;
        }
        final go = await _confirmOffGoal(
          context,
          action: action,
          goalLabel: goalLabel,
        );
        if (!go || !context.mounted) return;
      }
    }

    final providers = await ref.read(aiProvidersProvider.future);
    final activeProvider = GenerationSizing.pickActiveCloudProvider(providers);
    final isBuiltin = GenerationSizing.isBuiltinProvider(activeProvider);

    if (isBuiltin) {
      try {
        await BuiltInAiQuota.instance.ensureCanGenerate();
      } on BuiltInQuotaExceededException {
        if (!context.mounted) return;
        final unlocked = await showBuiltInQuotaDialog(context);
        if (unlocked && context.mounted) {
          await run(
            context,
            ref,
            action,
            skipGenerationPreflight: skipGenerationPreflight,
          );
        }
        return;
      }
    }

    if (!skipGenerationPreflight &&
        AgentAutonomyPolicy.requiresGenerationPreflight(action) &&
        context.mounted) {
      final ok = await showGenerationPreflightSheet(
        context,
        action: action,
        activeProvider: activeProvider,
        isBuiltin: isBuiltin,
      );
      if (!ok || !context.mounted) return;
    }

    try {
      if (action.isFixQuiz) {
        await _replaceQuiz(
          ref,
          job,
          action,
          generationTopic,
          isBuiltin: isBuiltin,
        );
        if (!context.mounted) return;
        if (job.successRoute != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Replaced the quiz with one on $generationTopic'),
            ),
          );
        }
      } else if (action.isQuiz) {
        final count = GenerationSizing.clampQuizQuestionCount(
          questionCount: action.questionCount ?? 15,
          isBuiltin: isBuiltin,
        );
        final explanations = GenerationSizing.explanationsForBuiltin(
          requested: true,
          isBuiltin: isBuiltin,
          questionCount: count,
        );
        final pending = job.startQuiz(
          topic: generationTopic,
          questionCount: count,
          difficulty: action.difficulty ?? 'medium',
          explanations: explanations,
        );
        if (handOffToBackground && job.isRunning) job.continueInBackground();
        await pending;
      } else {
        final modules = GenerationSizing.clampPathModuleCount(
          moduleCount: action.pathModuleCount ?? 6,
          isBuiltin: isBuiltin,
        );
        final pending = job.startPath(
          focus: generationTopic,
          moduleCount: modules,
        );
        if (handOffToBackground && job.isRunning) job.continueInBackground();
        await pending;
      }
    } catch (e) {
      if (!context.mounted) return;
      await showAppErrorDialog(context, e);
    }
  }

  /// "This is outside your goal, create it anyway?" for a quiz or path the
  /// learner asked for in chat. True when they choose to go on.
  static Future<bool> _confirmOffGoal(
    BuildContext context, {
    required ChatProposedAction action,
    required String goalLabel,
  }) async {
    final what = action.isPath ? 'learning path' : 'quiz';
    final go = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Outside your goal'),
        content: Text(
          '"${action.topic}" is not part of your current goal ($goalLabel). '
          'Create the $what anyway?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Create anyway'),
          ),
        ],
      ),
    );
    return go ?? false;
  }

  /// Self-healing quiz repair: regenerate on the corrected topic, keeping
  /// the broken quiz's size, difficulty, and module link, and only delete the
  /// broken quiz once the replacement exists (a failed regeneration must not
  /// leave the learner with nothing).
  static Future<void> _replaceQuiz(
    WidgetRef ref,
    GenerationJobService job,
    ChatProposedAction action,
    String topic, {
    required bool isBuiltin,
  }) async {
    final quizRepository = ref.read(quizRepositoryProvider);
    final old = await quizRepository.getSession(action.quizId!);
    final count = GenerationSizing.clampQuizQuestionCount(
      questionCount: old?.questionCount ?? 10,
      isBuiltin: isBuiltin,
    );
    await job.startQuiz(
      topic: topic,
      questionCount: count,
      difficulty: old?.difficulty ?? 'medium',
      explanations: GenerationSizing.explanationsForBuiltin(
        requested: true,
        isBuiltin: isBuiltin,
        questionCount: count,
      ),
      quizKind: old?.quizKind ?? QuizKind.quick,
      pathId: old?.pathId,
      moduleIndex: old?.moduleIndex,
      groundingText: _fixGrounding(topic, action.learnerNote),
    );
    if (old != null && job.successRoute != null) {
      await quizRepository.deleteQuiz(old.uuid);
    }
  }

  static String _fixGrounding(String topic, String? note) {
    final complaint = note?.trim() ?? '';
    final detail = complaint.isEmpty
        ? 'The previous quiz on this topic was wrong or about the wrong subject.'
        : 'The learner said: $complaint';
    return '$detail\nWrite a replacement on "$topic" that corrects that problem. '
        'Do not repeat the broken material.';
  }
}
