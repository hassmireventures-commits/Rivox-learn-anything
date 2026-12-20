# Features Log

## 2026-12-16 - Instant Scan-to-Quiz Lens fast-path and Visual Concept Mastery Map

- **Type:** feature
- **Area:** library, quiz, knowledge graph, dashboard, ux
- **Files:** `lib/features/library/presentation/scan_to_quiz_contract.dart`, `lib/features/library/presentation/camera_scan_screen.dart`, `lib/features/library/presentation/my_library_screen.dart`, `lib/features/quiz/presentation/create_quiz_screen.dart`, `lib/features/dashboard/presentation/home_ask_shortcuts.dart`, `lib/features/chat/presentation/chat_screen.dart`, `lib/core/router/app_router.dart`, `lib/core/knowledge_graph/concept_mastery_map.dart`, `lib/core/providers/app_providers.dart`, `lib/shared/widgets/dashboard/concept_mastery_map_view.dart`, `lib/features/dashboard/presentation/home_progress_sheet.dart`, `lib/features/dashboard/presentation/insights_expand_sheet.dart`, `lib/features/shell/presentation/you_screen.dart`, `lib/features/dashboard/presentation/dashboard_screen.dart`, `test/scan_to_quiz_test.dart`, `test/concept_mastery_map_test.dart`
- **Problem / Goal:** Scanning notes previously required full Library ingestion before generating a quiz, and the local `LearnerMemorySnapshot` (B62) was only used inside prompts rather than surfaced visually to learners.
- **Solution:** Added `instantQuizMode` (`?instantQuiz=1`), `ScanToQuizContract` (`quiz:` prefix and local topic derivation), and a "Generate quiz now" fast-path in `CameraScanScreen` (reusing `OcrService` and `CloudOcrService`) wired to `CreateQuizScreen` (`groundingText`, `generationMode: 'grounded'`) with entry points in My Library, Create Quiz, Home shortcuts, and Ask, while preserving the multi-page "Add to Library" flow. Built `ConceptMasteryMap` and Material 3 `ConceptMasterySummaryCard` / `ConceptMasteryExplorerSheet` backed purely by local `LearnerMemoryService.compute()` (zero AI/network calls), grouping topics into Mastered (>= 80%), Developing (50-79%), and Focus needed (< 50% or frequently missed), showing connected Library source counts, and adding one-tap "Practise weak topic" CTAs in Progress, Insights, and You.
- **Regression risks:** Live camera capture, ML Kit / NVIDIA OCR extraction, and physical-device quiz generation from scanned pages remain unverified on hardware; `pubspec.yaml` version and Play Store listing remain untouched.
- **Verified:** Scoped `flutter analyze --no-fatal-infos --no-pub` on all 16 modified/added Dart files (`No issues found!`); `flutter test --no-pub` across `design_system_lint_test.dart`, `scan_to_quiz_test.dart`, `concept_mastery_map_test.dart`, `learner_memory_service_test.dart`, `learner_knowledge_graph_test.dart`, `widget_test.dart`, `navigation/deep_link_test.dart`, `ui_invariants/screens/home_redesign_test.dart`, `ui_invariants/screens/design_system_components_test.dart` (114/114 passed) and `chat_composer_toolbar_test.dart`, `dashboard_section_planner_test.dart`, `home_banner_slot_test.dart`, `home_goal_practice_test.dart` (11/11 passed); `dart run tool/check_release_hygiene.dart` passed.

## 2026-12-08 - Lightweight account and goal cloud sync (`users/{uid}`, B92)

- **Type:** feature
- **Area:** accounts, goals, onboarding, settings, compliance
- **Files:** `firestore.rules`, `lib/data/remote/backup/lightweight_cloud_sync_service.dart`, `lib/core/providers/backup_providers.dart`, `lib/core/providers/app_providers.dart`, `lib/core/services/app_bootstrap.dart`, `lib/core/services/exam_plan_sync.dart`, `lib/data/local/repositories/learner_repository.dart`, `lib/data/local/repositories/profile_repository.dart`, `lib/features/onboarding/presentation/welcome_screen.dart`, `lib/features/settings/presentation/account_sync_settings_card.dart`, `lib/features/settings/presentation/settings_hub.dart`, `lib/features/settings/presentation/settings_screen.dart`, `lib/l10n/*.arb`, `lib/l10n/app_localizations*.dart`, `assets/legal/privacy_v1_en.md`, `assets/legal/legal_manifest.json`, `hosting/privacy/index.html`, `hosting/delete-account/index.html`, `hosting/sitemap.xml`, `test/data/remote/backup/lightweight_cloud_sync_service_test.dart`, `test/features/account_goal_sync_ui_test.dart`, `docs/BACKLOG.md`, `docs/PROJECT_LOG.md`
- **Problem / Goal:** Onboarding offered Google and email sign-in while `kCloudBackupEnabled` remained `false`, leaving signed-in learners with no visible sync or cross-device benefit and no in-app/web account deletion flow.
- **Solution:** Added `LightweightCloudSyncService` to store and sync a compact `users/{uid}` Firestore document (`account`, `preferences`, `activeGoal`, `secondaryGoals`, `syncMeta`) without passwords, AI keys, or uploaded library files; wired non-blocking auto-sync into `LearnerRepository` and `ProfileRepository` with local `pendingSync` retry flushed on startup; added a one-tap **Restore saved profile & goals** flow in `WelcomeScreen` (running syllabus/career-skill bootstrap before entering Home); added an always-visible **Account & Goal Sync** card in Settings (`AccountSyncSettingsCard`) supporting sign-in, remote restore/keep-local choice, status/last-synced display, manual **Sync now**, sign-out, and **Delete account & cloud data** (with `requires-recent-login` handling); made full app reset always sign out and clear local sync state; updated `firestore.rules`, localisations, Privacy Policy (`assets/legal/privacy_v1_en.md` and `hosting/privacy/index.html`), and added `hosting/delete-account/index.html`.
- **Regression risks:** Live Firebase Firestore/Auth/Storage behaviour requires `firebase deploy --only firestore:rules,hosting` and on-device testing on a Play-signed install; Play Console Data safety and Account Deletion URL must be updated before shipping `1.4.0`.
- **Verified:** `flutter analyze`, `dart analyze lib/l10n`, `flutter test`, and `dart run tool/check_release_hygiene.dart`.

## 2026-10-31 — Learner Knowledge Graph (local v1)

- **Type:** feature
- **Area:** ai, learn, quiz, daily content
- **Files:** `lib/core/knowledge_graph/**`, `lib/core/providers/app_providers.dart`, `lib/core/providers/home_refresh.dart`, `lib/data/remote/ai/learning_orchestrator.dart`, `lib/data/remote/ai/path_prompt_builder.dart`, `lib/core/services/daily_content_service.dart`, `lib/core/services/background_daily_tasks.dart`, `lib/data/local/repositories/quiz_repository.dart`, `lib/data/local/repositories/knowledge_repository.dart`, `test/learner_knowledge_graph_test.dart`, `docs/ENGINEERING_CONTRACTS.md`, `docs/BACKLOG.md`
- **Problem / Goal:** Quiz, path, and daily generation used fragmented signals (weak topics, goal rotation, RAG) with no shared view of active path module, library overlap, or recent quiz/daily dedupe.
- **Solution:** Added client-only `LearnerKnowledgeGraphService` that composes goals, path position, `TopicNode` weakness, library vector overlap, wrong-answer hints, and recent quiz/daily topics into a ranked snapshot + token-budgeted `promptBlock`. Wired in parallel with RAG/open knowledge for quiz and path; daily pack uses validated `pickTopicForDailyPack()` plus optional lightweight RAG. In-memory cache with invalidation on home refresh and library ingest.
- **Regression risks:** Extra parallel work must stay bounded (cache TTL ~7 min); graph block capped ~3600 chars; stricter daily validation may fall back more often (existing fallbacks unchanged); goal-less users still bypass graph (empty snapshot).
- **Verified:** `flutter test test/learner_knowledge_graph_test.dart`; analyzer on touched Dart files.

## 2026-10-16 - Several quiz types, past learning by goal, and one ad reminder

- **Type:** feature
- **Area:** quiz, learn, history, home, settings
- **Files:** `lib/features/quiz/presentation/create_quiz_screen.dart`, `lib/data/remote/ai/prompt_builder.dart`, `lib/data/remote/ai/quiz_json_parser.dart`, `lib/core/services/learning_archive.dart`, `lib/data/local/models/quiz_session.dart`, `lib/data/local/models/learning_path.dart`, `lib/data/local/isar_service.dart`, `lib/data/local/repositories/learner_repository.dart`, `lib/data/local/repositories/quiz_repository.dart`, `lib/features/settings/presentation/settings_screen.dart`, `lib/features/history/presentation/history_screen.dart`, `lib/features/learn/presentation/learn_screen.dart`, `lib/shared/widgets/generation_limit_reminder.dart`, `lib/core/services/daily_content_scheduler.dart`, `docs/reviews/COMPETITOR_ANALYSIS_2026-10-12.md`
- **Problem / Goal:** Create Quiz allowed one type at a time. A learning reset deleted quizzes and paths, and Today's study could still describe the old goal. When Built-in generations were used up, nothing on Home said an ad would add one. NotebookLM belongs in the competitor note.
- **Solution:** MCQ, True / False, and Fill in Blank can be on together. Mixed turns all three on, and the last remaining type stays on. Two types generate only those two. All three still send mixed. Changing the main goal, or resetting learning, stamps quizzes and paths with the old goal title and keeps them. History and Learn show the current goal first, then Past learning groups. The daily pack, the AI brief cache, and learner memory are cleared so today's study is for the new goal. Isar schema is version 4. Home shows one dialog per cold start when Built-in generations remaining are 0: Watch ad or Not now. An own API key skips it. The competitor note records that NotebookLM wins on a source notebook, citations, and audio overviews. A citation notebook is not built.
- **Regression risks:** A full app reset still deletes quizzes and paths. Learning reset no longer does. Questions stay so an old quiz can open. An archived path leaves the active list. Nullable archive titles on existing installs stay empty, so those rows remain current. Not now hides the ad reminder until the next cold start. There is no extra card on Home.
- **Verified:** Analyzer on Create Quiz, Learn, History, the archive service, and the reminder. Isar codegen wrote the new field. Not checked on a phone.

## 2026-10-13 - Spoken practice call, a locked written test, and a quieter chat bar

- **Type:** feature
- **Area:** career, chat, learn, home
- **Files:** `lib/features/career/presentation/spoken_practice_screen.dart`, `lib/core/services/screen_secure.dart`, `android/app/src/main/kotlin/com/aiquiz/ai_quiz_app/MainActivity.kt`, `lib/features/chat/presentation/chat_composer_toolbar.dart`, `lib/features/learn/presentation/learn_screen.dart`, `lib/features/career/presentation/skill_matrix_screen.dart`, `lib/features/dashboard/presentation/dashboard_screen.dart`, `lib/core/router/app_router.dart`, `lib/core/services/learner_memory.dart`, `docs/reviews/COMPETITOR_ANALYSIS_2026-10-12.md`
- **Problem / Goal:** Interview drill and Voice interview sat on the skill matrix. The interview only produced a quiz. Chat showed every tool at once.
- **Solution:** Interview drill is removed. Voice interview is a short call: the tutor speaks first, the learner answers up to four times, and the end card stores one next step in learner memory. A Written tab generates a short test, offers Continue in background, and blocks screenshots and copying while that tab is open. If no resume is saved, the call asks for one and allows a skip. Learn puts one Voice interview button after the path. Home puts Voice interview and the skill matrix side by side under the readiness percent. The chat bar stays a plus and Send until the plus opens microphone, Quiz me, Live, camera, file, gallery, and scan. Live opens the call. Friends, certificates, full courses, and offline speech stay in the competitor note.
- **Regression risks:** Old interview-drill links open the voice interview. The skill matrix is only the skill grid. Screenshots of the Written tab come out blank on Android; other screens stay normal. The plus starts collapsed, so camera and file are one tap away.
- **Verified:** Analyzer on the new screen, chat, Learn, Home, and the skill matrix. Composer widget tests passed. Not checked on a phone.

## 2026-10-13 - Chat is the front door, with a live spoken turn

- **Type:** feature
- **Area:** chat, voice
- **Files:** `lib/features/chat/presentation/chat_screen.dart`, `lib/features/chat/presentation/chat_composer_toolbar.dart`, `lib/data/remote/ai/chat_service.dart`, `lib/core/personalization/learning_domain.dart`, `test/chat_composer_toolbar_test.dart`, `test/learning_context_test.dart`
- **Problem / Goal:** Chat could already propose quizzes, paths, and edits, but the empty screen still read like a follow-up box, and there was no spoken back-and-forth.
- **Solution:** The empty chat says Rivox can quiz, plan, fix a lesson, or open a screen. The Live button listens, sends that sentence when tapped again, reads the reply aloud, then listens for the next sentence. Camera, file, the microphone, Quiz me, and Send stay on the bar. "Start a voice interview" opens the interview. Career chat offers that starter.
- **Regression risks:** The microphone still types into the field and does not send. Live does not run while a reply is in flight. Stopping a reply ends the live session. Speech recognition has to be available or Live says so.
- **Verified:** `flutter test test/chat_composer_toolbar_test.dart` and analyzer on the touched files. Not checked on a device.

## 2026-10-12 - Chat can edit the career skill matrix

- **Type:** feature
- **Area:** chat, career
- **Files:** `lib/core/services/agentic/skill_matrix_editor.dart`, `lib/data/local/repositories/goal_progress_repository.dart`, `lib/data/remote/ai/chat_service.dart`, `lib/data/remote/ai/chat_reply_result.dart`, `lib/features/chat/presentation/chat_screen.dart`, `test/skill_matrix_editor_test.dart`, `docs/BACKLOG.md`
- **Problem / Goal:** Chat could correct an exam syllabus, and the career skill matrix was still a list the learner could not correct from the conversation.
- **Solution:** When a skill matrix exists, chat can add, remove, rename, or reorder up to six skills. A new skill can be technical, behavioral, tool, or domain. The change is applied with the reply and can be undone, including after a restart. A rename keeps the current level and the role. The last skill cannot be removed. On an org or domain goal, a new or renamed title has to pass the goal check. The exam syllabus is left alone.
- **Regression risks:** Syllabus edits and path edits keep their own snapshots. A skill edit does nothing when there is no matrix. Weights are scaled back to 1 after an add or remove.
- **Verified:** `flutter test test/skill_matrix_editor_test.dart` and analyzer on the touched files. Not checked on a device.

## 2026-10-12 - Chat can edit the exam syllabus

- **Type:** feature
- **Area:** chat, exam
- **Files:** `lib/core/services/agentic/syllabus_editor.dart`, `lib/data/local/repositories/goal_progress_repository.dart`, `lib/data/remote/ai/chat_service.dart`, `lib/data/remote/ai/chat_reply_result.dart`, `lib/features/chat/presentation/chat_screen.dart`, `lib/core/providers/app_providers.dart`, `test/syllabus_editor_test.dart`, `docs/BACKLOG.md`
- **Problem / Goal:** Chat could change a learning path, and the exam syllabus was still a list the learner could not correct from the conversation.
- **Solution:** When an exam syllabus exists, chat can add, remove, rename, or reorder up to six units. The change is applied with the reply and can be undone, including after a restart. A rename keeps that unit's mastery. The last unit cannot be removed. On an org or domain goal, a new or renamed title has to pass the goal check, so a person-name unit is refused. The career skill matrix is unchanged.
- **Regression risks:** Path edits still use their own snapshot. A syllabus edit does nothing when there is no syllabus. Weights are scaled back to 1 after an add or remove.
- **Verified:** `flutter test test/syllabus_editor_test.dart` and analyzer on the touched files. Not checked on a device.

## 2026-10-12 - Weekly XP against your own last four weeks

- **Type:** feature
- **Area:** home, gamification
- **Files:** `lib/core/services/progression.dart`, `lib/data/local/repositories/stats_repository.dart`, `lib/shared/widgets/dashboard/progression_strip.dart`, `test/progression_and_quick_question_test.dart`, `docs/BACKLOG.md`
- **Problem / Goal:** The habit loop had a streak and a level, and no sense of whether this week was ahead of the learner's own recent weeks.
- **Solution:** Home adds one line under the streak: this week's XP and its place among the last five weeks. A week starts on Monday. Quizzes and quick questions use the same XP weights as the level. The line stays hidden until one of those weeks has XP. Other people are not on the board.
- **Regression risks:** Sunday's XP counts toward the week that began the previous Monday. A tie for the highest week is 1st. Lifetime XP and the level are unchanged.
- **Verified:** `flutter test test/progression_and_quick_question_test.dart` and analyzer on the touched files. Not checked on a device.

## 2026-10-12 - Path completion card and four starter paths

- **Type:** feature
- **Area:** learn
- **Files:** `lib/core/personalization/starter_paths.dart`, `lib/features/learn/presentation/learn_screen.dart`, `lib/features/learn/presentation/path_detail_screen.dart`, `test/starter_paths_test.dart`, `docs/BACKLOG.md`
- **Problem / Goal:** A finished path had no shareable practice card, and a new learner waited on a generation before any path existed.
- **Solution:** A completed path offers Share completion: title, module count, streak when there is one, and the line "Practice record, not a certificate." Learn, when there is no active path, offers IELTS, coding interview, fitness, or drawing saved on the device. A matching goal opens that one pack. NEET and other goals see all four, and generating a path is still there.
- **Regression risks:** Starting a pack is refused when an active path already exists. Starter modules have no video id, so the path player searches one. A goal that is not one of the four still sees every pack.
- **Verified:** `flutter test test/starter_paths_test.dart` and analyzer on the touched files. No phone was connected, so the Learn screen was not opened on a device.

## 2026-10-12 - Report a problem, play the path video, quiz from that video

- **Type:** feature
- **Area:** learn, quiz, video, agentic
- **Files:** `lib/shared/widgets/report_issue_button.dart`, `lib/shared/widgets/in_app_youtube_player.dart`, `lib/features/learn/presentation/path_detail_screen.dart`, `lib/features/learn/presentation/daily_content_detail_screen.dart`, `lib/features/learn/presentation/resource_webview_screen.dart`, `lib/features/learn/presentation/video_search_screen.dart`, `lib/features/quiz/presentation/quiz_play_screen.dart`, `lib/features/quiz/presentation/results_screen.dart`, `lib/data/remote/ai/learning_orchestrator.dart`, `lib/core/services/generation_job_service.dart`, `docs/BACKLOG.md`
- **Problem / Goal:** The learner could not tell the app that a quiz, article, video, or path module was wrong and have it fixed. Daily pack and learning path offered only a YouTube search. The path had a separate image-share icon.
- **Solution:** Report sits on the quiz, the results, an article, the daily video, and each path module. The note rewrites the quiz, replaces the video, or rewrites the module notes. When a video id is missing or will not play, the daily pack and the path find an embeddable video and play it in the app. Search on YouTube is a button under the player. Quiz from this video writes a quiz from the captions when they exist, otherwise from the title. Share as image is inside the path share button. Agentic leftovers were reordered: this work first, then path-edit undo and exam syllabi, then leagues, with the AGP upgrade kept as its own build pass.
- **Regression risks:** A report on an article starts a replacement quiz. It does not edit the article page. A video report replaces the video, and also starts a quiz only when the note mentions a quiz or a question. The video finder screen does not add a second search button under its player. A quiz grounded in a caption uses the first 6,000 characters.
- **Verified:** `flutter analyze` on the touched Dart files, no issues. Not checked on a device.

## 2026-10-11 - NVIDIA multimodal tutor: photo questions, voice input, read-aloud, semantic library search, safety guard, cloud OCR fallback

- **Type:** feature
- **Area:** ai, chat, library, ocr, voice, safety
- **Files:** `lib/core/services/nvidia/` (`nvidia_ai_config.dart`, `nvidia_client.dart`, `image_prep.dart`, `vision_service.dart`, `cloud_ocr_service.dart`, `content_safety_service.dart`), `lib/data/vector/semantic_index.dart`, `lib/data/vector/knowledge_vector_store.dart`, `lib/core/ai_platform/rag_context_builder.dart`, `lib/data/local/repositories/knowledge_repository.dart`, `lib/core/providers/app_providers.dart`, `lib/data/remote/ai/chat_service.dart`, `lib/features/chat/presentation/chat_screen.dart`, `lib/features/library/presentation/camera_scan_screen.dart`, `lib/core/router/app_router.dart`, `lib/core/services/interview_tts_service.dart`, `lib/core/services/built_in_ai_config.dart`, `pubspec.yaml` (`image` now direct), `assets/legal/privacy_v1_en.md`, `assets/legal/legal_manifest.json`, `hosting/privacy/index.html`, `docs/BUILT_IN_AI.md`, tests `nvidia_services_test.dart`, `nvidia_live_probe_test.dart`
- **Problem / Goal:** Owner supplied NVIDIA keys for RAG, image to text, speech, and OCR. Make the tutor multimodal and more agentic.
- **Solution:** Every candidate model was probed live first; only working, fast ones are used (table in BUILT_IN_AI.md). (1) Chat "+" menu: ask about a photo (camera or gallery), scan pages, upload a file. Photos are resized to 1280px JPEG, then read by the vision model and cloud OCR in parallel; vision gets 30s, otherwise the OCR text is used, then on-device ML Kit (`PhotoReader`). (2) Mic button: record, then NVIDIA Whisper transcribes into the composer. (3) Listen button on replies (on-device TTS, Markdown stripped). (4) Library RAG: local hash matching picks up to 200 candidates, Nemotron embeddings re-score them by meaning; vectors cached on device as Float32 files keyed by chunk id and text hash; new uploads pre-embedded in the background; any failure falls back to the old scores. (5) Chat messages screened by Nemotron content safety in parallel with retrieval (fails open; local firewall still runs). (6) Camera scan: ML Kit first; Nemotron Parse only when the result looks weak and consent allows. (7) Key failover client across five keys. (8) Built-in fallback model replaced (old one end of life).
- **Regression risks:** Photo questions depend on a congested free-tier vision model; expect the text-only fallback often (live run: fell back at 30s, still correct). Semantic search and cloud OCR only run with the "send library content to AI providers" consent on. A chat message is sent to NVIDIA for the safety check even for BYOK users (now disclosed in the privacy policy). The safety check fails open. Semantic cache grows about 8 KB per library chunk. Clearing it on source delete and Reset app shipped 2026-10-12 (see BUGFIX_LOG). Mic needs `WHISPER_API_KEY`; transcription was not verified with real speech (silence returned 500). Privacy policy changed: review before publishing.
- **Verified:** `flutter analyze` (0 errors), `flutter test` (324 passed, 2 skipped live probes). Live probe through the Dart services: photo reader, cloud OCR, safety (safe and unsafe), semantic ranking all pass. Not checked on a device.

## 2026-10-11 - Self-healing chat agent, quick question from the notification, streak freezes and XP, any-skill adaptation, in-app video

- **Type:** feature
- **Area:** chat, agentic, notifications, gamification, personalization, video
- **Files:** `lib/core/services/agentic/learning_plan_editor.dart`, `lib/data/local/repositories/learner_repository.dart`, `lib/data/remote/ai/chat_reply_result.dart`, `lib/data/remote/ai/chat_service.dart`, `lib/core/services/agentic/proposed_action_runner.dart`, `lib/core/services/agentic/agent_autonomy_policy.dart`, `lib/features/chat/presentation/chat_screen.dart`, `lib/features/chat/presentation/chat_action_chip.dart`, `lib/shared/widgets/generation_preflight_sheet.dart`, `lib/core/services/notification_quick_question.dart`, `lib/core/services/notification_service.dart`, `lib/core/services/reminder_preferences.dart`, `lib/features/reminders/presentation/reminder_setup_sheet.dart`, `lib/core/services/progression.dart`, `lib/data/local/repositories/stats_repository.dart`, `lib/shared/widgets/dashboard/progression_strip.dart`, `lib/features/dashboard/presentation/dashboard_screen.dart`, `lib/core/providers/home_refresh.dart`, `lib/core/personalization/learning_domain.dart`, `lib/data/remote/ai/learning_orchestrator.dart`, `lib/core/services/youtube_search_service.dart`, `lib/features/learn/presentation/video_search_screen.dart`, `lib/shared/widgets/in_app_youtube_player.dart`, `lib/core/router/app_router.dart`, `android/app/src/main/AndroidManifest.xml` (added the missing `ActionBroadcastReceiver`; without it, buttons that do not open the app did nothing, which also affected the existing Snooze/Dismiss reminder buttons), tests `learning_plan_editor_test.dart`, `progression_and_quick_question_test.dart`, `learning_context_test.dart`
- **Problem / Goal:** The chat found a bad quiz but could only say "open History". No way to practise without opening the app. Streak reset on one missed day; no XP. Practice felt the same for fitness, DIY, art, and code. Videos still left for the YouTube app.
- **Solution:** (1) Chat sees the active path and recent quiz ids and can `editPath` (add, remove, rename, move; applied at once with Undo, shown as a card) and `fixQuiz` (one tap: rebuild on the corrected topic, keep the module link, delete the broken quiz only after the new one exists). (2) A daily quick question from the learner's missed answers, three options, A/B/C buttons that work with the app closed; the result replaces it. Settings > Reminders: on/off and hour; default on. (3) Streak counts quizzes and quick questions; one freeze per 7-day run, max 2, auto-applied; XP and levels; one-row strip on Home; evening streak-saver nudge only when at risk. (4) Goal classified into a field (language, exam, coding, game dev, art, music, fitness, DIY, cooking, business, academic); its practice style goes into quiz, path, and chat prompts; chat starters and the Home icon follow it. (5) `/video` finds embeddable on-topic videos and plays them in the in-app player; chat's video chip and failed module videos use it.
- **Regression risks:** Path-edit Undo is lost after an app restart. Quick question is Android-only (no iOS category) and only appears after at least one quiz. The streak can now be longer than before for learners who answer quick questions, and a single missed day no longer resets it once a freeze is banked. Without `YOUTUBE_API_KEY` the video finder reads the public results page, which can break and is outside YouTube's API terms. The streak-saver follows the daily-reminder and quick-question switches.
- **Verified:** New unit tests for plan edits, chat parsing of the new actions, streak and XP math, quick-question building, grading and payloads, results-page parsing, and domain classification. Full `flutter analyze` (0 errors) and `flutter test` (308 passed, 1 skipped). Not checked on a device or against a live model.

## 2026-10-11 - In-chat quiz forms, quick replies, Markdown replies

- **Type:** feature
- **Area:** chat
- **Files:** `lib/data/remote/ai/chat_inline_quiz.dart`, `lib/data/remote/ai/chat_reply_result.dart`, `lib/data/remote/ai/chat_service.dart`, `lib/features/chat/presentation/chat_inline_quiz_card.dart`, `lib/features/chat/presentation/chat_screen.dart`, `test/chat_inline_quiz_test.dart`, `test/chat_inline_quiz_card_test.dart`
- **Problem / Goal:** Chat could only propose a full quiz that opens another screen. ChatGPT and Claude now render forms and quizzes inside the conversation.
- **Solution:** A new `inlineQuiz` reply carries 1 to 5 multiple-choice questions. The card shows lettered options, locks each answer, marks right and wrong, shows a one-line explanation, then a score with "Explain my mistakes", "Another round" (or "Harder questions"), and "Full quiz". Answers are saved in `contextRef`, so the card restores after a restart. The result is summarized into the conversation history so the model can follow up. Bad questions (no answer, duplicate options, answer out of range) are dropped one by one. Replies may now carry up to 3 quick-reply chips shown under the newest reply. Assistant replies render light Markdown and have a Copy button. The composer has a "Quiz me" button, and the empty chat shows four starter prompts.
- **Regression risks:** In-chat quiz answers do not feed quiz history, stats, streaks, or flashcards yet. The model writes the answer key itself; there is no second check. Each quick reply and quiz follow-up uses one Built-in chat message from the daily quota. Larger prompt (new rules) costs a few more tokens per turn.
- **Verified:** New unit and widget tests; full `flutter analyze` (0 errors) and full `flutter test` pass. Not checked on a device or against a live model.

## 2026-10-02 — Agentic pivot Must-haves (M1–M5)

- **Type:** feature
- **Area:** dashboard, chat, agentic
- **Files:** `lib/core/services/agentic/*`, `lib/shared/widgets/next_session_card.dart`, `lib/shared/widgets/generation_preflight_sheet.dart`, `lib/core/services/agentic/proposed_action_runner.dart`, `lib/core/providers/app_providers.dart`, `lib/features/dashboard/presentation/dashboard_screen.dart`, `lib/features/chat/presentation/chat_screen.dart`, `docs/reviews/AGENTIC_PIVOT_MOSCOW_2026-10-02.md`, `test/learner_session_planner_test.dart`
- **Problem / Goal:** Rivox still felt like a tabbed app with chat on the side; the round-table MoSCoW Must list called for one Home “next session”, a shared action bus, autonomy tiers, quota preflight, and goal validation on agent-driven generation.
- **Solution:** `LearnerSessionPlanner` ranks the next session; `NextSessionCard` on Home runs it. `ProposedActionRunner` executes the same `ChatProposedAction` protocol from chat chips and Home. `AgentAutonomyPolicy` auto-navigates allowlisted routes with undo; quiz/path show a preflight sheet and pass `GoalContentValidationAgent` before starting generation.
- **Regression risks:** Navigate undo only pops one route. Home “Next session” and Learning Pulse can still disagree. Preflight adds a sheet before every chat/Home quiz or path start.
- **Verified:** `test/learner_session_planner_test.dart` (unit). Full `flutter analyze` / device not run in agent environment.

## 2026-09-27 — Exam practice posts: IELTS, NEET, JEE Main, UPSC (B25)

- **Type:** feature
- **Area:** hosting, seo
- **Files:** `hosting/blog/ielts-practice-the-paper/index.html`, `hosting/blog/neet-ug-syllabus-practice/index.html`, `hosting/blog/jee-main-paper-practice/index.html`, `hosting/blog/upsc-prelims-from-the-syllabus/index.html`, `hosting/blog/index.html`, `hosting/sitemap.xml`
- **Problem / Goal:** Search traffic for named exams was thin. The existing competitive-exam post covers SSC, banking, and CAT as a general AI-quiz note, not the paper itself.
- **Solution:** Four practice guides. IELTS timings from ielts.org and the British Council. NEET UG 2026 counts from the NTA bulletin (180 questions, +4/-1) and the NMC syllabus notice. JEE Main 2026 Paper 1 from the NTA bulletin (75 questions, numerical answers, +4/-1). UPSC prelims as a syllabus-first method, with the year’s notice on upsc.gov.in as the rule. Each post has one mid-article Display unit, FAQ schema, and a Play Store closer. B25 stays partial.
- **Regression risks:** Auto ads still load on blog pages via the client script. Do not place the same Display unit twice. Do not mark B25 done. Do not invent later exam-pattern changes; the posts tell the reader to follow a newer bulletin.
- **Verified:** HTML structure checked locally (one h1, FAQ text matches JSON-LD). Live pages checked in the browser after hosting deploy.

## 2026-09-27 — Question stimulus: passage, chart, table, or spoken transcript (B46)

- **Type:** feature
- **Area:** quiz
- **Files:** `lib/data/local/models/question.dart`, `lib/data/local/models/question.g.dart`, `lib/data/remote/ai/models/question_stimulus.dart`, `lib/data/remote/ai/models/generated_quiz.dart`, `lib/data/remote/ai/prompt_builder.dart`, `lib/data/remote/ai/language_exam_prompt.dart`, `lib/data/remote/ai/input_kind_prompt.dart`, `lib/data/local/repositories/quiz_repository.dart`, `lib/features/quiz/presentation/question_stimulus_view.dart`, `lib/features/quiz/presentation/quiz_play_screen.dart`, `lib/features/quiz/presentation/results_screen.dart`, `lib/data/local/isar_service.dart`, `test/question_stimulus_test.dart`
- **Problem / Goal:** Results referred to a chart, a table, or audio the screen never showed. The question title was also cut to two lines, so a passage inside the stem could not be read.
- **Solution:** The generator may attach a stimulus object. The app stores it, draws charts and tables, shows passages and cue cards, and reads transcripts aloud. The block is omitted when the question has none. On the play screen the figure and the question share a scroll area so the options stay on screen. Expanded results also show the full question text.
- **Regression risks:** Existing quizzes have a null stimulus until regenerated. Isar schema version is 3 for the new nullable column. Interview quizzes are unchanged.
- **Verified:** `flutter test test/question_stimulus_test.dart test/language_exam_prompt_test.dart` (6 passed, including a widget check that a chart, table, transcript, and passage render, and a question with no stimulus renders nothing). Analyzer on the new view reported no issues. Not checked on a device.

## 2026-09-19 (Phase 6) — Android home-screen streak widget (B19)

- **Type:** feature
- **Area:** platform, retention
- **Files:** new `lib/core/services/home_widget_service.dart`; new native `android/app/src/main/kotlin/com/aiquiz/ai_quiz_app/StreakWidgetProvider.kt`, `res/layout/streak_widget.xml`, `res/xml/streak_widget_info.xml`, `res/drawable/streak_widget_background.xml`; `android/app/src/main/AndroidManifest.xml`, `android/app/src/main/res/values/colors.xml`, `lib/features/onboarding/presentation/splash_screen.dart`, `lib/core/providers/home_refresh.dart`, `pubspec.yaml` (added `home_widget: ^0.7.0`).
- **Problem / Goal:** Continuing the prioritized backlog batch: B19, a home-screen widget showing the learner's streak with a tap-through to Home.
- **Solution:** See `docs/BACKLOG.md` B19 for the full write-up. Used the `home_widget` package rather than hand-rolling the Flutter↔native data bridge; the widget's tap target reuses this app's existing `app_links` deep-link handling via a plain `ACTION_VIEW` intent rather than adopting the package's own separate launch mechanism. Android only (iOS explicitly deferred, per this item's own v1 scope).
- **Regression risks:** Low — new provider, new native files, two additive call sites in existing refresh hooks; nothing in the widget path can affect the main app if it fails (best-effort, catch-and-ignore).
- **Verified:** `flutter analyze` (0 new issues, 35 pre-existing baseline). `flutter build apk --debug` completed successfully with the new native code compiled in. **Not verified**: actually placing the widget on a home screen and confirming render/update/tap-through — not possible from this environment (no device/emulator with a home-screen launcher).
- **Source:** `docs/BACKLOG.md` B19.

## 2026-09-19 (Phase 3) — Camera-to-Quiz: on-device OCR ingestion into Library (B34)

- **Type:** feature
- **Area:** library, ai, ocr
- **Files:** new `lib/core/services/ocr_service.dart`, new `lib/features/library/presentation/camera_scan_screen.dart`; `lib/features/library/presentation/my_library_screen.dart`, `lib/core/router/app_router.dart`, `android/app/src/main/AndroidManifest.xml`, `pubspec.yaml` (added `camera: ^0.11.1`, `google_mlkit_text_recognition: ^0.15.0`), l10n.
- **Problem / Goal:** Continuing Phase 3 of the prioritized 12-item backlog batch: B34, the most-requested genuinely new capability in past beta feedback and independently named in a separate "how Google would build this" pass — scan physical pages (textbooks, handwritten notes, whiteboards) straight into the Library, not just already-digital files.
- **Solution:** See `docs/BACKLOG.md` B34 for the full write-up. In short: both new packages run fully on-device (no cloud OCR call, consistent with this app's local-first stance); camera permission requested via the same `permission_handler` pattern the existing Whisper voice-interview mic access already uses; a new scan screen supports capturing multiple pages with a thumbnail strip before running OCR once, then a mandatory review step with an editable text field (OCR is never silently trusted); the reviewed text is written to a temp file and fed through the exact same file-upload ingestion path (`addFileSource` → `indexSource`) the manual `.txt` upload already uses, so no new Isar schema was needed.
- **Not done this pass:** The optional "Scan → instant quiz" single-capture fast path suggested alongside this item, and explicit image downsampling before OCR (assessed as a different, likely smaller risk than the file_picker case it was compared to, since captured photos are never persisted to Library or shown at full resolution) — both flagged in the backlog entry for a future pass if warranted.
- **Regression risks:** Low — entirely new, additive screen/service/route; the Library ingestion call site is unchanged in behavior, just fed a temp file from a new source. `CAMERA` is requested at runtime, not required at install (`android:required="false"` on the manifest's `uses-feature`), so devices without a camera aren't blocked from installing.
- **Verified:** `flutter analyze` (0 new issues, 35 pre-existing baseline); `flutter test` (217 passed/1 skipped, unchanged — no new automated tests for this item, consistent with this codebase's existing lack of tests for other camera/mic-hardware-dependent surfaces like the Whisper voice interview recording path).
- **Source:** `docs/BACKLOG.md` B34.

## 2026-09-19 — Website blog (B25 second batch): 4 study-technique posts + ad rework

- **Type:** feature
- **Area:** hosting (website), seo, content, ads, games
- **Files:** `hosting/index.html`, `hosting/blog/index.html`, 3 rewritten posts, 4 new posts (`active-recall-vs-rereading`, `fifteen-minute-study-sessions`, `job-description-to-study-list`, `mock-exam-mistakes`), `hosting/games/index.html`, `hosting/games/dino/index.html`, `hosting/games/2048/index.html`, `hosting/privacy/index.html`, `hosting/terms/index.html`, `hosting/ads.js`, `hosting/styles.css`, `hosting/sitemap.xml`
- **Problem / Goal:** Continuing B25 with practical study-skill posts (not app marketing). Also humanise homepage/blog copy, and stop ads from sitting above content, leaving empty boxes, appearing on legal pages, or stealing taps/Space on Dino and 2048.
- **Solution:** Four long-form guides with BlogPosting + FAQ JSON-LD; Rivox only as a last-paragraph closer. Humanised homepage (optional sign-in, Built-in AI, chat mentioned once), blog hub, and the three existing posts. Play pages load adsbygoogle **without** the `?client=` Auto ads param; empty `gamesBottom` in-article units removed; one Display unit (`3346149333` via `gamesTop`) sits below `.game-stage`. Unfilled banners use `pointer-events: none` until `.ad-banner--filled`. Home Display sits after Features; empty `native` slot removed; hub ads sit below cards; Privacy and Terms load no AdSense. B25 remains **partial** (7 posts, still not a comparison/programmatic mill).
- **Regression risks:** Auto ads still run on non-play pages that load the client script. Do not place the same Display unit twice on one page. Legal pages no longer show ads.
- **Verified:** Tag-balance (14 site `index.html` pages, one `h1` each); JSON-LD parse; play pages have no `client=ca-pub` and no `gamesBottom`; privacy/terms have no ads scripts. Browser check of Home, a new post, Dino, and 2048 after `firebase deploy --only hosting`.
- **Source:** `docs/BACKLOG.md` B25 (partial, second batch).

## 2026-09-08 — Learner Memory: daily-refreshed context snapshot for chat

- **Type:** feature
- **Area:** chat, personalization
- **Files:** new `lib/core/services/learner_memory.dart`, `lib/core/services/learner_memory_service.dart`, `lib/core/services/learner_memory_scheduler.dart`, `test/learner_memory_service_test.dart`; additive edits to `lib/features/onboarding/presentation/splash_screen.dart`, `lib/core/providers/home_refresh.dart`, `lib/features/chat/presentation/chat_screen.dart`, `lib/data/remote/ai/chat_service.dart`.
- **Problem / Goal:** User asked for a consolidated "memory" — study goals, library content, quiz pattern, daily article history — refreshed once a day instead of recomputed on every run, explicitly not while a generation job is busy, and force-refreshed when the learner asks about their own recent activity. Confirmed with the user the quiz-pattern piece should be a local statistical rollup (no AI call, no network, no quota cost).
- **Solution:** `LearnerMemoryScheduler` mirrors `DailyQuizScheduler`'s exact shape (calendar-day-keyed JSON sidecar, `_running` guard, best-effort/never-throws) with one added guard: skip while `GenerationJobService.isBusy`, without marking the day done, so it retries at the next opportunity instead of missing a day. `LearnerMemoryService.compute()` assembles the snapshot entirely from data this app already computes elsewhere — goals via `LearnerRepository`, library via `KnowledgeRepository.allEnabledSources()`, quiz pattern (per-topic average accuracy, streaks, frequently-missed topics) via the same `QuizSession`/`QuizRepository.getWrongQuestions()` data `StatsRepository`/chat's own summary already use, recent daily content via the existing `NotificationHistoryStore` — no new tracking, no LLM call. Wired to refresh on app bootstrap (`splash_screen.dart`, same fire-and-forget pattern as the other daily schedulers) and on day rollover (`home_refresh.dart`). Chat force-refreshes it (still respecting the busy-guard) when a cheap local keyword heuristic detects a "how am I doing" / "my progress" / "what did I get wrong" style question, then passes the cached snapshot into `ChatService.sendMessage` as a new, additive prompt section — the existing recent-quiz/wrong-answer summary logic in `chat_service.dart` is untouched.
- **Regression risks:** None expected — entirely additive (new optional param, new scheduler call sites); a failure anywhere in the compute/persist path is caught and simply retried later, never surfaced to the user.
- **Verified:** New unit tests (15) for the extracted pure aggregation functions (`topicAccuracyFrom`, `computeStreaks`, `frequentlyMissedFrom`) and the scheduler's skip-decision logic (`shouldSkip`) — no live Isar/Riverpod needed, mirroring `SpacedRepetition.review`'s pure-function-extraction precedent in `flashcard_repository.dart`. `flutter analyze` (0 new issues, 35 pre-existing baseline); `flutter test --exclude-tags=live` (195 passed/1 skipped, up from 180).

## 2026-09-07 — Website blog (B25 first batch) + second mini game (2048)

- **Type:** feature
- **Area:** hosting (website), seo, content
- **Files:** new `hosting/blog/index.html` + 3 post pages (`byok-ai-quiz-generation/`, `local-first-flashcards-spaced-repetition/`, `ai-quiz-competitive-exam-prep/`), new `hosting/games/2048/index.html`, new `hosting/games/vendor/2048/*` (vendored third-party), `hosting/games/index.html`, `hosting/sitemap.xml`, nav updates across `hosting/index.html`/`privacy`/`terms`/`games`/`games/dino`.
- **Problem / Goal:** User asked to add blog content and more mini games. Blog content is backlog B25's own first-batch scope ("3-5 pages targeting the highest-winnability phrases... each a real, substantive page, not thin SEO filler") — used the three long-tail phrases B25 itself already identified as winnable (BYOK AI quiz generation, local-first flashcards, AI quiz for competitive exams) rather than inventing new topics.
- **Solution:**
  - **Blog:** 3 real, substantive posts (each explains the underlying concept in its own right — how BYOK pricing works, how the SM-2 spaced-repetition algorithm works, what AI practice quizzes are and aren't good for in competitive-exam prep — with a genuine FAQ section each, not just marketing copy), plus a `/blog` hub page listing them as cards (reusing the existing `.game-grid`/`.game-card` styles, no new CSS needed). Each post carries its own canonical/OG/Twitter tags and a `BlogPosting` JSON-LD block. `Blog` added to the site nav on every existing page.
  - **Second mini game (2048):** vendored, unmodified, from `gabrielecirulli/2048` (MIT License — the same license family/verification rigor as the existing Dino Run game). Fetched directly from the canonical GitHub repo (all 10 JS files + stylesheet + LICENSE, syntax-checked with `node --check`), matching this app's own established "genuinely open-source, verified license" bar. The game's own `keyboard_input_manager.js` already handles touch/swipe natively — no mobile-compat shim needed, unlike Dino Run. One necessary adaptation (not to the vendored files themselves, only to the page's own copy of the widget's static markup): renamed one inner `<p class="game-intro">` to `.puzzle-intro` to avoid a real CSS class collision with the site's own `.game-intro` (a section-level class used site-wide on every mini-game page) — confirmed via grep that no vendored JS references that class, so the rename is purely cosmetic and touches nothing functional. A non-disruptive native ad (`data-la-slot="gamesBottom"`, same slot Dino Run already uses) sits below the game, not overlaid on it.
  - Added both to `hosting/sitemap.xml` with today's date.
- **Regression risks:** None expected — all additive pages/nav links; Dino Run's own page/vendored files untouched.
- **Verified:** Programmatic tag-balance check (all touched/new pages, exactly one `<h1>` each), JSON-LD parse-validity on all 3 new blog posts, internal-link resolution check (every `href` across all 10 touched/new pages resolves to a real route), and `node --check` syntax validation on all 10 vendored 2048 JS files. No visual/browser test possible from this environment.

## 2026-09-07 — Real Firebase Analytics (GA4) integration

- **Type:** feature
- **Area:** analytics, privacy
- **Files:** `lib/core/services/app_bootstrap.dart`, `lib/core/router/app_router.dart`, `lib/features/settings/presentation/settings_screen.dart`, `lib/l10n/app_en.arb` + `app_localizations_en.dart`, `pubspec.yaml`/`pubspec.lock`.
- **Problem / Goal:** User noticed the Firebase console's Analytics dashboard was never updating. Root cause confirmed by direct search: `firebase_analytics` was never a dependency and zero `FirebaseAnalytics`/`logEvent` calls existed anywhere — the app's only existing Firebase-bound telemetry is a separate, custom, already-opt-in anonymized event stream to Firestore (`anon_events`, see `anon_analytics_sync.dart`), not the real GA4 SDK the console dashboard actually reads from. This wasn't a regression; the integration had simply never been built.
- **Solution:** Added `firebase_analytics` and wired a `FirebaseAnalyticsObserver` into `appRouter`'s `observers` for automatic screen-view tracking. Collection is gated behind the exact same "Help improve Rivox" opt-in (`LearnerProfile.helpImproveOptIn`) the existing anonymized telemetry already uses — `setAnalyticsCollectionEnabled` is set from the stored preference at startup (`app_bootstrap.dart`, best-effort, never blocks boot) and kept live-in-sync from the same Settings toggle handler that already existed. Defaults to **off** until the learner opts in, consistent with this app's local-first/opt-in-by-default privacy stance — the SDK's own collection gate means the router observer can stay always-registered with zero network effect while disabled. Updated the toggle's subtitle copy (English) to honestly reflect that it now also covers app usage analytics, not just the narrower anonymized signals it described before.
- **Regression risks:** None expected for users who don't opt in (default state, matches today's behavior exactly). For users who do opt in, this sends standard Firebase Analytics screen-view/event data to Google — a real, disclosed change in what "Help improve Rivox" means going forward.
- **Verified:** `flutter analyze` (0 new issues, same 35 pre-existing project-wide); `flutter test --exclude-tags=live` (180 passed/1 skipped, no regressions).

## 2026-09-07 — Agentic RAG chat: propose-and-confirm quiz/path generation, all-library grounding, learning-history awareness

- **Type:** feature
- **Area:** chat, ai, ads
- **Files:** `lib/data/remote/ai/chat_service.dart`, new `lib/data/remote/ai/chat_reply_result.dart`, `lib/features/chat/presentation/chat_screen.dart`, new `lib/features/chat/presentation/chat_action_chip.dart`, new `lib/features/chat/presentation/chat_generation_status.dart`, new `lib/shared/widgets/built_in_chat_quota_dialog.dart`, `lib/data/local/repositories/knowledge_repository.dart`, `lib/core/services/generation_job_service.dart`, `lib/data/remote/ai/ai_output_gate.dart`, `lib/core/providers/app_providers.dart`; new tests `test/chat_reply_result_test.dart` + additions to `test/chat_service_test.dart`.
- **Problem / Goal:** User asked chat to work "agentic" — able to trigger real quiz/learning-path generation and read across all uploaded library content — plus check the generation quota (offering to watch an ad if exhausted), show the chat message quota, add a chat avatar, and ground answers in the user's own quiz/answer history.
- **Solution:**
  - **Propose-then-confirm actions:** chat's JSON envelope extended from `{"reply": "..."}` to include an optional `action` (`proposeQuiz`/`proposePath` + topic/params). The model can only *propose* — an inline `ChatActionChip` on the assistant bubble is the only thing that can actually start a generation, persisted via the previously-unused `ChatMessage.contextRef` field (no schema change). Tap sequence mirrors `create_quiz_screen.dart`/`learn_screen.dart`'s real pre-flight exactly: `job.isBusy` check, connectivity, goal-required check, prompt-firewall sanitize, a cheap synchronous `TopicGoalRelevanceGate.evaluate` (not the screens' async LLM-backed guardrail — a deliberate v1 scope reduction, since a blocking modal doesn't translate to an inline chip), then **explicit `BuiltInAiQuota.instance.ensureCanGenerate()`** — critical, since neither `GenerationJobService.startQuiz`/`startPath` nor chat's own pipeline call enforces this quota on their own (chat's own LLM call deliberately bypasses it via `skipQuota: true`, since chat replies are metered separately). On exhaustion, shows the existing `showBuiltInQuotaDialog` (watch-ad-to-unlock) and retries on success, exactly like the two existing screens.
  - **`GenerationJobService.startPath` gained an optional `focus` param** (previously hardcoded `_topic = 'Learning path'` and never forwarded a topic to the orchestrator, which already accepted one) — additive, default `null` preserves `learn_screen.dart`'s existing call site.
  - **All-library grounding for chat specifically:** new `KnowledgeRepository.allEnabledSources()`/`allEnabledSourceUuids()`/`allEnabledSourceTypes()` (no `goalMode` filter — confirmed goal-mode scoping is a relevance mechanism, not the actual consent boundary, which is a separate global `AiConsentGate.sendChunksToProvider` toggle). Chat now calls these instead of the goal-scoped variants; quiz/path/GoalAgent generation's existing goal-scoped calls are untouched.
  - **Learning-history awareness:** new `ChatService._buildLearningHistorySummary()` folds the learner's recent completed quizzes (topic + accuracy, via existing `QuizRepository.getRecent`) and recent wrong answers (via existing `QuizRepository.getWrongQuestions`) into the prompt, so chat can answer "what did I get wrong?" / "how am I doing on X?" without the library-RAG path being involved at all.
  - **Chat's own quota, applied consistently:** a new `showBuiltInChatQuotaDialog` (mirrors `built_in_quota_dialog.dart`'s exact shape/watch-ad flow, targeting `BuiltInChatQuota` instead) replaces the previous generic error message when chat's own daily message quota is exhausted, with retry-on-unlock. A slim banner at the top of the chat screen shows remaining messages today (hidden entirely for BYOK users, who aren't limited by this quota).
  - **Chat avatar:** a small circular `rivox_logo.png` avatar next to the "Chat" title and on every assistant bubble/typing indicator (falls back to a generic icon if the asset fails to load).
  - **`AiOutputGate` allowlist parity:** appended `"action"` to the JSON-recovery root-key/preferred-key lists (two one-line appends) so the new envelope shape gets the same noisy-output recovery robustness as `questions`/`steps`/etc.
- **Regression risks:** None expected for existing generation flows (quiz/path/GoalAgent's goal-scoped RAG calls and `startPath`'s existing call site are byte-for-byte unchanged); `ChatService.sendMessage`'s return type changed from `String` to `ChatReplyResult` but it has exactly one caller (`chat_screen.dart`), updated in the same change.
- **Known limitation:** cannot verify the model's actual live proposal behavior without spending real API quota — same caveat as when chat originally shipped.
- **Verified:** `flutter analyze` (0 new issues, same 35 pre-existing); `flutter test --exclude-tags=live` (180 passed/1 skipped, up from 167 — new coverage for the discriminated JSON envelope's parsing/degradation and `ChatProposedAction`'s defensive `fromJson` decoding).

## 2026-09-07 — Optional encrypted cloud backup/restore (backlog B13)

- **Type:** feature
- **Area:** accounts, infra
- **Files:** new `lib/data/remote/auth/auth_service.dart`, `lib/data/remote/backup/cloud_backup_service.dart`, `lib/data/remote/backup/backup_crypto.dart`, `lib/data/local/models/cloud_backup_state.dart` (+ generated), `lib/data/local/repositories/cloud_backup_repository.dart`, `lib/data/local/repositories/study_repository.dart`, `lib/core/providers/backup_providers.dart`, `lib/core/services/backup_flags.dart`, `lib/features/settings/presentation/backup_settings_screen.dart`, `lib/features/settings/presentation/backup_passphrase_sheet.dart`, `storage.rules`, `test/backup_crypto_test.dart`; additive edits to `pubspec.yaml`, `lib/data/local/isar_service.dart` (schema v1→2), `lib/core/router/app_router.dart` (+1 route), `lib/features/settings/presentation/settings_screen.dart` (+1 entry point, +sign-out on full reset), `firestore.rules`, `firebase.json`; new export/import methods on `learner_repository.dart`, `flashcard_repository.dart`, `chat_repository.dart`, `knowledge_repository.dart`.
- **Problem / Goal:** Ship backlog B13 — all user data (quiz history, learning paths, flashcards, chat, library uploads, streaks) lived in local-only Isar with no way to survive an uninstall or lost device. Needed an optional, privacy-preserving way to back it up.
- **Solution:** Verified two of B13's original assumptions against real code before building — Firebase Auth was not actually in the stack (only core/Firestore/Crashlytics were) and no `request.auth.uid`-scoped Firestore rule pattern existed anywhere — so both were built fresh rather than "extended." Google Sign-In only (targets the current async `google_sign_in` 7.x `GoogleSignIn.instance.initialize()`/`.authenticate()` API, not the older synchronous shape). Client-side end-to-end AES-256-GCM encryption (`package:cryptography`) with a PBKDF2-HMAC-SHA256-derived key from a user-chosen passphrase — Rivox/Firebase can never read backup contents; the salt lives as cleartext Firestore metadata (safe — a salt's job is defeating rainbow tables, not secrecy) so the key is re-derivable from the passphrase alone on a new device. One combined encrypted JSON manifest (all in-scope collections + `LearningPath`'s out-of-Isar step files) uploaded to Firebase Storage (`users/{uid}/backups/latest.enc`, since embedding-vector-heavy library content easily exceeds Firestore's 1 MiB document limit); a small metadata doc in Firestore holds only KDF params/schema version/size. Manual-only "Create backup now" / "Restore from backup" (no continuous sync, no conflict resolution, per B13's own "ship backup before sync" guidance) — restore requires an explicit destructive-action confirmation dialog before wiping in-scope local data, and a dedicated `IsarService.clearBackupInScopeData()` deliberately distinct from the existing `clearLearningData()` so restore can't touch collections intentionally excluded from backup scope (derived/regenerable signal like `TopicNode`/`RecommendationItem`, plus BYOK provider configs and operational logs). Ships dark behind `kCloudBackupEnabled = false`.
- **Regression risks:** None expected for normal (non-opted-in) usage — every touched shared file gained only additive members, and the new screen/route are unreachable while the feature flag is off. The one edit to existing logic (`settings_screen.dart`'s full-reset branch now also signs out of the cloud-backup account) is scoped to the "full reset" choice only, not the "learning-only" reset.
- **Known follow-ups:** Firebase console setup (enable Google provider, register SHA-1/SHA-256, regenerate config files) is required before sign-in works on a device or before the flag can be flipped on — a manual step, not something achievable by code. PBKDF2 at the shipped 600k-iteration default measured ~3.4s per derivation on the dev machine — acceptable for an infrequent, explicit, progress-dialog-gated action, but worth reducing (documented fallback: 210k iterations) if real-device feedback says otherwise. App Check, backup version history/rollback, and an account-deletion flow remain explicitly deferred.
- **Verified:** `flutter analyze` (0 new issues, same 35 pre-existing info-level lints); `flutter test --exclude-tags=live` (161 passed/1 skipped, up from 156 — 5 new tests in `backup_crypto_test.dart` covering encrypt/decrypt round-trip, wrong-passphrase failure, tampered-blob failure, truncated-blob failure, and a PBKDF2 timing benchmark). The actual sign-in/upload/download flow cannot be exercised by the automated suite without live Firebase + a real Google account + the console setup above — not claimed as covered.

## 2026-09-07 — In-app RAG chat (backlog B1)

- **Type:** feature
- **Area:** chat, learn, ai
- **Files (all new except the additive registrations):** `chat_message.dart` (+ generated `.g.dart`), `chat_repository.dart`, `built_in_chat_quota.dart`, `chat_service.dart`, `chat_screen.dart`, `test/built_in_chat_quota_test.dart`, `test/chat_service_test.dart`; additive edits to `app_router.dart` (+1 route), `app_providers.dart` (+2 providers), `isar_service.dart` (+1 schema), `app_exception.dart` (+1 subclass); `app.dart` (new `ChatEntryFab` wired into the global `Stack` alongside `GenerationTopBanner`), new `chat_entry_fab.dart`.
- **Problem / Goal:** Ship backlog B1 — an in-app assistant for follow-up questions on the learner's modules, quizzes, and library content, without duplicating the existing hardened AI-provider/quota/RAG infrastructure.
- **Solution:**
  - **Scope (v1):** one continuous chat thread per user, not multiple named threads — matches B1's actual ask, avoids thread-management UI.
  - **Persistence:** new `ChatMessage` Isar collection (`role`, `text`, `createdAt`, optional `contextRef`), registered additively in `IsarService`'s schema list and `clearLearningData()`. `ChatRepository` mirrors `FlashcardRepository`'s shape (`getHistory`, `appendMessage`).
  - **LLM call:** reuses `LlmManager.completeJson` unchanged — the chat system prompt instructs the model to reply `{"reply": "..."}` only, and `ChatService.parseReply` extracts it. Deliberately avoids adding a parallel plain-text completion path across every provider file, since this project has invested heavily in the existing JSON-forcing path being reliable. RAG grounding, consent gating, and audit logging are delegated to the existing `AiRequestPipeline`/`RagContextBuilder` (`sanitizeTopic` → `ensureTokenBudget` → `buildRag` → `completeJson`), matching how the real call sites (`learning_orchestrator.dart`, `background_daily_tasks.dart`) already use the pipeline's granular methods rather than its unused `execute()` wrapper (which hardcodes the generation quota — incompatible with a separate chat quota).
  - **Quota:** new `BuiltInChatQuota` — structurally mirrors `BuiltInAiQuota` (rolling 24h window, persisted JSON sidecar, rewarded-ad bonus) but is fully independent, with its own state file (`built_in_chat_quota.json`) and allowance (8 free messages/day, +3 per rewarded ad, up to 3 ads/day). Never reads or writes `BuiltInAiQuota`'s state — the just-reduced 1/day generation quota is untouched by chat usage. BYOK providers are not limited by this, matching existing precedent.
  - **UI:** `ChatScreen` at route `/chat` — message bubbles, composer, loading/typing state, empty state.
  - **Global entry point:** a `ChatEntryFab`, wired once into `app.dart`'s existing `Stack` (added alongside item 3's `GenerationTopBanner` specifically to avoid touching Home/Learn/Settings screen files, which a parallel change in the same batch was editing). Listens to the app's `GoRouter` directly (`appRouter.routerDelegate`) to hide itself on onboarding, the chat screen itself, active quiz play, and the providers screen (which already has its own bottom-right FAB), and to clear the bottom nav bar's height on the Home/Learn/History shell routes.
- **Regression risks:** None expected — every touched shared file (`app_router.dart`, `app_providers.dart`, `isar_service.dart`, `app_exception.dart`) only gained new, additive members; no existing route, provider, schema entry, or exception was changed. `AppException` is a `sealed class`, so the new `BuiltInChatQuotaExceededException` had to live in `app_exception.dart` itself rather than a new file — the only non-new-file edit besides the registrations.
- **Verified:** `flutter analyze` (0 new issues), `flutter test --exclude-tags=live` (156 passed/1 skipped/0 failed, up from 145 before this item — 15 new tests: 9 for `BuiltInChatQuota` allowance/rollover/bonus math, 6 for `{"reply": "..."}` parsing including markdown-fence and non-JSON fallback cases). Live chat replies not tested end-to-end (would burn real API quota) — a known, disclosed limitation, not a gap in the automated suite.

## 2026-08-29 — ASO report fact-check; Play Store listing revision

- **Type:** enhancement
- **Area:** store listing (docs only — no app/website code)
- **Files:** `docs/store/LISTING.md`
- **Problem / Goal:** User pasted an externally-sourced "ASO strategy report" covering Play Store metadata, Android Vitals thresholds, "Firebase App Indexing," and Custom Store Listings. Several claims looked fabricated or outdated (particularly the Firebase App Indexing section, which cited what looked like a defunct API and a garbled file path) — fact-checked every concrete, falsifiable claim against Google's own current docs before acting on any of it, rather than implementing on faith.
- **Findings (fact-checked against real Google docs):**
  - **Confirmed real:** Android Vitals bad-behavior thresholds (crash rate <1.09%, ANR rate <0.47%, rolling 28-day window); target SDK 36 (Android 16) requirement by 2026-08-31; Custom Store Listings support up to 50 listings, and organic-search-term targeting for a CSL is a real (if misdescribed) option — it's a post-click conversion lever, not a ranking mechanism, contrary to how the report framed it.
  - **Confirmed fabricated/outdated:** "Firebase App Indexing" (the `Indexables.noteDigitalDocumentBuilder()`/`FirebaseAppIndex.getInstance().update()` code) — this library was discontinued years ago per Firebase's own docs; the real 2026 replacement is Android App Links + a `.well-known/assetlinks.json` file, not any Firebase SDK call. The report's claimed 50-character Play Store title limit is also wrong — the real limit is 30 (confirmed on Google's listing-requirements page), matching what this repo's docs already had.
  - **Target SDK already compliant:** confirmed `android/app/build.gradle.kts` uses Flutter's dynamic `flutter.targetSdkVersion`, and the installed Flutter 3.47.1 defaults it to 36 — no code change needed.
  - **App Links deliberately not implemented:** traced the app's actual `DeepLinkHandler`/router and found no in-app route matches the website's real pages (`/privacy`, `/terms`, `/games`, `/games/dino`, `/`). Enabling site-wide Android App Links as the report described would hijack real visitors' taps into a broken in-app screen instead of the actual page. User confirmed: skip for now, revisit only with a genuine shareable in-app destination and a narrower reserved path.
- **Solution:** Revised the Play Store title/short description in `docs/store/LISTING.md` toward differentiator keywords ("Rivox: AI Study Plan & Quiz" / "Generate personalized AI study plans, quizzes, and voice interview drills.") — both lengths verified programmatically against the real limits (27/30, 74/80) — consistent with the 2026-08-29 SEO audit's finding that "Learn Anything" branding collides with unrelated existing products. Documented the real, actionable Play Console items (CSL targeting, Vitals monitoring) as manual next steps, and explicitly recorded what NOT to implement so the fabricated advice doesn't get acted on later.
- **Regression risks:** None — docs only, no app or website code changed this pass.
- **Verified:** All 5 concrete claims individually checked against Google's own current documentation (not assumed); title/description candidate lengths measured programmatically, not eyeballed.

## 2026-08-29 — Website SEO audit and fixes

- **Type:** enhancement
- **Area:** hosting (website)
- **Files:** new `hosting/robots.txt`, `hosting/sitemap.xml`; `hosting/index.html`, `hosting/privacy/index.html`, `hosting/terms/index.html`, `hosting/games/index.html`, `hosting/games/dino/index.html`, `hosting/styles.css`
- **Problem / Goal:** User asked to audit and optimize the site to rank for "all relevant keywords." Verified via `site:learn-anything-43970.web.app` search that the site is **not indexed by Google at all** — the single biggest issue, ahead of any on-page optimization. Also found via keyword research that both brand terms collide hard with unrelated existing products: "Rivox" is used by ~6 other unrelated apps (GPS tracker, AI stock app, screen-time app, messenger, a medical trial), and "Learn Anything" collides with several existing learning-platform domains (learnanything.com/io/xyz) already ranking for that exact phrase. Bare-brand or generic head-term (#1) ranking is not realistic; long-tail feature-specific phrases are the winnable target.
- **Solution:**
  - Added `robots.txt` (with sitemap reference) and `sitemap.xml` (all 5 real pages) — neither existed before.
  - Every page: added a self-referencing `<link rel="canonical">`, Open Graph `og:url`, and Twitter Card meta tags (none existed before).
  - Homepage: added `MobileApplication` + `FAQPage` JSON-LD structured data (both validated as parseable JSON); added a real FAQ section (content sourced from `docs/store/LISTING.md`'s verified feature copy, mirrored exactly in the schema per Google's structured-data requirement); refined title/meta description to lead with winnable long-tail differentiators (BYOK AI quiz generation, AI voice interview practice) identified via keyword research, rather than only generic branding.
  - Games pages: refined title/description toward "free browser dino game / endless runner, no download" phrasing — a genuinely winnable, high-traffic-potential niche independent of and not diluting the core app keywords.
  - Fixed empty `alt` on two hidden (CSS `display:none`) sprite `<img>` tags on the Dino Run page.
- **Regression risks:** None — additive metadata/pages only, no existing markup removed. Canonical URLs point at the current live `learn-anything-43970.web.app` domain (the planned `learnanything.app` custom domain isn't DNS-live yet per `app_constants.dart`'s own comment) — must be updated site-wide once that domain attaches, otherwise canonicals would point to a URL that no longer matches the served page.
- **Verified:** JSON-LD blocks parsed with `JSON.parse` (both valid); HTML tag balance checked programmatically on all 5 touched pages; local static-server route check confirms `/robots.txt`, `/sitemap.xml`, and all pages resolve. Cannot verify actual Google indexing/rich-result eligibility from this environment — that requires Search Console (needs the site owner's Google account) after deploy.
- **Not done (needs the user):** Google Search Console verification + sitemap submission; attaching the `learnanything.app` custom domain; any larger content build-out (blog, comparison pages) that the research flagged as what actual top-ranking competitors do at scale — flagged as a follow-up decision, not started unprompted given the scope.

## 2026-08-29 — Website: native ads, opt-in support ad, mini games (Dino Run)

- **Type:** feature
- **Area:** hosting (website, not the app)
- **Files:** `hosting/ads.js`, `hosting/index.html`, `hosting/styles.css`, `hosting/privacy/index.html`, `hosting/terms/index.html` (cache-bust bump only), new `hosting/games/index.html`, `hosting/games/dino/index.html`, `hosting/games/vendor/trex/*` (vendored third-party)
- **Problem / Goal:** Add native ads and an opt-in "support Rivox" ad placement to the marketing site, plus a mini endless-runner game (Dino Run) with a non-disruptive ad below it.
- **Solution:**
  - `ads.js` gained 3 new configurable slot keys (`native`, `support`, `gamesBottom`) — all placeholders requiring a real AdSense **In-article** ad unit to be created per slot (documented in the file's own header, matching the existing `homeBottom` placeholder pattern). Refactored the ad-wiring logic into a shared `wireAndPush()` used both by the page-load pass and a new `LA_ADSENSE.reveal(key, container)` for lazy, on-demand ad loading.
  - Homepage: added a native (in-article) ad between Features and Support, and a "View a sponsor message" button in the Support section that lazily loads a dedicated ad unit only when clicked — an honest, AdSense-policy-safe interpretation of "support by watching an ad" (no click-baiting language, no gated/rewarded content, since standard AdSense has no rewarded-video mechanic the way AdMob does in the app).
  - New `/games` hub and `/games/dino` — a real, working Dino Run endless runner. Vendored (unmodified) from `wayou/t-rex-runner` (BSD-3-Clause, itself based on Chromium's offline dinosaur game) under `hosting/games/vendor/trex/`, with the original `LICENSE` file kept alongside and credited on the game page. A native ad sits below the game in normal page flow (not an overlay), so it never interrupts gameplay.
- **Regression risks:** The 3 new ad slots stay inert (hidden via `hideBanner`) until real AdSense In-article unit IDs are pasted into `ads.js` — no broken ad requests ship. Vendored game assets add ~6KB (sprites) + ~90KB (game JS, mostly embedded base64 audio) to the site; not part of the Flutter app build.
- **Verified:** Local static-server route check (`/games`, `/games/dino`, all vendored asset paths) all resolve 200 under Firebase Hosting's `cleanUrls` convention; HTML tag balance checked programmatically (div/main/body/html open/close counts match) on all 3 touched/new pages — no visual/browser test possible from this environment.

## 2026-08-25 — Article bookmarks

- **Type:** feature
- **Area:** learn, daily content
- **Files:** `article_bookmark_store.dart`, `saved_articles_screen.dart`, `resource_webview_screen.dart`, `daily_content_detail_screen.dart`, `learn_screen.dart`, `app_router.dart`, `app_providers.dart`, `main.dart`, l10n
- **Problem / Goal:** Users wanted to save articles from daily picks and in-app reading for later.
- **Solution:** Local JSON bookmark store; bookmark toggle in article reader and daily pack; **Saved articles** entry on Learn tab; `/saved-articles` list screen opens saved URLs in-app.
- **Regression risks:** Bookmarks are device-local only (cleared with app data); no sync. WebView allowlist unchanged.
- **Verified:** Manual compile path; l10n keys added to all ARBs.

## 2026-08-24 — Voice interview hub (HR/Tech, captions, one-time use)

- **Type:** feature
- **Area:** career / interview
- **Files:** `voice_interview_hub_screen.dart`, `voice_interview_theme.dart`, `voice_interview_entitlement.dart`, `interview_persona.dart`, `interview_voice_input_bar.dart`, `interview_feedback_buttons.dart`, `quiz_play_screen.dart`, `results_screen.dart`, `prompt_builder.dart`, `learning_orchestrator.dart`, `skill_matrix_screen.dart`, `app_router.dart`, l10n
- **Problem / Goal:** Voice interview was a hidden drill button with no persona choice, no live caption UX, no HR vs technical results, no one-time free session, and no in-flow feedback mail.
- **Solution:** New `/career/voice-interview` hub with futuristic dark UI; HR vs Technical interviewer cards; live caption panel with waveform while recording; 1 free voice session per install (`VoiceInterviewEntitlement`); persona-specific prompts and results headers; Write feedback / Report issue mailto on results and locked hub; Career matrix primary Voice interview CTA.
- **Regression risks:** Whisper remains batch STT (not true streaming); entitlement persists locally (reinstall resets); LLM rubric scoring quota unchanged; text interview drills unlimited via `/career/drill/create`.
- **Verified:** `flutter analyze` on touched paths.

## 2026-08-24 — Voice interview Whisper STT

- **Type:** feature
- **Area:** career / interview
- **Files:** `built_in_whisper_config.dart`, `whisper_stt_service.dart`, `interview_voice_input_bar.dart`, `drill_create_screen.dart`, `quiz_play_screen.dart`, `app_providers.dart`, l10n, `.cursor/skills/interviewer-voice/SKILL.md`, `docs/BUILT_IN_AI.md`
- **Problem / Goal:** B2 voice interview was “Coming soon”; user supplied NVIDIA Whisper nvapi key for spoken interview answers.
- **Solution:** `WHISPER_API_KEY` dart-define; record WAV → NVIDIA `/v1/audio/transcriptions` (`openai/whisper-large-v3`); Career **Voice interview** navigates with `?voice=1`; mic bar on open questions; existing rubric scores transcribed text. Agent skill documents architecture.
- **Regression risks:** Key must stay dart-define only; mic permission required; Whisper is batch not realtime; LLM scoring quota unchanged for Built-in.
- **Verified:** `flutter analyze` on touched paths.

## 2026-08-23 — Product backlog + 27-bug workstream retro

- **Type:** feature (docs only)
- **Area:** docs
- **Files:** `docs/BACKLOG.md`, `docs/logs/RETRO_2026-08-23.md`, `docs/PROJECT_LOG.md`
- **Problem / Goal:** Capture deferred / Coming soon / residual work from the 27-bug + hosting + ads batch, and write a short retro.
- **Solution:** Living backlog (chatbot, voice interview, local LLM, l10n/ARB durability, article-relevance residual, leftover `study_alarm` channel, daily-quiz sequencing, device QA, ad fill, AdSense slots) plus dated retro. Chatbot and voice remain not built.
- **Regression risks:** None — documentation only.
- **Verified:** Docs only.

## 2026-08-23 — Backlog: in-app learning chatbot

- **Type:** feature (backlog only — not built)
- **Area:** chat, learn, ai
- **Files:** this log; `docs/BACKLOG.md` (B1)
- **Problem / Goal:** Users asked for a chatbot to ask follow-up questions about modules, quizzes, and uploaded library files.
- **Solution / feasibility:** Feasible as a later premium or quota-gated feature: reuse Built-in/BYOK `LlmManager.completeJson`, RAG from `AiRequestPipeline` + library chunks, and the existing 24h generation quota (each turn would consume quota unless a separate chat budget is added). Main risks are cost/quota burn, hallucination unless grounded, and a new persistence model for threads. **Do not ship a chatbot in this release.** Tracked as backlog item B1.
- **Regression risks:** None — documentation only.
- **Verified:** Research note only.

## 2026-07-26 — Library-first learning, interview grounding, From my content

- **Type:** feature
- **Area:** learn, career/interview, library, quota, daily content
- **Files:** `knowledge_vector_store.dart`, `rag_context_builder.dart`, `learning_orchestrator.dart`, `drill_create_screen.dart`, `learn_screen.dart`, `path_detail_screen.dart`, `built_in_ai_quota.dart`, `background_daily_tasks.dart`, `daily_content_*`, `knowledge_repository.dart`, l10n, `docs/PLAY_LAUNCH_GUIDE.md`
- **Problem / Goal:** Prefer uploaded resume/JD/notes over bare goal topics; self-intro drills; rolling 24h Built-in quota with background restore; daily pack quota/ads; path completion + content-based path shortcut; Play-ready release.
- **Solution:** Source-type RAG boost; resume/JD validation; interview self-intro question + company from JD; Learn �From my content� (grounded); path-complete CTA; epoch refresh after modules; transactional website index; 24h quota + Workmanager; daily pack Built-in preflight.
- **Regression risks:** Grounded mode needs library consent; resume heuristics may reject atypical CVs; Workmanager 15m minimum for quota restore; Built-in key still extractable from APK.
- **Verified:** `flutter analyze` on touched paths � 0 errors.

## 2026-07-22 � Daily content notifications + History Notifications

- **Type:** feature
- **Area:** notifications, history, engagement, background
- **Files:** `daily_content_service.dart`, `daily_content_scheduler.dart`, `background_daily_tasks.dart`, `notification_history_store.dart`, `history_screen.dart`, `main.dart`, l10n
- **Problem / Goal:** Engage users with a daily article/video push and a place to re-open past notifications.
- **Solution:** Once-per-day AI content pick (validated URL) + Workmanager task; local notify; JSON notification history; History tab SegmentedButton Quizzes | Notifications.
- **Regression risks:** Background generation needs network and goals; iOS background limited vs Android Workmanager.
- **Verified:** Static wiring + analyze on history/background paths.

## 2026-07-21 � Structured markdown module notes + cache

- **Type:** feature
- **Area:** learn, ai
- **Files:** `learning_orchestrator.dart`, `module_notes_cache.dart`, `path_detail_screen.dart`, l10n (`moduleNotesNoTranscriptFooter`)
- **Problem / Goal:** Module notes were plain text, in-memory only, and could leak `usedTranscript: false` into the body; Summarize button misaligned vs Module quiz.
- **Solution:** `ModuleNotesResult` with markdown JSON (`notes` + `source`); bottom sheet `Markdown` + theme styles; disk cache per `pathId+moduleIndex`; muted no-transcript footer; full-width Outlined Summarize above Primary quiz.
- **Regression risks:** Summarizer still uses Built-in/BYOK quota; footer only when `!usedTranscript`; cache survives regenerate unless user re-triggers with regenerate flag.
- **Verified:** `flutter analyze` on touched paths.

## 2026-07-21 � Tamil locale + mandatory goal topics + topic guardrail

- **Type:** feature
- **Area:** locale, onboarding, quiz, learn, ai
- **Files:** `supported_languages.dart`, `app_localizations.dart`, `learner_goal_guard.dart`, `topic_goal_guardrail.dart`, `welcome_screen.dart`, `create_quiz_screen.dart`
- **Problem / Goal:** Ship Tamil for app + quiz AI; require real syllabus/skills/topics; smarter on-goal checks.
- **Solution:** Tamil registered and ordered second; no onboarding skip; Create Quiz starts processing then guardrail; contextual topic hints from goals.
- **Regression risks:** Tamil UI strings may still have some legacy mojibake in generated dart; quiz AI language name is correct.
- **Verified:** Analyze clean on touched paths.

## 2026-07-20 � Module summarizer + goal relevance gate

- **Type:** feature
- **Area:** learn, quiz, ai
- **Files:** `learning_orchestrator.dart`, `youtube_transcript_fetcher.dart`, `topic_goal_relevance.dart`, `path_detail_screen.dart`, `create_quiz_screen.dart`, l10n
- **Problem / Goal:** Learners needed structured module notes (preferring video transcript) and Create Quiz needed to stay on-goal.
- **Solution:** `summarizeModule` fetches YouTube timedtext when possible, then AI notes sheet on unlocked modules; Create Quiz blocks off-goal topics and confirms borderline ones.
- **Regression risks:** Captions missing falls back to titles/links; summarizer uses Built-in/BYOK quota like other JSON completes.
- **Verified:** Analyze clean on touched paths; manual smoke of Summarize CTA recommended.

## Backfill � Shipped before 2026-07-09

- **AI-native quiz generation** � BYOK multi-provider (OpenAI, Gemini, Claude, Grok, DeepSeek, OpenRouter, custom)
- **Self-healing AI** � retry, circuit breaker, fallback provider, prompt simplification (`lib/core/healing/`)
- **Quiz of the day** � daily challenge on dashboard
- **Learning paths** � AI-generated modules with practice quizzes and resources
- **Multiplayer** � Firestore rooms (`lib/features/multiplayer/`)
- **Exam prep module** � syllabus, study plan, mock exams (`lib/features/exam/`)
- **Career prep module** � skill matrix, interview drills (`lib/features/career/`)
- **Personalization** � on-device telemetry, recommendation engine, dashboard section planner
- **Local-first storage** � Isar DB, secure API key storage
- **Opt-in anonymized analytics** � Firestore sync when enabled
- **Smart reminders (baseline)** � per-weekday scheduling, exam countdown, QOTD notifications

## 2026-07-09 � Project log workflow

- **Type:** feature
- **Area:** docs
- **Files:** `docs/PROJECT_LOG.md`, `docs/logs/*`, `.cursor/rules/project-log.mdc`
- **Problem / Goal:** No change history; risk of regressions across features.
- **Solution:** Structured logs + cursor rule requiring read-before / write-after.
- **Regression risks:** None.
- **Verified:** Files created.

## 2026-07-09 � Reminder popup and alarm scheduling

- **Type:** feature
- **Area:** reminders
- **Files:** `lib/features/reminders/presentation/reminder_setup_sheet.dart`, `lib/core/services/notification_service.dart`, `lib/core/services/reminder_preferences.dart`, `android/app/src/main/AndroidManifest.xml`
- **Problem / Goal:** Reminders buried in settings; inexact scheduling; no permission flow.
- **Solution:** Set Reminder button opens sheet on dashboard/settings; alarm mode with exact scheduling; notification permission request; snooze action; tap opens dashboard.
- **Regression risks:** Exam countdown and QOTD channels unchanged; verify daily reminders on Android 13+.
- **Verified:** Code compiles; device alarm test recommended.

## 2026-07-09 � Guidance layer (onboarding, help, legal, tour)

- **Type:** feature
- **Area:** guidance, onboarding, legal, learn
- **Files:**
  - `lib/core/constants/provider_guide_registry.dart`, `lib/core/guidance/*`
  - `lib/shared/widgets/guidance/*` � provider guide, dynamic app explainer, empty states, adaptive banner
  - `lib/features/guidance/presentation/*` � coach marks, help center, what's new
  - `lib/features/legal/presentation/legal_document_screen.dart`, `assets/legal/*`
  - `lib/features/onboarding/presentation/welcome_screen.dart`, `onboarding_provider_step.dart`
  - `lib/features/shell/presentation/app_shell.dart`, `lib/features/learn/presentation/learn_screen.dart`
  - `lib/data/remote/ai/path_prompt_builder.dart`, `learning_orchestrator.dart`
  - `lib/l10n/app_en.arb`, `app_localizations*.dart`
  - `pubspec.yaml` � `flutter_markdown`, `tutorial_coach_mark`
- **Problem / Goal:** Users stalled without API key help, legal trust, product tour, or deeper learning paths.
- **Solution:** Provider Guide Hub with external-link confirm; in-app privacy/terms; legal consent on onboarding; first-run coach marks + What's New; dynamic app preview on goal step; Learn path depth selector (6/10/12 modules); help center and settings replay tour.
- **Regression risks:** Tour timing on slow devices; legal consent blocking skip until accepted; path generation token cost with 12 modules; non-English l10n uses English fallback for new strings.
- **Verified:** `flutter pub get`; l10n patched across locales; release APK held until full device QA.

## 2026-07-10 � AI Platform layer

- **Type:** feature
- **Area:** ai_platform, security, governance
- **Files:** `lib/core/ai_platform/*`, `assets/ai/ai_policy_v1.json`, `lib/data/local/models/ai_audit_event.dart`, `lib/data/local/models/ai_usage_daily.dart`, `lib/core/providers/ai_platform_providers.dart`, `lib/data/remote/ai/learning_orchestrator.dart`, `lib/core/services/usage_tracker.dart`, `lib/main.dart`
- **Problem / Goal:** No centralized AI governance, prompt security, audit trail, or token budgeting across LLM calls.
- **Solution:** `AiPolicyRegistry` (versioned JSON caps), `PromptFirewall`, `OutputValidator`, `AiAuditLog` (Isar), `RagContextBuilder`, `AiRequestPipeline` middleware; persisted daily usage via `AiUsageDaily`; economy mode and send-chunks consent in Settings.
- **Regression risks:** Blocked prompts false positives; token cap blocking legitimate use; audit DB growth on heavy use.
- **Verified:** `flutter analyze` on touched modules; manual policy-cap and economy-mode QA recommended.

## 2026-07-10 � Personal Knowledge Base + RAG

- **Type:** feature
- **Area:** library, career, exam, learn
- **Files:** `lib/data/knowledge/*`, `lib/data/local/models/knowledge_source.dart`, `document_chunk.dart`, `user_website.dart`, `lib/data/vector/knowledge_vector_store.dart`, `lib/data/local/repositories/knowledge_repository.dart`, `lib/features/library/presentation/my_library_screen.dart`, `lib/features/learn/presentation/resource_webview_screen.dart`, `lib/core/agents/goal_agent.dart`, quiz/path orchestrator RAG hooks
- **Problem / Goal:** No document ingestion, chunk-level RAG, or user website indexing for grounded generation across goal modes.
- **Solution:** Upload txt/md/pdf; section-aware chunking; `KnowledgeVectorStore` with hash embeddings; `MyLibraryScreen` hub + entry points on career/exam/learn; RAG prepended to quiz, path, and GoalAgent prompts; citation chunk IDs on quiz sessions; user website allowlist in WebView (parallel to official domains).
- **Regression risks:** Large PDF index time; website fetch failures; Isar migration on upgrade; webview allowlist confusion with official domains.
- **Verified:** `build_runner` for new schemas; device QA for upload ? grounded quiz with citations.

## 2026-07-12 � Hybrid local LLM (MLC) + explicit engine choice

- **Type:** feature
- **Area:** ai, onboarding, settings, android
- **Files:** `docs/MLC_ANDROID_SETUP.md`, `android/app/build.gradle.kts`, `android/settings.gradle.kts`, `android/app/src/main/kotlin/.../llm/*`, `android/app/src/mlcStub|mlcEnabled/.../LocalLLMEngine.kt`, `lib/core/services/llm_manager.dart`, `ai_engine_mode_store.dart`, `ai_readiness_service.dart`, `lib/data/local_llm/local_llm_channel.dart`, `lib/data/remote/ai/providers/local_mlc_provider.dart`, `learning_orchestrator.dart`, `onboarding_provider_step.dart`, `providers_screen.dart`, l10n strings
- **Problem / Goal:** App was cloud-BYOK only; need on-device MLC as a first-class engine with an explicit user choice (never silent auto-route from API key presence).
- **Solution:** Kotlin `LocalLLMEngine` / RAM guard / `DownloadManager` + MethodChannel; Dart `LlmManager` routes by persisted `ai_engine_mode`; onboarding two-path UX and Settings engine selector; optional `mlc4j` Gradle include when packaged.
- **Regression risks:** Onboarding skip still allowed without choosing an engine (generation then prompts CTA); `AiStatusBadge` offline until mode chosen; cloud quiz/path paths unchanged when mode is cloud; arm64-only NDK filter; release minify needs MLC keep rules when `mlc4j` present; stub builds return clear native-not-packaged errors.
- **Verified:** IDE lints clean on touched Dart; full `flutter analyze` / device QA with packaged `mlc4j` recommended.

## 2026-07-24 � Android deep links via app_links
- **Type:** feature
- **Area:** deep links, android, routing
- **Files:** `pubspec.yaml`, `android/app/src/main/AndroidManifest.xml`, `lib/main.dart`, `lib/core/services/deep_link_handler.dart`
- **Problem / Goal:** Open the app from `learnanything://` URIs (cold/warm) and route via GoRouter.
- **Solution:** Add `app_links`; VIEW/BROWSABLE intent-filter with scheme `learnanything` on MainActivity (keep MAIN/LAUNCHER); bind and start `DeepLinkHandler` next to `NotificationService.bindRouter` in `main.dart`.
- **Regression risks:** Notification tap routing via `NotificationService.bindRouter` must remain; MAIN/LAUNCHER filter must stay; cold-start deep link must not race splash/onboarding navigation incorrectly.
- **Verified:** `flutter pub add app_links` succeeded (`app_links: ^7.0.0`); manifest + main wiring inspected.
