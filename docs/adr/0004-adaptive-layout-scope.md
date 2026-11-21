# ADR 0004 - Adaptive layout scope

**Status:** Accepted
**Date:** 2026-11-07
**Owners:** Product. The product owner delegated this decision to the EGM review recommendation.
**Source:** `docs/designs/rivox_m3_redesign_handoff.md` 6.6, Q4; EGM review findings Z4, N4, N7; resolution item A12a

## Context

The redesign brief asked for good desktop, tablet and mobile experiences. The app is Android-first and phone-first. There are no tablet or desktop usage figures. Today there is no rail, no `LayoutBuilder`, fixed 200/260dp card widths, and chat bubbles sized to 78% of the screen.

## Decision

**Mandatory:**
- compact layouts;
- content centred at max widths (reading 720dp, forms 560dp, chat 760dp);
- `NavigationRail` at 600dp and above, implemented in-house in `AppShell`, with no `flutter_adaptive_scaffold`.

**Deferred:** multi-pane and list-detail layouts at 840dp and above. They are reconsidered when tablet plus desktop exceed 10% of active installs in the Play Console device report. The product owner can change this threshold by amending this ADR.

**Q4 baseline (Phase 0, 2026-11-08):**
- Data source: Play Console, Statistics, Devices, by device type (phone, tablet, Chromebook/desktop), metric "Active devices", last 28 days.
- Current share: **not yet recorded.** Play Console is not reachable from the development environment. The product owner records the figure and its date here. The check is repeated at the Phase 4 exit.
- Since the app locks orientation to portrait (`lib/main.dart`, `SystemChrome.setPreferredOrientations`), tablet use is landscape-limited today. Any reopening of this ADR also reviews that lock.

## Consequences

- Wide screens get readable content and reachable navigation, but no extra panes.
- If list-detail is adopted later, detail routes keep their paths and deep links resolve to a pane at 840dp and above (handoff 9.3).
