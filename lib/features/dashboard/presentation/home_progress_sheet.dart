import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/layout/responsive_layout.dart';
import '../../../core/locale/app_localizations_ext.dart';
import '../../../core/providers/ai_platform_providers.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/rivox_icons.dart';
import '../../../data/local/repositories/stats_repository.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/bottom_native_ad_slot.dart';
import '../../../shared/widgets/stat_tile.dart';
import '../../../shared/widgets/dashboard/achievement_badges.dart';
import '../../../shared/widgets/dashboard/achievement_unlock_listener.dart';
import '../../../shared/widgets/dashboard/concept_mastery_map_view.dart';
import '../../../shared/widgets/dashboard/weekly_xp_chart.dart';
import 'insights_expand_sheet.dart';

Future<void> showHomeProgressSheet(
  BuildContext context, {
  required DashboardStats stats,
  required int statsColumns,
  required String locale,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (context) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.72,
      minChildSize: 0.4,
      maxChildSize: 0.92,
      builder: (context, scrollController) {
        return _HomeProgressSheetBody(
          stats: stats,
          statsColumns: statsColumns,
          locale: locale,
          scrollController: scrollController,
        );
      },
    ),
  );
}

class HomeProgressHubCard extends ConsumerWidget {
  const HomeProgressHubCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final statsAsync = ref.watch(dashboardStatsProvider);
    final layout = responsiveLayoutOf(context);

    return statsAsync.when(
      data: (stats) => AppCard(
        onTap: () => showHomeProgressSheet(
          context,
          stats: stats,
          statsColumns: layout.statsColumns,
          locale: Localizations.localeOf(context).toString(),
        ),
        child: ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Icon(RivoxIcons.progress, size: RivoxIcons.inlineSize),
          title: Text(l10n.dashboardProgressHubTitle),
          subtitle: Text(
            stats.currentStreak == 0
                ? l10n.dashboardProgressHubNoStreak
                : l10n.dashboardProgressHubSubtitle(
                    stats.currentStreak,
                    stats.xp,
                  ),
          ),
          trailing: const Icon(Icons.chevron_right_rounded),
        ),
      ),
      loading: () => const SizedBox(
        height: 72,
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (_, _) => const SizedBox.shrink(),
    );
  }
}

class _HomeProgressSheetBody extends ConsumerWidget {
  const _HomeProgressSheetBody({
    required this.stats,
    required this.statsColumns,
    required this.locale,
    required this.scrollController,
  });

  final DashboardStats stats;
  final int statsColumns;
  final String locale;
  final ScrollController scrollController;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return ListView(
      controller: scrollController,
      padding: const EdgeInsets.fromLTRB(
        AppTheme.pageHorizontal,
        8,
        AppTheme.pageHorizontal,
        32,
      ),
      children: [
        Text(
          l10n.dashboardProgressHubTitle,
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: AppTheme.cardGap),
        WeeklyXpChart(stats: stats),
        const SizedBox(height: AppTheme.cardGap),
        _StatsGrid(stats: stats, columns: statsColumns),
        const SizedBox(height: AppTheme.cardGap),
        ConceptMasterySummaryCard(
          onOpenExplorer: () {
            final nav = Navigator.of(context);
            nav.pop();
            showConceptMasterySheet(nav.context);
          },
          onPractiseTopic: (topic) {
            final router = GoRouter.of(context);
            Navigator.pop(context);
            router.push('/quiz/create?topic=${Uri.encodeComponent(topic.trim())}');
          },
        ),
        const SizedBox(height: AppTheme.cardGap),
        Text(
          l10n.dashboardAchievementsTitle,
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        AchievementUnlockListener(
          stats: stats,
          child: AchievementBadgesSection(stats: stats),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: () {
            Navigator.pop(context);
            ref.invalidate(providerUsageProvider);
            ref.invalidate(totalAiTokensTodayProvider);
            showInsightsExpandSheet(context);
          },
          icon: Icon(RivoxIcons.progress, size: RivoxIcons.inlineSize),
          label: Text(l10n.dashboardMoreInsights),
        ),
        if (stats.recentQuizzes.isNotEmpty) ...[
          const SizedBox(height: AppTheme.cardGap),
          Text(
            l10n.dashboardRecentQuizActivity,
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () {
                Navigator.pop(context);
                context.push('/history-full?segment=quizzes');
              },
              child: Text(l10n.dashboardSeeAllHistory),
            ),
          ),
        ],
        const ScrollableNativeAdSlot(slotId: 'home_progress'),
        const SizedBox(height: 16),
      ],
    );
  }
}

/// Compact stat tiles reused from dashboard (duplicated layout to avoid private types).
class _StatsGrid extends StatelessWidget {
  const _StatsGrid({required this.stats, required this.columns});

  final DashboardStats stats;
  final int columns;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tiles = [
      StatTile(
        label: l10n.statQuizzes,
        value: '${stats.quizzesAttempted}',
        icon: Icons.quiz_rounded,
        color: Theme.of(context).colorScheme.primary,
      ),
      StatTile(
        label: l10n.statAccuracy,
        value: '${stats.accuracy.toStringAsFixed(0)}%',
        icon: Icons.my_location_rounded,
        color: AppTheme.accentGreen,
      ),
      StatTile(
        label: l10n.statStreak,
        value: l10n.statStreakDays(stats.currentStreak),
        icon: Icons.local_fire_department_rounded,
        color: AppTheme.accentOrange,
      ),
      StatTile(
        label: l10n.statTopics,
        value: '${stats.topicsCovered}',
        icon: Icons.category_rounded,
        color: AppTheme.accentPink,
      ),
    ];
    return GridView.count(
      crossAxisCount: columns,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.15,
      children: tiles,
    );
  }
}
