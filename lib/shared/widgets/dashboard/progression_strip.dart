import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/personalization/learning_domain.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/providers/study_minutes_provider.dart';
import '../../../core/services/notification_quick_question.dart';
import '../../../core/services/streak_repair.dart';
import '../../../core/theme/app_theme.dart';

/// One-line streak, freezes, and level at the top of Home: the Duolingo
/// retention loop in a single quiet row (less UI, more UX). The streak flame
/// turns to an "at risk" prompt when nothing has been done today.
class ProgressionStrip extends ConsumerWidget {
  const ProgressionStrip({super.key});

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
            ? AppTheme.coralStart
            : scheme.onSurfaceVariant;

    return Semantics(
      label: 'Streak ${stats.currentStreak} days, level ${level.level}',
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: scheme.surface,
          borderRadius: BorderRadius.circular(AppTheme.dashboardCardRadius),
          border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.6)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
          children: [
            Icon(Icons.local_fire_department_rounded, color: flameColor, size: 22),
            const SizedBox(width: 4),
            Text('${stats.currentStreak}', style: theme.textTheme.titleMedium),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                stats.streakAtRisk
                    ? 'Keep it alive today'
                    : stats.currentStreak == 1
                        ? 'day'
                        : 'days',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: stats.streakAtRisk ? AppTheme.coralStart : scheme.onSurfaceVariant,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (stats.freezesBanked > 0) ...[
              const SizedBox(width: 10),
              Tooltip(
                message: 'Streak freeze: covers one missed day automatically',
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.ac_unit_rounded, size: 16, color: AppTheme.accentBlue),
                    const SizedBox(width: 2),
                    Text('${stats.freezesBanked}', style: theme.textTheme.labelMedium),
                  ],
                ),
              ),
            ],
            const Spacer(),
            Icon(domain.icon, size: 16, color: domain.accent),
            const SizedBox(width: 6),
            Text('Lv ${level.level}', style: theme.textTheme.labelLarge),
            const SizedBox(width: 8),
            SizedBox(
              width: 56,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: level.progress,
                  minHeight: 6,
                  color: domain.accent,
                  backgroundColor: scheme.surfaceContainerHighest,
                ),
              ),
            ),
          ],
        ),
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: _DailyMinutesLine(
                todayMinutes: studyToday.todayMinutes,
                goalMinutes: dailyGoalMinutes,
              ),
            ),
            if (stats.weekPlace > 0)
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text(
                  '${stats.thisWeekXp} pts this week · ${_placeLabel(stats.weekPlace)} of your last 5',
                  style: theme.textTheme.labelMedium?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ),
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

class _DailyMinutesLine extends StatelessWidget {
  const _DailyMinutesLine({required this.todayMinutes, required this.goalMinutes});

  final int todayMinutes;
  final int goalMinutes;

  @override
  Widget build(BuildContext context) {
    if (goalMinutes <= 0) return const SizedBox.shrink();
    final done = todayMinutes >= goalMinutes;
    final text = done
        ? 'Daily goal hit ($goalMinutes min)'
        : '$todayMinutes / $goalMinutes min today';
    final scheme = Theme.of(context).colorScheme;
    final progress = (todayMinutes / goalMinutes).clamp(0.0, 1.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          text,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: done ? AppTheme.accentGreen : scheme.onSurfaceVariant,
              ),
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(3),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 4,
            color: done ? AppTheme.accentGreen : AppTheme.purpleStart,
            backgroundColor: scheme.surfaceContainerHighest,
          ),
        ),
      ],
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
  final wrong = await ref.read(quizRepositoryProvider).getWrongQuestions(limit: 8);
  QuickQuestion? question;
  for (final item in wrong) {
    question = QuickQuestion.fromQuestion(item);
    if (question != null) break;
  }
  question ??= const QuickQuestion(
    text: 'What puts yesterday back on a streak?',
    options: ['Answering one question', 'Opening the app', 'Waiting seven days'],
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
  await QuickQuestionLog.append(question: quiz, option: picked, correct: correct);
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
