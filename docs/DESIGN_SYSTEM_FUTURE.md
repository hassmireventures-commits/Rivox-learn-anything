# Rivox Future: Material 3 design system for every screen

The clean Google Material 3 component layer first unified on the Home screen (editorial `surface` header, flat tonal cards with `1dp` hairlines, solid `primary` CTA, grounded edge-to-edge `NavigationBar`). It sits on top of the Material 3 system in [`DESIGN_SYSTEM.md`](DESIGN_SYSTEM.md) and shares its tokens, status colours, lint ratchet, and accessibility rules.

Code: `lib/shared/design_system/future/` (components), `lib/core/theme/` (palette, tokens). One import for everything: `package:ai_quiz_app/shared/design_system/design_system.dart`.
Reference record and review: `docs/designs/rivox_future_home.md`, `docs/designs/rivox_future_home_review.md`, `docs/adr/0005-m3-redesign-direction-and-migration.md`.

## 1. Principles

1. **One brand, many palettes.** Nothing is a fixed hex value. Every colour comes from the active `ColorScheme`, which follows the user's palette (Settings) and light or dark mode. The look must hold for all seven palettes.
2. **A clear order on every screen.** Flat editorial header (who and where), one featured card (the one thing to do), supporting metrics, then sections. One primary action per screen in a solid `primary` button.
3. **Tonal, not artificial.** Depth comes from Material 3 surface containers (`surface`, `surfaceContainerLow`, `surfaceContainer`, `surfaceContainerHigh`) and `1dp` `outlineVariant` hairlines. No multi-stop rainbow gradients, decorative floating orbs, ghosted watermarks, or glowing drop shadows.
4. **Every control leads somewhere.** No decorative button. If nothing exists to open, it is not a button (section 9).
5. **Real data only.** No placeholder numbers, no invented status. If a feature is not built, say so instead of faking it.
6. **Accessible by construction.** Contrast, 48dp targets, 200% text, RTL and reduced motion are built into the components and checked by tests, not left to each screen.
7. **Material 3 underneath.** Use Material widgets, roles, and semantics; restyle through the theme and these components, not by re-implementing controls.

## 2. Colour

All values come from `Theme.of(context).colorScheme`, `context.rivoxColors`, or `RivoxFuture`.

| Need | Use | Never |
|---|---|---|
| Brand colour, containers, links | `primary`, `primaryContainer`, `secondaryContainer`, `tertiary` | a hex value, `AppTheme.seedColor` (deleted) |
| Page background | `scheme.surface` | gradient page washes |
| Card fill | `GlassSurfaceCard` (standard tonal or `featured` subtle primary tint) | `Colors.white`, `Color(0x...)`, pastel rainbow gradients |
| Header | `RivoxGradientHeader` on `scheme.surface` (`onSurface` title, `primary` / `onSurfaceVariant` subtitle) | multi-stop gradient slabs, floating orbs |
| Primary CTA | `GradientPrimaryButton` (`primary` / `onPrimary`) | gradient buttons with coloured drop shadows |
| Header controls | `surfaceContainerHigh` + `outlineVariant` border, `onSurfaceVariant` icons | translucent white overlays on dark gradients |
| Success, warning, info, error | `RivoxColors` and `colorScheme.error`; always with an icon and text | colour alone |
| Meaning-carrying accents (streak flame, correct answer) | the fixed accents in `AppTheme` (`accentOrange`, `accentGreen`, `brandGold`), listed in `DESIGN_SYSTEM.md` | new fixed accents |

Dark mode is not an inversion: same layout, deep Material 3 surface containers from the dark scheme, light status bar icons via `AnnotatedRegion<SystemUiOverlayStyle>`, and matched `on*` pairs for contrast.

## 3. Shape, space, depth

- Radii: feature and standard cards `16dp` (`RivoxRadius.lg` / `RivoxFuture.radiusFeature` / `radiusCard`), tiles `12dp` (`RivoxRadius.md` / `RivoxFuture.radiusTile`), buttons and pills fully rounded (`RivoxRadius.fullAll`), sheets and dialogs `28dp` (`RivoxRadius.xl`). Never write `Radius.circular(12)` in a screen: the design lint blocks new ones.
- Spacing: the 4dp scale in `RivoxSpace` (4, 8, 12, 16, 24, 32, 48). Page margin 16 to 24, gap between cards 16, between sections 24.
- Depth: tonal surface hierarchy + `1dp` `outlineVariant` hairlines (`RivoxFuture.glassEdge(scheme)`, `RivoxFuture.featuredEdge(scheme)`). `RivoxFuture.shadow` returns `const []` (zero drop shadows).

## 4. Typography

Use `Theme.of(context).textTheme`, with these weights. Do not set font families or hard sizes.

| Role | Style | Weight | Colour |
|---|---|---|---|
| Hero greeting (header) | `headlineMedium` | 700 | `onSurface` |
| Hero card title | `headlineSmall` | 700 | `onSurface` |
| Section title | `titleLarge` | 800 | `onSurface` |
| Card title | `titleMedium` | 700-800 | `onSurface` |
| Body | `bodyLarge` or `bodyMedium` | regular | `onSurface` or `onSurfaceVariant` |
| Metric value | `titleMedium` | 800 | `onSurface` |
| Caption, label | `bodySmall`, `labelLarge` | regular, 600-700 for pills | `onSurfaceVariant`, `primary`, or `onSecondaryContainer` |
| Button label | `titleMedium` | 700 | `onPrimary` on solid CTA |

Text must wrap or ellipsize, never clip; every screen is tested at 200%.

## 5. Icons and illustration

- Material rounded icons (`Icons.xxx_rounded`) or `RivoxIcons`; one weight, one family. Do not mix outline and rounded in one row.
- The brand mark is the app logo image (`assets/branding/rivox_logo.png`), always the same, small beside the `RIVOX` wordmark on the Home header. `RivoxMark` stays as the fallback if the image cannot load.
- Card illustrations are upright `RivoxIllustration(icon: ...)` tonal tiles (`primaryContainer` / `onPrimaryContainer`, `RivoxRadius.mdAll`). No tilted layered squares, no radial glows, no gloss gradients, and no ghosted watermarks behind card copy.

## 6. Components

| Component | File | Use it for | Rules |
|---|---|---|---|
| `RivoxGradientHeader` (`GeometricWavyHeader` wraps it) | `future/rivox_gradient_header.dart` | Top of every tab and detail screen | Flat `surface` header; `hero: true` only on Home. Falls back to compact above 1.35x text. Compact headers draw a `1dp` `outlineVariant` bottom divider. Actions go in `actions`; bell-like circle buttons use `HeaderCircleButton` (`surfaceContainerHigh`, `onSurfaceVariant`, 48dp target). |
| `GlassSurfaceCard` | `future/rivox_future.dart` | Any card | `featured: true` for the hero card (subtle primary blend on `surfaceContainerLowest`), plain `surfaceContainerLow`/`surfaceContainer` otherwise; `1dp` hairline border, elevation 0. Pass `onTap` and `semanticsLabel` together. |
| `GradientPrimaryButton` | same | The single primary action | Solid M3 `FilledButton` style (`primary` / `onPrimary`, 54dp min height, `RivoxRadius.fullAll`, standard M3 disabled tokens). Secondary actions use `FilledButton.tonal`, `RivoxButton`, or the round `secondaryContainer` button pattern (`_PathButton` in `next_session_card.dart`). |
| `RivoxIllustration` | same | Card art | Upright `primaryContainer` / `onPrimaryContainer` tile with `RivoxRadius.mdAll`; optional `badge` only for a real state. |
| `LearningPickCard` | `future/learning_pick_card.dart` | A tappable item: quiz, article, path, session | Title, one-line description, round arrow; `busy` for loading. |
| `DashboardSectionHeader` | `shared/widgets/dashboard/` | Section title with a "View all" pill | The action must navigate somewhere real. |
| `ProgressionStrip` (progress card) | `shared/widgets/dashboard/` | Streak, level, time today, weekly points | Each column opens its detail. |
| `RivoxBottomNavigation` (`MainBottomNav`) | `future/rivox_bottom_navigation.dart` | The four tabs | Grounded edge-to-edge M3 `NavigationBar` on `surfaceContainer` with `1dp` top `outlineVariant` hairline and `secondaryContainer` active indicator. |
| `RivoxMark` | `future/rivox_future.dart` | Brand mark fallback | Uses `primary` by default when `color` is omitted. |
| `RivoxAlert`, `RivoxBadge`, `RivoxEmptyState`, `RivoxSkeleton`, `RivoxButton` | `shared/design_system/` | Status, empty, loading, secondary actions | As in `DESIGN_SYSTEM.md`. |

`AppCard(glass: true)` renders a card through `GlassSurfaceCard` (flat M3 tonal surface with `1dp` hairline). A card with an explicit `color` keeps that colour.

## 7. Screen anatomy

**Tab screen (Today, Ask, Path, You).** Fixed `RivoxGradientHeader` outside the scroll view; one featured card (the thing to do); a metrics card if the screen has numbers; titled sections of `LearningPickCard` or list rows; grounded edge-to-edge `NavigationBar`.

**List and detail screens.** Compact `surface` header with a back button and `1dp` bottom divider; content on `surface` with tonal cards; the primary action is a solid `GradientPrimaryButton` pinned at the bottom or in the featured card; lists use tonal rows, not full-width divider lists.

**Forms (create quiz, settings, reminders).** Compact header; grouped tonal cards, each with a title row; switches and inputs from Material with the theme; one primary button at the end ("Generate", "Save"). Validation and errors use `RivoxAlert`, not red text alone.

**Result and completion screens.** A featured card with the score and one clear next step, supporting cards below. Celebration motion only if reduced motion is off.

**Sheets and dialogs.** Material sheets with the 28dp radius, a title, one primary action. A dialog must have a title.

## 8. Motion

- Press feedback on the primary button (scale to 0.97, 90 ms) and ink on every tappable card.
- Progress bars animate to their value (about 700 ms, ease out).
- Navigation uses the app's existing slide transitions.
- Every animation checks `MediaQuery.maybeDisableAnimationsOf(context)` and switches to none when set.
- No looping animation on content screens.

## 9. Interaction rules

1. Every tappable thing navigates, acts, or opens detail. A control with nowhere to go is removed, not left inert.
2. A control's destination is an existing route (see `lib/core/router/app_router.dart`). Do not invent a screen to satisfy a button; propose it first.
3. Labels: every icon-only control has a tooltip or semantics label. A tappable card announces once (`semanticsLabel` with `excludeSemantics`).
4. Touch targets at least 48dp, including pills and round buttons.
5. Keep every existing state: loading, empty, error, offline, completed. Restyling must not remove one.
6. Text that is new is a localisable string (`app_en.arb` and the generated files); English is the fallback until translated.

## 10. Accessibility and testing

Every restyled screen needs, at minimum:

1. A widget test that pumps the real screen (with provider fakes) through `pumpScreen` and `expectUiInvariants` for: light, dark, 200% text, Arabic (RTL), and at least Indigo, Sky, Teal and Graphite. The Home test (`test/ui_invariants/screens/home_redesign_test.dart`) is the template.
2. Text and icon pairs on `surface`, `surfaceContainer*`, `primary`, `primaryContainer`, and `secondaryContainer` checked at 4.5:1 or better across all seven palettes in both modes.
3. A navigation test for every control (see the `home controls navigate` group).
4. The design lint (`test/design_system_lint_test.dart`) passing; the allowlist may only shrink.
5. Screenshots for review: the Home test writes `build/home_shots/`. Set `debugDisableShadows = false` for the shot and put it back before the test ends.

## 11. Definition of done for a screen

- Uses only components from section 6 and tokens from `DESIGN_SYSTEM.md`; no new raw colour or radius, no decorative gradients or drop shadows.
- Looks right in all seven palettes, light and dark, at 200% text, in Arabic.
- Every control navigates or acts; every state preserved.
- Tests from section 10 added and passing; analyzer clean.
- Screenshot reviewed by the owner.
