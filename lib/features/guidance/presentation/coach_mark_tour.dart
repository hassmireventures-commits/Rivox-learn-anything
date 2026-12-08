import 'package:flutter/material.dart';
import 'package:tutorial_coach_mark/tutorial_coach_mark.dart';

import '../../../core/guidance/tour_steps.dart';
import '../../../core/theme/rivox_tokens.dart';

void startCoachMarkTour(
  BuildContext context, {
  required List<TourStepDefinition> steps,
  required VoidCallback onComplete,
  VoidCallback? onSkip,
}) {
  if (steps.isEmpty) return;

  final targets = steps
      .map(
        (s) => TargetFocus(
          identify: s.title,
          keyTarget: s.targetKey,
          alignSkip: Alignment.topRight,
          enableOverlayTab: true,
          contents: [
            TargetContent(
              align: s.align,
              builder: (context, controller) {
                final theme = Theme.of(context);
                final scheme = theme.colorScheme;
                return Container(
                  padding: const EdgeInsets.all(RivoxSpace.lg),
                  margin: const EdgeInsets.symmetric(horizontal: RivoxSpace.lg),
                  decoration: BoxDecoration(
                    color: scheme.inverseSurface,
                    borderRadius: RivoxRadius.lgAll,
                    boxShadow: [
                      BoxShadow(
                        color: scheme.shadow.withValues(alpha: 0.16),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        s.title,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: scheme.onInverseSurface,
                        ),
                      ),
                      const SizedBox(height: RivoxSpace.sm),
                      Text(
                        s.description,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onInverseSurface,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      )
      .toList();

  TutorialCoachMark(
    targets: targets,
    colorShadow: Colors.black,
    opacityShadow: 0.78,
    textSkip: MaterialLocalizations.of(context).okButtonLabel,
    onFinish: () {
      onComplete();
      return true;
    },
    onSkip: () {
      onSkip?.call();
      onComplete();
      return true;
    },
  ).show(context: context);
}
