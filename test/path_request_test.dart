import 'package:flutter_test/flutter_test.dart';

import 'package:ai_quiz_app/data/remote/ai/chat_reply_result.dart';
import 'package:ai_quiz_app/data/remote/ai/path_request.dart';

void main() {
  group('topicOf', () {
    test('reads the topic after the path words', () {
      expect(PathRequest.topicOf('Create a learning path for Flutter animations'), 'Flutter animations');
      expect(PathRequest.topicOf('can you make me a roadmap to learn Kubernetes?'), 'Kubernetes');
      expect(PathRequest.topicOf('Build a learning path on machine learning, please'), 'machine learning');
    });

    test('reads the topic before the path words', () {
      expect(PathRequest.topicOf('make a Python learning path'), 'Python');
      expect(PathRequest.topicOf('I want a data analysis roadmap'), 'data analysis');
    });

    test('asking for the learners own goal uses the goal', () {
      expect(
        PathRequest.topicOf('create a learning path for my current goal', goalFallback: 'RBI, Indian Banking'),
        'RBI, Indian Banking',
      );
      expect(PathRequest.topicOf('create a learning path for my goal'), isNull);
    });

    test('a question about paths, or a message with no topic, is not a request', () {
      expect(PathRequest.topicOf('What is a learning path?'), isNull);
      expect(PathRequest.topicOf('how do I create a learning path'), isNull);
      expect(PathRequest.topicOf('create a quiz on Python'), isNull);
      expect(PathRequest.topicOf(''), isNull);
    });

    test('the study plan screen is a different feature and is not taken', () {
      expect(PathRequest.topicOf('create a study plan for IELTS'), isNull);
    });
  });

  group('attach', () {
    test('adds a path when the model proposed nothing', () {
      final action = PathRequest.attach(
        userMessage: 'Create a learning path for Flutter',
        proposed: null,
      );
      expect(action, isNotNull);
      expect(action!.isPath, isTrue);
      expect(action.topic, 'Flutter');
    });

    test('replaces a proposal of something else the learner did not ask for', () {
      final action = PathRequest.attach(
        userMessage: 'Create a learning path for Flutter',
        proposed: const ChatProposedAction.quiz(topic: 'Flutter'),
      );
      expect(action!.isPath, isTrue);
    });

    test('keeps the models own path and a quiz fix', () {
      const path = ChatProposedAction.path(topic: 'Dart', pathModuleCount: 8);
      expect(
        identical(
          PathRequest.attach(userMessage: 'create a learning path for Flutter', proposed: path),
          path,
        ),
        isTrue,
      );
      const fix = ChatProposedAction.fixQuiz(topic: 'Dart', quizId: 'q1');
      expect(
        identical(
          PathRequest.attach(userMessage: 'create a learning path for Flutter', proposed: fix),
          fix,
        ),
        isTrue,
      );
    });

    test('leaves an ordinary message alone', () {
      const quiz = ChatProposedAction.quiz(topic: 'Dart');
      expect(
        identical(PathRequest.attach(userMessage: 'quiz me on Dart', proposed: quiz), quiz),
        isTrue,
      );
      expect(PathRequest.attach(userMessage: 'hello there', proposed: null), isNull);
    });
  });
}
