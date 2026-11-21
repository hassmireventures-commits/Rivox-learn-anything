import 'package:flutter/material.dart';

import '../../core/theme/rivox_tokens.dart';

/// The top of a card: a title, an optional description and an optional action
/// on the right (a badge, an icon button, a "See all" text button).
///
/// Cards are composed as header, content, footer instead of one undifferentiated
/// block, so spacing and type are the same in every card.
class RivoxCardHeader extends StatelessWidget {
  const RivoxCardHeader({
    super.key,
    required this.title,
    this.description,
    this.leading,
    this.trailing,
  });

  final String title;
  final String? description;

  /// Usually a `TonalIcon`.
  final Widget? leading;

  /// Usually a `RivoxBadge` or `RivoxIconButton`.
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (leading != null) ...[
          leading!,
          const SizedBox(width: RivoxSpace.md),
        ],
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: theme.textTheme.titleMedium),
              if (description != null) ...[
                const SizedBox(height: RivoxSpace.xs),
                Text(
                  description!,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ],
          ),
        ),
        if (trailing != null) ...[
          const SizedBox(width: RivoxSpace.sm),
          trailing!,
        ],
      ],
    );
  }
}
