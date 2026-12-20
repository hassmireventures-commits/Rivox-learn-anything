import 'dart:convert';
import 'dart:io';

import 'package:in_app_review/in_app_review.dart';
import 'package:path_provider/path_provider.dart';

import '../constants/quiz_kind.dart';

/// Abstraction over [InAppReview] so tests can verify throttling and triggers
/// without invoking native Play Core / StoreKit channels.
abstract class InAppReviewDriver {
  Future<bool> isAvailable();
  Future<void> requestReview();
}

class _PlatformInAppReviewDriver implements InAppReviewDriver {
  @override
  Future<bool> isAvailable() => InAppReview.instance.isAvailable();

  @override
  Future<void> requestReview() => InAppReview.instance.requestReview();
}

class InAppReviewState {
  const InAppReviewState({
    required this.promptCount,
    this.lastPromptedAt,
    this.lastTriggerReason,
  });

  static const empty = InAppReviewState(promptCount: 0);

  final int promptCount;
  final DateTime? lastPromptedAt;
  final String? lastTriggerReason;

  Map<String, dynamic> toJson() => {
        'promptCount': promptCount,
        if (lastPromptedAt != null)
          'lastPromptedAt': lastPromptedAt!.toIso8601String(),
        if (lastTriggerReason != null) 'lastTriggerReason': lastTriggerReason,
      };

  factory InAppReviewState.fromJson(Map<String, dynamic> json) {
    final countRaw = json['promptCount'];
    final promptCount = countRaw is num ? countRaw.toInt().clamp(0, 100) : 0;
    final lastAtRaw = json['lastPromptedAt']?.toString();
    return InAppReviewState(
      promptCount: promptCount,
      lastPromptedAt:
          lastAtRaw == null ? null : DateTime.tryParse(lastAtRaw),
      lastTriggerReason: json['lastTriggerReason']?.toString(),
    );
  }
}

/// Polite, locally-throttled Play / App Store in-app review requester.
///
/// Only requests a review after genuine positive moments (such as finishing a
/// quiz with >= 80% accuracy, reaching a 7-day study streak, or completing a
/// learning path). Never prompts on error or empty states, and enforces both a
/// 30-day cooldown and a lifetime cap of 3 requests.
class InAppReviewService {
  InAppReviewService({
    InAppReviewDriver? driver,
    Future<Directory> Function()? directoryProvider,
    DateTime Function()? nowProvider,
  })  : _driver = driver ?? _PlatformInAppReviewDriver(),
        _directoryProvider =
            directoryProvider ?? getApplicationDocumentsDirectory,
        _nowProvider = nowProvider ?? DateTime.now;

  static final InAppReviewService instance = InAppReviewService();

  static const String _fileName = 'in_app_review_state_v1.json';
  static const double minQuizAccuracy = 80.0;
  static const int minStreakDays = 7;
  static const Duration cooldown = Duration(days: 30);
  static const int maxLifetimePrompts = 3;

  final InAppReviewDriver _driver;
  final Future<Directory> Function() _directoryProvider;
  final DateTime Function() _nowProvider;
  bool _inFlight = false;

  Future<File> _file() async {
    final dir = await _directoryProvider();
    return File('${dir.path}/$_fileName');
  }

  Future<InAppReviewState> readState() async {
    try {
      final file = await _file();
      if (!await file.exists()) return InAppReviewState.empty;
      final decoded = jsonDecode(await file.readAsString());
      if (decoded is! Map) return InAppReviewState.empty;
      return InAppReviewState.fromJson(Map<String, dynamic>.from(decoded));
    } catch (_) {
      return InAppReviewState.empty;
    }
  }

  Future<void> _writeState(InAppReviewState state) async {
    final file = await _file();
    if (!await file.parent.exists()) {
      await file.parent.create(recursive: true);
    }
    await file.writeAsString(jsonEncode(state.toJson()));
  }

  Future<void> clear() async {
    try {
      final file = await _file();
      if (await file.exists()) {
        await file.delete();
      }
    } catch (_) {}
  }

  static bool isEligibleForQuiz({
    required double? accuracy,
    required int questionCount,
    required bool isCompleted,
    String? quizKind,
  }) {
    if (!isCompleted || questionCount <= 0) return false;
    if (quizKind == QuizKind.demo) return false;
    if (accuracy == null) return false;
    return accuracy >= minQuizAccuracy;
  }

  static bool isEligibleForStreak({
    required int currentStreak,
    required bool activeToday,
  }) {
    return activeToday && currentStreak >= minStreakDays;
  }

  static bool isEligibleForPathCompletion({required bool isPathCompleted}) {
    return isPathCompleted;
  }

  bool _isWithinThrottleWindow(InAppReviewState state, DateTime now) {
    if (state.promptCount >= maxLifetimePrompts) return true;
    final last = state.lastPromptedAt;
    if (last == null) return false;
    final elapsed = now.difference(last);
    return elapsed < cooldown;
  }

  Future<bool> _maybeRequest({required String reason}) async {
    if (_inFlight) return false;
    _inFlight = true;
    try {
      final now = _nowProvider();
      final state = await readState();
      if (_isWithinThrottleWindow(state, now)) return false;
      final available = await _driver.isAvailable();
      if (!available) return false;
      await _driver.requestReview();
      await _writeState(
        InAppReviewState(
          promptCount: state.promptCount + 1,
          lastPromptedAt: now,
          lastTriggerReason: reason,
        ),
      );
      return true;
    } catch (_) {
      return false;
    } finally {
      _inFlight = false;
    }
  }

  /// Requests an in-app review after a completed quiz when accuracy is at
  /// least 80% or the learner has reached an active 7-day+ streak or
  /// completed a learning path.
  Future<bool> maybeRequestForQuizCompletion({
    required double? accuracy,
    required int questionCount,
    required bool isCompleted,
    String? quizKind,
    int currentStreak = 0,
    bool activeToday = false,
    bool isPathCompleted = false,
  }) async {
    if (!isCompleted || questionCount <= 0) return false;
    final quizQualifies = isEligibleForQuiz(
      accuracy: accuracy,
      questionCount: questionCount,
      isCompleted: isCompleted,
      quizKind: quizKind,
    );
    final streakQualifies = isEligibleForStreak(
      currentStreak: currentStreak,
      activeToday: activeToday,
    );
    final pathQualifies = isEligibleForPathCompletion(
      isPathCompleted: isPathCompleted,
    );

    if (!quizQualifies && !streakQualifies && !pathQualifies) {
      return false;
    }

    final reason = pathQualifies
        ? 'path_completed'
        : quizQualifies
            ? 'quiz_high_accuracy'
            : 'streak_milestone';
    return _maybeRequest(reason: reason);
  }

  Future<bool> maybeRequestForStreak({
    required int currentStreak,
    required bool activeToday,
  }) async {
    if (!isEligibleForStreak(
      currentStreak: currentStreak,
      activeToday: activeToday,
    )) {
      return false;
    }
    return _maybeRequest(reason: 'streak_milestone');
  }

  Future<bool> maybeRequestForPathCompletion({
    required bool isPathCompleted,
  }) async {
    if (!isEligibleForPathCompletion(isPathCompleted: isPathCompleted)) {
      return false;
    }
    return _maybeRequest(reason: 'path_completed');
  }
}
