import 'package:flutter/material.dart';

import '../../../core/theme/rivox_colors.dart';

/// "Rivox Future": the premium, gradient-led look of the Home screen, built on
/// Material 3.
///
/// Everything here is derived from the active [ColorScheme] (which follows the
/// user's palette from Settings and light or dark mode), never from fixed hex
/// values, so a palette change recolours the whole look. The default Indigo
/// palette produces the cyan to blue to violet header of the design reference.
abstract final class RivoxFuture {
  // Shape scale for this look (dp).
  static const double radiusFeature = 30;
  static const double radiusCard = 24;
  static const double radiusTile = 18;

  /// Text and icon colour on the gradient, in light and dark mode.
  static const Color onBar = Color(0xFFFFFFFF);

  /// Dark veil behind small status text on the gradient (the AI status pill).
  static const Color scrim = Color(0x66000000);

  /// Moves [c] around the hue wheel and sets saturation and lightness.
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

  static bool _isNeutral(ColorScheme s) =>
      HSLColor.fromColor(s.primary).saturation < 0.12;

  /// Darkens [c] until white text on it reaches [minRatio] (WCAG contrast).
  static Color _withWhiteContrast(Color c, double minRatio) {
    var hsl = HSLColor.fromColor(c);
    while (hsl.lightness > 0.12 &&
        1.05 / (hsl.toColor().computeLuminance() + 0.05) < minRatio) {
      hsl = hsl.withLightness(hsl.lightness - 0.01);
    }
    return hsl.toColor();
  }

  /// The three stops of the brand gradient, left to right: an analogous cool
  /// stop, the palette's own colour, and a warmer stop. Every stop is darkened,
  /// if needed, until white text on it is at least 5.5:1, for any palette. Hues
  /// are kept out of the green band (below 168) so no palette reads as a
  /// success colour.
  static List<Color> headerStops(ColorScheme s) {
    final dark = s.brightness == Brightness.dark;
    if (_isNeutral(s)) {
      return [
        _withWhiteContrast(
          shift(s.primary, lightness: dark ? 0.30 : 0.36),
          5.6,
        ),
        _withWhiteContrast(
          shift(s.primary, lightness: dark ? 0.26 : 0.30),
          5.6,
        ),
        _withWhiteContrast(
          shift(s.primary, lightness: dark ? 0.22 : 0.24),
          5.6,
        ),
      ];
    }
    final base = HSLColor.fromColor(s.primary);
    final sat = (dark ? 0.85 : 1.0) * base.saturation.clamp(0.55, 0.92);
    double offset(double want) {
      final hue = (base.hue + want) % 360;
      // Keep warm and cool neighbours of Teal-like hues out of green.
      if (base.hue >= 168 && hue < 168) return 168 - base.hue;
      return want;
    }

    // Cool cyan-leaning stop, the palette colour, then a violet-leaning stop:
    // for Indigo this reads cyan to blue to violet.
    final lights = dark ? [0.30, 0.34, 0.36] : [0.34, 0.41, 0.45];
    final hues = [
      offset(dark ? -50 : -52),
      offset(dark ? -12 : -14),
      dark ? 28.0 : 24.0,
    ];
    return [
      for (var i = 0; i < 3; i++)
        _withWhiteContrast(
          shift(s.primary, hue: hues[i], saturation: sat, lightness: lights[i]),
          5.6,
        ),
    ];
  }

  static LinearGradient header(ColorScheme s) => LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: headerStops(s),
  );

  /// The Start button: the brand gradient, brighter than the header.
  static LinearGradient cta(ColorScheme s) {
    final stops = headerStops(s);
    return LinearGradient(colors: [stops.first, stops[1], stops.last]);
  }

  /// A page background with a faint cool-to-warm wash instead of one flat tone.
  static LinearGradient page(ColorScheme s) {
    final dark = s.brightness == Brightness.dark;
    return LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        s.surface,
        Color.alphaBlend(
          s.primary.withValues(alpha: dark ? 0.06 : 0.05),
          s.surface,
        ),
      ],
    );
  }

  /// Fill for the large feature card: a soft pastel wash of the palette.
  static LinearGradient featureFill(ColorScheme s) {
    final dark = s.brightness == Brightness.dark;
    final a = shift(s.primary, hue: -30);
    final b = shift(s.primary, hue: 30);
    return LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        Color.alphaBlend(a.withValues(alpha: dark ? 0.22 : 0.16), s.surface),
        Color.alphaBlend(
          s.primary.withValues(alpha: dark ? 0.16 : 0.10),
          s.surface,
        ),
        Color.alphaBlend(b.withValues(alpha: dark ? 0.26 : 0.20), s.surface),
      ],
    );
  }

  /// Solid translucent surface for standard cards.
  static Color glass(ColorScheme s) {
    final dark = s.brightness == Brightness.dark;
    return Color.alphaBlend(
      s.primary.withValues(alpha: dark ? 0.07 : 0.035),
      dark ? s.surfaceContainerLow : s.surfaceContainerLowest,
    );
  }

  /// Hairline around glass: a hint, not a border.
  static Color glassEdge(ColorScheme s) => s.brightness == Brightness.dark
      ? s.onSurface.withValues(alpha: 0.08)
      : s.primary.withValues(alpha: 0.10);

  /// Soft ambient shadow in the palette's own hue.
  static List<BoxShadow> shadow(ColorScheme s, {double strength = 1}) {
    final dark = s.brightness == Brightness.dark;
    return [
      BoxShadow(
        color: s.primary.withValues(alpha: (dark ? 0.20 : 0.14) * strength),
        blurRadius: 28,
        offset: const Offset(0, 12),
      ),
      BoxShadow(
        color: s.shadow.withValues(alpha: (dark ? 0.30 : 0.05) * strength),
        blurRadius: 6,
        offset: const Offset(0, 2),
      ),
    ];
  }
}

/// A large rounded surface with the soft glass look: a gradient or tinted
/// fill, a hairline edge and an ambient shadow. Optionally tappable.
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

  /// The hero treatment: a pastel gradient wash instead of the plain glass fill.
  final bool featured;
  final VoidCallback? onTap;
  final String? semanticsLabel;
  final bool clip;

  @override
  Widget build(BuildContext context) {
    final s = Theme.of(context).colorScheme;
    final shape = BorderRadius.all(Radius.circular(radius));
    final decorated = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: shape,
        gradient: featured ? RivoxFuture.featureFill(s) : null,
        color: featured ? null : RivoxFuture.glass(s),
        border: Border.all(color: RivoxFuture.glassEdge(s)),
        boxShadow: RivoxFuture.shadow(s, strength: featured ? 1 : 0.6),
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

/// The primary call to action: a pill filled with the brand gradient, with a
/// press animation and a disabled state. White-on-gradient label.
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
    final content = Row(
      mainAxisSize: widget.expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (widget.icon != null) ...[
          Icon(widget.icon, color: RivoxFuture.onBar, size: 24),
          const SizedBox(width: 8),
        ],
        Flexible(
          child: Text(
            widget.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleMedium?.copyWith(
              color: RivoxFuture.onBar,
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
        child: Opacity(
          opacity: enabled ? 1 : 0.55,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: RivoxFuture.cta(s),
              borderRadius: const BorderRadius.all(Radius.circular(999)),
              boxShadow: enabled
                  ? [
                      BoxShadow(
                        color: s.primary.withValues(alpha: 0.35),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ]
                  : null,
            ),
            child: Material(
              type: MaterialType.transparency,
              child: InkWell(
                borderRadius: const BorderRadius.all(Radius.circular(999)),
                onTap: widget.onPressed,
                onHighlightChanged: (v) => setState(() => _pressed = v),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    minHeight: 56,
                    minWidth: 48,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 12,
                    ),
                    child: content,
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

/// A rounded square holding an icon over a soft gradient: the illustration used
/// in cards. The icon comes from the learner's own goal (banking, coding,
/// language and so on), so it is never decorative filler.
class RivoxIllustration extends StatelessWidget {
  const RivoxIllustration({
    super.key,
    required this.icon,
    this.size = 120,
    this.badge,
    this.tilt = -0.14,
  });

  final IconData icon;
  final double size;

  /// Small badge in the lower right corner, for example a check mark.
  final IconData? badge;
  final double tilt;

  @override
  Widget build(BuildContext context) {
    final s = Theme.of(context).colorScheme;
    final stops = RivoxFuture.headerStops(s);
    final tile = size * 0.74;
    return SizedBox(
      width: size,
      height: size,
      child: ExcludeSemantics(
        child: Stack(
          alignment: Alignment.center,
          clipBehavior: Clip.none,
          children: [
            // Glow behind the tile.
            Container(
              width: size * 0.92,
              height: size * 0.92,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    stops[1].withValues(alpha: 0.30),
                    stops[1].withValues(alpha: 0),
                  ],
                ),
              ),
            ),
            // A second, paler tile behind gives the card some depth.
            Transform.translate(
              offset: Offset(-size * 0.10, -size * 0.07),
              child: Transform.rotate(
                angle: -tilt * 1.6,
                child: Container(
                  width: tile * 0.84,
                  height: tile * 0.84,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.all(
                      Radius.circular(tile * 0.24),
                    ),
                    color: stops[1].withValues(alpha: 0.28),
                  ),
                ),
              ),
            ),
            Transform.rotate(
              angle: tilt,
              child: Container(
                width: tile,
                height: tile,
                foregroundDecoration: BoxDecoration(
                  borderRadius: BorderRadius.all(Radius.circular(tile * 0.28)),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.center,
                    colors: [
                      RivoxFuture.onBar.withValues(alpha: 0.30),
                      RivoxFuture.onBar.withValues(alpha: 0),
                    ],
                  ),
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.all(Radius.circular(tile * 0.28)),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color.alphaBlend(
                        s.surface.withValues(alpha: 0.35),
                        stops.first,
                      ),
                      stops.last,
                    ],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: stops[1].withValues(alpha: 0.40),
                      blurRadius: 18,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Icon(icon, size: tile * 0.52, color: RivoxFuture.onBar),
              ),
            ),
            if (badge != null)
              Positioned(
                right: size * 0.06,
                bottom: size * 0.06,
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
/// strokes (the bowl and the leg). It is the same on every screen and every
/// palette, in the colour it is given, so it works at any size on the gradient
/// header, small as the brand mark or large and faint as a watermark.
class RivoxMark extends StatelessWidget {
  const RivoxMark({super.key, this.size = 36, this.color = RivoxFuture.onBar});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: CustomPaint(
        size: Size.square(size),
        painter: _RivoxMarkPainter(color),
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
