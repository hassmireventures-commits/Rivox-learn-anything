# Stage 9 codebase details review: rivox_palette_picker.md

Mode: REVIEW (Document Audit). Read-only search of lib, test and docs. Date 2026-11-08.

## Verified true
- Files and symbols exist: lib/core/theme/rivox_palettes.dart (RivoxPalette enum with id, seed, scheme(brightness), content variant, no role overrides, fromId falls back to Indigo), lib/core/theme/theme_palette_store.dart (theme_palette.json, load in lib/main.dart line 62, failed write keeps in-memory choice, corrupt or unknown id gives Indigo), lib/core/providers/theme_palette_provider.dart, lib/app.dart (passes palette to AppTheme.light and AppTheme.dark), lib/features/settings/presentation/palette_picker.dart (Wrap, selected, inMutuallyExclusiveGroup, name label), settings_screen.dart (PalettePicker at line 347, export at 576, import guarded by "is String" at 632-634).
- Seven palettes, seeds match the table exactly. Computed HSL hues: 243, 221, 200, 262, 293, 175, graphite hue-free. Closest pair Indigo/Violet 19 degrees; all pairs at least 12. Success hue 160.6 light, 151.7 dark, so Teal gaps are 14 and 23 as stated. Tests in test/ui_invariants/screens/palette_picker_test.dart cover the above-150 band, 12 degree gap, 10 degree success gap, 12 degree container-hue match, and groups: palette set, distinctness, contrast, AppTheme, persistence, picker, accessibility.
- Removed constants (seedColor, schemeSeed, purpleStart, purpleEnd, accentTeal, sessionCardTint, primaryPurpleGradient, secondaryCoralGradient): zero hits in lib and test, except one legitimate named parameter `seedColor: seed` in rivox_palettes.dart line 46 (ColorScheme.fromSeed argument, not the removed constant).
- Fixed accents still exist in AppTheme (accentGreen, accentOrange, accentPink, accentBlue, brandGold) as spec section 2 says.
- Old brand hex 0xFF4F46E5 appears only in the palette enum. No Colors.purple, deepPurple, teal, indigo, cyan or pink in lib. Remaining raw purple-ish hexes are outside the theme folder but are covered by the lint allowlist or are semantic (learning_domain accents 0xFF6B5BFF and 0xFF9D4EDD, voice_interview_theme hrAccent 0xFF7C4DFF and glowHr, welcome_screen and settings_screen goal-mode 0xFF5B4BDB). See finding 4.
- L10n: app_en.arb has the 9 new keys (settingsPaletteTitle, settingsPaletteHint, seven palette names). abstract app_localizations.dart and all 14 locale files each contain all 9 getters; non-English files carry the English text. The 13 non-English ARBs have none of the keys (consistent with "falls back to English"). No l10n.yaml in the repo, so the generated files are hand-edited as the risk table says.
- Lint test: test/design_system_lint_test.dart exempts lib/core/theme/, lib/shared/design_system/, lib/l10n/; allowlist file has 72 lines; ratchet matches spec section 8 item 6.

## Findings

1. Major. docs/DESIGN_SYSTEM.md section 3.1 (lines 49 and 62) contradicts the spec. It says the Material roles are "generated from the indigo seed #4F46E5" and the status roles are "harmonised toward the indigo seed". Under the picker the seed is the user's palette. rivox_colors.dart header (lines 9-10) also says "harmonised toward the indigo brand seed". The doc has no mention of the palette picker, RivoxPalette, or the rule that raw brand colours must come from the scheme. Fix: say "default Indigo seed; the user can choose any RivoxPalette" and link the spec. Also line 199 "178 raw colours and 84 radii" is historic starting debt, fine, but is not labelled as such.

2. Major. docs/adr/0003-brand-seed-and-scheme-variant.md, which the spec cites as the source for the content variant, still documents AppTheme.schemeSeed, AppTheme.seedColor, purpleStart and accentTeal as live "legacy accent" constants (revision lines 68-71, "70+ call sites", #6366F1). All were deleted. Spec section 1 and 5 refer to ADR 0003 without noting it is stale. Fix: append a revision note to the ADR (constants removed, seed now per palette) or state in the spec that the ADR constant text is superseded.

3. Major. Spec section 5 "About 85 sites ... counted by a repository search" is not reproducible. At HEAD, `git grep` for the removed names (excluding app_theme.dart) gives 99 lines in 40 files (114 including app_theme.dart); per name: seedColor 61 (includes 2 non-AppTheme fromSeed parameter lines), purpleStart 31, accentTeal 10, purpleEnd 7, primaryPurpleGradient 5, secondaryCoralGradient 3, sessionCardTint 2. Note the working tree has many unrelated uncommitted changes, so the exact original baseline is uncertain. Fix: say "about 100 references in about 40 files" or cite the exact command and commit.

4. Major. Spec section 5 "What does not change with the palette" does not list several raw brand-adjacent purples and blues that stay fixed: learning_domain.dart accents (#6B5BFF x4, #9D4EDD, #74B9FF), voice_interview_theme.dart hrAccent and glowHr, welcome_screen.dart and settings_screen.dart line 921 goal-mode colour #5B4BDB (a purple that does not follow the palette inside Settings itself), horizontal_feature_card.dart. Section 8 item 7 says per-screen recolouring is untested, but a reader will expect the "whole app" claim to hold. Fix: add these as fixed domain or feature accents to section 2, or convert them.

5. Nit. rivox_palettes.dart doc comment cites "section 3" for the reasoning; palettes are section 4. It also quotes "blue 264, indigo 277, violet 293" (OKLCH registry hues), which conflicts with the spec statement that registry hues are not quoted and that hues are HSL (Indigo 243, Violet 262).

6. Nit. Spec header says "Stages 8 and 9 (implementation review) follow" and revision 3; stage8_zoom_out.md exists and the review log (section 9) stops at stage 7. Add stage 8 and 9 entries once done.

7. Nit. "17 chromatic colour themes in the reference registry (apps/v4/registry/themes.ts)" and "registry's light primary is nearer the 700 step" cannot be verified from this repository (external reference); state it was checked against a named registry commit.

8. Nit. Spec section 3 says the swatch "shows the palette's primary container colour"; confirmed (palette_picker.dart line 85 uses scheme primaryContainer for the light preview), but the enum doc says "draws the scheme's primary container" without noting it uses the light scheme in dark mode too. Minor, undocumented.

## Counts
Claims checked: about 45. Contradictions of code by spec: 0 hard Blockers (spec matches implementation). Doc-to-doc contradictions: 2 Major (DESIGN_SYSTEM.md, ADR 0003). Other Major: 2 (site count, unlisted fixed purples). Nit: 4. Blockers: 0.

## Verdict
Pass with fixes. The spec accurately describes the code. Update DESIGN_SYSTEM.md and ADR 0003 so they no longer assert an indigo-only, constant-based brand, correct the "about 85" count, and extend the fixed-accents list.
