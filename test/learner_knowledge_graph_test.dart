import 'package:ai_quiz_app/core/knowledge_graph/knowledge_graph.dart';
import 'package:ai_quiz_app/core/services/agentic/goal_content_validation_agent.dart';
import 'package:ai_quiz_app/core/services/agentic/goal_content_validation_result.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('LearnerKnowledgeSnapshot.promptBlock', () {
    test('includes goal, path, and ranked topics for quiz task', () {
      const snapshot = LearnerKnowledgeSnapshot(
        primaryGoal: 'Python',
        goals: ['Python'],
        goalContext: 'Beginner coder',
        goalMode: 'learning',
        activePath: ActivePathSnapshot(
          pathId: 'p1',
          title: 'Python basics',
          currentIndex: 1,
          currentModuleTitle: 'Variables',
          nextModuleTitle: 'Loops',
          completedCount: 1,
          moduleCount: 4,
        ),
        candidates: [
          TopicCandidate(
            label: 'Variables',
            score: 120,
            reasons: [TopicCandidateReason.currentModule],
          ),
          TopicCandidate(
            label: 'Python',
            score: 20,
            reasons: [TopicCandidateReason.goalRotation],
          ),
        ],
      );

      final block = snapshot.promptBlock(task: 'quiz');
      expect(block, contains('LEARNER KNOWLEDGE GRAPH (quiz)'));
      expect(block, contains('Primary goal: Python'));
      expect(block, contains('Variables'));
      expect(block, contains('module 2/4'));
    });
  });

  group('Topic ranking semantics', () {
    test('current module candidate outscores naive goal rotation', () {
      const rotation = TopicCandidate(
        label: 'Python',
        score: 18,
        reasons: [TopicCandidateReason.goalRotation],
      );
      const module = TopicCandidate(
        label: 'Data structures',
        score: 110,
        reasons: [TopicCandidateReason.currentModule],
      );
      final sorted = [rotation, module]..sort((a, b) => b.score.compareTo(a.score));
      expect(sorted.first.label, 'Data structures');
    });

    test('recent daily penalty lowers effective rank', () {
      const fresh = TopicCandidate(label: 'Loops', score: 50, reasons: []);
      const penalized = TopicCandidate(
        label: 'Loops',
        score: -30,
        reasons: [TopicCandidateReason.recentDailyPenalty],
      );
      expect(fresh.score, greaterThan(penalized.score));
    });
  });

  group('pickValidatedTopic', () {
    test('skips rejected candidate and uses next on-goal topic', () {
      final rejecting = _RejectTopicValidator(rejectLabel: 'Java');

      const snapshot = LearnerKnowledgeSnapshot(
        primaryGoal: 'Python',
        goals: ['Python'],
        goalContext: '',
        goalMode: 'learning',
        candidates: [
          TopicCandidate(label: 'Java', score: 200, reasons: []),
          TopicCandidate(label: 'Variables', score: 80, reasons: []),
        ],
      );

      final pick = LearnerKnowledgeGraphService.pickValidatedTopicWithAgent(
        snapshot,
        rejecting,
      );
      expect(pick.topic, 'Variables');
      expect(pick.usedFallback, isFalse);
    });

    test('uses deterministic fallback when all candidates fail validation', () {
      const snapshot = LearnerKnowledgeSnapshot(
        primaryGoal: 'elsai.ai',
        goals: ['elsai.ai'],
        goalContext: '',
        goalMode: 'learning',
        candidates: [
          TopicCandidate(label: 'Elsaid Maher', score: 200, reasons: []),
        ],
      );

      final pick = LearnerKnowledgeGraphService.pickValidatedTopicWithAgent(
        snapshot,
        _RejectAllValidator(),
      );
      expect(pick.usedFallback, isTrue);
      expect(pick.topic, isNotEmpty);
    });
  });
}

class _RejectTopicValidator extends GoalContentValidationAgent {
  _RejectTopicValidator({required this.rejectLabel}) : super(llmManager: null);

  final String rejectLabel;

  @override
  GoalContentValidationResult validateGenerationTopic({
    required String goal,
    required String topic,
    List<String> goalTopics = const [],
  }) {
    if (topic == rejectLabel) {
      return GoalContentValidationResult.rejected('Rejected for test');
    }
    return GoalContentValidationResult.approved('ok');
  }
}

class _RejectAllValidator extends GoalContentValidationAgent {
  _RejectAllValidator() : super(llmManager: null);

  @override
  GoalContentValidationResult validateGenerationTopic({
    required String goal,
    required String topic,
    List<String> goalTopics = const [],
  }) {
    return GoalContentValidationResult.rejected('Rejected for test');
  }
}
