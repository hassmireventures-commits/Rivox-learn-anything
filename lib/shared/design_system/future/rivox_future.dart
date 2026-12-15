import 'package:flutter/material.dart';

import '../../../core/theme/rivox_colors.dart';
import '../../../core/theme/rivox_tokens.dart';

/// Clean Material 3 surface helpers and components for Rivox screens.
///
/// Everything here reads the active [ColorScheme] (which follows the user's
/// palette from Settings and light or dark mode) and [RivoxRadius] tokens,
/// with zero artificial multi-stop gradients or heavy drop shadows.
abstract final class RivoxFuture {
  // Shape scale aligned with Material 3 cards and tiles (dp).
  static const double radiusFeature = RivoxRadius.lg;
  static const double radiusCard = RivoxRadius.lg;
  static const double radiusTile = RivoxRadius.md;

  /// Foreground colour for legacy dark-bar callers.
  static const Color onBar = Color(0xFFFFFFFF);

  /// Neutral scrim token kept for backward-compatible callers.
  static const Color scrim = Color(0x66000000);

  /// Shifts [c] around the hue wheel and sets saturation and lightness.
  static Color shift(
    Color c, {
    double hue = 0,
    double? saturation,
    double? lightness,
  }) {
    final hsl = HSLColor.fromColor(c);
    return hsl
        .withHue((hsl.hue + hue) % 360)
        .withSaturation((saturation ?? hsl.saturation).clamp(0.0, 1.0))
        .withLightness((lightness ?? hsl.lightness).clamp(0.0, 1.0))
        .toColor();
  }

  /// Solid Material 3 surface background helper (kept as a [LinearGradient]
  /// signature for backward compatibility without gradient washes).
  static LinearGradient page(ColorScheme s) => LinearGradient(
    colors: [s.surface, s.surface],
  );

  /// Flat Material 3 tonal surface for standard cards.
  static Color glass(ColorScheme s) =>
      s.brightness == Brightness.dark ? s.surfaceContainer : s.surfaceContainerLow;

  /// Subtle Material 3 tonal surface for the single featured card on a screen.
  static Color featuredSurface(ColorScheme s) {
    final dark = s.brightness == Brightness.dark;
    return Color.alphaBlend(
      s.primary.withValues(alpha: dark ? 0.10 : 0.04),
      s.surfaceContainerLowest,
    );
  }

  /// Crisp 1dp hairline border around cards.
  static Color glassEdge(ColorScheme s) =>
      s.outlineVariant.withValues(alpha: 0.6);

  /// Border colour for featured cards.
  static Color featuredEdge(ColorScheme s) =>
      s.primary.withValues(alpha: 0.22);

  /// Material 3 uses tonal surfaces for depth instead of drop shadows.
  static List<BoxShadow> shadow(ColorScheme s, {double strength = 1}) =>
      const [];
}

/// A clean flat Material 3 tonal card with a crisp 1dp hairline border and
/// zero drop shadow. Optionally tappable.
class GlassSurfaceCard extends StatelessWidget {
  const GlassSurfaceCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.radius = RivoxFuture.radiusCard,
    this.featured = false,
    this.onTap,
    this.semanticsLabel,
    this.clip = true,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;

  /// The hero treatment: a subtle primary-tinted tonal surface instead of the
  /// standard container fill.
  final bool featured;
  final VoidCallback? onTap;
  final String? semanticsLabel;
  final bool clip;

  @override
  Widget build(BuildContext context) {
    final s = Theme.of(context).colorScheme;
    final shape = radius == RivoxRadius.lg
        ? RivoxRadius.lgAll
        : BorderRadius.all(Radius.circular(radius));
    final decorated = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: shape,
        color: featured
            ? RivoxFuture.featuredSurface(s)
            : RivoxFuture.glass(s),
        border: Border.all(
          color: featured
              ? RivoxFuture.featuredEdge(s)
              : RivoxFuture.glassEdge(s),
        ),
      ),
      child: ClipRRect(
        borderRadius: shape,
        clipBehavior: clip ? Clip.antiAlias : Clip.none,
        child: Material(
          type: MaterialType.transparency,
          child: onTap == null
              ? Padding(padding: padding, child: child)
              : InkWell(
                  onTap: onTap,
                  child: Padding(padding: padding, child: child),
                ),
        ),
      ),
    );
    if (onTap == null) return decorated;
    return Semantics(
      button: true,
      label: semanticsLabel,
      excludeSemantics: semanticsLabel != null,
      onTap: onTap,
      child: decorated,
    );
  }
}

/// The primary call to action: a solid Material 3 pill button (`primary` /
/// `onPrimary`) with press scale feedback and standard disabled tokens.
class GradientPrimaryButton extends StatefulWidget {
  const GradientPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.expand = true,
  });

  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final bool expand;

  @override
  State<GradientPrimaryButton> createState() => _GradientPrimaryButtonState();
}

class _GradientPrimaryButtonState extends State<GradientPrimaryButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = theme.colorScheme;
    final enabled = widget.onPressed != null;
    final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final bg = enabled ? s.primary : s.onSurface.withValues(alpha: 0.12);
    final fg = enabled ? s.onPrimary : s.onSurface.withValues(alpha: 0.38);

    final content = Row(
      mainAxisSize: widget.expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (widget.icon != null) ...[
          Icon(widget.icon, color: fg, size: 22),
          const SizedBox(width: RivoxSpace.sm),
        ],
        Flexible(
          child: Text(
            widget.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleMedium?.copyWith(
              color: fg,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
    return Semantics(
      button: true,
      enabled: enabled,
      label: widget.label,
      excludeSemantics: true,
      onTap: widget.onPressed,
      child: AnimatedScale(
        scale: _pressed && !reduce ? 0.97 : 1,
        duration: const Duration(milliseconds: 90),
        child: Material(
          color: bg,
          borderRadius: RivoxRadius.fullAll,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            borderRadius: RivoxRadius.fullAll,
            onTap: widget.onPressed,
            onHighlightChanged: enabled
                ? (v) => setState(() => _pressed = v)
                : null,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: 54,
                minWidth: RivoxSize.minTapTarget,
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: RivoxSpace.xl,
                  vertical: RivoxSpace.md,
                ),
                child: content,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// An upright Material 3 tonal icon tile (`primaryContainer` /
/// `onPrimaryContainer`) with an optional status badge for real state.
class RivoxIllustration extends StatelessWidget {
  const RivoxIllustration({
    super.key,
    required this.icon,
    this.size = 120,
    this.badge,
    this.tilt = 0,
  });

  final IconData icon;
  final double size;

  /// Small badge in the lower right corner, for example a check mark.
  final IconData? badge;

  /// Kept for constructor compatibility; tiles are always upright in M3.
  final double tilt;

  @override
  Widget build(BuildContext context) {
    final s = Theme.of(context).colorScheme;
    final tile = size * 0.82;
    return SizedBox(
      width: size,
      height: size,
      child: ExcludeSemantics(
        child: Stack(
          alignment: Alignment.center,
          clipBehavior: Clip.none,
          children: [
            Container(
              width: tile,
              height: tile,
              decoration: BoxDecoration(
                color: s.primaryContainer,
                borderRadius: RivoxRadius.mdAll,
              ),
              child: Icon(
                icon,
                size: tile * 0.48,
                color: s.onPrimaryContainer,
              ),
            ),
            if (badge != null)
              Positioned(
                right: size * 0.04,
                bottom: size * 0.04,
                child: Container(
                  width: size * 0.30,
                  height: size * 0.30,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color:
                        Theme.of(context).extension<RivoxColors>()?.success ??
                        s.tertiary,
                    border: Border.all(color: s.surface, width: 2),
                  ),
                  child: Icon(
                    badge,
                    size: size * 0.18,
                    color:
                        Theme.of(context).extension<RivoxColors>()?.onSuccess ??
                        s.onTertiary,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// The Rivox brand mark drawn in code: a rounded, stylised "R" made of two
/// strokes (the bowl and the leg).
class RivoxMark extends StatelessWidget {
  const RivoxMark({super.key, this.size = 36, this.color});

  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final resolvedColor = color ?? Theme.of(context).colorScheme.primary;
    return ExcludeSemantics(
      child: CustomPaint(
        size: Size.square(size),
        painter: _RivoxMarkPainter(resolvedColor),
      ),
    );
  }
}

class _RivoxMarkPainter extends CustomPainter {
  const _RivoxMarkPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.15
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // Bowl: starts at the top left, runs right, curves round and returns.
    final bowl = Path()
      ..moveTo(w * 0.24, h * 0.80)
      ..lineTo(w * 0.24, h * 0.20)
      ..lineTo(w * 0.52, h * 0.20)
      ..cubicTo(w * 0.84, h * 0.20, w * 0.84, h * 0.57, w * 0.52, h * 0.57)
      ..lineTo(w * 0.24, h * 0.57);
    // Leg: a diagonal from the bowl to the bottom right.
    final leg = Path()
      ..moveTo(w * 0.50, h * 0.58)
      ..lineTo(w * 0.80, h * 0.82);
    canvas.drawPath(bowl, paint);
    canvas.drawPath(leg, paint);
  }

  @override
  bool shouldRepaint(_RivoxMarkPainter old) => old.color != color;
}
