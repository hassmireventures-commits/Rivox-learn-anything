import 'topic_candidate.dart';

class ActivePathSnapshot {
  const ActivePathSnapshot({
    required this.pathId,
    required this.title,
    required this.currentIndex,
    this.currentModuleTitle,
    this.nextModuleTitle,
    required this.completedCount,
    required this.moduleCount,
  });

  final String pathId;
  final String title;
  final int currentIndex;
  final String? currentModuleTitle;
  final String? nextModuleTitle;
  final int completedCount;
  final int moduleCount;
}

/// Immutable composed view of learner state for generation steering.
class LearnerKnowledgeSnapshot {
  const LearnerKnowledgeSnapshot({
    required this.primaryGoal,
    required this.goals,
    required this.goalContext,
    required this.goalMode,
    this.activePath,
    this.candidates = const [],
    this.recentDailyTopics = const [],
    this.recentQuizTopics = const [],
    this.hasLibrarySources = false,
    this.contentThemes = const [],
  });

  final String primaryGoal;
  final List<String> goals;
  final String goalContext;
  final String goalMode;
  final ActivePathSnapshot? activePath;
  final List<TopicCandidate> candidates;
  final List<String> recentDailyTopics;
  final List<String> recentQuizTopics;
  final bool hasLibrarySources;

  /// What the learner keeps meeting in the articles and news they were shown,
  /// most common first.
  final List<String> contentThemes;

  bool get hasGoals => goals.isNotEmpty;

  List<TopicCandidate> get topCandidates =>
      List<TopicCandidate>.from(candidates)..sort((a, b) => b.score.compareTo(a.score));

  List<String> weakTopicLabels({int limit = 5}) {
    final weak = candidates
        .where((c) => c.reasons.contains(TopicCandidateReason.weakOnGoal))
        .toList()
      ..sort((a, b) => b.score.compareTo(a.score));
    return weak.map((c) => c.label).take(limit).toList();
  }

  bool get hasLibraryAnchors =>
      candidates.any((c) => c.libraryChunkIds.isNotEmpty);

  static const _promptMaxChars = 3600;

  /// Compact LLM section for quiz, path, or daily generation.
  String promptBlock({required String task}) {
    if (!hasGoals) return '';

    final buf = StringBuffer();
    buf.writeln('LEARNER KNOWLEDGE GRAPH ($task):');
    buf.writeln('Primary goal: $primaryGoal');
    if (goalContext.trim().isNotEmpty) {
      buf.writeln('Goal context: ${goalContext.trim()}');
    }
    if (goals.length > 1) {
      buf.writeln('All goals: ${goals.join(', ')}');
    }

    final path = activePath;
    if (path != null) {
      buf.writeln(
        'Active path: "${path.title}" — module ${path.currentIndex + 1}/${path.moduleCount}'
        '${path.currentModuleTitle != null ? ' (current: ${path.currentModuleTitle})' : ''}',
      );
    }

    final top = topCandidates.take(6);
    if (top.isNotEmpty) {
      buf.writeln('Ranked focus topics (highest first):');
      for (final c in top) {
        final reasons = c.reasons.map((r) => r.name).join(', ');
        buf.writeln('- ${c.label} (score ${c.score.round()}, $reasons)');
      }
    }

    final weak = weakTopicLabels(limit: 4);
    if (weak.isNotEmpty) {
      buf.writeln('Weak areas: ${weak.join(', ')}');
    }

    if (contentThemes.isNotEmpty) {
      buf.writeln(
        'Themes from the articles and news this learner has been reading '
        '(use some as examples or angles, only where they fit the topic): '
        '${contentThemes.take(6).join(', ')}',
      );
    }

    if (hasLibraryAnchors) {
      buf.writeln(
        'Library: learner uploads support some ranked topics — prefer grounded facts from library RAG when present.',
      );
    } else if (hasLibrarySources) {
      buf.writeln('Library: sources enabled but no strong chunk match for top topics yet.');
    }

    var text = buf.toString().trim();
    if (text.length > _promptMaxChars) {
      text = '${text.substring(0, _promptMaxChars - 3)}...';
    }
    return text;
  }
}
