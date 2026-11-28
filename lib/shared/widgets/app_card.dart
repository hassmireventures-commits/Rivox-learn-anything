import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../design_system/future/rivox_future.dart';

/// The app's card. By default it is the Rivox Future glass card (see
/// `docs/DESIGN_SYSTEM_FUTURE.md`). A card given an explicit [color] (a warning,
/// a status banner) keeps that colour and stays the Material 3 tonal card, so
/// its meaning is not lost; `glass: false` also opts out. Tappable cards get a
/// state-layer ink.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.onTap,
    this.color,
    this.margin,
    this.semanticsLabel,
    this.glass,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Color? color;
  final EdgeInsetsGeometry? margin;

  /// Accessible label announced by screen readers when [onTap] is provided.
  final String? semanticsLabel;

  /// Forces the glass look (true) or the Material 3 tonal card (false). Left
  /// unset, the card is glass unless it has its own [color].
  final bool? glass;

  @override
  Widget build(BuildContext context) {
    if (glass ?? (color == null)) {
      final glassCard = GlassSurfaceCard(
        padding: padding,
        onTap: onTap,
        semanticsLabel: semanticsLabel,
        child: child,
      );
      return margin == null ? glassCard : Padding(padding: margin!, child: glassCard);
    }
    final cardColor =
        color ?? Theme.of(context).colorScheme.surfaceContainerLow;
    final radius = BorderRadius.circular(AppTheme.cardRadius);

    final Widget card = Material(
      color: cardColor,
      borderRadius: radius,
      clipBehavior: Clip.antiAlias,
      elevation: 0,
      child: onTap == null
          ? Padding(padding: padding, child: child)
          : InkWell(
              onTap: onTap,
              child: Padding(padding: padding, child: child),
            ),
    );

    final Widget framed = margin == null
        ? card
        : Padding(padding: margin!, child: card);
    if (onTap == null) return framed;
    return Semantics(button: true, label: semanticsLabel, child: framed);
  }
}
