import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../constants/product_experience_flags.dart';
import '../services/agentic/session_director.dart';
import '../services/ai_status_service.dart';
import 'app_providers.dart';

final sessionDirectorProvider = FutureProvider<SessionDirectorView>((ref) async {
  ref.watch(generationJobServiceProvider);
  final job = ref.read(generationJobServiceProvider);
  final ui = await ref.watch(personalizationProvider.future);
  final due = await ref.watch(flashcardsDueCountProvider(ui.goalMode).future);
  final decision = await ref.watch(nextDecisionProvider.future);
  final pulse = ProductExperienceFlags.collapseAiPulseIntoSessionDirector
      ? await ref.watch(aiStudyPulseProvider.future)
      : null;
  return SessionDirector.compose(
    job: job,
    flashcardsDue: due,
    orchestrator: decision,
    ui: ui,
    pulse: pulse,
  );
});
