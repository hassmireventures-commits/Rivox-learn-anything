import 'package:isar_community/isar.dart';

import '../../../core/services/notification_quick_question.dart';
import '../../../core/services/progression.dart';
import '../../../core/services/streak_repair.dart';
import '../isar_service.dart';
import '../models/daily_stat.dart';
import '../models/quiz_session.dart';

class DashboardStats {
  const DashboardStats({
    required this.quizzesAttempted,
    required this.accuracy,
    required this.averageScore,
    required this.topicsCovered,
    required this.totalQuestionsSolved,
    required this.currentStreak,
    required this.longestStreak,
    required this.weeklyActivity,
    required this.activityTrend,
    required this.difficultyDistribution,
    required this.topicBreakdown,
    required this.recentQuizzes,
    this.freezesBanked = 0,
    this.activeToday = false,
    this.xp = 0,
    this.streakRepairAvailable = false,
    this.thisWeekXp = 0,
    this.weekPlace = 0,
    this.previousWeekXp = const [],
  });

  final int quizzesAttempted;
  final double accuracy;
  final double averageScore;
  final int topicsCovered;
  final int totalQuestionsSolved;
  final int currentStreak;
  final int longestStreak;
  final List<WeeklyPoint> weeklyActivity;
  final List<WeeklyPoint> activityTrend;
  final Map<String, int> difficultyDistribution;
  final Map<String, int> topicBreakdown;
  final List<QuizSession> recentQuizzes;

  /// Streak freezes banked (one per 7-day run, max 2), see [Progression].
  final int freezesBanked;

  /// Any learning activity today (quiz or quick question).
  final bool activeToday;

  /// Total XP from quizzes and quick questions.
  final int xp;

  /// Yesterday can be restored by one question, and this month's repair is unused.
  final bool streakRepairAvailable;

  /// XP earned since Monday. Zero when there is no recent week to compare.
  final int thisWeekXp;

  /// 1 to 5 among this week and the previous four. Zero hides the line.
  final int weekPlace;

  /// XP for the four weeks before this one (index 0 = most recent past week).
  final List<int> previousWeekXp;

  bool get streakAtRisk => currentStreak > 0 && !activeToday;
  LevelState get level => Progression.level(xp);
}

class WeeklyPoint {
  const WeeklyPoint(this.label, this.count, {this.date});

  final String label;
  final int count;

  /// Calendar day for localized chart labels (Mon, Tue, …).
  final DateTime? date;
}

class StatsRepository {
  StatsRepository(this._isarService);

  final IsarService _isarService;
  Isar get _db => _isarService.db;

  Future<void> recordCompletion(QuizSession session) async {
    final now = session.completedAt ?? DateTime.now();
    final dateKey = _dateKey(now);
    var stat = await _db.dailyStats.filter().dateKeyEqualTo(dateKey).findFirst();
    stat ??= DailyStat()
      ..dateKey = dateKey
      ..date = DateTime(now.year, now.month, now.day)
      ..quizzesCount = 0
      ..questionsSolved = 0
      ..correctCount = 0
      ..accuracySum = 0
      ..totalTimeSeconds = 0;

    stat
      ..quizzesCount += 1
      ..questionsSolved += session.questionCount
      ..correctCount += session.correctCount ?? 0
      ..accuracySum += session.accuracy ?? 0
      ..totalTimeSeconds += session.timeTakenSeconds ?? 0;

    await _db.writeTxn(() async {
      await _db.dailyStats.put(stat!);
    });
  }

  Future<DashboardStats> getDashboardStats() async {
    final completed = await _db.quizSessions
        .filter()
        .completedAtIsNotNull()
        .sortByCompletedAtDesc()
        .findAll();

    // Quick questions answered from a notification count as a study day and
    // earn XP, same as a quiz (see Progression).
    final quickLog = await QuickQuestionLog.read();
    final quickDays = quickLog
        .map((e) => DateTime.tryParse(e['at']?.toString() ?? ''))
        .whereType<DateTime>();
    final activity = <DateTime>[
      ...completed.map((q) => q.completedAt!),
      ...quickDays,
    ];
    final repair = await StreakRepairLog.read();
    final streak = Progression.streak([
      ...activity,
      if (repair != null) repair.day,
    ]);
    final streakRepairAvailable = StreakRepair.eligible(
      activity: activity,
      today: DateTime.now(),
      lastUsed: repair?.usedAt,
    );
    final league = SelfLeague.fromDatedXp([
      for (final quiz in completed)
        if (quiz.completedAt != null)
          (
            at: quiz.completedAt!,
            xp: Progression.xp(
              quizzesCompleted: 1,
              correctAnswers: quiz.correctCount ?? 0,
              quickAnswers: 0,
              quickCorrect: 0,
            ),
          ),
      for (final entry in quickLog)
        if (DateTime.tryParse(entry['at']?.toString() ?? '') != null)
          (
            at: DateTime.parse(entry['at'].toString()),
            xp: Progression.xp(
              quizzesCompleted: 0,
              correctAnswers: 0,
              quickAnswers: 1,
              quickCorrect: entry['correct'] == true ? 1 : 0,
            ),
          ),
    ]);
    final xp = Progression.xp(
      quizzesCompleted: completed.length,
      correctAnswers: completed.fold<int>(0, (s, q) => s + (q.correctCount ?? 0)),
      quickAnswers: quickLog.length,
      quickCorrect: quickLog.where((e) => e['correct'] == true).length,
    );

    if (completed.isEmpty) {
      return DashboardStats(
        freezesBanked: streak.freezesBanked,
        activeToday: streak.activeToday,
        xp: xp,
        quizzesAttempted: 0,
        accuracy: 0,
        averageScore: 0,
        topicsCovered: 0,
        totalQuestionsSolved: 0,
        currentStreak: streak.current,
        longestStreak: streak.longest,
        weeklyActivity: _emptyWeek(),
        activityTrend: _emptyTrend(),
        difficultyDistribution: const {},
        topicBreakdown: const {},
        recentQuizzes: const [],
        streakRepairAvailable: streakRepairAvailable,
        thisWeekXp: league.visible ? league.thisWeek : 0,
        weekPlace: league.visible ? league.place : 0,
        previousWeekXp: league.visible ? league.previous : const [],
      );
    }

    final quizzesAttempted = completed.length;
    final totalQuestions = completed.fold<int>(0, (s, q) => s + q.questionCount);
    final totalCorrect = completed.fold<int>(0, (s, q) => s + (q.correctCount ?? 0));
    final accuracy = totalQuestions == 0 ? 0.0 : (totalCorrect / totalQuestions) * 100;
    final averageScore =
        completed.fold<double>(0, (s, q) => s + (q.accuracy ?? 0)) / quizzesAttempted;
    final topics = completed.map((q) => q.topic.toLowerCase()).toSet().length;

    final difficultyDistribution = <String, int>{};
    final topicBreakdown = <String, int>{};
    for (final q in completed) {
      difficultyDistribution[q.difficulty] = (difficultyDistribution[q.difficulty] ?? 0) + 1;
      topicBreakdown[q.topic] = (topicBreakdown[q.topic] ?? 0) + 1;
    }

    final weekly = _weeklyActivity(completed);
    final trend = _activityTrend(completed);
    final recent = completed.take(5).toList();

    return DashboardStats(
      quizzesAttempted: quizzesAttempted,
      accuracy: accuracy,
      averageScore: averageScore,
      topicsCovered: topics,
      totalQuestionsSolved: totalQuestions,
      currentStreak: streak.current,
      longestStreak: streak.longest,
      freezesBanked: streak.freezesBanked,
      activeToday: streak.activeToday,
      xp: xp,
      weeklyActivity: weekly,
      activityTrend: trend,
      difficultyDistribution: difficultyDistribution,
      topicBreakdown: topicBreakdown,
      streakRepairAvailable: streakRepairAvailable,
      thisWeekXp: league.visible ? league.thisWeek : 0,
      weekPlace: league.visible ? league.place : 0,
      previousWeekXp: league.visible ? league.previous : const [],
      recentQuizzes: recent,
    );
  }

  List<WeeklyPoint> _weeklyActivity(List<QuizSession> completed) {
    return _dailyActivityPoints(completed, days: 7);
  }

  List<WeeklyPoint> _activityTrend(List<QuizSession> completed) {
    return _dailyActivityPoints(completed, days: 14);
  }

  /// Last [days] calendar days in chronological order (questions solved per day).
  List<WeeklyPoint> _dailyActivityPoints(List<QuizSession> completed, {required int days}) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    return List.generate(days, (i) {
      final day = today.subtract(Duration(days: days - 1 - i));
      final daySessions = completed.where((q) {
        final d = q.completedAt!;
        return d.year == day.year && d.month == day.month && d.day == day.day;
      });
      final questions = daySessions.fold<int>(0, (s, q) => s + q.questionCount);
      return WeeklyPoint('', questions, date: day);
    });
  }

  List<WeeklyPoint> _emptyWeek() => _emptyDays(7);

  List<WeeklyPoint> _emptyTrend() => _emptyDays(14);

  List<WeeklyPoint> _emptyDays(int days) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return List.generate(days, (i) {
      final day = today.subtract(Duration(days: days - 1 - i));
      return WeeklyPoint('', 0, date: day);
    });
  }

  String _dateKey(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  Future<Map<String, dynamic>> exportStats() async {
    final stats = await _db.dailyStats.where().findAll();
    return {
      'dailyStats': stats
          .map((s) => {
                'dateKey': s.dateKey,
                'date': s.date.toIso8601String(),
                'quizzesCount': s.quizzesCount,
                'questionsSolved': s.questionsSolved,
                'correctCount': s.correctCount,
                'accuracySum': s.accuracySum,
                'totalTimeSeconds': s.totalTimeSeconds,
              })
          .toList(),
    };
  }

  Future<void> importStats(Map<String, dynamic> data) async {
    final list = (data['dailyStats'] as List?) ?? [];
    final stats = list.map((raw) {
      final m = Map<String, dynamic>.from(raw as Map);
      return DailyStat()
        ..dateKey = m['dateKey'] as String
        ..date = DateTime.parse(m['date'] as String)
        ..quizzesCount = m['quizzesCount'] as int
        ..questionsSolved = m['questionsSolved'] as int
        ..correctCount = m['correctCount'] as int
        ..accuracySum = (m['accuracySum'] as num).toDouble()
        ..totalTimeSeconds = m['totalTimeSeconds'] as int;
    }).toList();

    await _db.writeTxn(() async {
      await _db.dailyStats.putAll(stats);
    });
  }

  Future<void> clearAll() async {
    await _db.writeTxn(() async {
      await _db.dailyStats.clear();
    });
  }
}
