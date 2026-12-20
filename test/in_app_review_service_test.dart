import 'dart:io';

import 'package:ai_quiz_app/core/constants/quiz_kind.dart';
import 'package:ai_quiz_app/core/services/in_app_review_service.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeReviewDriver implements InAppReviewDriver {
  bool available = true;
  int requestCount = 0;

  @override
  Future<bool> isAvailable() async => available;

  @override
  Future<void> requestReview() async {
    requestCount += 1;
  }
}

void main() {
  late Directory tempDir;
  late DateTime now;
  late _FakeReviewDriver driver;
  late InAppReviewService service;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('rivox_review_test_');
    now = DateTime(2026, 12, 16, 12, 0);
    driver = _FakeReviewDriver();
    service = InAppReviewService(
      driver: driver,
      directoryProvider: () async => tempDir,
      nowProvider: () => now,
    );
  });

  tearDown(() async {
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  test('requests review on >= 80% completed quiz and persists state', () async {
    final requested = await service.maybeRequestForQuizCompletion(
      accuracy: 85.0,
      questionCount: 10,
      isCompleted: true,
      quizKind: QuizKind.daily,
    );

    expect(requested, isTrue);
    expect(driver.requestCount, 1);

    final state = await service.readState();
    expect(state.promptCount, 1);
    expect(state.lastPromptedAt, now);
    expect(state.lastTriggerReason, 'quiz_high_accuracy');
  });

  test('skips low-score, incomplete, empty, and demo quizzes', () async {
    expect(
      await service.maybeRequestForQuizCompletion(
        accuracy: 79.9,
        questionCount: 10,
        isCompleted: true,
        quizKind: QuizKind.quick,
      ),
      isFalse,
    );
    expect(
      await service.maybeRequestForQuizCompletion(
        accuracy: 100.0,
        questionCount: 10,
        isCompleted: false,
        quizKind: QuizKind.quick,
      ),
      isFalse,
    );
    expect(
      await service.maybeRequestForQuizCompletion(
        accuracy: 100.0,
        questionCount: 0,
        isCompleted: true,
        quizKind: QuizKind.quick,
      ),
      isFalse,
    );
    expect(
      await service.maybeRequestForQuizCompletion(
        accuracy: 100.0,
        questionCount: 5,
        isCompleted: true,
        quizKind: QuizKind.demo,
      ),
      isFalse,
    );
    expect(driver.requestCount, 0);
  });

  test('triggers on active 7-day streak and skips inactive streak', () async {
    expect(
      await service.maybeRequestForStreak(currentStreak: 7, activeToday: false),
      isFalse,
    );
    expect(
      await service.maybeRequestForStreak(currentStreak: 6, activeToday: true),
      isFalse,
    );
    expect(
      await service.maybeRequestForStreak(currentStreak: 7, activeToday: true),
      isTrue,
    );
    expect(driver.requestCount, 1);
    final state = await service.readState();
    expect(state.lastTriggerReason, 'streak_milestone');
  });

  test('triggers on path completion', () async {
    expect(
      await service.maybeRequestForPathCompletion(isPathCompleted: false),
      isFalse,
    );
    expect(
      await service.maybeRequestForPathCompletion(isPathCompleted: true),
      isTrue,
    );
    expect(driver.requestCount, 1);
    final state = await service.readState();
    expect(state.lastTriggerReason, 'path_completed');
  });

  test('enforces 30-day cooldown and lifetime cap of 3 prompts', () async {
    expect(
      await service.maybeRequestForPathCompletion(isPathCompleted: true),
      isTrue,
    );

    now = now.add(const Duration(days: 29));
    expect(
      await service.maybeRequestForPathCompletion(isPathCompleted: true),
      isFalse,
    );
    expect(driver.requestCount, 1);

    now = now.add(const Duration(days: 2));
    expect(
      await service.maybeRequestForPathCompletion(isPathCompleted: true),
      isTrue,
    );
    expect(driver.requestCount, 2);

    now = now.add(const Duration(days: 31));
    expect(
      await service.maybeRequestForPathCompletion(isPathCompleted: true),
      isTrue,
    );
    expect(driver.requestCount, 3);

    now = now.add(const Duration(days: 90));
    expect(
      await service.maybeRequestForPathCompletion(isPathCompleted: true),
      isFalse,
    );
    expect(driver.requestCount, 3);
  });

  test('does not consume prompt quota when native store API is unavailable', () async {
    driver.available = false;

    final requested = await service.maybeRequestForPathCompletion(
      isPathCompleted: true,
    );

    expect(requested, isFalse);
    expect(driver.requestCount, 0);
    final state = await service.readState();
    expect(state.promptCount, 0);
  });
}
