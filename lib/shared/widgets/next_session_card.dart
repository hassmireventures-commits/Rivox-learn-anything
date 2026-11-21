import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/personalization/learning_domain.dart';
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

/// Primary Home CTA for the agentic “next session” (MoSCoW M1).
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
    final personalization = ref.watch(personalizationProvider).asData?.value;
    final domain = LearningDomains.profileForGoal([
      personalization?.goalContextLabel ?? '',
      ...?personalization?.primaryTopics,
    ]);
    final onSurface = scheme.onSurface;
    final hasBrief = aiBrief != null && aiBrief!.trim().isNotEmpty;

    return GlassSurfaceCard(
      featured: true,
      radius: RivoxFuture.radiusFeature,
      padding: const EdgeInsetsDirectional.fromSTEB(20, 20, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // The goal illustration sits behind the text, faint, so the text can
          // use the full width of the card instead of a narrow column.
          Stack(
            children: [
              PositionedDirectional(
                end: -6,
                top: -8,
                child: Opacity(
                  opacity: 0.14,
                  child: RivoxIllustration(icon: domain.icon, size: 150),
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _NextSessionChip(label: 'Next session'),
                  const SizedBox(height: 12),
                  Text(
                    session.title,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      color: onSurface,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  // The line above Start: the AI's note about what the learner
                  // is studying; the plain planner reason only while that is
                  // loading or unavailable.
                  Text(
                    hasBrief ? aiBrief!.trim() : session.reason,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: onSurface,
                    ),
                  ),
                ],
              ),
            ],
          ),
          if (failed) ...[
            const SizedBox(height: 10),
            Text(
              job.errorMessage!,
              style: theme.textTheme.bodyMedium?.copyWith(color: scheme.error),
            ),
          ],
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 4),
            child: Row(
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
                const SizedBox(width: 12),
                _PathButton(
                  label: context.l10n.homeOpenPath,
                  onTap: () => context.go('/learn'),
                ),
              ],
            ),
          ),
          if (!building && ready == null) ...[
            const SizedBox(height: 4),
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

/// The small "Next session" label with a calendar icon, in a tinted pill.
class _NextSessionChip extends StatelessWidget {
  const _NextSessionChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.primary.withValues(alpha: 0.10),
        borderRadius: RivoxRadius.fullAll,
        border: Border.all(color: scheme.primary.withValues(alpha: 0.16)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.calendar_today_rounded, size: 16, color: scheme.primary),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                label,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: scheme.primary,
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

/// "Ask Rivox instead" row: the existing action, styled as a quiet link.
class _AskInsteadRow extends StatelessWidget {
  const _AskInsteadRow({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: RivoxRadius.lgAll,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Row(
          children: [
            Icon(Icons.info_outline_rounded, size: 22, color: scheme.primary),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                context.l10n.nextSessionAskInstead,
                style: theme.textTheme.titleSmall?.copyWith(
                  color: scheme.primary,
                  decoration: TextDecoration.underline,
                  decorationColor: scheme.primary,
                ),
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: scheme.onSurfaceVariant),
          ],
        ),
      ),
    );
  }
}

/// The round button beside Start: opens the Path tab, the learning plan the
/// session belongs to.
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
          color: scheme.primary.withValues(alpha: 0.12),
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: SizedBox(
              width: 56,
              height: 56,
              child: Icon(
                Icons.arrow_forward_rounded,
                color: scheme.primary,
                size: 26,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
