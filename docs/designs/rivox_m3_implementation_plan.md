# Rivox Material 3 redesign: implementation plan

**Status:** Draft for review (Phase 0, 2026-11-08). Next step: `egm-review` Stage 9 (implementation readiness) on this file.
**Design:** `docs/designs/rivox_m3_redesign_handoff.md` (revision 5, accepted 2026-11-08).
**Decisions it depends on:** ADR 0002 (fonts), 0003 (colour), 0004 (layout scope), 0005 (direction and migration), 0006 (flags and cold start), all accepted.
**Scope:** the open items assigned to this plan in `docs/designs/rivox_m3_review/implementation_readiness_report_round2.md`, plus the Phase 0 record. Order, gates and shared files stay in handoff section 11; this plan does not restate them.

| Readiness item | Section here |
|---|---|
| B1 invariant harness API | 1, 2 |
| M4/M11 golden workflow | 3 |
| M7/M8 extraction targets | 5 |
| M8 local theme wrapper | 4 |
| M11 `requiresNetwork` and async screen sets | 6 |
| M12 APK budget method | 7 |
| M13 section 4 findings to phases | 8 |
| M4 (codebase) allowlisted file ownership | 9 |
| M12 (codebase) per-screen test file names | 2 |
| Style nits | 10 |
| Q5 flag removal file list | 11 |

---

## 1. Invariant harness (built in Phase 0)

### 1.1 Files

| File | Purpose |
|---|---|
| `test/ui_invariants/test_fonts.dart` | Loads test fonts; serves Poppins to `google_fonts` through a mock `flutter/assets` channel |
| `test/ui_invariants/pump_screen.dart` | `ScreenVariant`, `PushedRoutes`, `pumpScreen(...)` |
| `test/ui_invariants/invariants.dart` | `UiRule`, `expectUiInvariants(...)` with the known-violation ratchet |
| `test/ui_invariants/flutter_test_config.dart`, `test/goldens/flutter_test_config.dart` | Load the fonts before each test file in those folders |
| `test/ui_invariants/screens/` | Per-screen invariant tests |
| `test/goldens/` | Golden tests (tag `golden`) and images under `test/goldens/baseline/<screen>/<variant>.png` |
| `test/fonts/` | Poppins (5 weights), Noto Naskh Arabic, Roboto (from the Flutter SDK), MaterialIcons (from the Flutter SDK), with their licences |
| `dart_test.yaml` | Declares the `golden` tag |

**Deviation from handoff section 11:** the font config lives in the two harness folders, not in `test/flutter_test_config.dart`. A root config would initialise the widget test binding for every test file, and that binding replaces HTTP with a stub that returns 400, which breaks the live-probe tests (`test/nvidia_live_probe_test.dart`, `test/model_generation_live_probe_test.dart`). Nothing is added to `pubspec.yaml` either way.

### 1.2 Fonts in tests

- `Roboto`, `MaterialIcons`, `NotoSans` (Roboto stands in) and `NotoNaskhArabic` are registered with `FontLoader`. The last two are the names `LocaleFontStore.fallbackFamiliesFor` puts in the theme.
- The current theme calls `GoogleFonts.poppinsTextTheme` and `GoogleFonts.poppins`, which fetch over HTTP. Tests set `GoogleFonts.config.allowRuntimeFetching = false` and answer `flutter/assets` requests for `test_fonts/Poppins-<Weight>.ttf` (listed in a merged `AssetManifest.bin`). Missing weights alias to the nearest file. Other keys fall through to `build/unit_test_assets`.
- `rootBundle.clear()` runs in every test's `setUp`: a cached asset future from a previous test belongs to that test's fake-async zone.
- Phase 1 adds Roboto Flex and the Noto families to `pubspec.yaml` (ADR 0002), so the new theme's fonts load as real assets with no shim.

### 1.3 API

```dart
Future<void> pumpScreen(
  WidgetTester tester,
  Widget screen, {
  ScreenVariant variant = ScreenVariant.compactLight,
  List<Override> overrides = const [],          // Riverpod fakes (section 2)
  ThemeData Function(Brightness, String languageCode)? theme, // default AppTheme
  PushedRoutes? pushed,                          // records context.push targets
  String initialLocation = '/',
  Duration asyncWarmup = Duration.zero,          // real time for isolate/platform work
});

Future<void> expectUiInvariants(
  WidgetTester tester, {
  Set<UiRule> knownViolations = const {},
  String? label,
});
```

- `ScreenVariant.matrix`: `360_light`, `360_dark`, `840_light` (840x1200dp), `360_text200`, `360_ar`. These are the handoff section 13 item 1 conditions.
- The router is a two-route `GoRouter`: the screen at `initialLocation`, and a catch-all that records the location in `PushedRoutes` and shows a placeholder. Screens are pumped without their destinations' dependencies.
- `UiRule`: `tapTarget48` (`androidTapTargetGuideline`), `labeledTapTargets` (`labeledTapTargetGuideline`), `textContrast` (`textContrastGuideline`), `noFrameworkException` (any exception or debug assertion during the frames, including 200% overflow).
- **Ratchet:** a rule that fails and is not in `knownViolations` fails the test; a rule listed in `knownViolations` that now passes also fails the test, with "remove it". Lists only shrink, like the lint allowlist.
- **Error and offline injection:** through `overrides`. A screen's async provider is overridden with `AsyncValue.error(...)` or a future that throws (error state), or a never-completing future (loading state). Offline is a fake `connectivityProvider` once `OfflineBanner` exists (Phase 1). Each screen test covers data, loading and error where the screen has async data (section 6).

### 1.4 Adding a screen

1. Add the case to the phase's test file (section 2) with an empty `known` map.
2. Run `RIVOX_RECORD_INVARIANTS=1 flutter test <file>`. Each test prints `RIVOX_KNOWN <screen> <variant> => {...}` and passes.
3. Paste the sets into `known`, with a one-line comment naming the cause.
4. Run without the variable: green.

### 1.5 Phase 0 baseline (recorded 2026-11-08, current theme)

| Screen | Variant | Known violations | Cause |
|---|---|---|---|
| Help center | 360_light, 840_light, 360_ar | noFrameworkException, textContrast | `AppCard` wraps `ListTile`s in a coloured `DecoratedBox` (ink hidden; framework assertion); provider `ActionChip`s at 4.03:1 |
| Help center | 360_dark, 360_text200 | noFrameworkException | as above |
| Legal (privacy) | 360_light, 360_dark, 840_light, 360_ar | textContrast | body / "last updated" text |
| Legal (privacy) | 360_text200 | none | |

Both screens are Pilot screens; their entries must be empty at the Pilot exit.

---

## 2. Per-screen fakes and test files

Source: Phase 0 dependency sweep (2026-11-08), every screen in handoff section 3. Every repository provider is built from `isarServiceProvider` (`lib/core/providers/app_providers.dart:62`), and `IsarService.db` throws until `init()` runs, so a screen test overrides each repository provider it reaches with a fake (`class FakeX extends Fake implements X`). Fakes live in `test/ui_invariants/fakes/`, one file per repository or service, shared by all screen tests.

### 2.1 Seams the harness needs (code changes, scheduled)

| Seam | Why | Where | Phase |
|---|---|---|---|
| Ad slot builder `adSlotBuilderProvider` (default builds today's `NativeAdWidget`; tests override it with an empty box) | `ScrollableNativeAdSlot` calls `MobileAds.instance.initialize()` (platform channel), leaves an unlistened `completeError` (`ads_init_service.dart:44`) and retry timers (`native_ad_widget.dart:45-51`). It is in 11 screens and sheets | `lib/shared/widgets/bottom_native_ad_slot.dart` (already in Track A for S18) | Track A |
| Banner ad builder for quiz play and results | `QuizBottomBannerAd` and `ResultsBannerCache.preload` use `BannerAd` and `NetworkService.instance` | The file that defines `QuizBottomBannerAd` | Phase 2 extraction PR |
| `interviewTtsServiceProvider` in chat | Chat creates `InterviewTtsService()` directly (FlutterTts plugin), unlike quiz play | `lib/features/chat/presentation/chat_screen.dart` | Phase 2 extraction PR |
| Static stores behind providers: `TopicBestStore`, `LevelSnapshotStore` (results), `VoiceInterviewEntitlement` (voice hub, quiz play voice mode), `ReminderPreferencesStore` and `SecondaryGoalsStore` (settings study cards) | Static or singleton calls that touch `path_provider` | The screen's own extraction PR | Phase 2 (results), Phase 4 (others) |
| Timer providers: `aiStatusProvider` (60 s periodic), `todayStudyProgressProvider` (1 s periodic) | `pumpAndSettle` never settles while they tick | Overridden with fixed values in tests; no code change | n/a |

### 2.2 Screen classes and fake sets

Class P = pumpable with no fakes; F = needs fakes; H = needs a seam from 2.1 first.

| Row | Screen | Class | Fakes (Riverpod overrides) | Test file | Phase |
|---|---|---|---|---|---|
| 28 | Help center | P | none | `test/ui_invariants/screens/baseline_screens_test.dart` | Phase 0 (done) |
| 29 | Legal | P | none (`asyncWarmup` for the asset) | same | Phase 0 (done) |
| 18 | You | P | none | `test/ui_invariants/screens/pilot_screens_test.dart` | Pilot |
| 9 | Saved articles | F + ad seam | `articleBookmarkStoreProvider` | same | Pilot |
| 1 | Splash | H | about 12 providers read in `_bootstrapCore`; `HomeWidgetService` and `NotificationService.instance` need seams | same (restyle only; logic stays covered by existing tests) | Pilot |
| 3, 3a, 3b | Home, progress sheet, insights | F + ad seam | profile, dashboardStats, personalization, learnerProfile, nextDecision, aiProviders, activeRateLimit, todaysDailyQuizOffer, sessionDirector, guidanceController, dailyQuizGenerating, dailyQuizScheduler, dailyContentService, dailyContentScheduler, aiStatus, todayStudyProgress, providerUsage, totalAiTokensToday | `test/ui_invariants/screens/home_screens_test.dart` | Phase 2 |
| 4 | Ask | H | personalization, generationJobService, chatRepository, llmManager; TTS seam | `test/ui_invariants/screens/ask_screen_test.dart` | Phase 2 |
| 12 | Create quiz | F | generationJobService, aiProviders, personalization, settings | `test/ui_invariants/screens/quiz_screens_test.dart` | Phase 2 |
| 13 | Quiz play | F (mock kind) / H (normal kinds, banner) | quizRepository, learnerRepository | same | Phase 2 |
| 14 | Results | H | quizRepository, knowledgeRepository, statsRepository, learnerRepository, flashcardRepository; static store seams; ad seam | same | Phase 2 |
| 5 | Learn | F + ad seam | personalization, nextDecision, learnerProfile, flashcardsDueCount, generationJobService, learningDataEpoch, learnerRepository | `test/ui_invariants/screens/learning_screens_test.dart` | Phase 3 |
| 6 | Path detail | F | learnerRepository, generationJobService | same | Phase 3 |
| 7 | Daily content | H | dailyContentScheduler, dailyContentService, learnerRepository, generationJobService, providerRepository, articleBookmarkStore; use a pack without a video (the static Dio validator runs only for videos) | same | Phase 3 |
| 8 | Resource reader | H | WebView: test the blocked and failed states only, with a fake `WebViewPlatform` | same | Phase 3 |
| 10 | Flashcards | F | flashcardRepository (pass `goalMode` to skip learnerRepository) | same | Phase 3 |
| 11 | Video search | P | a fake `YoutubeSearchService` through the constructor | same | Phase 3 |
| 15 | History | F + ad seam | quizRepository, statsRepository (quizzes segment only) | same | Phase 3 |
| 16 | Library | F + ad seam | knowledgeSourcesProvider (pass `initialGoalMode`) | same | Phase 3 |
| 17 | Camera scan | H | camera and permission plugins: test the error states only | same | Phase 3 |
| 19 | Settings | F + ad seam for `hub: ai` and `hub: account`; H for `all` and `study` | profile, settings, learnerProfile, aiProviders, firebaseConfigured, totalAiTokensToday, aiStatus | `test/ui_invariants/screens/settings_screens_test.dart` | Phase 4 |
| 20 | Providers | F | aiProviders, builtInQuota, aiStatus | same | Phase 4 |
| 22 | Study plan | F | studyPlanWeekData, personalization | `test/ui_invariants/screens/goal_tools_screens_test.dart` | Phase 4 |
| 23 | Mock setup | F | goalProgressRepository, personalization | same | Phase 4 |
| 24 | Skill matrix | F | careerSkills, personalization | same | Phase 4 |
| 25 | Voice interview hub | H | goalProgressRepository, knowledgeRepository, learnerRepository; entitlement seam; endless `repeat()` animation (use `pump(duration)`) | same | Phase 4 |
| 26 | Drill setup | F | goalProgressRepository, knowledgeRepository, learnerRepository | same | Phase 4 |
| 30 | Support | P + ad seam | none | same | Phase 4 |
| 2 | Welcome | F | authServiceProvider (isReady true), plus the providers read on finish | `test/ui_invariants/screens/welcome_screen_test.dart` | Phase 4 |

**To check when each screen is added:** voice interview hub and drill setup read inherited widgets (`context.l10n`, `GoRouterState.of`) synchronously in `initState`, which may assert in debug. The static flags `GenerationLimitReminder._scheduled` and `_streakReminderGen` persist between tests in one isolate, so Home tests reset them or run in their own file.

---

## 3. Golden workflow

- **Package:** `matchesGoldenFile` from `flutter_test`; no new dependency.
- **Authoritative host:** Linux with the pinned Flutter version (3.47.1, pinned in `.github/workflows/ci.yml` and `update-goldens.yml`). Text rasterisation differs slightly between hosts, so golden tests are skipped on Windows and macOS (`Platform.isLinux`, override `RIVOX_GOLDENS_ANY_HOST=1` for local inspection only).
- **Missing images:** a golden test with no image yet is skipped with "run the update-goldens workflow", so CI stays green between adding a screen and committing its images.
- **Creating or refreshing images:** run the `Update goldens` workflow (`workflow_dispatch`) on the branch. It runs `flutter test --tags golden --update-goldens test/goldens/` on Ubuntu and uploads the `goldens` artifact. Download it and commit the PNGs under `test/goldens/baseline/`.
- **Layout:** `test/goldens/baseline/<screen>/<variant>.png`. Migrated screens add `test/goldens/m3/<screen>/<variant>.png` in their phase. The baseline folder is kept until the Phase 4 exit for before/after review.
- **Sampling rule ("sampled goldens"):** every screen gets `360_light` and `360_dark`. Screens with a list or form also get `360_text200`. The shell and Home also get `840_light` and `360_ar`. Help and Legal (Phase 0) run the full matrix to prove the harness.
- **Re-baselining after Track A:** Track A changes the current theme's screens (tooltips, 48dp targets, failure states), so the baseline images of touched screens are refreshed by the workflow in the Track A exit PR. Reviewers compare before and after in the PR.
- **Phase 0 state:** the harness and the two golden tests are in place. The first images need one workflow run after the branch is pushed. No Linux host is available locally (no WSL or Docker on the development machine).

---

## 4. Local theme wrapper (Phases Pilot to 3)

- **Name and file:** `M3ScreenTheme` in `lib/core/theme/m3_screen_theme.dart`.
- **Behaviour:** a `ConsumerWidget` that reads `themeModeProvider` and `localeProvider` (as `AiQuizApp` does in `lib/app.dart`), resolves brightness (`ThemeMode.system` uses `MediaQuery.platformBrightnessOf`), and returns `Theme(data: RivoxTheme.light/dark(languageCode: code), child: child)`.
- **Per-locale font fallback:** `RivoxTheme` takes `languageCode` and applies `LocaleFontStore.fallbackFamiliesFor` exactly as `AppTheme._build` does, so script fallbacks stay.
- **Where applied:** at the top of each migrated screen's `build`, wrapping its `Scaffold`. Sheets and dialogs opened from a migrated screen inherit it because they are built with that screen's context. Shell surfaces (bottom nav, What's New, coach marks) are not wrapped (handoff 6.1 Migration).
- **Removal:** at the Phase 4 exit, `lib/app.dart` uses `RivoxTheme` globally and every `M3ScreenTheme` use is deleted in the same PR.
- **Tests:** `test/core/theme/m3_screen_theme_test.dart` checks brightness for all three modes and the fallback list for `ar`.

---

## 5. Extraction targets (gate before each large-screen restyle)

Each extraction is its own PR before the restyle PR: widgets move, no behaviour change, tests green (handoff section 11). New files go in `lib/features/<feature>/presentation/widgets/`; no feature has that folder yet. Line counts are as of HEAD `2db92bf` plus the Phase 0 Q5 change.

| Screen (lines) | Extract to | Classes | State lifting | Result |
|---|---|---|---|---|
| Home `dashboard_screen.dart` (about 640 after the Q5 change) | `widgets/quiz_of_the_day_card.dart`, `widgets/daily_learning_pack_card.dart`, `widgets/exam_banners.dart`, `widgets/career_readiness_card.dart`, `widgets/dashboard_sections.dart` (`buildDashboardSections`) | `QuizOfTheDayHomeCard`, `DailyLearningPackCard`, `ExamUrgencyBanner`, `ExamCountdownBanner`, `CareerReadinessCard` | None; all are self-contained | about 250 |
| Ask `chat_screen.dart` (1957) | `widgets/chat_bubble.dart`, `widgets/chat_edit_cards.dart`, `widgets/chat_composer_bar.dart`, `widgets/chat_chrome.dart`, `widgets/chat_edit_message_dialog.dart` | `ChatBubble`, `ChatInlineQuizFollowUps`, `ChatSuggestionChips`, `ChatSourceLink`; `ChatPathEditCard`, `ChatSyllabusEditCard`, `ChatSkillEditCard`; `ChatComposerBar`, `ChatAttachmentPill`; `ChatAvatar`, `ChatEmptyState`, `ChatTypingBubble`; `ChatEditMessageDialog` | Widgets alone reach about 1095 lines. Under 500 also needs `ChatEditUndoMixin`, `ChatComposerInputMixin` and a Notifier owning `_messages`, `_sending`, `_generation` and `_requestReply`. The Notifier is a separate PR with its own tests | about 500 |
| Quiz play `quiz_play_screen.dart` (1137) | `widgets/quiz_exam_countdown_bar.dart`, `widgets/quiz_play_progress_header.dart`, `widgets/quiz_question_card.dart`, `widgets/quiz_play_nav.dart`; `quiz/application/quiz_submission.dart` | `QuizExamCountdownBar`, `QuizPlayProgressHeader`, `QuizQuestionCard`, `QuizFlaggedStrip`, `QuizNavButtons`; `submitQuiz(...)` | `_submit` (272 lines) moves out, with an immutable snapshot in and a result out | about 485 |
| Learn `learn_screen.dart` (1092) | `widgets/learn_offer_cards.dart`, `widgets/learn_primary_path_section.dart`, `widgets/learn_next_step_card.dart`, `widgets/learn_quick_practice_section.dart`, `widgets/learn_path_lists.dart`, `widgets/learn_shared_pack_import.dart` | `LearnStarterOffer`, `LearnCareerPracticeCard`, `LearnPrimaryPathSection`, `LearnNextStepCard`, `LearnQuickPracticeSection`, `LearnPathLists`; `importSharedPathPack(...)` | Futures stay in the state and are passed down | about 510 |
| Settings `settings_screen.dart` (1460) | `widgets/goal_mode_settings_card.dart`, `widgets/goal_mode_settings_form.dart`, `widgets/daily_goal_settings_card.dart`, `widgets/ai_library_settings_card.dart`, `widgets/settings_section_tile.dart`, `widgets/settings_app_section.dart`, `widgets/settings_data_actions.dart` | `GoalModeSettingsCard`, `GoalModeSettingsForm`, `DailyGoalSettingsCard`, `AiLibrarySettingsCard`, `SettingsSectionTile`, `SettingsAppSection`, `SettingsDataActions` | Expanded state stays in the parent; controllers and callbacks are passed to the form | about 435 |
| Welcome `welcome_screen.dart` (1330) | `widgets/welcome_auth_page.dart`, `widgets/welcome_goal_mode_page.dart`, `widgets/welcome_profile_pages.dart`, `widgets/welcome_legal_page.dart` | `WelcomeAuthPage`, `WelcomeGoalModePage`, `WelcomeGoalModeCard`, `GoalModeOption`, `WelcomeIdentityPage`, `WelcomeHabitsPage`, `WelcomeLegalPage` | Auth busy and error state and the auth controllers move into `WelcomeAuthPage`, which reports back with `onAuthSuccess(user, fallbackName)` | about 430 |

Home's `_StatsSection` and `_QuizOfTheDayFeatureCard` were deleted by the Q5 change (section 11), so they are not extraction targets.

---

## 6. `requiresNetwork` and async screen sets

- **`requiresNetwork` (main content needs the network):** Resource reader (row 8), Video search (row 11). They show `OfflineBanner` plus their offline state in their migration phase (Phase 3; `OfflineBanner` exists from Phase 1).
- **Partly online (content local, one part online):** Home (row 3: Quiz of the day generation, AI brief), Ask (row 4: replies), Daily content (row 7: pack generation and video validation). They show `OfflineBanner` only when the online part is requested. Phase 2 (Home, Ask), Phase 3 (Daily content).
- **Generation actions only (form works offline):** Create quiz (12), Learn (5), Mock setup (23), Drill setup (26), Voice interview hub (25), Library actions (16). The action shows the offline message; the screen does not. Each in its own phase.

**Async screens (data, loading and error states tested in the screen's phase):**

| Screen | Mechanism today | Explicit error UI today |
|---|---|---|
| Home (3) | `.when` on profile, sessionDirector, QOTD | Partial (sessionDirector error is hidden) |
| Progress sheet (3a), Insights (3b) | `.when` | Yes |
| Learn (5) | `.when` and FutureBuilders | Yes for `.when` |
| Library (16), Study plan (22), Skill matrix (24), Providers (20) | `.when` | Yes |
| Settings AI library card (19) | `.when` | Yes |
| Path detail (6), Flashcards (10), Quiz play (13), Results (14), History (15), Voice hub (25) | Loading flags or FutureBuilder | No; they gain the `AsyncStateView` error state |
| Daily content (7), Create quiz (12), Mock setup (23), Drill setup (26), Legal (29) | Loading flags with inline error | Yes (inline) |

---

## 7. APK budget method (ADR 0002)

- **Artifact:** `build/app/outputs/flutter-apk/app-arm64-v8a-release.apk`.
- **Command:** `flutter build apk --release --split-per-abi --dart-define-from-file=tool/.local_dart_defines.json` (what `tool/build_release_apk.ps1` runs). Note: in Windows PowerShell that script stops on the Gradle deprecation warning written to stderr (`$ErrorActionPreference = 'Stop'`), so run the command directly until the script is fixed.
- **Budget:** release arm64 APK size at a phase exit minus the Phase 0 baseline must be at most 3,000,000 bytes.
- **Where recorded:** `docs/designs/rivox_m3_baseline/apk_size.md`, one row per measurement (date, commit, bytes, delta, pass/fail). Phase 0 writes the baseline row.
- **Detail when over budget:** `flutter build apk --release --target-platform android-arm64 --analyze-size` shows the asset breakdown. Fallback order is fixed by ADR 0002: subset Roboto Flex to wght and opsz, then move Noto Sans Telugu to on-demand.

---

## 8. Section 4 findings to phases

| Finding | Phase | How |
|---|---|---|
| S10 raw `'$e'` shown to users | Track A (with `AsyncStateView`) for the screens it touches; the rest in each screen's migration phase (skill matrix, settings: Phase 4; library: Phase 3; insights: Phase 2; legal: Pilot) | Friendly copy plus optional details disclosure |
| S14 numeric `EdgeInsets` | Each screen's migration phase | `RivoxTokens` spacing; checked in review (handoff 6.4) |
| S16 hard-coded English strings | Each screen's migration phase; shared widgets (`ReportIssueButton`, `NextSessionCard`, `ProgressionStrip`) with their first migrated user (Phase 2) | Move to `app_en.arb` (handoff localisation steps) |
| S17 time and date formats | Phase 4 (reminders, study plan, welcome) | `MaterialLocalizations` / `intl` |
| S18 double-inset ads | Track A (`bottom_native_ad_slot.dart` is in the Track A file list) | Ad slot follows the list's margins |
| S20 dark-mode leaks | Phase 1 for shared widgets on the `RivoxColors` path; each screen's phase for its own widgets; coach marks in the Pilot (token-independent fix) | All colours from `colorScheme` |
| S22 voice interview dark theme | Phase 4 | Derive the immersive mode from the dark scheme |

---

## 9. Allowlisted file ownership

The lint allowlist (`test/design_system_lint_allowlist.txt`, Phase 1) gets every file in `lib/features/` and `lib/shared/` with a violation. Each file is owned by the phase that migrates its screen. Shared files are owned by the phase of their first migrated user, and their legacy paint path is removed at Phase 4.

| File | Owner phase | Note |
|---|---|---|
| Screen files in handoff section 3 | The phase that migrates the row (handoff section 11) | |
| `lib/shared/widgets/app_card.dart`, `primary_button.dart`, `dashboard/dashboard_section_header.dart` | Phase 1 (re-themed behind the API); legacy path removed in Phase 4 | |
| `lib/shared/widgets/guidance/empty_state_guide.dart` | Track A (states); legacy path removed in Phase 4 | |
| `lib/shared/widgets/bottom_native_ad_slot.dart` | Track A (S18 and the ad seam) | |
| `lib/shared/widgets/dashboard/home_banner_slot.dart`, `lib/shared/widgets/next_session_card.dart` | Phase 2 (only Home uses them) | |
| `lib/shared/widgets/api_limit_banner.dart` | Phase 2 (used by `home_banner_slot.dart`) | Its dead use in Home went with the Q5 change |
| `lib/features/dashboard/presentation/recommendations_expand_sheet.dart` | Deleted 2026-11-08 | Its only caller was a Q5 dead branch; see docs/CLEANUP_2026-11-08.md |
| `lib/shared/widgets/dashboard/geometric_wavy_header.dart`, `dashboard_page_scaffold.dart` | Phase 4 (deleted) | |
| `lib/shared/widgets/ai_status_badge.dart` | Phase 4 (`onGradient` removed) | |
| Any other `lib/shared` file on the allowlist | The phase of its first migrated user | Listed per row when the allowlist is generated in Phase 1 |

---

## 10. Style nits resolved

- **"Sampled goldens":** defined in section 3.
- **Spec re-confirmation owner:** the implementer of each phase re-reads the section 8 specs of that phase's screens at phase start against the code at that commit, and lists any change in the phase PR description. The product owner approves changes to a spec.
- **Ad risk wording:** handoff 12.2 "Ads" stands as written; ad density per screen is a product decision outside this plan.
- **"Register Fxx" phrasing:** every reference means the row in handoff 10.3, and the change ships only in the phase that lists it.
- **Stale line references inside phases:** line numbers in the handoff are as of revision 5. Phase PRs cite symbols (class or method names), not line numbers.

---

## 11. Q5: flag-off branch removal (Phase 0, ADR 0006)

The four flags are permanent: `minimalTodayHome`, `homeSingleBannerQueue`, `collapseAiPulseIntoSessionDirector`, `agenticFourTabShell`.

**Done 2026-11-08.** Behaviour is unchanged: every removed branch was unreachable because the four flags were `true` compile-time constants.

| File | Change |
|---|---|
| `lib/core/constants/product_experience_flags.dart` | The four flags removed (six other flags stay) |
| `lib/features/dashboard/presentation/dashboard_screen.dart` | Removed the stacked-banner branch, the separate AI Study Pulse card, the weekly XP chart, the carousel Quiz of the day, the stats/analytics/learning-pulse/weekly-focus sections and the create-quiz row; deleted `_QuizOfTheDayFeatureCard` and `_StatsSection`; `_dashboardSections` now takes only `ui` and `l10n`. 1146 to 649 lines |
| `lib/core/personalization/dashboard_section_planner.dart` | `DashboardSlot` keeps the 5 live slots; `slotsFor` returns the former `slotsMinimal` lists |
| `lib/core/providers/session_director_provider.dart` | AI Study Pulse always feeds the session director |
| `lib/shared/widgets/dashboard/home_banner_slot.dart` | Flag guards removed; chat intro always opens Ask |
| `lib/shared/widgets/main_bottom_nav.dart` | Three-tab legacy nav and `historyBranch` removed |
| `lib/features/shell/presentation/app_shell.dart` | Coach-mark tour always uses the four-tab steps |
| `lib/shared/widgets/dashboard/dashboard_page_scaffold.dart` | Unreferenced `dashboardHeaderSettingsAction` removed |
| `lib/app.dart` | `ChatEntryFab` removed from the overlay stack |
| `lib/core/guidance/tour_steps.dart` | `tourHistoryTabKey` removed |
| `lib/shared/widgets/chat_entry_fab.dart`, `lib/core/services/chat_fab_position_store.dart`, `test/chat_entry_fab_test.dart` | Deleted: the global chat FAB only existed for the three-tab shell |
| `test/dashboard_section_planner_test.dart` | Tests `slotsFor` (the old non-minimal order no longer exists) |

**Verification:** `flutter analyze` reports no errors or warnings (12 existing infos). `flutter test`: green before, on a clean HEAD worktree (403 passed, 2 skipped), and green after (411 passed, 12 skipped). The difference is the 2 deleted `chat_entry_fab_test.dart` tests, the 10 new invariant tests and the 10 golden tests, which skip on Windows. Seven l10n keys are now unused in `lib/` (`tourHistoryTitle`, `tourHistoryBody`, `dashboardLearningPulse`, `examWeeklyFocusTitle`, `dashboardFocusAreaReason`, `dashboardSeeAll`, `dashboardContinueLearn`). They stay in the 14 ARB files for now; removing keys belongs to the translation workstream.

---

## 12. Phase 0 record

<!-- SECTION 12: filled at the end of Phase 0 -->
