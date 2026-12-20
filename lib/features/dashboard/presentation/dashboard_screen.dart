import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/layout/responsive_layout.dart';
import '../../../core/locale/app_localizations_ext.dart';
import '../../../core/locale/l10n_helpers.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/providers/home_refresh.dart';
import '../../../core/providers/study_minutes_provider.dart';
import '../../../core/providers/unread_notifications_provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../features/reminders/presentation/reminder_setup_sheet.dart';
import '../../../core/services/notification_service.dart';
import '../../../core/services/daily_content_scheduler.dart';
import '../../../core/services/daily_content_service.dart';
import '../../../core/services/daily_quiz_scheduler.dart';
import '../../../core/services/generation_job_service.dart';
import '../../../core/personalization/dashboard_section_planner.dart';
import '../../../core/personalization/ui_personalization_controller.dart';
import '../../../shared/design_system/design_system.dart';
import '../../../shared/widgets/ai_status_badge.dart';
import '../../../shared/widgets/bottom_native_ad_slot.dart';
import '../../../core/constants/product_experience_flags.dart';
import '../../../core/providers/session_director_provider.dart';
import '../../../shared/widgets/dashboard/home_banner_slot.dart';
import '../../../core/services/ai_status_service.dart';
import '../../../shared/widgets/metric_honesty_banner.dart';
import '../../../shared/widgets/dashboard/progression_strip.dart';
import '../../../shared/widgets/dashboard/dashboard_section_header.dart';
import '../../../shared/widgets/generation_limit_reminder.dart';
import '../../../shared/widgets/next_session_card.dart';
import 'home_ask_shortcuts.dart';
import 'home_progress_sheet.dart';

/// Shown once on Home, only once onboarding has actually finished and the
/// learner has genuinely reached this screen, never during onboarding
/// itself. Tracked via the existing GuidanceController.dismissedHintIds
/// mechanism, dismissed the moment they either close it or tap through.
const _chatIntroHintId = 'chat_intro';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      GenerationLimitReminder.schedule(context, ref);
      syncStreakReminder(ref);
    });
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(dashboardStatsProvider, (_, _) => syncStreakReminder(ref));
    final l10n = context.l10n;
    final profileAsync = ref.watch(profileProvider);
    final personalization = ref.watch(personalizationProvider);
    final sessionDirectorAsync = ref.watch(sessionDirectorProvider);
    final unread =
        ref.watch(unreadNotificationCountProvider).asData?.value ?? 0;
    // Sensible default used while personalization is loading or on error so the
    // dashboard is never replaced by a full-screen spinner.
    final ui =
        personalization.asData?.value ??
        UiPersonalizationState(
          density: ContentDensity.comfortable,
          navOrder: const [],
          recommendations: const [],
          weakTopics: const [],
          degradeCharts: false,
          goalMode: 'learning',
          goalContextLabel: '',
          syllabusCoveragePercent: 0,
          careerReadinessPercent: 0,
          focusTitles: const [],
        );

    return SizedBox.expand(
      child: Column(
        children: [
          // Locked: the header stays put while the page scrolls under it.
          RivoxGradientHeader(
            hero: true,
            title: profileAsync.when(
              data: (profile) => l10n.dashboardGreeting(
                L10nHelpers.greeting(l10n),
                profile?.name ?? l10n.dashboardLearnerFallback,
              ),
              loading: () => l10n.appName,
              error: (_, _) => l10n.appName,
            ),
            subtitle: ui.goalContextLabel.isNotEmpty
                ? ui.goalContextLabel
                : null,
            actions: [
              _StatusPill(onOpen: () => context.push('/settings/ai')),
              HeaderCircleButton(
                icon: Icons.notifications_rounded,
                label: l10n.homeNotifications,
                badgeCount: unread,
                onPressed: () async {
                  await context.push('/history-full?segment=notifications');
                  ref.invalidate(unreadNotificationCountProvider);
                },
              ),
            ],
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async {
                syncCalendarDayIfNeeded(ref);
                bumpAdRefresh(ref);
                ref.read(todayStudyProgressProvider.notifier).refresh();
                await ref
                    .read(recommendationEngineProvider)
                    .refreshRecommendations();
                ref.invalidate(dashboardStatsProvider);
                ref.invalidate(learnerMemorySnapshotProvider);
                ref.invalidate(personalizationProvider);
                ref.invalidate(nextDecisionProvider);
                ref.invalidate(nextSessionProvider);
                ref.invalidate(sessionDirectorProvider);
                ref.invalidate(providerUsageProvider);
                ref.invalidate(activeRateLimitProvider);
                ref.invalidate(aiStudyPulseProvider);
                ref.invalidate(unreadNotificationCountProvider);
                await ref.read(dailyQuizSchedulerProvider).trySchedule();
                await ref.read(anonAnalyticsSyncProvider).syncIfOptedIn();
              },
              color: Theme.of(context).colorScheme.primary,
              child: Builder(
                builder: (context) {
                  return CustomScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    slivers: [
                      SliverPadding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppTheme.pageHorizontal,
                        ),
                        sliver: Builder(
                          builder: (context) {
                            final children = <Widget>[
                              sessionDirectorAsync.when(
                                data: (view) => NextSessionCard(
                                  session: view.session,
                                  aiBrief: view.aiBrief,
                                  aiBriefOffline: view.aiBriefOffline,
                                ),
                                loading: () => const SizedBox(height: 120),
                                error: (_, _) => const SizedBox.shrink(),
                              ),
                              const SizedBox(height: AppTheme.cardGap),
                              HomeBannerSlot(chatIntroHintId: _chatIntroHintId),
                              const SizedBox(height: AppTheme.cardGap),
                              ProgressionStrip(
                                onWeeklyTap: (stats) => showHomeProgressSheet(
                                  context,
                                  stats: stats,
                                  statsColumns: responsiveLayoutOf(
                                    context,
                                  ).statsColumns,
                                  locale: Localizations.localeOf(
                                    context,
                                  ).toString(),
                                ),
                              ),
                              ..._dashboardSections(ui: ui, l10n: l10n),
                              const ScrollableNativeAdSlot(slotId: 'home'),
                              const SizedBox(height: 24),
                            ];
                            return SliverList(
                              delegate: SliverChildListDelegate(children),
                            );
                          },
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

List<Widget> _dashboardSections({
  required UiPersonalizationState ui,
  required dynamic l10n,
}) {
  final gap = const SizedBox(height: AppTheme.cardGap);
  final widgets = <Widget>[];

  for (final slot in DashboardSectionPlanner.slotsFor(ui.goalMode)) {
    switch (slot) {
      case DashboardSlot.urgency:
        if (ui.examDaysRemaining != null && ui.examDaysRemaining! <= 14) {
          widgets.add(gap);
          widgets.add(_ExamUrgencyBanner(daysRemaining: ui.examDaysRemaining!));
        }
      case DashboardSlot.primaryGoalCard:
        if (ui.goalMode == 'exam_prep') {
          widgets.add(gap);
          widgets.add(_ExamCountdownBanner(ui: ui));
        } else if (ui.goalMode == 'career') {
          widgets.add(gap);
          widgets.add(_CareerReadinessCard(ui: ui));
        }
      case DashboardSlot.quizOfDay:
        widgets.add(gap);
        widgets.add(
          Builder(
            builder: (context) => DashboardSectionHeader(
              title: l10n.dashboardQuizOfTheDay,
              actionLabel: l10n.homeViewAll,
              onAction: () => context.push('/history-full?segment=quizzes'),
            ),
          ),
        );
        widgets.add(const SizedBox(height: AppTheme.cardGap));
        widgets.add(const _QuizOfTheDayHomeCard());
        widgets.add(gap);
        widgets.add(const _DailyLearningPackCard());
      case DashboardSlot.stats:
        widgets.add(gap);
        widgets.add(const HomeProgressHubCard());
        widgets.add(gap);
        widgets.add(const ReminderSummaryButton());
      case DashboardSlot.actions:
        widgets.add(gap);
        widgets.add(const HomeAskShortcuts());
    }
  }

  return widgets;
}

/// Compact Quiz of the day row for minimal Today (matches notification → play flow).
class _QuizOfTheDayHomeCard extends ConsumerStatefulWidget {
  const _QuizOfTheDayHomeCard();

  @override
  ConsumerState<_QuizOfTheDayHomeCard> createState() =>
      _QuizOfTheDayHomeCardState();
}

class _QuizOfTheDayHomeCardState extends ConsumerState<_QuizOfTheDayHomeCard> {
  bool _bootstrapped = false;

  Future<void> _ensureScheduled() async {
    if (_bootstrapped) return;
    _bootstrapped = true;
    await ref.read(dailyQuizSchedulerProvider).trySchedule();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    ref.listen(calendarDayKeyProvider, (prev, next) {
      if (prev != null && prev != next) _bootstrapped = false;
    });
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => unawaited(_ensureScheduled()),
    );
    final generating = ref.watch(dailyQuizGeneratingProvider);

    return ref
        .watch(todaysDailyQuizOfferProvider)
        .when(
          data: (offer) {
            final session = offer.session;
            if (session != null && session.completedAt != null) {
              final accuracy = (session.accuracy ?? 0).round();
              return LearningPickCard(
                onTap: () => context.push('/quiz/results/${session.uuid}'),
                icon: Icons.fact_check_rounded,
                badge: Icons.check_rounded,
                title: l10n.dashboardQuizOfTheDayCompleted,
                subtitle: '$accuracy% · ${session.topic}',
                trailingIcon: Icons.chevron_right_rounded,
              );
            }
            if (session != null) {
              return LearningPickCard(
                onTap: () => context.push('/quiz/play/${session.uuid}'),
                icon: Icons.quiz_rounded,
                badge: Icons.question_mark_rounded,
                title: session.topic,
                subtitle: l10n.dashboardQuizOfTheDayStart,
                trailingIcon: Icons.play_arrow_rounded,
              );
            }
            return LearningPickCard(
              onTap: generating
                  ? null
                  : () async {
                      await ref
                          .read(dailyQuizSchedulerProvider)
                          .trySchedule(force: true, countBuiltinQuota: true);
                    },
              busy: generating,
              icon: Icons.today_rounded,
              title: l10n.dashboardQuizOfTheDay,
              subtitle: generating
                  ? l10n.dashboardQuizOfTheDayGenerating
                  : l10n.dashboardQuizOfTheDayGenerate,
            );
          },
          loading: () => LearningPickCard(
            busy: true,
            icon: Icons.today_rounded,
            title: l10n.dashboardQuizOfTheDay,
            subtitle: l10n.dashboardQuizOfTheDayWaiting,
          ),
          error: (_, _) => const SizedBox.shrink(),
        );
  }
}

// ── Exam urgency sticky banner (≤7 days) ─────────────────────────────────────

class _ExamUrgencyBanner extends StatelessWidget {
  const _ExamUrgencyBanner({required this.daysRemaining});
  final int daysRemaining;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return RivoxAlert(
      variant: RivoxAlertVariant.warning,
      title: l10n.dashboardUrgencyExam(daysRemaining),
    );
  }
}

// ── Daily learning pack ───────────────────────────────────────────────────────

class _DailyLearningPackCard extends ConsumerStatefulWidget {
  const _DailyLearningPackCard();

  @override
  ConsumerState<_DailyLearningPackCard> createState() =>
      _DailyLearningPackCardState();
}

class _DailyLearningPackCardState
    extends ConsumerState<_DailyLearningPackCard> {
  DailyContentPack? _pack;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    var pack = await ref.read(dailyContentServiceProvider).findTodaysPack();
    if (pack == null) {
      unawaited(
        ref.read(dailyContentSchedulerProvider).trySchedule(force: true),
      );
    }
    if (!mounted) return;
    setState(() {
      _pack = pack;
      _loading = false;
    });
    unawaited(NotificationService.instance.askPermissionOnce(context));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    ref.listen<int>(learningDataEpochProvider, (prev, next) {
      if (prev != next) _load();
    });
    ref.listen<GenerationJobService>(generationJobServiceProvider, (
      prev,
      next,
    ) {
      if (next.kind != GenerationJobKind.dailyContent) return;
      if (next.successRoute != null &&
          (prev?.successRoute == null ||
              prev?.successRoute != next.successRoute)) {
        _load();
      }
    });
    final subtitle = _loading
        ? l10n.dailyContentGenerating
        : (_pack?.isComplete == true
              ? l10n.dailyContentCardSubtitle
              : l10n.dailyContentCardSubtitle);
    return LearningPickCard(
      onTap: () => context.push('/daily-content'),
      busy: _loading,
      icon: Icons.auto_stories_rounded,
      badge: Icons.question_mark_rounded,
      title: l10n.dailyContentDetailTitle,
      subtitle: subtitle,
    );
  }
}

// ── Exam countdown card ───────────────────────────────────────────────────────

class _ExamCountdownBanner extends ConsumerWidget {
  const _ExamCountdownBanner({required this.ui});
  final UiPersonalizationState ui;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final days = ui.examDaysRemaining;
    final covered = ui.syllabusCoveragePercent;

    return AppCard(
      color: const Color(0xFFE8710A).withValues(alpha: 0.08),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const MetricHonestyBanner(),
          const SizedBox(height: 12),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFFE8710A).withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.emoji_events_rounded,
                  color: Color(0xFFE8710A),
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      days != null
                          ? l10n.dashboardExamDaysLeft(days)
                          : l10n.goalModeExamPrep,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFFE8710A),
                      ),
                    ),
                    if (ui.goalContextLabel.isNotEmpty)
                      Text(
                        ui.goalContextLabel,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          if (ProductExperienceFlags.showHeuristicGoalPercentages) ...[
            const SizedBox(height: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.dashboardExamSyllabusCoverage(covered),
                  style: theme.textTheme.labelMedium,
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: covered / 100,
                    minHeight: 8,
                    backgroundColor: const Color(
                      0xFFE8710A,
                    ).withValues(alpha: 0.15),
                    color: const Color(0xFFE8710A),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => context.push('/exam/plan'),
                  icon: const Icon(Icons.calendar_month_outlined, size: 18),
                  label: Text(l10n.examPlanOpen),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFFE8710A),
                    side: const BorderSide(color: Color(0xFFE8710A)),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => context.push('/exam/mock/create'),
                  icon: const Icon(Icons.timer_outlined, size: 18),
                  label: Text(l10n.examStartMock),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFFE8710A),
                    side: const BorderSide(color: Color(0xFFE8710A)),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ── Career readiness card ─────────────────────────────────────────────────────

class _CareerReadinessCard extends ConsumerWidget {
  const _CareerReadinessCard({required this.ui});
  final UiPersonalizationState ui;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final readinessPct = ui.careerReadinessPercent;

    return AppCard(
      color: AppTheme.careerCardTint,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppTheme.careerCardIconBg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.work_rounded,
                  color: AppTheme.accentGreen,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.dashboardCareerReadiness,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppTheme.accentGreen,
                      ),
                    ),
                    if (ui.goalContextLabel.isNotEmpty)
                      Text(
                        l10n.dashboardCareerRole(ui.goalContextLabel),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    if (ui.roleSeniorityLabel != null) ...[
                      const SizedBox(height: 4),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Chip(
                          visualDensity: VisualDensity.compact,
                          label: Text(ui.roleSeniorityLabel!),
                          backgroundColor: AppTheme.careerCardIconBg,
                          labelStyle: theme.textTheme.labelSmall?.copyWith(
                            color: AppTheme.accentGreen,
                            fontWeight: FontWeight.w600,
                          ),
                          padding: EdgeInsets.zero,
                          materialTapTargetSize:
                              MaterialTapTargetSize.shrinkWrap,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (ProductExperienceFlags.showHeuristicGoalPercentages)
                Text(
                  '$readinessPct%',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: AppTheme.accentGreen,
                  ),
                ),
            ],
          ),
          if (ProductExperienceFlags.showHeuristicGoalPercentages) ...[
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: readinessPct / 100,
                minHeight: 8,
                backgroundColor: AppTheme.careerCardIconBg,
                color: AppTheme.accentGreen,
              ),
            ),
          ],
          if (ui.focusTitles.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              ui.focusTitles.take(2).join(' · '),
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => context.push('/career/voice-interview'),
                  icon: const Icon(Icons.mic_rounded, size: 18),
                  label: Text(l10n.interviewVoiceStart),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppTheme.accentGreen,
                    side: const BorderSide(color: AppTheme.accentGreen),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => context.push('/career/matrix'),
                  icon: const Icon(Icons.grid_view_rounded, size: 18),
                  label: Text(l10n.careerOpenMatrix),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppTheme.accentGreen,
                    side: const BorderSide(color: AppTheme.accentGreen),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => context.push('/career/resume'),
              icon: const Icon(Icons.description_rounded, size: 18),
              label: const Text('Check my resume'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppTheme.accentGreen,
                side: const BorderSide(color: AppTheme.accentGreen),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The AI status pill rendered on the editorial Home header.
class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.onOpen});

  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 8),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: scheme.surfaceContainerHigh,
          borderRadius: RivoxRadius.fullAll,
          border: Border.all(color: scheme.outlineVariant),
        ),
        child: AiStatusBadge(onColoredBar: false, onOpen: onOpen),
      ),
    );
  }
}
