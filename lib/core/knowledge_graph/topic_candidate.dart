/// Why a topic was ranked for generation (deterministic scoring).
enum TopicCandidateReason {
  onGoal,
  currentModule,
  nextModule,
  weakOnGoal,
  libraryChunk,
  recentWrong,
  goalRotation,
  focusTopic,
  recentDailyPenalty,
  recentQuizPenalty,

  /// A theme from the articles and news the learner was shown.
  contentTheme,
}

class TopicCandidate {
  const TopicCandidate({
    required this.label,
    required this.score,
    this.reasons = const [],
    this.libraryChunkIds = const [],
    this.weakStrength,
  });

  final String label;
  final double score;
  final List<TopicCandidateReason> reasons;
  final List<String> libraryChunkIds;
  final double? weakStrength;

  TopicCandidate copyWith({
    String? label,
    double? score,
    List<TopicCandidateReason>? reasons,
    List<String>? libraryChunkIds,
    double? weakStrength,
  }) {
    return TopicCandidate(
      label: label ?? this.label,
      score: score ?? this.score,
      reasons: reasons ?? this.reasons,
      libraryChunkIds: libraryChunkIds ?? this.libraryChunkIds,
      weakStrength: weakStrength ?? this.weakStrength,
    );
  }
}
