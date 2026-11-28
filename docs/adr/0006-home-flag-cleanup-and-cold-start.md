# ADR 0006 - Home flag cleanup and cold-start landing

**Status:** Accepted
**Date:** 2026-11-07 (proposed); 2026-11-08 (accepted)
**Owners:** Product
**Accepted by:** product owner, 2026-11-08 (as proposed, with the Phase 0 instruction "complete all phase 0")
**Source:** `docs/designs/rivox_m3_redesign_handoff.md` 2.3, Q5, Q7

## Context

Under the current values in `lib/core/constants/product_experience_flags.dart`, the non-minimal branches of `dashboard_screen.dart` are dead code. Cold start lands on Ask (`openAskAfterColdStart = true`).

## Decision

- **Q5:** confirm that `minimalTodayHome`, `homeSingleBannerQueue`, `collapseAiPulseIntoSessionDirector` and `agenticFourTabShell` are permanent. Then remove the dead flag-off branches in Phase 0, with tests green before and after.
- **Q7:** keep cold start landing on Ask. The redesign does not change it.

## Consequences

- The Phase 2 Home migration touches less code.
- The flags remain in `product_experience_flags.dart` until their branches are removed. Removing a flag is recorded in `docs/PROJECT_LOG.md`.
