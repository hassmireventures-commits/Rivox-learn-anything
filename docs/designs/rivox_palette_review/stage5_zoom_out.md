# Stage 5: Zoom Out review of rivox_palette_picker.md

Reviewer: Skeptical Architect (Zoom Out), Mode REVIEW. Read-only. Date 2026-11-08.

Verdict: APPROVE WITH CHANGES. Blockers 0, Majors 2, Nits 4.

## Context sufficiency
Passes. The doc states the request, the user-facing result, default, storage, whole-app mechanism, acceptance criteria and out-of-scope list. A fresh reader can tell what and why.

## Is six the right set?
Mostly yes. Evidence checked against D:\Downloads\ui-main (2)\ui-main\apps\v4\registry\themes.ts:
- The registry has exactly 17 chromatic themes (amber, blue, cyan, emerald, fuchsia, green, indigo, lime, orange, pink, purple, red, rose, sky, teal, violet, yellow), as the doc says.
- Hues quoted (blue 264, indigo 277, sky 237 to 243, violet 293, fuchsia 322 to 324, teal 181 to 186) match the OKLCH values in the file.
- The status-hue exclusion removes the right families, and six spread choices is a sane size for one Settings row. The design system has no ranking, so "top" can only be an editorial choice; the doc's rules (status distinct, hue spread, contrast, one hue) are a defensible reading.
- Scope is right: one enum, one notifier, one small store, one control. No custom colours, no picker. The 85-site replacement of fixed brand constants is not creep, it is the only way to satisfy "whole app" (and it deletes code). Reuse is sound: other JSON stores already exist in lib\core\services (ai_engine_mode_store, article_bookmark_store and others), so a small JSON store matches the pattern and avoids an Isar migration.

## Findings

### Major 1: Info status colour collides with Blue and Sky palettes (unaddressed)
Scope: section 3 rule 1, section 4 "Status colours".
Rule 1 only considers error, warning and success. `RivoxColors.info` is a blue/indigo (light 0xFF4659A9, dark 0xFFB8C3FF) and is fixed. Under the Blue and Sky palettes (and near Indigo and Violet) info reads as the primary colour, so an info banner and a primary action look alike, the exact confusion rule 1 claims to prevent. The contrast test only checks 3:1 against surface, not distinguishability. The doc also says status colours are "harmonised toward the indigo seed" (rivox_colors.dart line 9); that no longer holds for other palettes and is not stated. Fix: either state that info is intentionally allowed to match (it is never an action colour, always has an icon and text), or drop Sky/Blue overlap handling by re-deriving info per palette. Doc must pick one and say so.

### Major 2: Eligible-but-omitted themes are unexplained; "removes 8" does not account for the rest
Scope: section 3 selection rules.
The doc lists 8 excluded (rose, red, orange, amber, yellow, lime, green, emerald). That leaves 9 eligible, 6 offered. Pink, purple and cyan are never mentioned. Pink (primary hue about 4) is in the red band and should be in the exclusion list. Purple (302) sits between Violet and Fuchsia and cyan (223) between Sky and Teal; omitting them is reasonable (rule 2, spread) but the doc does not say so. Acceptance criterion 7 requires the reasoning for choices to be stated; for the EGM approval the user asked for, the full 17-to-6 trail must be explicit. Fix: add one line per omitted theme.

### Nit 1: "600 step used for primary buttons in light mode" is inaccurate
Scope: section 3 intro. In the registry, light `primary` is the 700-ish step (indigo oklch 0.457) and the 600 step (0.511) is `sidebar-primary`. The seeds equal the 600 values, which is fine, but the stated justification is wrong. Reword to "the 600 step (the registry's sidebar-primary)".

### Nit 2: Teal exception is thin
Scope: section 3 rule 1. Teal is kept because it is the old brand colour and status has icons or text. Acceptable, and the test band (HSL hue above 150) is a loose proxy rather than the stated HCT hues; the doc and test comment mix HCT (27, 62, 164) and HSL (150) scales. Say once which scale is authoritative. Note the 4.5:1 and icon tests do not cover teal-primary next to success-green side by side.

### Nit 3: Altitude drops in sections 4 and 5
Scope: section 5 (48 by 48dp, semantics flags, "mutually exclusive group", wrap behaviour) and section 4 file names. These are implementation details better left to the code and tests, which already encode them. Not harmful; trim if the doc is meant to stay high level.

### Nit 4: Storage asymmetry with theme mode
Scope: section 4 Storage. Theme mode lives in Isar settings (themeModeProvider in app_providers.dart) while palette lives in a separate JSON file, so the two "appearance" choices have two homes and two backup paths (export/import handles the palette separately in settings_screen.dart). Justified (no migration, no first-frame flash, matches existing JSON stores) but the doc should record that this is a deliberate exception and that mode may still resolve after first frame while palette does not.

## Not found
- No Blocker: no dead-end interface, no speculative feature, no premature optimisation, no reinvention (existing JSON-store pattern reused; Material ColorScheme.fromSeed reused instead of custom tonal code).
- Code matches doc: six enum values with the stated seeds, default Indigo, unknown id falls back to default, 4.5:1 test over all six palettes and both modes, export/import wired in settings_screen.dart, load called in main.dart before first frame, constants search shows only one remaining reference (rivox_palettes.dart).

## Top findings
1. Major: info colour is indistinguishable from Blue/Sky primaries; rule 1 ignores it.
2. Major: pink, purple, cyan omissions unexplained; exclusion list incomplete (pink belongs in it).
3. Nit: "600 step = primary button" is wrong; it is sidebar-primary, primary is about 700.
4. Nit: HCT versus HSL hue scales mixed in the status-distance rule and test.
5. Nit: storage split from theme mode should be recorded as a deliberate exception.
