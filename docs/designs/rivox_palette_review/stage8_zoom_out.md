# Stage 8: Zoom Out re-audit of rivox_palette_picker.md (revision 3)

Reviewer: Skeptical Architect (Zoom Out), Mode REVIEW. Read-only. Date 2026-11-08.
Inputs: the document, stage 5 to 7 reports, `lib/core/theme/*`, `lib/features/settings/presentation/palette_picker.dart`, `test/ui_invariants/screens/palette_picker_test.dart`, ADR 0003, `settings_screen.dart`, `main.dart`, `app.dart`, `app_en.arb`.

Verdict: APPROVE WITH CHANGES. Blockers 0, Majors 3, Nits 7.

## 1. Were the prior Blocker and Major findings resolved in the text?

All prior Blockers and Majors are resolved in substance. Three are resolved honestly but leave residue that is reported below as new Majors.

| Prior finding | State in revision 3 |
|---|---|
| S5 M1 info colour collides with primaries | Resolved. Section 5 "Accepted overlap" and section 6 record the decision and the trigger to revisit. |
| S5 M2 pink, purple, cyan unexplained | Resolved. One exclusion list, in section 4 only. |
| S6 M1 icon and text claim unsupported | Resolved by softening (rule 1 names text-only error lines and the red versus orange timer). The progress-bar claim was dropped. Residue: see Major 1. |
| S6 M2 "status colours" mixed mechanisms | Resolved. Section 2 separates `RivoxColors` plus `colorScheme.error` from fixed accents. |
| S6 M3 criteria not checkable | Resolved. Section 8 maps each criterion to a test group or says "not covered". |
| S7 structural B1 no alternatives | Resolved. Section 6. |
| S7 M1 to M7 (risks, goals, fold section 8, duplicates, hue scale, test plan, traceability) | Resolved structurally. Rollout and Open questions are not their own sections but are covered by section 5 "Default and upgrades" and by sections 7 and 8 item 7. Acceptable. |
| S7 critic M1 "no change for existing users" | Resolved honestly in section 5 ("some surfaces look slightly different ... no golden image check"). |
| S7 critic M2 whole-app overpromise | Resolved in section 5 (what does not change is enumerated). Residue: Nit 3. |
| S7 critic M3 contrast tests cover schemes not usages | Acknowledged as a known gap (section 7). Not fixed. Residue: Major 3. |
| S7 style M1 to M5 | Resolved (hue scales, calibration, status line "Implemented", single exclusion list). |

Project style rule: I found no emoji and no em-dash or en-dash in the document.

## 2. HSL hue numbers in section 4, computed from the seed hex values

| Palette | Seed | Doc | Computed HSL | Result |
|---|---|---|---|---|
| Indigo | 4F46E5 | 243 | 243.4 | matches |
| Blue | 2563EB | 221 | 221.2 | matches |
| Sky | 0284C7 | 200 | 200.4 | matches |
| Violet | 7C3AED | 262 | 262.1 | matches |
| Fuchsia | C026D3 | 293 | 293.4 | matches |
| Teal | 0D9488 | 175 | 174.7 | matches |
| Graphite | 52525B | none | 240.0 (saturation about 0.05) | "none" is a fair description; the test skips it |

Closest pair: Indigo and Violet 18.7 (doc: 19, correct). Next: Blue/Sky 21.0, Indigo/Blue 22.2. Rule 2 (12 degrees) holds with margin.

Not matching: the success green reference "HSL hue about 163" (rule 1, Teal row). `RivoxColors.success` is `#006C49` in light, HSL hue 160.6, and `#6FDBA8` in dark, HSL hue 151.7. The 163 or 164 figure is the Material HCT hue quoted in ADR 0003, not HSL. See Major 1.

## 3. Section 8, where each criterion is checked (verified against the test file)

| Criterion | Doc claim | Verified |
|---|---|---|
| 1 contrast, seven palettes, both modes | "contrast group" | Mostly. The 4.5:1 pairs and the 3:1 status-icon test are in group "contrast for every palette in light and dark". The primary-versus-surface 3:1 test is in a different group ("palette distinctness and non-text contrast"). Pair coverage is narrower than rule 3 says (Major 2). |
| 2 hue band, gap, hue match | palette test file | Yes. Band in "palette set", gap in "distinctness", hue match in "AppTheme". Hue match checks only the light `primaryContainer`. |
| 3 tap recolours a MaterialApp built as app.dart does | picker group | Yes. The test builds a `Consumer` plus `MaterialApp` with the same `theme:` and `darkTheme:` wiring as `app.dart` lines 28 and 29. Light mode only. |
| 4 restart, missing, corrupt, unknown, failed write | persistence group | Yes. All five cases have a test. The failed-write test uses a nonexistent subdirectory, a real failure. |
| 5 no layout exception per palette and mode at 200%; invariants across the matrix including Arabic | accessibility group | The per-palette loop (7 x 2) asserts only `takeException` is null. The invariants (tap target, label, contrast) run over the 5-variant matrix, which includes Arabic, but only under the default Indigo theme. The sentence reads as if both hold for every palette. See Nit 1. |
| 6 lint | design-system lint test | The lint (`rawColor`, per-file counts against `test/design_system_lint_allowlist.txt`) is real. A repository search finds no remaining `seedColor`, `purpleStart`, `purpleEnd` or `accentTeal` outside `seedColor:` named arguments. The "about 85" count cannot be re-verified because the constants are gone. |
| 7 not covered | stated openly | Accurate. Also consistent with code: the export writes `themePalette` and import accepts it only when it is a String (`settings_screen.dart` 576, 632 to 634). |

Other doc-to-code claims checked and correct: seven ids in the stated order and default Indigo; seeds equal the table; `scheme()` uses the content variant with no overrides; `ThemePaletteStore` writes `theme_palette.json`, is loaded in `main()` line 62, falls back to Indigo on missing, corrupt or unknown, and keeps the in-memory choice on a failed write; swatch is at least 48 by 48, has a visible name, check and ring when selected, button plus selected plus mutually exclusive semantics; strings `settingsPaletteTitle` and `settingsPaletteHint` exist.

## 4. Findings

### Major 1: The Teal exception rests on inaccurate facts
Scope: section 4 table (Teal row) and rule 1.
- "The previous brand colour": ADR 0003 records the previous seed as `#00B4D8` (HSL hue about 189, closer to the Sky and Cyan area), not `#0D9488`. Only the hue family name ("teal") is shared. The sole justification for breaking rule 1 is therefore imprecise.
- "12 degrees from the success green (HSL hue about 163)": the 163 figure is HCT, not HSL, while section 2 says hues are "always HSL". On the actual `RivoxColors.success` values, Teal is 14 degrees from the light success (160.6) and 23 degrees from the dark success (151.7). The error is conservative, but it re-introduces the mixed-scale problem that stages 5 to 7 asked to remove.
- "Enforced by a test": the test checks only that each hued seed is above HSL 150. It does not measure distance to the success colour in either mode. Note that the dark success hue (151.7) sits 1.7 degrees above the 150 band edge, so the band is effectively "at or past the dark success hue", not "clear of" it.
Fix: say "teal family, like the previous seed (#00B4D8, hue 189 HSL)"; give the success hues in HSL for both modes (161 light, 152 dark) and Teal's gap on that scale; state that the test checks the band, not the gap.

### Major 2: Rule 3 and criterion 1 say "every text pair of the scheme"; the test covers ten named pairs
Scope: section 4 rule 3, section 8 item 1.
The test checks primary, primaryContainer, secondaryContainer, tertiaryContainer, errorContainer, surface (onSurface and onSurfaceVariant), card (surfaceContainerLow, two foregrounds) and the top bar. It does not check `secondary/onSecondary`, `tertiary/onTertiary`, `error/onError`, `inverseSurface/onInverseSurface`, or the higher surface containers. Pages in the app use these roles (snackbars use inverse roles, tertiary is a "brand role" per section 2). The claim is stronger than the evidence, and the earlier stage 7 critique was precisely about contrast claims running past the tests.
Fix: either add the missing pairs to the loop (a few lines) or reword to "the ten role pairs listed in the contrast group".

### Major 3: The usage-level mitigation in section 7 is weaker than it reads
Scope: section 7 row 3 ("Widget accessibility tests on the changed screens").
The invariant suites (`baseline_screens_test.dart`, `design_system_components_test.dart`) pump with the default theme (`pump_screen.dart` line 90 onward uses the current `AppTheme` unless a `theme:` callback is passed), so they run under Indigo only. Only `palette_picker_test.dart` passes a per-palette theme, and only for the picker. A wrong foreground on `primaryContainer` or `tertiary` under Fuchsia dark would not be seen by any test. The row does say "no usage-level sweep ... (known gap)", which is honest, but listing the Indigo-only suites as the mitigation gives a reader the impression that other palettes are exercised.
Fix: state "run under Indigo only" in that row, or run the baseline matrix once per palette (the harness already has a `theme:` parameter). Cheapest honest option is the wording change plus a backlog item.

### Nit 1: Criterion 5 does not say that the invariants run under Indigo only
Scope: section 8 item 5. Split the sentence: "no layout exception for every palette and mode at 200% text; tap-target, label and contrast invariants across the matrix under the default palette".

### Nit 2: Swatch details unresolved from stage 7 Nit 3
Scope: section 3, and `rivox_palettes.dart` doc comment.
The code draws the swatch from the light scheme's `primaryContainer` in both modes (`palette_picker.dart` line 85), so in dark mode the swatch is not the colour the app shows. Unselected swatches have no outline, so Graphite and Indigo against a dark card have no stated non-text contrast. The `seed` field comment in `rivox_palettes.dart` still says it is "also the swatch colour", which is out of date. One sentence in section 3 ("the swatch previews the light-mode container colour") and a fixed comment would close it. The doc is silent on the dark-mode swatch contrast.

### Nit 3: "Everywhere" and "Applies to the whole app" still overclaim in two places
Scope: section 1 goal 3 and the shipped hint string `settingsPaletteHint` ("Applies to the whole app, in light and dark.").
Section 5 correctly lists what does not change (fixed accents, logo, widget, splash). The goal wording and the user-visible hint are stronger than that list. Reword the goal to "every brand-coloured surface" and consider "Changes the app's brand colour" for the string.

### Nit 4: Rule 4 is checked on one role in one mode
Scope: section 4 rule 4, section 8 item 2. The text says "containers, buttons and icons carry the seed's hue"; the test checks light `primaryContainer` only. Say so, or add dark and tertiary.

### Nit 5: Theme mode versus palette resolution order not recorded
Scope: section 5 Storage. Stage 5 Nit 4 and stage 7 Nit 4 asked that the doc note that theme mode (Isar) may resolve after the first frame while the palette is read before it. The text says there is no flash of the wrong palette but is silent on mode. One clause closes it.

### Nit 6: Rollout and open questions have no heading
Scope: sections 5 and 7. The substance exists (default, upgrade behaviour, Fuchsia eye check, info revisit). A reader looking for "rollback" or "open questions" will not find the words. Optional: add two lines to section 5 ("Rollback: remove a palette from the enum; stored ids fall back to Indigo") and name the Fuchsia and info checks as open items with an owner.

### Nit 7: Altitude
Scope: section 3 (swatch size, semantics flags, wrap at 200%) and section 5 (file name, enum shape, provider names). These are implementation details already encoded by the tests; they do no harm and the doc is a record of shipped work, so no action required. Reuse check: a small JSON store duplicates a pattern used by other stores in `lib/core/services`, which the doc justifies (no Isar migration, readable before first frame). No reuse gap found.

## 5. Does the document overclaim anything?

Yes, in four places, all minor: the Teal justification (Major 1), "every text pair" (Major 2), the usage-level mitigation (Major 3), and the "whole app" hint and goal (Nit 3). Everything else (storage, backup, default, persistence behaviour, hue numbers, closest pair, exclusion list, status-versus-fixed-accent split, untested areas) matches the code and the tests.

## 6. Top findings

1. Major: Teal exception uses a wrong "previous brand" fact and an HCT number labelled HSL; real gap to success is 14 (light) and 23 (dark); the test checks only the band above 150.
2. Major: "every text pair of the scheme" is ten pairs in the test; secondary, tertiary, error and inverse roles are unchecked.
3. Major: usage-level mitigation relies on invariant suites that run under Indigo only.
4. Nit: criterion 5 invariants run under the default palette only; swatch previews the light container in dark mode with a stale code comment.
5. Nit: "whole app" wording in goal 3 and the shipped hint string exceeds section 5's own exception list.

No Blocker. The design is simple (one enum, one store, one control, constants deleted), reuses Material `ColorScheme.fromSeed`, and stays at a suitable altitude. The remaining work is wording corrections plus, optionally, a few added test pairs.
