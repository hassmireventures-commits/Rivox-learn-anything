import 'package:flutter/material.dart';

/// The colour palettes a user can choose in Settings.
///
/// Each palette is one brand hue, the way the colour themes in the reference
/// design system are (blue, indigo, violet and so on). The seed is
/// that theme's colour at the 600 step. Palettes whose hue is close to the
/// status colours (red, orange, yellow, green) are deliberately not offered, so
/// a primary action is never mistaken for an error or a success. The reasoning
/// is in `docs/designs/rivox_palette_picker.md` section 4.
enum RivoxPalette {
  /// The current brand colour. Default for everyone.
  indigo('indigo', Color(0xFF4F46E5)),
  blue('blue', Color(0xFF2563EB)),
  sky('sky', Color(0xFF0284C7)),
  violet('violet', Color(0xFF7C3AED)),
  fuchsia('fuchsia', Color(0xFFC026D3)),
  teal('teal', Color(0xFF0D9488)),

  /// A calm neutral option (the reference design system's zinc base colour),
  /// for people who want the app without a brand hue. It has no hue, so it can
  /// never be mistaken for a status colour.
  graphite('graphite', Color(0xFF52525B));

  const RivoxPalette(this.id, this.seed);

  /// Stable identifier written to storage. Never change an existing id.
  final String id;

  /// Seed of the generated [ColorScheme]. The Settings swatch draws the scheme's primary container, which keeps this hue.
  final Color seed;

  static const RivoxPalette defaultPalette = RivoxPalette.indigo;

  /// The palette for a stored [id]; anything unknown or missing is the default.
  static RivoxPalette fromId(String? id) {
    for (final palette in values) {
      if (palette.id == id) return palette;
    }
    return defaultPalette;
  }

  /// The Material 3 colour scheme for this palette. The `content` variant keeps
  /// the seed's hue in every container (ADR 0003). No role overrides.
  ColorScheme scheme(Brightness brightness) => ColorScheme.fromSeed(
    seedColor: seed,
    brightness: brightness,
    dynamicSchemeVariant: DynamicSchemeVariant.content,
  );
}
