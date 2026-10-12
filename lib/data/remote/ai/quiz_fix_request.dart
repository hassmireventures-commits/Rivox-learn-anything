import 'chat_reply_result.dart';

/// A quiz the learner already has, reduced to what a fix needs.
class QuizFixCandidate {
  const QuizFixCandidate({required this.id, required this.topic});

  final String id;
  final String topic;
}

/// Turns "fix this quiz" into a real replacement, even when the model
/// forgets the quiz id or answers that it cannot change quizzes.
class QuizFixRequest {
  QuizFixRequest._();

  static final RegExp _fixWord = RegExp(
    r'\b(fix|wrong|incorrect|irrelevant|replace|rebuild|regenerate|repair|redo)\b'
    r'|off[- ]topic|not about|doesn.t match|does not match|not the right',
  );

  static bool asks(String message) {
    final text = message.toLowerCase();
    final aboutQuiz = text.contains('quiz') || text.contains('question');
    return aboutQuiz && _fixWord.hasMatch(text);
  }

  /// [proposed] is whatever the model returned. A fix request is attached to
  /// a real quiz from [recent] (most recent first). Returns [proposed] when
  /// this message is not a fix. Returns null when it is a fix but there is
  /// no quiz to replace.
  static ChatProposedAction? attach({
    required String userMessage,
    required ChatProposedAction? proposed,
    required List<QuizFixCandidate> recent,
    String? modelTopic,
  }) {
    final modelFix = proposed != null && proposed.isFixQuiz;
    if (!modelFix && !asks(userMessage)) return proposed;
    if (recent.isEmpty) {
      final id = proposed?.quizId?.trim() ?? '';
      if (modelFix && id.isNotEmpty) return proposed;
      return modelFix ? null : proposed;
    }

    QuizFixCandidate? chosen;
    final statedId = proposed?.quizId?.trim() ?? '';
    if (modelFix && statedId.isNotEmpty) {
      for (final quiz in recent) {
        if (quiz.id == statedId) {
          chosen = quiz;
          break;
        }
      }
    }
    final hinted = (modelTopic ?? (modelFix ? proposed.topic : '')).trim();
    chosen ??= _match(hinted, recent);
    chosen ??= _match(userMessage, recent);
    chosen ??= recent.first;

    final topic = hinted.isNotEmpty && hinted.toLowerCase() != 'quiz' ? hinted : chosen.topic;
    final note = userMessage.trim();
    return ChatProposedAction.fixQuiz(
      topic: topic,
      quizId: chosen.id,
      learnerNote: note.isEmpty ? proposed?.learnerNote : note,
    );
  }

  static QuizFixCandidate? _match(String hint, List<QuizFixCandidate> recent) {
    final words = hint
        .toLowerCase()
        .split(RegExp(r'[^a-z0-9]+'))
        .where((w) => w.length > 3)
        .toList();
    if (words.isEmpty) return null;
    QuizFixCandidate? best;
    var bestScore = 0;
    for (final quiz in recent) {
      final topic = quiz.topic.toLowerCase();
      var score = 0;
      for (final word in words) {
        if (topic.contains(word)) score++;
      }
      if (score > bestScore) {
        bestScore = score;
        best = quiz;
      }
    }
    return bestScore == 0 ? null : best;
  }
}
