# ADR 0005 - Material 3 redesign direction and migration

**Status:** Accepted
**Date:** 2026-11-07 (proposed); 2026-11-08 (accepted)
**Owners:** Product
**Accepted by:** product owner, 2026-11-08 (as proposed, with the Phase 0 instruction "complete all phase 0")
**Source:** `docs/designs/rivox_m3_redesign_handoff.md` 1.1, 5A, section 11; EGM review findings D1/T1, N1, N2, C1

## Context

The July 2026 dashboard redesign (`docs/logs/ENHANCEMENTS_LOG.md:1062-1074`) introduced the wavy header and the shadowed card system. `docs/reviews/ui-review.md` lists them as strengths and rates accessibility High/Fail.

**Redesign brief (product owner, 2026-11-07), quoted:**
- "Our ultimate goal is to transform the application's user experience and visual identity so that it feels like a product designed and built by Google."
- "Use the latest official Google Material Design guidelines as the primary design reference."
- "Excellent desktop and mobile experiences."
- "Preserve all existing business logic, workflows, integrations, API contracts and functional capabilities."

## Options

1. Keep the July visual language and fix accessibility, states and tonal issues in place.
2. Full M3 re-skin, swapping the global theme at once.
3. Full M3 re-skin, migrated per screen.

## Decision

Option 1 first, as Track A (accessibility and failure states on the current theme). Then option 3:
- each migrated screen is wrapped in a local `Theme(data: newTheme)`;
- the global theme switches at the Phase 4 exit;
- shared widgets are re-themed behind their existing APIs;
- the header is replaced by `SliverAppBar`.

## Consequences

- Visible mixed look between migrated and unmigrated screens until Phase 4. Accepted as a bounded state.
- Parts of the four-month-old July design are reversed.
- A source-scan lint test with a shrinking allowlist keeps CI green during the migration.

## Amendment (2026-11-08): global switch brought forward

The product owner asked for the Material 3 look across the app now, not at the Phase 4 exit. Done in one step, without per-screen theme wrappers:
- `AppTheme.light/dark` now produce the pure seed-generated Material 3 scheme (ADR 0003) and Roboto type scale.
- The gradient header (`GeometricWavyHeader`) became a flat Material 3 top app bar; Ask uses it too, title only.
- `AppCard`, `MainBottomNav`, `NextSessionCard`, `HomeBannerSlot`, `AdaptiveUiBanner`, `AiStatusBadge`, `DashboardSectionHeader` and `ProgressionStrip` read scheme roles.

What this does not do: it is not the full per-screen migration in the handoff. Screens still contain fixed colours for goal and status accents, and the quiz, results, voice interview and several other screens were not restyled individually. The lint allowlist and the remaining phases in `docs/designs/rivox_m3_redesign_handoff.md` still apply to them.
