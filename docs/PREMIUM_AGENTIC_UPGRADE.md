# Premium agentic upgrade (2026-10-25)

Implementation of the REA/product audit roadmap for Rivox. **AI credentials unchanged:** built-in generation still uses **NVIDIA API keys injected at CI/build time from git secrets** (`BuiltInAiConfig` / dart-defines). No hosted “Rivox API” tier was added.

## Shipped in this pass

### Phase 0 — Trust & clarity

| Item | Implementation |
|------|----------------|
| Single Home banner | `HomeBannerSlot` + `resolveHomeBanner()` — one of rate limit → add provider → chat intro |
| Next session first | `NextSessionCard` is the first sliver on Today; optional AI brief folded in via `SessionDirector` |
| No interstitials on trust surfaces | `ProductExperienceFlags.interstitialOnTrustSurfaces = false` — removed from Settings support section and Support screen video tile |
| Hide heuristic goal % | `showHeuristicGoalPercentages = false` — exam syllabus bar, career readiness % on Home and Skill Matrix |
| Demo after onboarding | `demoQuizImmediatelyAfterOnboarding` → `/quiz/play/:id` after welcome persist |

### Phase 1 — Agentic shell

| Item | Implementation |
|------|----------------|
| Four-tab shell | **Today** `/dashboard`, **Ask** `/ask`, **Path** `/learn`, **You** `/you` |
| Session director | `SessionDirector` + `sessionDirectorProvider` merges planner output + AI Study Pulse brief |
| Chat tab | `ChatScreen` in shell; `/chat` redirects to `/ask`; FAB hidden on Ask tab |
| History | Full list at pushed route `/history-full`; `/history` redirects to `/you` |
| My Library (uploads) | Unchanged at pushed route `/library` (not the Library tab — tab is paths/learn surface) |

### Phase 2 — Partial

| Item | Status |
|------|--------|
| Material 3 | Already enabled; bottom nav uses `ColorScheme.surface` |
| Unified card radius | `AppTheme.cardRadius` aligned to `dashboardCardRadius` (16) |
| Settings hub split | **You** → `/settings/study`, `/settings/account`, `/settings/ai` (+ full `/settings`); gated by `settingsHubSplit` |
| Minimal Today | `minimalTodayHome` — daily pick, progress sheet, Ask shortcuts; no create-quiz row / carousels |
| Ask-first cold start | `openAskAfterColdStart` — splash → `/ask?prompt=…` for returning users |
| Rivox icon set | `useRivoxIconSet` — outlined nav icons via `RivoxIcons` |

## Feature flags

All gates live in `lib/core/constants/product_experience_flags.dart`. Toggle there for experiments or rollback.

## Regression risks

- **Navigate undo / chat chips:** shell routes must use `go`, not `push` — `kShellTabPaths` and `ChatNavigationTargets` updated.
- **Notifications** targeting `/chat` rely on redirect to `/ask`.
- **Next session vs Pulse:** one provider refresh path; both invalidated in `invalidateHomeProviders`.
- **Four-tab tour** adds two coach-mark steps; walkthrough version unchanged — existing completers skip.

## Verified

- `flutter test test/home_banner_slot_test.dart`
- `flutter analyze` on touched areas (run locally before release)

## Not in scope (audit backlog)

- APK size diet / split ABI
- Settings screen file split (~1.3k LOC)
- Full WCAG / Semantics pass on quiz play
- Hosted AI tier (explicitly excluded — NVIDIA secrets remain source of truth for built-in AI)
