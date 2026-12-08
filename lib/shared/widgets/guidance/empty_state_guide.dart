import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/guidance/guidance_controller.dart';
import '../../../core/locale/app_localizations_ext.dart';
import '../../../core/theme/rivox_tokens.dart';

class EmptyStateGuide extends ConsumerWidget {
  const EmptyStateGuide({
    super.key,
    required this.hintId,
    required this.icon,
    required this.title,
    required this.body,
    this.actionLabel,
    this.onAction,
  });

  final String hintId;
  final IconData icon;
  final String title;
  final String body;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dismissed = ref
        .watch(guidanceControllerProvider)
        .dismissedHintIds
        .contains(hintId);
    if (dismissed) {
      return _bodyOnly(context);
    }

    return Container(
      padding: const EdgeInsets.all(RivoxSpace.lg),
      decoration: BoxDecoration(
        borderRadius: RivoxRadius.lgAll,
        color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.06),
        border: Border.all(
          color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.15),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: Theme.of(context).colorScheme.primary),
              const SizedBox(width: RivoxSpace.sm),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              IconButton(
                tooltip: context.l10n.commonDismiss,
                icon: const Icon(Icons.close_rounded, size: 18),
                onPressed: () => ref
                    .read(guidanceControllerProvider.notifier)
                    .dismissHint(hintId),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            body,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: 12),
            OutlinedButton(onPressed: onAction, child: Text(actionLabel!)),
          ],
        ],
      ),
    );
  }

  Widget _bodyOnly(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          size: 48,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
        const SizedBox(height: 8),
        Text(title, style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 4),
        Text(
          body,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        if (actionLabel != null && onAction != null) ...[
          const SizedBox(height: 10),
          OutlinedButton(onPressed: onAction, child: Text(actionLabel!)),
        ],
      ],
    );
  }
}
