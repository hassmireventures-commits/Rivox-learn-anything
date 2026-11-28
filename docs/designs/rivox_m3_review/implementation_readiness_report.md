# Stage 9: Implementation Readiness Test

Target: `docs/designs/rivox_m3_redesign_handoff.md`, DetailedRange lines 869-968 (sections 11-15).

Reviewers, each in a fresh context:
- `egm-implementation-readiness` (implementation-readiness standard)
- `egm-codebase-details` (implementation-readiness standard)
- `egm-style`

This was a single round. Fixes are deferred to `egm-resolve`.

**Verdict:** the section FAILS the Implementation Readiness Standard. The order of work is sensible. But the plan cannot be executed without design decisions, file lists and test infrastructure that it does not yet define.

**Repo facts confirmed by the codebase reviewer:**
- File line counts at L921 are exact.
- There are 140 `AppCard(` sites, and the `color:` parameter exists (`app_card.dart:11,19`).
- The existing classes are where the document says they are. The proposed classes do not exist yet, as expected.
- The manifest does not set `enableOnBackInvokedCallback`.
- There are 14 ARB files.
- Library `_consent` is a plain non-persisted bool (`my_library_screen.dart:32`).
- The installed toolchain is Flutter 3.47.1 stable. `pubspec.lock` only records the constraint `>=3.44.0`.

## egm-implementation-readiness: 3 Blocker, 8 Major, 4 Nit

| ID | Sev | Lines | Finding | Guidance |
|---|---|---|---|---|
| R1 | Blocker | 871, 880, 922, 844 | Every phase exit depends on goldens, but `test/` has 66 files and 0 `matchesGoldenFile`. There is no golden tooling in pubspec. CI (`.github/workflows/ci.yml:22-23`) runs analyze and test on Linux. The plan does not say which framework, file location, reference platform (Windows dev vs Linux CI font rendering), font loading in tests, or screen x width matrix to use. No phase captures a pre-theme baseline. Phase 1 changes every pixel on purpose, so "no layout regressions" needs a definition (layout-only checks, or approved re-baselining) | Add Phase 0.5 "Test harness" that defines the package, reference platform, test fonts, `test/goldens/`, the matrix, and baseline capture before any theme change |
| R2 | Blocker | 875-894 | There is no file boundary. Phase 1 names classes, not files. Phases 2-5 name screens. These infrastructure files go unlisted: font assets and pubspec `fonts:`, `AndroidManifest.xml` (S19), `analysis_options.yaml`, ARB and generator files | A per-phase table of exact paths marked Create, Modify or Delete |
| R3 | Blocker | 879 | No mechanism for the lint rules: they are not in `flutter_lints`, so they need custom_lint, a plugin, or a script extending `tool/check_release_hygiene.dart`. CI runs `flutter analyze --no-fatal-infos`, so warnings fail. There are about 60 `Color(0x...)` and about 60 `Colors.*` in `lib/features`, so a rule enabled in Phase 1 breaks CI until Phase 4 | Name the mechanism; start at info severity or a per-directory allowlist that shrinks each phase; state when it becomes an error |
| R4 | Major | 885, 888, 891 vs 921 | The large-file extraction mitigation is never scheduled, yet Phase 2 starts with chat (1957 lines) and quiz play (1137) | Add an "extract, no behaviour change, tests green" sub-step before each large file, listing widgets and target files |
| R5 | Major | 884 | `GeometricWavyHeader`/`DashboardPageScaffold` are used in 9 files across Phases 2-4. Deleted in Phase 2, restyled in place, or kept alongside? | State the coexistence strategy and the phase that deletes them |
| R6 | Major | 883 (6.6 L263) | The adaptive shell choice is left "for engineering", which breaks the Zero-Decision Rule. It is not in the Phase 0 list | Decide it, or add it to Phase 0; define how it plugs into `StatefulShellRoute.indexedStack`/`MainBottomNav` |
| R7 | Major | 876, 894 | `harmonizeWith` needs `dynamic_color`, which is not a dependency; only `material_color_utilities` is present, transitively. The Phase 5 dynamic colour setting needs it too, plus a persisted preference | Name the package and version, or use `material_color_utilities` `Blend.harmonize` directly |
| R8 | Major | 873, 885-891 | F1-F12 are decided in Phase 0 but never implemented in any phase (F2, F1, F3, F6, F12 manifest/network). Q5 has no slot | Map each F-ID and approved Q-ID to a phase and file |
| R9 | Major | 873 | Phase 0 has no record location and no approver. Product decisions (Q6, Q9, Q11) and legal decisions (Q10, the Q3 font licence) have no owner | Name where decisions are recorded and who signs off each; make the Q3 licence a hard gate before Phase 1 |
| R10 | Major | 932-938 | Section 13 items are not Phase 0/1 entry criteria. Item 4 has no method or threshold. Item 5 can be answered now with a grep | Fold them into the Phase 0 exit, each with a method and pass threshold |
| R11 | Major | 896 | The repo generates l10n with `tool/generate_l10n.py`, not `flutter gen-l10n`. There is no rule for new keys in the other 13 ARB files, and no naming convention | Give the exact steps and the fallback rule for each migrated screen |
| R12 | Nit | 875-894 | "(M)/(O)" reads like effort sizes | Spell out Mandatory/Optional |
| R13 | Nit | 878 | No Phase 1 test cases for `AsyncStateView`, `UndoSnackBar` or `ConfirmDestructiveDialog` | List the cases |
| R14 | Nit | 894 | App Links need `assetlinks.json` on a hosted domain, but `hosting/` is out of scope and the domain is unnamed | State the cross-scope dependency |
| R15 | Nit | 922 | Say how the `color:` override maps to M3 roles during the transition (about 36-45 sites pass a colour) | Add the mapping |

## egm-codebase-details: 1 Blocker, 9 Major, 5 Nit

| ID | Sev | Lines | Finding |
|---|---|---|---|
| CB1 | Blocker | 871, 880, 922 | Same as R1: no golden infrastructure (no comparator, golden_toolkit, alchemist or .png baselines). Phase 0 is "no code", so nothing captures a baseline. Goldens are meaningless while Poppins is fetched at runtime |
| CB2 | Major | 869-896 | Same as R2. Examples of missing paths: the homes for the new components, `analysis_options.yaml`, pubspec `fonts:`, `AndroidManifest.xml`, `app_theme.dart:282` (pageTransitionsTheme), `core/layout/responsive_layout.dart` |
| CB3 | Major | 879 | Same as R3. The options are custom_lint plus a rules package, an analyzer plugin, an `engineering_contracts_test.dart`-style scan, or review. The plan must pick one |
| CB4 | Major | 876, 894 | Undeclared dependencies: `harmonizeWith` (`dynamic_color` absent; `material_color_utilities` 0.13.0 is transitive, `pubspec.lock:1064-1071`); no pubspec `fonts:` block; Roboto Flex files and `allowRuntimeFetching` not listed; the "or drop google_fonts" choice unresolved; `dynamic_color`/`material_symbols_icons` unpinned |
| CB5 | Major | 884 | Same as R5, plus: `test/shell_tab_layout_test.dart:5` mirrors the DashboardScreen/DashboardPageScaffold layout contract, and the roadmap does not mention keeping or updating it |
| CB6 | Major | 877 | `DashboardSectionHeader` (dashboard_screen.dart:262, 289, 297, 340, 411, 445; insights_expand_sheet.dart:127-149) is ignored while the unused `SectionHeader` is revived (same as Z2) |
| CB7 | Major | 873, 875-894, 910 | Same as R8, plus the 9.3 Mandatory fixes (F2, F11) and Q8 are not placed. Predictive back in Phase 1 requires rechecking PopScope in learn, create_quiz, welcome, settings, backup_settings and app_shell (double-back-to-exit, `:146-164`). Phase 1 lists no test for this |
| CB8 | Major | 876, 883 | "Full component theme set (S15)" has no values for each theme; the adaptive shell choice is open (Zero-Decision Rule) |
| CB9 | Major | 871-894 | No specific test cases or file paths (AsyncStateView states, dialogs, breakpoint switching at 600/840dp, predictive back and double-back regression) |
| CB10 | Major | 928 | Wrong file: `pubspec.lock` records only the constraint. The installed SDK is Flutter 3.47.1 stable (2026-08-19); check Expressive availability against it |
| CB11 | Nit | 896, 926 | Same as R11. bn, ml and mr ARBs exist but are blocked, so say whether new keys go there |
| CB12 | Nit | 938, 894 | Answerable now: no references to `learn_anything_logo.png` (1,597,803 B) or `feature_image.png` (1,693,490 B) in lib/, android/ or pubspec. `hassmire_logo.png` is used. Caveats: dynamic paths are invisible to grep, and pubspec bundles all of `assets/branding/`, so removal means deleting the files |
| CB13 | Nit | 875-894 | Same as R12 |
| CB14 | Nit | 876, 894 | Predictive back needs both the manifest attribute and the builder change at `app_theme.dart:282` (it currently uses `slide_page_transitions.dart`). App Links need `assetlinks.json` under the out-of-scope `hosting/` |
| CB15 | Nit | 967 | The approval state is stale once this review completes |

## egm-style: 0 Blocker, 4 Major, 11 Nit

| ID | Sev | Lines | Finding |
|---|---|---|---|
| YS1 | Major | 928 | Expressive support is stated as fact and then marked unverified. Rewrite as an open check and add it to section 13 |
| YS2 | Major | 955 | The blanket "time of writing" caveat names no date and no values. List the spec-derived values to confirm (motion, radii, type scale, 840dp) and add the check as a section 13 item |
| YS3 | Major | 880, 922 | "Every screen ... no regressions in goldens" overclaims. Scope it to the screens in the golden suite, and say where baselines are captured |
| YS4 | Major | 873, 911, 914, 916 | The Phase 0 exit lists 4 items while the task says Q1-Q12. Q6, Q9 and Q11 have no owner. "Recorded" has no location. "F-defect" is undefined in this range |
| YS5 | Nit | 921, 922, 926 | Unitless numbers ("lines" missing); "most of the logic" is unmeasured; "a third of keys" and "140" have no source or commit |
| YS6 | Nit | 876 vs 922 | "No overrides" vs keeping the `color:` override; say "no ColorScheme role overrides" |
| YS7 | Nit | 924 | The licence risk applies only if Q3 picks Google Sans Flex |
| YS8 | Nit | 923 vs 937 | The contrast need is stated twice; make the risk "Unmeasured; see 13.4" |
| YS9 | Nit | 925 | Metaphor ("pull in opposite directions") and an uncheckable "help" |
| YS10 | Nit | 927, 935 | Fragment sentence; REA unexplained in this range; "see the evidence table" has no section number |
| YS11 | Nit | 935 | A struck-through Done item under "still required"; move it to the evidence table |
| YS12 | Nit | 894, 882-890 | "Polish" and "Expressive touches" are vague; the M/O legend has no pointer in this range |
| YS13 | Nit | 911 vs 891 | "Spoken practice" vs "Voice interview hub"/"Drill": same feature or not? |
| YS14 | Nit | 967 | Stale approval line; repeats NOT APPROVED |
| YS15 | Nit | 951, 952 | Stray space before a comma; "Accessibility" label links to the principles page |
