import 'package:flutter/material.dart';

import '../../core/theme/rivox_colors.dart';
import '../../core/theme/rivox_tokens.dart';

/// Meaning of a [RivoxBadge].
enum RivoxBadgeVariant {
  /// Brand emphasis ("New", "Pro").
  primary,

  /// Neutral label.
  secondary,

  /// Quiet label with a border.
  outline,

  /// Error or danger ("Failed", "Overdue").
  destructive,

  /// Positive state ("Done", "Active", "+20%").
  success,

  /// Needs attention ("Due soon", "Low quota").
  warning,

  /// Informational ("Beta", "Offline").
  info,
}

/// A small pill that labels a state or a count.
///
/// Use it for statuses instead of a coloured `Text` or a hand-built rounded
/// container: the colour pair comes from the theme (so it is correct in light
/// and dark) and contrast is guaranteed.
class RivoxBadge extends StatelessWidget {
  const RivoxBadge(
    this.label, {
    super.key,
    this.variant = RivoxBadgeVariant.secondary,
    this.icon,
  });

  final String label;
  final RivoxBadgeVariant variant;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final status = context.rivoxColors;

    final (bg, fg, border) = switch (variant) {
      RivoxBadgeVariant.primary => (
        scheme.primaryContainer,
        scheme.onPrimaryContainer,
        null,
      ),
      RivoxBadgeVariant.secondary => (
        scheme.secondaryContainer,
        scheme.onSecondaryContainer,
        null,
      ),
      RivoxBadgeVariant.outline => (
        Colors.transparent,
        scheme.onSurface,
        scheme.outline,
      ),
      RivoxBadgeVariant.destructive => (
        scheme.errorContainer,
        scheme.onErrorContainer,
        null,
      ),
      RivoxBadgeVariant.success => (
        status.successContainer,
        status.onSuccessContainer,
        null,
      ),
      RivoxBadgeVariant.warning => (
        status.warningContainer,
        status.onWarningContainer,
        null,
      ),
      RivoxBadgeVariant.info => (
        status.infoContainer,
        status.onInfoContainer,
        null,
      ),
    };

    return Container(
      constraints: const BoxConstraints(minHeight: RivoxSize.badge),
      padding: const EdgeInsets.symmetric(
        horizontal: RivoxSpace.sm,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: RivoxRadius.fullAll,
        border: border == null ? null : Border.all(color: border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: fg),
            const SizedBox(width: RivoxSpace.xs),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelMedium?.copyWith(color: fg),
            ),
          ),
        ],
      ),
    );
  }
}
