# Stage 7 style review: rivox_palette_picker.md

Reviewer: Style Goldfish (Mode: REVIEW, Document Audit). Document reviewed read-only, lines 1-94.

Project rule check: a search for U+2014 (em-dash), U+2013 (en-dash) and the common emoji and symbol ranges returned zero matches. Compliant.

Counts: Blocker 0, Major 5, Nit 7.
Verdict: PASS WITH REVISIONS. The prose is dry and mostly factual. The main problems are one mixed hue scale that makes two numeric claims unverifiable, three overclaims, and repeated or scattered content.

## Major

**M1. Hue scales are mixed inside rule 2 and the Teal claims.**
Scope: section 3 table and rule 2 (lines 21-28, 34); section 8 "Teal exception" (line 80); glossary (line 92).
The table column "Hue (design system)" holds OKLCH values. Rule 2 says the 12 degree test uses HSL hue of the seed, then states "Indigo (277) and Blue (264) are the closest pair at 13 degrees", which is the OKLCH difference. The HSL hues of those seeds are different numbers (Indigo near 243, Blue near 221 by my arithmetic from the hex values), so the 13 degree figure is not the figure the test enforces. Section 8 says Teal (181) is "17 degrees" from success green (164), which subtracts an OKLCH hue from a Material HCT hue, two different scales. The glossary admits the numbers differ but is placed at the end. A reader cannot verify any distance claim.
Action: label the column "Hue (OKLCH)", give the HSL hue of each seed in a second column, quote the closest-pair distance in HSL (the scale the test uses), and state the Teal-to-success distance on one named scale. Move the scale definition to the first place hues appear. The phrase "with the HSL excluded band roughly 0 to 150" is also unclear (what is excluded, from what); rewrite as one sentence.

**M2. "Whole-app guarantee" overclaims (CALIBRATE).**
Scope: section 4, line 45; section 6 item 2; section 2 "recolours the whole app".
The heading promises a guarantee, but line 47 and section 8 (line 90) list parts that do not change: widget, launcher icon, native splash and system bars, and legacy fixed constants (accentGreen, accentOrange, accentPink, accentBlue, brandGold, literal oranges and greens). "About 85 places" is an unsourced count. Acceptance item 2 ("every screen") conflicts with the legacy constants.
Action: CALIBRATE. Rename to "Coverage" and say "all brand-role colours change; the exceptions are listed in section 4 and section 8". Cite how the 85 was counted (search term, date) or drop the number. Rewrite item 2 to "no widget reads a removed brand constant".

**M3. Absolute and unprovable claims in the table and section 2 (CALIBRATE).**
Scope: Graphite row (line 29); section 2 (line 15); table "Why" cells (lines 22-28).
"It can never be confused with a status colour" is absolute; a grey primary can still resemble a disabled or neutral state. "Nobody sees a change until they choose one" is likewise absolute, and is only true if the default and the current seed are identical and the scheme generator is unchanged. "The most familiar, Google-like blue" and "A calm, hue-free option" are subjective, and "Google-like" is an unverified brand comparison.
Action: CALIBRATE to "is not in a status hue range" and "existing installs keep the current Indigo scheme (verified by a golden comparison)", if that evidence exists. Replace the subjective cells with the measurable reason (for example "hue 264, closest standard blue").

**M4. Present tense describes unbuilt and unverified behaviour (CALIBRATE).**
Scope: section 4 (lines 40-47), section 5 (lines 51-56), status line (line 3).
The document is a design, yet it says "is announced to screen readers", "keeps working at 200% text", "Enforced by a test" and "so there is no flash of the wrong palette" as established facts. Claims about tested behaviour must match evidence, and none is cited. The status line says "Revised after EGM Stage 5" without saying whether the implementation exists.
Action: CALIBRATE. State in the status line whether this is a proposal or a record of shipped work. If a proposal, use "must" or "will" and tie each to its acceptance criterion in section 6. If shipped, cite the test file names.

**M5. Redundant and drifting exclusion content across sections 3 and 8.**
Scope: line 33, line 76, line 94.
The excluded set is stated three times and the copies disagree: rule 1 lists "rose, red, orange, amber, yellow, lime, green and emerald" (no pink, no purple, no cyan); section 8 adds pink, purple and cyan; the "single source" list at line 94 is last in the document. A "single source" that sits after two copies, with no pointer from the earlier ones, invites further drift. Section 8 also patches section 3 rather than being merged into it (Teal rationale appears in rule 1, rule 2 context, section 6 item 7 and section 8; Indigo-versus-Blue rationale appears in rule 2 and section 8).
Action: DROP the duplicates. Keep one exclusion list in section 3 (status band and redundant), have rule 1 and section 8 point to it, and fold section 8 into the sections it amends (or keep it as a short change log with no restated rationale).

## Nit

**N1. Terminology: "theme", "palette", "colour theme", "theme mode".**
Scope: lines 9, 13, 19, 42, 45, 92.
"Theme" means the user's light or dark mode, the reference design system's "colour themes", Flutter `ThemeData`, and `AppTheme`. "Chromatic themes" is jargon. Pick: "palette" for the user-facing set, "theme mode" for System, Light, Dark, and "reference theme" only when citing shadcn. Use it consistently. Also "brand colour", "seed", "primary" and "brand hue" overlap; define "seed" at first use (it is defined only in the glossary, line 92) and use "brand role" for scheme roles.

**N2. Glossary placed after the text that needs it.**
Scope: line 92. Move to just after section 1 or fold each term into first use. "Content variant", "600 step" and "seed" are used from section 3 onward.

**N3. Inconsistent spelling of the same noun.**
Scope: line 3, 5, 76-90. The doc uses British "colour" in prose and American "color" is absent, which is fine, but identifiers (`ColorScheme`, `colorScheme.error`) mix in mid-sentence. No change needed beyond keeping identifiers in code font. Line 17 "Source of the choices" and line 19 "The seed of each palette is that theme's colour at the 600 step" should keep code font for `RivoxPalette`-style names consistently; "Indigo", "Teal" etc. are sometimes bold-less table cells and sometimes prose; harmless.

**N4. Wordy or filler phrases.**
Scope: line 13 "recolours the whole app at once"; line 19 "each one brand hue with neutral supporting colours"; line 29 last sentence (46 words in one cell); line 45 (long list inside one bullet); line 80 (one 90-word sentence group).
Action: split the Graphite cell into two sentences or move the base-colour rationale to a note under the table. Break line 45 into three short bullets (what was found, what replaced it, how it is prevented). Break line 80 into mitigation, known gaps, and swap cost.

**N5. Section 8 headings are bold run-in labels, not headings.**
Scope: lines 76-94. Bold lead-ins make the section hard to scan and cross-reference ("section 8" cannot point to an item). Use level-3 headings or a numbered list.

**N6. Tentative wording without a reader decision (DROP or RELOCATE).**
Scope: line 82 "Revisit if a screen ever shows info as colour alone"; line 88 "visual comfort is checked on the emulator before release".
The first has no owner or trigger; either assign it to a backlog item or drop it. The second is a concrete pre-release decision and is fine, but should name who checks and which acceptance item it belongs to (it is not in section 6). KEEP the Teal "mitigation is partial" sentence and the Teal swap cost sentence: they name a concrete operator decision and match the stated evidence.

**N7. Minor clarity.**
Scope: line 36 "Material's `content` variant (ADR 0003)" appears as a selection rule but is an implementation choice, not a rule a palette can "fail"; move to section 4. Line 56 "labels wrap or ellipsize" leaves two behaviours; pick one. Line 58 "as for every new string" is unverifiable shorthand; say "per the project fallback rule" and cite the doc.

## Summary of top findings
1. Mixed OKLCH, HSL and HCT hue scales make the 13 degree and 17 degree claims unverifiable (M1).
2. "Whole-app guarantee" and "can never be confused" and "nobody sees a change" overclaim; calibrate (M2, M3).
3. Design stated as shipped fact; the status line does not say which (M4).
4. Exclusion list repeated three times with disagreeing contents; section 8 patches rather than merges (M5).
5. Term "theme" carries four meanings; define seed and glossary terms before use (N1, N2).
