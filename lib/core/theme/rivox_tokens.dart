import 'package:flutter/widgets.dart';

/// Layout tokens for the Rivox design system.
///
/// One source of truth for spacing, corner radius and control sizes, so screens
/// never repeat a number. Values follow the Material 3 shape scale and a 4dp
/// spacing grid. See `docs/DESIGN_SYSTEM.md`.
abstract final class RivoxSpace {
  /// 4dp: icon-to-text gaps, tight chips.
  static const double xs = 4;

  /// 8dp: between related controls.
  static const double sm = 8;

  /// 12dp: inside compact cards, between list rows.
  static const double md = 12;

  /// 16dp: default gap between cards; default card padding on phones.
  static const double lg = 16;

  /// 24dp: page margin, between sections.
  static const double xl = 24;

  /// 32dp: large section breaks.
  static const double xxl = 32;

  /// 48dp: hero spacing and bottom scroll padding.
  static const double xxxl = 48;
}

/// Corner radii. Derived from one base so the whole app can be re-rounded by
/// changing [base], the same idea as a single `--radius` token.
abstract final class RivoxRadius {
  /// The medium radius every other value is derived from.
  static const double base = 12;

  /// 4dp: snack bars, small badges inside text.
  static const double xs = base - 8;

  /// 8dp: chips, small controls.
  static const double sm = base - 4;

  /// 12dp: cards, alerts, inputs.
  static const double md = base;

  /// 16dp: large cards, media.
  static const double lg = base + 4;

  /// 28dp: dialogs and bottom sheets.
  static const double xl = base + 16;

  /// Fully rounded (pills, badges, buttons).
  static const double full = 999;

  static const BorderRadius xsAll = BorderRadius.all(Radius.circular(xs));
  static const BorderRadius smAll = BorderRadius.all(Radius.circular(sm));
  static const BorderRadius mdAll = BorderRadius.all(Radius.circular(md));
  static const BorderRadius lgAll = BorderRadius.all(Radius.circular(lg));
  static const BorderRadius xlAll = BorderRadius.all(Radius.circular(xl));
  static const BorderRadius fullAll = BorderRadius.all(Radius.circular(full));
}

/// Control and icon sizes.
abstract final class RivoxSize {
  /// Minimum interactive area on Android (Material and WCAG 2.5.8).
  static const double minTapTarget = 48;

  /// Visual heights of buttons. Each still gets a [minTapTarget] hit area.
  static const double controlSm = 32;
  static const double controlMd = 40;
  static const double controlLg = 56;

  /// Icon sizes.
  static const double iconSm = 18;
  static const double iconMd = 24;
  static const double iconLg = 32;

  /// Height of a badge.
  static const double badge = 24;

  /// Edge of a tonal icon tile.
  static const double iconTile = 44;

  /// Widest line of body text before it becomes hard to read.
  static const double maxReadingWidth = 720;

  /// Widest form column.
  static const double maxFormWidth = 560;
}
