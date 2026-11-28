# Verdict: rivox_palette_picker.md (revision 3 plus stage 9 log line)

Synthesizer: EGM, Mode REVIEW. Date 2026-11-08. Read-only on spec and code.

Inputs: stage5_zoom_out, stage5_inventive_catalyst, stage6_comprehension, stage7_design_critic, stage7_structural, stage7_style, stage8_zoom_out, stage9_implementation_readiness, stage9_codebase_details.

Reviewer status: all nine reports present and completed. None not run.

## Overall verdict: APPROVED WITH CONDITIONS

No Blocker is open. Three Major items are Open, all documentation accuracy or sufficiency, none a code defect. Every code-level Major from stage 9 is fixed in the current code. No emoji or dash characters were found to be a concern in the spec (stage 7 style and stage 8 both checked).

Status keys: Resolved = verified in current spec or code by this synthesizer, not on the author's say-so. Accepted = limitation stated in the spec with rationale. Open = not fixed and not accepted in the spec.

## Open items (conditions)

1. **O1. Rule 1 says the text-only error lines and the red-versus-orange exam timer "are in the backlog". They are not.** Spec line 56. Searching `docs/BACKLOG.md` and `docs/PROJECT_LOG.md` for urgent, timer, text-only, palette, usage-level and Fuchsia finds no such entry. This is the residue of stage 6 Major 1 (claim must be backed by evidence). Fix: add the backlog entry, or delete the sentence "and are in the backlog".
2. **O2. The spec is not an implementation plan (stage 9 A1, A2, A3, A6).** It has no file table (create, modify, delete paths), no mapping from the deleted constants (`seedColor`, `purpleStart`, `purpleEnd`, `accentTeal`, two gradients) to scheme roles and on-roles, no swatch layout values (cell width, ring 3dp, check size, 150 ms animation) and no statement that the swatch previews the Light-brightness `primaryContainer` even in dark mode (spec line 34 says only "primary container colour"; code `palette_picker.dart` lines 89-90). No phases. The spec says nothing accepting this. Fix: either add the file table, role mapping and swatch preview sentence, or add one line stating the document is a design record of shipped work and not a rebuild plan, with the mapping living in the commit.
3. **O3. Spec section 5 Backup is stale against the code and the spec's own review log (stage 9 A4, B3b).** Spec line 65 says import restores the palette "only if it is a string". Code applies it last and only for a known id (`settings_screen.dart` lines 740-749), and the log line 103 says so. The body still describes the old behaviour and omits the JSON shape (`{"palette": "<id>"}`), that a failed write is silent, and whether Reset app touches the palette (it does not; stage 9 A9). Fix: update line 65 and line 64 to the actual behaviour.

Nits worth folding into the same edit (not conditions): header line 3 still says stages 8 and 9 "follow"; rule 3 prose reads "primary, the primary, secondary" (typo, line 58); rule 4 says containers, buttons and icons are checked within 12 degrees but the test checks light `primaryContainer` only (`palette_picker_test.dart` lines 145-160); criterion 5 invariants for the picker do run under every palette and mode at 200% text, but the broader screen suites run under Indigo only.

## Finding-by-finding disposition

### Stage 5 Inventive Catalyst (0 Blocker, 4 Major)

| # | Finding | Status | Evidence |
|---|---|---|---|
| M1 | Hue spread rule not met | Resolved | Rule 2 (spec line 57) states a 12 degree gap and the closest pair (Indigo/Violet 19). Test "at least 12 degrees apart" exists (`palette_picker_test.dart` line 61). Stage 8 recomputed all HSL hues from seeds: match. |
| M2 | 600-step claim wrong, "top" undefined | Resolved | Spec line 40: registry primary is nearer 700, 600 is our choice, registry has no ranking so "top" is editorial. |
| M3 | Neutral/base colour axis missing | Resolved | Graphite `#52525B` in enum (`rivox_palettes.dart` line 23) and table (spec line 50). Primary against surface 3:1 test over all palettes (test line 81). |
| M4 | Teal exception asserted, not evidenced | Accepted | Spec rule 1 states the exception, real gaps (14 light, 23 dark), partial mitigation, the audit's weak spots, and the one-line swap to Cyan. Test checks band and 10 degree gap (test line 71). Residual factual claim is O1. |

### Stage 5 Zoom Out (0 Blocker, 2 Major)

| # | Finding | Status | Evidence |
|---|---|---|---|
| M1 | Info colour collides with Blue/Sky | Accepted | Spec line 68 accepts overlap with rationale (icon and text, per-palette info rejected) and a revisit trigger; alternative recorded line 74. |
| M2 | Omitted themes unexplained | Resolved | One exclusion list, spec line 52, covers pink, rose, purple, cyan and the status band. |

### Stage 6 Comprehension (0 Blocker, 3 Major)

| # | Finding | Status | Evidence |
|---|---|---|---|
| M1 | Icon-and-text and progress claims unsupported | Open (residual only) | Claims softened and the false progress claim removed (rule 1, line 56), which matches the code evidence in the report. But the new sentence "in the backlog" is unsupported: see O1. |
| M2 | "Status colours" mixes mechanisms | Resolved | Glossary line 27 defines status colours as `RivoxColors` plus `colorScheme.error`, never change; line 28 defines fixed accents separately. |
| M3 | Criteria 1 and 2 not checkable | Resolved | Section 8 maps each criterion to a test group or "not covered"; rule 3 states 4.5:1, 3:1 primary, 3:1 status icons. Test confirms the pairs including secondary, tertiary, error, inverse, top bar (`palette_picker_test.dart` lines 103-117) and the 3:1 icon test (line 134). Fixed accents listed in glossary. |

### Stage 7 Design Critic (0 Blocker, 3 Major)

| # | Finding | Status | Evidence |
|---|---|---|---|
| M1 | "No change" promise contradicts constant replacement | Resolved | Spec line 63 states some surfaces differ slightly, most in dark mode, intended, no golden check. Header promise removed. |
| M2 | "Whole app" overpromised, criterion 2 checks wrong thing | Accepted | Section 5 line 67 enumerates what does not change; glossary names fixed accents; criterion 7 (line 97) states per-screen recolouring is untested; criterion 6 reworded to lint. Hint string now "Changes the app colours, in light and dark." (`app_en.arb` line 1919). No positive per-palette screen test was added; this is the accepted gap. |
| M3 | Contrast tests prove scheme, not usages | Accepted | Section 7 row 3 (line 85) states no usage-level sweep, known gap, lint and picker invariants as partial mitigation. Wording no longer implies other screens run under other palettes. Rationale is thin (no owner or backlog item); see O1 for the same backlog gap, recommended but not a condition. |

### Stage 7 Structural (1 Blocker, 7 Major)

| # | Finding | Status | Evidence |
|---|---|---|---|
| B1 | No Alternatives section | Resolved | Section 6, lines 70-77, six alternatives with reasons. |
| M1 | No Risks section | Resolved | Section 7 table, lines 79-87. |
| M2 | No problem or goals | Resolved | Section 1 problem, goals, non-goals together (lines 7-18). |
| M3, M4 | Section 8 patch log and duplication | Resolved | Review log is now short (lines 99-103); exclusion list appears once (line 52). |
| M5 | Hue scale inconsistent | Resolved | Glossary line 25 fixes HSL; table column is HSL (line 42); figures verified by stage 8 and stage 9. |
| M6 | No test plan, rollout, open questions | Accepted | Stage 8 accepted: section 5 default and upgrade, section 7 risks, section 8 criteria plus item 7 untested list cover these in substance. Headings absent; rollback sentence suggested by stage 8 Nit 6 is not added (optional). |
| M7 | Criteria not traceable to rules | Resolved | Section 8 items cite rules and test groups; rule 3 now states the 3:1 rules; Arabic is in criterion 5 and the test matrix. |

### Stage 7 Style (0 Blocker, 5 Major)

| # | Finding | Status | Evidence |
|---|---|---|---|
| M1 | Mixed hue scales | Resolved | See structural M5. |
| M2, M3 | Overclaims | Resolved | "Guarantee" removed, absolute Graphite and "nobody sees a change" claims replaced (lines 50, 63). |
| M4 | Present tense for unbuilt behaviour | Resolved | Status line 3 says "Implemented"; section 8 cites test groups. |
| M5 | Duplicate exclusion lists | Resolved | Single list at line 52. |

### Stage 8 Zoom Out (0 Blocker, 3 Major)

| # | Finding | Status | Evidence |
|---|---|---|---|
| M1 | Teal facts wrong (previous brand, HCT labelled HSL, test scope) | Resolved | Spec line 49 cites `#00B4D8` hue 189; line 56 uses HSL 161 and 152 and gaps 14 and 23; states the test checks band plus a 10 degree gap. Test line 71 confirms the gap test exists. |
| M2 | "Every text pair" vs ten pairs | Resolved | Test now includes secondary, tertiary, error, inverse (lines 112-115); spec rule 3 lists named pairs rather than claiming every pair. |
| M3 | Usage-level mitigation relies on Indigo-only suites | Resolved | Row 3 no longer lists those suites as mitigation; states the gap (line 85). Same acceptance as design critic M3. |

### Stage 9 Implementation Readiness (0 Blocker, 6 Major)

| # | Finding | Status | Evidence |
|---|---|---|---|
| A1 | No file boundary | Open | Not in spec. See O2. |
| A2 | No constant-to-role mapping for replaced sites | Open | Not in spec. See O2. |
| A3 | Picker layout values and preview brightness unstated | Open | Spec line 34 unchanged. See O2. |
| A4 | Storage and backup behaviour underspecified | Open | Line 64 adds nothing on JSON shape or silent failure; line 65 stale. See O3. Code behaviour itself is fixed (B1, B3). |
| A5 | Test plan only by group name; backup path untested | Accepted | Pair list now in prose (line 58); backup round trip stated as not covered (line 97). |
| A6 | No phases | Open | Not in spec. See O2. |
| B1 | Unordered concurrent saves, non-atomic write | Resolved | `theme_palette_store.dart` lines 58-76: chained `_pending` future, temp file plus rename with flush. Errors swallowed inside `_write`, so the chain cannot break. No dedicated test for rapid saves (nit). |
| B3 | Import: unknown id resets to Indigo, applied before data import | Resolved | `settings_screen.dart` lines 740-749: applied after `importData` and `importStats`, only when a known id matches. |
| B4 | Swatch label truncation at large text | Resolved | `palette_picker.dart` lines 98-102 (`minWidth` plus `IntrinsicWidth`) and 154-161: no `maxLines` or ellipsis, so labels widen and the Wrap reflows. No explicit untruncated assertion (nit). |

### Stage 9 Codebase Details (0 Blocker, 4 Major)

| # | Finding | Status | Evidence |
|---|---|---|---|
| 1 | `DESIGN_SYSTEM.md` and `rivox_colors.dart` say indigo-only | Resolved | `DESIGN_SYSTEM.md` lines 49, 62, 211-213 now describe the user palette and link the spec; `rivox_colors.dart` line 9 says status colours stay fixed under every palette. |
| 2 | ADR 0003 describes deleted constants as live | Resolved | ADR 0003 line 89 appends a revision note marking the constants text historical. |
| 3 | "About 85 sites" not reproducible | Resolved | Spec line 67 now says about 100 references in about 40 files, matching the reviewer's count of 99 lines in 40 files. |
| 4 | Fixed purples and blues not listed | Resolved | Glossary line 28 lists learning-domain accents, voice-interview accents, goal-mode purple, feature card gradients and literal oranges and greens. |

## Counts

Blockers in all reports: 1 (stage 7 structural B1), Resolved. Majors in all reports: 24 listed above. Resolved 16, Accepted 7 (inventive M4, zoom-out S5 M1, design critic M2, M3, structural M6, stage 9 A5, and the S6 M3 follow-through counted Resolved), Open 5 line items collapsing into 3 conditions (O1 from stage 6 M1; O2 from stage 9 A1, A2, A3, A6; O3 from stage 9 A4).

## What would change the verdict

APPROVED once O1, O2 and O3 are closed by edit (or O2 is accepted in one sentence). None requires code changes. NOT APPROVED would apply only if the unsupported backlog claim in O1 were left in place after being pointed out, since it is a statement of fact the evidence contradicts.
