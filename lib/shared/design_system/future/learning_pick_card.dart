import 'package:flutter/material.dart';

import 'rivox_future.dart';

/// A learning item on Home (quiz of the day, today's learning pick): a soft
/// glass card with an illustration on the left, a title and description, and a
/// round arrow on the right. Tappable when [onTap] is set; shows a spinner in
/// place of the arrow while [busy].
class LearningPickCard extends StatelessWidget {
  const LearningPickCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    this.badge,
    this.onTap,
    this.busy = false,
    this.trailingIcon = Icons.arrow_forward_rounded,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final IconData? badge;
  final VoidCallback? onTap;
  final bool busy;
  final IconData trailingIcon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = theme.colorScheme;
    return GlassSurfaceCard(
      onTap: onTap,
      semanticsLabel: '$title. $subtitle',
      padding: const EdgeInsetsDirectional.fromSTEB(12, 12, 16, 12),
      child: Row(
        children: [
          RivoxIllustration(icon: icon, size: 84, badge: badge, tilt: -0.1),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: s.onSurface,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: s.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          if (busy)
            const SizedBox(
              width: 32,
              height: 32,
              child: Padding(
                padding: EdgeInsets.all(4),
                child: CircularProgressIndicator(strokeWidth: 2.5),
              ),
            )
          else if (onTap != null)
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: s.primary.withValues(alpha: 0.12),
              ),
              child: Icon(trailingIcon, size: 20, color: s.primary),
            ),
        ],
      ),
    );
  }
}
