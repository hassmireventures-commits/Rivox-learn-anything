# Rivox 1.2.0 (build 27)

**Release date:** 2026-11-09  
**Version:** 1.2.0  
**Version code:** 27 (build 26 was a local build only and was not uploaded; use 27)  
**Package:** `com.aiquiz.ai_quiz_app`

Upload this AAB to Play after 1.1.2 (build 25). This is a visual and quality release: the Material 3 redesign with a colour palette chooser, a set of bug fixes, and a smaller download. Release builds read their private settings from a local file that is not committed.

Build command:

```text
flutter build appbundle --release --dart-define-from-file=tool/.local_dart_defines.json
```

(upload keystore via `android/key.properties`)

**AAB:** `build/app/outputs/bundle/release/app-release.aab`, **101.7 MB** (106,637,289 bytes), built 2026-11-09, signed with the upload keystore (`jarsigner -verify`: jar verified), notification test buttons not compiled in. SHA-256: `d65894a6a8759b3a3aab2889a4fcc8c682b82c0be3bf5251b323a8124a82d552`. Not uploaded from this session.

## Quality gate (2026-11-08)

| Check | Result |
|-------|--------|
| `dart run tool/check_release_hygiene.dart` | Passed |
| `flutter analyze` | 1 info (deprecated `encryptedSharedPreferences` flag, kept on purpose), 0 errors |
| `flutter test` | 729 passed, 12 golden tests skipped on Windows (one version-constant test was updated for 1.2.0 after the full run, then re-run and passed) |
| Release split APKs | Built; installed and checked on an x86_64 emulator only |
| EGM review of the palette feature | Approved with conditions, conditions closed (`docs/designs/rivox_palette_review/verdict.md`) |

Not tested on a physical device. Not covered by automated tests: backup round trip of the palette, a recolour sweep of every screen, Fuchsia in dark mode by eye.

## Play Console, What's new (English, under 500 characters)

```text
A fresh Material 3 look with a coloured top bar, and a new colour palette chooser in Settings: Indigo, Blue, Sky, Violet, Fuchsia, Teal or Graphite.

New "Did you know": a short fresh fact about what you are learning, once a day (not a reminder). The daily quick question now shows its answer options right on the buttons. Turn any notification off in Settings, Set reminder.

Fixes: links, learning paths, banner ads, notifications. Smaller download.
```

(about 440 characters)

**Short variant (custom listings or experiments, about 260 characters):**

```text
New look with Material 3 and a colour palette chooser: Indigo, Blue, Sky, Violet, Fuchsia, Teal, Graphite. Cleaner Ask Rivox, neater buttons, fixes for links and learning paths, and a smaller app.
```

### Release checklist (manual, Play Console)

1. Upload the AAB to Production (or Internal testing first), paste the English block above into the release notes.
2. Other languages: the in-app palette names and hint are English only in this build, so keep the release notes in English unless you translate them.
3. Listing screenshots: the app now has a coloured top bar and indigo theme; refresh at least the first two screenshots (Today and Ask) and the feature graphic if they still show the old green look.
4. Data safety: no change. The palette choice is stored on the device only.
5. After upload, check Technical quality, App optimization, for the new bundle (R8 settings unchanged, see `docs/R8_PLAY_OPTIMIZATION.md`).

## Highlights since 1.1.2 (build 25)

### Design

- Material 3 colour roles generated from a brand seed (Indigo by default); coloured top bar on every main screen; the old fixed green and purple brand colours were removed.
- A small design system (tokens, shared alerts, badges, tonal icons) based on the reference shadcn/ui system, with a lint that stops new hard-coded colours. See `docs/DESIGN_SYSTEM.md`.
- Ask Rivox opens inside the same top bar as Home, with only a short title, to leave room for the conversation.
- Button sizes and text alignment fixed (for example the Open externally button no longer inflates).
- Icons audited and updated to current Material icons.

### Colour palette chooser

- Settings, App, Appearance: seven palettes from the design system, applied to the whole app in light and dark, remembered across launches, included in settings backup. Spec: `docs/designs/rivox_palette_picker.md`.
- Not recoloured: the Android home-screen streak widget, the launcher icon and logo, status colours (success, warning, error, info).

### Notifications and ads (build 27)

- **New: Did you know.** A one-line fact (a definition or key idea, never a reminder) about your goal, recent quizzes and weak topics, a new one each day, written ahead of time by the AI (one small call fills several days; it does not use your quiz quota) and never repeated. Tapping it opens Ask Rivox with a follow-up ready. Off switch: Settings, Study habits, Set reminder, Did you know (default on, 5 PM, time adjustable).
- **Daily quick question (answered inside the notification):** the buttons now show the option text (`A) Oxygen`) instead of bare letters, the question is the title and the options are in the text, and the expanded view lists them in full. Switch: Set reminder, Daily quick question.
- **Daily quiz ready** notification now has its own switch (Set reminder, Daily quiz ready).
- **Fixed: notifications could never appear for most people.** Android asks for notification permission, but only the daily-reminder switch ever asked, so the default-on quiz and question notifications were silently dropped. The app now asks once on first Home visit, and each notification switch asks when turned on.
- **Fixed: tapping a notification with the app closed opened Home, not the quiz.** The launch tap is now handled.
- Notification sounds and icons are protected from the resource shrinker in release builds (`res/raw/keep.xml`).
- **Banner ads:** now the compact 320x50 banner instead of the adaptive banner (up to 15% of screen height). A banner that loads but never draws (the empty grey strip) is dropped and re-requested up to twice, then hidden.

### Bug fixes

- Every `learnanything://` link opened "Page not found"; they now open the right screen.
- "Generate a learning path" from a path did nothing; it now starts generation.
- Possible crash after leaving a screen mid-operation (six places) fixed.
- Voice interview hub and interview drill no longer crash in debug builds.
- Deprecated radio controls in the alarm sound sheet replaced.

### Size and code health

- About 2,400 lines and 15 unused files removed; arm64 release APK 3.4 MB smaller (-6.7%) than build 25. Details and safety notes: `docs/CLEANUP_2026-11-08.md`.

### Known issues

- Not verified: answering the quick question with the app fully closed on a real phone release build. On the debug emulator the app took about 30 seconds to start and Android killed it before it answered; the open-app path works. Please test on a device.
- The blank banner strip is fixed by detecting a missing impression; this was not reproduced with live ads.
- The new notification screens use English text (not translated).

- Palette names and hint are English in other languages for now.
- Some error messages are text only, and the exam timer shows urgency by colour only (backlog).
- Going from a deep link to the root page and then to a tab can leave tabs blank until restart (pre-existing, not new).

### Version

- `pubspec.yaml`: **1.2.0+26**; `AppConstants.appVersion`: `1.2.0`.
