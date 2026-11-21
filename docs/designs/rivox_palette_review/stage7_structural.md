# Stage 7 structural review: rivox_palette_picker.md

Reviewer: Structural Goldfish. Mode: REVIEW (Document Audit). Standard: feature-spec-standard.md. Document was read only, not edited.

## Structure map

H1 title, a three-line header (Status, Owner, Related), then eight H2 sections with no H3 anywhere:
1 Request, 2 What the user gets, 3 The seven palettes, 4 How it works, 5 The control, 6 Acceptance criteria, 7 Out of scope, 8 Review resolutions (EGM Stage 5).

Heading levels are sequential and there are no skipped levels. Tables and lists are well formed. Section 8 uses bold run-in labels as pseudo-headings. That is the only formatting irregularity.

## Verdict

Needs revision before it passes as a feature spec. The content is strong and mostly correct, but the standard's named required sections are absent or hidden inside section 8. The ordering also makes a fresh reader meet the rationale last. Counts: 1 Blocker, 6 Major, 5 Nit.

## Findings

### Blocker

**B1. No Alternatives Considered section (Alternatives Rule).**
Scope: whole document. The standard fails any spec that proposes one path without documented rejected alternatives. Fragments exist (section 3 selection rules, section 8 "Why these themes", the Teal swap to Cyan, the storage exception, the info colour decision), but these are palette-choice rationale and review patches. They do not evaluate architecture alternatives. Missing, with concrete trade-offs:
- Seed-generated schemes with the content variant, versus hand-tuned per-palette schemes.
- Replacing the fixed constants (about 85 sites) versus keeping them and tinting.
- Isar settings field versus JSON file, as the one-line "Storage exception" paragraph in section 8 is the only treatment.
- Per-palette info colour versus fixed.
- Dynamic wallpaper colour (currently only a one-word exclusion in section 7).
- A curated set of 7 versus a free colour picker.
Add a section "Alternatives considered" in the form option, rejected because, trade-off.

### Major

**M1. No Risks and Mitigations section.**
Scope: sections 3 (Teal), 8 (Teal exception, Info colour, Open check, Fuchsia dark). The standard requires risks, failure modes and mitigations to be called out. They exist only as review resolutions, so a reader of sections 1 to 7 sees no risks. Gather them into one table: risk, severity, mitigation, owner. Rows: Teal confusable with success, info versus primary similarity, Fuchsia dark saturation, corrupt or missing file, contrast regression when a palette is added, 85-site migration regressions, native widget mismatch, text-only error lines.

**M2. No Problem Statement or Goals; Non-Goals are located far from them.**
Scope: sections 1, 2, 7. Section 1 is a verbatim user quote, not a problem or motivation. There is no goals list (the user gets a section in section 2 acts as a goal but is described as behaviour). Non-goals sit in section 7, after the acceptance criteria. Restructure to Problem, Goals, Non-goals together at the top; keep the quote as one line of provenance.

**M3. Section 8 should be folded into the body.**
Scope: section 8. It is a patch log, not a role in a spec. Roughly 80 percent of it is normative content that belongs where a reader looks for it, and the document currently says each fact twice (see M4). Recommended mapping:
- "Why these themes and not the others", "Exclusion list" -> section 3 (as the rationale under the table, one exclusion list only).
- "Seed step" -> section 3, directly under the table.
- "Teal exception", "Info colour", "Open check" -> the Risks section (M1) and Alternatives (B1).
- "Storage exception" -> section 4 Storage bullet, plus Alternatives.
- "Not themed, added" -> section 4 "Not themed" bullet (merge splash and system bars).
- "Which colours change with the palette" -> section 4, as the core behaviour statement, ideally a three-row table.
- "Glossary" -> near the top after the header, or removed with terms defined on first use.
Keep only a short change log (2 to 4 lines: date, stage, what changed) at the foot or in the header. Delete the "Review resolutions" heading as a section.

**M4. Duplicated statements (several definitions, no single source).**
Scope: sections 3, 4, 6, 8. Specific repeats:
- Exclusion list appears three times: rule 1 in section 3, first paragraph of section 8, and the final paragraph of section 8, which is itself labelled "single source" and so contradicts the document by being the third copy.
- Teal reasoning: table row, rule 1, section 8 Teal exception, acceptance criterion 7.
- Indigo and Blue closeness: rule 2 and section 8 Why these themes.
- Seed definition: section 3 intro, section 8 Seed step, Glossary.
- Not themed: section 4 and section 8 "Not themed, added".
- Status colours fixed: section 4, section 8 Info colour and "Which colours change".
- Storage and backup: section 4 and section 8 Storage exception.
- Hue scale: table header, rule 2, Glossary.
Fixing M3 removes most of these; also have acceptance criterion 7 cite rules 1 to 4 rather than restate them.

**M5. Hue scale is internally inconsistent in section 3.**
Scope: section 3 table and rule 2. The table "Hue (design system)" column is OKLCH from the reference registry, while rule 2 says distinctness is enforced in HSL of the seeds, yet the same rule quotes "Indigo (277) and Blue (264) ... 13 degrees", which are the table's numbers, not HSL. My own HSL computation from the seed hex values gives about 243 for Indigo and 221 for Blue (22 degrees apart), so the quoted 13 degrees is not the figure the test enforces. The Glossary admits the two scales differ, but the rule still mixes them. Add an HSL column that is the test input, state the closest pair from that column, and relabel the OKLCH column as reference only. Also the status band is given in three scales (Material HCT 27/62/164, OKLCH, HSL 0 to 150) in a single paragraph; present them in one small table.

**M6. Required spec content missing or thin: testing and rollout, open questions, dependencies.**
Scope: sections 4, 6. There is no section covering test plan (the tests are named only inside rule 2 and 3), rollout and rollback (default Indigo is in section 2 only), or an Open questions list (the "Open check" on Fuchsia is a de facto open question sitting inside the review log). Section 4 has no data-flow description beyond bullets (load in main(), provider, MaterialApp). Add short sections: Test plan (map each acceptance criterion to a test or manual check), Rollout (default, flag or none, rollback = revert to Indigo), Open questions.

**M7. Acceptance criteria are not traceable to the rules and partly disagree with them.**
Scope: section 6 versus section 3. Rule 3 states a 4.5:1 text contrast test; criterion 1 adds a 3:1 non-text test and a status-icon readability condition that appear nowhere in the rules or section 5. Criterion 4 requires Arabic and 200% text, but section 5 mentions only 200% text and says nothing about RTL layout of the swatch row. Criterion 2 mixes a behaviour claim with a lint claim. Number criteria consistently, tie each to a rule or section, and state the 3:1 rule in section 3.

### Nit

**N1. Ordering: rationale before mechanism, control split in two.** Section 2 (user view) and section 5 (the control) describe the same UI and should be adjacent or merged; section 3 (selection rationale) interrupts the flow between user view and architecture. Suggested order: header, problem, goals and non-goals, user experience (incl. control), palette set and rules, architecture, alternatives, risks, test plan and acceptance, rollout, open questions, change log.

**N2. Section 4 is a flat bullet list of unlike things.** Palettes, theme, state, storage, backup, whole-app guarantee, status colours and not-themed mix components with scope decisions. Use H3 headings (Components, Persistence and backup, Scope of change) so the 85-site migration and the not-themed list are findable.

**N3. Header block is incomplete.** "Status: Revised after EGM Stage 5" is a revision note, not a status (draft, approved, implemented). Add a created date, a version or last-updated date, and links to the backlog item referenced in section 8 and to any ADR for the storage exception, which departs from the existing settings pattern and arguably merits one.

**N4. Section 8 bold run-in labels act as headings** and are not navigable or linkable; moot if M3 is accepted, otherwise promote to H3.

**N5. Rule 2 is overloaded.** It combines a requirement, an exception rationale, and a scale definition in one paragraph. Split into the rule, the enforcement, and a note (or move the scale definition to the new hue table in M5).

## Top recommendations in order

1. Add Alternatives considered (B1) and Risks and mitigations (M1), sourcing content from section 8.
2. Dissolve section 8 into sections 3 and 4, the new Risks section and a short change log (M3, M4).
3. Fix the hue-scale table and the 13-degree claim (M5).
4. Add Problem and Goals up front, Test plan, Rollout and Open questions (M2, M6).
5. Align acceptance criteria with the rules and number them for traceability (M7).
