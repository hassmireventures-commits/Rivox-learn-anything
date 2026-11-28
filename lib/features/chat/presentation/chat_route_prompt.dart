import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

/// Reads `/ask?prompt=` even when [ChatScreen] stays mounted in the shell stack.
String? askPromptFromRoute(BuildContext context) {
  return GoRouterState.of(context).uri.queryParameters['prompt']?.trim();
}
