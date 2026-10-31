import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../services/ai_status_service.dart';
import '../services/daily_quiz_scheduler.dart';
import '../services/home_widget_service.dart';
import '../services/learner_memory_scheduler.dart';
import '../services/notification_service.dart';
import '../utils/calendar_day.dart';
import 'app_providers.dart';
import 'session_director_provider.dart';
import 'study_minutes_provider.dart';

/// Refreshes dashboard/home providers after goal or profile changes.
void invalidateHomeProviders(WidgetRef ref) {
  ref.invalidate(learnerKnowledgeGraphServiceProvider);
  ref.invalidate(personalizationProvider);
  ref.invalidate(nextDecisionProvider);
  ref.invalidate(nextSessionProvider);
  ref.invalidate(sessionDirectorProvider);
  ref.invalidate(aiStudyPulseProvider);
  ref.invalidate(dashboardStatsProvider);
  ref.invalidate(todaysDailyQuizOfferProvider);
  ref.invalidate(todaysDailyQuizProvider);
  ref.read(todayStudyProgressProvider.notifier).refresh();
  ref.read(learningDataEpochProvider.notifier).state++;
  syncStreakReminder(ref);
}

/// After a goal switch or reset, invalidate home state and land on Today with
/// `go` (never `push`) so the shell is not stacked with a blank tab body.
void refocusShellHomeAfterGoalChange(BuildContext context, WidgetRef ref) {
  invalidateHomeProviders(ref);
  if (context.mounted) context.go('/dashboard');
}

String? _lastStreakReminderKey;
int _streakReminderGen = 0;

/// Cancels the evening streak nudge once any quiz is finished today, and
/// schedules it only when the streak is still at risk. A newer call wins
/// over one that started with older stats.
void syncStreakReminder(WidgetRef ref) {
  final gen = ++_streakReminderGen;
  unawaited(() async {
    try {
      final stats = await ref.read(dashboardStatsProvider.future);
      if (gen != _streakReminderGen) return;
      String? weakest;
      try {
        final ui = await ref.read(personalizationProvider.future);
        weakest = ui.weakTopics.isNotEmpty ? ui.weakTopics.first : ui.goalContextLabel;
      } catch (_) {}
      if (gen != _streakReminderGen) return;
      final key = '${calendarDayKey()}|${stats.currentStreak}|${stats.activeToday}|${weakest ?? ''}';
      if (_lastStreakReminderKey == key) return;
      _lastStreakReminderKey = key;
      await HomeWidgetService.updateStreak(stats.currentStreak);
      await NotificationService.instance.scheduleStreakSaver(
        streak: stats.currentStreak,
        activeToday: stats.activeToday,
        focus: weakest,
      );
    } catch (_) {}
  }());
}

/// Remounts ad slots so banner/native widgets request a fresh fill.
void bumpAdRefresh(WidgetRef ref) {
  ref.read(adRefreshEpochProvider.notifier).state++;
}

/// When the local calendar day changes, reload daily quiz state and schedule
/// today's quiz if missing (fixes stale QOTD cached across midnight).
void syncCalendarDayIfNeeded(WidgetRef ref) {
  final today = calendarDayKey();
  if (ref.read(calendarDayKeyProvider) == today) return;
  ref.read(calendarDayKeyProvider.notifier).state = today;
  ref.invalidate(todaysDailyQuizOfferProvider);
  ref.invalidate(todaysDailyQuizProvider);
  unawaited(ref.read(dailyQuizSchedulerProvider).trySchedule());
  unawaited(ref.read(learnerMemorySchedulerProvider).trySchedule());
}
