# Stage 9 re-audit (round 2): Implementation Readiness

**Target:** `docs/designs/rivox_m3_redesign_handoff.md` revision 4, DetailedRange (section 11 onward).
**Reviewers:** fresh `egm-implementation-readiness`, `egm-codebase-details`, `egm-style`.
**Result:** 3 Blocker, 28 Major, 21 Nit (many overlap). Round 1 had 4 Blockers.

**Cap:** EGM allows one re-audit per stage in this mode. This stage has used it.

**Confirmed fixed:**
- Phase structure with entry, exit and files.
- A named lint mechanism.
- Predictive back as its own step.
- l10n steps (`tool/generate_l10n.py` does fall back to English).
- ADR owners.
- The large-file line counts.
- All Modify/Delete paths exist.
- Pushed routes use `MaterialPage`, so the transition change takes effect.

## Fixed directly after the re-audit (revision 5, 2026-11-08)

These were factual errors or internal contradictions:

- **AppCard counts were wrong.** Corrected to 139 calls, 121 default fill, and 18 top-level `color:` calls in 13 files. The earlier "about 45" counted nested `color:` arguments.
- **False precedent.** No test scans source today; the existing contract tests are unit tests of constants. The lint test now points at `tool/check_release_hygiene.dart` as the precedent.
- **Lint rules could not work as written.** Now specified:
  - word-boundary regexes;
  - multi-line matching to the closing parenthesis;
  - `IconButton` named constructors included;
  - legacy `AppTheme` palette constants banned (about 100 uses);
  - `fontSize:` and radius literals added to match 1A;
  - scope `lib/features` + `lib/shared`;
  - allowlist file format `path rule count`.
- **Phase order.** Phase 1 (foundations) now comes before the Pilot, which needs it.
- **Phase 0:**
  - It accepts the existing ADRs 0002-0006 (Modify, not Create).
  - Q2 is added.
  - Q4 is "baseline recorded".
  - The REA rerun (section 13 item 2) is placed in Phase 0.
  - The contrast check (item 4) moved to the Phase 1 exit, when the harmonised values exist.
  - The Q5 cleanup names the flag files.
- **Test fonts** load from `test/fonts/` in `flutter_test_config.dart`, so nothing ships in the APK. CI pins the Flutter version.
- **File lists:**
  - Pilot, Phase 2, Phase 3 and Phase 4 now name exact files.
  - The row ranges are fixed (Saved articles is in the Pilot; Cloud backup is only if its flag is enabled; Support is in Phase 4).
  - Register files are included (F7, F12, F17).
  - The Phase 4 global-switch files are listed.
  - The generated l10n files are covered.
- **Q gates** are added to each phase's entry criteria (Q8, Q9, Q10, Q6/Q11/Q12/Q13), with the related F items conditional.
- **Phase 1:**
  - The new UI font applies only to the new theme.
  - Predictive back is included in the new theme.
  - Legacy palette constants are deprecated.
- **Other fixes:**
  - The PopScope list includes `language_change_coordinator.dart`.
  - `slide_page_transitions.dart` is deleted.
  - The `AiStatusBadge.onGradient` removal is listed.
  - Phase 5 has entry and exit.
  - The decision record rule is stated.
  - The Q4 trigger is set (10% of active installs, owner can change it).
  - The Q13 judge is named.
  - The baseline folder is `docs/designs/rivox_m3_baseline/`.

## Open items, assigned to the implementation plan

The roadmap now delegates these to `docs/designs/rivox_m3_implementation_plan.md`, written in Phase 0 after the decisions it depends on. They are open until that plan exists and passes its own review.

| Origin | Open item |
|---|---|
| B1 (readiness) | Invariant harness API: `pumpScreen(...)` signature, `ProviderScope` overrides and fakes per screen, avoiding Isar, l10n and router setup, error and offline injection points, the first screens covered for the baseline. No test pumps a real screen today |
| M4/M11 (both) | Golden workflow: `matchesGoldenFile` vs package, Linux baseline updates from Windows (a CI `--update-goldens` job), file layout, local skip on Windows, re-baselining after Track A |
| M7/M8 (both) | Extraction targets: named widget classes and target files for chat, home, quiz play, learn, settings, welcome |
| M8 (readiness) | The local theme wrapper widget: name, file, brightness from `themeModeProvider`, keeping the per-locale font fallback, where it is applied |
| M11 (readiness) | The `requiresNetwork` screen set and the async-screen set by section 3 row, and the phase that wires each |
| M12 (readiness) | APK budget method: artifact, command (`flutter build appbundle --analyze-size`), baseline build, where results are recorded |
| M13 (readiness) | Mapping of section 4 findings to phases (S10, S14, S16, S17, S18, S20, S22) |
| M4 (codebase) | Per-phase ownership of every allowlisted file, including `lib/shared` (`api_limit_banner.dart`, `home_banner_slot.dart`, `next_session_card.dart`) and the dead `recommendations_expand_sheet.dart` |
| M12 (codebase) | Per-screen invariant and golden test file names |
| Style nits | "Sampled goldens" sampling rule; spec re-confirmation owner; ad risk wording; the `Register Fxx` phrasing; stale line references inside phases |

## Recommendation

The design (FeatureRange) converged to 0 Blockers in round 2. The roadmap is now correct on ordering, gates and shared files. What remains is implementation-plan detail that depends on Phase 0 decisions (fonts, seed variant).

EGM's Stage 8 path for this is "conclude review and begin detailed implementation planning". This document should be accepted as the design, and the open items above should move into the separate implementation plan, which gets its own `egm-review` (Stage 9 only) when written.
