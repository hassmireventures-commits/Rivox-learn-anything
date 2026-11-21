# Stage 6: Comprehension review of rivox_palette_picker.md

Reviewer: Comprehension Goldfish (fresh reader), Mode REVIEW. Read-only. Date 2026-11-08.

Verdict: APPROVE WITH CHANGES. Blockers 0, Majors 3, Nits 5.

## What this proposes

In Settings, below the System/Light/Dark control, add a "Colour palette" row of seven swatches (Indigo, Blue, Sky, Violet, Fuchsia, Teal, Graphite). Tapping one recolours the whole app in both light and dark mode, and the choice persists. Indigo is the default, so existing users see no change. The seven were picked editorially from the 17 colour themes of the shadcn/ui reference design system, using four rules: distinct from status colours, at least 12 degrees apart in hue, text contrast of at least 4.5:1, and one brand hue per palette. To make "whole app" true, about 85 uses of fixed brand constants are replaced by theme colour roles and the constants are deleted. Status colours, the Android streak widget, the launcher icon, the logo, the splash and the system bars do not follow the palette.

## How the existing system works, per this document

The app already builds its theme from one seed colour (ADR 0003, "content" variant) and most widgets read `Theme.of(context).colorScheme`. Light/dark is stored in the Isar settings database. Status colours live in a `RivoxColors` theme extension and are fixed. About 85 places bypass the theme with fixed brand constants. A lint enforces use of the design system. Settings can be exported and imported as a backup.

## Findings

### Major 1: Section 8 states two facts as settled that the code only partly supports (verified below)
Scope: section 3 rule 1, section 8 "Teal exception" and "Info colour".
The claims "success, warning and error always carry an icon and text" and "progress shown in the primary colour is a bar with a numeric value" are asserted without evidence. The first holds for the shared design-system widgets and fails for several screens; the second holds for most progress bars but not all. Details are in the verification section. The Teal exception depends on these claims, so as written it is not backed. Fix: either soften the wording ("status in shared widgets always has an icon and text; a short list of screens does not, tracked as follow-up") or fix the exceptions and cite the audit.

### Major 2: "Status colours" is used for two different sets, and the doc never says which hold the "constant" guarantee
Scope: section 3 rule 1 versus section 4 "Status colours".
Rule 1 lists error, warning and success. Section 4 says `RivoxColors` holds "success, warning, info". Error is not in `RivoxColors`; it is the Material `colorScheme.error`, which comes from the seed-generated scheme. A reader cannot tell whether error changes with the palette. Section 8 then says all of success, warning and error are fixed. In the code there are also hard-coded greens and oranges outside `RivoxColors` (see verification, point A5). A new reader will not know that "the status colours" are actually three different mechanisms. Fix: one sentence naming where each status colour comes from and whether it is palette-dependent.

### Major 3: Acceptance criterion 1 and 2 are not checkable by a newcomer
Scope: section 6.
Criterion 1 requires "the status colours on each palette's surfaces" to pass 4.5:1, but section 4 does not say what the test compares them against, and the earlier Zoom Out review says the existing test checks status contrast at 3:1 against the surface. Criterion 2 says "no widget reads a fixed brand constant" but `AppTheme.accentGreen` (a fixed non-palette colour) is still used in about 28 places, with fixed oranges (`0xFFE8710A`) and `0xFF27AE60` also in use. The doc lists the deleted constants only by name in section 4 ("`seedColor`, `purpleStart`, `purpleEnd`, `accentTeal`, two gradients"), so the reader cannot tell that `accentGreen` is deliberately kept. Fix: state which fixed colours remain and why, and align criterion 1 with the actual threshold.

### Nit 1: "Hue (design system)" column and "HSL hue of the seed" are different scales and the table uses the first
Scope: section 3 table versus rule 2.
The table gives hues 264, 277, 293 and so on (OKLCH, from the design system). Rule 2 then says palettes are at least 12 degrees apart "HSL hue of the seed" and quotes Indigo/Blue at 13 degrees. Indigo 277 minus Blue 264 is 13 in the table, so a reader assumes the table is the HSL scale. The last sentence of rule 2 tries to explain the scales but does not say the table column is the OKLCH one. Fix: label the column as OKLCH and give the HSL value used by the test.

### Nit 2: Rule 3 says "all six palettes" but the set is seven
Scope: section 3 rule 3, section 6 criterion 1 ("All six palettes").
Section 2, the table and criterion 7 say seven. Either Graphite is not in the contrast test, or this is a leftover from before Graphite was added. A fresh reader cannot tell. Fix: say seven, or say why not.

### Nit 3: Several terms are used without a one-line definition
Scope: sections 3 to 5.
"Content variant" (ADR 0003 is linked at the top but the term is not explained), "600 step" (Tailwind shade scale, explained only in section 8, after first use in section 3), "design-system lint" (what it checks, where it is), and `RivoxColors`/`themeModeProvider` are named but not described. The Related line names ADRs, which is enough for a team member, but section 3 is the first place a reader meets "600 step".

### Nit 4: Section 8 is a changelog mixed with design content
Scope: section 8.
It is clear and each resolution maps to an earlier finding, but the "Teal exception" and "Info colour" paragraphs hold rules that belong in section 3, and sections 3 and 8 now partly repeat each other (the exclusion list appears twice, with pink and purple only in section 8). A reader of section 3 alone gets a different list than a reader of both. Fix: move the full 17-to-7 list into section 3 and leave section 8 as pointers.

### Nit 5: Resolutions are clear for five of six earlier findings; one is only half resolved
Scope: section 8 versus the Stage 5 reviews.
Resolved clearly: info colour collision, pink/purple/cyan omissions, 600-step wording, storage split, native chrome (splash and system bars), Graphite as neutral option, "top" being editorial. Half resolved: the Teal exception. The Inventive Catalyst asked for evidence ("one audit would back it"); section 8 gives an assertion, not an audit result, and the audit now shows exceptions (below). Also open and acknowledged: Fuchsia visual comfort is deferred to an emulator check, which is a reasonable and clearly stated open item.

## Verification of the two claims (code under lib)

### Claim A: status colours (success/warning/error, RivoxColors) are used with an icon and text, not colour alone

Holds for the shared components that consume `RivoxColors`:
- `lib/shared/design_system/rivox_alert.dart` lines 41-52, 67-73: every variant (neutral, destructive, success, warning, info) has a default icon and a title text.
- `lib/shared/widgets/tonal_icon.dart` lines 27-40: the info and error tones always show an icon (the widget is an icon on a container). Meaning relies on the icon, and it is wrapped in `ExcludeSemantics`, so it needs adjacent text from the caller.
- `lib/shared/design_system/rivox_badge.dart` lines 53-88: success, warning, destructive and info variants always render a text label; the icon is optional (`icon != null`). Text is present, so not colour alone. `RivoxBadge` is not constructed anywhere else in `lib` (only its own definition), so it is not exercised.
- `lib/shared/widgets/ai_status_badge.dart` lines 26-124: status uses an icon plus text label (online, connecting, no connection, unavailable). Holds. Note it uses its own hard-coded greens, ambers and reds (`AppTheme.accentGreen`, `0xFFF28B82`, `0xFFFDD663`), not `RivoxColors`.
- `lib/features/chat/presentation/chat_inline_quiz_card.dart` lines 142-152: correct/incorrect has an icon (check or info) and text ("Correct." / "Not quite."). Holds.
- `lib/features/learn/presentation/path_map_view.dart` lines 103-130: done steps show a check icon, locked a lock icon, current a number. Holds.

Does NOT hold (colour carries the status, with weaker or no icon):
- A1. `lib/features/settings/presentation/providers_screen.dart` lines 586-590: connection test result is text only, coloured `Colors.green` for success and `colorScheme.error` for failure. There is text, but it is a plain coloured line with no icon, and the text for success versus failure differs. Text is present, so this is borderline; no icon.
- A2. `lib/features/quiz/presentation/quiz_play_screen.dart` lines 1127-1139: the mock exam timer text and bar switch to `Colors.red` when urgent, versus orange otherwise. The urgency is shown only by colour (the time value itself is text, but "urgent" is colour-only). Same file lines 797-799: the per-question timer ring turns red at 5 seconds or less, again colour-only, though the number is visible.
- A3. `lib/features/quiz/presentation/results_screen.dart` lines 340-364: mock pass/fail text is coloured green or orange, and the text itself says passed/failed. Holds because of the text; no icon.
- A4. Many form/validation lines use `colorScheme.error` as plain text colour with no icon (for example `lib/features/exam/presentation/mock_create_screen.dart` line 314, `lib/features/onboarding/presentation/welcome_screen.dart` lines 847 and 1051, `lib/features/settings/presentation/settings_screen.dart` lines 1449 and following, `lib/shared/widgets/built_in_quota_dialog.dart` line 101, `lib/features/career/presentation/drill_create_screen.dart` line 272). These are text, so the message is not colour alone, but they carry no icon. The doc's phrase "icon and text" is not true for them; "icon or text" is.
- A5. `AppTheme.accentGreen` (`lib/core/theme/app_theme.dart` line 26) is a fixed green used outside `RivoxColors` for career card tinting and progress (`lib/features/dashboard/presentation/dashboard_screen.dart` lines 525-619, `lib/shared/widgets/dashboard/progression_strip.dart` lines 153-162, `lib/features/quiz/presentation/quiz_play_screen.dart` line 931 as quiz option colour D). Under Teal this is a green next to a teal primary, exactly the pairing rule 1 worries about, and it is not a "status" component. Fixed oranges and `0xFF27AE60` appear in `skill_matrix_screen.dart` lines 98-99 and 207-208 and `dashboard_screen.dart` lines 460-461.

Conclusion on A: partly holds. The design-system components (alert, badge, tonal icon) and the AI status badge pair colour with an icon and text. The wording "always carry an icon and text" is too strong: in a number of screens status is expressed by text colour plus text, without an icon, and in the timers by colour alone for the urgent state (A2). Recommend rewording to "by text, and by an icon in the shared status components", and noting A2 as a known colour-only case (it is red versus orange, not affected by the palette).

### Claim B: progress shown in the primary colour is a bar with a numeric value

Holds (primary-coloured determinate progress has a visible number):
- `lib/shared/widgets/dashboard/dashboard_charts.dart` lines 301-318: circular ring in `colorScheme.primary` with a centred "N%" and a minutes text. Holds.
- `lib/features/learn/presentation/path_detail_screen.dart` lines 642-662: bar plus `pathProgressHeader` and `learnModulesProgress` text with counts. Holds (bar uses the theme default, which is primary).
- `lib/features/chat/presentation/chat_inline_quiz_card.dart` lines 62-75: bar uses the theme default (primary) with an "answered/total" text above it. Holds.
- `lib/features/quiz/presentation/quiz_play_screen.dart` lines 690 and 739-757: bar plus "Question n of N" text in the app bar. Holds; the semantics also exposes the percentage.
- `lib/features/onboarding/presentation/welcome_screen.dart` lines 506, 538 and 566-580: primary bar plus the "Step n of N" text (line 506, 538). Holds.
- `lib/shared/widgets/dashboard/progression_strip.dart` lines 159-170: bar in `scheme.primary` (green when done) with a text line above. Holds. Lines 91-98: the level bar in `domain.accent` has "Lv N" beside it (a level number, not the progress fraction); the bar itself has no numeric progress value.
- `lib/shared/widgets/dashboard/achievement_badges.dart` lines 289-300: primary bar (when unlocked) or grey with no visible numeric value in the viewed lines (title only above it). Does not hold for this one.

Does not hold or not a bar:
- B1. `achievement_badges.dart` lines 289-300: primary-coloured progress bar without a numeric value in the visible code (title text only).
- B2. `progression_strip.dart` lines 91-98: the small 56dp level bar has "Lv N", not the fractional progress; no percentage.
- B3. `history_screen.dart` lines 683-688: a small primary spinner (indeterminate) with "showing loaded of total" text; fine, and not a progress bar. Lines 746-760 use a `kindColor` ring with "N%". Holds.
- B4. Indeterminate spinners and loaders (about 70 `CircularProgressIndicator` uses, for example `chat_action_chip.dart` line 55 in primary) are not progress and have no number; the doc's claim concerns progress, so these do not count, but the sentence "progress shown in the primary colour is a bar with a numeric value" does not distinguish them.

Conclusion on B: mostly holds. Main exceptions are the achievement badge bars (B1) and the level bar (B2). Because the claim is used to justify Teal sitting next to success green, the relevant question is whether green and teal progress can be confused; the green progress cases (`progression_strip.dart` line 162, `dashboard_screen.dart` lines 580-586) are paired with a coloured percentage or "done" text, so the confusion risk is low. The claim should say "most", name the two exceptions, or add the value.

## Top findings
1. Major: the Teal exception rests on two claims that are only partly true in the code (status without icon in several screens, colour-only urgent timers, two progress bars without a number); soften or fix.
2. Major: "status colours" mixes three mechanisms (`RivoxColors`, `colorScheme.error`, hard-coded greens and oranges); say which are palette-dependent.
3. Major: acceptance criteria 1 and 2 are not checkable as written (threshold mismatch with the existing 3:1 status test; `AppTheme.accentGreen` and fixed oranges remain and are unexplained).
4. Nit: "six palettes" in rule 3 and criterion 1 versus seven everywhere else.
5. Nit: hue scale (OKLCH table versus HSL rule 2) and the duplicated exclusion list across sections 3 and 8.
