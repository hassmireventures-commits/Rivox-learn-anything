# Rivox 1.3.0 (build 34)

**Release date:** 2026-12-08  
**Version:** 1.3.0  
**Version code:** 34 (previous upload was 33)  
**Package:** `com.aiquiz.ai_quiz_app`

Upload this AAB to Google Play **Internal testing** first before promoting to Production, as interactive on-device QA remains pending following the local emulator ANR. This release delivers the Track A reliability and colour-blindness fixes, approved 1.3.0 UX and Material 3 adaptive shell improvements, Resume Screener and 1.3.0 localisations, and disabled client-side hooks for future hosted proxy and IAP features (`kIapEnabled = false`). Release builds read private settings from a local uncommitted file (`tool/.local_dart_defines.json`).

Build command:

```text
flutter build appbundle --release --dart-define-from-file=tool/.local_dart_defines.json
```

(upload keystore via `android/key.properties`)

**AAB:** `build/app/outputs/bundle/release/app-release.aab`, **103.1 MB** (108,090,853 bytes), built 2026-12-08, signed with the upload keystore (`jarsigner -verify`: `jar verified.`). SHA-256: `cc9ae8ae2b4d67151845db79926ec1a055be139fdc1961579183c24728865a19`.

Build note: on the 8 GB build machine, `android/gradle.properties` was temporarily lowered from `-Xmx4096m` to `-Xmx2816m` for the `bundleRelease` build (648.2s) and restored to `-Xmx4096m` immediately afterwards.

## Quality gate (2026-12-07 / 2026-12-08)

| Check | Result |
|-------|--------|
| Project-wide `flutter analyze` | 0 errors, 0 warnings (1 pre-existing `deprecated_member_use` info on `encryptedSharedPreferences` in `lib/data/secure/secure_key_storage.dart`) |
| Localisation analysis (`dart analyze lib/l10n`) | No issues found |
| Full `flutter test` (all 88 test files) | 914 passed, 12 skipped (10 Linux-only golden tests in `test/goldens/baseline_goldens_test.dart`, 2 live API-key probes), 0 failed |
| Release hygiene (`dart run tool/check_release_hygiene.dart`) | Passed |
| On-device / emulator interactive QA | Unverified (`LearnAnything_API36` emulator rendered onboarding Step 1 and exited with a `System UI isn't responding` ANR on the 8 GB host after tapping `Skip for now`) |

**Unverified on physical hardware / stable emulator:**
- `1.2.2` flows: Resume Screener (paste, file upload, live AI and offline fallback), chat learning path creation, daily pack open sources, notification quiz prior-answer view, and native ads on You and Settings.
- `1.3.0` flows: onboarding completion (`B67`), quiz exit confirmation (`B65`), unanswered submit confirmation (`B83`), error + Retry states (`B66` to `B68`, `B77`, `B87`), destructive confirm/undo (`B76`), colour-blindness cues (`B-palette`), adaptive `NavigationRail` (`B81`), HTTPS provider validation (`B75`), chat stop abort (`B70`) and new conversation (`B88`), and Support email copy fallback (`B89`).

## Play Console, What's new (English, under 500 characters)

```text
Reliability and safety: quiz exit and unanswered-submit confirmations, error states with Retry across screens, undo or confirm for destructive actions, and icon/text cues alongside status colours.

Adaptive design and localisation: responsive NavigationRail for wide screens, chat request stop and new-conversation option, HTTPS-only custom AI providers, tappable links in Results and Legal, and Resume Screener translations.
```

(424 characters)

### Release checklist (Play Console)

1. Upload `build/app/outputs/bundle/release/app-release.aab` to **Internal testing** first (recommended until interactive `1.2.2` and `1.3.0` flows are verified on a physical Android device) and paste the English block above into the release notes.
2. **Data safety:** Review and update Data safety (last edited 28 Jul 2026) to reflect Resume Screener (pasted or uploaded resume text sent only to the user's selected AI provider; nothing stored on a Rivox server) and the open-source daily pack sources (Simple Wikipedia, Wikibooks, Wikiversity, arXiv, Europe PMC, Project Gutenberg).
3. **Listing screenshots:** Add a Resume Screener screenshot to the Play Store listing.
4. **Localisation note:** All 14 `lib/l10n/app_localizations*.dart` files compile cleanly (`1,093` keys in `app_en.arb`). `ar`, `de`, `es`, `fr`, `hi`, `ja`, `pt`, `ta`, `te`, and `zh` include translated Resume Screener and `1.3.0` strings, while `bn`, `ml`, and `mr` retain `418` English-valued fallback keys for newly added strings.
5. **Monetisation and proxy status (`B60`, `B15`, `B30`):** `kIapEnabled` stays `false` in `lib/core/services/monetization_entitlements.dart` (`EntitlementService` and `HostedBudgetGuardrail` client hooks are wired and off). `BuiltInAiConfig` and `BuiltInWhisperConfig` fall back cleanly to the default NVIDIA endpoints while `BUILTIN_AI_PROXY_URL` and `WHISPER_PROXY_URL` remain unset.
6. **Known non-blocking follow-up:** In `lib/features/settings/presentation/providers_screen.dart`, `_save()` enforces `https://` (`B75`), while `_testConnection()` does not block `http://` URLs before probing (logged in `docs/BACKLOG.md`).

## Changes since 1.2.2 (build 33)

- **Track A reliability and safety (`B65` to `B68`, `B72`, `B76`, `B83`, `B87`):**
  - Added shared `AsyncStateView`, `ConfirmDestructiveDialog`, and `UndoSnackBar` primitives.
  - Added `PopScope` quiz exit confirmation (`B65`) and user-tap unanswered submit confirmation (`B83`) in Quiz Play (preserving automatic timeout/auto-advance submits).
  - Replaced endless loading spinners with error + Retry states across Chat, History, Flashcard Review, Saved Articles, Video Search, Quiz Play, Results, Path Detail, Skill Matrix, Providers, Onboarding (`B67`), Splash (`B77`), and Settings (`B68`), plus `mounted` guards on Legal documents (`B66`).
  - Disabled Mock Create Generate CTA with helper alert when syllabus units are empty or unselected (`B72`), and switched Create Quiz Retry visibility to typed error checks (`B87`).
  - Added confirmation dialogs or undo snackbars for 6 destructive actions: History delete, Saved Article unbookmark, Library source delete, Skill delete, Provider delete, and Settings data import overwrite (`B76`).
- **Colour-blindness and design system (`B-palette`):**
  - Replaced colour-only error and timer urgency indicators with `RivoxAlert` and `RivoxBadge` icon/text cues, and moved remaining raw orange/green literals into `RivoxColors`.
- **UX, navigation, and Material 3 adaptive shell (`B64`, `B69` to `B71`, `B73` to `B75`, `B79` to `B82`, `B84` to `B86`, `B88` to `B90`):**
  - Added `CancelToken` request abort on Chat Stop (`B70`), generation cancellation guards on Voice Hub, Drill Create, and Mock Create (`B64`), and a Chat "New conversation" action (`B88`).
  - Added adaptive `NavigationRail` at `width >= 600` in `AppShell`, dark-mode `inverseSurface` contrast fix in `CoachMarkTour`, `RivoxEmptyState` 404 route, and tooltips/48dp targets (`B81`).
  - Updated deep links to push non-tab routes while using `go` for shell tabs (`B80`); moved Home reminder side effects out of `build` (`B82`); removed duplicate `markWhatsNewSeen` from What's New (`B86`).
  - Persisted Settings sliders on `onChangeEnd` (`B69`), persisted Library `piiUploadConsent` (`B71`), linked Drill Create to `/career/spoken-practice` (`B73`), reacted to Learn `?generatePath=1` on an already-built tab (`B74`), enforced `https://` on custom AI provider save (`B75`), autosaved Reminder toggles (`B79`), rendered tappable links in Results and Legal (`B84`), linked disabled/denied Chat mic to AI/OS settings (`B85`), added Support email copy fallback (`B89`), and added Flashcard session completion summary (`B90`).
- **Localisation and dormant hooks:**
  - Extracted Resume Screener and `1.3.0` strings across `lib/l10n/*.arb` and regenerated all 14 `app_localizations*.dart` files.
  - Wired `BUILTIN_AI_PROXY_URL` / `WHISPER_PROXY_URL` (`B60`) and `EntitlementService` / `HostedBudgetGuardrail` (`B15`, `B30`, `kIapEnabled = false`).
