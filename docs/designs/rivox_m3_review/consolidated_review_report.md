# EGM Consolidated Review Report

**Document:** `docs/designs/rivox_m3_redesign_handoff.md` (968 lines)
**Review date:** 2026-11-07
**Mode:** consolidated report, all review rubrics, one round per stage, no fixes applied
**Split:** FeatureRange 1-868; DetailedRange 869-968 (`## 11. Prioritised implementation roadmap`)
**GoldfishContext:** none

**Harness:** Claude Code. Each reviewer ran as a fresh subagent with no conversation history and read-only access, using the EGM personas and standards from `C:\Users\hassa\.cursor\plugins\local\egm`.

**Isolation caveat:** EGM's Claude Code guide asks for version 2.1.271 or later with `omitClaudeMd` for verified Goldfish isolation. This run used general-purpose subagents that were told to read the persona files. Treat isolation as best effort, not EGM-verified.

**Final outcome (2026-11-08):** after round 2 and the re-audit cap, the product owner chose "accept and proceed". The design was accepted; the open roadmap items move to a separate implementation plan. See `critic_report_round2.md` and `implementation_readiness_report_round2.md`.

**Round 1 outcome: NOT APPROVED.** There are 7 blockers and many majors. The diagnosis (the audit facts) held up under checking. The plan needs restructuring before wording fixes.

## Stage reports

| Stage | Report | Reviewers | Blocker | Major | Nit |
|---|---|---|---|---|---|
| 5 Initial Zoom Out | [zoom_out_report.md](zoom_out_report.md) | zoom-out, inventive-catalyst | 0 | 12 | 8 |
| 6 Comprehension | [comprehension_report.md](comprehension_report.md) | comprehension | 0 | 8 (+1 Nit-Major) | 9 |
| 7 Critic | [critic_report.md](critic_report.md) | design, structural, style | 2 | 25 | 26 |
| 8 Intermediate Zoom Out | [intermediate_zoom_out_report.md](intermediate_zoom_out_report.md) | zoom-out | 1 | 7 | 3 |
| 9 Implementation Readiness | [implementation_readiness_report.md](implementation_readiness_report.md) | implementation-readiness, codebase-details, style | 4 | 21 | 20 |

**What reviewers confirmed:** spot-checks across all stages confirmed the core audit facts:
- the theme overrides
- 140 AppCard calls and the custom fill and shadow
- 0 LayoutBuilder, 0 semanticLabel, 0 PopScope in quiz play
- the F1 cancel handlers, the mock create no-op, cleartext off
- the orphan route, the flag values, the file line counts, and the missing manifest opt-in

The errors were in calibration (counts, labels, strength of claims), not in substance.

## Consolidated action items

Priority: **BLOCKER** = must resolve before approval; **MAJOR** = should resolve; **NIT** = optional polish.

### BLOCKER

| # | Action | Source findings |
|---|---|---|
| A1 | **Re-sequence the roadmap so it can actually run.** Phase 0 = decisions plus baseline (ADRs for seed/variant, font delivery and tablet scope; section 13 screenshots; dead-code removal once flags are confirmed). Then Track A (accessibility and failure-state fixes on the current theme). Then a pilot on small screens (Help, Legal, Saved articles, You). Then Phase 1 foundations. Then screen phases, each gated on pure widget extraction | B1, Z1, Z5, C2, K4, K6, R4, R10 |
| A2 | **Build test infrastructure before any theme change.** Choose the golden package or invariant tests (no overflow, size bounds, semantics at 200%). Choose a reference platform (Linux CI vs Windows dev). Load bundled test fonts. Use `test/goldens/`. Define the screen x width matrix. Capture the baseline before Phase 1. Redefine "no regressions" | Z6, C1, D7, R1, CB1, YS3 |
| A3 | **Add an "Alternatives considered" section** (or ADRs) covering: re-theme existing widgets vs replace them; big-bang vs bridged theme; custom header themed to M3 vs SliverAppBar; dynamic colour; tonalSpot vs fidelity vs content variants; and **"keep the July 2026 visual language, fix accessibility, states and tonal issues in place"**, with a stated reason for rejecting it | D1, T1, N1, N2, D3 |
| A4 | **Add a file boundary for each phase.** For every phase, a table of exact paths marked Create/Modify/Delete: the new component files, `app_theme.dart:282`, `responsive_layout.dart`, pubspec `fonts:`/assets, `AndroidManifest.xml`, `analysis_options.yaml`, ARB files and `tool/generate_l10n.py` | R2, CB2 |
| A5 | **Pick a lint mechanism and stage it so CI keeps passing.** Choose custom_lint, a plugin, or a source-scan test like `engineering_contracts_test.dart`. Start at info severity or with a shrinking allowlist (about 120 existing hits in `lib/features`). Set a date for promoting it to an error | R3, CB3, Z11 |

### MAJOR

| # | Action | Source findings |
|---|---|---|
| A6 | **Font delivery per script, with an APK budget.** Disabling google_fonts fetching removes the Noto fallbacks for ta, te, hi, ar, zh and ja (6 of 11 shipped locales). Re-scope Q3 as "delivery per script (bundled / on-demand / system) + APK delta budget". Make it the first ADR. Correct the "Roboto Flex is the default" claim | D2, N5, D13, Y11 |
| A7 | **Move behaviour changes out of the design document.** Put F1-F12 in `docs/BACKLOG.md`, linked to S-ids, each with a phase and file slot. Put Q1-Q4 and Q7 in ADRs. Pre-approve failure-path additions (F2, F3, F4, F5, F9) under the state standard, with an idempotency note on any retry. Happy-path changes (F1, F6, F7, F8, F10, F12) keep explicit approval. Reconcile the M/O labels in 9.3, S9 and 10.3 | N3, C4, Z8, K5, D5, K8, R8, CB7, T18 |
| A8 | **Make the preservation contract consistent.** Flags are frozen pending decision (Q5 dead code, Q7). Routes are frozen pending decision (F10). Define the routing model for Settings sub-pages and for list-detail panes, including deep-link, notification and ProposedActionRunner resolution. Replace the method and line lists with a structural rule ("redesign PRs do not change non-build methods or provider/service files"). Add characterization tests only where logic moves (Home side effects; optionally quiz `_submit`) | D5, Z13, N6, C3, K9, Y6, T16 |
| A9 | **Decide global vs per-screen colour migration.** Option (b) is recommended: keep the current scheme, wrap migrated subtrees in a local `Theme(data: ...)`, and delete the wrapper at the end. Map the ~45 `AppCard(color:)` sites to roles or RivoxColors. Rewrite "every screen inherits it" | N2, C1, D6, R15, YS6 |
| A10 | **Reuse existing components instead of adding parallel ones.** `DashboardSectionHeader` (16 sites) vs the unused `SectionHeader`: pick one. Build the empty state on `EmptyStateGuide` and fold in the 3 private empty states. Derive Undo from the existing `SnackBarAction` pattern. Derive OfflineBanner from the existing offline state. Model the confirm dialog on `external_link_confirm_dialog.dart` | Z2, Z3, CB6, N8, D16 |
| A11 | **Reference the existing contracts.** Cite `docs/ENGINEERING_CONTRACTS.md` in 10.1. The ad rule becomes "collapse when unloaded, no slab" (enforced by `ad_ux_contract_test`). Cite the July redesign log, `docs/reviews/ui-review.md`, `ux-review.md`, `frontend-review.md` and `docs/adr/0001-product-wedge.md` | Z7, N1, Z1 |
| A12 | **Cut speculative scope.** Mandatory adaptive work = compact layout + content max-width (+ rail). Drop the per-screen expanded specs until Q4 is decided with data. Replace `flutter_adaptive_scaffold` (reported discontinued; verify) with an in-house bar/rail switch. Drop the dynamic colour setting and Material Symbols unless requested. Keep full section 8 specs only for the pilot and Phase 2 screens | Z4, N7, Z10, N4, R6, CB8 |
| A13 | **Add Goals, Non-goals and acceptance criteria.** Include measurable "done" (zero raw colours enforced, contrast pass rate), an APK size budget, and iOS scope ("inherits the theme, not separately verified") | D4, T2, N9 |
| A14 | **Declare dependencies and decide the open choices.** `dynamic_color` vs `material_color_utilities` `Blend.harmonize` (precomputed constants avoid a runtime dependency); component theme values per theme (S15); the adaptive shell implementation | Z9, R7, CB4, CB8 |
| A15 | **Header coexistence plan.** `GeometricWavyHeader`/`DashboardPageScaffold` are used in 9 files across Phases 2-4. Swap per screen and delete in the last phase. Keep or update `test/shell_tab_layout_test.dart` | R5, CB5 |
| A16 | **Predictive back as its own step.** It needs the manifest attribute plus the builder change at `app_theme.dart:282`. Regression tests for every PopScope (learn, create_quiz, welcome, settings, backup_settings) and the shell double-back-to-exit. Schedule it with or after the quiz exit confirm | Z12, K6, CB7, CB14, D8 |
| A17 | **Fix the inventory and counts.** Use 35 router entries / 27 pushed (`app_router.dart`). Name the instant and redirect routes. Expand `/settings*`. List every flag (missing: `demoQuizImmediatelyAfterOnboarding`). Correct the summary counts (6 destructive actions, 6 spinning screens), the radius count (16), and add spec stubs for the Progress and Insights sheets | K7, D9, T7, D11, Y1, Y2, T9 |
| A18 | **Calibrate claims to the evidence.** Rendering issues become "risk/inferred". Contrast becomes "designed to meet AA; verify". Rename the "Defect (verified)" column and add Verified/Inferred. Replace subjective judgments with observable facts. Record the actual Flutter SDK (3.47.1) and check Expressive availability against it. Date the spec caveat and list the values to confirm | Y3, Y4, Y5, Y7, CB10, YS1, YS2, D15, Y10 |
| A19 | **Phase ownership and decision records.** Assign Splash, the streak widget, Spoken practice, Backup, What's New, the tour and the error page to phases. Name the decision record location and owner for each Q (product, legal). Make the Q3 licence a gate. Map the M/O labels to P0-P2 and spell them out | K3, K18, R9, YS4, T6, K13, R12, CB13 |
| A20 | **Localisation workflow.** Use `tool/generate_l10n.py`. Set a fallback rule for new keys across the 13 other ARBs (including the blocked bn, ml and mr) and a key-naming convention | R11, CB11 |
| A21 | **Test cases per phase.** AsyncStateView states and Retry, dialogs, breakpoint switching at 600/840dp, predictive back, with file paths | CB9, R13 |
| A22 | **Explain project terms for newcomers.** EGM and REA (what they are and what passing means). Remove the machine-specific path from section 15. Explain Pretwa, the pack PIN, Built-in provider, Whisper key, single-thread memory and similar | K1, K2, K10, K11, K16, YS10 |
| A23 | **Widget proposal default.** Default to the XML/RemoteViews route (system radius, colour attributes, strings.xml). Glance becomes a costed alternative | D10, Y11 |

### NIT (batch in egm-resolve)

- **Structure:**
  - Front-matter list (T10); number the "0.1 Evidence sources" heading (T11).
  - Remove or fill the empty 4.2 (T12); fix the icons column (T13); give the full sha256 (T14).
  - Add a ```text fence (T15); use anchors for references (T17); nest "Per step" (T19).
  - Enforce or relax the section 8 template (T5, K17).
- **Citations:** use full `path:line` in tables (T8, Y15).
- **Wording:**
  - Y8, Y9, Y12-Y14, Y16-Y18.
  - YS5, YS7-YS9, YS11-YS15.
- **Facts:**
  - Snackbar and menu radius should be 4dp (D12); cardTheme colour wording (D14).
  - S21 asset claim: `hassmire_logo.png` is used; the other two have no Dart references (Z14, CB12).
  - Locale counts, 10 vs 11 (K15); Home grids phase placement (K14).
- **Status:** remove the stale approval lines in the document and point to this folder (N10, CB15, YS14).
- **Deferred / out of scope, recorded as accepted for later:** C5 (ad slot policy per window class; shrinks if A12 is adopted), C6 (degraded bootstrap mode, which is new behaviour; backlog). App Links need `hosting/` (R14, CB14).

## Traceability matrix

| Raw finding | Action |
|---|---|
| Z1 | A1, A11 |
| Z2 | A10 |
| Z3 | A10 |
| Z4 | A12 |
| Z5 | A1 |
| Z6 | A2 |
| Z7 | A11 |
| Z8 | A7 |
| Z9 | A14 |
| Z10 | A12 |
| Z11 | A5 |
| Z12 | A16 |
| Z13 | A8 |
| Z14 | Nit |
| C1 | A2, A9 |
| C2 | A1 |
| C3 | A8 (narrowed per N6) |
| C4 | A7 |
| C5 | Deferred |
| C6 | Deferred |
| K1, K2 | A22 |
| K3 | A19 |
| K4 | A1 |
| K5 | A7 |
| K6 | A1, A16 |
| K7 | A17 |
| K8 | A7 |
| K9 | A8 |
| K10, K11 | A22 |
| K12 | A9 |
| K13 | A19 |
| K14, K15 | Nit |
| K16 | A22 |
| K17 | Nit |
| K18 | A19 |
| D1 | A3 |
| D2 | A6 |
| D3 | A3 |
| D4 | A13 |
| D5 | A7, A8 |
| D6 | A9 |
| D7 | A2 |
| D8 | A16, A14 |
| D9 | A17 |
| D10 | A23 |
| D11 | A17 |
| D12 | Nit |
| D13 | A6 |
| D14 | Nit |
| D15 | A18 |
| D16 | A10 |
| T1 | A3 |
| T2 | A13 |
| T3 | A1, A13 |
| T4 | A14, A8 |
| T5 | Nit |
| T6 | A19 |
| T7 | A17 |
| T8 | Nit |
| T9 | A17 |
| T10-T15, T17, T19 | Nit |
| T16 | A8 |
| T18 | A7 |
| Y1, Y2 | A17 |
| Y3-Y5, Y7 | A18 |
| Y6 | A8 |
| Y10 | A18 |
| Y11 | A6, A23 |
| Y8, Y9, Y12-Y18 | Nit |
| B1 | A1 |
| N1 | A3, A11 |
| N2 | A3, A9 |
| N3 | A7 |
| N4 | A12 |
| N5 | A6 |
| N6 | A8 |
| N7 | A12 |
| N8 | A10 |
| N9 | A13 |
| N10 | Nit |
| R1 | A2 |
| R2 | A4 |
| R3 | A5 |
| R4 | A1 |
| R5 | A15 |
| R6 | A12 |
| R7 | A14 |
| R8 | A7 |
| R9 | A19 |
| R10 | A1 |
| R11 | A20 |
| R12 | A19 |
| R13 | A21 |
| R14 | Deferred |
| R15 | A9 |
| CB1 | A2 |
| CB2 | A4 |
| CB3 | A5 |
| CB4 | A14 |
| CB5 | A15 |
| CB6 | A10 |
| CB7 | A7, A16 |
| CB8 | A12, A14 |
| CB9 | A21 |
| CB10 | A18 |
| CB11 | A20 |
| CB12 | Nit |
| CB13 | A19 |
| CB14 | A16 |
| CB15 | Nit |
| YS1, YS2, YS3 | A18, A2 |
| YS4 | A19 |
| YS5-YS15 | Nit |

## Recommended next step

Run `egm-resolve` on the BLOCKER and MAJOR actions, in this order:

1. **Restructure** (A1, A3, A7, A12): move the defects to BACKLOG, move the decisions to ADRs, slim section 8, and re-sequence the roadmap.
2. **Fill the gaps** (A2, A4, A5, A6, A13, A14).
3. **Batch the calibration and wording fixes.**

Then re-run Stages 7 and 9. EGM allows at most one re-audit per stage in this mode.
