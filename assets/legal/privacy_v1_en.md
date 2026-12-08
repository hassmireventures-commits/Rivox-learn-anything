# Privacy Policy

**Last updated:** December 8, 2026

Rivox ("the App") is published by Hassmire Ventures. This Privacy Policy explains how the App handles information when you use it.

## 1. Our approach

The App is designed as a local-first learning tool. You can use Rivox offline without creating an account. If you choose to sign in with Google or email and password (powered by Firebase Authentication), the App optionally syncs your lightweight account profile, preferences, and learning goals so you can restore them across devices.

## 2. Information stored on your device and synced to your account

The following stays on your device unless you choose to export or share it:

- Your name, learning preferences (goals, topics, reminders), and app settings
- Quiz history, flashcards, learning paths, progress, chat history, and uploaded library documents or resumes
- API keys you enter for AI providers (stored in platform secure storage; never uploaded)
- Optional analytics opt-in state

If you sign in, the App stores a compact record under your user ID in Cloud Firestore (`users/{uid}`) containing:

- Account details: user ID, email address, display name, sign-in provider, creation/last-login timestamps, and app version
- Preferences: display name, preferred language, session-pacing preference, and layout preference
- Active and secondary learning goals: goal mode, goal context (exam or role), topic list, daily minutes target, exam date/type, and role seniority
- Sync timestamp (`updatedAt`)

Passwords, AI provider API keys, quizzes, flashcards, chat logs, and uploaded resumes or library files are **not** stored in this cloud sync record.

## 3. Information sent to AI providers

When you generate quizzes, learning paths, or other AI features, the App sends prompts and related learning context directly from your device to the AI provider you selected (such as OpenAI, Google Gemini, Anthropic, or others).

- We do not route this data through our servers.
- The provider's privacy policy and terms govern their handling of that data.
- You control which provider is used and can remove API keys at any time.

Built-in AI and some supporting features use NVIDIA AI services (NVIDIA API catalog), sent directly from your device, whichever provider you selected for generation:

- **Chat safety check:** each chat message is screened by an NVIDIA safety model before a reply is written.
- **Library search:** if you allowed library content to be sent to AI providers, excerpts of your uploaded documents are converted to search vectors by NVIDIA. The vectors are stored only on your device.
- **Photos and scans:** a photo you choose to ask about in chat is sent to NVIDIA to be read. A camera scan is read on your device first and is sent to NVIDIA only if the on-device result is unclear and you allowed library content to be sent to AI providers.
- **Voice input:** recordings you make for voice answers or voice questions are sent to NVIDIA for transcription.

We do not keep copies of photos, recordings, or text on our servers. NVIDIA's terms and privacy policy govern their handling.

## 4. What we do not collect

We do not collect phone numbers, government IDs, payment card numbers, precise location, or device contacts. We do not store your passwords or AI provider API keys on our servers. Photos and voice recordings you choose to send are processed as described in section 3 and are not stored by us. Email addresses and display names are collected only if you choose to sign in for account and goal sync.

## 5. Optional analytics

If you enable "Help improve Rivox" in Settings, anonymized usage events may be sent to help us improve the App. This is opt-in. No API keys or quiz content are included.

## 6. Advertising

If ads are shown in the App, third-party ad networks may collect device identifiers per their policies and consent flows (for example, Google UMP / AdMob).

Our website (https://learn-anything-43970.web.app) uses Google AdSense to show ads. AdSense may use cookies or similar technologies to serve and measure ads. See Google’s advertising policies (https://policies.google.com/technologies/ads) for details. You can manage ad personalization in your Google account settings where available.

## 7. Third-party services

The App may link to external websites (documentation, provider consoles, YouTube). We are not responsible for third-party privacy practices.

## 8. Children's privacy

The App is not directed at children under 13. We do not knowingly collect personal information from children.

## 9. Data retention and deletion

Local study data remains on your device until you delete it or use "Reset app" in Settings. Uninstalling the App removes local data subject to your device behaviour.

If you signed in, your account and synced goal record remain until you delete them:

- **In the App:** Open **Settings > Account & Goal Sync > Delete account & cloud data** to permanently delete your `users/{uid}` cloud record, any associated backup metadata, and your Firebase Authentication account.
- **By request / web guide:** Visit https://learn-anything-43970.web.app/delete-account or email **hassmireventures@gmail.com** from your account email address to request deletion.

## 10. Security

API keys are stored using platform secure storage. No method of storage is 100% secure; you are responsible for safeguarding your device and keys.

## 11. Changes

We may update this policy. Material changes will be reflected in the in-app document version and "Last updated" date.

## 12. Contact

**Publisher:** Hassmire Ventures  
**Support / privacy questions:** hassmireventures@gmail.com  
**Website:** https://learn-anything-43970.web.app  
**Google Play:** https://play.google.com/store/apps/details?id=com.aiquiz.ai_quiz_app
