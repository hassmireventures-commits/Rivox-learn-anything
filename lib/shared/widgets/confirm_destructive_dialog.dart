import 'package:flutter/material.dart';

import '../../core/locale/app_localizations_ext.dart';
import '../design_system/rivox_button.dart';

/// Prompts the user to confirm an irreversible or bulk destructive action.
Future<bool> confirmDestructiveAction(
  BuildContext context, {
  required String title,
  required String message,
  String? confirmLabel,
  String? cancelLabel,
}) async {
  final l10n = context.l10n;
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(false),
          child: Text(cancelLabel ?? l10n.commonCancel),
        ),
        RivoxButton(
          label: confirmLabel ?? l10n.commonDelete,
          variant: RivoxButtonVariant.destructive,
          onPressed: () => Navigator.of(ctx).pop(true),
        ),
      ],
    ),
  );
  return confirmed == true;
}
