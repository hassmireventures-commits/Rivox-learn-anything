import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/locale/app_localizations_ext.dart';
import '../../core/providers/app_providers.dart';
import '../../core/theme/rivox_tokens.dart';

/// Global, always-visible indicator shown on top of every screen while a
/// generation job is running in the background (i.e. the user navigated
/// away from the screen that started it), so they are never tempted to
/// start another generation without realising one is already in flight.
class GenerationTopBanner extends ConsumerStatefulWidget {
  const GenerationTopBanner({super.key});

  @override
  ConsumerState<GenerationTopBanner> createState() =>
      _GenerationTopBannerState();
}

class _GenerationTopBannerState extends ConsumerState<GenerationTopBanner>
    with SingleTickerProviderStateMixin {
  late final AnimationController _spin = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 2),
  )..repeat();

  @override
  void dispose() {
    _spin.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final job = ref.watch(generationJobServiceProvider);
    final show = job.isRunning && !job.uiAttached;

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
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: scheme.secondaryContainer,
                    borderRadius: RivoxRadius.mdAll,
                    border: Border.all(
                      color: scheme.outlineVariant.withValues(alpha: 0.6),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: RivoxSpace.md,
                      vertical: 10,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (reduce)
                          Icon(
                            Icons.autorenew_rounded,
                            size: 16,
                            color: scheme.onSecondaryContainer,
                          )
                        else
                          AnimatedBuilder(
                            animation: _spin,
                            builder: (context, child) => Transform.rotate(
                              angle: _spin.value * 2 * math.pi,
                              child: child,
                            ),
                            child: Icon(
                              Icons.autorenew_rounded,
                              size: 16,
                              color: scheme.onSecondaryContainer,
                            ),
                          ),
                        const SizedBox(width: 10),
                        Flexible(
                          child: Text(
                            context.l10n.generationInProgressStrip,
                            style: theme.textTheme.labelLarge?.copyWith(
                              color: scheme.onSecondaryContainer,
                              fontWeight: FontWeight.w600,
                            ),
                            overflow: TextOverflow.ellipsis,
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
    );
  }
}
