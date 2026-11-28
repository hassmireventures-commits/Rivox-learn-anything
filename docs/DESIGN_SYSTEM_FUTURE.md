# Rivox Future: rules and design system for every screen

The look first built on the Home screen (gradient header, glass cards, gradient call to action, floating navigation), written down as rules so the other screens can follow it without guessing. It sits on top of the Material 3 system in [`DESIGN_SYSTEM.md`](DESIGN_SYSTEM.md) and does not replace it: tokens, status colours, the lint and the accessibility rules there still apply. This file adds the look.

Status: Home is built and under test by the owner. Apply this to other screens only after Home is accepted (section 12 lists what to confirm first).

Code: `lib/shared/design_system/future/` (components), `lib/core/theme/` (palette, tokens). One import for everything: `package:ai_quiz_app/shared/design_system/design_system.dart`.
Reference record and review: `docs/designs/rivox_future_home.md`, `docs/designs/rivox_future_home_review.md`.

## 1. Principles

1. **One brand, many palettes.** Nothing is a fixed hex value. Every colour comes from the active `ColorScheme`, which follows the user's palette (Settings) and light or dark mode. The look must hold for all seven palettes.
2. **A clear order on every screen.** Gradient header (who and where), one hero card (the one thing to do), supporting metrics, then sections. One primary action per screen, in the gradient button.
3. **Soft, not loud.** Glass and pastel surfaces, a hairline edge, a tinted ambient shadow. No heavy borders, no flat grey slabs, no stacked drop shadows.
4. **Every control leads somewhere.** No decorative button. If nothing exists to open, it is not a button (section 9).
5. **Real data only.** No placeholder numbers, no invented status. If a feature is not built, say so instead of faking it.
6. **Accessible by construction.** Contrast, 48dp targets, 200% text, RTL and reduced motion are built into the components and checked by tests, not left to each screen.
7. **Material 3 underneath.** Use the Material widgets and semantics; restyle through the theme and these components, not by re-implementing controls.

## 2. Colour

All values come from `Theme.of(context).colorScheme`, `context.rivoxColors` or `RivoxFuture`.

| Need | Use | Never |
|---|---|---|
| Brand colour, containers, links | `primary`, `primaryContainer`, `tertiary` | a hex value, `AppTheme.seedColor` (deleted) |
| Page background | `scheme.surface`, or `RivoxFuture.page(scheme)` for a soft wash | a flat tinted grey |
| Card fill | `GlassSurfaceCard` (plain glass or `featured` pastel gradient) | `Colors.white`, `Color(0x...)` |
| Header, primary button | `RivoxFuture.header(scheme)`, `RivoxFuture.cta(scheme)` | a hand-written gradient |
| Text and icons on the gradient | `RivoxFuture.onBar` (white) | `onPrimary` (dark in dark mode) |
| Small status text on the gradient | on a `RivoxFuture.scrim` veil | amber or green text straight on the gradient |
| Success, warning, info, error | `RivoxColors` and `colorScheme.error`; always with an icon and text | colour alone |
| Meaning-carrying accents (streak flame, correct answer) | the fixed accents in `AppTheme` (`accentOrange`, `accentGreen`, `brandGold`), listed in `DESIGN_SYSTEM.md` | new fixed accents |

Gradient rules (enforced in `RivoxFuture.headerStops`, tested for all palettes in both modes):

- three stops: a cool analogous stop, the palette colour, a warm analogous stop;
- every stop darkened until white text on it is at least 5.6:1;
- hues kept at 168 or above for hued palettes, so no palette reads as the success green;
- Graphite (no hue) gives a neutral slate gradient.

Dark mode is not an inversion: same layout, lower lightness and saturation, deep tinted surfaces from the dark scheme, white text on the gradient, brighter accents only where needed for contrast.

## 3. Shape, space, depth

- Radii: feature card 30, standard card 24, tile 18 (`RivoxFuture.radiusFeature`, `radiusCard`, `radiusTile`); buttons and pills fully rounded (`RivoxRadius.fullAll`); inputs 14 to 18; sheets and dialogs 28 (`RivoxRadius.xl`). Never write `Radius.circular(12)` in a screen: the design lint blocks new ones.
- Spacing: the 4dp scale in `RivoxSpace` (4, 8, 12, 16, 24, 32, 48). Page margin 16 to 24, gap between cards 16, between sections 24.
- Depth: `RivoxFuture.shadow(scheme)` only, which is tinted with the palette and soft. Use `strength: 0.6` for secondary cards. Shadows are drawn only by `GlassSurfaceCard` and the buttons.
- Edges: `RivoxFuture.glassEdge(scheme)` hairline on glass; no other borders on cards.

## 4. Typography

Use `Theme.of(context).textTheme`, with these weights. Do not set font families or hard sizes.

| Role | Style | Weight | Colour |
|---|---|---|---|
| Hero greeting (header) | `headlineMedium` | 800 | `RivoxFuture.onBar` |
| Hero card title | `headlineSmall` | 800 | `onSurface` |
| Section title | `titleLarge` | 800 | `onSurface` |
| Card title | `titleMedium` | 800 | `onSurface` |
| Body | `bodyLarge` or `bodyMedium` | regular | `onSurface` (secondary text `onSurfaceVariant`) |
| Metric value | `titleMedium` | 800 | `onSurface` |
| Caption, label | `bodySmall`, `labelLarge` | regular, 700 for pills | `onSurfaceVariant` or `primary` |
| Button label | `titleMedium` | 700 | white on the gradient button |

Text must wrap or ellipsize, never clip; every screen is tested at 200%.

## 5. Icons and illustration

- Material rounded icons (`Icons.xxx_rounded`) or `RivoxIcons`; one weight, one family. Do not mix outline and rounded in one row.
- The brand mark is the app logo image (`assets/branding/rivox_logo.png`), always the same, small beside the wordmark on the Home header. No large watermark on any header. It is not goal-specific and not a button. `RivoxMark` stays only as the fallback if the image cannot load.
- Card illustrations are `RivoxIllustration(icon: ...)`, with the icon taken from the learner's goal (`LearningDomains`) or the content type. No raster art is bundled; do not add decorative stock images.

## 6. Components

| Component | File | Use it for | Rules |
|---|---|---|---|
| `RivoxGradientHeader` (`GeometricWavyHeader` wraps it) | `future/rivox_gradient_header.dart` | Top of every tab and detail screen | Compact by default; `hero: true` only on Home. Falls back to compact above 1.35x text. Actions go in `actions`; bell-like circle buttons use `HeaderCircleButton` (with `badgeCount`). |
| `GlassSurfaceCard` | `future/rivox_future.dart` | Any card | `featured: true` for the one hero card per screen, plain otherwise. Pass `onTap` and `semanticsLabel` together. |
| `GradientPrimaryButton` | same | The single primary action | One per screen. Text label plus icon; 56dp; shows a disabled state. Secondary actions use `RivoxButton` outline or the round tonal button pattern (`_PathButton` in `next_session_card.dart`). |
| `RivoxIllustration` | same | Card art | Goal or content icon; optional badge only for a real state (a completed item), never as decoration. |
| `LearningPickCard` | `future/learning_pick_card.dart` | A tappable item: quiz, article, path, session | Title, one-line description, round arrow; `busy` for loading. |
| `DashboardSectionHeader` | `shared/widgets/dashboard/` | Section title with a "View all" pill | The action must navigate somewhere real. |
| `ProgressionStrip` (progress card) | `shared/widgets/dashboard/` | Streak, level, time today, weekly points | Each column opens its detail. |
| `RivoxBottomNavigation` (`MainBottomNav`) | `future/rivox_bottom_navigation.dart` | The four tabs | Do not add a fifth destination without a design change. |
| `RivoxMark` | `future/rivox_future.dart` | Brand mark | Colour from the surface it sits on. |
| `RivoxAlert`, `RivoxBadge`, `RivoxEmptyState`, `RivoxSkeleton`, `RivoxButton` | `shared/design_system/` | Status, empty, loading, secondary actions | As in `DESIGN_SYSTEM.md`. |

`AppCard(glass: true)` renders a card in the glass look, so an existing screen can adopt it one card at a time without rewriting its layout. The default `AppCard` is unchanged.

## 7. Screen anatomy

**Tab screen (Today, Ask, Path, You).** Gradient header; one featured card (the thing to do); a metrics card if the screen has numbers; titled sections of `LearningPickCard` or list rows; floating navigation. The header scrolls away with the page on Home; on other tabs keep it fixed only if the screen is a conversation (Ask).

**List and detail screens.** Compact header with a back button; content on `surface` with glass cards; the primary action is a gradient button pinned at the bottom or in the featured card; lists use glass rows, not full-width divider lists.

**Forms (create quiz, settings, reminders).** Compact header; grouped glass cards, each with a title row; switches and inputs from Material with the theme; one gradient button at the end ("Generate", "Save"). Validation and errors use `RivoxAlert`, not red text alone.

**Result and completion screens.** A featured card with the score and one clear next step (gradient button), supporting cards below. Celebration motion only if reduced motion is off.

**Sheets and dialogs.** Material sheets with the 28dp radius, a title, one primary action. A dialog must have a title.

## 8. Motion

- Press feedback on the gradient button (scale to 0.97, 90 ms) and ink on every tappable card.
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
2. White text on any gradient surface at least 4.5:1 (header and button stops are guaranteed by `headerStops`; a new gradient must add its own test).
3. A navigation test for every control (see the `home controls navigate` group).
4. The design lint (`test/design_system_lint_test.dart`) passing; the allowlist may only shrink.
5. Screenshots for review: the Home test writes `build/home_shots/`. Set `debugDisableShadows = false` for the shot and put it back before the test ends.

## 11. Per-screen rollout plan

Current state: every screen already has the gradient header (through `GeometricWavyHeader`) and the floating navigation. Cards are still the Material 3 tonal `AppCard`, so the headers and bodies currently differ in style. Order the work by visibility and risk:

| Phase | Screens | What changes | Effort | Risk |
|---|---|---|---|---|
| 1 | Switch default card look | **Done (build 30):** `AppCard` is glass by default. A card with its own `color` (warnings, status banners) stays tonal, and `glass: false` opts out. Still to do: look at each screen on a phone | Small | Medium: touches 33 files at once; run all invariant tests and look at each screen |
| 2 | You, Path (`learn_screen`), History | Featured card for the main item, `LearningPickCard` rows, section headers with real "View all" | Medium | Low |
| 3 | Create quiz, Mock create, Study plan, Skill matrix | Grouped glass cards, one gradient button | Medium | Medium: forms with many states |
| 4 | Quiz play, Results | Question card as featured glass, results hero with score and next step | Medium | High: the core flow, ads sit here (keep the banner slot untouched) |
| 5 | Settings (all hubs), Reminder sheet, Providers, Backup | Grouped glass cards, consistent switches | Large (15 cards in Settings) | Low |
| 6 | Ask (chat) | Header only plus glass message input; messages keep their current layout | Small | Medium: dense screen |
| 7 | Welcome and onboarding | Gradient hero, glass steps | Medium | Medium |
| 8 | Sheets and dialogs | Radius, titles, primary action | Small | Low |

Do one phase at a time, test on the emulator or a phone, then move on.

## 12. Confirm on Home before rolling out

These are decisions for the owner after trying Home on a device. Changing them later means touching every screen.

1. Gradient strength and the Teal and Sky versions (are they dark enough, bright enough).
2. Whether the compact headers on other tabs should also show the logo.
3. Floating navigation (margin, height, label weight).
4. Dark mode card tone (it is deliberately calm, not navy).
5. Whether the hero header should scroll away on every tab or stay fixed on some.
6. Illustrations: goal icons on tiles, or commission real artwork (the reference used 3D art; none is bundled).

## 13. Definition of done for a screen

- Uses only components from section 6 and tokens from `DESIGN_SYSTEM.md`; no new raw colour or radius.
- Looks right in all seven palettes, light and dark, at 200% text, in Arabic.
- Every control navigates or acts; every state preserved.
- Tests from section 10 added and passing; analyzer clean.
- Screenshot reviewed by the owner.
