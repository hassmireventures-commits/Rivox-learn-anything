# Stage 7: Design Critic review of rivox_palette_picker.md

Reviewer: Design Critic Goldfish, Mode REVIEW (Document Audit). Read-only on the document. Date 2026-11-08.

Verdict: APPROVE WITH CHANGES. Blockers 0, Majors 3, Nits 8.

Scope: design soundness only. Inputs: the design doc (sections 1 to 8) and the Stage 5 and Stage 6 reports. I did not re-audit the code; Stage 5 and 6 already did. The Stage 5 and 6 findings (info colour, omitted themes, 600 step, storage exception, six versus seven, status mechanisms, criterion thresholds, duplicated exclusion list) are now resolved in the text. The findings below are new or were not fully closed.

## Does the design meet the request?

Request: choose a palette in Settings under light/dark, top palettes from the design system, applies to the whole app.

- Placement and control: yes. A swatch row under the Appearance card, independent of mode, persisted, default Indigo.
- "Top ones from the design system": met in the weak, editorial sense. The registry has no ranking, and the doc says so. Note that only the hue family and name come from the design system. The actual colours are Material-generated from a Tailwind 600 seed, so they are not the shadcn tokens, and Graphite is a base colour added from a different axis. Section 8 says part of this; section 3 should say it plainly (Nit 6).
- "Approved by EGM": the selection rules and exclusion list give a reviewable trail. Adequate.
- "Whole app": the mechanism is right (delete the constants so they cannot return) but the claim as written in section 2 is stronger than what sections 4 and 8 deliver (Major 2).

## Findings

### Major 1: "Nobody sees a change until they choose" contradicts the replacement of fixed constants
Scope: section 2 (default and no change), section 4 (whole-app guarantee), section 6 criterion 6.
Section 4 replaces about 85 uses of `seedColor`, `purpleStart`, `purpleEnd`, `accentTeal` and two gradients with theme roles (`primary`, `primaryContainer`, `secondaryContainer`, `tertiary`), and gives as the reason that a fixed constant "cannot adapt to dark mode". A role-based colour and a hand-picked fixed colour are not the same pixels. Under Indigo, those 85 sites will render differently from today (different tone, especially in dark mode, and gradients become flat or tonal fills). So criterion 6 is either false or only true for the scheme itself. As written it cannot be confirmed: nothing says what "no change" is measured against.
Recommendation: restate the promise as "the Indigo scheme equals today's scheme; widgets that used fixed brand colours move to the nearest theme role and may differ slightly", and add a checkable criterion: a golden image or colour-diff of the key screens (dashboard, settings, quiz play, results, onboarding) before and after under Indigo, with a stated tolerance or a reviewed list of intended differences. If a true no-change guarantee is wanted, the design must keep the old values for Indigo, which the replacement approach does not do.

### Major 2: "Recolours every screen" is overpromised and criterion 2 does not test it
Scope: section 2, section 4 ("Not themed", legacy constants), section 8 ("Which colours change"), section 6 criterion 2.
Section 2 says tapping a swatch "recolours the whole app". Section 4 and 8 then list what does not follow: the home-screen widget, launcher icon, brand logo, splash, system bars, `RivoxColors`, `colorScheme.error`, and the legacy fixed constants (`accentGreen`, `accentOrange`, `accentPink`, `accentBlue`, `brandGold`, literal oranges and greens), which are allowlisted and still used widely (Stage 6: accentGreen in about 28 places). Some of these are decorative rather than semantic (accentBlue, accentPink, domain accents), so under Blue, Sky or Fuchsia a screen will mix the palette with a fixed blue or pink next to it. The design accepts this but does not say it in the user-facing promise.
Criterion 2 is a negative static check ("no widget reads a fixed brand constant; the lint finds no new raw colours"). That proves the constants are gone, not that every screen changes when the palette changes, and the lint allowlist is exactly what lets fixed colours stay. It is checkable but it checks the wrong thing.
Recommendation: (a) reword section 2 to "all brand-coloured surfaces", and name the fixed families in one sentence; (b) add a positive test: for each palette, pump a representative set of screens (or a route sweep) and assert that the primary role appears and the old brand indigo does not; or at minimum a golden per palette for dashboard and settings; (c) state which allowlisted decorative accents (accentBlue, accentPink) are in or out of scope, since they are the ones most likely to clash.

### Major 3: The contrast criteria prove the scheme, not the usages
Scope: section 3 rule 3, section 6 criterion 1 and 5.
Rule 3 and criterion 1 test text pairs inside the generated `ColorScheme` (onPrimary on primary, and so on) plus the top bar. That is necessary but the risk in this change sits elsewhere: 85 sites now consume roles, and each site chooses its own foreground. A widget that puts white or `onSurface` text on `primaryContainer` or `tertiary` can fail 4.5:1 under one palette and pass under another, and no scheme-pair test sees it. In dark mode primary is a light tone, so any leftover "white on primary" breaks. Fuchsia dark is already flagged by the doc as the riskiest and is only covered by an emulator eyeball.
Recommendation: add a usage-level criterion. For the replaced sites, require the foreground to be the paired `onX` role (a lint or code review checklist), and add a contrast sweep that renders the key screens in all seven palettes and both modes and checks text/background pairs from the rendered tree (or goldens reviewed by a person, with the list of screens named in the doc). Without that, criterion 1 will pass while the app still has unreadable text.

### Nit 1: The stated closest pair is wrong on the stated scale
Scope: section 3 rule 2 and table.
Rule 2 says distinctness is measured in HSL hue of the seed and gives Indigo/Blue as the closest pair at 13 degrees. 277 and 264 are the OKLCH hues from the table. In HSL the seeds are roughly: Indigo 243, Blue 221, Sky 200, Violet 262, Fuchsia 293, Teal 175. The closest HSL pairs are Indigo/Violet at about 19, Blue/Sky at about 21 and Indigo/Blue at about 22. The 12 degree test still passes with margin, so nothing breaks, but the document asserts a number on a scale it does not belong to, and three hue scales (OKLCH table, HSL test, HCT status) are in play. The glossary admits it; the rule text should state the HSL figures, and the table column should be labelled OKLCH.

### Nit 2: Rule 1 reads as absolute and then has an exception
Scope: section 3 intro to rules and rule 1.
"A palette that fails any rule is not offered" is followed by Teal, which sits 17 degrees (OKLCH) from success green and is kept by exception. The exception is stated honestly in section 8, but the rule should say "unless an exception is recorded here", otherwise criterion 7 ("obey the selection rules") is self-contradictory for Teal. The "excluded band 0 to 150 HSL" is also an arbitrary proxy with no minimum distance stated for Teal (175 HSL is 25 degrees from the band edge, 17 degrees from success in OKLCH). Pick one figure and one scale for "distinct from status".

### Nit 3: The swatch itself has no non-text contrast requirement
Scope: section 5, criterion 5.
Each swatch shows the seed. In dark mode the seeds for Graphite (#52525B), Indigo and Violet are low contrast against a dark card (roughly 2 to 3:1 by estimate). The text label and check mark make the control usable, so this is not a blocker, but the swatch boundary is the visual target. Also, the swatch shows the seed, while the actual primary in dark mode is a lighter tone, so the preview is not what the app will look like. Recommend an outline ring at 3:1 and a sentence that the swatch previews the seed, not the resolved role.

### Nit 4: Backup and live-apply paths have no acceptance criterion
Scope: section 4 Backup, section 6.
Criterion 3 covers restart and a corrupt file. It does not cover: import applies the palette immediately and persists it; import of an unknown id (from a newer version) falls back without error; a failed store write (disk full) keeps the in-memory choice and does not crash. Add one criterion each, or one combined criterion. Also record that theme mode (Isar) can resolve after the first frame while palette is loaded before it (Stage 5 Nit 4; the exception is recorded, this asymmetry is not).

### Nit 5: Colour-vision deficiency is not considered
Scope: section 3 rules.
Rules 1 and 2 reason about hue angles, which a protan or deutan user does not perceive the same way. Teal versus success green and Fuchsia versus error red are the pairs most likely to collapse. The icon-or-text mitigation covers it partly (the doc already admits text-only error lines). Add a line that status meaning never depends on hue, or run one simulation over the seven palettes.

### Nit 6: "From the design system" should be defined once, in section 3
Scope: section 3 intro, section 8 "Seed step".
State that the design system supplies names and hue families, the seeds are our Tailwind 600 choices, and the displayed colours are Material-generated (content variant) so they differ from the registry's own tokens. This is the honest answer to the request wording and heads off a later "why does Blue not match shadcn blue" question.

### Nit 7: Off-screen colour surfaces are not enumerated
Scope: section 4 "Not themed", section 7.
Listed: widget, launcher icon, logo, splash, system bars. Not mentioned: notification accent colour, shared or exported images and cards, any PDF or web export, and the in-app logo shown on welcome and about screens beside a now-fuchsia UI. State in or out for each, so "whole app" has a closed boundary.

### Nit 8: Theme animation and reduced motion; stale status line
Scope: section 4 State, header.
"MaterialApp animates the change" should say it honours the system reduce-motion setting (or that the duration is short and acceptable). The header says "Revised after EGM Stage 5" but the text already contains Stage 6 resolutions (seven palettes, softened Teal claim, status mechanisms); update to Stage 6.

## Testability summary

| Rule or criterion | Checkable as written? |
|---|---|
| Rule 1 distinct from status | Partly: band check yes, Teal exception by statement, scales mixed (Nit 1, 2) |
| Rule 2 12 degrees apart | Yes (HSL test), but the quoted figure is wrong (Nit 1) |
| Rule 3 contrast 4.5:1 | Yes for scheme pairs; not for usages (Major 3) |
| Rule 4 one brand hue | Weakly: Graphite has no hue, so it is vacuous there |
| Criterion 1 contrast 4.5, 3:1 icons | Yes, scheme level only |
| Criterion 2 whole app | Checks constants are gone, not that screens recolour (Major 2) |
| Criterion 3 restart, corrupt file | Yes |
| Criterion 4 no layout exception | Yes, but the matrix (7 palettes x 2 modes x phone/tablet x 200% x Arabic) should be listed |
| Criterion 5 accessibility | Mostly; swatch contrast missing (Nit 3) |
| Criterion 6 no change for existing users | No, contradicted by section 4 (Major 1) |
| Criterion 7 rules and Teal reasoning | Yes, once the rule wording admits exceptions (Nit 2) |

## Contradictions found

1. Section 2 and criterion 6 ("no change") versus section 4 (85 fixed colours replaced by roles that adapt to dark mode).
2. Section 2 ("recolours the whole app") versus sections 4 and 8 (list of fixed and not-themed colours, allowlisted accents).
3. Section 3 rule 1 absolute wording versus the Teal exception.
4. Section 3 rule 2 says HSL and quotes an OKLCH figure.
5. Header status (Stage 5) versus content (Stage 6 changes applied).

## Top findings

1. Major: the default-unchanged promise and criterion 6 are contradicted by the constant-to-role replacement; define the baseline and add a before/after check.
2. Major: "whole app" is overpromised and criterion 2 only proves constants are deleted; add a positive per-palette screen test and name the fixed accents.
3. Major: contrast tests cover scheme pairs, not the 85 replaced usages; add a usage-level sweep.
4. Nit: closest-pair figure and scales (OKLCH versus HSL) do not agree with the rule text; HSL closest pair is about 19 degrees.
5. Nit: rule 1 is absolute but has the Teal exception; swatch dark-mode contrast, import/backup criteria and colour-vision are not covered.
