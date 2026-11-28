import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers/app_providers.dart';
import '../../core/services/built_in_ai_quota.dart';
import '../../core/services/generation_sizing.dart';
import 'built_in_quota_dialog.dart';

/// One quiet offer per app launch when Built-in generations are used up.
class GenerationLimitReminder {
  GenerationLimitReminder._();

  static bool _scheduled = false;

  static void schedule(BuildContext context, WidgetRef ref) {
    if (_scheduled) return;
    _scheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(_offer(context, ref));
    });
  }

  static Future<void> _offer(BuildContext context, WidgetRef ref) async {
    try {
      final providers = await ref.read(aiProvidersProvider.future);
      final active = GenerationSizing.pickActiveCloudProvider(providers);
      if (!GenerationSizing.isBuiltinProvider(active)) return;
      final snap = await BuiltInAiQuota.instance.load();
      if (snap.canGenerate || !context.mounted) return;
      final watch = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Daily AI limit reached'),
          content: const Text(
            'Watch a short ad for one more generation. You can ignore this.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Not now'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Watch ad'),
            ),
          ],
        ),
      );
      if (watch == true && context.mounted) {
        await showBuiltInQuotaDialog(context);
      }
    } catch (_) {}
  }
}
