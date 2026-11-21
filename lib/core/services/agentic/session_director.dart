import '../../../core/personalization/ui_personalization_controller.dart';
import '../ai_study_pulse_service.dart';
import '../topic_goal_relevance.dart';
import '../../../core/services/generation_job_service.dart';
import '../../../data/remote/ai/orchestrator_decision.dart';
import 'learner_session_action.dart';
import 'learner_session_planner.dart';

/// Single Home “brain” view: next session rank + optional AI brief (replaces parallel Pulse card).
class SessionDirectorView {
  const SessionDirectorView({
    required this.session,
    this.aiBrief,
    this.aiBriefOffline = false,
  });

  final LearnerSessionAction session;
  final String? aiBrief;
  final bool aiBriefOffline;
}

class SessionDirector {
  const SessionDirector._();

  static SessionDirectorView compose({
    required GenerationJobService job,
    required int flashcardsDue,
    required OrchestratorDecision orchestrator,
    required UiPersonalizationState ui,
    AiStudyPulseResult? pulse,
  }) {
    final session = keepOnGoal(
      LearnerSessionPlanner.plan(
        job: job,
        flashcardsDue: flashcardsDue,
        orchestrator: orchestrator,
        ui: ui,
      ),
      ui,
    );
    String? brief;
    var offline = false;
    if (pulse != null) {
      if (pulse.online && (pulse.message?.trim().isNotEmpty ?? false)) {
        brief = pulse.message!.trim();
      } else {
        offline = true;
      }
    }
    return SessionDirectorView(session: session, aiBrief: brief, aiBriefOffline: offline);
  }

  /// The suggestion comes from every topic the learner ever practised, so after
  /// a change of goal it can name an old subject (or a generic "Quick
  /// practice"). A quiz or path suggestion that does not match the current goal
  /// is replaced by the goal itself.
  static LearnerSessionAction keepOnGoal(
    LearnerSessionAction s,
    UiPersonalizationState ui,
  ) {
    const topical = {
      LearnerSessionKind.generateQuiz,
      LearnerSessionKind.remedialQuiz,
      LearnerSessionKind.suggestPath,
    };
    if (!topical.contains(s.kind)) return s;
    final label = ui.goalContextLabel.trim();
    final goalTopics = ui.primaryTopics.where((t) => t.trim().isNotEmpty).toList();
    final topic = (s.topic ?? s.title).trim();
    final fit = TopicGoalRelevanceGate.evaluate(
      topic: topic,
      goalLabel: label,
      goalTopics: goalTopics,
    );
    if (fit.level != TopicGoalRelevance.offGoal) return s;
    final fallback = goalTopics.isNotEmpty ? goalTopics.first.trim() : label;
    if (fallback.isEmpty) return s;
    return LearnerSessionAction(
      kind: s.kind,
      title: fallback,
      reason: 'A short practice on $fallback',
      topic: fallback,
      questionCount: s.questionCount,
      difficulty: s.difficulty,
    );
  }
}
