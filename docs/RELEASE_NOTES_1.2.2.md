# Rivox 1.2.2 (build 33)

**Release date:** 2026-11-28  
**Version:** 1.2.2  
**Version code:** 33 (the last upload was 27; builds 28 to 32 were local builds and were not uploaded)  
**Package:** `com.aiquiz.ai_quiz_app`

Upload this AAB to Play. This release removes the Ad check screen and all banner ads, fixes repeated daily quizzes, the empty daily learning pack and learning paths from chat, adds the free Resume Screener, and makes the knowledge graph learn from the articles and news shown to the learner. Release builds read their private settings from a local file that is not committed.

Build command:

```text
flutter build appbundle --release --dart-define-from-file=tool/.local_dart_defines.json
```

(upload keystore via `android/key.properties`)

**AAB:** `build/app/outputs/bundle/release/app-release.aab`, **102.4 MB** (107,357,042 bytes), built 2026-11-28, signed with the upload keystore (`jarsigner -verify`: jar verified). SHA-256: `2fa169f3ff8b48a4fd653d5459f1459d94ae8b16fce9adaeb84f3889f2012ccd`. Not uploaded from this session.

Build note: on the 8 GB build machine this build only completed with the Gradle heap lowered to 2816m and nothing else heavy running. With the 4096m setting and the local model server running, the Gradle daemon ran out of memory twice. The committed `android/gradle.properties` was restored to 4096m afterwards.

## Quality gate (2026-11-28)

| Check | Result |
|-------|--------|
| Focused `flutter test` (resume screener, path request, content themes, open article finder, question dedupe, quick question screen, quiz ads policy, knowledge graph, chat reply and chat service, design lint, Home redesign, navigation, app card glass) | 187 passed, 0 failed |
| Dart analyzer on the changed files | No errors |
| Full `flutter test` | Not run this cycle |
| `flutter analyze` on the whole project | Not run this cycle (too slow on the build machine) |
| Release AAB (build 33) | Built and signed; not installed or run |

Not tested on a physical device: the Resume Screener screens and its live AI review, the chat learning path button, the daily pack with live open sources, the notification quiz showing an earlier attempt, native ads on You and Settings, the knowledge graph build path (only its helpers have unit tests). The Resume Screener text is English only.

## Play Console, What's new (English, under 500 characters)

```text
New: Resume Screener. Paste or upload your resume to get a free rating out of 10, an ATS check, clear fixes and an improved version in a standard ATS template.

Better: daily quizzes no longer repeat, Today's learning pack draws on more open sources, chat can create learning paths, and quizzes now follow the articles and news you read.

Fixes: notification quizzes remember your answer.
```

(about 430 characters)

**Short variant (about 230 characters):**

```text
Free Resume Screener with a score out of 10, ATS check and an improved resume. No more repeated daily quizzes, more sources in your daily learning pack, and chat can create learning paths.
```

### Release checklist (manual, Play Console)

1. Upload the AAB to Production (or Internal testing first) and paste the English block above into the release notes.
2. **Ads:** banner ads are gone; only native ads remain (now also on You and Settings). The AdMob account was still waiting for approval (payment verification) at the last check, so production units may still answer "Account not approved yet" until Google approves it. Nothing in the app needs to change for that. The Ad check screen is removed, so there is no in-app diagnostic any more; use the AdMob console.
3. Data safety: the Resume Screener sends the pasted resume text to the AI provider the learner has selected (Built-in AI or their own provider) to produce the review and the improved resume. Nothing is stored on a Rivox server. Confirm this against your Data safety answers and the privacy policy before publishing, because a resume holds personal details.
4. Data safety: the daily pack now also requests public articles from Simple Wikipedia, Wikibooks, Wikiversity, arXiv, Europe PMC and Project Gutenberg, with the learner's topic as the search text. No account data is sent.
5. The knowledge graph now keeps short theme words from articles and news on the device only (file `content_themes_v1.json`, last 60 entries, 30 days). It is not uploaded.
6. Listing screenshots: consider adding a Resume Screener screenshot.
7. Other languages: new strings are English only in this build, so keep the release notes in English unless you translate them.
8. After upload, check Technical quality, App optimization for the new bundle (R8 settings unchanged, see `docs/R8_PLAY_OPTIMIZATION.md`).

## Changes since 1.2.1 (build 32)

- **Ads:** the Ad check screen, its route and Support tile are removed. Banner ads are removed everywhere; native ads stay and now also appear on the You screen and near the top of Settings. Mock, interview and multiplayer quizzes show no ads.
- **Daily quizzes:** generated questions are compared with recent ones (word overlap), repeats are replaced by one extra request, and a quiz never fails because of this check.
- **Chat learning paths:** a request such as "create a learning path for X" always gets an action button, a topic outside the learner's goal asks "Create anyway?" instead of refusing (organisation and domain goals keep the hard stop), and a generation that hangs for more than 10 minutes no longer blocks later ones. This was reasoned from the code and not reproduced on a device.
- **Today's learning pack:** after about a week a narrow goal ran out of fresh articles because the last 14 were excluded. It now retries without the exclusions, then on the goal itself, so a repeat is shown instead of an error.
- **Open sources:** the pack takes turns by day between Wikipedia, Simple Wikipedia, Wikibooks, Wikiversity and, when the topic fits, arXiv, Europe PMC and Project Gutenberg. DOAJ and Crossref are not used because they link to publisher sites the in-app reader cannot open.
- **Resume Screener (free):** paste text or pick a txt, md or pdf file. Six weighted parts give a rating out of 10 with strict caps (a 10 needs every part at 9.5 or higher and nothing left to fix). A measured ATS check covers contact details, headings, length, bullets, action verbs, numbers, layout, dates and role keywords, and ends with a conclusion and the top three fixes. An improved resume is written in a common ATS template without inventing facts (missing numbers show as "[add number]"). The measured checks still run offline when AI is unavailable. Reachable from the career card on Home and from chat.
- **Knowledge graph:** it now reads the themes of the daily article, the video title and the news headline, and uses them for daily quizzes, module quizzes and the daily pack. Near-duplicate topics are merged, topics left unpractised for a week rank higher, a finished quiz shows up straight away, and wrong answers point to their quiz topic.
- **Notification quiz:** opened from the bell list, it shows the earlier answer and result and cannot be answered twice.
