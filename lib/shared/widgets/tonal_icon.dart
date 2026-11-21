import 'package:flutter/material.dart';

import '../../core/theme/rivox_colors.dart';

/// Which tonal pair from the colour scheme a [TonalIcon] uses. Rotating through
/// primary, secondary and info gives lists colour while every pair stays a
/// matched container and on-container colour (so contrast holds in dark mode).
enum TonalTone { primary, secondary, tertiary, info, error }

/// A Material 3 icon badge: the icon on a rounded tonal container.
class TonalIcon extends StatelessWidget {
  const TonalIcon(
    this.icon, {
    super.key,
    this.tone = TonalTone.primary,
    this.size = 44,
  });

  final IconData icon;
  final TonalTone tone;
  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final status = context.rivoxColors;
    final (bg, fg) = switch (tone) {
      TonalTone.primary => (scheme.primaryContainer, scheme.onPrimaryContainer),
      TonalTone.secondary => (
        scheme.secondaryContainer,
        scheme.onSecondaryContainer,
      ),
      TonalTone.tertiary => (
        scheme.tertiaryContainer,
        scheme.onTertiaryContainer,
      ),
      TonalTone.info => (status.infoContainer, status.onInfoContainer),
      TonalTone.error => (scheme.errorContainer, scheme.onErrorContainer),
    };
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(size / 3),
        ),
        child: Icon(icon, color: fg, size: size * 0.5),
      ),
    );
  }
}
