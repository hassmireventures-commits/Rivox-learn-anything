# Rivox 1.1.2 (build 23)

**Release date:** 2026-10-25  
**Version:** 1.1.2  
**Version code:** 23  
**Package:** `com.aiquiz.ai_quiz_app`

Upload this AAB to Play. Version code 22 is on Play as 1.1.1. This bundle is the premium agentic shell (Today / Ask / Library / You), session-first Home, demo quiz after onboarding, quiz bottom banner ads, and trust-surface ad policy updates.

Build command:

```text
flutter build appbundle --release --dart-define-from-file=tool/.local_dart_defines.json
```

(upload keystore via `android/key.properties`)

**AAB:** `build/app/outputs/bundle/release/app-release.aab`, **104.1 MB**, built 2026-10-25 (Gradle release bundle). REA SHA-256: `5f73112c48facf4386404ee0702b326ec78aba98fa268650bdacd011cef9c662`. Signed with upload keystore via `android/key.properties`. Not uploaded from this session.

## Quality gate (2026-10-25)

| Check | Result |
|-------|--------|
| `dart run tool/check_release_hygiene.dart` | Passed |
| `flutter analyze --no-fatal-infos` | 12 info, 0 errors (2 unused-import warnings fixed pre-build) |
| `flutter test` | 378 passed, 2 skipped |
| REA aggressive artifact pass | **PASS** (0 integrity contradictions on AAB inventory); APK-only probes skipped — see `docs/REA_RELEASE_GATE_2026-10-25.md` |

**Note:** Full test run used `TEMP`/`TMP` on `D:\Temp` because the system drive was nearly full. Free space on `C:` before future builds.

## Play Console — What's new (ASO-focused)

Use in **Production → Release → Release notes**. Lead with tutor and study-plan keywords aligned with `docs/store/LISTING.md` (title: *Rivox: AI Tutor & Study Plan*).

**English (500 char cap; this block is ~480):**

```text
Your AI tutor got a clearer home: Today shows your next session first, Ask is one tap for chat and in-quiz help, Library holds your paths, and You keeps settings and history together.

New users try a short demo quiz right after onboarding so you feel the flow before you pick a goal.

Daily and practice quizzes now use a small banner at the bottom so questions and buttons stay easy to read. Mock exams, voice interview, and settings stay focused—no extra ads on those screens.

Bug fixes and smoother navigation throughout.
```

**Short variant (for experiments / custom listings, ~320 chars):**

```text
AI tutor update: Today, Ask, Library, and You tabs. Next session first on Home. Demo quiz after signup. Ask Rivox anything and quiz in chat. Bottom banner on daily quizzes only—mock and voice stay clean. Faster path to your study plan for IELTS, NEET, JEE, coding, and more.
```

### ASO checklist (manual, Play Console)

1. **Listing alignment:** First screenshot = chat tutor or Today with Next session; caption matches *AI tutor* / *study plan* (see `docs/store/LISTING.md`).
2. **Custom store listings:** Refresh copy for “IELTS preparation”, “NEET JEE practice”, “coding interview prep” with screenshot 1 matching intent.
3. **Keywords in release notes:** AI tutor, study plan, daily quiz, mock exam, voice interview, flashcards (natural sentences only—no keyword stuffing).
4. **Conversion:** Run one store listing experiment (icon vs first screenshot), 50/50, 7+ days.
5. **Data safety:** No change to on-device-only notification answers; re-affirm if you touch the form.

## What's new in build 23 (since build 22)

### Navigation and Home

- Four-tab shell: **Today**, **Ask**, **Library**, **You** (legacy `/chat` and `/history` redirect).
- Home prioritizes **Next session** and a single promotional banner slot.
- Session director folds a short AI study brief into Next session.

### Onboarding and trust

- After onboarding, users land in a **demo quiz** before choosing a long-term goal.
- Settings and support drop interstitial-style ads on trust surfaces.

### Quiz and ads

- **Bottom banner** on daily and standard quiz play/results; hidden for mock, voice, and interview modes.
- Results screen avoids duplicate inline native ads when the bottom banner is shown.

### Version

- In-app version string synced to **1.1.2** (`AppConstants.appVersion`).
