import 'package:flutter/material.dart';

/// Status colours that Material's [ColorScheme] does not provide: success,
/// warning and info.
///
/// Each follows the `name` / `onName` convention (the container colour is for
/// backgrounds, the on-colour is for text and icons on it), plus a stronger
/// solid pair. Values were generated from Google's green, amber and blue,
/// harmonised toward indigo once (hue shifted at most 15 degrees; they stay fixed under every user palette) and
/// expanded into tonal palettes, the same method Material uses for custom
/// colours. Every text pair is at least 6.4:1 contrast (WCAG AA needs 4.5:1).
///
/// Use these instead of raw greens and oranges:
/// ```dart
/// final status = context.rivoxColors;
/// Container(color: status.successContainer, child: Text('Saved',
///     style: TextStyle(color: status.onSuccessContainer)));
/// ```
@immutable
class RivoxColors extends ThemeExtension<RivoxColors> {
  const RivoxColors({
    required this.success,
    required this.onSuccess,
    required this.successContainer,
    required this.onSuccessContainer,
    required this.warning,
    required this.onWarning,
    required this.warningContainer,
    required this.onWarningContainer,
    required this.info,
    required this.onInfo,
    required this.infoContainer,
    required this.onInfoContainer,
  });

  final Color success;
  final Color onSuccess;
  final Color successContainer;
  final Color onSuccessContainer;
  final Color warning;
  final Color onWarning;
  final Color warningContainer;
  final Color onWarningContainer;
  final Color info;
  final Color onInfo;
  final Color infoContainer;
  final Color onInfoContainer;

  static const RivoxColors light = RivoxColors(
    success: Color(0xFF006C49),
    onSuccess: Color(0xFFFFFFFF),
    successContainer: Color(0xFF8CF7C3),
    onSuccessContainer: Color(0xFF002113),
    warning: Color(0xFF8D4F00),
    onWarning: Color(0xFFFFFFFF),
    warningContainer: Color(0xFFFFDCC0),
    onWarningContainer: Color(0xFF2D1600),
    info: Color(0xFF4659A9),
    onInfo: Color(0xFFFFFFFF),
    infoContainer: Color(0xFFDDE1FF),
    onInfoContainer: Color(0xFF001355),
  );

  static const RivoxColors dark = RivoxColors(
    success: Color(0xFF6FDBA8),
    onSuccess: Color(0xFF003824),
    successContainer: Color(0xFF005236),
    onSuccessContainer: Color(0xFF8CF7C3),
    warning: Color(0xFFFFB875),
    onWarning: Color(0xFF4B2800),
    warningContainer: Color(0xFF6B3B00),
    onWarningContainer: Color(0xFFFFDCC0),
    info: Color(0xFFB8C3FF),
    onInfo: Color(0xFF112878),
    infoContainer: Color(0xFF2C4090),
    onInfoContainer: Color(0xFFDDE1FF),
  );

  static RivoxColors forBrightness(Brightness brightness) =>
      brightness == Brightness.dark ? dark : light;

  @override
  RivoxColors copyWith({
    Color? success,
    Color? onSuccess,
    Color? successContainer,
    Color? onSuccessContainer,
    Color? warning,
    Color? onWarning,
    Color? warningContainer,
    Color? onWarningContainer,
    Color? info,
    Color? onInfo,
    Color? infoContainer,
    Color? onInfoContainer,
  }) {
    return RivoxColors(
      success: success ?? this.success,
      onSuccess: onSuccess ?? this.onSuccess,
      successContainer: successContainer ?? this.successContainer,
      onSuccessContainer: onSuccessContainer ?? this.onSuccessContainer,
      warning: warning ?? this.warning,
      onWarning: onWarning ?? this.onWarning,
      warningContainer: warningContainer ?? this.warningContainer,
      onWarningContainer: onWarningContainer ?? this.onWarningContainer,
      info: info ?? this.info,
      onInfo: onInfo ?? this.onInfo,
      infoContainer: infoContainer ?? this.infoContainer,
      onInfoContainer: onInfoContainer ?? this.onInfoContainer,
    );
  }

  @override
  RivoxColors lerp(ThemeExtension<RivoxColors>? other, double t) {
    if (other is! RivoxColors) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return RivoxColors(
      success: mix(success, other.success),
      onSuccess: mix(onSuccess, other.onSuccess),
      successContainer: mix(successContainer, other.successContainer),
      onSuccessContainer: mix(onSuccessContainer, other.onSuccessContainer),
      warning: mix(warning, other.warning),
      onWarning: mix(onWarning, other.onWarning),
      warningContainer: mix(warningContainer, other.warningContainer),
      onWarningContainer: mix(onWarningContainer, other.onWarningContainer),
      info: mix(info, other.info),
      onInfo: mix(onInfo, other.onInfo),
      infoContainer: mix(infoContainer, other.infoContainer),
      onInfoContainer: mix(onInfoContainer, other.onInfoContainer),
    );
  }
}

extension RivoxColorsContext on BuildContext {
  /// The status colours for the current theme. Falls back to the values for
  /// the current brightness when the theme has no [RivoxColors] extension
  /// (for example a bare `MaterialApp` in a test).
  RivoxColors get rivoxColors {
    final theme = Theme.of(this);
    return theme.extension<RivoxColors>() ??
        RivoxColors.forBrightness(theme.brightness);
  }
}
