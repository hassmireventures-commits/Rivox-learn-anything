# Stage 6: Comprehension Test

Target: `docs/designs/rivox_m3_redesign_handoff.md`. FeatureRange 1-868, DetailedRange 869-968.
Reviewer: `egm-comprehension` (Naive Reader, REVIEW mode), fresh context. It read only the target document, with no codebase access and no document standard.

## What this proposes

This is a visual redesign of the Rivox Flutter app (`lib/`) that makes it read as a coherent Material 3 product. Routes, providers and workflows stay as they are. It has five parts:

1. A tonal colour scheme generated from one seed with no role overrides, plus a `RivoxColors` ThemeExtension for goal and semantic colours.
2. A bundled font on the M3 type scale, M3 shape, spacing, motion and elevation tokens, and a full set of component themes.
3. M3 top app bars in place of the custom wavy header, and layouts by window size class: a rail at 600dp and up, list-detail at 840dp and up.
4. Shared state components: AsyncStateView, OfflineBanner, and confirm/undo helpers.
5. An accessibility pass: tooltips, 48dp touch targets, semantics.

Each screen gets a spec (purpose, issues, layout, states, responsive, must preserve). Delivery runs in phases 0-5: decisions first, then the theme, then screens by traffic. The audit also lists 12 behavioural defects (F1-F12) that need separate approval, and 12 open questions.

## How the existing system works, per this document

Rivox is an Android-first AI learning app built with Flutter, Riverpod, GoRouter, Isar and Firebase.

- **Shell and routes:** a 4-tab shell (Home, Ask, Learn, You). Pushed routes are top-level and hide the nav bar. Cold start lands on Ask because of a flag. Onboarding gating is done imperatively in Splash.
- **Theme:** `useMaterial3` is set, but `primary` is overridden with teal in light mode and violet in dark mode. AppCard (140 sites) paints its own fill and shadow. Poppins is fetched at runtime. There is no adaptive layout.
- **Flags:** several flags are on, which leaves about half the dashboard as dead code.
- **Known gaps:** accessibility gaps, error states that spin forever, and defects including cancel-does-not-cancel, no quiz exit guard, and http providers blocked by the cleartext policy.
- **Evidence:** facts come from static source reading plus "REA" inspection of an Oct 31 APK. Nothing was run on a device.

The paraphrase holds together. No section was impossible to paraphrase, so there are no Blockers.

## Findings: 0 Blocker, 8 Major (+1 Nit-to-Major), 9 Nit

| ID | Sev | Scope | Finding |
|---|---|---|---|
| K1 | Major | L3, 871, 873, 959-967 | "EGM", `egm-review`, `egm-resolve`, `EGM_ROOT` and Cursor are never explained. EGM review is the exit gate for every phase, but a newcomer cannot tell what it is, who runs it, what passing means, or how it applies to code changes. Section 15 uses an absolute path on one user's machine |
| K2 | Major | L12, 22-25, 124, 151, 165, 167, 267, 865, 927, 935 | "REA" is never expanded or linked, yet it is the basis of "Verified". A reader cannot judge how reliable the evidence is |
| K3 | Major | Section 11 vs section 8 | Specified surfaces with no phase: Splash (8.1), the streak widget (8.32, declared in scope at L131), Spoken practice (8.27), Cloud backup (8.21), What's New, the coach-mark tour and the router error page (8.31) |
| K4 | Major | L873 vs 932-938 | No phase owns section 13 ("Verification still required before implementation"). It is unclear whether the screenshots, contrast measurements and F11/S5 confirmations gate Phase 1 |
| K5 | Major | L822-823, 850-865, 873-885 | F-defect status is contradictory. 9.3 marks F2 and F11 as M (mandatory); 10.3 says every F needs explicit approval; 8.13 includes the exit and submit confirms in the layout. F6 (8.19), F8 (8.16) and F9 (7.1, 8.23) are presented as plain proposals in their screen specs |
| K6 | Major | L876 vs L165, F2 | Phase 1 enables predictive back and must check PopScope handlers "including the proposed quiz exit confirm". That handler does not exist until Phase 2, and only if F2 is approved |
| K7 | Major | L71, L85, table L87-122 | Route counts disagree: "27 pushed routes" vs "29 pushed screens" among 37 entries, while the table has 30 numbered rows plus 3 sheet sub-rows plus the error page. The "2 instant pages" and "2 redirects" are not named, and "instant page" is not defined. 10.1 makes section 3 a contract |
| K8 | Major | Q5 (L910) vs 10.1 (L838), 2.3 (L79) | Q5 recommends removing flag-off dead code; 10.1 freezes flags "and their current values". It does not say how these reconcile, or who confirms a flag is permanent |
| K9 | Nit-Major | "Must preserve" (8.2, 8.4, 8.6, 8.19, 8.20, 10.1) | Undescribed identifiers: `LearnerGoalGuard`, `PromptFirewall`, `ProposedActionRunner`, `StudySessionTracker`, `learningDataEpochProvider` ("refresh bus"), `generationJobService`, `GoalAgent.seedOnFirstProvider`, `_bootstrapCore`, "strip vs overlay", "quiz-of-day state machine", "memory refresh heuristic". 10.1 makes "guard order" and "telemetry event names" a contract, but neither is written down |
| K10 | Nit | Q8 (L913) | "Profile read" appears nowhere else; the `_bootstrapCore` steps are not listed |
| K11 | Nit | Q9 (L914) | Ask's "single-thread memory model" is not explained |
| K12 | Nit | L922 | AppCard's `color:` override is mentioned for the first time in Risks |
| K13 | Nit | L16, L143 | Two priority scales (M/O and P0-P2) with no stated relation; for example, where does P1 S6 sit when Q4 defers list-detail? |
| K14 | Nit | L411, 885, 890-892 | Home's 2- and 3-column grids: Phase 2 with Home, or Phase 4 "expanded layouts (O)"? |
| K15 | Nit | L56, 162, 896, 926 | "11 languages ship" vs "10 shipped locales" (the reader has to infer this means non-English) |
| K16 | Nit | Various | Undefined terms: "Pretwa" (L6), "Built-in" provider, "AI status badge", "Whisper key", "daily pack", ".rivox import with PIN", "Drill"/"Feedback", "goal mode". Pretwa and the pack PIN cannot be inferred from context |
| K17 | Nit | L356 | Section 8 promises seven fields per screen, but many specs omit some (8.6 has no Purpose; 8.9, 8.11, 8.26 and 8.28 lack Issues, States and Responsive). It is unclear whether "missing" means no change or not analysed |
| K18 | Nit | L873 | Phase 0 says decisions are "recorded" but not where |
