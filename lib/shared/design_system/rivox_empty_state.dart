import 'package:flutter/material.dart';

import '../../core/theme/rivox_tokens.dart';
import '../widgets/tonal_icon.dart';

/// The standard "nothing here yet" state: an icon tile, a title, a short
/// explanation and, optionally, the action that fixes it.
///
/// Every list or screen that can be empty should use this, so empty states look
/// and read the same everywhere and always say what to do next.
class RivoxEmptyState extends StatelessWidget {
  const RivoxEmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.description,
    this.action,
    this.tone = TonalTone.primary,
  });

  final IconData icon;
  final String title;
  final String? description;

  /// Usually a [RivoxButton] (`variant: tonal` or `filled`).
  final Widget? action;
  final TonalTone tone;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: Padding(
          padding: const EdgeInsets.all(RivoxSpace.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TonalIcon(icon, tone: tone, size: 64),
              const SizedBox(height: RivoxSpace.lg),
              Semantics(
                header: true,
                child: Text(
                  title,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleMedium,
                ),
              ),
              if (description != null) ...[
                const SizedBox(height: RivoxSpace.sm),
                Text(
                  description!,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
              if (action != null) ...[
                const SizedBox(height: RivoxSpace.xl),
                action!,
              ],
            ],
          ),
        ),
      ),
    );
  }
}
