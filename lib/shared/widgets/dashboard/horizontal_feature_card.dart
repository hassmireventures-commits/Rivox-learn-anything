import 'package:flutter/material.dart';

import '../../../core/theme/rivox_tokens.dart';

enum HorizontalFeatureCardVariant { primary, secondary }

/// Horizontal discovery card using clean Material 3 tonal surfaces.
class HorizontalFeatureCard extends StatelessWidget {
  const HorizontalFeatureCard({
    super.key,
    required this.title,
    this.subtitle,
    this.pillLabel,
    this.width = 260,
    this.height = 200,
    this.variant = HorizontalFeatureCardVariant.primary,
    this.gradient,
    this.accentIndex = 0,
    this.leading,
    this.onTap,
    this.footer,
  });

  final String title;
  final String? subtitle;
  final String? pillLabel;
  final double width;
  final double height;
  final HorizontalFeatureCardVariant variant;

  /// Kept for constructor compatibility; cards use Material 3 tonal surfaces.
  final Gradient? gradient;
  final int accentIndex;
  final Widget? leading;
  final VoidCallback? onTap;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isPrimary = variant == HorizontalFeatureCardVariant.primary;
    final bg = isPrimary
        ? scheme.primaryContainer
        : scheme.surfaceContainerLow;
    final titleColor = isPrimary
        ? scheme.onPrimaryContainer
        : scheme.onSurface;
    final subtitleColor = isPrimary
        ? scheme.onPrimaryContainer.withValues(alpha: 0.85)
        : scheme.onSurfaceVariant;

    final content = Padding(
      padding: const EdgeInsets.all(RivoxSpace.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ?leading,
          const Spacer(),
          Text(
            title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleMedium?.copyWith(
              color: titleColor,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: RivoxSpace.xs),
            Text(
              subtitle!,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: subtitleColor,
              ),
            ),
          ],
          if (pillLabel != null) ...[
            const SizedBox(height: RivoxSpace.sm),
            _CountPill(label: pillLabel!, isPrimary: isPrimary),
          ],
          if (footer != null) ...[const SizedBox(height: RivoxSpace.sm), footer!],
        ],
      ),
    );

    final card = SizedBox(
      width: width,
      height: height,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: bg,
          borderRadius: RivoxRadius.lgAll,
          border: Border.all(
            color: scheme.outlineVariant.withValues(alpha: 0.6),
          ),
        ),
        child: ClipRRect(
          borderRadius: RivoxRadius.lgAll,
          child: Material(
            type: MaterialType.transparency,
            child: onTap == null
                ? content
                : InkWell(
                    onTap: onTap,
                    borderRadius: RivoxRadius.lgAll,
                    child: content,
                  ),
          ),
        ),
      ),
    );

    return card;
  }
}

class _CountPill extends StatelessWidget {
  const _CountPill({required this.label, required this.isPrimary});

  final String label;
  final bool isPrimary;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final bg = isPrimary
        ? scheme.surfaceContainerLowest.withValues(alpha: 0.72)
        : scheme.secondaryContainer;
    final fg = isPrimary ? scheme.onSurface : scheme.onSecondaryContainer;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: RivoxRadius.fullAll,
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: theme.textTheme.labelSmall?.copyWith(
          color: fg,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
