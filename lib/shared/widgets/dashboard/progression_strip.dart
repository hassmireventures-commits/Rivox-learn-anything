import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/personalization/learning_domain.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/providers/study_minutes_provider.dart';
import '../../../core/services/notification_quick_question.dart';
import '../../../core/services/streak_repair.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/rivox_tokens.dart';
import '../../../data/local/repositories/stats_repository.dart';
import '../../design_system/future/rivox_future.dart';

/// Learning progress at the top of Home: streak, level and today's study time
/// in three balanced columns, then this week's points. The streak flame turns
/// to an "at risk" prompt when nothing has been done today. All values come
/// from the existing stats, level and study-minute state.
class ProgressionStrip extends ConsumerWidget {
  const ProgressionStrip({super.key, this.onWeeklyTap});

  /// Opens the full progress view from the weekly points pill.
  final void Function(DashboardStats stats)? onWeeklyTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stats = ref.watch(dashboardStatsProvider).asData?.value;
    final personalization = ref.watch(personalizationProvider).asData?.value;
    final studyToday = ref.watch(todayStudyProgressProvider);
    final dailyGoalMinutes =
        ref.watch(learnerProfileProvider).asData?.value.dailyMinutesGoal ?? 15;
    if (stats == null) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final domain = LearningDomains.profileForGoal([
      personalization?.goalContextLabel ?? '',
      ...?personalization?.primaryTopics,
    ]);
    final level = stats.level;
    final flameColor = stats.activeToday
        ? AppTheme.accentOrange
        : stats.currentStreak > 0
        ? scheme.error
        : scheme.onSurfaceVariant;
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final goalDone =
        dailyGoalMinutes > 0 && studyToday.todayMinutes >= dailyGoalMinutes;
    final minutesProgress = dailyGoalMinutes <= 0
        ? 0.0
        : (studyToday.todayMinutes / dailyGoalMinutes).clamp(0.0, 1.0);
    final showWeekly = stats.weekPlace > 0 || stats.thisWeekXp > 0;

    Widget divider() => VerticalDivider(
      width: 1,
      thickness: 1,
      indent: 6,
      endIndent: 6,
      color: scheme.outlineVariant.withValues(alpha: 0.7),
    );

    return Semantics(
      label: 'Streak ${stats.currentStreak} days, level ${level.level}',
      child: GlassSurfaceCard(
        padding: const EdgeInsetsDirectional.fromSTEB(8, 16, 8, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: _Metric(
                      icon: Icons.local_fire_department_rounded,
                      iconColor: flameColor,
                      onTap: onWeeklyTap == null
                          ? null
                          : () => onWeeklyTap!(stats),
                      value:
                          '${stats.currentStreak} ${stats.currentStreak == 1 ? 'day' : 'days'}',
                      caption: stats.streakAtRisk ? 'Keep it alive' : 'Streak',
                      captionColor: stats.streakAtRisk ? scheme.error : null,
                      extra: stats.freezesBanked > 0
                          ? Tooltip(
                              message:
                                  'Streak freeze: covers one missed day automatically',
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.ac_unit_rounded,
                                    size: 14,
                                    color: AppTheme.accentBlue,
                                  ),
                                  const SizedBox(width: 2),
                                  Text(
                                    '${stats.freezesBanked}',
                                    style: theme.textTheme.labelSmall,
                                  ),
                                ],
                              ),
                            )
                          : null,
                    ),
                  ),
                  divider(),
                  Expanded(
                    child: _Metric(
                      icon: Icons.star_rounded,
                      iconColor: domain.accent,
                      onTap: onWeeklyTap == null
                          ? null
                          : () => onWeeklyTap!(stats),
                      value: 'Lv ${level.level}',
                      caption: null,
                      extra: _AnimatedBar(
                        value: level.progress,
                        color: domain.accent,
                        track: scheme.surfaceContainerHighest,
                        animate: !reduceMotion,
                      ),
                    ),
                  ),
                  divider(),
                  Expanded(
                    child: _Metric(
                      icon: goalDone
                          ? Icons.emoji_events_rounded
                          : Icons.timer_rounded,
                      iconColor: goalDone
                          ? AppTheme.accentGreen
                          : scheme.primary,
                      onTap: () => context.push('/settings/study'),
                      value: dailyGoalMinutes > 0
                          ? '${studyToday.todayMinutes} / $dailyGoalMinutes min'
                          : '${studyToday.todayMinutes} min',
                      caption: goalDone ? 'Daily goal hit' : 'Today',
                      captionColor: goalDone ? AppTheme.accentGreen : null,
                      extra: dailyGoalMinutes > 0
                          ? _AnimatedBar(
                              value: minutesProgress,
                              color: goalDone
                                  ? AppTheme.accentGreen
                                  : scheme.primary,
                              track: scheme.surfaceContainerHighest,
                              animate: !reduceMotion,
                            )
                          : null,
                    ),
                  ),
                ],
              ),
            ),
            if (showWeekly) ...[
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: _WeeklyPill(
                  text: stats.weekPlace > 0
                      ? '${stats.thisWeekXp} pts this week · ${_placeLabel(stats.weekPlace)} of your last 5'
                      : '${stats.thisWeekXp} pts this week',
                  onTap: onWeeklyTap == null ? null : () => onWeeklyTap!(stats),
                ),
              ),
            ],
            if (stats.streakRepairAvailable)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  onPressed: () => _restoreYesterday(context, ref),
                  child: const Text('Answer one question to restore yesterday'),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// One of the three progress columns: icon, value, optional caption and extra.
class _Metric extends StatelessWidget {
  const _Metric({
    required this.icon,
    required this.iconColor,
    required this.value,
    required this.caption,
    this.captionColor,
    this.extra,
    this.onTap,
  });

  /// Opens the matching detail screen.
  final VoidCallback? onTap;
  final IconData icon;
  final Color iconColor;
  final String value;
  final String? caption;
  final Color? captionColor;
  final Widget? extra;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: RivoxRadius.lgAll,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 32, color: iconColor),
            const SizedBox(height: 6),
            Text(
              value,
              textAlign: TextAlign.center,
              maxLines: 2,
              style: theme.textTheme.titleMedium?.copyWith(
                color: scheme.onSurface,
                fontWeight: FontWeight.w800,
              ),
            ),
            if (caption != null)
              Text(
                caption!,
                textAlign: TextAlign.center,
                maxLines: 2,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: captionColor ?? scheme.onSurfaceVariant,
                ),
              ),
            if (extra != null) ...[const SizedBox(height: 6), extra!],
          ],
        ),
      ),
    );
  }
}

/// A slim progress bar that animates to its value.
class _AnimatedBar extends StatelessWidget {
  const _AnimatedBar({
    required this.value,
    required this.color,
    required this.track,
    required this.animate,
  });

  final double value;
  final Color color;
  final Color track;
  final bool animate;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 72,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: value.clamp(0.0, 1.0)),
        duration: animate ? const Duration(milliseconds: 700) : Duration.zero,
        curve: Curves.easeOutCubic,
        builder: (context, v, _) => ClipRRect(
          borderRadius: RivoxRadius.smAll,
          child: LinearProgressIndicator(
            value: v,
            minHeight: 6,
            color: color,
            backgroundColor: track,
          ),
        ),
      ),
    );
  }
}

/// This week's points as a soft pill with a target icon and a chevron.
class _WeeklyPill extends StatelessWidget {
  const _WeeklyPill({required this.text, this.onTap});

  final String text;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Semantics(
      button: onTap != null,
      label: text,
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        color: scheme.primary.withValues(alpha: 0.09),
        borderRadius: RivoxRadius.fullAll,
        child: InkWell(
          borderRadius: RivoxRadius.fullAll,
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              child: Row(
                children: [
                  Icon(
                    Icons.track_changes_rounded,
                    size: 24,
                    color: scheme.primary,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      text,
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: scheme.onSurface,
                      ),
                    ),
                  ),
                  if (onTap != null)
                    Icon(
                      Icons.chevron_right_rounded,
                      color: scheme.onSurfaceVariant,
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

String _placeLabel(int place) {
  return switch (place) {
    1 => '1st',
    2 => '2nd',
    3 => '3rd',
    _ => '${place}th',
  };
}

Future<void> _restoreYesterday(BuildContext context, WidgetRef ref) async {
  final wrong = await ref
      .read(quizRepositoryProvider)
      .getWrongQuestions(limit: 8);
  QuickQuestion? question;
  for (final item in wrong) {
    question = QuickQuestion.fromQuestion(item);
    if (question != null) break;
  }
  question ??= const QuickQuestion(
    text: 'What puts yesterday back on a streak?',
    options: [
      'Answering one question',
      'Opening the app',
      'Waiting seven days',
    ],
    correctIndex: 0,
  );
  final quiz = question;
  if (!context.mounted) return;
  final picked = await showDialog<int>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Restore yesterday'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(quiz.text),
          const SizedBox(height: 12),
          for (var i = 0; i < quiz.options.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: OutlinedButton(
                onPressed: () => Navigator.pop(context, i),
                child: Text(quiz.options[i]),
              ),
            ),
        ],
      ),
    ),
  );
  if (picked == null) return;
  final correct = picked == quiz.correctIndex;
  await QuickQuestionLog.append(
    question: quiz,
    option: picked,
    correct: correct,
  );
  await StreakRepairLog.grant(StreakRepair.yesterday(DateTime.now()));
  ref.invalidate(dashboardStatsProvider);
  if (!context.mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(
        correct
            ? 'Yesterday is back on your streak.'
            : 'Yesterday is back. That answer was off.',
      ),
    ),
  );
}
