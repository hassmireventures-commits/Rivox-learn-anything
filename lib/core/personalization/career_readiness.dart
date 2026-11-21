import 'dart:convert';
import 'dart:io';

/// Role readiness stays at 0 until a skill has enough strong quizzes.
class CareerReadiness {
  const CareerReadiness._();

  static const int minQuizzes = 3;
  static const double minAccuracy = 0.7;

  static bool qualifies({required int attempts, required double meanAccuracy}) {
    return attempts >= minQuizzes && meanAccuracy >= minAccuracy;
  }

  /// Share of the way to target, or 0 when the quiz bar is not met.
  static double skillRatio({
    required double currentLevel,
    required double targetLevel,
    required int attempts,
    required double meanAccuracy,
  }) {
    if (!qualifies(attempts: attempts, meanAccuracy: meanAccuracy)) return 0;
    final target = targetLevel <= 0 ? 0.8 : targetLevel;
    return (currentLevel / target).clamp(0.0, 1.0);
  }

  static int percent(List<CareerSkillEvidence> skills) {
    if (skills.isEmpty) return 0;
    var weightSum = 0.0;
    var weighted = 0.0;
    for (final skill in skills) {
      final weight = skill.weight <= 0 ? 1.0 : skill.weight;
      weightSum += weight;
      weighted +=
          weight *
          skillRatio(
            currentLevel: skill.currentLevel,
            targetLevel: skill.targetLevel,
            attempts: skill.attempts,
            meanAccuracy: skill.meanAccuracy,
          );
    }
    if (weightSum <= 0) return 0;
    return ((weighted / weightSum) * 100).round().clamp(0, 100);
  }
}

class CareerSkillEvidence {
  const CareerSkillEvidence({
    required this.currentLevel,
    required this.targetLevel,
    required this.weight,
    required this.attempts,
    required this.meanAccuracy,
  });

  final double currentLevel;
  final double targetLevel;
  final double weight;
  final int attempts;
  final double meanAccuracy;
}

/// Per-topic quiz counts and accuracy totals, kept beside the local database.
class CareerQuizEvidence {
  CareerQuizEvidence(this.byTopic);

  final Map<String, TopicEvidence> byTopic;

  static Future<CareerQuizEvidence> load(String directoryPath) async {
    final file = File('$directoryPath/career_quiz_evidence.json');
    if (!file.existsSync()) return CareerQuizEvidence({});
    try {
      final decoded = jsonDecode(await file.readAsString());
      if (decoded is! Map) return CareerQuizEvidence({});
      final topics = <String, TopicEvidence>{};
      for (final entry in decoded.entries) {
        final value = entry.value;
        if (value is! Map) continue;
        final attempts = (value['attempts'] as num?)?.toInt() ?? 0;
        final sum = (value['accuracySum'] as num?)?.toDouble() ?? 0;
        if (attempts <= 0) continue;
        topics[entry.key.toString().toLowerCase()] = TopicEvidence(
          attempts,
          sum,
        );
      }
      return CareerQuizEvidence(topics);
    } catch (_) {
      return CareerQuizEvidence({});
    }
  }

  Future<void> save(String directoryPath) async {
    final file = File('$directoryPath/career_quiz_evidence.json');
    final encoded = <String, Map<String, num>>{};
    for (final entry in byTopic.entries) {
      encoded[entry.key] = {
        'attempts': entry.value.attempts,
        'accuracySum': entry.value.accuracySum,
      };
    }
    await file.writeAsString(jsonEncode(encoded));
  }

  void record(String topic, double accuracy) {
    final key = topic.trim().toLowerCase();
    if (key.isEmpty) return;
    final prior = byTopic[key];
    final attempts = (prior?.attempts ?? 0) + 1;
    final sum = (prior?.accuracySum ?? 0) + accuracy.clamp(0.0, 1.0);
    byTopic[key] = TopicEvidence(attempts, sum);
  }

  ({int attempts, double meanAccuracy}) lookup(String topic) {
    final found = byTopic[topic.trim().toLowerCase()];
    if (found == null || found.attempts <= 0) {
      return (attempts: 0, meanAccuracy: 0);
    }
    return (
      attempts: found.attempts,
      meanAccuracy: found.accuracySum / found.attempts,
    );
  }
}

class TopicEvidence {
  const TopicEvidence(this.attempts, this.accuracySum);

  final int attempts;
  final double accuracySum;
}
