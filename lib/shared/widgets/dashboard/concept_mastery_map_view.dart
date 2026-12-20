import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/knowledge_graph/concept_mastery_map.dart';
import '../../../core/providers/app_providers.dart';
import '../../design_system/design_system.dart';
import '../primary_button.dart';

/// Opens the local-first B62 Visual Knowledge Graph Mastery Explorer sheet.
Future<void> showConceptMasterySheet(
  BuildContext context, {
  void Function(String topic)? onPractiseTopic,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (sheetContext) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.85,
      minChildSize: 0.5,
      maxChildSize: 0.94,
      builder: (_, scrollController) => _ConceptMasterySheetContainer(
        scrollController: scrollController,
        onPractiseTopic: onPractiseTopic,
      ),
    ),
  );
}

void _defaultPractiseTopic(BuildContext context, String topic) {
  final encoded = Uri.encodeComponent(topic.trim());
  context.push('/quiz/create?topic=$encoded');
}

class _ConceptMasterySheetContainer extends ConsumerWidget {
  const _ConceptMasterySheetContainer({
    required this.scrollController,
    this.onPractiseTopic,
  });

  final ScrollController scrollController;
  final void Function(String topic)? onPractiseTopic;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final snapshotAsync = ref.watch(learnerMemorySnapshotProvider);
    return snapshotAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Padding(
        padding: const EdgeInsets.all(RivoxSpace.xl),
        child: RivoxAlert(
          variant: RivoxAlertVariant.destructive,
          title: 'Could not load mastery map',
          description: '$e',
        ),
      ),
      data: (snapshot) {
        final map = ConceptMasteryMap.fromSnapshot(snapshot);
        return ConceptMasteryExplorerSheet(
          map: map,
          scrollController: scrollController,
          onPractiseTopic: (topic) {
            final router = GoRouter.of(context);
            Navigator.of(context).pop();
            if (onPractiseTopic != null) {
              onPractiseTopic!(topic);
            } else {
              final encoded = Uri.encodeComponent(topic.trim());
              router.push('/quiz/create?topic=$encoded');
            }
          },
          onOpenLibrary: () {
            final router = GoRouter.of(context);
            Navigator.of(context).pop();
            router.push('/library');
          },
          onStartQuiz: () {
            final router = GoRouter.of(context);
            Navigator.of(context).pop();
            router.push('/quiz/create');
          },
        );
      },
    );
  }
}

/// Compact Material 3 card surfacing the learner's local Knowledge Graph
/// mastery tiers and connected Library sources count, with a one-tap
/// "Practise weak topic" CTA and sheet expansion.
class ConceptMasterySummaryCard extends ConsumerWidget {
  const ConceptMasterySummaryCard({
    super.key,
    this.onPractiseTopic,
    this.onOpenExplorer,
  });

  final void Function(String topic)? onPractiseTopic;
  final VoidCallback? onOpenExplorer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final snapshotAsync = ref.watch(learnerMemorySnapshotProvider);
    return snapshotAsync.when(
      loading: () => const AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            RivoxSkeleton(height: 18),
            SizedBox(height: RivoxSpace.sm),
            RivoxSkeleton(height: 14, width: 180),
          ],
        ),
      ),
      error: (_, _) => const SizedBox.shrink(),
      data: (snapshot) {
        final map = ConceptMasteryMap.fromSnapshot(snapshot);
        return ConceptMasterySummaryBody(
          map: map,
          onOpenExplorer:
              onOpenExplorer ?? () => showConceptMasterySheet(context),
          onPractiseTopic: onPractiseTopic ??
              (topic) => _defaultPractiseTopic(context, topic),
        );
      },
    );
  }
}

/// Pure, provider-free summary card body so it can be embedded or widget-tested
/// directly with a synthetic [ConceptMasteryMap].
class ConceptMasterySummaryBody extends StatelessWidget {
  const ConceptMasterySummaryBody({
    super.key,
    required this.map,
    required this.onOpenExplorer,
    required this.onPractiseTopic,
  });

  final ConceptMasteryMap map;
  final VoidCallback onOpenExplorer;
  final void Function(String topic) onPractiseTopic;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final weak = map.topWeakTopic;
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;

    return GlassSurfaceCard(
      featured: true,
      onTap: onOpenExplorer,
      semanticsLabel: 'Open Concept Mastery Map',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          RivoxCardHeader(
            leading: const TonalIcon(Icons.hub_rounded, tone: TonalTone.info),
            title: 'Concept Mastery Map',
            description: map.goalLabel.isNotEmpty
                ? map.goalLabel
                : 'Local knowledge graph',
            trailing: RivoxBadge(
              '${map.librarySourcesCount} ${map.librarySourcesCount == 1 ? 'source' : 'sources'}',
              variant: RivoxBadgeVariant.info,
              icon: Icons.menu_book_rounded,
            ),
          ),
          const SizedBox(height: RivoxSpace.md),
          Wrap(
            spacing: RivoxSpace.sm,
            runSpacing: RivoxSpace.sm,
            children: [
              RivoxBadge(
                'Mastered ${map.mastered.length}',
                variant: RivoxBadgeVariant.success,
                icon: Icons.verified_rounded,
              ),
              RivoxBadge(
                'Developing ${map.developing.length}',
                variant: RivoxBadgeVariant.info,
                icon: Icons.trending_up_rounded,
              ),
              RivoxBadge(
                'Focus ${map.focus.length}',
                variant: RivoxBadgeVariant.warning,
                icon: Icons.priority_high_rounded,
              ),
            ],
          ),
          if (map.totalMappedTopics > 0) ...[
            const SizedBox(height: RivoxSpace.md),
            _MasteryDistributionBar(
              map: map,
              animate: !reduceMotion,
            ),
          ],
          const SizedBox(height: RivoxSpace.md),
          Row(
            children: [
              if (weak != null)
                Expanded(
                  child: RivoxButton(
                    label: 'Practise weak topic',
                    icon: Icons.bolt_rounded,
                    variant: RivoxButtonVariant.tonal,
                    size: RivoxButtonSize.sm,
                    expand: true,
                    onPressed: () => onPractiseTopic(weak.topic),
                  ),
                ),
              if (weak != null) const SizedBox(width: RivoxSpace.sm),
              Expanded(
                child: RivoxButton(
                  label: 'Explore map',
                  icon: Icons.hub_rounded,
                  variant: RivoxButtonVariant.outlined,
                  size: RivoxButtonSize.sm,
                  expand: true,
                  onPressed: onOpenExplorer,
                ),
              ),
            ],
          ),
          if (!map.hasAnyNodes) ...[
            const SizedBox(height: RivoxSpace.sm),
            Text(
              'Complete a quiz to map mastered and weak topics.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Full visual Knowledge Graph explorer inside a modal sheet.
class ConceptMasteryExplorerSheet extends StatelessWidget {
  const ConceptMasteryExplorerSheet({
    super.key,
    required this.map,
    this.scrollController,
    required this.onPractiseTopic,
    this.onOpenLibrary,
    this.onStartQuiz,
  });

  final ConceptMasteryMap map;
  final ScrollController? scrollController;
  final void Function(String topic) onPractiseTopic;
  final VoidCallback? onOpenLibrary;
  final VoidCallback? onStartQuiz;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final status = context.rivoxColors;
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final weak = map.topWeakTopic;
    final masteryPct = (map.masteryRatio * 100).round();

    return ListView(
      controller: scrollController,
      padding: const EdgeInsets.fromLTRB(
        RivoxSpace.lg,
        RivoxSpace.sm,
        RivoxSpace.lg,
        RivoxSpace.xxl,
      ),
      children: [
        RivoxCardHeader(
          leading: const TonalIcon(Icons.hub_rounded, tone: TonalTone.info),
          title: 'Concept Mastery Map',
          description: map.goalLabel.isNotEmpty
              ? '${map.goalLabel} - Local snapshot'
              : 'Local topic mastery and weak spots',
        ),
        const SizedBox(height: RivoxSpace.md),
        Wrap(
          spacing: RivoxSpace.sm,
          runSpacing: RivoxSpace.sm,
          children: [
            RivoxBadge(
              '${map.librarySourcesCount} library ${map.librarySourcesCount == 1 ? 'source' : 'sources'}',
              variant: RivoxBadgeVariant.info,
              icon: Icons.menu_book_rounded,
            ),
            RivoxBadge(
              '${map.totalMappedTopics} ${map.totalMappedTopics == 1 ? 'concept' : 'concepts'} mapped',
              variant: RivoxBadgeVariant.primary,
              icon: Icons.scatter_plot_rounded,
            ),
            if (map.currentStreak > 0)
              RivoxBadge(
                '${map.currentStreak}d streak',
                variant: RivoxBadgeVariant.success,
                icon: Icons.local_fire_department_rounded,
              ),
          ],
        ),
        const SizedBox(height: RivoxSpace.lg),
        if (!map.hasAnyNodes)
          RivoxEmptyState(
            icon: Icons.hub_rounded,
            title: 'Your concept map is ready to grow',
            description:
                'Complete a quiz to see mastered, developing, and weak topics mapped locally on your device.',
            action: onStartQuiz == null
                ? null
                : RivoxButton(
                    label: 'Start a quiz',
                    icon: Icons.bolt_rounded,
                    onPressed: onStartQuiz,
                  ),
          )
        else ...[
          // Central Knowledge Graph hub card
          GlassSurfaceCard(
            featured: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            map.totalMappedTopics == 0
                                ? 'Ready to map'
                                : '$masteryPct% mastered',
                            style: theme.textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: RivoxSpace.xs),
                          Text(
                            '${map.mastered.length} mastered, ${map.developing.length} developing, ${map.focus.length} focus needed',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const RivoxIllustration(icon: Icons.hub_rounded),
                  ],
                ),
                if (map.totalMappedTopics > 0) ...[
                  const SizedBox(height: RivoxSpace.md),
                  _MasteryDistributionBar(map: map, animate: !reduceMotion),
                ],
              ],
            ),
          ),
          const SizedBox(height: RivoxSpace.md),
          // Visual connector spine from central hub to the 3 mastery clusters
          _GraphBranchSection(
            title: 'Focus needed',
            subtitle: 'Below 50% accuracy or frequently missed',
            icon: Icons.priority_high_rounded,
            accentColor: status.warning,
            containerColor: status.warningContainer,
            onContainerColor: status.onWarningContainer,
            nodes: map.focus,
            emptyHint: 'No weak topics flagged right now.',
            onPractiseTopic: onPractiseTopic,
            actionLabel: 'Practise weak topic',
          ),
          const SizedBox(height: RivoxSpace.md),
          _GraphBranchSection(
            title: 'Developing (50% to 79%)',
            subtitle: 'Getting stronger with targeted practice',
            icon: Icons.trending_up_rounded,
            accentColor: status.info,
            containerColor: status.infoContainer,
            onContainerColor: status.onInfoContainer,
            nodes: map.developing,
            emptyHint: 'No topics in the developing band yet.',
            onPractiseTopic: onPractiseTopic,
            actionLabel: 'Practise topic',
          ),
          const SizedBox(height: RivoxSpace.md),
          _GraphBranchSection(
            title: 'Mastered (80%+)',
            subtitle: 'Strong accuracy across completed quizzes',
            icon: Icons.verified_rounded,
            accentColor: status.success,
            containerColor: status.successContainer,
            onContainerColor: status.onSuccessContainer,
            nodes: map.mastered,
            emptyHint: 'Reach 80% accuracy in a quiz to unlock mastered nodes.',
            onPractiseTopic: onPractiseTopic,
            actionLabel: 'Review',
          ),
          if (map.untested.isNotEmpty) ...[
            const SizedBox(height: RivoxSpace.md),
            _GraphBranchSection(
              title: 'Goal topics not quizzed yet',
              subtitle: 'Tap any node to start your first check-in',
              icon: Icons.explore_rounded,
              accentColor: scheme.primary,
              containerColor: scheme.primaryContainer,
              onContainerColor: scheme.onPrimaryContainer,
              nodes: map.untested,
              emptyHint: '',
              onPractiseTopic: onPractiseTopic,
              actionLabel: 'Start quiz',
            ),
          ],
          if (map.librarySources.isNotEmpty) ...[
            const SizedBox(height: RivoxSpace.md),
            AppCard(
              onTap: onOpenLibrary,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  RivoxCardHeader(
                    leading: const TonalIcon(
                      Icons.menu_book_rounded,
                      tone: TonalTone.secondary,
                    ),
                    title:
                        'Connected Library (${map.librarySourcesCount} ${map.librarySourcesCount == 1 ? 'source' : 'sources'})',
                    description: 'Local study materials linked to your graph',
                    trailing: onOpenLibrary != null
                        ? const Icon(Icons.chevron_right_rounded)
                        : null,
                  ),
                  const SizedBox(height: RivoxSpace.sm),
                  Wrap(
                    spacing: RivoxSpace.sm,
                    runSpacing: RivoxSpace.sm,
                    children: map.librarySources.take(6).map((source) {
                      return RivoxBadge(
                        source.title,
                        variant: RivoxBadgeVariant.outline,
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ],
          if (weak != null) ...[
            const SizedBox(height: RivoxSpace.lg),
            PrimaryButton(
              label: 'Practise weak topic: ${weak.topic}',
              icon: Icons.bolt_rounded,
              onPressed: () => onPractiseTopic(weak.topic),
            ),
          ],
        ],
      ],
    );
  }
}

class _MasteryDistributionBar extends StatelessWidget {
  const _MasteryDistributionBar({
    required this.map,
    required this.animate,
  });

  final ConceptMasteryMap map;
  final bool animate;

  @override
  Widget build(BuildContext context) {
    final total = map.totalMappedTopics;
    if (total == 0) return const SizedBox.shrink();
    final status = context.rivoxColors;
    final scheme = Theme.of(context).colorScheme;

    return ClipRRect(
      borderRadius: RivoxRadius.fullAll,
      child: SizedBox(
        height: 10,
        child: ColoredBox(
          color: scheme.surfaceContainerHighest,
          child: Row(
            children: [
              if (map.mastered.isNotEmpty)
                Flexible(
                  flex: map.mastered.length,
                  child: AnimatedContainer(
                    duration: animate
                        ? const Duration(milliseconds: 500)
                        : Duration.zero,
                    color: status.success,
                  ),
                ),
              if (map.developing.isNotEmpty)
                Flexible(
                  flex: map.developing.length,
                  child: AnimatedContainer(
                    duration: animate
                        ? const Duration(milliseconds: 500)
                        : Duration.zero,
                    color: status.info,
                  ),
                ),
              if (map.focus.isNotEmpty)
                Flexible(
                  flex: map.focus.length,
                  child: AnimatedContainer(
                    duration: animate
                        ? const Duration(milliseconds: 500)
                        : Duration.zero,
                    color: status.warning,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GraphBranchSection extends StatelessWidget {
  const _GraphBranchSection({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accentColor,
    required this.containerColor,
    required this.onContainerColor,
    required this.nodes,
    required this.emptyHint,
    required this.onPractiseTopic,
    required this.actionLabel,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color accentColor;
  final Color containerColor;
  final Color onContainerColor;
  final List<ConceptMasteryNode> nodes;
  final String emptyHint;
  final void Function(String topic) onPractiseTopic;
  final String actionLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: RivoxSize.controlSm,
                height: RivoxSize.controlSm,
                decoration: BoxDecoration(
                  color: containerColor,
                  borderRadius: RivoxRadius.smAll,
                ),
                child: Icon(icon, size: RivoxSize.iconSm, color: onContainerColor),
              ),
              const SizedBox(width: RivoxSpace.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$title (${nodes.length})',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: RivoxSpace.md),
          if (nodes.isEmpty)
            Text(
              emptyHint,
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            )
          else
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: nodes.map((node) {
                final scoreText = node.accuracy != null
                    ? '${node.accuracy}%'
                    : (node.isFrequentlyMissed ? 'Missed' : 'New');
                final showWeakCta = node.tier == MasteryTier.focus ||
                    node.tier == MasteryTier.developing;
                return Padding(
                  padding: const EdgeInsets.only(bottom: RivoxSpace.sm),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: RivoxSpace.md,
                      vertical: RivoxSpace.sm,
                    ),
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerHigh,
                      borderRadius: RivoxRadius.mdAll,
                      border: Border.all(
                        color: scheme.outlineVariant.withValues(alpha: 0.7),
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            color: accentColor,
                            borderRadius: RivoxRadius.fullAll,
                          ),
                        ),
                        const SizedBox(width: RivoxSpace.sm),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                node.topic,
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                node.isFrequentlyMissed && node.accuracy != null
                                    ? '${node.accuracy}% accuracy, frequently missed'
                                    : (node.accuracy != null
                                        ? '${node.accuracy}% accuracy'
                                        : (node.isFrequentlyMissed
                                            ? 'Frequently missed'
                                            : 'Not quizzed yet')),
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: RivoxSpace.sm),
                        if (showWeakCta)
                          RivoxButton(
                            label: actionLabel,
                            icon: Icons.bolt_rounded,
                            variant: RivoxButtonVariant.tonal,
                            size: RivoxButtonSize.sm,
                            onPressed: () => onPractiseTopic(node.topic),
                          )
                        else
                          InkWell(
                            borderRadius: RivoxRadius.fullAll,
                            onTap: () => onPractiseTopic(node.topic),
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(
                                minHeight: RivoxSize.minTapTarget,
                              ),
                              child: Center(
                                child: RivoxBadge(
                                  scoreText,
                                  variant: node.tier == MasteryTier.mastered
                                      ? RivoxBadgeVariant.success
                                      : RivoxBadgeVariant.secondary,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
        ],
      ),
    );
  }
}
