import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers/app_providers.dart';
import '../../core/locale/app_localizations_ext.dart';
import '../../core/router/app_navigation.dart';
import '../../core/router/ask_navigation.dart';
import '../../core/services/agentic/learner_session_action.dart';
import '../../core/services/generation_job_service.dart';
import '../../core/services/agentic/proposed_action_runner.dart';
import '../../core/theme/rivox_tokens.dart';
import '../navigation/study_path_navigation.dart';
import '../design_system/future/rivox_future.dart';

/// Primary Home CTA for the agentic "next session" (MoSCoW M1).
class NextSessionCard extends ConsumerWidget {
  const NextSessionCard({
    super.key,
    required this.session,
    this.aiBrief,
    this.aiBriefOffline = false,
  });

  final LearnerSessionAction session;
  final String? aiBrief;
  final bool aiBriefOffline;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final job = ref.watch(generationJobServiceProvider);
    final building =
        job.isBusy &&
        (job.kind == GenerationJobKind.quiz ||
            job.kind == GenerationJobKind.path);
    final ready = job.pendingReadyRoute;
    final failed = !job.isBusy && job.errorMessage != null;
    final hasBrief = aiBrief != null && aiBrief!.trim().isNotEmpty;

    return GlassSurfaceCard(
      featured: true,
      radius: RivoxFuture.radiusFeature,
      padding: const EdgeInsetsDirectional.fromSTEB(20, 20, 20, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _NextSessionChip(label: 'Next session'),
          const SizedBox(height: RivoxSpace.md),
          Text(
            session.title,
            style: theme.textTheme.headlineSmall?.copyWith(
              color: scheme.onSurface,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          // The line above Start: the AI's note about what the learner
          // is studying; the plain planner reason only while that is
          // loading or unavailable.
          Text(
            hasBrief ? aiBrief!.trim() : session.reason,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          if (failed) ...[
            const SizedBox(height: 10),
            Text(
              job.errorMessage!,
              style: theme.textTheme.bodyMedium?.copyWith(color: scheme.error),
            ),
          ],
          const SizedBox(height: RivoxSpace.lg),
          Row(
            children: [
              Expanded(
                child: GradientPrimaryButton(
                  label: building
                      ? (job.kind == GenerationJobKind.path
                            ? 'Building your path'
                            : 'Building your quiz')
                      : ready != null
                      ? 'Open'
                      : _buttonLabel(session),
                  icon: building
                      ? Icons.autorenew_rounded
                      : _buttonIcon(session),
                  onPressed: building
                      ? null
                      : ready != null
                      ? () {
                          ref
                              .read(generationJobServiceProvider)
                              .clearTerminalState();
                          context.push(ready);
                        }
                      : () => _onTap(context, ref),
                ),
              ),
              const SizedBox(width: RivoxSpace.md),
              _PathButton(
                label: context.l10n.homeOpenPath,
                onTap: () => context.go('/learn'),
              ),
            ],
          ),
          if (!building && ready == null) ...[
            const SizedBox(height: RivoxSpace.xs),
            _AskInsteadRow(
              onTap: () => openAsk(context, prompt: AskStarters.today),
            ),
          ],
        ],
      ),
    );
  }

  String _buttonLabel(LearnerSessionAction session) {
    return switch (session.kind) {
      LearnerSessionKind.openReadyGeneration => 'Open',
      LearnerSessionKind.flashcardReview => 'Review now',
      LearnerSessionKind.continuePath => 'Continue path',
      LearnerSessionKind.encourageBreak => 'Got it',
      LearnerSessionKind.openStudyPlan => 'Open study plan',
      LearnerSessionKind.dailyContent => "Open today's pick",
      LearnerSessionKind.suggestPath => 'Start path',
      _ => 'Start',
    };
  }

  IconData _buttonIcon(LearnerSessionAction session) {
    return switch (session.kind) {
      LearnerSessionKind.flashcardReview => Icons.style_rounded,
      LearnerSessionKind.continuePath => Icons.route_rounded,
      LearnerSessionKind.openStudyPlan => Icons.calendar_month_rounded,
      LearnerSessionKind.dailyContent => Icons.auto_stories_rounded,
      LearnerSessionKind.encourageBreak => Icons.self_improvement_rounded,
      _ => Icons.play_arrow_rounded,
    };
  }

  Future<void> _onTap(BuildContext context, WidgetRef ref) async {
    switch (session.kind) {
      case LearnerSessionKind.openReadyGeneration:
        final route = session.readyRoute;
        if (route == null) return;
        ref.read(generationJobServiceProvider).clearTerminalState();
        if (context.mounted) context.push(route);
      case LearnerSessionKind.flashcardReview:
        if (context.mounted) context.push('/flashcards');
      case LearnerSessionKind.continuePath:
        final pathId = session.pathId;
        final module = session.moduleIndex;
        if (pathId != null && context.mounted) {
          context.push('/paths/$pathId?module=${module ?? 0}');
        } else if (context.mounted) {
          context.go('/learn');
        }
      case LearnerSessionKind.encourageBreak:
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Rest helps retention — come back when you are ready.',
              ),
            ),
          );
        }
      case LearnerSessionKind.openStudyPlan:
      case LearnerSessionKind.dailyContent:
        final route = session.navigateRoute;
        if (route != null && context.mounted) openAppRoute(context, route);
      case LearnerSessionKind.generateQuiz:
      case LearnerSessionKind.remedialQuiz:
        // Opens the quiz maker on the learner's own topic (same page as Quick
        // quiz) instead of generating behind the scenes, which failed whenever
        // the suggested topic did not match the current goal.
        final topic = (session.topic ?? session.title).trim();
        if (context.mounted) {
          if (topic.isEmpty) {
            context.push('/quiz/create');
          } else {
            await openQuickQuizForTopic(context, topic: topic);
          }
        }
      case LearnerSessionKind.suggestPath:
        final proposed = session.toProposedAction();
        if (proposed != null && context.mounted) {
          await ProposedActionRunner.run(
            context,
            ref,
            proposed,
            handOffToBackground: true,
          );
        }
    }
  }
}

/// The small "Next session" label with a calendar icon, in a tonal pill.
class _NextSessionChip extends StatelessWidget {
  const _NextSessionChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.secondaryContainer,
        borderRadius: RivoxRadius.fullAll,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: RivoxSpace.md,
          vertical: 6,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.calendar_today_rounded,
              size: 16,
              color: scheme.onSecondaryContainer,
            ),
            const SizedBox(width: RivoxSpace.sm),
            Flexible(
              child: Text(
                label,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: scheme.onSecondaryContainer,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// "Ask Rivox instead" row: a clean text-action row without underline clutter.
class _AskInsteadRow extends StatelessWidget {
  const _AskInsteadRow({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: RivoxRadius.mdAll,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: RivoxSize.minTapTarget),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: RivoxSpace.xs),
          child: Row(
            children: [
              Icon(Icons.info_outline_rounded, size: 20, color: scheme.primary),
              const SizedBox(width: RivoxSpace.md),
              Expanded(
                child: Text(
                  context.l10n.nextSessionAskInstead,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: scheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: scheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The round tonal button beside Start: opens the Path tab, the learning plan
/// the session belongs to.
class _PathButton extends StatelessWidget {
  const _PathButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: Tooltip(
        message: label,
        child: Material(
          color: scheme.secondaryContainer,
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: SizedBox(
              width: 54,
              height: 54,
              child: Icon(
                Icons.arrow_forward_rounded,
                color: scheme.onSecondaryContainer,
                size: 24,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
