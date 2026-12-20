import '../services/learner_memory.dart';

/// Mastery tier for a topic in the local Concept Mastery Map.
enum MasteryTier { focus, developing, mastered, untested }

/// Single topic node in the learner's local Knowledge Graph explorer.
class ConceptMasteryNode {
  const ConceptMasteryNode({
    required this.topic,
    required this.tier,
    this.accuracy,
    this.isFrequentlyMissed = false,
  });

  final String topic;
  final MasteryTier tier;
  final int? accuracy;
  final bool isFrequentlyMissed;
}

/// Pure, local-first view model grouping a [LearnerMemorySnapshot] into
/// Mastered (>= 80%), Developing (50-79%), Focus needed (< 50% or frequently
/// missed), and untested goal topics.
class ConceptMasteryMap {
  const ConceptMasteryMap({
    required this.goalLabel,
    required this.goalMode,
    required this.mastered,
    required this.developing,
    required this.focus,
    required this.untested,
    required this.librarySources,
    required this.currentStreak,
    required this.longestStreak,
  });

  factory ConceptMasteryMap.fromSnapshot(LearnerMemorySnapshot snapshot) {
    final missedOrder = <String, int>{};
    final missedLabels = <String, String>{};
    for (var i = 0; i < snapshot.frequentlyMissed.length; i++) {
      final raw = snapshot.frequentlyMissed[i].trim();
      if (raw.isEmpty) continue;
      final key = _normalizeKey(raw);
      missedOrder.putIfAbsent(key, () => i);
      missedLabels.putIfAbsent(key, () => raw);
    }

    final accuracyByKey = <String, int>{};
    final labelByKey = <String, String>{};
    for (final entry in snapshot.topicAccuracy.entries) {
      final raw = entry.key.trim();
      if (raw.isEmpty) continue;
      final key = _normalizeKey(raw);
      if (!labelByKey.containsKey(key)) {
        labelByKey[key] = raw;
        accuracyByKey[key] = entry.value.clamp(0, 100);
      }
    }

    for (final entry in missedLabels.entries) {
      labelByKey.putIfAbsent(entry.key, () => entry.value);
    }

    final mastered = <ConceptMasteryNode>[];
    final developing = <ConceptMasteryNode>[];
    final focus = <ConceptMasteryNode>[];

    for (final key in labelByKey.keys) {
      final topic = labelByKey[key]!;
      final accuracy = accuracyByKey[key];
      final missed = missedOrder.containsKey(key);

      if (missed || (accuracy != null && accuracy < 50)) {
        focus.add(
          ConceptMasteryNode(
            topic: topic,
            tier: MasteryTier.focus,
            accuracy: accuracy,
            isFrequentlyMissed: missed,
          ),
        );
      } else if (accuracy != null && accuracy >= 80) {
        mastered.add(
          ConceptMasteryNode(
            topic: topic,
            tier: MasteryTier.mastered,
            accuracy: accuracy,
          ),
        );
      } else if (accuracy != null) {
        developing.add(
          ConceptMasteryNode(
            topic: topic,
            tier: MasteryTier.developing,
            accuracy: accuracy,
          ),
        );
      }
    }

    focus.sort((a, b) {
      if (a.isFrequentlyMissed != b.isFrequentlyMissed) {
        return a.isFrequentlyMissed ? -1 : 1;
      }
      if (a.isFrequentlyMissed && b.isFrequentlyMissed) {
        final orderA = missedOrder[_normalizeKey(a.topic)] ?? 999;
        final orderB = missedOrder[_normalizeKey(b.topic)] ?? 999;
        if (orderA != orderB) return orderA.compareTo(orderB);
      }
      final accA = a.accuracy ?? 999;
      final accB = b.accuracy ?? 999;
      if (accA != accB) return accA.compareTo(accB);
      return a.topic.toLowerCase().compareTo(b.topic.toLowerCase());
    });

    developing.sort((a, b) {
      final accA = a.accuracy ?? 0;
      final accB = b.accuracy ?? 0;
      if (accA != accB) return accA.compareTo(accB);
      return a.topic.toLowerCase().compareTo(b.topic.toLowerCase());
    });

    mastered.sort((a, b) {
      final accA = a.accuracy ?? 0;
      final accB = b.accuracy ?? 0;
      if (accA != accB) return accB.compareTo(accA);
      return a.topic.toLowerCase().compareTo(b.topic.toLowerCase());
    });

    final untested = <ConceptMasteryNode>[];
    final seen = <String>{...labelByKey.keys};
    for (final raw in snapshot.primaryTopics) {
      final topic = raw.trim();
      if (topic.isEmpty) continue;
      final key = _normalizeKey(topic);
      if (seen.add(key)) {
        untested.add(
          ConceptMasteryNode(
            topic: topic,
            tier: MasteryTier.untested,
          ),
        );
      }
    }

    return ConceptMasteryMap(
      goalLabel: snapshot.goalContextLabel.trim(),
      goalMode: snapshot.goalMode,
      mastered: List.unmodifiable(mastered),
      developing: List.unmodifiable(developing),
      focus: List.unmodifiable(focus),
      untested: List.unmodifiable(untested),
      librarySources: List.unmodifiable(snapshot.librarySources),
      currentStreak: snapshot.currentStreak,
      longestStreak: snapshot.longestStreak,
    );
  }

  final String goalLabel;
  final String goalMode;
  final List<ConceptMasteryNode> mastered;
  final List<ConceptMasteryNode> developing;
  final List<ConceptMasteryNode> focus;
  final List<ConceptMasteryNode> untested;
  final List<LibrarySourceRef> librarySources;
  final int currentStreak;
  final int longestStreak;

  int get librarySourcesCount => librarySources.length;

  int get totalMappedTopics =>
      mastered.length + developing.length + focus.length;

  bool get hasAnyNodes => totalMappedTopics > 0 || untested.isNotEmpty;

  double get masteryRatio =>
      totalMappedTopics == 0 ? 0 : mastered.length / totalMappedTopics;

  ConceptMasteryNode? get topWeakTopic =>
      focus.isNotEmpty ? focus.first : (developing.isNotEmpty ? developing.first : null);

  static String _normalizeKey(String raw) =>
      raw.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
}
