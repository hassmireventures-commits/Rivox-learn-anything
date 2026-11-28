Status: resolved (2026-11-07, user chose "auto accept")

**Applied:** all PROPOSE FIX items (A1-A11, A12b, A12c, A13-A23, NF) were applied to the target. The document grew from 968 to 1280 lines; the semantic split for re-audit is now line 1012 (`## 11. Prioritised implementation roadmap`).
**Not applied:** escalated items A12a (adaptive scope) and A12d (section 8 trimming) await the user's decision. The document marks both as pending. Declined Nits (ND) were not applied.
**Follow-up outside the target file:** moving the 10.3 register items to `docs/BACKLOG.md` and recording Q1, Q3, Q4, Q5 and Q7 as ADRs in `docs/adr/` happen only on approval.

**Deviations from the proposed edits:**
- **A7:** the register gained F13 (destructive actions, from S11), F14 (Splash retry, Q8), F15 (Spoken practice scoring), F16 (reminder autosave, Q12) and F17 (deep-link push, from 9.3). These are existing proposals that the reviewers flagged as behaviour mixed into visual sections.
- **A8:** the Settings category pages became sections of the existing hub routes, not new routes, so the route freeze holds.
- **8.1:** the native splash dependency was dropped.

# Goldfish Annotated Review Report

**Target:** `docs/designs/rivox_m3_redesign_handoff.md` (full file)
**Source:** [consolidated_review_report.md](consolidated_review_report.md). The findings below are the consolidated action items (A1-A23 plus Nits). Each one keeps its raw finding IDs so it can be traced back.

**Summary:**

| Category | Count | Items |
|---|---|---|
| PROPOSE FIX | 23 | A1-A11, A12b, A12c, A13-A23 |
| ESCALATE | 2 | A12a, A12d |
| CONTEST | 0 | |
| DECLINE | 3 groups | the Nits not listed under NF |

The Nits listed under NF are batched in with PROPOSE FIX.

**Why two items are escalated:** you stated two requirements in the original redesign brief. Neither appears in any file a reviewer could read. Those requirements conflict with two scope cuts the reviewers proposed, so you need to decide them.

---

## ESCALATE (needs your knowledge)

### [A12a] [`egm-zoom-out`, `egm-design`] - Severity: Major
*   **Affected Scope:** [Lines 185, 254-263, every "Responsive" line in section 8](../rivox_m3_redesign_handoff.md#L185)
*   **Discrepancy Description:** Tablet and foldable support is speculative YAGNI. Make compact layout plus content max-width (plus the rail) the only mandatory adaptive work, and drop the per-screen expanded specs until Q4 is answered with data (Z4).
*   **Rationale:** The app is Android-first phone, Q4 is open, and no usage data is cited.
*   ***AI Suggestion:*** ESCALATE
*   ***Justification:*** Your redesign brief asked for "Excellent desktop and mobile experiences" and listed "responsive behaviour across desktop, tablet and mobile". The reviewers could not see that brief. If it still stands, expanded layouts are a requirement, not speculation. If it does not, the reviewers' cut applies.
*   ***Proposed Edit:*** No change until you decide.
    *   If the requirement stands, add it to Goals (A13) as "adaptive layouts are a stated product requirement (redesign brief, 2026-11-07)".
    *   If not, cut the expanded specs to compact plus max-width plus rail.

### [A12d] [`egm-zoom-out` Stage 8] - Severity: Major
*   **Affected Scope:** [Section 8, lines 354-786](../rivox_m3_redesign_handoff.md#L354-L786)
*   **Discrepancy Description:** Section 8 is premature detail. Keep full specs only for the pilot and Phase 2 screens. Reduce later screens to "Issues" and "Must preserve" (N4).
*   **Rationale:** The specs were written before the decisions that shape them and will go stale.
*   ***AI Suggestion:*** ESCALATE
*   ***Justification:*** Your brief required a screen-by-screen redesign specification "for every existing screen". The reviewers could not see that. Removing about 300 lines of spec would go against it.
*   ***Proposed Edit:*** No change until you decide. A middle option:
    *   keep all the specs;
    *   label the Phase 3-4 specs "provisional, to be re-confirmed at the start of the phase against the decided system";
    *   fill or "n/a" the template fields (this covers T5 and K17).

---

## PROPOSE FIX: Blockers

### [A1] [`egm-zoom-out` B1, Z1, Z5; `egm-inventive-catalyst` C2; `egm-comprehension` K4, K6; `egm-implementation-readiness` R4, R10] - Severity: Blocker
*   **Affected Scope:** [Section 11, lines 869-896](../rivox_m3_redesign_handoff.md#L869-L896)
*   **Discrepancy Description:** The roadmap is circular. The Phase 1 exit needs goldens that do not exist. Goldens are non-deterministic while fonts are fetched at runtime. Predictive back is checked against a Phase 2 handler. Section 13 is unowned. Extraction is never scheduled.
*   ***AI Suggestion:*** PROPOSE FIX
*   ***Justification:*** Every claim checks out against the document's own text.
*   ***Proposed Edit:*** Rewrite section 11 as:
    *   **Phase 0, decisions and baseline:** ADR-level decisions on the seed/variant, font delivery per script, adaptive scope and colour-migration strategy; the section 13 runtime baseline (screenshots, contrast, F11 and S5 checks); test harness (A2); dead-code removal once the flags are confirmed.
    *   **Track A, on the current theme:** S7, S8, S9/F3, S11/F2, F4, F5, F9, which are the failure-path fixes pre-approved under A7.
    *   **Pilot:** Help, Legal, Saved articles, You.
    *   **Phase 1, foundations.**
    *   **Phase 2-4, screen migrations.** Each large file (chat, settings, welcome, home, quiz play, learn) is gated on "presentational widgets extracted, no behaviour change, tests green".
    *   **Phase 5, polish.**
    *   Each phase gets entry criteria, exit criteria and a file table (A4).

### [A2] [Z6, C1, D7, R1, CB1, YS3] - Severity: Blocker
*   **Affected Scope:** [Lines 841-846, 880, 922](../rivox_m3_redesign_handoff.md#L841-L846)
*   **Discrepancy Description:** No golden test infrastructure exists (`test/` has 0 `matchesGoldenFile`), and the plan relies on it.
*   ***AI Suggestion:*** PROPOSE FIX
*   ***Proposed Edit:*** Add "Test harness" to Phase 0 and rewrite 10.2:
    *   **Primary gate:** restyle-proof invariant tests (no RenderFlex overflow, semantics labels present, min 48dp hit boxes, at 200% text and in RTL) in `test/ui_invariants/`.
    *   **Goldens:** a small sample only (pilot plus Phase 2 screens, compact and expanded, light and dark), rendered on the Linux CI runner with bundled test fonts, stored in `test/goldens/`, re-baselined deliberately and reviewed per PR.
    *   **Baseline:** captured before any theme change.
    *   **Phase 1 exit:** "invariant suite green; sampled goldens re-baselined and reviewed".

### [A3] [D1, T1, N1, N2, D3] - Severity: Blocker
*   **Affected Scope:** New section between 5 and 6
*   **Discrepancy Description:** There is no Alternatives section. Reversing the July 2026 dashboard redesign is not acknowledged.
*   ***AI Suggestion:*** PROPOSE FIX
*   ***Proposed Edit:*** Add "## 5A. Alternatives considered", each option with a concrete trade-off:
    1. **Keep the July 2026 visual language and fix a11y, states and tonal correctness in place** (cite `docs/logs/ENHANCEMENTS_LOG.md:1062-1074`, `docs/reviews/ui-review.md:5-7`).
       - Partly adopted as Track A.
       - Full re-skin retained because the product owner requested a Google/M3-aligned redesign (brief 2026-11-07). The July system's custom gradient header and shadowed cards conflict with M3 tonal surfaces.
    2. **Re-theme existing widgets behind the same APIs vs replace them.** Chosen: re-theme `AppCard`/`PrimaryButton` APIs in place (lower churn); replace the header (its fixed height is the text-scale risk).
    3. **Header:** theme `GeometricWavyHeader` to M3 tokens vs `SliverAppBar`. Trade-off stated; SliverAppBar chosen because it collapses on scroll and scales with text, at the cost of losing the brand wave.
    4. **Global ColorScheme swap vs scoped migration.** Chosen: scoped `Theme(data:)` per migrated screen (N2 option b); the global swap happens at the end.
    5. **Seed variant:** tonalSpot vs fidelity vs content. Must be decided against the brand hex in Phase 0 (D3); the risk that tonalSpot mutes the teal is noted.
    6. **Dynamic colour on/off.**

### [A4] [R2, CB2] - Severity: Blocker
*   **Affected Scope:** Section 11
*   **Discrepancy Description:** No file boundary.
*   ***AI Suggestion:*** PROPOSE FIX
*   ***Proposed Edit:*** A table per phase of exact paths with Create/Modify/Delete. For Phase 1 this includes:
    *   `lib/core/theme/app_theme.dart` (modify)
    *   `lib/core/theme/rivox_colors.dart` (create)
    *   `lib/core/theme/rivox_tokens.dart` (create)
    *   `lib/shared/widgets/app_card.dart` (modify)
    *   `lib/shared/widgets/async_state_view.dart` (create)
    *   `lib/shared/widgets/confirm_destructive_dialog.dart` (create)
    *   `lib/shared/widgets/undo_snack_bar.dart` (create)
    *   `pubspec.yaml` (modify: fonts)
    *   `assets/fonts/` (create)
    *   `test/ui_invariants/` (create)
    *   `test/engineering_contracts_test.dart` or a new `test/design_system_lint_test.dart` (A5)

    Later phases list each screen file plus its new extracted-widget files. Predictive back lists `android/app/src/main/AndroidManifest.xml` and `app_theme.dart:282`.

### [A5] [R3, CB3, Z11] - Severity: Blocker
*   **Affected Scope:** [Line 879](../rivox_m3_redesign_handoff.md#L879), 6.1, 6.4
*   **Discrepancy Description:** No lint mechanism is chosen, and enabling the rules would break CI.
*   ***AI Suggestion:*** PROPOSE FIX
*   ***Proposed Edit:*** Choose a source-scan test (`test/design_system_lint_test.dart`) following the existing `test/engineering_contracts_test.dart` pattern. No new dependency.
    *   Rules: no `Color(0x` or `Colors.` (except `transparent`) in `lib/features`, and every `IconButton(` has a `tooltip:`.
    *   It starts with an allowlist of current offending files that must shrink each phase. A file that is migrated must be removed from the allowlist.
    *   The allowlist must be empty by the Phase 4 exit.

## PROPOSE FIX: Majors

### [A6] [D2, N5, D13, Y11] - Severity: Major
*   **Affected Scope:** [S5 line 151, 6.2 lines 214-221, Q3](../rivox_m3_redesign_handoff.md#L151)
*   **Discrepancy Description:** Disabling runtime fetching removes the Noto script fallbacks for ta, te, hi, ar, zh and ja. Roboto Flex is wrongly called the default.
*   ***AI Suggestion:*** PROPOSE FIX
*   ***Proposed Edit:*** Rewrite 6.2 delivery as a per-script strategy:
    *   bundle the Latin UI font, plus the Noto Indic and Arabic families if within budget;
    *   CJK stays on-demand (google_fonts) or uses the system font;
    *   runtime fetching stays enabled for on-demand families only;
    *   state the offline behaviour per locale;
    *   add an APK delta budget, to be set in Phase 0.

    Re-scope Q3 to "font delivery per script and APK budget". Correct the wording to "Roboto is the platform default; Roboto Flex is its variable sibling and must be bundled".

### [A7] [N3, C4, Z8, K5, D5, K8, R8, CB7, T18] - Severity: Major
*   **Affected Scope:** [9.3 lines 820-825, 10.3 lines 848-865, S9/S11](../rivox_m3_redesign_handoff.md#L848-L865)
*   **Discrepancy Description:** Behaviour changes sit in a design document with contradictory status labels.
*   ***AI Suggestion:*** PROPOSE FIX
*   ***Proposed Edit:*** Rename 10.3 to "Behaviour change register" and add columns Class, Related S-id, Verified/Inferred, Phase and Files.
    *   **Class "Failure path"** (F2, F3, F4, F5, F9) is pre-approved with the M3 state standard; each needs an idempotency note on any Retry.
    *   **Class "Happy path"** (F1, F6, F7, F8, F10, F11, F12) needs explicit approval.
    *   Reconcile 9.3 and S9/S11 to reference the register.
    *   Add a note: "Each item moves to `docs/BACKLOG.md`, and decisions Q1-Q4 and Q7 move to `docs/adr/`, once approved." The doc keeps only pointers after that.
    *   Editing BACKLOG and the ADRs themselves is a follow-up outside this target file.

### [A8] [D5, Z13, N6, C3, K9, Y6, T16] - Severity: Major
*   **Affected Scope:** [10.1 lines 829-839, section 8 "Must preserve" lines](../rivox_m3_redesign_handoff.md#L829-L839)
*   **Discrepancy Description:** The contract contradicts the proposals, and its references point at nothing.
*   ***AI Suggestion:*** PROPOSE FIX
*   ***Proposed Edit:*** Rewrite 10.1:
    *   **Structural rule:** "redesign PRs do not modify non-build methods of State/Notifier classes, or any provider, service or repository file; behaviour changes go through the 10.3 register".
    *   **Frozen pending decision:** flags (Q5, Q7), the spoken-practice route (F10).
    *   **Routing model:** Settings category pages are sub-routes under the existing `/settings/*` hubs (new route paths listed explicitly and added to section 3). List-detail panes resolve a deep link to the same route by opening the detail pane when width is 840dp or more, and push otherwise.
    *   Replace "every provider read listed in the audit" with "the provider reads in the 8.n Must preserve line".
    *   Narrow "query parameters" to the ones listed in section 3.
    *   Characterization tests only where logic moves (Home side effects out of `build`; optionally quiz `_submit`).

    Keep the Must preserve lists as reviewer hints. Drop line ranges from them in favour of method names.

### [A9] [N2, C1, D6, R15, YS6] - Severity: Major
*   **Affected Scope:** [S3 line 149, 6.1, Phase 1, 12.2 line 922](../rivox_m3_redesign_handoff.md#L149)
*   **Discrepancy Description:** The global scheme swap re-colours everything at once, about 45 `AppCard(color:)` sites are unhandled, and "one change fixes 140" is overstated.
*   ***AI Suggestion:*** PROPOSE FIX
*   ***Proposed Edit:***
    *   Adopt the scoped `Theme(data: newScheme)` wrapper on each migrated screen; switch the global theme at the Phase 4 exit.
    *   S3 benefit becomes "default fill changes on about 95 sites; about 45 `color:` sites are mapped individually to roles or `RivoxColors` containers during each screen's migration".
    *   Deprecate `color:`, enforced by the A5 test.
    *   "No overrides" becomes "no ColorScheme role overrides".

### [A10] [Z2, Z3, CB6, N8, D16] - Severity: Major
*   **Affected Scope:** [7.3 lines 336-343](../rivox_m3_redesign_handoff.md#L336-L343)
*   **Discrepancy Description:** Existing components are ignored.
*   ***AI Suggestion:*** PROPOSE FIX
*   ***Proposed Edit:*** Rewrite 7.3:
    *   Restyle `DashboardSectionHeader` (16 sites) as the single section header and delete the unused `SectionHeader`.
    *   Build the `AsyncStateView` empty slot on `EmptyStateGuide` and fold in the private `_EmptyState` variants (chat :1098, daily content :662, history :834).
    *   `UndoSnackBar` wraps the existing `SnackBarAction` undo pattern (`proposed_action_runner.dart:68`), with the label localised.
    *   `OfflineBanner` reads `NetworkService` / `AiProviderCheckStatus.offline`; a screen declares `requiresNetwork` (answers D16).
    *   `ConfirmDestructiveDialog` follows `external_link_confirm_dialog.dart`.
    *   Skeleton loading is dropped; default to a progress indicator.

### [A11] [Z7, N1, Z1] - Severity: Major
*   **Affected Scope:** 10.1, 7.2 ad row, section 1
*   ***AI Suggestion:*** PROPOSE FIX
*   ***Proposed Edit:***
    *   10.1 cites `docs/ENGINEERING_CONTRACTS.md` (all sections) as binding.
    *   The 7.2 ad row becomes "ad slots collapse to nothing when unloaded, no reserved height, no solid slab (per `ENGINEERING_CONTRACTS.md` Ad UX; enforced by `test/ad_ux_contract_test.dart`)".
    *   Section 1 gains a "Prior work" paragraph citing the July redesign, `docs/reviews/ui-review.md`, `ux-review.md`, `frontend-review.md` and `docs/adr/0001-product-wedge.md`, and states that Track A serves the wedge's "trust gates" priority.

### [A12b] [N7, R6, CB8] - Severity: Major
*   **Affected Scope:** [6.6 line 263](../rivox_m3_redesign_handoff.md#L263)
*   ***AI Suggestion:*** PROPOSE FIX
*   ***Proposed Edit:*** Remove `flutter_adaptive_scaffold`. Specify an in-house switch in `AppShell`/`MainBottomNav`: `MediaQuery.sizeOf(context).width >= 600` shows a `NavigationRail` beside the `StatefulNavigationShell`, otherwise a `NavigationBar`. Breakpoints move into `core/layout/responsive_layout.dart`. Mark "discontinued status reported by reviewer, verify on pub.dev" as irrelevant once the package is dropped.

### [A12c] [Z10] - Severity: Nit (bundled with A12)
*   ***AI Suggestion:*** PROPOSE FIX
*   ***Proposed Edit:*** Move the dynamic colour setting and the Material Symbols swap from Phase 5 to "Not planned; reconsider on request". They stay listed under Alternatives (A3).

### [A13] [D4, T2, N9] - Severity: Major
*   **Affected Scope:** New "## 1A. Goals, non-goals and acceptance criteria" after section 1
*   ***AI Suggestion:*** PROPOSE FIX
*   ***Proposed Edit:***
    *   **Goals:** one token-driven M3 theme; a11y fixes; state coverage.
    *   **Non-goals:** behaviour changes outside the 10.3 register; `hosting/`; iOS-specific verification ("iOS inherits the theme; not separately verified"); new features.
    *   **Acceptance:**
        *   A5 allowlist empty;
        *   invariant suite green;
        *   contrast AA measured for every custom colour pair;
        *   APK delta within the Phase 0 budget;
        *   no route, flag or contract test changed except via the register.

### [A14] [Z9, R7, CB4, CB8] - Severity: Major
*   **Affected Scope:** [6.1 line 202, S15, Phase 1](../rivox_m3_redesign_handoff.md#L202)
*   ***AI Suggestion:*** PROPOSE FIX
*   ***Proposed Edit:***
    *   Harmonise the custom colours once at design time with `material_color_utilities` `Blend.harmonize` (already transitive; add it as a direct dependency only if the script needs it) and store them as constants in `rivox_colors.dart`. No `dynamic_color` dependency.
    *   Add a component theme values table to section 7: dialog (shapeXL, headlineSmall), bottomSheet (showDragHandle, shapeXL top), FAB (shapeL), textButton/iconButton (48dp min), segmentedButton, switch, tabBar, divider (`outlineVariant`).

### [A15] [R5, CB5] - Severity: Major
*   **Affected Scope:** [Phase 2 line 884](../rivox_m3_redesign_handoff.md#L884)
*   ***AI Suggestion:*** PROPOSE FIX
*   ***Proposed Edit:*** "Each screen swaps `DashboardPageScaffold`/`GeometricWavyHeader` for an M3 app bar during its own migration. The old widgets remain until their last user (Phase 4) migrates, then they are deleted. `test/shell_tab_layout_test.dart` is updated to the new scaffold when Home migrates, keeping its CustomScrollView-inside-shell assertion."

### [A16] [Z12, K6, CB7, CB14, D8] - Severity: Major
*   **Affected Scope:** S19 line 165, Phase 1
*   ***AI Suggestion:*** PROPOSE FIX
*   ***Proposed Edit:*** Move predictive back out of Phase 1 into its own step after the quiz exit confirm (Phase 2). Files: `AndroidManifest.xml` (`enableOnBackInvokedCallback="true"` on MainActivity) and `app_theme.dart:282` (`PredictiveBackPageTransitionsBuilder`). Tests: the PopScope handlers in learn, create_quiz, welcome, settings and backup_settings, the quiz exit confirm, and the shell double-back-to-exit (`app_shell.dart:146-164`).

### [A17] [K7, D9, T7, D11, Y1, Y2, T9] - Severity: Major
*   **Affected Scope:** Lines 40, 71, 77-79, 85, 87-122, 159, 236
*   ***AI Suggestion:*** PROPOSE FIX
*   ***Proposed Edit:*** These counts were verified on 2026-11-07:
    *   **Routes:** `app_router.dart` has 35 `path:` entries: `/splash` and `/welcome` (instant pages, zero-duration transition), `/history` and `/chat` (redirects), 4 tabs, 27 pushed. Fix L85. Expand `/settings*` into `/settings`, `/settings/study`, `/settings/account` and `/settings/ai`.
    *   **Flags:** list all 10 (add `demoQuizImmediatelyAfterOnboarding = false`).
    *   **L40:** "six destructive actions" and "six screens can spin forever (Legal has a separate missing mounted check)".
    *   **L236:** "16 distinct radii".
    *   Add 8.3a/8.3b stubs for the Progress and Insights sheets ("inherit 8.3 tokens; sheet uses showDragHandle; charts get text summaries").

### [A18] [Y3, Y4, Y5, Y7, CB10, YS1, YS2, D15, Y10] - Severity: Major
*   **Affected Scope:** Lines 34-40, 147-152, 166, 182, 188, 209, 852, 928, 955
*   ***AI Suggestion:*** PROPOSE FIX
*   ***Proposed Edit:***
    *   Use "risk (inferred from code)" wording for all rendering claims.
    *   Contrast: "designed to meet AA; verify each generated pair".
    *   Rename the table header to "Defect" and add a Verified/Inferred column.
    *   Replace subjective phrases with facts, for example "fixed 200/260dp widths and no rail at any width" or "shadow on all 140 AppCard sites".
    *   Record "installed toolchain Flutter 3.47.1 stable; pubspec constraint >=3.44.0" and turn the Expressive caveat into a section 13 check.
    *   Date the references caveat (2026-11-07) and list the spec values to confirm: motion durations and easing, shape radii, type scale, the 600 and 840dp breakpoints.

### [A19] [K3, K18, R9, YS4, T6, K13, R12, CB13] - Severity: Major
*   **Affected Scope:** Section 11, 12.1, lines 16 and 143
*   ***AI Suggestion:*** PROPOSE FIX
*   ***Proposed Edit:***
    *   **Assign surfaces to phases:** Splash, What's New, tour and error page go to the pilot. The streak widget goes to Phase 4. Spoken practice is pending Q6. Backup applies only if the flag turns on.
    *   **Decision records:** add Owner and Record columns to 12.1. The owner is the product owner (you) or legal for Q10 and the Q3 licence. The record is an ADR in `docs/adr/`. Q3 is a gate before Phase 1.
    *   **Legend at L16:** "P0 = Mandatory (M); P1 = Mandatory unless deferred by an open question; P2 = Optional (O)".
    *   Spell out "Mandatory"/"Optional" in the phase titles.

### [A20] [R11, CB11] - Severity: Major
*   **Affected Scope:** Line 896
*   ***AI Suggestion:*** PROPOSE FIX
*   ***Proposed Edit:*** "New strings are added to `lib/l10n/app_en.arb` with keys named `<screen><Element>` (camelCase), then generated with `tool/generate_l10n.py` (not `flutter gen-l10n`; pubspec has `generate: false`). Other ARB files, including the blocked bn, ml and mr, fall back to English until translated. Translation is a separate workstream."

### [A21] [CB9, R13] - Severity: Major
*   **Affected Scope:** Phase 1-2
*   ***AI Suggestion:*** PROPOSE FIX
*   ***Proposed Edit:*** List these test cases with paths:
    *   `test/shared/async_state_view_test.dart`: loading, error with Retry callback, empty with action, data.
    *   `test/shared/confirm_destructive_dialog_test.dart` and `undo_snack_bar_test.dart`.
    *   `test/shell/adaptive_shell_test.dart`: bar at 599dp, rail at 600dp, list-detail at 840dp.
    *   `test/navigation/back_behaviour_test.dart`: quiz exit confirm, double-back exit.

### [A22] [K1, K2, K10, K11, K16, YS10] - Severity: Major
*   **Affected Scope:** Section 0, section 15, a new glossary
*   ***AI Suggestion:*** PROPOSE FIX
*   ***Justification:*** A human reader who is new to the project also needs these explained; it is not only for the zero-context reviewer.
*   ***Proposed Edit:***
    *   Add "0.2 Glossary":
        *   **EGM:** Google's open-source design-review plugin; "EGM review" means its five-stage fresh-reviewer protocol; passing means no unresolved Blocker or Major.
        *   **REA:** local reverse-engineering MCP tool used to inspect the built APK.
        *   **Also define:** Pretwa (marketing site under `hosting/`, out of scope), Built-in provider, Whisper key, daily pack, `.rivox` pack and PIN, goal mode, single-thread chat memory, profile read in Splash.
    *   Section 15: replace the machine-specific path with "run `egm-review` from an EGM-enabled agent; reports go to `docs/designs/rivox_m3_review/`".

### [A23] [D10, Y11] - Severity: Major
*   **Affected Scope:** [8.32, line ~781](../rivox_m3_redesign_handoff.md#L781)
*   ***AI Suggestion:*** PROPOSE FIX
*   ***Proposed Edit:*** The default becomes the XML route: `@android:dimen/system_app_widget_background_radius`, `?android:attr/colorBackground`-based colours, the label in `strings.xml`, `previewLayout`, `description`, `targetCellWidth`/`targetCellHeight`. Glance is an alternative requiring a Compose dependency and a Kotlin rewrite, costed separately. Remove "Glance is already in the APK" (not in the evidence table).

## PROPOSE FIX: selected Nits (NF)

### [NF] [various] - Severity: Nit
*   ***AI Suggestion:*** PROPOSE FIX (cheap, accuracy-related)
*   ***Proposed Edit:***
    *   **D12:** snackbar and menu radius changes to shapeXS (4dp).
    *   **D14:** "cardTheme colour #1A1A24".
    *   **Z14/CB12:** S21 becomes "`hassmire_logo.png` is used (`app_constants.dart:8`); `learn_anything_logo.png` and `feature_image.png` have no references in lib/, android/ or pubspec (static grep; pubspec bundles all of `assets/branding/`)". Section 13 item 5 is closed.
    *   **K15:** "11 shipped languages (10 non-English)".
    *   **T10:** front matter as a list.
    *   **T11:** "### 0.1 Evidence sources".
    *   **T14:** full sha256.
    *   **T15:** ```text fence.
    *   **YS11:** move the done REA item into the evidence table.
    *   **N10/CB15/YS14:** status lines point to `docs/designs/rivox_m3_review/`.
    *   **Y12:** drop the null contentDescription clause.
    *   **YS7:** licence risk "applies only if Q3 picks Google Sans Flex".
    *   **YS13:** Q6 names "Spoken practice (`/career/spoken-practice`), distinct from the Voice interview hub and Drill".
    *   **YS15:** fix the reference spacing and label.

## DECLINE (recorded, not fixed)

### [ND] [various] - Severity: Nit
*   ***AI Suggestion:*** DECLINE
*   ***Justification:*** These are low-value wording preferences or are superseded by the restructure:
    *   T12, T13, T17, T19;
    *   Y8, Y9, Y13, Y14, Y16, Y17, Y18;
    *   YS5, YS8, YS9, YS12;
    *   T8/Y15 (full paths everywhere; only the F-table is fixed, under A7);
    *   K14 (resolved by A12a), K17 (resolved by A12d), C5 and C6 (deferred, new behaviour), R14/CB14 App Links (needs `hosting/`, out of scope).
