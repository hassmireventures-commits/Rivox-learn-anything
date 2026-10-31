import 'learner_knowledge_snapshot.dart';

class TopicPickResult {
  const TopicPickResult({
    required this.topic,
    required this.snapshot,
    this.validationMessage,
    this.usedFallback = false,
  });

  final String topic;
  final LearnerKnowledgeSnapshot snapshot;
  final String? validationMessage;
  final bool usedFallback;
}
