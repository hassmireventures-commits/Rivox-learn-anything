# Rivox Future: Home redesign

**Status:** Implemented for Home, the tab headers and the bottom navigation. Reviewed once (section 8); not yet run on a device.
**Related:** `docs/DESIGN_SYSTEM.md`, `docs/designs/rivox_palette_picker.md`

## 1. Request

Redesign the app, starting with Home, to match a reference image: a cyan to blue to violet gradient header with the brand, goal line, greeting and status; a large glass "Next session" card with a gradient Start button; a three-column progress card; a "Quiz of the day" section with a learning-pick card; a floating bottom navigation; matching dark theme. Material 3 underneath, custom identity on top. No backend or logic changes.

## 2. Decisions

- **Colours follow the user's palette.** The reference colours (cyan 08B9D5, blue 1769E8, indigo 5145E8, violet 823BFA) are the Indigo palette's look. Instead of fixed hex values, `RivoxFuture` derives the gradient from the active scheme: the palette colour and two analogous stops (hue minus about 50 and plus about 24). For Indigo this reads cyan to blue to violet; Teal, Blue and the others keep the same style in their own hue; Graphite gives a neutral slate gradient. The palette picker therefore still recolours everything.
- **Dark theme** is not an inversion: same layout, lower lightness and saturation stops, tinted deep surfaces from the dark scheme, white text on the gradient.
- **Illustrations** are the goal's own icon (banking, coding, language and so on, from `LearningDomains`) on a tilted gradient tile with a soft glow and a green status badge. There is no raster 3D art in the app, and none was invented.
- **No new behaviour.** Start runs the existing session action; "Ask Rivox instead" opens the existing Ask; the bell opens the existing reminder sheet; "View all" goes to You (History redirects there); the weekly pill opens the existing progress sheet; the quiz and learning-pick cards keep their loading, generating, completed and error states.
- **Every control on Home leads somewhere** (follow-up pass): Start runs the session action; the round arrow beside Start opens the Path tab; Ask Rivox instead opens Ask; the AI status pill re-checks the AI and opens AI settings; the bell opens the notification list (History, notifications segment) and shows an unread count from the notification history; View all opens the quiz history; the streak and level columns and the weekly pill open the progress sheet; the study-time column opens the daily goal settings (`/settings/study`); the quiz and learning-pick cards open their quiz, results or daily pack. The reminder setup sheet is still reachable from the reminder row further down Home and from Settings.

## 3. Components

All in `lib/shared/design_system/future/` (exempt from the raw-colour lint, like the other tokens):

| Component | Role |
|---|---|
| `RivoxFuture` | Gradient stops, page wash, glass fill and edge, ambient shadow, shape scale (30, 24, 18) |
| `GlassSurfaceCard` | Rounded glass or pastel-gradient surface, optional tap |
| `GradientPrimaryButton` | Gradient pill, 56dp, press scale (off with reduce motion), disabled state |
| `RivoxIllustration` | Goal icon on a tilted gradient tile with optional badge |
| `RivoxGradientHeader` | Compact (tab bars) and hero (Home) headers; `HeaderCircleButton` |
| `LearningPickCard` | Illustration, title, description, round arrow or spinner |
| `RivoxBottomNavigation` | Floating glass Material 3 navigation bar |

Changed in place (same class names, so call sites are untouched): `GeometricWavyHeader` (now the gradient header), `NextSessionCard`, `ProgressionStrip` (now the three-column progress card), `DashboardSectionHeader`, `MainBottomNav`, and the quiz-of-the-day and daily-pick cards in `dashboard_screen.dart`.

## 4. Accessibility and motion

- Every gradient stop is darkened until white text on it is at least 5.6:1, so the small goal line and the Start label pass in every palette; tests check all palettes in both modes and the assembled Home under several palettes.
- Touch targets are at least 48dp (bell, pills, View all, navigation).
- Layout survives 200% text: the header actions wrap under the brand; metric labels wrap.
- Motion: the level and daily bars animate to their value, the Start button scales on press, both switched off when the system asks for reduced motion.

## 5. Acceptance and where it is checked

1. Real widgets render without overflow or accessibility violations in light, dark and at 200% text: `test/ui_invariants/screens/home_redesign_test.dart` (the test also writes screenshots to `build/home_shots/` for Indigo and Teal in light and dark).
2. No new raw colours or radii outside the exempt design-system folder: `test/design_system_lint_test.dart` (allowlist shrank).
3. Existing Home, router and provider tests unchanged and passing.

## 6. Known limits

- Verified on rendered screenshots from the test harness, not yet on an emulator or phone (the build machine ran out of memory when the emulator and Gradle ran together).
- The Home header is locked: it sits above the scroll view and stays put while the page scrolls (an earlier revision let it scroll away, against the long-standing rule).
- The Home header carries the app's own logo (`assets/branding/rivox_logo.png`, the launcher icon) as the small mark beside the wordmark. The big faint R watermarks were removed from every top bar. It replaces the goal-based bank icon. It is not a button.
- New Home strings (View all, Open your learning path, Notifications) are localisable keys, with English text in every language until translated; the existing progress captions (Streak, Today, Lv) were already English.
- Other tabs get the new header and navigation only. Their cards keep the earlier Material 3 look; restyling them is follow-up work.
- Shadows and blur are real on devices; the test harness draws them only when told to.
- The brand mark image has an opaque dark square background, so it is clipped to a rounded square in the header.
- Hand-rolled gradient values are derived from the palette, so a very light custom palette would need re-checking for white-text contrast (the palette set in Settings is fixed and tested).

## 7. Files

Created: `lib/shared/design_system/future/{rivox_future,rivox_gradient_header,learning_pick_card,rivox_bottom_navigation}.dart`, `test/ui_invariants/screens/home_redesign_test.dart`. Modified: `design_system.dart` (exports), `geometric_wavy_header.dart`, `next_session_card.dart`, `progression_strip.dart`, `dashboard_section_header.dart`, `main_bottom_nav.dart`, `dashboard_screen.dart`, `design_system_lint_allowlist.txt`.

## 8. Review log

One independent design-critic review of this record and the rendered screenshots; findings and resolutions are appended below.

### Review findings and resolutions (design critic, 2026-11-21)

Verdict was APPROVE WITH CHANGES: 1 Blocker, 5 Major, 9 Minor. The record's first draft said the header contrast had been measured for the palette set; it had not (only Indigo was tested). Resolutions:

- **Blocker, white text contrast on the gradient:** `headerStops` now darkens every stop until white text reaches 5.6:1, for any palette and both modes; the status pill sits on a dark veil; the decorative orbs are fainter. Tests cover all seven palettes in light and dark (white on every stop at least 5.5:1, offline status text at least 3:1 on the veiled stop).
- **Major, green sweep for Teal and Sky:** hues are now kept at 168 or above (a test enforces 167); Teal reads teal to cyan to blue.
- **Major, thin verification:** the assembled Home (a hand-built page of the real widgets with fake data, not `DashboardScreen` itself) is now checked for Indigo, Sky, Teal and Graphite under light, dark, 200% text and Arabic; the screenshot now includes the bottom navigation. A device or emulator run is still outstanding.
- **Major, hero header height at large text:** above 1.35x text scale the hero falls back to the compact bar. The header still does not scroll with the page.
- **Major, invented check badge on Next session:** removed. The green check remains only on a completed quiz-of-the-day card.
- **Minor, fixed:** duplicate screen-reader announcements on tappable cards; directional paddings and orbs for RTL; logo size reserved; dead 96dp bottom spacer reduced to 24dp.
- **Minor, left as is:** "View all" and the new strings are English only and go to You; the level star uses the goal accent rather than the palette; the opaque brand mark is clipped to a rounded square; the dark hero card is intentionally calm.
- **Confirmation requested by the reviewer:** the large deletion count in `dashboard_screen.dart` against HEAD is the earlier uncommitted dead-code cleanup (`docs/CLEANUP_2026-11-08.md`); this redesign replaced only the header, the progress strip, the section header and two cards there.
