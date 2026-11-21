# Rivox Material 3 redesign: audit and design handoff

- **Status:** DESIGN ACCEPTED (revision 5, 2026-11-08). EGM review rounds 1 and 2 ran; at the re-audit cap the product owner chose "accept and proceed". Sections 1-10 had 0 open Blockers. The roadmap's open implementation-plan items (`rivox_m3_review/implementation_readiness_report_round2.md`) move to `docs/designs/rivox_m3_implementation_plan.md`, written in Phase 0 and reviewed separately. ADRs 0002 (fonts) and 0003 (brand colour) accepted 2026-11-08; 0005 and 0006 are still Proposed until Phase 0 accepts them. No code has changed. Not approved. Review state and reports: `docs/designs/rivox_m3_review/`. Companion files: `docs/designs/rivox_m3_provisional_screen_specs.md`, ADRs 0002-0006, BACKLOG B64-B81.
- **Date:** 2026-11-07
- **Branch at time of audit:** `build/r8-optimized-shrinking` (HEAD `2db92bf`, Rivox 1.1.2 build 25)
- **Scope:** the Flutter app under `lib/` and the Android streak widget. Pretwa (the Rivox marketing site under `hosting/`) is out of scope.

---

## 0. How to read this document

- **Verified** means the claim was read in source (file:line given) or observed in the shipped APK by REA (see 0.2).
- **Paths:** a path that starts with a top-level folder or file of the repository (`lib/`, `android/`, `assets/`, `docs/`, `test/`, `tool/`, `build/`, `.github/`, `pubspec.yaml`) is relative to the repository root. Any other path (for example `core/theme/app_theme.dart`) is relative to `lib/`. In section 3's File column, paths are relative to `lib/features/<feature>/presentation/`. A bare `:N` refers to the file named most recently in the same table row or screen subsection.
- **Inferred** means a reading of the code that was not observed at runtime. Inferred claims, including every claim about how something renders, are labelled "inferred" or "risk".
- **Proposed** means a design recommendation. Proposals are not facts about the current app.
- No screen was run on a device or emulator for this audit. All UX findings come from code and the build artifact. Section 13 lists the runtime checks that should be done before implementation.
- **Mandatory** items (M) fix accessibility, broken states, or inconsistency that blocks a coherent Material 3 system. **Optional** items (O) are enhancements. Mapping to the P-levels in section 4: P0 = Mandatory; P1 = Mandatory unless deferred by an open question in 12.1; P2 = Optional.

### 0.1 Evidence sources

| Source | What it gave | Limits |
|---|---|---|
| REA `identify_flutter_build` on `build/app/outputs/flutter-apk/app-arm64-v8a-release.apk` (sha256 `b089e9edc74b5d6a0b386bfc49b63e224555528d13a19bc7386614cf7bca62e8`, built 2026-10-31) | Flutter detected; arm64 libapp 15.3 MB, libflutter 11.7 MB, Dart snapshot hash `0451907c2eaa8467e848c0067bfe8ed4` | APK predates commit `2db92bf`. REA reported only 1 snapshot section in libapp (likely obfuscation or split debug info). |
| REA `inspect_artifact` (518 entries, complete) | Shipped assets: fonts, images, legal docs, ML Kit OCR lib, Isar, Play Services Ads | Inventory only, no runtime behaviour |
| REA `inspect_android_package` (jadx-headless-mcp 0.7.1) and `decode_android_resources` (apktool 3.0.3), same APK | Package `com.aiquiz.ai_quiz_app`, version 1.1.2, versionCode 2024 (split-per-ABI arm64 offset on top of build 24, inferred from Flutter's split-per-abi scheme), minSdk 24, targetSdk 36; 22 permissions; 12,344 classes; full decoded manifest; Android string resources (`app_name` = "Rivox"); 89 resource locales (mostly from libraries) | Static only; APK signatures not verified |
| REA `inspect_dart_aot` | Not available | Dart snapshot symbols not found (likely obfuscated build) |
| Source audit of `lib/` (431 Dart files, about 145k lines) | Routes, theme, tokens, every screen's actions, states and issues | Static reading only |
| Toolchain check | Installed Flutter 3.47.1 stable; `pubspec.yaml` constraint `flutter >=3.44.0`; `pubspec.lock` records only the constraint | Expressive availability checked 2026-11-08: none in 3.47.1 core (7.4) |

REA's manifest and resource inspection (`inspect_android_package`, `decode_android_resources`) was completed on 2026-11-07 against the Oct 31 APK and **rerun on 2026-11-08 against a fresh release build of HEAD `2db92bf`** (arm64 APK 50,648,461 B, sha256 `bd4ed2d1...9e84681`). Result: same package, minSdk 24, targetSdk 36, the same 22 permissions, 12,344 classes, the same components and the same 89 resource locales. Only difference: versionCode 2025 instead of 2024, the expected build 25 bump (section 13 item 2).

**Runtime evidence (Phase 0, 2026-11-08):** the HEAD release APK was run on the `LearnAnything_API36` emulator (Android 16, x86_64). Screens were captured into `docs/designs/rivox_m3_baseline/` (section 13 item 1), and the runtime checks in section 13 item 3 were done there.

### 0.2 Glossary

- **EGM (Elephant-Goldfish Model):** an open-source design-review plugin (https://github.com/google/elephant-goldfish-model). An "EGM review" runs five stages of reviewers who see only this document and the repository, not the conversation that produced it. Passing means no unresolved Blocker or Major finding. Reports for this document live in `docs/designs/rivox_m3_review/`.
- **REA:** a local reverse-engineering tool (MCP server) used here to inspect the built APK: Flutter build identity, asset inventory, decoded manifest and resources.
- **Pretwa:** the Rivox marketing website under `hosting/`. Out of scope.
- **Built-in provider:** the app's bundled AI provider, with a daily usage quota that a rewarded ad can extend. Users can also add their own cloud providers (API keys).
- **Whisper key:** the API key for the speech-to-text service used by voice features (mic in Ask, voice interview).
- **Daily pack:** the generated daily article plus video for the learner's goal (`/daily-content`).
- **`.rivox` pack and PIN:** a learning path exported to a `.rivox` file, protected by a 6-digit PIN the sender shares separately; importing needs the PIN.
- **Goal mode:** the learner's primary goal type: `learning`, `exam_prep` or `career`. It changes Home, Learn and colours.
- **Single-thread chat memory:** Ask keeps one continuous conversation per learner (no separate threads); learner memory is built from it.
- **Profile read (Splash):** the `learnerRepository.getOrCreateProfile` step of Splash bootstrap; without a profile, the app routes to onboarding.
- **F-items, S-items, Q-items:** F = behaviour defects (10.3), S = system UI findings (4.1), Q = open questions (12.1).

---

## 1. Executive summary

Rivox is an Android-first, AI-assisted learning app (quizzes, learning paths, an AI tutor chat, exam prep, career interview practice) built in Flutter with Riverpod, GoRouter, Isar, Firebase and on-device ML.

It already sets `useMaterial3: true`, uses an M3 `NavigationBar`, and has shared widgets for cards, buttons, headers and empty states. It departs from Material 3 in five verified ways:

1. **The colour system is hand-patched, not tonal.** `ColorScheme.fromSeed` is called and then `primary` is overridden with a different hue in light (#00B4D8 teal) and dark (#9D4EDD violet) (`core/theme/app_theme.dart:121-145`). Two goal colours used across exam and career screens (#E67E22 x33, #27AE60 x13) are not in the theme at all.
2. **Surfaces bypass the scheme.** `AppCard` (139 call sites in 37 files) paints its own white/#1E1E28 fill and a drop shadow instead of M3 tonal surface containers (`shared/widgets/app_card.dart:27-35`). Several helpers hard-code `charcoal`/white, which renders light colours on dark surfaces in dark mode (risk inferred from code).
3. **The signature header is a custom gradient wave**, not an M3 top app bar (`shared/widgets/dashboard/geometric_wavy_header.dart`). It has a fixed 112dp height, so titles risk clipping at large text scales (inferred from code).
4. **There is no adaptive layout.** There are 0 `LayoutBuilder` uses, no `NavigationRail`, and bottom nav at every width. Chat bubbles size to 78% of screen width.
5. **Accessibility and state coverage are uneven.** There are 0 `semanticLabel` uses, 7 icon buttons have no tooltip (S7), and 5 kinds of control have tap targets below 48dp (S8). Six screens can spin forever on a load error (a seventh, Legal, has a separate missing `mounted` check), and six destructive actions have no confirm or undo.

The redesign proposed here keeps every route, provider call and workflow, except changes listed in the 10.3 register. It replaces the visual layer with one token-driven M3 theme, swaps the wavy header for M3 top app bars, adds window-size-class layouts, and fixes the accessibility and state gaps. Section 11 orders the work: decisions and a test baseline first, then accessibility and failure-state fixes on the current theme (Track A), then a small pilot, then the theme foundations, then screen migrations.

The audit also found **behaviour defects** that are not visual. Section 10.3 lists them in a register that separates failure-path fixes (pre-approved) from happy-path changes (need explicit approval).

### 1.1 Prior work this plan builds on or reverses

- A dashboard visual redesign shipped on 2026-07-09 (`docs/logs/ENHANCEMENTS_LOG.md:1062-1074`). It introduced the palette, typography getters, `geometric_wavy_header.dart`, `dashboard_section_header.dart` and the dashboard card system. This plan replaces the header and restyles the cards; section 5A records why.
- `docs/reviews/ui-review.md:5-7` lists the cohesive theme, wavy headers and card system as strengths, and rates accessibility High/Fail (`ui-review.md:25-30`, `docs/reviews/ux-review.md:46`). See also `docs/reviews/frontend-review.md`.
- `docs/adr/0001-product-wedge.md` prioritises activation, quiz quality and trust gates. Track A (accessibility and failure states) serves the trust-gate priority and ships before any re-skin.
- `docs/ENGINEERING_CONTRACTS.md` is binding for this work (section 10.1).

---

## 1A. Goals, non-goals and acceptance criteria

Risks and their mitigations are in 12.2; open decisions and owners in 12.1.

**Goals**
1. One token-driven Material 3 theme (colour, type, shape, spacing, motion) used by every screen.
2. Accessibility: labelled controls, 48dp targets, text scale to 200%, contrast AA.
3. Every async surface has loading, empty, error-with-retry and offline states.

**Non-goals**
- Behaviour changes outside the 10.3 register.
- `hosting/` (Pretwa).
- iOS-specific verification: iOS inherits the theme but is not separately verified.
- New features.

**Acceptance criteria (all measurable)**
- The design-system lint allowlist (section 11, lint mechanism) is empty. The lint test covers: colour literals, `IconButton` tooltips, `AppCard(color:`, `fontSize:` literals and `BorderRadius.circular(<number>)` literals in `lib/features/` (Goal 1: colour, type, shape). Spacing and motion tokens are checked in review.
- The UI invariant suite (10.2) is green.
- Every screen in section 3 that loads async data renders through `AsyncStateView`, and has an invariant test that drives its error branch and finds a Retry control (Goal 3).
- Every screen marked `requiresNetwork` has a test that shows `OfflineBanner` when offline (Goal 3).
- Contrast is measured at AA or better for every custom colour pair.
- The APK size delta is within the budget set in Phase 0.
- No route, feature flag or contract test changes except through the 10.3 register.

---

## 2. Existing application architecture (verified)

### 2.1 Stack

- Flutter, Material 3 on (`core/theme/app_theme.dart:168`). Riverpod providers. GoRouter (`core/router/app_router.dart`).
- Local data: Isar (`libisar.so` in the APK). Remote: Firebase Auth, Analytics, Firestore.
- AI: user-supplied cloud providers plus a "Built-in" provider with a daily quota and a rewarded-ad unlock. On-device OCR (ML Kit, `libmlkit_google_ocr_pipeline.so`, 11 MB). Whisper STT and on-device TTS for voice features.
- Ads: Google Mobile Ads (Play Services Ads present in the APK). Native ad slots on about 12 screens, plus a quiz banner.
- Localisation: 14 ARB files. 11 languages ship (en, ta, ar, hi, te, es, fr, de, pt, zh, ja); bn, ml and mr are blocked (`core/constants/supported_languages.dart:26-40`). Non-English locales cover about 339 of 976 keys. Arabic ships, so RTL is in scope.

### 2.2 Navigation model

- `initialLocation: '/splash'`. There is no router-level redirect or auth guard (`app_router.dart:107-382`). Onboarding gating is imperative in `SplashScreen` (`features/onboarding/presentation/splash_screen.dart:50-65`).
- Cold start lands on **Ask** (`/ask?prompt=What should I do today?`) because `openAskAfterColdStart = true` (`core/constants/product_experience_flags.dart:25`). It does not land on Home.
- Shell: `StatefulShellRoute.indexedStack` with 4 tabs (`app_router.dart:129-179`), shown by `MainBottomNav` (`shared/widgets/main_bottom_nav.dart`):

| Tab | Route | Screen | Icons (outlined / filled) |
|---|---|---|---|
| Home | `/dashboard` | DashboardScreen | home |
| Ask | `/ask` | ChatScreen | chat_bubble |
| Learn | `/learn` | LearnScreen | signpost |
| You | `/you` | YouScreen | account_circle |

- The 27 pushed routes are all top-level, so they cover the shell and hide the nav bar. No route is nested under a tab.
- Back: a non-Home tab goes to Home; on Home, two presses within 2s exit (`features/shell/presentation/app_shell.dart:146-164`).
- Deep links: custom scheme `learnanything://` only, with no verified https App Links (`android/app/src/main/AndroidManifest.xml:35-40`). The deep-link handler uses `router.go`, which replaces the stack even for non-tab routes (`core/services/deep_link_handler.dart:46-51`).

### 2.3 Feature flags that change what renders today

All 10 flags in `core/constants/product_experience_flags.dart`:

| Flag | Value | Line |
|---|---|---|
| `showHeuristicGoalPercentages` | false | :4 |
| `homeSingleBannerQueue` | true | :7 |
| `collapseAiPulseIntoSessionDirector` | true | :10 |
| `interstitialOnTrustSurfaces` | false | :13 |
| `demoQuizImmediatelyAfterOnboarding` | false | :16 |
| `agenticFourTabShell` | true | :19 |
| `minimalTodayHome` | true | :22 |
| `openAskAfterColdStart` | true | :25 |
| `useRivoxIconSet` | true | :28 |
| `settingsHubSplit` | true | :31 |

Also `kCloudBackupEnabled = false` (`core/services/backup_flags.dart:5`).

Consequence: the non-minimal branches of `dashboard_screen.dart` (carousels, stats grid, recommendations, recent activity) are **dead code under current flags**. The redesign targets the flag-on experience. Removing dead branches is frozen pending decision Q5 (12.1).

---

## 3. Screen and feature inventory

`core/router/app_router.dart` has 35 `path:` entries (verified 2026-11-07):
- 2 instant pages (zero-duration transition): `/splash`, `/welcome`.
- 2 redirects: `/history` to `/you`, `/chat` to `/ask`.
- 4 shell tabs: `/dashboard`, `/ask`, `/learn`, `/you`.
- 27 pushed routes.

Query parameters in use: `/ask?prompt=`, `/learn?generatePath=1|fromContent=1`, `/flashcards?goal=`, `/resource?url=&title=&topic=` (or extra), `/paths/:id?module=`, `/quiz/create?topic=&difficulty=&type=&count=`, `/quiz/play/:id?voice=&persona=&tone=`, `/quiz/results/:id?voice=&persona=`, `/library?goal=`, `/library/scan?photo=1`, `/video?q=`, `/history-full?segment=`.

Line counts show where refactoring risk concentrates.

| # | Screen | Route | File (lines) | Reachable today |
|---|---|---|---|---|
| 1 | Splash | `/splash` | onboarding/splash_screen.dart (157) | Yes |
| 2 | Welcome (5-step onboarding) | `/welcome` | onboarding/welcome_screen.dart (1330) | First run |
| 3 | Home ("Today") | `/dashboard` | dashboard/dashboard_screen.dart (1146) | Tab |
| 3a | Progress sheet | sheet | dashboard/home_progress_sheet.dart (211) | From Home |
| 3b | Insights sheet | sheet | dashboard/insights_expand_sheet.dart (273) | From progress sheet |
| 3c | Recommendations sheet | sheet | (deleted 2026-11-08, unreferenced after the Q5 cleanup) | n/a |
| 4 | Ask (tutor chat) | `/ask` | chat/chat_screen.dart (1957) | Tab, cold-start landing |
| 5 | Learn | `/learn` | learn/learn_screen.dart (1092) | Tab |
| 6 | Path detail (list + map) | `/paths/:id` | learn/path_detail_screen.dart (883) | Yes |
| 7 | Daily content | `/daily-content` | learn/daily_content_detail_screen.dart (702) | Yes |
| 8 | Resource reader (WebView) | `/resource` | learn/resource_webview_screen.dart (332) | Yes |
| 9 | Saved articles | `/saved-articles` | learn/saved_articles_screen.dart (95) | Yes |
| 10 | Flashcard review | `/flashcards` | learn/flashcard_review_screen.dart (256) | Yes |
| 11 | Video search | `/video` | learn/video_search_screen.dart (167) | Via chat actions |
| 12 | Create quiz | `/quiz/create` | quiz/create_quiz_screen.dart (792) | Yes |
| 13 | Quiz play (4 modes) | `/quiz/play/:id` | quiz/quiz_play_screen.dart (1137) | Yes |
| 14 | Results | `/quiz/results/:id` | quiz/results_screen.dart (858) | Yes |
| 15 | History (quizzes, notifications) | `/history-full` | history/history_screen.dart (891) | From You |
| 16 | My library | `/library` | library/my_library_screen.dart (522) | Yes |
| 17 | Camera scan + OCR | `/library/scan` | library/camera_scan_screen.dart (331) | Yes |
| 18 | You | `/you` | shell/you_screen.dart (116) | Tab |
| 19 | Settings (hubs) | `/settings`, `/settings/study`, `/settings/account`, `/settings/ai` | settings/settings_screen.dart (1460) | Yes |
| 20 | AI providers + editor sheet | `/settings/providers` | settings/providers_screen.dart (624) | Yes |
| 21 | Cloud backup | `/settings/backup` | settings/backup_settings_screen.dart (447) | No (flag off) |
| 22 | Study plan | `/exam/plan` | exam/study_plan_screen.dart (282) | Exam goal |
| 23 | Mock exam setup | `/exam/mock/create` | exam/mock_create_screen.dart (343) | Exam goal |
| 24 | Skill matrix | `/career/matrix` | career/skill_matrix_screen.dart (364) | Career goal |
| 25 | Voice interview hub | `/career/voice-interview` | career/voice_interview_hub_screen.dart (590) | Yes |
| 26 | Interview drill setup | `/career/drill/create` | career/drill_create_screen.dart (301) | Yes |
| 27 | Spoken practice | `/career/spoken-practice` | career/spoken_practice_screen.dart (540) | **No entry point found** (orphan route) |
| 28 | Help center | `/help` | guidance/help_center_screen.dart (78) | Yes |
| 29 | Legal document | `/legal/:docId` | legal/legal_document_screen.dart (92) | Yes |
| 30 | Support | `/support` | support/support_screen.dart (203) | Yes |
| - | Router error page | any unknown | app_router.dart:376-381 | Yes |

**Android home-screen widget** (found by REA in the manifest, not a Flutter screen): `StreakWidgetProvider` (`android/app/src/main/kotlin/com/aiquiz/ai_quiz_app/StreakWidgetProvider.kt`). Its layout is `android/app/src/main/res/layout/streak_widget.xml`:
- Gradient background with a 20dp radius (`android/app/src/main/res/drawable/streak_widget_background.xml`).
- Streak count at 22sp bold.
- A label hard-coded in the layout as "day streak. Tap to continue": English only, not a string resource.
- The widget root has no `contentDescription` (accessibility consequence in 8.32).
- Min size 180x60dp, resizable.

It is in scope for the redesign (section 8.32).

Significant non-route surfaces: reminder setup sheet (574), What's New sheet, coach-mark tour, generation overlay, quota dialogs, provider guide sheet, backup passphrase sheet, interview voice input bar (452), global generation banners (`app.dart:55-56`).

`features/multiplayer/presentation/` is **empty**. `onboarding_provider_step.dart` (322) is **unused**.

---

## 4. Current UI/UX audit

### 4.1 System-level findings

Priority: P0 blocks a coherent M3 system or is an accessibility or data-loss risk. P1 is a strong UX gain. P2 is polish.

| ID | Current implementation (evidence) | Problem | Recommendation | UX benefit | Pri |
|---|---|---|---|---|---|
| S1 | `fromSeed(#6B5BFF)` then roles overridden (`app_theme.dart:121-145`): `primary` light #00B4D8 / dark #9D4EDD; `secondary` coral #FF6B6B in both; `tertiary` #00B4D8 (equal to primary in light only); dark also overrides `surface` #101018 and `onSurfaceVariant`; `scaffoldBackgroundColor` hard-coded (`:171-173`) | Light and dark have different brand hues; tonal relationships are broken; `purpleStart` is actually teal | One seed, no ColorScheme role overrides; tonal palettes generated by M3; scheme variant chosen in Phase 0 (5A) | Brand hue identical in both modes; M3 tonal pairs are designed to meet AA, and each generated pair is verified (section 13) | P0 |
| S2 | #E67E22 (x33) and #27AE60 (x13) hard-coded in exam/career/history/onboarding; `accentOrange` is #FDCB6E yellow used as text on white | Off-system colours; yellow on white fails contrast (inferred from values, not measured) | Goal-mode colours become harmonised custom colours in a `ThemeExtension` with container/on-container pairs | Exam and career stay recognisable without breaking the palette | P0 |
| S3 | `AppCard` custom fill and shadow (`app_card.dart:27-35`), 139 calls; plain `Card` 0 uses, so `cardTheme` is mostly dead | Not tonal; a drop shadow on all 140 AppCard sites; dark card #1E1E28 differs from the `cardTheme` colour #1A1A24 (`app_theme.dart:187`) | Re-theme `AppCard` behind its existing API onto M3 `Card` variants (filled, outlined, elevated) with `surfaceContainer*` roles; no custom shadow; deprecate `color:` | Default fill changes on 121 of the 139 call sites; the 18 calls (13 files) that pass a top-level `color:` are mapped individually to roles or `RivoxColors` containers during each screen's migration | P0 |
| S4 | `GeometricWavyHeader` gradient wave, fixed 112dp + inset; title maxLines 2 at 20sp (`geometric_wavy_header.dart:177-299`); ignores gradient in dark | Not an M3 pattern; title clipping risk at large font scale (inferred); gradient and wave on every hub page | Replace with `SliverAppBar.medium`/`.large` (M3 medium/large top app bar) that collapses on scroll; alternatives in 5A | Standard M3 scroll behaviour; height grows with text scale | P0 |
| S5 | `GoogleFonts.poppinsTextTheme` (`app_theme.dart:155`); REA: no font file in the APK, so it is fetched at runtime; locale fallbacks (NotoSansTamil, Telugu, Devanagari, NotoNaskhArabic, NotoSansSC, NotoSansJP) are also fetched at runtime (`core/locale/locale_font_store.dart:14-18, 103-121`) | First launch offline falls back to the system font (inferred from google_fonts behaviour); Poppins is a geometric display face, not an M3 default | Per-script font delivery with an APK budget (6.2, decision Q3); M3 type scale | Defined typography offline for each shipped locale, within the APK budget | P0 |
| S6 | 0 `LayoutBuilder`; no `NavigationRail`; `ResponsiveLayout.useTwoColumn` unused; fixed card sizes 200/260; chat bubble 0.78 x width | Fixed 200/260dp card widths and no rail at any width; bubble width grows with screen width | Bar below 600dp, rail at 600dp and above, content max widths (section 6.6). Multi-pane layouts deferred until Q4 is answered with usage data | Content stays at readable widths on tablets and desktop; navigation stays reachable on wide screens | P1 |
| S7 | 0 `semanticLabel`; `AppCard`/`PrimaryButton` `semanticsLabel` never passed; icon buttons without tooltip (welcome back, path expand, empty-state close, camera remove, password toggles, study plan chevrons, settings back) | Screen reader users get unlabeled controls | Lint rule plus a pass: every `IconButton` has a tooltip; tappable cards get semantics labels | WCAG 2.2 AA alignment | P0 |
| S8 | Tap targets below 48dp: chat bubble actions (`minimumSize: Size.zero`, 14px icons, `chat_screen.dart:1280-1287`), composer tools 40x40, camera remove 28x28, ad dismiss 32x32, compact chips | Hard to hit; fails M3 and Android a11y guidance | Minimum 48x48 target everywhere (visual size can stay smaller) | Fewer mis-taps | P0 |
| S9 | Load futures without try/catch: Chat `_load`, Flashcards, Video search, Quiz play, Results, History (6 screens); Legal has no `mounted` check | Infinite spinner on error | Standard `AsyncStateView` (loading, error with retry, empty, data) used by every screen. Behaviour fix: register item F3 (failure path, pre-approved) | No dead ends | P0 |
| S10 | Raw `'$e'` shown to users in about 8 places (skill matrix, library, insights, settings, legal) | Leaks exceptions; unreadable | Map to friendly copy with an optional "details" disclosure | Trust | P1 |
| S11 | Destructive actions with no confirm or undo: History swipe delete (swipe only), library source delete, saved article remove, skill delete, provider delete, data import overwrite | Accidental data loss | Undo snackbar for single items; confirm dialog for bulk/irreversible; non-gesture delete alternative. Behaviour fix: register item F13 (failure path, pre-approved) | Deleted items recoverable for the undo window; irreversible actions need a second tap | P0 |
| S12 | Button mix: `PrimaryButton` 40, `FilledButton` 49, `OutlinedButton` 59 (43 `.icon`), `TextButton` 76; `ElevatedButton` 0 but themed; screens stack 4-6 full-width buttons (Results) | No clear emphasis hierarchy | One filled primary per view; tonal for secondary; outlined/text for tertiary (section 7.1) | Clear next action | P1 |
| S13 | Radii: 12 x23, 16 x14, 4 x12, 14 x12, 8 x9, 20 x6, 10 x5 and 9 other values | Shape noise | M3 shape scale only (section 6.3) | Coherence | P1 |
| S14 | 207 numeric `EdgeInsets` in features/shared; about 15 use tokens | Spacing drift | 4dp spacing tokens (section 6.4) | Rhythm and alignment | P1 |
| S15 | No dialog, bottomSheet, FAB, textButton, iconButton, segmentedButton, switch, tabBar or divider themes | Components fall back to defaults mixed with per-site overrides | Full component theme set (section 7) | Consistency for free | P1 |
| S16 | Hard-coded English strings bypassing l10n in chat, spoken practice, backup, reminders, legal, path detail, video, results, history, ReportIssueButton, NextSessionCard, ProgressionStrip | Untranslated UI in the 10 shipped non-English languages (11 ship in total) | Move to ARB as part of each screen migration (section 11, Localisation) | All visible strings come from ARB | P1 |
| S17 | Three time formats in reminders (12h hard-coded, raw 24h, MaterialLocalizations); US M/D in study plan; d/m/y in welcome | Inconsistent and not locale-aware | Always `MaterialLocalizations`/`intl` | Correct for every locale | P1 |
| S18 | Ads inside already padded lists are double-inset (`bottom_native_ad_slot.dart:36-41`) | Misalignment | Ad slots follow the list's own content margins | Visual alignment | P2 |
| S19 | Page transitions: custom fade + 4% slide on Android (`core/theme/slide_page_transitions.dart`); `NoAnimationPageTransitionsBuilder` unused. REA: `MainActivity` does not set `android:enableOnBackInvokedCallback="true"` (decoded manifest; also absent from `android/app/src/main/AndroidManifest.xml`) | Not M3 motion; predictive back cannot work without the manifest opt-in | M3 easing tokens now. Predictive back is a separate step (section 11, after the quiz exit confirm): `enableOnBackInvokedCallback="true"` on `MainActivity` plus `PredictiveBackPageTransitionsBuilder` at `app_theme.dart:282`, with regression tests for every `PopScope` and the shell double-back-to-exit | Android 14+ back-gesture preview animation | P1 |
| S20 | Dark-mode leaks (inferred from code): `AppTheme.cardTitle`/`sectionHeading` default to `charcoal`; `HorizontalFeatureCard` secondary and `RecommendationsExpandSheet` are white in dark; coach-mark card white with no text colour | Hard-coded light colours render on dark surfaces | All colour from `colorScheme` roles | No hard-coded light surfaces in dark mode | P0 |
| S21 | Old branding ships: `learn_anything_logo.png` 1.6 MB, `feature_image.png` 1.7 MB, `hassmire_logo.png` (REA inventory) | `hassmire_logo.png` is used (`core/constants/app_constants.dart:8`, `shared/widgets/hassmire_logo.dart`, Settings About). `learn_anything_logo.png` and `feature_image.png` have no references in `lib/`, `android/` or `pubspec.yaml` (static grep; `pubspec.yaml` bundles all of `assets/branding/`, and dynamic paths would not show) | Delete the two unreferenced files; keep the Hassmire mark | About 3.3 MB smaller APK | P2 |
| S22 | Voice interview hub forces a custom dark theme with hex constants (`career/voice_interview_theme.dart`) | Ignores system theme; separate visual language | Keep an immersive mode, but derive it from the dark scheme | One system | P2 |

### 4.2 Per-screen issues

Per-screen issues are listed with each screen's spec in section 8, so problem and proposal sit together.

---

## 5. Recommended design direction

**Principle: Material 3 as the system, Rivox as the voice.** The goal is not to clone Gmail or Google Classroom. It is to apply the same rules those products follow: tonal colour, a strict type scale, a consistent shape scale, adaptive layouts, M3 duration and easing tokens (6.8), and the accessibility standards in 6.9.

Five commitments:

1. **Tonal surfaces, one accent.** Tonal surface containers carry hierarchy. Shadows and gradients are removed from everyday UI (gradients stay only in splash and share images). Brand colour shows up in primary actions, selection and progress.
2. **Content first.** Top app bars collapse on scroll. Cards are only used to group content. Lists use M3 list items rather than a card per row where the rows are homogeneous (settings, sources, history).
3. **One obvious next action per screen.** A single filled button or FAB; everything else steps down in emphasis.
4. **Usable at every width.** Every screen works at compact width and keeps content at a readable max width on larger screens, with a navigation rail at 600dp and above. Multi-pane layouts wait for usage data (Q4).
5. **Explicit, recoverable states.** Every async surface has loading, empty, error (with retry) and offline states, using shared components.

Material 3 Expressive (2025) adds stronger shape morphing, spring motion, more emphatic typography and new components (for example the button group, split button, floating toolbar and loading indicator). Which Expressive components ship natively in the installed Flutter 3.47.1 has not been checked yet (section 13). This spec therefore uses **baseline M3 as mandatory** and lists Expressive touches as **optional** (section 7.4), adopted only where Flutter provides them natively.

---

## 5A. Alternatives considered

| # | Decision | Options | Chosen | Trade-off and reason |
|---|---|---|---|---|
| 1 | Overall direction | (a) Keep the July 2026 visual language (wavy header, card system) and fix accessibility, states and tonal correctness in place; (b) full M3 re-skin | (a) partly, as Track A; then (b) | Track A delivers the user-harm fixes on the current theme first. The full re-skin is kept because the product owner's redesign brief asks for it; the brief is quoted in ADR 0005. Technical reason: the July header's fixed-height gradient and the shadowed cards conflict with M3 tonal surfaces and text scaling. Cost: reverses parts of a four-month-old design (1.1). Recorded in ADR 0005 |
| 2 | Shared widgets | (a) Re-theme existing widgets behind their current APIs; (b) replace them with new widgets | (a) for `AppCard`, `PrimaryButton`, `DashboardSectionHeader`, `EmptyStateGuide`; (b) for the header | (a) keeps the widget APIs, so 121 of the 139 `AppCard` call sites need no edit; the 18 top-level `color:` calls are remapped per screen. The header is replaced because its fixed height is the text-scale risk and `SliverAppBar` already solves collapse and scaling. ADR 0005 |
| 3 | Header | (a) Theme `GeometricWavyHeader` to M3 tokens and make its height flexible; (b) `SliverAppBar.medium/large` | (b) | (b) gives standard collapse-on-scroll and text-scale growth with no custom layout code. Cost: the brand wave disappears from hub pages |
| 4 | Colour migration | (a) Swap the global `ColorScheme` in Phase 1; (b) wrap each migrated screen in a local `Theme(data: newTheme)` and switch the global theme at the Phase 4 exit | (b) | (a) re-colours every screen at once while the 18 coloured `AppCard` calls and about 46 goal hex values stay unchanged, giving a mixed look until Phase 4. (b) keeps each screen internally consistent, provided shared widgets switch paint only inside a wrapper (6.1 Migration); the wrapper is deleted at the end. ADR 0005 |
| 5 | Scheme variant | `tonalSpot`, `fidelity`, `content` | Decided in Phase 0 against the brand hex | `tonalSpot` lowers chroma, so seeding #00B4D8 gives a muted primary and the brand teal may disappear. `fidelity`/`content` keep the seed closer. Phase 0 renders all three and measures contrast |
| 6 | Dynamic colour (wallpaper) | On by default; opt-in setting; not offered | Not offered | Weakens brand recognition and doubles the test matrix. Reconsider only on request |
| 7 | Adaptive shell | `flutter_adaptive_scaffold` package; in-house switch | In-house | The app needs only a bar/rail switch for 4 destinations; no new dependency (the package was reported discontinued; irrelevant once not used) |
| 8 | Font delivery | Bundle all; runtime fetch all; per-script mix | Per-script mix (Q3, ADR 0002, accepted 2026-11-08) | Bundling CJK would add 27.4 MB uncompressed (Noto Sans SC 17.8 MB, Noto Sans JP 9.6 MB, measured) on an APK-shrinking branch; fetching everything leaves first launch offline undefined. Latin, Indic and Arabic together are 4.0 MB uncompressed (6.2) |
| 9 | Streak widget | XML RemoteViews update; Glance rewrite | XML | Glance needs a Compose dependency and a Kotlin rewrite; the XML route reaches the same visual result |

---

## 6. Proposed design system (foundations)

All values are proposals. Token names are written as they would appear in a `ThemeExtension` or constants file.

### 6.0 Architecture (where the new pieces live and how they reach screens)

| Piece | File | How screens get it |
|---|---|---|
| New M3 theme builder | `lib/core/theme/app_theme.dart` (new `AppTheme.m3Light/m3Dark`) | Local `Theme(data: ...)` wrapper per migrated screen; global `MaterialApp.theme` at the Phase 4 exit |
| `RivoxColors` (goal and semantic colours) | `lib/core/theme/rivox_colors.dart` | `ThemeExtension`, read with `Theme.of(context).extension<RivoxColors>()`; present only in the new theme |
| Spacing, shape, motion tokens | `lib/core/theme/rivox_tokens.dart` | Constants imported by widgets |
| Harmonised colour constants | generated by `tool/harmonize_colors.dart` into `rivox_colors.dart` | Re-run when the seed or variant changes (Q1); needs `material_color_utilities` as a direct `dev_dependency` |
| Content max width | `lib/shared/widgets/content_width.dart` (`ContentWidth(max: ...)`) | Wraps each screen body; values from 6.4 |
| Bar/rail switch | `lib/features/shell/presentation/app_shell.dart` | `MediaQuery.sizeOf` (6.6) |
| State components | `lib/shared/widgets/async_state_view.dart`, `offline_banner.dart`, `confirm_destructive_dialog.dart`, `undo_snack_bar.dart` | Used by screen code (7.3) |

### 6.1 Colour

- **Scheme:** `ColorScheme.fromSeed(seedColor: <brand seed>, dynamicSchemeVariant: <variant>)` for both brightnesses, **with no ColorScheme role overrides** and no hard-coded `scaffoldBackgroundColor`. The variant (`tonalSpot`, `fidelity` or `content`) is chosen in Phase 0 by rendering all three against the brand hex (5A row 5).
- **Brand seed (decided, ADR 0003, accepted 2026-11-08):** teal #00B4D8, today's light-mode primary and the start of the primary gradient. The scheme variant is chosen at the start of Phase 1 by the test in ADR 0003 Decision 2: among the variants whose role pairs all meet AA, the one whose light `primary` is closest in hue and chroma to #00B4D8; `tonalSpot` if none passes.
- **Dynamic colour (Android 12+ wallpaper colours): not offered** (ADR 0003; 5A row 6).
- **Migration:** the new scheme is applied per migrated screen through a local `Theme(data: ...)` wrapper; the global theme switches at the Phase 4 exit (5A row 4).
  - Shared widgets (`AppCard`, `PrimaryButton`, `DashboardSectionHeader`, `EmptyStateGuide`) keep their current paint path unless the ambient theme carries the `RivoxColors` extension, which only the new theme has. So unmigrated screens look exactly as today. The legacy paint path is deleted at the Phase 4 exit.
  - Shell and global surfaces outside any screen wrapper (`NavigationBar`/rail in `AppShell`, the What's New sheet, the global generation banners in `app.dart:55-56`, `GenerationOverlay`) stay on the current theme until the Phase 4 global switch. Only their token-independent fixes (tooltips, 48dp targets, rail) ship earlier.
- **Roles in use:** primary / onPrimary / primaryContainer / onPrimaryContainer for main actions and selection; secondary* for filters and tonal buttons; tertiary* for accents such as streaks and XP; error*; surface, surfaceContainerLowest to Highest; onSurface / onSurfaceVariant; outline / outlineVariant; inverseSurface for snackbars.
- **Custom semantic colours** (`RivoxColors` `ThemeExtension`, each with `color`, `onColor`, `container`, `onContainer`, harmonised toward the seed once, at design time, by `tool/harmonize_colors.dart` using `Blend.harmonize` from `material_color_utilities` (transitive today, 0.13.0; added as a direct `dev_dependency` for the script), and stored as constants in `lib/core/theme/rivox_colors.dart`; no `dynamic_color` dependency):
  - `goalLearning` (from #5B4BDB), `goalExam` (from #E67E22), `goalCareer` (from #27AE60)
  - `success` (from #00B894), `warning` (from #FDCB6E)
- **Rules:**
  - No `Color(0x...)` or `Colors.*` in `features/`, except `Colors.transparent`. Enforced by `test/design_system_lint_test.dart` (section 11, Phase 1).
  - Text on any colour uses its paired `on*` role.
  - Gradients are allowed only in the splash screen and the share-card images.
- **Contrast target:** WCAG 2.2 AA (4.5:1 body text, 3:1 large text and UI components). M3 tonal role pairs are designed to meet AA; every generated pair is measured in the Phase 1 variant test (ADR 0003) and every custom colour pair at the Phase 1 exit (section 13 item 4).

### 6.2 Typography

- **Type scale:** the M3 roles only (display L/M/S, headline L/M/S, title L/M/S, body L/M/S, label L/M/S) via `TextTheme`. The off-theme helpers `sectionHeading`, `cardTitle`, `cardSubtitle` and `chipLabel` (`app_theme.dart:70-92`) map onto them:
  - `sectionHeading` → `titleLarge`
  - `cardTitle` → `titleMedium`
  - `cardSubtitle` → `bodyMedium` + `onSurfaceVariant`
  - `chipLabel` → `labelSmall`
- **Values** are Flutter 3.47.1's `Typography.englishLike2021` defaults (equal to M3 tokens v38; checked 2026-11-08, section 13 item 7). For example titleMedium 16/24/500/0.15, bodyMedium 14/20/400/0.25, labelSmall 11/16/500/0.5. No overrides apart from the font family.
- **Typeface (decided, ADR 0002):** **Roboto Flex** (OFL 1.1) for UI, in the new theme only; the current theme keeps Poppins until the Phase 4 switch. Roboto is the platform default; Roboto Flex is its variable sibling, not bundled by the platform. Google Sans Flex is not used.
- **Delivery per script (decided, ADR 0002, accepted 2026-11-08).** The existing locale fallbacks are google_fonts families fetched at runtime (`core/locale/locale_font_store.dart:14-18, 103-121`); turning off fetching globally would remove them for 6 of the 11 shipped locales. Sizes are measured uncompressed TTF from `github.com/google/fonts`:
  - **Bundled** (`assets/fonts/`, pubspec `fonts:`, `assets/fonts/OFL.txt`): Roboto Flex 1.79 MB; Noto Sans Tamil 0.34 MB, Noto Sans Telugu 0.89 MB, Noto Sans Devanagari 0.64 MB, Noto Naskh Arabic 0.31 MB. Total 3.97 MB.
  - **On-demand** through google_fonts: Noto Sans SC (17.8 MB) and Noto Sans JP (9.6 MB). Runtime fetching stays enabled for these two only.
  - **Offline first launch:** every bundled script renders in its designed font; zh and ja use the system CJK font until downloaded.
  - **APK budget:** at most +3.0 MB on the arm64 release APK (baseline 50,648,461 B, rebuilt at HEAD in Phase 0). If over budget, first subset Roboto Flex to the wght and opsz axes, then move Noto Sans Telugu to on-demand. Checked at each phase exit; method in the implementation plan.
- **Rules:** no `fontSize:` literals in features (25 exist today); support text scale up to 200% without clipping. The wavy header and the 44dp history accuracy ring are clipping risks (inferred from code).

### 6.3 Shape

M3 shape scale tokens:

| Token | Radius | Used for |
|---|---|---|
| `shapeNone` | 0 | Full-bleed media |
| `shapeXS` | 4 | Text field top corners (filled), snackbars, menus |
| `shapeS` | 8 | Chips |
| `shapeM` | 12 | Cards, list containers |
| `shapeL` | 16 | Navigation drawer (end corners only, `large.end`), FAB (M3 FAB 16), large media cards |
| `shapeXL` | 28 | Dialogs, bottom sheets (top corners), docked search view |
| `shapeFull` | stadium | Buttons, navigation indicator, segmented buttons, search bar, badges, progress pills |

Values checked against the Flutter 3.47.1 token data (section 13 item 7). The newer M3 tokens also define largeIncreased 20, extraLargeIncreased 32 and extraExtraLarge 48; Flutter 3.47.1 core defaults do not use them, so this design does not either.

This replaces the 16 distinct radii in use (S13). Buttons move from radius 16 to the M3 stadium default.

### 6.4 Spacing and grid

- **Base unit 4dp.** Tokens: `space1`=4, `space2`=8, `space3`=12, `space4`=16, `space5`=20, `space6`=24, `space8`=32, `space10`=40, `space12`=48.
- **Page margins by window class:** compact 16, medium and wider 24.
- **Gaps:** between cards in a list 8 (`space2`); between sections 24 (`space6`); inside a card 16 (`space4`).
- **Content max widths:** reading text 720dp; forms 560dp; the chat transcript 760dp; centred at "medium and wider" widths (6.6).
- **Rule:** `EdgeInsets` in features use tokens. Checked in review (a numeric-literal scan is too noisy for the lint test).

The current `pagePadding(density)` system (`app_theme.dart:105-115`) and `ContentDensity` can map onto these tokens. Density is never passed today, so it is always comfortable.

### 6.5 Elevation

- M3 tonal elevation only. Levels 0-5 map to `surfaceContainerLowest` up to `Highest` plus `surfaceTint`.
- Shadows are allowed only on FABs and on menus/dialogs when the scheme requires them.
- Remove: the `AppCard` shadow, `AppTheme.bottomNavShadow`, and the bottom-nav wrapper container.

### 6.6 Layout and breakpoints (M3 window size classes)

| Class | Width | Navigation | Layout pattern |
|---|---|---|---|
| Compact | < 600dp | `NavigationBar` (4 destinations) | Single pane |
| Medium and wider | >= 600dp | `NavigationRail` (labels shown) | Single pane, centred at the content max widths in 6.4 |

Mandatory scope (decided 2026-11-07 on the EGM review recommendation; recorded in `docs/adr/0004-adaptive-layout-scope.md`): compact layout, content max widths, and the rail. Multi-pane and list-detail layouts at 840dp and above are deferred until Q4 is answered with usage data (tablet and desktop share of installs). The product owner accepted this baseline as meeting the brief's "excellent desktop and mobile experiences" request (brief quoted in ADR 0005; decision in ADR 0004). It gives readable content widths and reachable navigation on wide screens; it does not add extra panes.

This replaces the 360/600/700 tiers in `core/layout/responsive_layout.dart`, which keeps the breakpoint constants (600, plus 840 reserved for later).

M3 now calls these "breakpoints" (formerly window size classes) and defines five: compact < 600, medium 600-839, expanded 840-1199, large 1200-1599, extra-large >= 1600dp (checked 2026-11-08, section 13 item 7). This design uses only the 600dp split; the higher breakpoints matter only if Q4 reopens multi-pane layouts.

**Implementation (in-house, no new dependency):** `AppShell` reads `MediaQuery.sizeOf(context).width`. Below 600dp it shows `MainBottomNav` (`NavigationBar`); at 600dp and above it places a `NavigationRail` with the same 4 destinations in a `Row` beside the `StatefulNavigationShell`. Both call the same `goBranch` handler, so `StatefulShellRoute.indexedStack` is unchanged.

### 6.7 Iconography

- Keep Material Icons (`MaterialIcons-Regular.otf`, the only icon font that ships today per REA), rounded variants. A Material Symbols swap is not planned (5A); reconsider on request.
- Sizes: 24 in nav and app bars; 20 inside buttons and chips; 18 dense.
- The `RivoxIcons` mapping (`core/theme/rivox_icons.dart`) stays as the single source of icons.
- The brand mark appears only in the splash, the About section and the chat avatar.

### 6.8 Motion

- M3 easing and duration tokens from Flutter's `Durations` and `Easing` (checked against 3.47.1, section 13 item 7):
  - Standard easing for small UI changes: `Easing.standard`, `standardDecelerate`, `standardAccelerate`.
  - Emphasized easing for screen-level transitions: `Curves.easeInOutCubicEmphasized`, `Easing.emphasizedDecelerate`, `emphasizedAccelerate`.
  - Short: 50-200 ms (`short1`-`short4` = 50/100/150/200)
  - Medium: 250-400 ms (`medium1`-`medium4`)
  - Long: 450-600 ms (`long1`-`long4`)
  - Extra long: 700-1000 ms (`extralong1`-`extralong4`), not used by this design.
  - This replaces 180/280/420 (`app_theme.dart:101-103`) with `short4` 200, `medium2` 300 and `long1` 450.
- Page transitions: `PredictiveBackPageTransitionsBuilder` on Android in its own step (section 11); keep Cupertino on iOS.
- Shared-axis or fade-through between tabs is optional. Container transform (card to detail) is optional and only for path cards and quiz results.
- Respect `MediaQuery.disableAnimations`: replace motion with fades or none.

### 6.9 Accessibility standards (all mandatory)

- 48x48dp minimum touch targets.
- Every `IconButton` has a `tooltip`. Images have `semanticLabel` or are excluded.
- Tappable cards expose button semantics and a label.
- Text scale to 200% with no clipping. No information conveyed by colour alone; quiz correctness also uses icons and text.
- Focus order follows reading order. Keyboard and D-pad traversal work on all interactive elements, which matters for ChromeOS and tablets with keyboards.
- Live regions for generation progress (the generation overlay already announces its rotating messages as a live region, `shared/widgets/generation_overlay.dart:248`) and for quiz timers. Throttle timer announcements to avoid noise.
- RTL: use directional padding (`EdgeInsetsDirectional`) and mirrored icons for Arabic.
- Contrast AA as in 6.1.

### 6.10 Themes

Light and dark from the same seed, plus system. The existing Theme `SegmentedButton` in Settings stays.

---

## 7. Component specifications

### 7.1 Buttons and emphasis

| Emphasis | Component | Rule |
|---|---|---|
| Highest | `FloatingActionButton` / `.extended` | At most one per screen, only for a persistent primary creation action (for example New quiz on Learn, Add provider) |
| High | `FilledButton` | One per view for the main action |
| Medium | `FilledButton.tonal` | Secondary actions |
| Medium-low | `OutlinedButton` | Alternatives that need a boundary |
| Low | `TextButton` | Dialog actions, inline links |
| Icon | `IconButton` (standard, filled, tonal, outlined) | Always with a tooltip |

- `PrimaryButton` becomes a thin wrapper over `FilledButton` with a loading state; it keeps its `Semantics`.
- Full-width buttons only on compact forms, capped at the form max width.
- Disabled buttons must actually be disabled (`onPressed: null`). Mock create currently passes `() {}` when no units exist (`exam/presentation/mock_create_screen.dart:322-324`).

### 7.2 Component mapping (current to M3)

| Current | Proposed M3 component |
|---|---|
| `GeometricWavyHeader` + `DashboardPageScaffold` | `SliverAppBar.large` (tabs, hubs) or `.medium` (detail); pull-to-refresh kept |
| `AppCard` | `Card.filled` (default), `Card.outlined` (selectable or secondary), `Card` elevated (rare, for floating emphasis) |
| Card-per-row lists (settings, sources, saved articles, history) | `ListTile` in a grouped container (`Card.filled` with dividers) or plain lists |
| `ExpansionTile` settings sections | Settings landing as a list of categories (Android Settings pattern). Categories are sections of the existing `/settings`, `/settings/study`, `/settings/account` and `/settings/ai` hub pages; no new routes (8.19). Expansion only for FAQ |
| Custom `_GoalModeCard` (`AnimatedContainer` + InkWell) | Selectable `Card.outlined` with radio semantics, or `SegmentedButton` when labels are short |
| `ChoiceChip`/`FilterChip` rows for count, difficulty, duration | `SegmentedButton` for 2-5 exclusive options; `FilterChip` for multi-select; chips wrap and do not scroll horizontally |
| `ListWheelScrollView` timer picker (create quiz) | `DropdownMenu` or `SegmentedButton` of preset seconds |
| Raw `AlertDialog` (32 `showDialog` sites across lib) | Themed `AlertDialog` (shapeXL, headline small title); full-screen dialog for the provider editor on compact |
| Manually drawn drag handles | `showModalBottomSheet(showDragHandle: true)` |
| `GenerationOverlay` (blur overlay) | Keep the behaviour (cancel, continue in background); restyle as a modal bottom sheet or dialog with an M3 progress indicator; no blur |
| Global generation banners | M3 banner style (top) or snackbar with action |
| Native ad slots | Per `docs/ENGINEERING_CONTRACTS.md` (Ad UX): slots collapse to nothing when no creative is loaded, reserve no height, and have no solid slab (enforced by `test/ad_ux_contract_test.dart`, `quiz_bottom_banner_ad_test.dart`). When loaded: "Ad" label, aligned to list margins, never between a primary action and its context, at most one per scroll region |
| Flashcard tap-to-reveal `GestureDetector` | Card with button semantics and a visible "Show answer" `FilledButton.tonal` |
| Quiz option tiles (`Material`+`InkWell`, 4 cycling accent colours) | Option `Card.outlined` rows with radio semantics; selected state = `secondaryContainer`; correct/incorrect = success/error containers plus icons |
| Custom mock trend `CustomPaint` (no axes, no semantics) | Chart with axes, labels and a text summary for screen readers |
| History swipe-only delete | Swipe kept plus overflow menu "Delete", with undo snackbar |

### 7.3 Shared state components (mandatory; built on existing pieces)

- `AsyncStateView<T>` (new, `shared/widgets/async_state_view.dart`): loading (`CircularProgressIndicator`; no skeleton component, since none exists), error (icon, friendly message, Retry, optional details), empty, data. Its empty slot is the existing `EmptyStateGuide` (`shared/widgets/guidance/empty_state_guide.dart`), restyled to theme roles with a tooltip on its close button. The private empty states in `chat_screen.dart:1098`, `daily_content_detail_screen.dart:662` and `history_screen.dart:834` fold into it.
- `OfflineBanner` (new): reads the existing offline state (`core/network/network_service.dart`; `AiProviderCheckStatus.offline` as rendered at `shared/widgets/ai_status_badge.dart:119-122`). A screen opts in with `requiresNetwork: true`; screens that work offline never show it.
- `ConfirmDestructiveDialog` (new), modelled on the existing `confirmAndLaunchExternalUrl` (`shared/widgets/guidance/external_link_confirm_dialog.dart:7`).
- `UndoSnackBar` (new) wraps the existing undo pattern (`SnackBarAction(label: 'Undo')` in `core/services/agentic/proposed_action_runner.dart:68` and `chat_screen.dart:750/821/894`), with the label moved to l10n.
- Section header: restyle the in-use `DashboardSectionHeader` (`shared/widgets/dashboard/dashboard_section_header.dart`, 16 call sites) to `titleMedium` with an optional "See all" `TextButton`; delete the unused `SectionHeader`.

### 7.3A Component theme values (S15)

| Theme | Values |
|---|---|
| `dialogTheme` | shape `shapeXL`; title `headlineSmall`; background `surfaceContainerHigh` |
| `bottomSheetTheme` | `showDragHandle: true`; top corners `shapeXL`; background `surfaceContainerLow` |
| `floatingActionButtonTheme` | shape `shapeL`; colours `primaryContainer` / `onPrimaryContainer` |
| `textButtonTheme`, `iconButtonTheme` | minimum size 48x48 |
| `segmentedButtonTheme` | shape `shapeFull`; selected `secondaryContainer` |
| `switchTheme` | M3 defaults from the scheme (no overrides) |
| `tabBarTheme` | indicator `primary`; label `titleSmall` |
| `dividerTheme` | colour `outlineVariant`; thickness 1 |
| `snackBarTheme` | floating; shape `shapeXS`; `inverseSurface` |

### 7.4 Optional M3 Expressive touches (O)

**Checked 2026-11-08 (section 13 item 6): Flutter 3.47.1 core ships no M3 Expressive components** (tracking issue flutter/flutter#168813). Expressive work lives in the first-party package `material_ui` (1.10.0, requires flutter >=3.47.0):
- Released there: Expressive `IconButton` via `StyleVariant`; `RoundedPolygon`, `MaterialShapes`, `MaterialShapeBorder` (shape morphing).
- Merged but unreleased: spring motion tokens, Expressive `ElevatedButton`.
- Token data only, no widgets: button group, split button, FAB menu, toolbars, loading indicator, emphasized type styles.

Consequences for this design:
- **Optional without a new dependency:** none.
- **Optional if `material_ui` is adopted** (new dependency; needs its own ADR): shape morphing for the AI generation indicator through `MaterialShapeBorder`.
- **Deferred until they ship in a release:** button group for quiz Previous / Next, spring selection motion on navigation and segmented buttons, emphasized headline for the Results score and daily greeting, wavy loading indicator.
- The `pubspec.yaml` floor (`flutter >=3.44.0`) stays, because no core widget qualifies.

---

## 8. Screen-by-screen redesign specification

Format per screen, in this order: **Purpose** / **Issues** (verified unless marked inferred or risk) / **Proposed** (layout and M3 components; variants as sub-bullets) / **States** / **Responsive** / **Must preserve**. Purpose is always present. Any other absent field means no change from the system-level rules in sections 6-7. Any behaviour change in a Proposed line carries its 10.3 register ID; everything else is presentation only. "Must preserve" lists are reviewer hints under the structural rule in 10.1, not an exhaustive contract.

Full specs are kept here only for the pilot and Phase 2 screens. For Phase 3 and Phase 4 screens this section keeps Purpose, Issues and Must preserve; their provisional layout specs live in `docs/designs/rivox_m3_provisional_screen_specs.md` and are re-confirmed at the start of their phase against the decided system (seed variant, fonts). Decided 2026-11-07 on the EGM review recommendation (finding N4).

Responsive rule for every screen: compact layout; content centred at the max widths in 6.4; rail at 600dp and above (6.6). A screen-specific "Responsive" line appears only where it adds to this rule.

### 8.1 Splash (`/splash`)
- **Purpose:** bootstrap services and route to Welcome or Ask.
- **Issues:** errors and timeouts are swallowed silently (10s timeout, `splash_screen.dart:35`). Hard-coded white text. Hard-coded English prompt.
- **Proposed:**
  - Restyle the existing in-app splash only: brand mark on the `surface` colour, product name, `LinearProgressIndicator`, colours from the scheme instead of hard-coded white, the prompt string moved to l10n. A native Android 12+ splash is not part of this redesign (it would add a dependency and change startup timing).
  - Optional, decision Q8: show an error state with Retry when the profile read fails. Today bootstrap continues after any failure (register F14).
- **Must preserve:** the `_bootstrapCore` sequence, the 400ms minimum display, the routing rules, `flushPendingNotificationRoute`.

### 8.2 Welcome / onboarding (`/welcome`)
- **Purpose:** 5 steps: account, name and language, goal, habits, legal consent.
- **Issues:**
  - The back button has no tooltip.
  - Validation is shown inconsistently: a snackbar on the name step, inline elsewhere.
  - No catch around `_persistOnboarding`, so a failure strands the user (`:214-226`; register item F4).
  - The date format is not localised (d/m/y, `:476`).
  - The goal card is a custom `AnimatedContainer` with no radio semantics and off-theme goal colours (`:47-51`, `:1235-1330`).
  - 1330 lines in one file: extraction gate applies (section 11).
- **Proposed:** Phase 4, provisional; see `rivox_m3_provisional_screen_specs.md` 8.2. The F4 fix ships earlier in Track A.
- **Must preserve:**
  - Auth flows: Google, email sign-in and registration, reset, sign-out, skip, session restore polling.
  - `LanguageChangeCoordinator`, `LearnerGoalGuard`, `PromptFirewall`.
  - The whole `_persistOnboarding` sequence and the provider invalidations.
  - `markOnboardingDemoQuizCompleted`.

### 8.3 Home "Today" (`/dashboard`)
- **Purpose:** the daily hub: next session, banner, streak/level, goal card, quiz of the day, daily pack, progress, shortcuts.
- **Issues:**
  - The wavy header (S4).
  - Colours hard-coded (`#E67E22` at `:915-1004`, `Colors.orange` at `:792-798`).
  - Errors hidden as empty boxes (`:148`, `:606`).
  - A 120px blank box while the next session loads (`:141-149`).
  - Side effects run in `build` (`:64-65`, `:542`): `GenerationLimitReminder.schedule` runs once per process (static flag, `shared/widgets/generation_limit_reminder.dart:15-19`); `syncStreakReminder` runs on every build and is de-duplicated by a day/streak/activity key, so it re-syncs mid-session when today's activity or the streak changes (`core/providers/home_refresh.dart:46-58`); the quiz-of-day card adds a post-frame callback on every build.
  - The non-minimal branches (for example `:153-179`, `:438-479`, `:611-731`) are dead under current flags (Q5).
- **Proposed** (top to bottom):
  1. Large top app bar: greeting as the headline, goal as supporting text. Actions: AI status badge (`IconButton` with tooltip).
  2. **Hero: Next session** (`Card.filled` on `primaryContainer`): title, reason, one `FilledButton` (Open / Review now / Continue path). This is the single primary action of the screen.
  3. Banner slot (rate limit / add provider / chat intro) as an M3 banner card with up to 2 text actions.
  4. Streak and level row: compact `Card.outlined` with streak, freezes, level progress (`LinearProgressIndicator`); tap opens the progress sheet.
  5. Goal card (exam countdown or career readiness) using the goal custom colour container; 2 tonal buttons (Study plan / Mock, or Voice interview / Matrix).
  6. "Today" section header, then quiz of the day and daily pack as two list-style cards with state chips (Ready / Generating / Done with accuracy).
  7. Ask shortcuts as `ActionChip`s (assist chips) under a section header.
  8. Native ad, aligned to margins.
- **States:** per-card progress indicator while loading (no blank box); per-card error rows with Retry instead of a hidden card; empty goal state ("Set a goal to personalise Today", button to Settings > Goals); offline banner.
- **Responsive:** single column centred at 720dp (multi-column grids deferred with Q4).
- **Must preserve:**
  - Provider reads: `profileProvider`, `dashboardStatsProvider`, `personalizationProvider`, `learnerProfileProvider`, `nextDecisionProvider`, `sessionDirectorProvider`, `aiProvidersProvider`, `activeRateLimitProvider`, `guidanceControllerProvider`, `todaysDailyQuizOfferProvider`, `dailyQuizGeneratingProvider`, `generationJobServiceProvider`, `learningDataEpochProvider`.
  - Pull-to-refresh actions (`:112-127`).
  - The quiz-of-day offer states (completed, pending, none, generating) and the once-per-day `trySchedule`.
  - Daily pack scheduling, banner priority order and routes.
  - The side effects stay where they are. The redesign does not move them. Moving them out of `build` is register F18 (happy path, needs approval), with a widget-test characterization of the current triggers first.

### 8.3A Progress sheet (from Home)
- **Purpose:** streak/XP detail, weekly chart, stats grid, achievements.
- **Proposed:** modal bottom sheet with `showDragHandle`; inherits 8.3 tokens; charts get a text summary for screen readers; the "See all history" heading appears only with a rendered list (today it shows over an empty list, `home_progress_sheet.dart:138-155`).
- **Must preserve:** `showInsightsExpandSheet`, `/history-full?segment=quizzes`, achievement listener.

### 8.3B Insights sheet
- **Purpose:** activity charts and AI token usage.
- **Proposed:** modal bottom sheet; one heading per chart (today each chart repeats its title, `insights_expand_sheet.dart:127-155`); friendly error text instead of raw `'$e'`; charts with axes and text summaries.
- **Must preserve:** the refresh invalidations (`:36-49`).

### 8.4 Ask / tutor chat (`/ask`)
- **Purpose:** RAG tutor thread with proposed actions, auto-applied edits with undo, inline quizzes, attachments, voice and TTS.
- **Issues:**
  - Title "Chat" does not match the tab label "Ask".
  - No clear or new-thread action.
  - Bubble action targets below 48dp.
  - Bubble width 78% of the screen.
  - Three near-duplicate edit cards.
  - `_load` has no error handling.
  - Mic disabled with no explanation when there is no Whisper key.
  - Raw mic error text.
  - The Stop button discards the reply but does not abort the request (F7).
  - 1957 lines: extraction gate applies (section 11).
- **Proposed:**
  - Small/centre-aligned top app bar "Ask". A "New conversation" overflow action only if Q9 approves it (register F24).
  - Quota as an M3 assist chip under the app bar when on Built-in AI.
  - Transcript capped at 760dp, centred. Assistant messages render full-width without a bubble, with markdown rendering; user messages in `secondaryContainer` bubbles aligned to the end.
  - Message actions on an action row of 48dp icon buttons: copy, listen, more. Edit and resend sit in a long-press menu plus the more menu.
  - One unified "Change applied" card component for path, syllabus and skill edits (`Card.outlined`, icon, summary, Undo `TextButton`).
  - Composer: a search-bar-like container (`shapeXL`, `surfaceContainerHigh`) with a leading "+" that opens a tools bottom sheet (Quiz me, Live conversation, Camera, File, Gallery, Scan) and a trailing mic / send / stop.
- **States:**
  - Loading (progress indicator).
  - Load error with Retry.
  - Empty: avatar, tagline, starter chips.
  - Typing indicator.
  - Generation status.
  - Quota exceeded (existing dialog, restyled).
  - Mic unavailable shows an explanatory tooltip (presentation only).
  - Mic permission denied gives a friendly message instead of raw error text (presentation only). A sheet linking to AI settings and an "Open settings" action are new flows (register F21).
  - Offline banner.
- **Responsive:** transcript centred at 760dp; bubble width is a fraction of the transcript width, not the screen.
- **Must preserve:**
  - `_send` (including the literal "start a voice interview" route), `_requestReply`, attachment composition (8000-char clip).
  - Memory refresh heuristic, auto-apply of edits with snapshots and 6s undo, provider invalidations.
  - Quota dialog flow and retry; `ProposedActionRunner`; inline quiz persistence and follow-up chips.
  - Edit/resend semantics (`deleteAfter`); TTS; Whisper STT; photo reading and OCR fallback; document ingestion.
  - Continue-in-background on leave.

### 8.5 Learn (`/learn`)
- **Purpose:** learning-path hub: library, flashcards, pack import, active path or path generation, next decision, quick practice, paths lists.
- **Issues:**
  - The paths `FutureBuilder`s ignore loading/error, so the empty state flashes (`:625-628`).
  - Duplicate empty states.
  - Mixed button styles.
  - Hard-coded English strings.
  - Query params handled only in `initState`, so `?generatePath=1` likely fails on an already-built tab (inferred).
  - `validateReady` failure pushes to providers with no message.
- **Proposed:** Phase 3, provisional; see `rivox_m3_provisional_screen_specs.md` 8.5.
- **Must preserve:**
  - `_generatePath` guard order (`learn_screen.dart:304-394`), quota preflight, sizing clamp.
  - `_generatePathFromContent` with forced grounded consent; `.rivox` import with PIN and replace confirm.
  - `_runDecision` action switch; starter offer; background generation strip and "Open when ready"; `PopScope` continue-in-background.

### 8.6 Path detail (`/paths/:id`)
- **Purpose:** work through a path's modules (list and map views).
- **Issues:**
  - The expand control is a separate icon button with no tooltip.
  - Share-pack has no catch.
  - Transcript fetch outside `try`.
  - No error state for the futures.
  - Hard-coded English strings.
- **Proposed:** Phase 3, provisional; see `rivox_m3_provisional_screen_specs.md` 8.6.
- **Must preserve:**
  - `StudySessionTracker` begin/end; `_practiceModule` (20q module quiz with `ensureConnected`); `_quizFromVideo`.
  - `_reportModule` keyword routing; summarize cache; share pack (PIN) and share image; completion card actions; job listener auto-push.

### 8.7 Daily content (`/daily-content`)
- **Purpose:** today's article plus video pack.
- **Issues:** four controls in one `Row` risk overflow on narrow screens (inferred from code, `:477-517`); a load exception shows the empty state with no error; a hard-coded error string.
- **Proposed:** Phase 3, provisional; see `rivox_m3_provisional_screen_specs.md` 8.7.
- **Must preserve:** `findTodaysPack`, auto-generate, `_generatePack` guards, snapshot mode, `markOpenedToday`, YouTube acceptance rule, AI chapters, bookmark store, report flows.

### 8.8 Resource reader (`/resource`)
- **Purpose:** in-app reader for allow-listed official docs.
- **Issues:** no progress bar, no back/forward/refresh, and the load-failed overlay reuses the "blocked" text with no Retry.
- **Proposed:** Phase 3, provisional; see `rivox_m3_provisional_screen_specs.md` 8.8.
- **Must preserve:** the allow-list and host restriction logic, user-library external handoff, custom UA, `StudySessionTracker`, report flow.

### 8.9 Saved articles (`/saved-articles`)
- **Purpose:** list of bookmarked articles. Pilot screen.
- **Proposed:** medium app bar; plain list items (title, topic, trailing remove icon with tooltip); remove gives an Undo snackbar (register F13); empty state with a short explanation; content max width 720.
- **Must preserve:** bookmark store operations and the `/resource` routing.

### 8.10 Flashcard review (`/flashcards`)
- **Purpose:** spaced-repetition review of due cards.
- **Issues:**
  - `_load` has no catch.
  - The reveal card has no semantics.
  - No completion summary.
  - The same empty state serves "none due" and "finished".
- **Proposed:** Phase 3, provisional; see `rivox_m3_provisional_screen_specs.md` 8.10. The `_load` fix ships earlier in Track A (F3). The completion summary is new behaviour (register F26).
- **Must preserve:** `getDueCards(goalMode)`, `recordReview` quality values 0/3/4/5.

### 8.11 Video search (`/video`)
- **Purpose:** find and play a video for a topic.
- **Issues:** `_load` has no catch (F3); hard-coded English strings.
- **Proposed:** Phase 3, provisional; see `rivox_m3_provisional_screen_specs.md` 8.11.
- **Must preserve:** search, reject store, external search fallback.

### 8.12 Create quiz (`/quiz/create`)
- **Purpose:** configure and generate a quick quiz.
- **Issues:**
  - The wheel picker's controller is created in `build`, with a clamp assumption.
  - Retry visibility depends on an English substring check (`:703-739`).
  - A long single column of cards.
- **Proposed** (form, max width 560):
  1. Topic `TextField` (required, inline error).
  2. "Questions" `SegmentedButton`.
  3. "Difficulty" `SegmentedButton`.
  4. "Question types" `FilterChip`s (at least one; "Mixed" selects all).
  5. "Timer" switch list tile plus a `DropdownMenu` of seconds.
  6. "Options" group: 3 switch list tiles.
  7. Language `DropdownMenu`.
  8. Preview card.
  9. Bottom-anchored Generate `FilledButton`; "Try demo" as a text button when there is no provider.
- **States:** inline field errors; error card driven by the error type instead of a string match, with Retry (register F23); generation progress through the shared generation component; offline dialog.
- **Responsive:** form at max width 560, centred.
- **Must preserve:**
  - Query param parsing.
  - The full `_generate` sequence: guards, firewall, connectivity, quota, guardrail with off-goal block and borderline confirm, sizing clamp, telemetry, 3-minute timeout, `pushReplacement`, analytics.
  - Typed error handling; `PopScope` continue-in-background.

### 8.13 Quiz play (`/quiz/play/:id`)
- **Purpose:** answer a quiz in standard, timed mock, per-question timer or voice interview mode.
- **Issues:**
  - **No exit confirmation (no `PopScope`), so back loses answers** (verified: 0 occurrences in `quiz_play_screen.dart`).
  - Submit has no confirmation with unanswered questions.
  - `_load` has no catch.
  - `jsonDecode` in `build`.
  - Hard-coded scaffold colours and 4 cycling option colours.
  - Hard-coded English semantics strings.
  - Hard-coded en-US TTS locale.
- **Proposed:**
  - Small app bar: close icon (tooltip "Exit quiz") that opens an exit confirm (register F2); title "Question n of N". Actions: flag (mock), mute (voice), report (overflow).
  - Determinate progress indicator.
  - Timer as a pill (exam countdown) or circular indicator (per question), using `error` colours under 5s, plus an accessible live label at intervals.
  - Question card: stimulus, type label (assist chip), stem in `titleLarge`.
  - Options as outlined selectable rows with radio semantics, leading letter badge, selected = `secondaryContainer`.
  - Fill-blank shows a labelled text field ("Your answer") and the blank in the stem gets a semantic label.
  - Bottom bar: Previous (outlined) and Next/Finish (filled), 48dp+, plus the flagged-question chips row (mock).
  - A user-tapped Submit opens a confirm dialog showing the unanswered count (register F19). Automatic submits (exam time-up, `quiz_play_screen.dart:253`, `:353`) never show it.
  - Voice mode: an immersive dark variant derived from the dark scheme (not separate hex constants).
- **States:** loading, error with Retry, not found, submitting (blocking progress on the action).
- **Responsive:** content max width 720, centred.
- **Must preserve:**
  - All modes and timers (auto-advance, auto-submit on exam time-up), break nudge, voice-mode answer requirement.
  - The full `_submit` grading and persistence sequence (`:367-636`): rubric scoring, stats, topics, graph edges, goal evidence, study minutes, telemetry, path advance at 0.6, demo completion, invalidations, results route.
  - The free voice session entitlement marking. Bottom banner ad eligibility.

### 8.14 Results (`/quiz/results/:id`)
- **Issues:**
  - Up to six stacked full-width buttons with two competing primaries.
  - "Go home" placed before the contextual action.
  - Reference URLs not tappable.
  - The trend chart has no axes or semantics.
  - `_load` and flashcard review have no catch.
  - Hard-coded strings.
- **Proposed:**
  - Medium app bar "Results", close icon to Home.
  - Score hero: accuracy in `displayMedium`, pass/fail chip (mock) using success/error containers, XP chip, best score.
  - Stats row (4 compact stat items).
  - Trend chart with axes and a text summary (mock only).
  - "Review answers" list, expandable. Making reference URLs tappable (with an external-link confirm) is new navigation (register F20).
  - Action area:
    - One `FilledButton` for the contextual next step: Next module / Retry module / Retake / New quiz.
    - `FilledButton.tonal` "Review mistakes as flashcards".
    - Share as an icon button in the app bar (menu: text, image).
    - "Go home" as a text button.
- **Must preserve:** all load steps (best score, level snapshot, achievements), retake routing per kind, flashcards from wrong answers, share text and image, voice interview feedback.

### 8.15 History (`/history-full`)
- **Purpose:** quiz and notification history.
- **Issues:**
  - Swipe-only delete with no confirm or undo.
  - The meta row risks overflow (inferred from code, `:810-831`).
  - `_load` has no error handling.
  - Hard-coded colours and a hard-coded font size.
- **Proposed:** Phase 3, provisional; see `rivox_m3_provisional_screen_specs.md` 8.15. The delete undo (F13) and `_load` fix (F3) ship earlier in Track A.
- **Must preserve:** pagination (20, prefetch at 240px), filters, archived-goal grouping, notification mark-read and snapshot routing, Clear all for each segment.

### 8.16 My library (`/library`)
- **Purpose:** manage the learner's own sources (notes, books, websites, scans) for grounded AI.
- **Issues:**
  - The consent checkbox state is not read back, so the learner re-ticks it on every visit (`:32,367-385`; intent unknown, Q10).
  - Delete has no confirm and menu actions have no catch.
  - One shared busy flag spins every button.
  - Flashcard generation returns silently with no provider.
  - Raw errors.
- **Proposed:** Phase 3, provisional; see `rivox_m3_provisional_screen_specs.md` 8.16.
- **Must preserve:** consent gate semantics, resume consent dialog, file/website/scan ingestion with indexing and cleanup on failure, `LibraryException` mapping, flashcard generation.

### 8.17 Camera scan (`/library/scan`)
- **Purpose:** capture pages, OCR them, review the text.
- **Issues:**
  - The remove-page button is 28x28 with no tooltip.
  - Permission denied has no Open settings action.
  - No camera lifecycle handling.
  - No back button while initialising.
- **Proposed:** Phase 3, provisional; see `rivox_m3_provisional_screen_specs.md` 8.17. The 48dp remove button and its tooltip ship earlier in Track A (S7, S8).
- **Must preserve:** permission flow, back camera selection, OCR pipeline with the cloud fallback consent check, photo mode return format (`image:` + path).

### 8.18 You (`/you`)
- **Purpose:** profile hub tab linking to study, account, AI, history, support and all settings. Pilot screen.
- **Issues:** no identity header; cards per row; a hard-coded accent.
- **Proposed:**
  - Large top app bar with the user's name and avatar (initials if no photo); tap opens the rename dialog.
  - Grouped list: Study (goals, habits), Account, AI and providers, History, Support, All settings.
  - Each row is a list item with a leading icon in a tonal circle and a trailing chevron.
- **Must preserve:** the same 6 destinations.

### 8.19 Settings (`/settings`, `/settings/study|account|ai`)
- **Purpose:** goals, study habits, AI and library, app, data and privacy, support, about.
- **Issues:**
  - 1460 lines with five private widgets: extraction gate applies.
  - Collapsed `ExpansionTile`s hide content.
  - The back button has no tooltip and hard-coded white.
  - Sliders write to the DB on every tick (`:807`, `:830-838`).
  - Switch goal has no try/finally, so the saving state can stick.
  - Reset has no catch.
  - Import has no confirm.
  - Double-inset ad.
- **Proposed:** Phase 4, provisional; see `rivox_m3_provisional_screen_specs.md` 8.19. Decided: no new route paths (the four hub routes stay), so 10.1's route freeze holds. F5 and F13 ship earlier in Track A.
- **Must preserve:**
  - Goal switch/add/save with `LearnerGoalGuard`, `PromptFirewall`, bootstrap per mode, reminder and daily-content reschedule, shell refocus.
  - Daily minutes and quiz frequency (persistence semantics: saving on drag end must still invalidate the same providers).
  - Help-improve switch with Firebase gating.
  - Theme, language (`LanguageChangeCoordinator`), tour replay, What's New.
  - Export/import JSON contents, the two reset levels and their exact clearing steps, legal and licence links.

### 8.20 AI providers (`/settings/providers`)
- **Purpose:** manage AI providers and keys.
- **Issues:** delete has no confirm (`:229-233`); the key visibility toggle has no tooltip; success colour is hard-coded green.
- **Proposed:** Phase 4, provisional; see `rivox_m3_provisional_screen_specs.md` 8.20. Delete confirm (F13) ships earlier in Track A; `http://` handling per F12.
- **Must preserve:** type-dependent field resets, http insecure confirm, scheme rejection, test before save, set default with `llmManager.setMode(cloud)` and invalidations, circuit breaker reset, first-provider `GoalAgent.seedOnFirstProvider`.

### 8.21 Cloud backup (`/settings/backup`, flag off)
- **Purpose:** encrypted cloud backup and restore (unreachable while `kCloudBackupEnabled` is false).
- **Proposed:** restyle only when the flag is enabled. Move strings to l10n. Use `showDragHandle` in the passphrase sheet. Add tooltips to visibility toggles. Add an error state for the state future.
- **Must preserve:** Google sign-in, encrypted backup create/restore with typed errors, passphrase rules (min 8, confirm, acknowledgement).

### 8.22 Study plan (`/exam/plan`)
- **Purpose:** weekly exam study plan.
- **Issues:** chevrons have no tooltips; English month/day names; US date format; hard-coded orange.
- **Proposed:** Phase 4, provisional; see `rivox_m3_provisional_screen_specs.md` 8.22. Chevron tooltips ship earlier in Track A (S7).
- **Must preserve:** week provider family, item routing rules (mock vs unit quiz; review with no unit is a no-op).

### 8.23 Mock exam setup (`/exam/mock/create`)
- **Purpose:** configure and generate a timed mock exam.
- **Issues:** a fake-enabled button when there are no units; hard-coded orange.
- **Proposed:** Phase 4, provisional; see `rivox_m3_provisional_screen_specs.md` 8.23. The disabled-button fix (F9) ships earlier in Track A.
- **Must preserve:** syllabus/unit loading, `nextMockAttemptNumber`, `runQuizGeneration(QuizKind.mock, ...)`, telemetry, routing.

### 8.24 Skill matrix (`/career/matrix`)
- **Purpose:** track career skills and gaps.
- **Issues:** delete has no confirm; an empty title is silently discarded; hard-coded green; English categories.
- **Proposed:** Phase 4, provisional; see `rivox_m3_provisional_screen_specs.md` 8.24. Delete undo (F13) ships earlier in Track A.
- **Must preserve:** upsert/delete, invalidations, telemetry, practice routing.

### 8.25 Voice interview hub (`/career/voice-interview`)
- **Purpose:** choose persona, theme and tone, then start a voice interview.
- **Issues:**
  - A forced custom dark theme with hex constants.
  - 21 `Colors.*` uses.
  - "Cancel" does not cancel generation (register F1).
  - No error state for bootstrap.
- **Proposed:** Phase 4, provisional; see `rivox_m3_provisional_screen_specs.md` 8.25.
- **Must preserve:** Whisper key requirement and key dialog (set/clear), entitlement check, provider and connectivity checks, grounding from JD/resume, generation parameters (6 questions, interview, voice only), telemetry, routing with persona and tone.

### 8.26 Interview drill setup (`/career/drill/create`)
- **Purpose:** configure and generate an interview drill.
- **Issues:** difficulty chips show raw lowercase ids; "Cancel" does not cancel generation (F1).
- **Proposed:** Phase 4, provisional; see `rivox_m3_provisional_screen_specs.md` 8.26.
- **Must preserve:** validation, grounding, `runQuizGeneration`, telemetry, routing.

### 8.27 Spoken practice (`/career/spoken-practice`, orphan)
- **Purpose:** a 4-turn spoken coaching call plus a written test (no entry point today).
- **Proposed:** decide first whether it ships (Q6; the route is frozen pending that decision). If it stays: restyle the existing Speak / Written tabs; make the speak tab content scroll (fixes the `Spacer` overflow risk, inferred); move strings to l10n. Score feedback for the written test is a new feature, out of scope for the redesign; tracked only as register F15 / BACKLOG B78.
- **Must preserve (if kept):** resume gate, 4-turn coaching loop with TTS speed control, practice note saving, screen-secure written test with real job cancel.

### 8.28 Help center (`/help`)
- **Purpose:** help entry points and AI provider guides. Pilot screen.
- **Proposed:** medium app bar; list items for Paths, Goals and Support; a provider guides section with three list items opening the guide sheet.
- **Must preserve:** guide sheet actions (Get key with external confirm, demo quiz).

### 8.29 Legal (`/legal/:docId`)
- **Purpose:** show the privacy policy and terms from bundled markdown. Pilot screen.
- **Issues:** links not tappable; no mounted check (F3); "Document not found" hard-coded.
- **Proposed:** medium app bar; markdown at reading max width 720; an error state. Tappable links with an external-link confirm are new navigation (register F20).
- **Must preserve:** manifest-driven asset loading.

### 8.30 Support (`/support`)
- **Purpose:** support, rate, share, report, FAQ.
- **Issues:** Donate and Rate open the same URL; mailto failure is unhandled.
- **Proposed:** Phase 4, provisional; see `rivox_m3_provisional_screen_specs.md` 8.30. The mailto fallback and the Donate/Rate change are register F25 (Q11).
- **Must preserve:** all destinations and the share text.

### 8.31 Shell, navigation bar and global surfaces
- **Purpose:** surfaces outside any single screen: navigation, What's New, the coach-mark tour, the reminder sheet, the router error page.
- **Proposed:**
  - Navigation bar: remove the wrapper shadow and the hard-coded `accentBlue` indicator; use theme roles (`secondaryContainer` indicator, `onSecondaryContainer` icon) at the Phase 4 global switch (6.1 Migration). At 600dp and above, `NavigationRail` with the same 4 destinations (6.6, Phase 2).
  - What's New: modal bottom sheet with drag handle and a filled Dismiss. The two `markWhatsNewSeen` calls are not duplicates: `whats_new_sheet.dart:37` runs on Dismiss only, `app_shell.dart:72` runs after the sheet closes by any route (Dismiss, back, scrim, swipe). If simplified, remove the sheet's call and keep the shell's, so a swipe-dismissed sheet does not reappear (register F22).
  - Coach-mark tour: card colours from `inverseSurface`/`onInverseSurface` so dark mode works.
  - Router error page: an M3 empty-state style page with "Go home".
- **Reminder sheet:** Phase 4, provisional; see `rivox_m3_provisional_screen_specs.md` 8.31. Issues: three time formats; per-day time only by hidden long-press; redundant Save (Q12, F16); unwrapped `_save` scheduling errors. Must preserve: every toggle's scheduling calls (`ReminderPreferencesStore.save`, `NotificationService.scheduleDailyReminder`, `ExamNotificationScheduler.reschedule`, `scheduleQuickQuestions`) and the permission checks.

### 8.32 Home-screen streak widget (Android)
- **Purpose:** shows the streak count; a tap opens the app.
- **Issues:**
  - A gradient background and a fixed 20dp radius, where Android 12+ widgets use the system radius.
  - The label is hard-coded English in the layout XML.
  - Colours are fixed; Android 12+ widgets can follow system colours. This is a widget-only exception to 5A row 6: launcher widgets that use `?android:attr/colorBackground` and the system radius follow the wallpaper on Android 12+ by platform design.
  - No preview image or description in the picker.
  - The widget root has no `contentDescription`, so TalkBack announces only the two text views without saying what the widget is (inferred). Fix: content description "Rivox streak: N days" on the root.
- **Proposed:** Phase 4, provisional; see `rivox_m3_provisional_screen_specs.md` 8.32 (XML RemoteViews route; Glance rejected in 5A row 9).
- **Must preserve:** streak value source, tap action, update period.

---

## 9. Updated navigation and user flows

### 9.1 Information architecture (unchanged destinations)

```text
Compact (<600dp)                  Medium and wider (>=600dp)
+--------------------------+      +----+---------------------------+
| Large top app bar        |      | R  | Large top app bar         |
|                          |      | a  |                           |
|  tab content             |      | i  |  tab content, centred     |
|                          |      | l  |  at its max width         |
+--------------------------+      |    |                           |
| Home | Ask | Learn | You |      |    |                           |
+--------------------------+      +----+---------------------------+
```

- The four destinations stay: Home, Ask, Learn, You.
- Pushed routes stay top-level (full screen, nav hidden) at every width. List-detail panes are deferred with Q4.

### 9.2 Key flows (current steps preserved, presentation changes only)

1. **First run:** Splash → Welcome (5 steps) → Home (via `markOnboardingDemoQuizCompleted` → `/dashboard`).
2. **Cold start (returning):** Splash → Ask with prompt "What should I do today?" (flag). Unchanged; whether cold start should land on Home is an open product question (Q7).
3. **Quick quiz:** Home shortcut or Learn → Create quiz → generation (shared progress sheet with Cancel / Continue in background) → Quiz play → Results → contextual next step.
4. **Path learning:** Learn → Generate path → Path detail → module → Module quiz → Results → Next module.
5. **Daily habit:** notification → Daily content or quiz of the day → Results → Home.
6. **Exam prep:** Home exam card → Study plan → item → quiz, or Mock setup → Quiz play (timed) → Results with pass/fail and trend.
7. **Career:** Home career card → Voice interview hub → Quiz play (voice) → Results with speech metrics → Drill.
8. **AI setup:** any quota or provider prompt → Providers → Add provider (full-screen dialog) → Test → Save → back to origin.

### 9.3 Navigation changes proposed

These are behaviour changes; their status lives in the 10.3 register.

- Quiz play exit confirm: register F2 (failure path, pre-approved).
- Learn reacts to `?generatePath=1` when the tab is already built: register F11 (happy path, needs approval; confirm the inferred bug at runtime first).
- Deep links that target non-tab routes push onto the shell instead of replacing the stack: register F17 (happy path, needs approval).
- Verified https App Links alongside `learnanything://`: not planned; needs `assetlinks.json` hosted under `hosting/`, which is out of scope.

**Deep links and future list-detail:** if list-detail is adopted after Q4, a deep link, notification or `ProposedActionRunner` call to a detail route (for example `/paths/:id`, `/quiz/results/:id`) must resolve to the same route path: at 840dp and above it opens in the right pane of its list screen, below 840dp it pushes as today. Route paths and query parameters do not change.

---

## 10. Functional preservation requirements

### 10.1 Contract: what must not change

**Structural rule.** Redesign PRs do not modify non-build methods of `State`/`Notifier` classes, or any provider, service or repository file. Behaviour changes go through the 10.3 register. The "Must preserve" lines in section 8 are reviewer hints under this rule, not an exhaustive list.

**Binding contracts.** `docs/ENGINEERING_CONTRACTS.md` (all sections) and its tests (`test/engineering_contracts_test.dart`, `test/ad_ux_contract_test.dart`, `test/quiz_bottom_banner_ad_test.dart`) stay binding and green.

**Frozen:**
- Route paths and the query parameters listed in section 3. Exception: `/career/spoken-practice` is frozen pending Q6.
- Generation job semantics: `startPath`, `startQuiz`, `startDailyContent`, `cancel`, `continueInBackground`, `pendingReadyRoute`, `clearTerminalState`; the strip (inline progress row) vs overlay behaviour.
- Monetisation: built-in quota, rewarded-ad unlocks, the number of native ad slots per screen, quiz bottom banner eligibility, and the Ad UX contract. Ads may move visually but are not removed without a product decision.
- Data: Isar schemas, export/import JSON format, reset scopes, backup format.
- Localisation keys (new strings are added; existing keys keep their meaning).

**Frozen pending decision:**
- The 10 feature flags in 2.3 and their values: removing dead branches waits for Q5; the cold-start flag waits for Q7.

### 10.2 Verification for each migrated screen

- **Primary gate: UI invariant tests** in `test/ui_invariants/`. For each migrated screen they assert: no RenderFlex overflow, semantics labels on interactive elements, hit boxes of 48dp or more. They run at 200% text scale and in RTL (Arabic), at 360dp and 840dp widths. These survive restyling, unlike pixel goldens.
- **Sampled goldens** in `test/goldens/`: pilot and Phase 2 screens only, at 360dp and 840dp, light and dark. They are rendered on the Linux CI runner (`.github/workflows/ci.yml`) with bundled test fonts. Re-baselining is deliberate and reviewed in the PR.
- **Characterization tests:** no logic moves in the redesign itself. A register item that moves logic (for example F18, if approved) first gets a widget test with fakes that pins the current triggers. The existing `*_contract_test.dart` files are unit tests of constants and do not cover trigger semantics.
- **Component tests:**
  - Track A: `test/shared/async_state_view_test.dart` (loading, error with Retry callback, empty with action, data); `test/shared/confirm_destructive_dialog_test.dart`; `test/shared/undo_snack_bar_test.dart`.
  - Phase 1: `test/shared/offline_banner_test.dart`; theme builder unit tests.
  - Phase 2: `test/shell/adaptive_shell_test.dart` (bar at 599dp, rail at 600dp, content max width respected at 1280dp); `test/navigation/back_behaviour_test.dart` (quiz exit confirm, shell double-back-to-exit, each `PopScope` in learn, create_quiz, welcome, settings and backup_settings under predictive back).
- A manual flow checklist per section 9.2.
- All existing tests under `test/` stay green.

### 10.3 Behaviour change register

Each item changes behaviour. **Failure-path** items add error, retry, confirm or undo where the app today hangs, strands the user or loses data; they are pre-approved as part of the M3 state standard, and any Retry must state that it is idempotent (does not re-spend AI quota without the user acting again). **Happy-path** items change normal behaviour and need explicit approval.

Each item is tracked in `docs/BACKLOG.md`: F1-F17 = B64-B80, F18-F26 = B82-B90, F27 = B91; the redesign itself is B81. Decisions are recorded as ADRs: 0002 font delivery (Q3), 0003 seed and variant (Q1, Q2), 0004 adaptive scope (ADR accepted; multi-pane question Q4 still open), 0005 redesign direction and migration (5A), 0006 Home flag cleanup and cold start (Q5, Q7). The backlog and ADRs are the source of truth for status; this table is the design-time view.

The "Evidence" column says whether the defect was read in code (Verified) or inferred. "Retry" notes say why a retry is safe to repeat.

| ID | Class | Related | Evidence | Defect | Fix | Phase | Files |
|---|---|---|---|---|---|---|---|
| F1 | Happy path | 8.23, 8.25, 8.26 | Verified | "Cancel" on the generation overlay only sets `_generating=false` (`voice_interview_hub_screen.dart:509`, `drill_create_screen.dart:95-98`, `mock_create_screen.dart:92-95`). The awaited generation continues and `pushReplacement` to the quiz still fires; quota is spent | Route through `generationJobService` with real `cancel()` (as Spoken practice does), or ignore the result after cancel | Phase 4 | `lib/features/career/presentation/voice_interview_hub_screen.dart`, `lib/features/career/presentation/drill_create_screen.dart`, `lib/features/exam/presentation/mock_create_screen.dart` |
| F2 | Failure path | 9.3, 8.13 | Verified | Quiz play has no `PopScope` (0 uses): back exits and loses answers | Exit confirm dialog | Track A | `lib/features/quiz/presentation/quiz_play_screen.dart` |
| F3 | Failure path | S9 | Verified | Load futures without catch spin forever in 6 screens; Legal lacks a `mounted` check | `AsyncStateView` with Retry; `mounted` check in Legal. Retry: re-runs a read-only load | Track A | `lib/features/chat/presentation/chat_screen.dart`, `lib/features/learn/presentation/flashcard_review_screen.dart`, `lib/features/learn/presentation/video_search_screen.dart`, `lib/features/quiz/presentation/quiz_play_screen.dart`, `lib/features/quiz/presentation/results_screen.dart`, `lib/features/history/presentation/history_screen.dart`, `lib/features/legal/presentation/legal_document_screen.dart` |
| F4 | Failure path | 8.2 | Verified | `welcome_screen.dart:214-226` try/finally with no catch | Error dialog with Retry. Retry: re-runs `_persistOnboarding`; safe only if the syllabus and career-skill bootstrap upsert. Before shipping, confirm they upsert, or clear before re-bootstrap (as the save path already does), so a retry cannot duplicate entries | Track A | `lib/features/onboarding/presentation/welcome_screen.dart` |
| F5 | Failure path | 8.19 | Verified | Settings switch-goal has no try/finally (`_saving` can stick); Reset has no catch | Wrap and report (no retry added) | Track A | `lib/features/settings/presentation/settings_screen.dart` |
| F6 | Happy path | 8.19 | Verified | Settings sliders persist on every `onChanged` tick (`settings_screen.dart:807`, `:830-838`) | Persist on `onChangeEnd` with the same invalidations | Phase 4 | `lib/features/settings/presentation/settings_screen.dart` |
| F7 | Happy path | 8.4 | Verified | Chat Stop discards the reply but does not abort the network call | Abort the request if the client supports it | Phase 2 | `lib/features/chat/presentation/chat_screen.dart`, `lib/data/remote/ai/chat_service.dart` |
| F8 | Happy path | 8.16, Q10 | Verified (intent unknown) | Library consent checkbox resets each visit (`my_library_screen.dart:32`) | Read back the stored consent, if Q10 confirms intent | Phase 3 | `lib/features/library/presentation/my_library_screen.dart` |
| F9 | Failure path | 7.1, 8.23 | Verified | Mock create button looks enabled but is a no-op with no units (`mock_create_screen.dart:322-324`) | Disable with helper text | Track A | `lib/features/exam/presentation/mock_create_screen.dart` |
| F10 | Happy path | 8.27, Q6 | Verified | `/career/spoken-practice` has no entry point | Ship it or remove it (Q6) | After Q6 | `lib/core/router/app_router.dart`, `lib/features/career/presentation/spoken_practice_screen.dart` |
| F11 | Happy path | 9.3 | Inferred | Learn `?generatePath=1` likely ignored when the tab already exists (query read only in `initState`, `learn_screen.dart:65-76`) | Confirm at runtime; react to route changes | Phase 3 | `lib/features/learn/presentation/learn_screen.dart` |
| F12 | Happy path (security) | 8.20, Q13 | Config verified; failure inferred | The provider editor accepts `http://` after an insecure-endpoint confirm (`providers_screen.dart:395-490`), but `cleartextTrafficPermitted="false"` | Per Q13: reject `http://` with a clear message, or allow cleartext for specific local hosts only | Phase 4 | `lib/features/settings/presentation/providers_screen.dart`, `android/app/src/main/res/xml/network_security_config.xml` |
| F13 | Failure path | S11 | Verified | Six destructive actions lack confirm or undo: History swipe delete, library source delete, saved article remove, skill delete, provider delete, data import overwrite | Undo snackbar for single items; confirm for bulk or irreversible | Track A | `lib/features/history/presentation/history_screen.dart`, `lib/features/library/presentation/my_library_screen.dart`, `lib/features/learn/presentation/saved_articles_screen.dart`, `lib/features/career/presentation/skill_matrix_screen.dart`, `lib/features/settings/presentation/providers_screen.dart`, `lib/features/settings/presentation/settings_screen.dart` |
| F14 | Happy path | 8.1, Q8 | Verified | Splash continues after any bootstrap failure | Error state with Retry when the profile read fails (if Q8 approves). Retry: `getOrCreateProfile` is idempotent | After Q8 | `lib/features/onboarding/presentation/splash_screen.dart` |
| F15 | Out of scope (new feature) | 8.27 | Verified | Written test in Spoken practice gives no score feedback | Tracked only as B78; not part of the redesign | n/a | `lib/features/career/presentation/spoken_practice_screen.dart` |
| F16 | Happy path | 8.31, Q12 | Verified | Reminder sheet toggles save immediately and Save is redundant | Per Q12 | Phase 4 | `lib/features/reminders/presentation/reminder_setup_sheet.dart` |
| F17 | Happy path | 9.3 | Verified | Deep links use `router.go`, replacing the stack even for non-tab routes (`deep_link_handler.dart:46-51`) | Push non-tab routes onto the shell | Phase 2 | `lib/core/services/deep_link_handler.dart` |
| F18 | Happy path | 8.3 | Verified | Home runs `GenerationLimitReminder.schedule` (once per process) and `syncStreakReminder` (every build, key de-duplicated) inside `build` | Move out of `build` keeping the exact triggers, after a widget-test characterization; needs a State/lifecycle change, so it is outside the redesign's structural rule | Not scheduled | `lib/features/dashboard/presentation/dashboard_screen.dart`, `lib/core/providers/home_refresh.dart` |
| F19 | Failure path | 8.13 | Verified | A user-tapped Submit with unanswered questions submits at once | Confirm dialog showing the unanswered count; never on automatic submits (`quiz_play_screen.dart:253`, `:353`) | Phase 2 | `lib/features/quiz/presentation/quiz_play_screen.dart` |
| F20 | Happy path | 8.14, 8.29 | Verified | Reference URLs in Results and links in Legal are not tappable | Tappable links through `confirmAndLaunchExternalUrl` | Phase 2 (Results), pilot (Legal) | `lib/features/quiz/presentation/results_screen.dart`, `lib/features/legal/presentation/legal_document_screen.dart` |
| F21 | Happy path | 8.4 | Verified | No route from a disabled or denied mic to the fix | Sheet linking to AI settings when no Whisper key; "Open settings" on permission denied | Phase 2 | `lib/features/chat/presentation/chat_screen.dart` |
| F22 | Happy path | 8.31 | Verified | `markWhatsNewSeen` is called in both the sheet and the shell | Optional cleanup: remove the sheet's call only (the shell's covers every dismissal route) | Pilot | `lib/features/guidance/presentation/whats_new_sheet.dart` |
| F23 | Failure path | 8.12 | Verified | Create quiz shows Retry based on an English substring check (`create_quiz_screen.dart:703-739`) | Drive Retry from the error type. Retry: re-generation only on an explicit user tap | Phase 2 | `lib/features/quiz/presentation/create_quiz_screen.dart` |
| F24 | Happy path | 8.4, Q9 | Verified | Ask has no way to start a new conversation | "New conversation" action, only if Q9 approves | After Q9 | `lib/features/chat/presentation/chat_screen.dart` |
| F25 | Failure path (mailto) / happy path (Donate, Rate) | 8.30, Q11 | Verified | mailto failure is unhandled; Donate and Rate open the same URL | Copy the address with a snackbar on mailto failure; Donate/Rate per Q11 | Phase 4 | `lib/features/support/presentation/support_screen.dart` |
| F26 | Happy path | 8.10 | Verified | Flashcards end on the same screen as "none due" | Completion summary with next actions | Phase 3 | `lib/features/learn/presentation/flashcard_review_screen.dart` |
| F27 | Failure path | 9.3 | Verified on device (Phase 0, 2026-11-08) | Every `learnanything://<route>` link, including the documented `learnanything://quiz/create`, opens "Page not found": Flutter's deep linking hands the full URI to GoRouter, which reads the first segment as the host. `learnanything:///<route>` works | Fold the custom-scheme host into the path (router `redirect`), or let only `DeepLinkHandler` handle links; router test for both forms | Track A | `lib/core/router/app_router.dart` or `android/app/src/main/AndroidManifest.xml`; `lib/core/services/deep_link_handler.dart` |

---

## 11. Prioritised implementation roadmap

Order: Phase 0, Track A, Phase 1, Pilot, Phases 2-4 (Mandatory), Phase 5 (Optional). Every Mandatory phase has entry criteria, exit criteria and a file list. Each phase exit includes: invariant suite green, existing tests green, and an EGM review of the changed screens (0.2).

**Scope of this section.** This roadmap fixes order, gates and the shared files. The exact per-screen file allowlists (extracted widget files, generated l10n files, per-screen test files), the invariant harness API and the golden update workflow are written in a separate implementation plan, `docs/designs/rivox_m3_implementation_plan.md`, at the start of Phase 0, after the Phase 0 decisions it depends on. The open items it must cover are listed in `docs/designs/rivox_m3_review/implementation_readiness_report_round2.md`.

**Lint mechanism (used from Phase 1).**
- **What:** a source-scan test, `test/design_system_lint_test.dart`. No test in `test/` scans source today; the precedent for reading source files is `tool/check_release_hygiene.dart` (`dart:io`, paths relative to the repo root). No new dependency.
- **Scope:** `lib/features/` and `lib/shared/`, excluding generated files. Comments and string literals are stripped before matching.
- **Rules** (word-boundary regexes; multi-line constructor calls are matched by scanning to the matching closing parenthesis):
  - No `Color(0x` and no `\bColors\.` (except `Colors.transparent`).
  - No legacy palette constants (`AppTheme.seedColor`, `AppTheme.accent*`, `AppTheme.brandGold`, `AppTheme.cardSurface`, `AppTheme.*Gradient`, `AppTheme.careerCard*`): about 100 uses in `lib/features` today. Phase 1 marks them `@Deprecated`; they are deleted at the Phase 4 exit.
  - Every `IconButton(`, `IconButton.filled(`, `IconButton.outlined(` and `IconButton.filledTonal(` call has a `tooltip:` argument.
  - No `color:` argument at the top level of an `AppCard(` call (18 calls in 13 files today).
  - No `fontSize:` and no `BorderRadius.circular(<number>)` literals.
- **Allowlist:** `test/design_system_lint_allowlist.txt`, one line per file: `<path> <rule> <count>`. The test fails on any violation in a file not listed, and on any listed file whose count rises. A migrated file is removed from the list in the same PR. The list must be empty at the Phase 4 exit.

### Phase 0: Decisions and baseline (Mandatory)

**Entry:** this document approved for planning.

**Work:**
1. Write the implementation plan (scope note above).
2. Accept or amend the existing ADRs (12.1):
   - 0002: font delivery per script and the APK budget. **Accepted 2026-11-08.** Phase 0 only rebuilds the HEAD baseline APK the budget is measured against.
   - 0003: seed and dynamic colour. **Accepted 2026-11-08.** The scheme variant is chosen at the start of Phase 1, when the theme builder exists.
   - 0004: Q4 baseline (already accepted); the install data that would reopen multi-pane layouts is named.
   - 0005: redesign direction and migration.
   - 0006: Q5 flags permanent, Q7 cold start.
3. Section 13 items 1, 2, 3, 6 and 7.
4. **Test harness:** `test/ui_invariants/` helpers, test fonts loaded from `test/fonts/` with `FontLoader` in `test/flutter_test_config.dart` (no `pubspec.yaml` entry, so nothing ships in the APK), golden setup in `test/goldens/` rendered on the Linux CI runner with a pinned Flutter version, and the baseline captured before any theme change. The harness API (provider overrides, fakes, error/offline injection) is defined in the implementation plan.
5. If Q5 is decided yes: remove the flag-off branches. The files involved are listed in the implementation plan (the four flags are referenced in `dashboard_screen.dart`, `dashboard_section_planner.dart`, `session_director_provider.dart`, `home_banner_slot.dart`, `app.dart`, `app_shell.dart`, `chat_entry_fab.dart`, `dashboard_page_scaffold.dart`, `main_bottom_nav.dart` and their tests). This is the one Phase 0 code change and is recorded in `docs/PROJECT_LOG.md`.

**Exit:**
- ADRs 0005 and 0006 Accepted (or amended); 0002 and 0003 already accepted; Q4 baseline recorded (ADR 0004).
- The HEAD baseline APK size recorded for the ADR 0002 budget.
- Harness merged with a baseline.
- Section 13 items 1, 2, 3, 6 and 7 done.
- The implementation plan written and reviewed.

**Files:**

| Path | Action |
|---|---|
| `docs/adr/0002-font-delivery-per-script.md`, `0003-brand-seed-and-scheme-variant.md`, `0004-adaptive-layout-scope.md`, `0005-m3-redesign-direction-and-migration.md`, `0006-home-flag-cleanup-and-cold-start.md` | Modify |
| `docs/designs/rivox_m3_implementation_plan.md` | Create |
| `docs/designs/rivox_m3_baseline/` (section 13 screenshots) | Create |
| `test/ui_invariants/`, `test/goldens/`, `test/fonts/`, `test/flutter_test_config.dart` | Create |
| `.github/workflows/ci.yml` (pin the Flutter version) | Modify |
| Q5 flag files (listed in the implementation plan) | Modify (Q5 only) |

### Track A: accessibility and failure states on the current theme (Mandatory)

**Entry:** Phase 0 exit.

**Work:**
- S7 tooltips and semantics labels.
- S8 48dp targets.
- Register items F2, F3, F4, F5, F9, F13 and F27 (all failure path, pre-approved). F27 adds `test/navigation/deep_link_test.dart`.
- Uses the new `AsyncStateView`, `ConfirmDestructiveDialog` and `UndoSnackBar` (7.3), styled with the current theme.

**Exit:** invariant suite green on all touched screens.

**Files:**

| Path | Action |
|---|---|
| `lib/shared/widgets/async_state_view.dart` | Create |
| `lib/shared/widgets/confirm_destructive_dialog.dart` | Create |
| `lib/shared/widgets/undo_snack_bar.dart` | Create |
| `lib/shared/widgets/guidance/empty_state_guide.dart` | Modify |
| Register files of F2, F3, F4, F5, F9, F13 and F27 (exact paths in 10.3) | Modify |
| `test/navigation/deep_link_test.dart` (F27) | Create |
| S7/S8 files: `lib/features/exam/presentation/study_plan_screen.dart`, `lib/features/learn/presentation/path_detail_screen.dart`, `lib/features/library/presentation/camera_scan_screen.dart`, `lib/features/settings/presentation/backup_passphrase_sheet.dart`, `lib/features/onboarding/presentation/welcome_screen.dart`, `lib/features/chat/presentation/chat_screen.dart`, `lib/features/chat/presentation/chat_composer_toolbar.dart`, `lib/shared/widgets/bottom_native_ad_slot.dart` | Modify |
| `test/shared/async_state_view_test.dart`, `test/shared/confirm_destructive_dialog_test.dart`, `test/shared/undo_snack_bar_test.dart` | Create |
| `lib/l10n/app_en.arb` and the generated `lib/l10n/app_localizations*.dart` | Modify |

### Phase 1: Foundations (Mandatory)

**Entry:** Track A exit. The scheme variant (ADR 0003) is chosen at the start of this phase by rendering the three variants with the new theme builder.

**Work:**
- New theme builder producing the M3 theme (one seed, no ColorScheme role overrides, the chosen variant), the `RivoxColors` extension, tokens, and the component theme values (7.3A). Applied only through local wrappers until the Phase 4 exit.
- `AppCard` re-themed behind its API, with `color:` deprecated.
- `PrimaryButton` re-themed.
- `DashboardSectionHeader` restyled; `SectionHeader` deleted.
- `OfflineBanner`.
- Bundled UI font (per the Q3 ADR), referenced only by the new theme; the current `AppTheme.light/dark` keep Poppins and the existing fallbacks until the Phase 4 switch.
- `PredictiveBackPageTransitionsBuilder` is included in the new theme's `pageTransitionsTheme`, so the Phase 4 switch keeps it.
- Legacy palette constants marked `@Deprecated`.
- The lint test and its allowlist.

**Exit:** the lint test is merged with its allowlist; the theme builder is covered by unit tests; section 13 item 4 (contrast on the final harmonised values) done; no screen changes appearance yet.

**Files:**

| Path | Action |
|---|---|
| `lib/core/theme/app_theme.dart` | Modify |
| `lib/core/theme/rivox_colors.dart` | Create |
| `lib/core/theme/rivox_tokens.dart` | Create |
| `lib/shared/widgets/app_card.dart` | Modify |
| `lib/shared/widgets/primary_button.dart` | Modify |
| `lib/shared/widgets/dashboard/dashboard_section_header.dart` | Modify |
| `lib/shared/widgets/offline_banner.dart` | Create |
| `lib/shared/widgets/content_width.dart` | Create |
| `tool/harmonize_colors.dart` | Create |
| `pubspec.yaml` (`material_color_utilities` as a direct dev_dependency) | Modify |
| `pubspec.yaml` (fonts block) | Modify |
| `assets/fonts/` (Roboto Flex, Noto Sans Tamil, Telugu, Devanagari, Noto Naskh Arabic, `OFL.txt`) | Create |
| `lib/core/locale/locale_font_store.dart` (bundled families by asset name; google_fonts for SC and JP only, used by the new theme) | Modify |
| `test/design_system_lint_test.dart`, `test/design_system_lint_allowlist.txt` | Create |
| `test/shared/offline_banner_test.dart`, `test/core/theme/app_theme_m3_test.dart` | Create |

### Pilot (Mandatory)

**Entry:** Phase 1 exit; Q8 decided (F14 included only if yes).

**Work:** migrate Help (8.28), Legal (8.29), Saved articles (8.9), You (8.18), plus the Splash restyle and the router error page (8.1, 8.31). Each screen is wrapped in a local `Theme(data: newTheme)` (5A row 4). What's New and the coach-mark tour are shell surfaces, so only their token-independent fixes ship here (6.1 Migration). Register items F20 (Legal), F22 and F14 if approved. This tests the tokens, app bars, components and harness on low-logic screens before the high-traffic screens.

**Exit:** pilot screens pass invariants and their sampled goldens are re-baselined and reviewed.

**Files:** `lib/features/guidance/presentation/help_center_screen.dart`, `lib/features/legal/presentation/legal_document_screen.dart`, `lib/features/learn/presentation/saved_articles_screen.dart`, `lib/features/shell/presentation/you_screen.dart`, `lib/features/onboarding/presentation/splash_screen.dart`, `lib/features/guidance/presentation/whats_new_sheet.dart`, `lib/features/guidance/presentation/coach_mark_tour.dart`, `lib/core/router/app_router.dart` (error page builder only), plus their tests and l10n files (implementation plan).

### Phase 2: Shell and high-traffic screens (Mandatory)

**Entry:** Pilot exit; Q9 decided (F24 included only if yes). Each large file (chat, home, quiz play) is gated on "presentational widgets extracted into separate files, no behaviour change, tests green", merged as its own PR before the restyle PR.

**Work:**
- Adaptive shell: in-house bar/rail switch (6.6).
- Migrate Ask (8.4), Home (8.3, 8.3A, 8.3B), Quiz play (8.13), Results (8.14) and Create quiz (8.12).
- Each screen swaps `DashboardPageScaffold`/`GeometricWavyHeader` for an M3 app bar during its own migration. The old widgets stay until their last user migrates in Phase 4. `test/shell_tab_layout_test.dart` is updated when Home migrates, keeping its CustomScrollView-inside-shell assertion.
- Register items F19 and F23 (failure path); F7, F17, F20 (Results), F21 and F24 if approved.
- **Predictive back, as its own step after the quiz exit confirm (F2) exists:**
  - `android/app/src/main/AndroidManifest.xml`: `enableOnBackInvokedCallback="true"` on `MainActivity`.
  - Current theme's `pageTransitionsTheme` (Android entry in `app_theme.dart`): `PredictiveBackPageTransitionsBuilder` replaces `SlideUpPageTransitionsBuilder`; `lib/core/theme/slide_page_transitions.dart` is deleted.
  - `test/navigation/back_behaviour_test.dart` covers every `PopScope` (including `lib/core/locale/language_change_coordinator.dart`) and the shell double-back-to-exit handler in `app_shell.dart`.

**Exit:**
- Invariants green.
- Sampled goldens reviewed.
- Allowlist shrunk by the migrated files.
- Back-behaviour tests green.

**Files:**
- `lib/features/shell/presentation/app_shell.dart`, `lib/shared/widgets/main_bottom_nav.dart`, `lib/core/layout/responsive_layout.dart`.
- Screens: `lib/features/chat/presentation/chat_screen.dart`, `lib/features/dashboard/presentation/dashboard_screen.dart`, `home_progress_sheet.dart`, `insights_expand_sheet.dart`, `lib/features/quiz/presentation/quiz_play_screen.dart`, `results_screen.dart`, `create_quiz_screen.dart`; their sibling widget files in the same `presentation/` folders; the extracted widget files named in the implementation plan.
- Register files: `lib/data/remote/ai/chat_service.dart` (F7), `lib/core/services/deep_link_handler.dart` (F17).
- `android/app/src/main/AndroidManifest.xml`, `lib/core/theme/app_theme.dart`, `lib/core/theme/slide_page_transitions.dart` (Delete).
- `test/shell/adaptive_shell_test.dart`, `test/navigation/back_behaviour_test.dart`, `test/shell_tab_layout_test.dart`.

### Phase 3: Learning loop (Mandatory)

**Entry:** Phase 2 exit; Q10 decided (F8 included only if yes). The extraction gate applies to Learn.

**Work:** Learn, Path detail, Daily content, Flashcards, Resource reader, Video search, History, Library, Camera scan. Register F8, F11 and F26 if approved. Specs are re-confirmed at phase start (section 8 note).

**Exit:** as Phase 2.

**Files:** section 3 rows 5, 6, 7, 8, 10, 11, 15, 16, 17 (Saved articles, row 9, was migrated in the Pilot), their sibling widget files (for example `chat_inline_quiz_card.dart` is Phase 2; `path_map_view.dart` is here), and the extracted widget files named in the implementation plan.

### Phase 4: Settings, goal tools and remaining surfaces (Mandatory)

**Entry:** Phase 3 exit; Q6, Q11, Q12 and Q13 decided (each related F item included only if yes). The extraction gate applies to Settings and Welcome.

**Work:**
- Settings (hub sections, 8.19), Providers, Study plan, Mock setup, Skill matrix, Voice interview hub, Drill, Support, reminder sheet, onboarding (Welcome), streak widget (8.32).
- Register F25 (mailto, failure path); F1, F6, F12 (per Q13), F16 and the F25 Donate/Rate part if approved.
- Delete `GeometricWavyHeader`/`DashboardPageScaffold`.
- Switch the global theme to the new scheme and remove the local wrappers.
- No list-detail layouts (deferred with Q4).

**Exit:**
- Allowlist empty.
- Global theme switched.
- Acceptance criteria in 1A met.

**Files:**
- Screens: section 3 rows 2, 19, 20, 22, 23, 24, 25, 26, 30 (Cloud backup, row 21, only if its flag is enabled), their sibling widget files (including `career/presentation/interview_voice_input_bar.dart` and `voice_interview_theme.dart`), and the extracted widget files named in the implementation plan.
- `lib/features/reminders/presentation/reminder_setup_sheet.dart`.
- Streak widget: `android/app/src/main/res/layout/streak_widget.xml`, `android/app/src/main/res/drawable/streak_widget_background.xml`, `android/app/src/main/res/xml/streak_widget_info.xml`, `android/app/src/main/res/values/strings.xml` (English; translated `values-<lang>/strings.xml` follow the translation workstream).
- `android/app/src/main/res/xml/network_security_config.xml` (F12, only per Q13).
- Global switch: `lib/app.dart`, `lib/core/theme/app_theme.dart` (legacy palette and `light/dark` removed), `lib/shared/widgets/app_card.dart`, `primary_button.dart`, `dashboard/dashboard_section_header.dart`, `guidance/empty_state_guide.dart` (legacy paint paths removed), `lib/shared/widgets/main_bottom_nav.dart`, `lib/features/shell/presentation/app_shell.dart`, `lib/shared/widgets/ai_status_badge.dart` (`onGradient` removed), every previously migrated screen (wrapper removed), the remaining lib/shared files on the allowlist, and `test/design_system_lint_allowlist.txt`.
- `lib/shared/widgets/dashboard/geometric_wavy_header.dart` and `dashboard_page_scaffold.dart` (Delete).

### Phase 5: Polish (Optional)

**Entry:** Phase 4 exit. **Exit:** existing tests and the invariant suite green.

- Container transforms for path cards and quiz results.
- Expressive components that ship natively in the pinned Flutter version (7.4).
- Branding images (S21): done 2026-11-08; `learn_anything_logo.png`, `feature_image.png`, `app_icon.png` and `rivox_feature_graphic.png` moved to `design-assets/branding/` (not shipped, -3.4 MB).

Cloud backup (8.21) is restyled only when its flag is enabled. Spoken practice (8.27) is scheduled only after Q6.

### Localisation for every migrated screen

1. New strings go into `lib/l10n/app_en.arb` with keys named `<screen><Element>` in camelCase (for example `quizPlayExitConfirmTitle`).
2. Regenerate with `tool/generate_l10n.py`, not `flutter gen-l10n` (`pubspec.yaml` has `generate: false`). This rewrites `lib/l10n/app_localizations.dart` and the 14 `app_localizations_<lang>.dart` files, so every phase that adds strings also modifies them.
3. The other 13 ARB files, including the blocked bn, ml and mr, fall back to English until translated.

Translation is a separate workstream.

---

## 12. Open questions and risks

### 12.1 Open questions

Owner "Product" means the product owner (the app's maintainer). Rule: Q1-Q5 and Q7 are recorded in ADRs 0002-0006; the other questions are recorded on their BACKLOG items (Q6 on B73, Q8 on B77, Q9 on B88, Q10 on B71, Q11 on B89, Q12 on B79, Q13 on B75).

| ID | Question | Recommendation | Owner | Needed by |
|---|---|---|---|---|
| Q1 | Brand seed and scheme variant | **Decided:** teal #00B4D8 (ADR 0003, accepted 2026-11-08). Variant chosen at Phase 1 start by the ADR 0003 test | Product | Done (variant: Phase 1 start) |
| Q2 | Offer Android dynamic colour? | **Decided:** no; the streak widget follows system colours by platform design (ADR 0003) | Product | Done |
| Q3 | Font delivery per script, APK budget, UI typeface | **Decided:** Roboto Flex; Latin, Indic and Arabic bundled (3.97 MB), zh and ja on-demand; budget +3.0 MB; licence gate passed, all OFL 1.1 (ADR 0002, accepted 2026-11-08) | Product + legal | Done |
| Q4 | Multi-pane / list-detail layouts for tablet and desktop | Baseline decided (bar/rail, max widths; ADR 0004). Revisit when tablet plus desktop exceed 10% of active installs (Play Console device report), a threshold the product owner can change in ADR 0004 | Product | After Phase 4, with install data |
| Q5 | Remove flag-off dead code on Home before migrating? | **Decided:** yes (ADR 0006, accepted 2026-11-08); removed in Phase 0 (implementation plan section 11) | Product | Done |
| Q6 | Ship or remove Spoken practice (`/career/spoken-practice`, distinct from the Voice interview hub and Drill)? | Product decision | Product | Before Phase 4 |
| Q7 | Keep cold start landing on Ask? | **Decided:** keep (ADR 0006, accepted 2026-11-08) | Product | Done |
| Q8 | Splash: error/retry on profile-read failure (F14)? | Yes, profile read only | Product | Before pilot |
| Q9 | Add "New conversation" / clear history to Ask? | Product decision; affects single-thread chat memory | Product | Before Phase 2 |
| Q10 | Should library consent persist between visits (F8)? | Yes, if legal agrees | Legal | Before Phase 3 |
| Q11 | Merge Donate and Rate (same URL today)? | Product decision | Product | Before Phase 4 |
| Q12 | Reminder sheet: autosave toggles or explicit Save (F16)? | Autosave; remove the Save button | Product | Before Phase 4 |
| Q13 | `http://` AI providers (F12): reject, or allow cleartext for specific local hosts (for example a self-hosted model on the LAN)? | Reject with a clear message; local-host cleartext only if the product owner records a self-hosting use case on B75 and the security review accepts it | Product + security review | Before Phase 4 |

### 12.2 Risks

- **Large files.** Chat (1957 lines), Settings (1460), Welcome (1330), Home (1146), Quiz play (1137) and Learn (1092). Mitigation: the extraction gate before each restyle (section 11), checked by tests.
- **AppCard.** The default fill changes on 121 call sites; 18 calls in 13 files pass a top-level `color:` (parenthesis-aware count, 2026-11-08). Mitigation: per-screen local theme wrappers, `color:` mapped per screen, the invariant suite, and the lint allowlist.
- **Mixed look mid-migration.** Migrated screens use the new scheme and unmigrated ones the old until Phase 4. Proposed as an accepted, bounded state in ADR 0005 (5A row 4).
- **Goal colour contrast after harmonisation.** Unmeasured; see section 13 item 4.
- **Font licensing.** Closed: all bundled and on-demand families are OFL 1.1 (ADR 0002); `OFL.txt` ships with the fonts.
- **Fonts and APK size.** Bundling adds 3.97 MB uncompressed on an APK-shrinking branch (`docs/R8_PLAY_OPTIMIZATION.md`). Mitigation: the +3.0 MB budget in ADR 0002, checked at each phase exit, with a defined fallback order (subset Roboto Flex, then move Telugu to on-demand).
- **Ads.** Ad slots add surfaces that M3 layouts keep minimal. The Ad UX contract fixes collapse behaviour; ad density per screen stays a product decision.
- **Localisation debt.** New strings fall back to English in the 13 other ARB files; non-English locales cover about 339 of 976 keys today.
- **Audit limits.** The original audit was static. Phase 0 (2026-11-08) ran the HEAD release APK on an emulator and reran REA on it (0.1, section 13); only a physical device remains untested.
- **Predictive back** interacts with existing `PopScope` handlers and the shell double-back-to-exit. Mitigation: its own step with `test/navigation/back_behaviour_test.dart`.
- **Security: cleartext provider endpoints (F12).** The UI offers `http://` providers that the network policy blocks. Allowing cleartext would expose API keys and prompts on the network. Mitigation: Q13 decided by a security review before Phase 4; the default is to reject `http://`.
- **Shared widgets during migration.** Re-themed shared widgets could change unmigrated screens. Mitigation: the legacy paint path stays active unless the new theme's `RivoxColors` extension is present (6.1 Migration); shell surfaces stay on the current theme until Phase 4.

---

## 13. Verification still required before implementation

All items are Phase 0 work unless marked otherwise.

1. **Visual baseline.** Run the app (emulator or device) at 360dp and 840dp, light and dark, at 200% text scale and in Arabic. Capture each screen in section 3. Pass: every screen marked reachable in section 3 captured (flag-off and orphan screens excluded) and stored in `docs/designs/rivox_m3_baseline/`.
2. **REA rerun.** Rerun REA (`inspect_android_package`, `decode_android_resources`) on a fresh release build of HEAD (build 25). Pass: no manifest or permission change versus 0.1, or differences recorded.
3. **Runtime checks.** Confirm F11 (Learn query on a built tab) and the offline first-launch font behaviour (S5) on a device. Pass: each recorded as confirmed or refuted in the register.
4. **Contrast (Phase 1 exit, once the harmonised values exist).** Measure every generated role pair and every `RivoxColors` pair with a WCAG contrast calculator on the final hex values. Pass: 4.5:1 for body text, 3:1 for large text and UI components.
5. (Closed 2026-11-07: branding image references checked by static grep; result in S21, deletion in Phase 5.)
6. **Expressive check.** List which M3 Expressive components ship natively in Flutter 3.47.1. Pass: the list is recorded in 7.4.
7. **M3 spec values check.** Fetch the live M3 pages (section 14) and compare the values this document uses: motion durations and easing (6.8), shape radii (6.3), the type scale (6.2), and the 600dp and 840dp breakpoints (6.6). Pass: differences recorded and fixed.

---

## 14. References

- Material Design 3: https://m3.material.io/
- Color roles and dynamic colour: https://m3.material.io/styles/color/roles
- Typography type scale: https://m3.material.io/styles/typography/type-scale-tokens
- Shape scale: https://m3.material.io/styles/shape/corner-radius-scale
- Elevation: https://m3.material.io/styles/elevation/overview
- Motion easing and duration: https://m3.material.io/styles/motion/easing-and-duration
- Breakpoints (formerly window size classes): https://m3.material.io/foundations/layout/breakpoints (the old window-size-classes URL returns 404); readable backup: https://developer.android.com/develop/ui/compose/layouts/adaptive/use-window-size-classes
- Flutter 3.47.1 token sources used for section 13 item 7: `packages/flutter/lib/src/material/motion.dart`, `typography.dart`, `dev/tools/gen_defaults/data/` at tag 3.47.1; Expressive status: flutter/flutter#168813, `flutter/packages/packages/material_ui`
- Navigation bar / rail: https://m3.material.io/components/navigation-bar/overview, https://m3.material.io/components/navigation-rail/overview
- Design principles: https://m3.material.io/foundations/overview/principles
- Material 3 Expressive: https://m3.material.io/blog/building-with-m3-expressive

These links were not fetched during the audit (2026-11-07). The values to confirm against them are listed in section 13 item 7.

---

## 15. EGM review handoff

- **How to review:** run `egm-review` on this file from any EGM-enabled agent (0.2). Reports go to `docs/designs/rivox_m3_review/`.
- **Focus areas for reviewers:**
  1. Does any section 8 proposal contradict the structural rule or a frozen item in 10.1?
  2. Is every behaviour change in the 10.3 register, with the right class?
  3. Is the phase order safe, and does every phase have entry and exit criteria and a file table?
  4. Are any verified claims wrong?
- **Review outcome:** design accepted at the EGM re-audit cap (product owner, 2026-11-08). Next review: `egm-review` Stage 9 on the implementation plan when it is written.
- **Review state:** see `docs/designs/rivox_m3_review/` (round 1, 2026-11-07: `consolidated_review_report.md`, `goldfish_review_report.md`; round 2, 2026-11-08: `critic_report_round2.md`, `implementation_readiness_report_round2.md`).
