# Rivox 1.2.1 (build 32)

**Release date:** 2026-11-21  
**Version:** 1.2.1  
**Version code:** 32 (builds 28 to 31 were local APK builds for testing and were not uploaded; the last upload was 27)  
**Package:** `com.aiquiz.ai_quiz_app`

Upload this AAB to Play after 1.2.0 (build 27). This release is the Home redesign ("Rivox Future"), a news notification, a daily quiz pool that stops repeats, a notification list on the bell, in-app news, and a set of fixes. Release builds read their private settings from a local file that is not committed.

Build command:

```text
flutter build appbundle --release --dart-define-from-file=tool/.local_dart_defines.json
```

(upload keystore via `android/key.properties`)

**AAB:** `build/app/outputs/bundle/release/app-release.aab`, **102.1 MB** (107,011,872 bytes), built 2026-11-21, signed with the upload keystore (`jarsigner -verify`: jar verified). SHA-256: `e376cf9fb0ee2a3b4476baa114c32e1188b720a99dff204e8302517e2a6fb0a2`. Not uploaded from this session.

## Quality gate (2026-11-21)

| Check | Result |
|-------|--------|
| `flutter test` | 820 passed, 12 golden tests skipped on Windows, 0 failed (run before the AAB build) |
| `dart analyze` on the changed folders (shared, quiz, dashboard, support, ad service) | No issues |
| `flutter analyze` on the whole project | Not completed this cycle (too slow on the build machine); the earlier whole-project run was clean apart from the intentional `encryptedSharedPreferences` info |
| Release split APKs (build 31, same code except the items marked in the log) | Built; the Ad check was run on a real phone |
| Release AAB (build 32) | Built and signed; not installed or run |

Not tested on a physical device: the new card look on Quiz, Results, Settings and Create quiz (covered by contrast and accessibility tests only), the in-app news page with Google News links, the banner under the native ad, answering the quick question with the app closed. Notification test buttons are only compiled in with a debug build or the `RIVOX_NOTIF_TEST` define, which the release defines file does not set.

## Play Console, What's new (English, under 500 characters)

```text
A new look: a gradient home screen with your next session, progress and quiz of the day, plus a colour palette chooser.

New: "In the news", one real headline about what you are learning, in two lines, opening inside the app. Your notification quizzes are saved under the bell. Daily quizzes no longer repeat.

Fixes: the Start button, the top bar, notifications and the quick question.
```

(about 420 characters)

**Short variant (about 240 characters):**

```text
New Home design, a daily news headline about your topics that opens in the app, notification quizzes saved under the bell, no more repeated daily quizzes, and a colour palette chooser.
```

### Release checklist (manual, Play Console)

1. Upload the AAB to Production (or Internal testing first) and paste the English block above into the release notes.
2. **Ads:** the AdMob account was still waiting for approval when this was built (payment verification pending). Until Google approves it, every production ad unit answers "Account not approved yet" and no ad shows, in this build or any other. Nothing in the app needs to change for that. After approval, open Support, Ad check, Run ad check: the production rows should turn green.
3. Data safety: the news notification fetches public headlines (Google News search) for the learner's topics. No account data is sent, and the topic text is the only thing in the request. Confirm this against your Data safety answers before publishing.
4. Notification permission, background tasks: the news and fact checks run in the background every few hours.
5. Listing screenshots: the Home screen looks different now; refresh the first screenshot (Today) and the feature graphic if they still show the 1.2.0 look.
6. Other languages: new strings are English only in this build, so keep the release notes in English unless you translate them.
7. After upload, check Technical quality, App optimization for the new bundle (R8 settings unchanged, see `docs/R8_PLAY_OPTIMIZATION.md`).

## Highlights since 1.2.0 (build 27)

### Design ("Rivox Future")

- **Home:** a gradient header that stays fixed while the page scrolls, with the app logo, the AI status and a bell with an unread count; a glass "Next session" card (a note about your topic, Start, a link to your path); a progress card (streak, level, study time, weekly points, every part tappable); Quiz of the day with View all; a floating bottom navigation. Works in light and dark mode and with every colour palette.
- **Next session card:** the text now uses the full width of the card; the goal illustration sits faintly behind it. The line above Start is an AI note written about your current topics only. Start opens the quiz maker on your topic. Suggestions from old subjects are replaced by your current goal.
- **Cards:** every card in the app now uses the glass look by default (cards with their own warning or status colour keep it). A new design system and rollout plan are in `docs/DESIGN_SYSTEM_FUTURE.md`.
- **Top bars:** the big faint R is gone; the small mark is the Rivox logo.
- **Settings:** the extra "All settings" button was removed; Study, Account and AI cover every setting.

### Notifications

- **In the news (new):** one real, fresh headline a day about your topics, in two lines (headline, then source and age). It opens inside the app, never in the browser. No repeats, and nothing is sent when there is no fresh story. Switch and time: Set reminder, In the news (default on, 9 AM).
- **Bell list (new):** quiz notifications, facts and news are saved under the bell with an unread count. A saved notification quiz can be answered in the app.
- **Quick question:** tapping the notification itself now opens the question in the app, so it no longer disappears when the notification sits below others; the answer buttons still work from the notification.
- Test buttons for notifications are not compiled into release builds.

### Daily quizzes

- A pool of three quizzes is written ahead in the background. Topics come from your knowledge graph with a 14-day cooldown, and recent questions are passed to the AI as "already asked". Claiming one starts the next. Sharing quizzes between learners is not built (it needs a server and moderation).

### Ads

- The bottom banner is removed from the quiz screen (it covered the quiz and often showed nothing). A banner now appears under the native ad on Home and on the results screen, and takes no room when there is no ad.
- Support: "Watch Sponsored Video" now works (it did nothing before) and replaces Donate / Buy me a coffee. It shows the standard interstitial first, then the rewarded ad.
- Watch ad for more generations and chat messages: the failure message now includes the ads service's code, and says plainly when ads are not available yet.
- **Ad check (new, Support):** requests each ad format with your production unit and with Google's test unit and shows the exact answer. Use it to find out why an ad does not show.
- Ads start-up no longer waits for the learning-fact step.

### Bug fixes

- The Home Start button no longer fails with "topic irrelevant".
- The Home note above Start no longer talks about an old subject.
- The Home header stays fixed instead of scrolling away.
- Notification permission is asked once, and each notification switch asks when turned on.

### Known issues

- **No ads yet:** blocked by the AdMob account approval, see the checklist. Not an app fault: Google's own test ads load in the app.
- Not tested on a physical device in this session apart from the Ad check run: the new card look on Quiz, Results, Settings and Create quiz (checked by automated contrast and accessibility tests, not by eye), the in-app news page with Google News links, and answering the quick question with the app closed.
- Some new text (Next session, news, notifications, Ad check) is English only.
- Palette names and hint are English in other languages for now.

### Version

- `pubspec.yaml`: **1.2.1+32**; `AppConstants.appVersion`: `1.2.1`.
