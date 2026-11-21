# Stage 8: Intermediate Zoom Out

Target: `docs/designs/rivox_m3_redesign_handoff.md` (full file).

Reviewer: `egm-zoom-out` (zoom-out standard), in a fresh context. It read the Stage 5-7 reports. No fixes had been applied yet. GoldfishContext: none.

**Result: 1 Blocker, 7 Major, 3 Nit.** Context sufficiency: PASS. The motivation is still weak (Z1, N1).

## Verdict

**The diagnosis holds.** Spot-checks across three stages confirmed most verified claims. The errors found were calibration errors: K7/D9/Y1/Y2, Z14, D3 and D11.

**The plan does not hold as written.** It is one document trying to be six things:
- audit
- design system
- 30 screen specs
- defect register
- decision log
- roadmap

It also follows a theme-first, big-bang sequence.

The most serious earlier findings undercut the plan's foundations, so they need a restructure rather than wording fixes:
- No test baseline exists (Z6, C1, D7).
- The migration unit is undecided (C1, D6).
- The line between visual and behaviour changes contradicts itself (Z8, C4, K5, D5).
- The font strategy breaks 6 of the 11 shipped locales (D2).
- There are no Alternatives, Goals or Non-goals sections (D1, T1, D4, T2).

## Earlier findings sorted by impact

**These change architecture or scope:**
- Z1 (tracks), Z4 (expanded layouts), Z5/C2 (extraction and pilot gate), Z6/C1/D7 (baseline first)
- Z7 (ad contract), Z8/C4/K5/D5/K8 (behaviour boundary)
- D1/T1 (Alternatives), D2 (fonts), D3 (seed variant changes what Q1 is deciding), D4/T2 (goals and APK budget)
- D6 (45 coloured AppCards), D10 (Glance is a rewrite)
- T4 (code placement; list-detail vs GoRouter)
- K3/K4/K6 (phase ownership and order)
- C3 (scope: narrow it, see N6)

**These are wording-only and can be batched in egm-resolve:**
- K1, K2, K7/D9/T7 (counts), K9-K17
- T5-T19, Y1-Y18, D11-D16, Z9-Z14

**These are YAGNI risks in the reviewers' own proposals:**
- C5 (ad policy per window class) is only needed if the expanded layouts stay. If Z4 is adopted, it reduces to "collapse when unloaded, at most one per scroll region".
- C6 (degraded bootstrap) is new behaviour, so it belongs in the backlog.
- C1's runtime legacy/M3 switch is heavier than needed (N2).
- C3's full controller extraction is a logic refactor (N6).

## Findings

| ID | Sev | Scope | Finding | Recommendation |
|---|---|---|---|---|
| B1 | **Blocker** | Section 11 (L869-896), Phase 0 (L873), Phase 1 exit (L880), 10.2, section 13 | Taken together, the roadmap is circular and cannot run. The Phase 1 exit needs goldens that do not exist (Z6/D7). Those goldens cannot be deterministic while fonts are fetched at runtime (D7), and the font strategy is unresolved (D2). Predictive back must be checked against a Phase 2 handler (K6). Phase 1's AsyncStateView fixes F3, which 10.3 says needs separate approval (C4). No phase owns section 13 (K4). The large-file mitigation is never scheduled (Z5) | Re-sequence: (1) **Phase 0, decisions plus baseline**: ADRs for seed/variant, font delivery and tablet scope; section 13 screenshots; bundled test fonts plus a small set of golden or invariant tests; dead-code removal after the flags are confirmed. (2) **Track A** on the current theme: S7, S8, S9/F3, S11/F2, F4, F5, F9, via the N3 approval route. (3) **Pilot** on 4 small screens (C2). (4) **Phase 1 foundations**. (5) **Screen phases**, each gated on pure widget extraction (Z5) |
| N1 | Major | Section 1 (L34-44), S1/S3/S4 (L147-150), 7.2 (L321) | The plan reverses a recent, deliberate redesign without saying so. `docs/logs/ENHANCEMENTS_LOG.md:1062-1074` (2026-07-09, "Dashboard visual redesign") introduced the palette, typography getters, `geometric_wavy_header.dart`, `dashboard_section_header.dart` and the card system, which are the same artifacts this plan removes. `docs/reviews/ui-review.md:5-7` lists "cohesive theme, wavy headers, dashboard card system" as strengths. The same reviews flag a11y as High or Fail (`ui-review.md:25-30`, `ux-review.md:46`). None of these are cited | Cite `docs/reviews/ui-review.md`, `ux-review.md`, `frontend-review.md` and the July log entry. In Alternatives, name "keep the July visual language, fix a11y, states and tonal correctness in place" as an option with a stated reason for rejecting it |
| N2 | Major | Phase 1 (L875-880), 6.1 (L196-209), L922 | The `ColorScheme` swap in Phase 1 is global and instant. Everything that reads `primary` or `secondary` re-colours at once, while the 45 coloured AppCards and about 46 goal hex values do not. The app then looks mixed across all 30 screens until Phase 4. A per-screen AppCard switch (C1) does not prevent this | Decide in Alternatives: (a) accept the mixed look and pair the scheme swap with a global lint-driven sweep of raw colours; or (b) keep the current scheme and wrap migrated subtrees in a local `Theme(data: ...)`, deleting the wrapper when the last screen moves. Option (b) is simpler than C1 and standard Flutter. Rewrite "every screen inherits it" (L880) either way |
| N3 | Major | 10.3 (L848-865), 12.1 (L900-917), Phase 0, section 15 | Defects and decisions sit in the wrong artifact. The repo already has a backlog (`docs/BACKLOG.md`, B-numbered items) and an ADR process (`docs/adr/README.md`, `0001-product-wedge.md`). The parallel F, Q and approval registers are the root cause of the boundary conflicts in Z8, C4, K5 and D5 | Move F1-F12 to `docs/BACKLOG.md`, each linked to its S-id (this also fixes T18). Record Q1, Q2, Q3, Q4 and Q7 as ADRs that include Alternatives (this closes D1/T1). Keep only the visual spec plus "behaviour changes go through BACKLOG" in the handoff. C4's pre-approved list then becomes unnecessary |
| N4 | Major | Section 8 (L354-786), Phases 3-4 | About 430 lines of component specs were written before the decisions that shape them (D3, D2, Q4/Z4, D5, the section 13 baseline). The Phase 3-4 specs will be stale by implementation, and their line refs will drift (Z13). Stages 6-7 spent many findings on this section's template (T5, K17, T9, Y16) | Keep full specs only for the pilot and Phase 2 screens. For later screens keep only "Issues" and "Must preserve", and write each spec when its phase starts. This cuts about a third of the document and makes T5/K17 moot for most screens |
| N5 | Major | S5 (L151), 6.2 (L218-219), Q3 (L908), Phase 0 | The font choice is an APK-budget decision on an APK-shrinking branch (`build/r8-optimized-shrinking`, `docs/R8_PLAY_OPTIMIZATION.md`). Q3 frames it as "typeface plus licence", but the real decision is delivery per script. That decision also gates deterministic goldens (D7) and the S5 offline claim | Re-scope Q3 to "font delivery per script (bundled, on-demand or system fallback) plus an APK delta budget". Make it the first Phase 0 ADR |
| N6 | Major | 10.1-10.2 (L831-846); C3 | C3 (extracting five sequences into controllers with characterization tests) is a logic refactor of the riskiest paths, inside a project that promises no logic change. It needs fakes and freezes the F-defects in place. It is the largest scope expansion any stage proposed | Adopt the Z13 structural rule plus Z5 pure presentational extraction. Add characterization tests only where the plan moves logic (Home side effects out of `build`, L399/L417; optionally quiz `_submit`). Rely on the existing `*_contract_test.dart` pattern for the rest |
| N7 | Major | L263 (6.6) | `flutter_adaptive_scaffold` is offered as an option, but it is marked discontinued by the Flutter team. This comes from the reviewer's knowledge and was not fetched; verify on pub.dev. The app needs only a bar/rail switch for 4 destinations | Specify a small in-house switch in `MainBottomNav`/`AppShell` using `MediaQuery.sizeOf`, reusing `core/layout/responsive_layout.dart`. Drop the package option |
| N8 | Nit | 7.3 (L338-343), L878 | Existing building blocks are missed. Offline state already exists (`core/network/network_service.dart`, and `AiProviderCheckStatus.offline` rendered at `ai_status_badge.dart:119-122`). A confirm helper exists (`guidance/external_link_confirm_dialog.dart:7`). No skeleton widget exists, so the skeleton states in 8.3-8.5 need a component that is not counted | Derive OfflineBanner from the AI status offline state (this also answers D16). Model ConfirmDestructiveDialog on the external-link confirm helper. Either list a skeleton component or default to the progress indicator |
| N9 | Nit | L6, L32, L279 | `ios/` exists, but iOS scope is never stated; goldens and predictive back are Android-only | Add a Non-goal line, for example "iOS inherits the theme; not separately verified" |
| N10 | Nit | L3, L967 | The approval status inside the document ("No EGM review has been run") is already stale | Point to `docs/designs/rivox_m3_review/` and keep a single Status line |

## Orchestrator summary

- **Restructure before wording fixes** (B1, N3, N4, N2). Split the work into:
  - BACKLOG items for the defects;
  - ADRs for the decisions, including Alternatives (closes D1/T1);
  - a slimmer handoff: the design system plus the Phase 2 specs;
  - a re-sequenced roadmap: Phase 0 baseline, Track A, pilot, then gated phases.
- **Then do the wording fixes.** Many of the K, T and Y findings become moot after the restructure.
- **The main root-problem gap** that earlier stages missed is N1.
- **Rein in the reviewers' own proposals:** narrow C3 (N6), simplify C1 (N2 option b), and drop C5/C6 from this scope.
