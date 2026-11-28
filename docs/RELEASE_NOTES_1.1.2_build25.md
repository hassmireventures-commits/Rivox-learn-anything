# Rivox 1.1.2 (build 25)

**Release date:** 2026-10-31  
**Version:** 1.1.2  
**Version code:** 25  
**Package:** `com.aiquiz.ai_quiz_app`

Upload this AAB to Play after build 24 (split APK test) or earlier store builds. Built-in AI and Whisper keys are compiled via `tool/.local_dart_defines.json` (not committed).

Build command:

```text
flutter build appbundle --release --dart-define-from-file=tool/.local_dart_defines.json
```

(upload keystore via `android/key.properties`)

**AAB:** `build/app/outputs/bundle/release/app-release.aab`, **104.4 MB**, built 2026-10-31. Signed with upload keystore via `android/key.properties`. SHA-256: `7ee75d780d41b0e8004372df2a51c22003bf4972886ddf27b087db676d98e21`.

## Quality gate (2026-10-31)

| Check | Result |
|-------|--------|
| `dart run tool/check_release_hygiene.dart` | Passed |
| `flutter analyze --no-fatal-infos` | 12 info, 0 errors |
| `flutter test` | 403 passed, 2 skipped |

## Play Console — What's new (English, ~480 chars)

```text
Smoother start: onboarding goes straight to your study home—no app-trivia demo quiz. Ask Rivox focuses on your goal, not how the app works.

Fixes blank tabs after reset or switching goals (exam prep ↔ new role). Career voice interview opens the full hub; Today shows mock exam or voice practice by goal.

Daily quiz banner and results ads behave better; notifications open the right quiz or Ask prompt. Learner graph improves quiz and daily topic picks. Bug fixes throughout.
```

## Highlights since build 23–24

### Onboarding and Ask

- Removed mandatory first-run demo quiz about Rivox; welcome lands on Today.
- Chat no longer leads with app-feature trivia; demo sessions excluded from chat history context.
- Home chat intro uses a goal-based starter prompt.

### Shell and goals

- Goal save/switch refocuses Today with `go('/dashboard')` to prevent blank tab bodies after reset + career switch.
- Shell tab layout and personalization fallbacks hardened for exam and career modes.

### Career and exam

- Voice interview route → full hub (drills + grounded quiz); spoken practice on its own route.
- Today shortcuts: Quick Quiz (learning), mock exam (exam prep), voice interview (career).

### Learning and quality

- Local learner knowledge graph v1 for quiz/path/daily topic context.
- Daily pack quality gates, quiz ads, QOTD notification routing, and related fixes from 2026-10-31 logs.

### Version

- `pubspec.yaml`: **1.1.2+25**
