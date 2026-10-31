import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import 'app_router.dart';

/// Opens Ask with an optional prefilled prompt (agent-first flows).
void openAsk(BuildContext context, {String? prompt}) {
  final q = prompt?.trim();
  if (q == null || q.isEmpty) {
    context.go('/ask');
    return;
  }
  context.go('/ask?prompt=${Uri.encodeQueryComponent(q)}');
}

/// Same as [openAsk] when no [BuildContext] is available (e.g. notifications).
void openAskGlobal({String? prompt}) {
  final q = prompt?.trim();
  if (q == null || q.isEmpty) {
    appRouter.go('/ask');
    return;
  }
  appRouter.go('/ask?prompt=${Uri.encodeQueryComponent(q)}');
}

/// Same prompts the product uses for “do it in chat” shortcuts.
abstract final class AskStarters {
  static const today = 'What should I do today based on my goal and progress?';
  static const quiz =
      'Create a short quiz on what I should practice today. Pick a topic that matches my current goal.';
  static const path = 'Suggest the next step on my learning path, or start one if I need it.';
}
