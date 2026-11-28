import 'package:ai_quiz_app/data/remote/ai/chat_reply_result.dart';
import 'package:ai_quiz_app/data/remote/ai/quiz_fix_request.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const recent = [
    QuizFixCandidate(id: 'newest', topic: 'Advanced English'),
    QuizFixCandidate(id: 'older', topic: 'Photosynthesis'),
  ];

  test('a fix request with no model action replaces the newest quiz', () {
    final action = QuizFixRequest.attach(
      userMessage: 'This quiz is wrong, it was about cars. Please fix it.',
      proposed: null,
      recent: recent,
    );
    expect(action!.isFixQuiz, isTrue);
    expect(action.quizId, 'newest');
    expect(action.topic, 'Advanced English');
    expect(action.learnerNote, contains('cars'));
  });

  test('a named topic picks that quiz', () {
    final action = QuizFixRequest.attach(
      userMessage: 'Fix the photosynthesis quiz, the answers are incorrect.',
      proposed: null,
      recent: recent,
    );
    expect(action!.quizId, 'older');
    expect(action.topic, 'Photosynthesis');
  });

  test('a model fix without an id is attached to the matching quiz', () {
    final action = QuizFixRequest.attach(
      userMessage: 'Fix it',
      proposed: const ChatProposedAction.fixQuiz(topic: 'Advanced English', quizId: ''),
      recent: recent,
      modelTopic: 'Advanced English',
    );
    expect(action!.quizId, 'newest');
    expect(action.learnerNote, 'Fix it');
  });

  test('an ordinary question is left alone', () {
    const proposed = ChatProposedAction.quiz(topic: 'Recursion');
    final action = QuizFixRequest.attach(
      userMessage: 'Explain recursion',
      proposed: proposed,
      recent: recent,
    );
    expect(identical(action, proposed), isTrue);
  });

  test('a fix with no quizzes to replace is dropped', () {
    final action = QuizFixRequest.attach(
      userMessage: 'Please fix this quiz',
      proposed: const ChatProposedAction.fixQuiz(topic: 'Quiz', quizId: ''),
      recent: const [],
    );
    expect(action, isNull);
  });
}
