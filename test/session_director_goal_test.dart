import 'package:ai_quiz_app/core/personalization/ui_personalization_controller.dart';
import 'package:ai_quiz_app/core/services/agentic/learner_session_action.dart';
import 'package:ai_quiz_app/core/services/agentic/session_director.dart';
import 'package:ai_quiz_app/core/theme/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';

UiPersonalizationState _ui({
  String label = 'Spanish',
  List<String> topics = const ['Spanish'],
}) {
  return UiPersonalizationState(
    density: ContentDensity.comfortable,
    navOrder: const [],
    recommendations: const [],
    weakTopics: const [],
    degradeCharts: false,
    goalMode: 'learning',
    goalContextLabel: label,
    primaryTopics: topics,
  );
}

LearnerSessionAction _quiz(String topic, {String reason = 'Low mastery'}) {
  return LearnerSessionAction(
    kind: LearnerSessionKind.generateQuiz,
    title: topic,
    reason: reason,
    topic: topic,
    questionCount: 5,
  );
}

void main() {
  group('the next session stays on the learner\'s current goal', () {
    test('an old subject from past quizzes is replaced by the goal', () {
      final fixed = SessionDirector.keepOnGoal(
        _quiz('Indian Banking', reason: 'Low mastery on Indian Banking'),
        _ui(),
      );
      expect(fixed.topic, 'Spanish');
      expect(fixed.title, 'Spanish');
      expect(fixed.reason, isNot(contains('Banking')));
      expect(fixed.questionCount, 5);
    });

    test('the generic "Quick practice" topic becomes the goal', () {
      final fixed = SessionDirector.keepOnGoal(_quiz('Quick practice'), _ui());
      expect(fixed.topic, 'Spanish');
    });

    test('a topic that matches the goal is left alone', () {
      final original = _quiz('Spanish verbs');
      final fixed = SessionDirector.keepOnGoal(original, _ui());
      expect(identical(fixed, original), isTrue);
    });

    test('other kinds of session are never rewritten', () {
      const flash = LearnerSessionAction(
        kind: LearnerSessionKind.flashcardReview,
        title: 'Flashcard review',
        reason: '3 cards due',
      );
      expect(identical(SessionDirector.keepOnGoal(flash, _ui()), flash), isTrue);
    });

    test('with no goal at all the suggestion is kept rather than blanked', () {
      final original = _quiz('Quick practice');
      final fixed = SessionDirector.keepOnGoal(
        original,
        _ui(label: '', topics: const []),
      );
      expect(identical(fixed, original), isTrue);
    });
  });
}
