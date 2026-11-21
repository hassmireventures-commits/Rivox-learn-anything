import 'package:flutter/material.dart';

import '../../core/theme/rivox_colors.dart';
import '../../core/theme/rivox_tokens.dart';

/// Meaning of a [RivoxAlert].
enum RivoxAlertVariant { neutral, destructive, success, warning, info }

/// An inline callout for something the user should notice: a rate limit, a
/// missing API key, a failed save, an offline state.
///
/// Use it instead of a hand-coloured `Container`. The icon, container colour
/// and text colour come from the variant, so the callout reads correctly in
/// light and dark. Warnings and errors are announced by screen readers.
class RivoxAlert extends StatelessWidget {
  const RivoxAlert({
    super.key,
    required this.title,
    this.description,
    this.variant = RivoxAlertVariant.neutral,
    this.icon,
    this.action,
  });

  final String title;
  final String? description;
  final RivoxAlertVariant variant;

  /// Overrides the variant's default icon.
  final IconData? icon;

  /// Optional trailing action, usually a text [RivoxButton] or a close button.
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final status = context.rivoxColors;

    final (bg, fg, defaultIcon) = switch (variant) {
      RivoxAlertVariant.neutral => (
        scheme.surfaceContainerHigh,
        scheme.onSurface,
        Icons.info_outline_rounded,
      ),
      RivoxAlertVariant.destructive => (
        scheme.errorContainer,
        scheme.onErrorContainer,
        Icons.error_outline_rounded,
      ),
      RivoxAlertVariant.success => (
        status.successContainer,
        status.onSuccessContainer,
        Icons.check_circle_outline_rounded,
      ),
      RivoxAlertVariant.warning => (
        status.warningContainer,
        status.onWarningContainer,
        Icons.warning_amber_rounded,
      ),
      RivoxAlertVariant.info => (
        status.infoContainer,
        status.onInfoContainer,
        Icons.info_outline_rounded,
      ),
    };

    final announce =
        variant == RivoxAlertVariant.destructive ||
        variant == RivoxAlertVariant.warning;

    return Semantics(
      container: true,
      liveRegion: announce,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(RivoxSpace.lg),
        decoration: BoxDecoration(color: bg, borderRadius: RivoxRadius.mdAll),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon ?? defaultIcon, color: fg, size: RivoxSize.iconMd - 2),
            const SizedBox(width: RivoxSpace.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.titleSmall?.copyWith(color: fg),
                  ),
                  if (description != null) ...[
                    const SizedBox(height: RivoxSpace.xs),
                    Text(
                      description!,
                      style: theme.textTheme.bodyMedium?.copyWith(color: fg),
                    ),
                  ],
                ],
              ),
            ),
            if (action != null) ...[
              const SizedBox(width: RivoxSpace.sm),
              action!,
            ],
          ],
        ),
      ),
    );
  }
}
