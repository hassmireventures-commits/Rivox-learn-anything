# Stage 9: Implementation readiness review (Document Audit)

Reviewer: Implementation Readiness (EGM). Target: `docs/designs/rivox_palette_picker.md` revision 3. Mode: REVIEW, applied to a spec whose feature already exists. Two questions: (A) could a fresh engineer rebuild the feature from the spec alone under the Zero-Decision Rule, and (B) does the code match the spec and behave correctly.

Files read: rivox_palettes.dart, theme_palette_store.dart, theme_palette_provider.dart, app_theme.dart (palette parts), main.dart, app.dart, palette_picker.dart, settings_screen.dart (export, import, reset), palette_picker_test.dart, app_en.arb palette keys.

## Counts

Blocker: 0. Major: 6. Nit: 7. Total 13.

## Verdict

Spec: NOT sufficient to rebuild under the Zero-Decision Rule (fails on file boundary, picker layout and behaviour details, and test plan precision). It is a good design record but not an implementation plan.
Implementation: matches the spec in all the main points (seven palettes, content variant, load in main before runApp, provider, app.dart wiring, export and import of `themePalette`). No startup race and no failure of live import application were found. There are real but moderate defects: concurrent-write ordering in the store, a non-atomic file write, import side effects when import fails partway, unknown-id import silently resetting the palette, and label truncation at large text.

## A. Spec sufficiency findings

**1. Major. Scope: whole spec, standard "Target Scope and File Boundary".**
The spec never lists the files to create, modify or delete. Mechanism is named in one sentence (section 5) but not the paths: `lib/core/theme/rivox_palettes.dart`, `lib/core/theme/theme_palette_store.dart`, `lib/core/providers/theme_palette_provider.dart`, `lib/features/settings/presentation/palette_picker.dart`, edits to `lib/main.dart`, `lib/app.dart`, `lib/core/theme/app_theme.dart`, `settings_screen.dart`, `lib/l10n/app_en.arb` (and generated localisation files), `test/ui_invariants/screens/palette_picker_test.dart`, lint allowlist. An implementer cannot enforce a write allowlist. Guidance: add a "Files" table with create, modify, delete per path.

**2. Major. Scope: section 5 "Whole-app scope".**
The roughly 85 replaced sites are described by count only. The spec does not say which scheme role replaces `seedColor`, `purpleStart`, `purpleEnd`, `accentTeal` and the two gradients, nor how foregrounds are chosen. That is the largest piece of work and it is entirely left to the implementer (a design decision per site). The risk table even concedes "no usage-level sweep". Guidance: add a mapping table (old constant to scheme role and on-role) and name the gradient replacements.

**3. Major. Scope: section 3 "The control", picker layout.**
Unstated decisions that the code made: swatch cell width (48 + 16 = 64dp), circle 40dp inside a 48dp hit box, ring width 3dp in `onSurface`, check icon size 22, 150 ms animation, Wrap spacing `RivoxSpace.sm`, label style `labelMedium`, name tap area (the name is also tappable and excluded from semantics), and that the swatch always previews the Light-brightness `primaryContainer` even in dark mode. The spec says only "at least 48 by 48dp" and "primary container colour". Guidance: state each value, or state "match existing tokens" explicitly, and state which brightness the swatch previews.

**4. Major. Scope: section 5 "Storage" and "Backup".**
Missing precise behaviour: JSON shape (`{"palette": "<id>"}`), the file write is not atomic, concurrent saves are unordered, `save()` swallows all errors silently (no log), and the in-memory value changes before the write. The spec states "a failed write keeps the choice for the running session" but not that the failure is silent and that the choice is then lost on restart without any user signal. For Backup it says "restored only if it is a string" but not what happens for an unknown string (code: resets to Indigo, see finding B3) and not the ordering relative to the rest of import. Guidance: document error strategy (log or not), write ordering and atomicity decision, and unknown-id import decision.

**5. Major. Scope: section 8 acceptance criteria and test plan.**
Criteria are listed by group name only ("contrast group", "persistence group"); exact assertions, tolerance values and the list of contrast pairs live only in the test file. The spec says "the contrast test (primary, the primary, secondary, tertiary and error containers, surface, card, inverse)" with a typo-grade ambiguity ("the primary") and no pairing table. A fresh implementer would have to invent the pairs. Criterion 7 correctly lists untested areas but backup import and live application of an imported palette are precisely the risky path (see B2) and have no test. Guidance: list pairs as (foreground, background, threshold) rows, and add a backup round-trip test requirement.

**6. Major. Scope: whole spec, standard "Phasing and Checkpoints".**
No phases. The work (enum and theme plumbing, picker, 85-site migration, lint, backup) is shippable in stages but the spec does not say which order leaves the build green. For example, deleting the constants is only safe after all sites move. Guidance: add 3 to 4 phases with a buildable checkpoint each.

**7. Nit. Section 4, rule 1 and header of `rivox_palettes.dart`.**
The enum doc comment cites "blue 264, indigo 277, violet 293" (reference-registry OKLCH hues) and "section 3" for the reasoning, but the spec defines hues in HSL (221, 243, 262) and the reasoning is in section 4. Spec section 2 says registry hues are deliberately not quoted. The code comment contradicts the spec and points at the wrong section. Fix the comment.

**8. Nit. Section 3 versus code naming.**
Spec says swatch shows "primary container colour"; the code names that variable `seed` (palette_picker.dart line 86) and the doc comment on `RivoxPalette.seed` is correct, so the local name misleads a reader into thinking the raw seed is drawn. Rename local to `swatchColor`.

**9. Nit. Section 5 reset behaviour.**
The spec is silent on whether "Reset app" (learning only or full) resets the palette. Code does not touch the palette (`_resetApp`, settings_screen.dart). A full reset leaving a personal colour is defensible, but it must be stated, as the store file is outside Isar `clearAll()`.

## B. Implementation findings

**B1. Major. `theme_palette_store.dart` lines 57 to 63: unordered concurrent saves and non-atomic write.**
`ThemePaletteNotifier.select` calls `save()` without serialising. Two quick taps (or a tap racing a backup import) start two `writeAsString` calls on the same file; Dart does not guarantee completion order, so the file can end up holding the earlier choice while memory and UI hold the later one. After restart the user sees the wrong palette. A crash mid-write can also leave a truncated file, which `load()` treats as corrupt and silently returns Indigo. Guidance: chain writes through a single pending Future (or write to a temp file and rename), keeping "memory first" semantics.

**B2. Nit (verified OK). Startup race.**
`main()` awaits `ThemePaletteStore.instance.load()` before `runApp`, and `ThemePaletteNotifier.build()` reads `store.current` synchronously, so the first frame uses the stored palette. `load()` catches all errors internally, so a bad file cannot block startup. No race found. One residual: `load()` runs after Isar init and migrations (about eight awaits earlier), so any exception thrown by those delays or prevents the first frame regardless of palette; unrelated to this feature. Also `load()` does not reset `_current` to default when the file is absent after a prior `resetForTest`-free hot restart, but production only loads once. Fine.

**B3. Major. `settings_screen.dart` lines 632 to 635: import semantics.**
(a) Live application works: `select()` updates provider state, `AiQuizApp` watches it, and theme mode refreshes through `invalidate(settingsProvider)`. No defect.
(b) Unknown string id: `RivoxPalette.fromId` returns Indigo, so a backup from a newer build with a new palette id (or a hand-edited file) overwrites the user's current choice with Indigo. The spec says "restored only if it is a string", which this satisfies literally, but the intent ("older export leaves the choice unchanged") argues that an unrecognised id should also leave the choice unchanged. Guidance: only select if a palette with that id exists.
(c) Ordering: the palette is applied before `quizRepository.importData` and `statsRepository.importStats`. If either throws, the user sees "import failed" but the colour (and theme mode, language) have already changed. Non-atomic import is an existing pattern for settings, but the spec should state it.
(d) `select()` returns early when the palette equals state, so a re-import of the same palette does not rewrite the file; harmless.

**B4. Major. `palette_picker.dart` lines 94 to 154: label truncation at large text.**
Cell width is 64dp and the label uses `maxLines: 1` with ellipsis. At 200% text (the case the spec says "wraps to more rows") "Graphite" and "Fuchsia" at about 24sp exceed 64dp and ellipsize, so the visible name, the thing that makes colour not the only signal, is cut. The name is excluded from semantics, so screen-reader users are fine, but low-vision users with large text lose the name. The test only checks tap targets, labels and no layout exception, not that the text is untruncated. Guidance: let the label wrap or scale down (`FittedBox`/`softWrap` with 2 lines) or widen cells with text scale, and add an assertion.

**B5. Nit. Hot-path rebuild cost.**
`palette.scheme(Brightness.light)` runs `ColorScheme.fromSeed` (HCT and tonal palette generation) once per swatch on every build of `PaletteSwatch`: 7 generations per picker rebuild, and again on each selection and each 150 ms AnimatedContainer build is not rebuilding the parent, so the cost is only on selection. `AiQuizApp.build` calls `AppTheme.light` and `AppTheme.dark`, each running `fromSeed` plus a throwaway `ThemeData(useMaterial3: true, colorScheme: ...)` just to take its `textTheme`. This runs only when theme mode, palette or locale change, so it is not a steady-state hot path, but the palette change is a visible one-frame stall candidate on low-end devices. Guidance: cache the 14 schemes (a static map keyed by palette and brightness, they are pure and const-derived) and cache swatch colours.

**B6. Nit. RTL.**
`Column(crossAxisAlignment: start)` and `Wrap` follow ambient directionality, so Arabic flips correctly and the invariant matrix covers Arabic. No hard-coded left/right found. Non-issue; recorded because the task asked.

**B7. Nit. Swatch preview ignores current brightness.**
Always `Brightness.light`, so in dark mode the swatches show the light container colours, not what the app will look like. Defensible (stable preview, check colour is the matching on-colour), but the ring uses the current scheme's `onSurface` against that light swatch: in dark mode the ring is near-white against a light container and a dark surface, ring contrast on the surface is fine, but the ring-to-swatch edge is low. Not tested for non-text contrast of ring and check in dark mode beyond the generic invariants. Decide and document.

**B8. Nit. Test coverage gaps.**
Tests cover persistence, hue rules, contrast, tap recolour and layout. Missing: backup export containing `themePalette`; import applying a palette live; unknown-id import; two rapid `select` calls then reload (B1); concurrent write ordering; `app.dart` itself (the test rebuilds a MaterialApp "like" app.dart, so a regression in app.dart wiring is not caught). The widget test also bypasses real file I/O by injecting a throwing directory, so the real `save` path is only unit tested.

**B9. Nit. Silent error swallowing.**
`save()` and `load()` use bare `catch (_) {}` with no `AppLogger` call, even though the project has `AppLogger`. A persistent write failure (full disk, permissions) is invisible in diagnostics.

## Top findings

1. Spec fails the Zero-Decision Rule: no file list, no mapping for the 85 replaced sites, no phases, picker numbers and test pairs unspecified (A1, A2, A5, A6).
2. Store write ordering and non-atomic write can persist a different palette than the one shown (B1).
3. Import applies an unknown palette id as Indigo, overwriting the user's choice, and applies settings before the data import that may then fail (B3).
4. Visible swatch names truncate at 200% text, undermining the "colour is never the only signal" claim (B4).
5. Theme and per-swatch `fromSeed` recomputation is uncached (B5), low severity.
6. Code comments disagree with the spec on hue scale and section number (A7).

No emoji and no em-dashes used in this report.
