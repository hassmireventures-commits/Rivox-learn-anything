import 'chat_reply_result.dart';

/// Turns "create a learning path for X" into a real path proposal, even when
/// the model answers in words, forgets the action, or proposes something else.
/// Same idea as [QuizFixRequest]: a clear request from the learner should not
/// depend on the model remembering to fill in a field.
class PathRequest {
  PathRequest._();

  /// What the learner calls a learning path. "Study plan" is left out on
  /// purpose: that is the exam study plan screen, a different feature.
  static final RegExp _noun = RegExp(
    r'\b(learning path|study path|learning journey|road ?map|curriculum)\b',
    caseSensitive: false,
  );

  static final RegExp _verb = RegExp(
    r'\b(create|make|build|generate|prepare|design|give|set up|start|want|need|get)\b',
    caseSensitive: false,
  );

  static final RegExp _after = RegExp(
    r'^(?:for|on|about|to learn|to study|to master|in|of|covering)\s+(.+)$',
    caseSensitive: false,
  );

  static final RegExp _before = RegExp(
    r'\b(?:a|an|my|the|new)\s+([a-z0-9+#.\- ]{2,50}?)\s*$',
    caseSensitive: false,
  );

  /// "my goal", "my current goal", "it", "me": the learner's own goal, not a topic.
  static final RegExp _ownGoal = RegExp(
    r'^(?:my|the|our)?\s*(?:current\s+|main\s+|primary\s+)?goals?$|^(?:it|me|this|that|them|something|anything)$',
    caseSensitive: false,
  );

  /// The topic the learner asked a path for, or null when this is not a
  /// request for a path or no topic is named. A request for their own goal
  /// gives [goalFallback] when one is known.
  static String? topicOf(String message, {String? goalFallback}) {
    final text = message.trim();
    if (text.isEmpty || !_verb.hasMatch(text)) return null;
    final noun = _noun.firstMatch(text);
    if (noun == null) return null;

    final after = text.substring(noun.end).trim();
    var topic = _after.firstMatch(after)?.group(1);
    topic ??= _before.firstMatch(text.substring(0, noun.start))?.group(1);
    if (topic == null) return null;

    topic = topic
        .replaceAll(RegExp(r'''["'“”]'''), '')
        .replaceAll(RegExp(r'\s+(?:please|thanks|thank you|now|today)\s*$', caseSensitive: false), '')
        .replaceAll(RegExp(r'[.!?,;:\s]+$'), '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    if (topic.length < 2) return null;
    if (_ownGoal.hasMatch(topic)) {
      final goal = goalFallback?.trim() ?? '';
      return goal.isEmpty ? null : goal;
    }
    return topic.length > 80 ? topic.substring(0, 80).trim() : topic;
  }

  /// [proposed] is whatever the model returned. When the learner clearly asked
  /// for a path and the model did not propose one, the path is proposed here
  /// (a quiz fix is never replaced). Otherwise [proposed] is returned as is.
  static ChatProposedAction? attach({
    required String userMessage,
    required ChatProposedAction? proposed,
    String? goalFallback,
  }) {
    if (proposed != null && (proposed.isPath || proposed.isFixQuiz)) return proposed;
    final topic = topicOf(userMessage, goalFallback: goalFallback);
    if (topic == null) return proposed;
    return ChatProposedAction.path(topic: topic);
  }
}
