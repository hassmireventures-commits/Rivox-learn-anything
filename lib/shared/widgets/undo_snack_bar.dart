import 'package:flutter/material.dart';

import '../../core/locale/app_localizations_ext.dart';

/// Shows a floating snackbar with an Undo action for single-item removals.
ScaffoldFeatureController<SnackBar, SnackBarClosedReason> showUndoSnackBar(
  BuildContext context, {
  required String message,
  required VoidCallback onUndo,
  String? undoLabel,
  Duration duration = const Duration(seconds: 6),
}) {
  final label = undoLabel ?? context.l10n.commonUndo;
  final messenger = ScaffoldMessenger.of(context);
  messenger.hideCurrentSnackBar();
  return messenger.showSnackBar(
    SnackBar(
      content: Text(message),
      duration: duration,
      action: SnackBarAction(label: label, onPressed: onUndo),
    ),
  );
}
