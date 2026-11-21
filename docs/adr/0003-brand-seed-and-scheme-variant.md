# ADR 0003 - Brand seed and colour scheme variant

**Status:** Accepted (scheme variant to be chosen at the start of Phase 1, see Decision 2)
**Date:** 2026-11-07 (proposed); 2026-11-08 (accepted)
**Owners:** Product
**Accepted by:** product owner, 2026-11-08
**Source:** `docs/designs/rivox_m3_redesign_handoff.md` S1, 6.1, Q1, Q2, 5A rows 4-6; EGM review finding D3

## Context

`lib/core/theme/app_theme.dart:121-145` calls `ColorScheme.fromSeed(#6B5BFF)` and then overrides several roles:
- `primary`: teal #00B4D8 in light mode, violet #9D4EDD in dark mode.
- `secondary`: coral #FF6B6B in both modes.
- `tertiary`: #00B4D8.
- Dark mode also overrides `surface` (#101018) and `onSurfaceVariant`.
- `scaffoldBackgroundColor` is hard-coded.

Light and dark therefore show different brand hues. M3's `tonalSpot` variant lowers chroma, so seeding #00B4D8 under it may mute the brand teal.

## Decision

1. **Seed: teal #00B4D8** (Q1). It is today's light-mode primary and the start of the primary gradient, so it is the hue users already associate with Rivox.
2. **Scheme variant:** chosen at the start of Phase 1, once the new theme builder exists, by this test:
   - Render `tonalSpot`, `fidelity` and `content` from the seed, in light and dark.
   - Measure the WCAG contrast of every role pair.
   - **Pass rule:** pick the variant whose light-mode `primary` is closest in hue and chroma to #00B4D8, among the variants where all role pairs meet AA (4.5:1 text, 3:1 UI). If none meets AA, use `tonalSpot`.
   - Record the chosen variant and the measurements in this ADR.
3. **No ColorScheme role overrides** and no hard-coded `scaffoldBackgroundColor` in the new theme.
4. **Dynamic (wallpaper) colour: not offered** (Q2). Exception: the Android streak widget follows system colours by platform design (handoff 8.32).
5. **Goal and semantic colours:**
   - Covers `goalLearning` #5B4BDB, `goalExam` #E67E22, `goalCareer` #27AE60, `success` #00B894 and `warning` #FDCB6E.
   - Harmonised toward the seed with `material_color_utilities` `Blend.harmonize` by `tool/harmonize_colors.dart`.
   - Stored as constants in `lib/core/theme/rivox_colors.dart`, with container and on-container tones.
   - Contrast is checked at the Phase 1 exit (handoff section 13 item 4).
   - No `dynamic_color` dependency.

## Consequences

- One brand hue in both modes.
- The current coral `secondary` and violet dark `primary` disappear from migrated screens.
- The new scheme is applied per migrated screen and becomes global at the Phase 4 exit (ADR 0005).
- `material_color_utilities` becomes a direct `dev_dependency` for the harmonisation script.
- If Q1 is ever revisited, `tool/harmonize_colors.dart` is re-run and the variant test in Decision 2 is repeated.

## Variant chosen (2026-11-08)

`tonalSpot` (Material's default variant), seed teal #00B4D8, no role overrides. Applied globally in `lib/core/theme/app_theme.dart` at the product owner's request ("follow the Google Material 3 colour palettes").

Measured role values (rendered with `ColorScheme.fromSeed`, Flutter 3.47.1):

| Role | Light | Dark |
|---|---|---|
| primary / onPrimary | #01677D / #FFFFFF | #86D1EA / #003642 |
| primaryContainer / onPrimaryContainer | #B3EBFF / #004E5F | #004E5F / #B3EBFF |
| secondaryContainer | #CEE6F0 | #344A52 |
| tertiaryContainer | #DFE0FF | #414465 |
| surface / surfaceContainerLow | #F5FAFD / #EFF4F7 | #0F1416 / #171C1E |
| onSurface / onSurfaceVariant | #171C1E / #40484B | #DEE3E6 / #BFC8CC |

Why not the other two candidates: `fidelity` and `content` keep the exact brand cyan as `primaryContainer`, which makes every container a saturated cyan block and gives an orange or purple tertiary. `tonalSpot` gives the restrained tinted-neutral look Google's own apps use. All role pairs come from Material's tonal palettes, which are built to meet WCAG AA for text pairs; the invariant test suite re-checks contrast on rendered screens.

Legacy accent constants in `AppTheme` (goal and status colours) were retuned to Google's Material colours: green #1E8E3E, blue #1A73E8, amber #F9AB00, exam orange #E8710A, red #D93025, pink #D81B60. The violet #9D4EDD and coral #FF6B6B are gone.

## Revision (2026-11-08): indigo seed, content variant

Superseding the teal seed and tonal-spot variant above, at the product owner's request ("blue or violet theme; the green mixed theme looks like the Flutter default"). The reference design system (shadcn/ui) builds every theme from one brand hue (blue 264, indigo 277, violet 293) with neutral supporting colours; teal plus green and cyan accents was the opposite of that.

- **Seed:** indigo `#4F46E5` (hue 277, between blue and violet). `AppTheme.schemeSeed`.
- **Variant:** `DynamicSchemeVariant.content`. It keeps the seed colour as `primaryContainer` and keeps every role in the brand hue; its tertiary is magenta (same purple family). `fidelity` was rejected because its tertiary is orange, which brings back a competing hue; `tonalSpot` was rejected as too grey (primary `#5A5892`); `vibrant` as too electric (dark bar `#2D00E6`).
- **Still no role overrides.**
- **Legacy accent:** `AppTheme.seedColor`, `purpleStart` and `accentTeal` (progress indicators, refresh spinners, tints; 70+ call sites) are now `#6366F1`, a lighter indigo of the same hue that reads on both light and dark surfaces (about 4.5:1). The deep seed alone is only about 2.3:1 on the dark surface.
- **Status colours** (`RivoxColors`) were regenerated toward the indigo seed: success stays green (hue 164), warning becomes amber-orange (hue 62), info takes the brand hue (276).

Measured values (Flutter 3.47.1):

| Role | Light | Dark |
|---|---|---|
| primary / onPrimary | #3525CD / #FFFFFF | #C3C0FF / #1D00A5 |
| primaryContainer / onPrimaryContainer | #4F46E5 / #DAD7FF | #4F46E5 / #DAD7FF |
| secondaryContainer / onSecondaryContainer | #B6B4FF / #454386 | #413F82 / #B0AEF9 |
| surface / surfaceContainerLow | #FCF8FF / #F5F2FF | #13121B / #1B1B24 |
| onSurface / onSurfaceVariant | #1B1B24 / #464555 | #E4E1EE / #C7C4D8 |
| top bar / on top bar | #3525CD / #FFFFFF | #4F46E5 / #DAD7FF |

Other changes in the same revision: the Android streak widget gradient is indigo to violet (`#4F46E5` to `#7C3AED`); the Language learning-domain accent moved from cyan to blue (`#0288D1`).

## Amendment (2026-11-08): user-selectable seed

The seed is no longer one constant. `AppTheme.schemeSeed`, `seedColor`, `purpleStart`, `purpleEnd`, `accentTeal` and the two fixed gradients were deleted; every use now reads the scheme, and the seed comes from the palette the user chose (`RivoxPalette`, default Indigo `#4F46E5`, content variant, no role overrides). See `docs/designs/rivox_palette_picker.md`. The description of those constants above is historical.
