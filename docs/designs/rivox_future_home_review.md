# Review: Rivox Future Home redesign

Reviewer: independent design critic (EGM, REVIEW mode, read-only).
Subject: `docs/designs/rivox_future_home.md` and its implementation.
Evidence used: the four screenshots in `build/home_shots/`, the five design-system files, `next_session_card.dart`, `progression_strip.dart`, `main_bottom_nav.dart`, `dashboard_screen.dart`, `dashboard_section_header.dart`, `ai_status_badge.dart`, `home_redesign_test.dart`, and a hand calculation of WCAG contrast from the code's own gradient formula. I did not run the app or the tests.

## Verdict: APPROVE WITH CHANGES

Counts: Blocker 1, Major 5, Minor 9.

The Indigo result is strong. The hierarchy reads in the right order (greeting, then Next session, then Start, then progress, then Quiz of the day). The dark mode is a real adaptation and not an inversion. No mock data was found in the product code. The record is honest about the missing 3D art, the missing bell badge and the missing arrow beside Start. The accessibility and palette claims are not true for every palette the user can choose, and the record presents them as verified. That is the main reason for the changes.

## Blocker

### B1. White text on the gradient fails WCAG for Teal, Sky and Blue (record section 4 is false for them)
Scope: `rivox_future.dart` `headerStops`, used by the header, the Start button and the illustration tiles; record section 4 and section 6.

The record says the stops keep white text at 4.5:1 for the goal line and 3:1 or better for large text, "measured on the real render", and that "the palette set in Settings is fixed and tested". I computed the white-on-stop contrast from the formula (light mode, stops at hue -52 / -14 / +24, lightness .34 / .41 / .45, saturation clamped to .55 to .92):

| Palette | Stop 1 | Stop 2 (middle) | Stop 3 |
|---|---|---|---|
| Indigo | 4.6 | 9.3 | 8.0 |
| Violet | 7.4 | 10.8 | 5.8 |
| Fuchsia | 13.0 | 7.7 | 5.3 |
| Blue | 3.3 | 5.1 | 10.0 |
| Sky | 3.2 | 2.5 | 7.6 |
| Teal | 3.5 | 2.4 | 3.3 |

- Teal and Sky have a middle stop below 3:1, so even the large greeting text fails. The Start label (16sp bold, which is not "large text" under WCAG) fails 4.5:1 on Teal, Sky and Blue where the left end of the pill sits.
- Teal light and Sky light therefore fail on the most important text and control on the screen. The Teal light screenshot shows this: the middle of the gradient is a light mint and the white Start label is visibly weak there.
- The tests do not catch it. `home_redesign_test.dart` runs the accessibility invariants only with the default theme (Indigo) because `pumpScreen` is called without a palette in the second test. No test references `headerStops`. The palette picker test does not render this header. The record's claim that it is "tested" is not supported.

Recommendation: clamp lightness per stop by computing contrast against white (for example, lower lightness until contrast is at least 4.5 for stop 1 and 3 for the others, and at least 4.5 for any stop under the Start label), and add a test that loops over all seven `RivoxPalette` values in light and dark and asserts the ratio on `headerStops` directly (a pure unit test, no rendering needed). Correct the record until this is done.

## Major

### M1. The amber "AI Unavailable" pill is close to illegible on the Teal and Sky headers
Scope: `ai_status_badge.dart` (`onColoredBar` tones), `dashboard_screen.dart` `_StatusPill`, screenshot `teal_360_light.png`.

The badge uses a fixed amber (FDD663) on a 16% white pill over a gradient. On the Indigo header that works (amber on deep blue and violet). On the Teal header the pill sits over mint and light blue and the contrast is roughly 1.7 to 2.4:1. In the screenshot the text almost disappears. "AI Unavailable" is common when the user is offline, so this is a frequent state and not an edge case. Fix with the stop change in B1 plus a darker pill fill (for example 30 to 40% black) behind the badge so the status tones are independent of the palette.

### M2. Teal and Sky headers sweep through pure green, against the palette picker's own rule
Scope: `headerStops` (hue -52 from the palette colour), `rivox_palettes.dart` header comment, screenshot `teal_360_light.png`.

`rivox_palettes.dart` says hues near green, red, orange and yellow are deliberately not offered so a primary action is never mistaken for a status colour. For Teal (hue about 175) the first stop is hue 123, a saturated green (15,159,22 by my calculation), and Sky (hue 200) gives a similar green. The Teal light screenshot is a bright green-to-blue header with a green Start button, and a green "done" badge on the card. It reads as "success" and as a different brand from the Indigo look, not as "Teal in the same style". The record states Teal "keeps the same style in their own hue", which the screenshot contradicts. Limit the hue offset (for example -30 and +20 for hues between 120 and 200) or bias stop 1 toward cyan for those hues, and re-capture.

### M3. Verification is narrower than the record says
Scope: record sections 5 and 6, `home_redesign_test.dart`.

- The test builds a hand-assembled Home (`_home()`) from the real widgets with fake data. It does not render `DashboardScreen`, so none of the real states are checked: the loading `SizedBox(120)`, quiz offer completed / generating / error, banner slot, exam and career cards, pull to refresh.
- Accessibility invariants run only on Indigo (see B1). Dark mode contrast per palette is not asserted.
- The screenshots omit the bottom navigation (it is outside the `RepaintBoundary`), so the "floating glass" navigation, one of the five headline items in the request, has no visual evidence at all. A seam is possible between the nav (on the Scaffold background) and the page wash (a gradient on the body only).
- No screenshot or test at 200% text, in RTL, or for Graphite, Sky, Fuchsia (the record describes Graphite's look but shows none).
- No device run (disclosed in section 6, to its credit).
- The status line says "Reviewed once (see section 8)" while section 8 is empty and this review had not happened. Change to "Review pending" until findings are logged.

### M4. The hero header never scrolls, and likely eats the screen at large text
Scope: `dashboard_screen.dart` (header is a fixed `Column` child above the `Expanded` list), `rivox_gradient_header.dart`.

At 360 wide the hero is already about 196dp plus the status bar. At 200% text the brand row wraps into two lines (the status pill is wide), the goal line grows and the greeting can take two lines at about 64sp line height. By my estimate the header alone is roughly 330 to 360dp on a 640dp phone, and with the 68dp navigation and the system bars the scrolling area can drop to about 200dp. Landscape is worse. The record claims "layout survives 200% text" but means no overflow, not usability. Recommendation: make the header a sliver (collapse or scroll away with the content), or cap its text scaling, and verify at 200% on a short screen.

### M5. Decorative status elements that can mislead
Scope: `next_session_card.dart` line 78 (`badge: Icons.check_rounded`), `learning_pick_card.dart`.

The Next session illustration always carries a green check badge, including for a session that has not been started. A green check reads as "done", and the success colour is the same one used elsewhere for completed items. The quiz-of-the-day card correctly uses the check only when completed, so the two cards now contradict each other. The record calls it a "green status badge" without saying what state it represents. The brief forbade inventing data, and an always-on status glyph is a small invention. Remove it from the Next session card or bind it to `ready != null`.

## Minor

- m1. Level star and bar use `domain.accent` (violet in the Teal screenshot), not the palette, so the progress card breaks "the palette picker still recolours everything" (`progression_strip.dart` lines 96 to 101).
- m2. "View all" on Quiz of the day is new (the minimal Home had no action), is hard-coded English even though `dashboardSeeAll` exists in the ARB files, and goes to You, which is a vague destination for "quiz of the day". The record discloses the destination but not that the action is new.
- m3. `GlassSurfaceCard` wraps the tappable card in `Semantics(button, label)` without `excludeSemantics`. The title and subtitle `Text` nodes likely merge in as well, so a screen reader may announce the content twice. Add `excludeSemantics: true` or drop the explicit label.
- m4. RTL (Arabic ships): `EdgeInsets.fromLTRB` is used for the card paddings (`next_session_card.dart` 49, `learning_pick_card.dart` 36, `progression_strip.dart` 62) and the header orbs use `right:`. Only the header text insets are directional. Use `EdgeInsetsDirectional` and `PositionedDirectional`. The illustration tilt is not mirrored either (decorative, low priority).
- m5. The hero illustration icon (132dp at 20% white) starts about 8dp right of where the greeting's 48dp end padding stops. Longer names or two-line greetings run over it, slightly lowering the contrast of the largest text. Increase the end padding or reduce the icon.
- m6. The brand mark is an opaque dark square clipped to a rounded square on a bright gradient (admitted in section 6). It looks pasted on, most clearly on the Teal light header. Also `Image.asset` has no reserved width, so "RIVOX" shifts right once the image decodes: the Indigo light screenshot (first test) captured the frame before decode, the other three after. Reserve a 36 by 36 box.
- m7. Dark mode: the pastel wash on the Next session card goes to a grey-mauve (Indigo) and grey-teal (Teal) and is quieter than the header, so the hero card loses some prominence against the page. The Teal dark Start button is a muddy olive-to-steel. The illustration tile in Teal dark nearly disappears into the card. Acceptable, but raise saturation or add an edge highlight.
- m8. The `SizedBox(height: 96)` at the end of the list was for the old floating FAB/nav overlap; the nav is a normal Scaffold bottom bar, so this is dead space (confirm `extendBody` is false, which I found nowhere in `lib`).
- m9. The `git diff` for `dashboard_screen.dart` shows about 695 deletions (AI pulse card, weekly XP chart, weekly focus and learning pulse slots, recommendation carousel, provider and rate limit banners). The working tree has a larger uncommitted refactor (for example staged deletions of `recommendations_expand_sheet.dart` and `ai_study_pulse_card.dart`), so I cannot attribute them to this redesign, and the enum `DashboardSlot` was already reduced. Please confirm none were removed as part of this change. Otherwise "No new behaviour" is accurate for what I could see: Start, Ask, bell, weekly pill and the card states all call the previous actions.

## Checks that passed

- Touch targets: bell 48, status badge min 48, Start 56, weekly pill 48, View all 48, Ask row 48, navigation 68. Hit areas look correct in code.
- Reduced motion: Start press scale and both bars respect `maybeDisableAnimationsOf`.
- `GradientPrimaryButton` semantics (button, enabled, label) and the disabled state are correct. `Opacity` only forces a layer when the button is disabled.
- Performance: no `BackdropFilter` and no per-frame animation in the scroll list; shadows are static `BoxShadow`s on a few cards under the list's default repaint boundaries. Acceptable. The word "glass" overstates a tinted solid fill, but the record says "solid translucent surface" in code and does not claim blur.
- 200% text in the progress card: metric values wrap (maxLines 2) and the weekly pill wraps, so no overflow risk found by reading.
- Honest disclosures: no raster art, no bell badge, no circular arrow, no emulator run, other tabs only get header and nav.

## Required before approval

1. Fix and test header contrast for all palettes (B1), including the Start label and the status pill (M1).
2. Rein in the hue sweep for Teal and Sky (M2).
3. Add the navigation to a screenshot, run the invariants per palette and at 200% text, and ideally render the real `DashboardScreen` (M3).
4. Decide on a collapsing header (M4) and the check badge (M5).
5. Correct the record's status line and the accessibility and "tested" claims.
