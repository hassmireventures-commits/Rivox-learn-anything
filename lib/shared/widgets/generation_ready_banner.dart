import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers/app_providers.dart';
import '../../core/router/app_navigation.dart';
import '../../core/router/app_router.dart';
import '../../core/services/generation_job_service.dart';
import '../../core/theme/rivox_tokens.dart';

/// Global, always-visible "your quiz/path is ready" indicator, the companion
/// to [GenerationTopBanner]. Shown whenever a job finished successfully while
/// the user was away from wherever it started (`!uiAttached`).
class GenerationReadyBanner extends ConsumerWidget {
  const GenerationReadyBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final job = ref.watch(generationJobServiceProvider);
    final show =
        !job.isRunning &&
        !job.uiAttached &&
        !job.userCancelled &&
        job.successRoute != null;

    final label = switch (job.kind) {
      GenerationJobKind.path => 'Learning path ready, tap to open',
      GenerationJobKind.quiz => 'Quiz ready, tap to open',
      _ => 'Ready, tap to open',
    };

    return IgnorePointer(
      ignoring: !show,
      child: SafeArea(
        bottom: false,
        child: Align(
          alignment: Alignment.topCenter,
          child: AnimatedSlide(
            duration: const Duration(milliseconds: 280),
            curve: Curves.easeOutCubic,
            offset: show ? Offset.zero : const Offset(0, -1.4),
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 200),
              opacity: show ? 1 : 0,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  RivoxSpace.md,
                  RivoxSpace.sm,
                  RivoxSpace.md,
                  0,
                ),
                child: Material(
                  color: scheme.primaryContainer,
                  borderRadius: RivoxRadius.mdAll,
                  clipBehavior: Clip.antiAlias,
                  elevation: 0,
                  child: InkWell(
                    borderRadius: RivoxRadius.mdAll,
                    onTap: show
                        ? () async {
                            final route = job.successRoute;
                            job.clearTerminalState();
                            if (route == null) return;
                            try {
                              // Use the raw router directly (same mechanism
                              // notification taps already rely on
                              // successfully) rather than context.push from
                              // this above-the-router overlay context.
                              final needsShell =
                                  route.startsWith('/quiz/') ||
                                  route.startsWith('/paths/');
                              if (needsShell) {
                                appRouter.go('/dashboard');
                                await Future<void>.delayed(Duration.zero);
                              }
                              openAppRouteWithRouter(appRouter, route);
                            } catch (e) {
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text("Couldn't open that: $e"),
                                  ),
                                );
                              }
                            }
                          }
                        : null,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: RivoxSpace.md,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: RivoxRadius.mdAll,
                        border: Border.all(
                          color: scheme.outlineVariant.withValues(alpha: 0.6),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.check_circle_rounded,
                            size: 18,
                            color: scheme.onPrimaryContainer,
                          ),
                          const SizedBox(width: 10),
                          Flexible(
                            child: Text(
                              label,
                              style: theme.textTheme.labelLarge?.copyWith(
                                color: scheme.onPrimaryContainer,
                                fontWeight: FontWeight.w600,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Semantics(
                            button: true,
                            label: 'Dismiss',
                            child: InkWell(
                              borderRadius: RivoxRadius.fullAll,
                              onTap: show
                                  ? () => job.clearTerminalState()
                                  : null,
                              child: Padding(
                                padding: const EdgeInsets.all(RivoxSpace.xs),
                                child: Icon(
                                  Icons.close_rounded,
                                  size: 16,
                                  color: scheme.onPrimaryContainer,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
