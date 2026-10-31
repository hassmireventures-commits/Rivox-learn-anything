import '../../../core/personalization/ui_personalization_controller.dart';
import '../ai_study_pulse_service.dart';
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
    final session = LearnerSessionPlanner.plan(
      job: job,
      flashcardsDue: flashcardsDue,
      orchestrator: orchestrator,
      ui: ui,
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
}
