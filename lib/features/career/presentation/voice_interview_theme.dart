import 'package:flutter/material.dart';

/// Material 3 colour role helpers for the voice interview flow.
///
/// Maps each [InterviewAccent] onto the active [ColorScheme] (`tertiary` for
/// HR, `primary` for Tech) so light mode, dark mode, and all seven palettes
/// maintain full WCAG AA contrast without artificial neon colours or glows.
abstract final class VoiceInterviewTheme {
  static Color accentOf(ColorScheme scheme, InterviewAccent accent) =>
      accent == InterviewAccent.hr ? scheme.tertiary : scheme.primary;

  static Color accentContainerOf(ColorScheme scheme, InterviewAccent accent) =>
      accent == InterviewAccent.hr
      ? scheme.tertiaryContainer
      : scheme.primaryContainer;

  static Color onAccentContainerOf(
    ColorScheme scheme,
    InterviewAccent accent,
  ) => accent == InterviewAccent.hr
      ? scheme.onTertiaryContainer
      : scheme.onPrimaryContainer;
}

enum InterviewAccent { hr, tech }
