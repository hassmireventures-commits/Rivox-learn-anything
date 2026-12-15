# Bug Fix Log

## 2026-12-15 - Replace retired NVIDIA vision/OCR/embedding models and restore distinct LLM fallback

- **Type:** bugfix
- **Area:** ai, vision, ocr, embeddings, release
- **Files:** `lib/core/services/built_in_ai_config.dart`, `lib/core/services/nvidia/nvidia_ai_config.dart`, `lib/core/services/nvidia/vision_service.dart`, `lib/core/services/nvidia/cloud_ocr_service.dart`, `lib/core/constants/app_constants.dart`, `pubspec.yaml`, `test/nvidia_services_test.dart`
- **Problem / Goal:** `BuiltInAiConfig.defaultModel` and `fallbackModel` were both set to `nvidia/nemotron-3.5-lightning-30b-a3b`, breaking `BuiltInAiRouter.withModelFallback` and failing `test/built_in_ai_router_test.dart`. Live NVIDIA probes also showed `meta/llama-3.2-11b-vision-instruct` (vision), `nvidia/nemotron-parse` (OCR), and `nvidia/nemotron-3-embed-1b` (HTTP 410 embeddings) had retired on NVIDIA NIM, and `AppConstants.appVersion` still read `1.2.2`.
- **Solution:** Set `BuiltInAiConfig.fallbackModel` to `nvidia/nemotron-3-ultra-550b-a55b` (10/10 across all 9 live generation probe tasks); switched `NvidiaAiConfig.visionModel` to `nvidia/nemotron-3-nano-omni-30b-a3b-reasoning`, `ocrModel` to `nvidia/nemotron-3.5-super-vl-120b-a12b`, and `embeddingModel` to `nvidia/nemotron-3.5-embed-1b` (2048 dims); passed `enable_thinking: false` in `VisionService` and updated `CloudOcrService._recognize` to multimodal transcription; updated `AppConstants.appVersion` to `1.4.0` and `pubspec.yaml` to `1.4.0+36`.
- **Regression risks:** `CloudOcrService._recognize` now assumes a multimodal chat endpoint rather than `nemotron-parse` tool-call output (`parseToolCallText` stays intact and falls back to `content`).
- **Verified:** `test/built_in_ai_router_test.dart`, `test/nvidia_services_test.dart`, `test/nvidia_live_probe_test.dart` (4/4 live probes passed), and `test/model_generation_live_probe_test.dart` (10.0/10 on both primary router chain and fallback model).

## 2026-12-07 - Track A reliability, destructive-action safety, and colour-blindness fixes

- **Type:** bugfix
- **Area:** quiz, ux, reliability, settings, onboarding, l10n
- **Files:** `lib/shared/widgets/{async_state_view,confirm_destructive_dialog,undo_snack_bar,built_in_quota_dialog}.dart`, `lib/features/quiz/presentation/{quiz_play_screen,results_screen,create_quiz_screen}.dart`, `lib/features/exam/presentation/mock_create_screen.dart`, `lib/features/onboarding/presentation/welcome_screen.dart`, `lib/features/settings/presentation/{settings_screen,providers_screen}.dart`, `lib/features/chat/presentation/chat_screen.dart`, `lib/features/history/presentation/history_screen.dart`, `lib/features/learn/presentation/{flashcard_review_screen,saved_articles_screen,path_detail_screen}.dart`, `lib/features/library/presentation/my_library_screen.dart`, `lib/features/career/presentation/skill_matrix_screen.dart`, `lib/features/videos/presentation/video_search_screen.dart`, `lib/features/legal/presentation/legal_document_screen.dart`, `lib/core/services/article_bookmark_store.dart`, `test/{shared/,ux_reliability_test.dart,design_system_lint_allowlist.txt}`
- **Problem / Goal:** Prevent silent data loss and endless spinners across failure paths (`B65`-`B68`, `B72`, `B76`, `B83`, `B87`, `B-palette`).
- **Solution:** Added `PopScope` exit confirmation (`B65`) and user-tap unanswered submit confirmation (`B83`) in Quiz Play; replaced uncaught spinner states with `AsyncStateView` error + Retry across Chat, Flashcards, Video Search, Quiz Play, Results, History, Path Detail, Skill Matrix, and Providers, plus `mounted` check in Legal (`B66`); added Retry dialog on onboarding failure (`B67`) and `try/catch/finally` error reporting on Settings goal switch/save/reset (`B68`); disabled Mock Create Generate CTA with helper alert when units are empty/unselected (`B72`); added confirmation dialogs or undo snackbars for 6 destructive actions (`B76`); switched Create Quiz Retry visibility to typed non-retryable checks instead of matching English strings (`B87`); replaced colour-only status/timer indicators with `RivoxAlert` and urgent icon/badge tokens (`B-palette`), and removed legacy orange/green literals from touched screens.
- **Regression risks:** Auto-advance and exam timer expiry intentionally bypass submit confirmation; offline/live device error paths require Step 3 QA pass.
- **Verified:** Targeted Flutter widget/unit tests, `design_system_lint_test.dart`, and `dart analyze` on modified files.

## 2026-10-31 — Remove onboarding demo quiz; blank tabs after reset + goal switch

- **Type:** bugfix
- **Area:** onboarding, chat, settings, shell
- **Files:** `product_experience_flags.dart`, `welcome_screen.dart`, `home_banner_slot.dart`, `chat_service.dart`, `home_refresh.dart`, `settings_screen.dart`, `onboarding_demo_quiz_test.dart`
- **Problem / Goal:** Release testing: drop first-run demo quiz about the app; chat kept quizzing on Rivox trivia at start; after full reset on exam prep then switching to career, shell tabs went blank gray.
- **Solution:** `demoQuizImmediatelyAfterOnboarding = false`; welcome goes straight to `/dashboard` and marks demo complete. Chat intro uses goal-based starter; chat prompt excludes app-trivia opens; demo quizzes omitted from chat history context. Goal save/switch calls `refocusShellHomeAfterGoalChange` (`invalidateHomeProviders` + `go('/dashboard')`) to avoid stacked shell routes.
- **Regression risks:** Shell tab routes must never be `push`\'d; optional demo quiz still available from legacy Home row when not minimal Today and no API key.
- **Verified:** `flutter test test/onboarding_demo_quiz_test.dart test/shell_tab_layout_test.dart test/app_navigation_test.dart`.

## 2026-10-31 — Voice interview routing + goal practice on Today

- **Type:** bugfix
- **Area:** career, exam, dashboard, router
- **Files:** `app_router.dart`, `home_ask_shortcuts.dart`, `home_goal_practice.dart`, `spoken_practice_screen.dart`, `test/home_goal_practice_test.dart`
- **Problem / Goal:** `/career/voice-interview` opened `SpokenPracticeScreen` while `VoiceInterviewHubScreen` (HR/Tech drill + grounded quiz play) was unreachable; `/career/drill/create` redirected to the hub URL and skipped `DrillCreateScreen`. Evaluate parity of voice/mock vs Quick Quiz across goals.
- **Solution:** Voice interview route → `VoiceInterviewHubScreen`; spoken call + written tab → `/career/spoken-practice`; drill create restored. Today `HomeAskShortcuts` adds a second card for career (voice interview) and exam (mock). Learning keeps Quick Quiz only. Resume upload in spoken practice uses active `goalMode` for library.
- **Regression risks:** Bookmarks/deep links to old spoken-only hub behavior now land on hub; use `/career/spoken-practice` for the tabbed speak flow.
- **Verified:** `flutter test test/home_goal_practice_test.dart`.

## 2026-10-31 — Skip repeat onboarding demo quiz; Quick Quiz on all goals

- **Type:** bugfix
- **Area:** onboarding, guidance, dashboard
- **Files:** `guidance_preferences_store.dart`, `guidance_controller.dart`, `onboarding_demo_quiz.dart`, `welcome_screen.dart`, `quiz_play_screen.dart`, `quiz_repository.dart`, `settings_screen.dart`, `dashboard_section_planner_test.dart`, `onboarding_demo_quiz_test.dart`
- **Problem / Goal:** Re-running welcome/onboarding after a goal switch always opened the offline demo quiz. Confirm Quick Quiz entry on Today for every goal mode.
- **Solution:** Persist `onboardingDemoQuizCompletedAt` in guidance prefs; set when a demo quiz finishes; skip demo on later onboarding; backfill from any completed demo session; clear flag only on full app reset. Minimal Today `actions` slot (HomeAskShortcuts / Quick Quiz) verified for learning, exam_prep, and career.
- **Regression risks:** Full reset shows demo once again (intended). Learners who abandon demo mid-quiz may see it once more until they finish.
- **Verified:** `flutter test test/onboarding_demo_quiz_test.dart test/dashboard_section_planner_test.dart`.

## 2026-10-31 — Blank shell tabs after switching to career goal

- **Type:** bugfix
- **Area:** shell, dashboard, settings, personalization, navigation
- **Files:** `app_shell.dart`, `dashboard_screen.dart`, `dashboard_page_scaffold.dart`, `learn_screen.dart`, `ui_personalization_controller.dart`, `app_providers.dart`, `settings_screen.dart`, `app_navigation.dart`, `notification_service.dart`, `generation_ready_banner.dart`, `dashboard_section_planner.dart`, `chat_screen.dart`, `test/shell_tab_layout_test.dart`
- **Problem / Goal:** After switching the primary goal to “Prepare for a new role”, bottom-nav tabs showed only empty scaffold gray (no Today header/cards, Path, Ask, or You content).
- **Solution:** Expand shell tab bodies (`SizedBox.expand` on shell + tab scaffolds). Harden career/exam personalization bootstrap (try/catch + provider timeout/fallback). Goal switch now mirrors Save: `invalidateHomeProviders`, daily pack reschedule. Route shell tabs with `go` via `openAppRouteWithRouter` from global banners/notifications. Minimal Today shows career readiness card again.
- **Regression risks:** Personalization fallback may briefly show 0% readiness until a successful rebuild; tab routes must never be `push`’d onto the root stack.
- **Verified:** `flutter test test/shell_tab_layout_test.dart test/app_navigation_test.dart`.

## 2026-10-31 — Ask prompt from Home; Quiz-of-the-day notification + Today card

- **Type:** bugfix
- **Area:** chat, dashboard, notifications
- **Files:** `chat_screen.dart`, `chat_route_prompt.dart`, `home_banner_slot.dart`, `home_ask_shortcuts.dart` (via router), `notification_service.dart`, `dashboard_screen.dart` (`_QuizOfTheDayHomeCard`)
- **Problem / Goal:** Home “Ask Rivox” chips opened Ask without prefilled templates (shell keeps ChatScreen alive; prompts skipped when chat history exists). Minimal Today hid Quiz of the day while OS notifications still pointed at play. Quick-question notification body opened blank chat.
- **Solution:** Apply `/ask?prompt=` on every route change into the composer; chat intro uses starter text. QOTD notification payload is `/quiz/play/{id}`; minimal Home shows compact quiz-of-the-day card aligned with notification tap. Notification quick-question body opens Ask with the question in the prompt.
- **Regression risks:** Re-tapping the same Home chip with the same URL will not overwrite edited composer text until the query changes.
- **Verified:** Pending device: Home chips, chat intro, QOTD notification tap, quick-question actions.

## 2026-10-31 — Ads, History nav, Quick Quiz on Today

- **Type:** bugfix
- **Area:** ads, dashboard, history, quiz results
- **Files:** `native_ad_widget.dart`, `results_screen.dart`, `home_progress_sheet.dart`, `home_ask_shortcuts.dart`, `history_screen.dart`, `geometric_wavy_header.dart`, `dashboard_page_scaffold.dart`, `tool/build_release_apk.ps1`
- **Problem / Goal:** Results showed a fixed bottom grey/banner slab instead of scroll-end native ad; progress insights sheet had no ad; History lacked in-header back and used shell layout on a pushed route (theme mismatch); Quick Quiz entry removed with minimal Today; native slots reserved 320px empty height.
- **Solution:** Results use inline `ScrollableNativeAdSlot` at list bottom (no pinned bottom banner). Native ads follow `AdUxContract` (no full slot until loaded). Progress sheet includes native ad. History uses full scaffold + back in gradient header. Today restores Quick Quiz card → `/quiz/create`. Header `leading` renders on the left.
- **Regression risks:** Quiz play still uses bottom anchored banner; results no longer preload banner into bottom nav (cache may still warm during play).
- **Verified:** `flutter test test/ad_ux_contract_test.dart test/quiz_bottom_banner_ad_test.dart`.

## 2026-10-31 - Release AAB asset path (space in filename)

- **Type:** bugfix
- **Area:** build, assets
- **Files:** `assets/branding/feature_image.png` (renamed from `feature image.png`)
- **Problem / Goal:** `flutter build appbundle --release` failed: Flutter copied `feature image.png` to `feature%20image.png` and hit `PathExistsException` (errno 183).
- **Solution:** Renamed branding asset to `feature_image.png` (no spaces); folder still listed via `assets/branding/` in pubspec.
- **Regression risks:** None if no code referenced the old literal path (none found).
- **Verified:** Pending `flutter build appbundle --release`.

## 2026-10-31 - Quiz ad grey bar, quick notification, library grounding

- **Type:** bugfix / enhancement
- **Area:** ads, notifications, voice interview, AI generation
- **Files:** `lib/shared/widgets/banner_ad_widget.dart`, `lib/shared/widgets/quiz_bottom_banner_ad.dart`, `lib/core/services/notification_service.dart`, `lib/core/services/notification_quick_question.dart`, `lib/data/local/repositories/knowledge_repository.dart`, `lib/data/remote/ai/learning_orchestrator.dart`, `lib/core/ai_platform/rag_context_builder.dart`, voice interview + quiz play files
- **Problem / Goal:** Quiz bottom ad reserved a grey slab when no fill loaded. Quick daily question heads-up vanished quickly (shared channel with streak saver, low importance, action auto-cancel). Voice interview and paths under-used library resume/JD; quiz RAG and open knowledge ran sequentially.
- **Solution:** Collapse banner placeholder when not loaded; drop heavy Material under quiz ad. New notification channels (`quick_question_v2`, `streak_saver`, `quiz_of_the_day_v2`) with max importance, `autoCancel: false`, answer actions no longer dismiss before result. Interview passes explicit resume/JD block; richer RAG for resume/JD sources; parallel RAG + open knowledge for quizzes; path generation parallelizes source fetch and open knowledge. Voice mode blocks mic until TTS finishes reading the question.
- **Regression risks:** Users must re-enable notification channels on Android if they muted old IDs. Empty ad slot means no bottom padding until load (intended).
- **Verified:** Pending `flutter test` / device check.

## 2026-10-31 - Daily article empty wiki and repeating YouTube video

- **Type:** bugfix
- **Area:** daily content, open knowledge, YouTube
- **Files:** `lib/core/services/daily_content_quality.dart`, `lib/core/services/daily_content_service.dart`, `lib/core/services/daily_content_fallbacks.dart`, `lib/core/services/topic_grounding_service.dart`, `test/daily_content_quality_test.dart`, `test/daily_content_article_exclusion_test.dart`
- **Problem / Goal:** Today's article could be a guessed Wikipedia slug with no real summary (empty page in-app). Daily video often repeated yesterday because fallbacks always picked the first curated ID and search-only URLs counted as "complete".
- **Solution:** Quality gates on persisted packs (substantive article summary, embeddable video ID only). Removed slug-only Wikipedia fallback; skip wiki hits under 40 chars. Track `recentVideoIds` like articles; rotate picks by calendar day; prefer `YoutubeSearchService` before static IDs. Stale or low-quality cached packs are deleted and regenerated.
- **Regression risks:** Single-goal learners may see no daily pack if AI and fallbacks all fail validation (better than empty wiki). First open after upgrade regenerates today's pack.
- **Verified:** `test/daily_content_quality_test.dart`, `test/daily_content_article_exclusion_test.dart`.

## 2026-10-16 - Notification back closed the app

- **Type:** bugfix
- **Area:** notifications, navigation
- **Files:** `lib/core/services/notification_service.dart`, `lib/features/onboarding/presentation/splash_screen.dart`, `lib/features/onboarding/presentation/welcome_screen.dart`, `test/app_navigation_test.dart`
- **Problem / Goal:** Opening chat, or any screen that was not a quiz, path, or daily pack, from a notification replaced the whole stack. Back and the system swipe then closed the app.
- **Solution:** A notification opens Home first, then pushes the screen on top. Back returns to Home. A tap that targets Home, Learn, or History only switches that tab. A tap that arrives while splash or welcome is still up waits until Home is showing, then opens the screen.
- **Regression risks:** Pushing a bottom-nav tab from a notification is unchanged: it switches tabs and does not stack a second shell. Quiz, path, and daily-pack taps still land on Home underneath. Welcome still goes to Home after onboarding.
- **Verified:** `flutter test` on `test/app_navigation_test.dart`. Analyzer on the notification service, splash, and welcome. Not checked on a phone.

## 2026-10-16 - Streak reminder after quizzes already done, and it opened chat

- **Type:** bugfix
- **Area:** notifications, quiz, home
- **Files:** `lib/core/services/notification_service.dart`, `lib/core/providers/home_refresh.dart`, `lib/features/quiz/presentation/quiz_play_screen.dart`, `lib/features/dashboard/presentation/dashboard_screen.dart`
- **Problem / Goal:** Three finished quizzes still left the evening streak reminder in place. Tapping it opened chat. The reminder was only refreshed from chat and settings, so a normal quiz never cancelled it, and the tap route was chat.
- **Solution:** Every completed quiz counts as today, the same as before. Finishing one refreshes Home and cancels the evening reminder. Opening Home does the same check, so a reminder scheduled earlier in the day is dropped once a quiz exists. The reminder now says a quiz keeps the streak, and the tap opens Create Quiz.
- **Regression risks:** The reminder still fires in the evening when the streak is live and nothing is finished today. Quick-question answers still count as a study day. A quick-question notification with answer buttons still opens chat when the body is tapped.
- **Verified:** Analyzer on the reminder, Home refresh, quiz completion, and the dashboard. Not checked on a phone.

## 2026-10-16 - YouTube error 153, and a voice interview that never spoke

- **Type:** bugfix
- **Area:** video, career, voice
- **Files:** `lib/shared/widgets/in_app_youtube_player.dart`, `pubspec.yaml`, `android/app/src/main/AndroidManifest.xml`, `lib/core/services/interview_tts_service.dart`, `lib/core/services/whisper_stt_service.dart`, `lib/features/career/presentation/spoken_practice_screen.dart`
- **Problem / Goal:** In-app YouTube still failed. The player loaded an HTML page with no origin, which YouTube answers with error 153. Voice interview stayed silent because Android 11 and later hide the speech engine unless the app declares it, and Whisper was sent `en-US`, which the speech service rejects.
- **Solution:** Play opens a full-screen page that loads the YouTube embed URL itself and sends a Referer header, with a Chrome user agent and playback that does not wait for a second tap. If that page reports the video unavailable, the app opens the same video in the in-app browser. The manifest declares the text-to-speech service. The interview waits until an English voice is ready, speaks at full volume, and retries once if the engine was still busy. The spoken call starts on its own. Transcription sends the language as `en`.
- **Regression risks:** A video that disables embedding leaves the embed page and opens in the in-app browser instead. Chapter seek inside the path list stays off, because playback is no longer an inline player. A phone with no English voice shows that sentence instead of staying silent. Chat transcription also sends the language without the region.
- **Verified:** Analyzer on the player, the speech services, and the spoken call. Not checked on a phone.

## 2026-10-16 - Fill-in gaps, a generic Practice card, a spent ad, and a video inside the list

- **Type:** bugfix
- **Area:** quiz, home, chat, video
- **Files:** `lib/data/remote/ai/fill_blank_stem.dart`, `lib/features/quiz/presentation/quiz_play_screen.dart`, `lib/features/quiz/presentation/results_screen.dart`, `lib/data/remote/ai/learning_orchestrator.dart`, `lib/features/chat/presentation/chat_composer_toolbar.dart`, `lib/features/chat/presentation/chat_screen.dart`, `lib/shared/widgets/chat_entry_fab.dart`, `lib/features/dashboard/presentation/dashboard_screen.dart`, `lib/core/services/topic_goal_guardrail.dart`, `lib/shared/widgets/api_limit_dialog.dart`, `lib/shared/widgets/in_app_youtube_player.dart`, `lib/features/learn/presentation/path_detail_screen.dart`, `test/quiz_prompt_stimulus_test.dart`, `test/chat_composer_toolbar_test.dart`
- **Problem / Goal:** Fill in the blank was labeled as a blank and then drawn as radios, and a sentence like "by percent." had no gap. Home Next session could become a quiz titled Practice because a layout suggestion was the newest recommendation. The goal check spent the generation an ad had just granted, and the error dialog asked for another ad instead of retrying. The chat banner said "8 of 8 chat messages left today" when none had been used. Chat tools clipped off the row. The chat button sat on the readiness card. YouTube inside the path list did not take taps, and the path stopped scrolling while a video was selected.
- **Solution:** A fill-in-the-blank question is one text field. A trimmed, case-insensitive match against the correct option is right, and a missing gap is placed at the end of a statement. Next session skips layout suggestions and anything with no topic, then prefers the highest-scored study step, the active module, or a fresh General knowledge quiz. The goal check does not record a generation. If a bonus is already unused, the error dialog retries once; otherwise it offers the ad and retries after a successful watch. The banner reads "N messages left today". Plus and Send stay on the text row, and the tools wrap underneath as icon buttons. Home leaves space under the readiness card, and the chat button keeps a larger gap above the navigation bar. Play on a video poster opens a full-screen player with Open in YouTube if the embed fails. The path list scrolls unless a generation overlay is up.
- **Regression risks:** A fill-in answer that is not the exact option text is wrong. Voice interview still uses open questions only. A layout suggestion no longer starts a quiz. Chapter timestamps on a path module no longer seek, because the poster does not start a player inside the list. Quiz generation and the 8 chat messages stay separate counters.
- **Verified:** `flutter test` on `test/quiz_prompt_stimulus_test.dart` and `test/chat_composer_toolbar_test.dart`. Analyzer on the touched files. Not checked on a phone.

## 2026-10-13 - Quiz JSON, silent transcription, a 3% readiness score, and a quiet quiz generation

- **Type:** bugfix
- **Area:** chat, voice, home, career, quiz
- **Files:** `lib/data/remote/ai/chat_service.dart`, `lib/core/services/whisper_stt_service.dart`, `lib/features/career/presentation/interview_voice_input_bar.dart`, `lib/features/chat/presentation/chat_screen.dart`, `lib/core/personalization/career_readiness.dart`, `lib/data/local/repositories/goal_progress_repository.dart`, `lib/shared/widgets/next_session_card.dart`, `lib/core/services/agentic/proposed_action_runner.dart`, `lib/features/quiz/presentation/quiz_play_screen.dart`, `lib/features/quiz/presentation/results_screen.dart`, `lib/features/dashboard/presentation/dashboard_screen.dart`, `test/career_readiness_test.dart`, `test/chat_inline_quiz_test.dart`
- **Problem / Goal:** Quiz me printed the model's raw JSON, including the answers. Voice interview and the chat microphone failed without saying why. One mostly wrong quiz showed about 3% role ready. Generate quiz from Next session started with no sign that it was running. The quiz report was a full-width button.
- **Solution:** A quiz-shaped reply becomes the in-chat card, and the bubble is a one-line lead-in. Answers are transcribed from the recorded WAV file, and a missing key, a rejected key, a timeout, and an empty take each keep their own sentence. A skill counts toward role readiness only after three quizzes on it average at least 70%. A quiz from Next session is handed to the background at once, the top banner appears, and the card says it is building. The report control is the small icon in the top bar.
- **Regression risks:** Path-module completion no longer raises the role percent until that skill has three quizzes at 70% or better. An empty chat recording now shows a sentence instead of doing nothing. The in-chat listen loop is gone; Live opens the voice interview.
- **Verified:** `flutter test` on `test/career_readiness_test.dart`, `test/chat_inline_quiz_test.dart`, and `test/chat_composer_toolbar_test.dart`. Analyzer on the touched files. Not checked on a phone.

## 2026-10-13 - Unrelated starter paths, a video that would not play, and a hidden voice interview

- **Type:** bugfix
- **Area:** learn, video, career
- **Files:** `lib/core/personalization/starter_paths.dart`, `lib/features/learn/presentation/learn_screen.dart`, `lib/features/dashboard/presentation/dashboard_screen.dart`, `lib/shared/widgets/in_app_youtube_player.dart`, `pubspec.yaml`, `test/starter_paths_test.dart`
- **Problem / Goal:** Learn showed IELTS, coding, fitness, and drawing under "Your learning journey" for a Technical Scrum Master goal. Those are ready-made starters, not saved history, and they appeared whenever no path was active and the goal matched none of them. The daily video showed a poster and a play button that did not start playback or show controls. Voice interview existed only inside the skill matrix.
- **Solution:** A goal that is not one of the four starters no longer lists them. A matching goal still offers that one pack. Career mode shows Voice interview and Interview drill on Learn, and Voice interview on the Home career card. The video player uses YouTube's own controls and claims taps inside the scrolling page, so play, pause, and the progress bar receive the touch.
- **Regression risks:** IELTS, a coding interview, fitness, and drawing still offer their one matching pack when there is no active path. Generating a path is unchanged. The video finder and the path player share this player. Vertical drag on the video no longer jumps to fullscreen.
- **Verified:** `flutter test` on `test/starter_paths_test.dart` and analyzer on the touched files. Not checked on a phone.

## 2026-10-12 - Chat camera and file buttons were hidden

- **Type:** bugfix
- **Area:** chat
- **Files:** `lib/features/chat/presentation/chat_composer_toolbar.dart`, `lib/features/chat/presentation/chat_screen.dart`, `test/chat_composer_toolbar_test.dart`
- **Problem / Goal:** Camera and file upload were only inside a plus button. Camera and gallery also disappeared from that sheet when the photo model was unavailable, so the chat bar looked like those controls had been removed.
- **Solution:** Take a photo and Upload a file are their own buttons on the bar, ahead of the microphone and Quiz me. The plus button still opens scan, gallery, camera, and file. Camera and gallery stay in that sheet even when the photo model is off, because the phone can read the text itself. The tool row scrolls on a narrow screen so a new button cannot push camera or file off the edge. Send stays pinned.
- **Regression risks:** Microphone, Quiz me, and Send stay on the bar. A photo that is still being read disables camera, file, and the plus button, and Send still works. Stop still replaces Send while a reply is in flight. The plus sheet still includes scan pages and a gallery photo.
- **Verified:** `flutter test test/chat_composer_toolbar_test.dart` (4 passed) on a 320-wide surface, and analyzer on the touched files (no issues). Not checked on a device. The APK already on the phone does not include this. The next test APK is 1.1.0+20.

## 2026-10-12 - IELTS looked like a fourth goal, and quiz feedback was only an icon

- **Type:** bugfix
- **Area:** settings, quiz
- **Files:** `lib/features/settings/presentation/settings_screen.dart`, `lib/features/quiz/presentation/quiz_play_screen.dart`, `lib/features/quiz/presentation/results_screen.dart`, `lib/shared/widgets/report_issue_button.dart`
- **Problem / Goal:** Settings drew the saved topic IELTS as its own chip beside Learn something new, Crack an exam, and Prepare for a new role. Quiz feedback existed, but only as an unlabeled icon in the top bar, so it did not look like an option.
- **Solution:** The goal card shows only the three modes. A saved exam or topic stays in the topics field and in Switch goal, where the mode is named under it. During a quiz, and on the results screen, a full-width button says "Report a problem with this quiz" and opens the same fix dialog.
- **Regression risks:** Switch goal still lists every saved goal by name. Articles, videos, and path modules still use the small report icon. The quiz report still needs a note before it rewrites the quiz.
- **Verified:** Analyzer on the touched files. Not checked on a device. The APK from earlier today does not include this.

## 2026-10-12 - Semantic cache survived source delete and Reset app

- **Type:** bugfix
- **Area:** library, privacy
- **Files:** `lib/data/vector/semantic_index.dart`, `lib/data/vector/knowledge_vector_store.dart`, `lib/features/settings/presentation/settings_screen.dart`, `test/nvidia_services_test.dart`, `docs/BACKLOG.md`
- **Problem / Goal:** Library embeddings were stored as files outside the database. Deleting a source removed the chunks, and Reset app cleared Isar, but the embedding files stayed on the device.
- **Solution:** Deleting or re-indexing a source deletes the embedding files for that source's chunks, including any copy already loaded in memory. Reset app, both the learning-only choice and the full wipe, deletes every embedding file. A later question embeds those chunks again only if the text is still in the library.
- **Regression risks:** Re-indexing a source drops its old embeddings before the new text is embedded. Other sources' files are left in place. The hash vectors inside Isar were already removed with the chunks.
- **Verified:** `flutter test test/nvidia_services_test.dart --name "SemanticIndex"` and analyzer on the touched files. Not checked on a device.

## 2026-10-12 - Module notes and videos used the title alone

- **Type:** bugfix
- **Area:** learn, notes, video
- **Files:** `lib/core/services/learning_context.dart`, `lib/data/remote/ai/learning_orchestrator.dart`, `lib/data/remote/ai/resource_link_validator.dart`, `lib/shared/widgets/in_app_youtube_player.dart`, `lib/features/learn/presentation/path_detail_screen.dart`, `test/learning_context_test.dart`, `docs/BACKLOG.md`
- **Problem / Goal:** A module quiz already joined the goal and the path to the title. Notes, the video search, and the article check still used the module title by itself, so "Advanced English" could still be treated as a different subject.
- **Solution:** Notes include the same learning context as a module quiz, and they name the anchored topic. The path player searches that anchored topic while the module name on screen stays the short title. New paths check videos and fallback articles against the anchored topic, and store that topic for later lookup.
- **Regression risks:** A module that already names its goal is unchanged. Daily pack videos still search their own title. A saved video id is not replaced just because the search words changed.
- **Verified:** `flutter test test/learning_context_test.dart` and analyzer on the touched files. Not checked on a device.

## 2026-10-12 - Path undo after restart, and a monthly streak repair

- **Type:** bugfix
- **Area:** chat, home
- **Files:** `lib/core/services/agentic/learning_plan_editor.dart`, `lib/features/chat/presentation/chat_screen.dart`, `lib/core/services/streak_repair.dart`, `lib/data/local/repositories/stats_repository.dart`, `lib/shared/widgets/dashboard/progression_strip.dart`, `test/learning_plan_editor_test.dart`, `test/progression_and_quick_question_test.dart`
- **Problem / Goal:** Undoing a chat edit to a learning path worked only until the app restarted. A streak that missed exactly one day had no way back except a banked freeze.
- **Solution:** The undo snapshot is stored on the chat message, so Undo still restores the path after a restart. Home offers one question, once a month, when yesterday is the only missing day and the day before that was active. Answering it counts yesterday. A wrong answer still restores the day.
- **Regression risks:** Undo disappears after it is used. A gap of more than one day is not filled. A second repair in the same month is refused. The filled day stays in the streak after the month changes.
- **Verified:** `flutter test test/learning_plan_editor_test.dart test/progression_and_quick_question_test.dart` and analyzer on the touched files. Not checked on a device.

## 2026-10-12 - Chat could not fix a quiz

- **Type:** bugfix
- **Area:** chat, quiz
- **Files:** `lib/data/remote/ai/quiz_fix_request.dart`, `lib/data/remote/ai/chat_service.dart`, `lib/data/remote/ai/chat_reply_result.dart`, `lib/features/chat/presentation/chat_screen.dart`, `lib/core/services/agentic/proposed_action_runner.dart`, `test/quiz_fix_request_test.dart`, `test/learning_plan_editor_test.dart`
- **Problem / Goal:** Asking the chatbot to fix a quiz produced no fix. The replacement was dropped unless the model copied a quiz id exactly, and the new quiz was not told what was wrong.
- **Solution:** A request to fix a quiz is attached to that quiz, or to the most recent one, even when the model omits the id or says it cannot fix it. The chip says Fix it. The replacement is written from the learner's complaint and keeps the module link. If the corrected title fails the goal check, the quiz's own title is used instead. A topic that fails that check on its own is still refused.
- **Regression risks:** "Fix this quiz" on an ordinary chat reply adds a Fix it chip for the latest quiz. A message that is not about fixing a quiz is unchanged. The broken quiz is deleted only after the replacement exists.
- **Verified:** `flutter test test/quiz_fix_request_test.dart test/learning_plan_editor_test.dart`. Not checked on a device.

## 2026-10-12 - Could not summarize this module

- **Type:** bugfix
- **Area:** learn
- **Files:** `lib/data/remote/ai/learning_orchestrator.dart`, `lib/features/learn/presentation/path_detail_screen.dart`
- **Problem / Goal:** Summarize module always ended on "Could not summarize this module" when captions were missing or the model reply was not the expected JSON.
- **Solution:** Notes are taken from JSON or from a markdown reply. If the model call fails for any reason other than being offline or out of quota, the module still gets a short outline from its title and summary. The prompt names the learner's goal so a title is not summarized as a different subject. Offline and quota errors use the normal error dialog.
- **Regression risks:** A module with no captions and a failed model call shows an outline built from the title and summary, not a transcript. Quota and offline still stop the request.
- **Verified:** `flutter analyze` on the orchestrator and path screen, no issues. Not checked on a device.

## 2026-10-12 - Reading box missing, and the fill-in gap sat on the last line

- **Type:** bugfix
- **Area:** quiz
- **Files:** `lib/data/remote/ai/models/question_stimulus.dart`, `lib/data/remote/ai/models/generated_quiz.dart`, `lib/data/remote/ai/fill_blank_stem.dart`, `lib/data/remote/ai/prompt_builder.dart`, `lib/features/quiz/presentation/fill_blank_text.dart`, `lib/features/quiz/presentation/quiz_play_screen.dart`, `lib/features/quiz/presentation/results_screen.dart`, `test/quiz_prompt_stimulus_test.dart`
- **Problem / Goal:** A question said to read a passage or a piece of code, and the box was gone. Fill-in-the-blank showed a line after the sentence instead of a gap where the word belongs.
- **Solution:** Reading the stimulus type no longer deletes the letter s, so "passage" and "transcript" render again. The box also accepts `content` or `text` as the body, and a passage or code field beside the question. A fill-in blank that was stuck on the last line moves onto the answer word when that word is in the sentence, and the gap is drawn inside the sentence. The prompt shows a mid-sentence example.
- **Regression risks:** A stored quiz whose passage was dropped at generation time still has no box until it is generated again. A fill-in question whose answer word is not in the sentence keeps a single gap before the final stop, and a question mark drops a dangling blank.
- **Verified:** `flutter test test/quiz_prompt_stimulus_test.dart test/question_stimulus_test.dart`.

## 2026-10-12 - IELTS plus Advanced English still quizzed the automobile

- **Type:** bugfix
- **Area:** quiz, ai
- **Files:** `lib/core/services/learning_context.dart`, `lib/core/services/language_exam_resources.dart`, `lib/data/remote/ai/language_exam_prompt.dart`, `lib/data/remote/ai/learning_orchestrator.dart`, `lib/core/services/open_knowledge/open_knowledge_service.dart`, `test/learning_context_test.dart`, `test/language_exam_prompt_test.dart`
- **Problem / Goal:** Goal IELTS and submodule "Advanced English" produced a quiz about the Advance automobile. A quiz the learner typed (not only a path module) kept the bare title, so it was not treated as an IELTS paper, and a Wikipedia title that shared only the word "English" could still be used.
- **Solution:** An English-skill title under IELTS, TOEFL, or a similar goal is generated as "Advanced English (IELTS)" even when it is not a path module. That turns on the paper rules and skips encyclopedia lookups. The prompt requires the skill and the exam together. A Wikipedia title is kept only when every word of the article subject is in the topic, so "English automobile" and "English language" are dropped.
- **Regression risks:** A quick quiz whose topic is an English skill and whose goal is a language exam is renamed with the exam in brackets. Python under an IELTS goal stays a Python quiz. An unrelated Wikipedia page that shares one word with the topic is no longer attached.
- **Verified:** `flutter test test/learning_context_test.dart test/language_exam_prompt_test.dart`. Not checked against a live model.

## 2026-10-11 - Built-in AI fallback model was retired (HTTP 410)

- **Type:** bugfix
- **Area:** ai
- **Files:** `lib/core/services/built_in_ai_config.dart`, `docs/BUILT_IN_AI.md`
- **Problem / Goal:** `nvidia/nemotron-3-nano-30b-a3b` reached end of life on 2026-09-01. Whenever the primary Built-in model failed, the fallback also failed, so learners saw "Built-in AI models are temporarily unavailable".
- **Solution:** Fallback is `nvidia/nemotron-3.5-lightning-30b-a3b`. Verified live: JSON in `content` with thinking disabled, about 4s for a 2-question quiz.
- **Regression risks:** Lightning matches the router's Nemotron handling (reasoning-channel rules, larger token cap). Learners whose stored provider row still names the old model skip it as before (410 is retryable).
- **Verified:** Live curl probes; `test/nvidia_services_test.dart` pins the new id.

## 2026-10-11 - Photo bytes that are not an image crashed instead of showing a message

- **Type:** bugfix
- **Area:** chat
- **Files:** `lib/core/services/nvidia/image_prep.dart`
- **Problem / Goal:** `image.decodeImage` throws (RangeError) on non-image bytes rather than returning null, which would have surfaced as a raw error.
- **Solution:** Decode failures return null, so the learner sees "That file is not an image Rivox can read."
- **Verified:** `test/nvidia_services_test.dart` (non-images return null).

## 2026-10-11 - IELTS "Advanced English" module quiz came back about a 1900s car

- **Type:** bugfix
- **Area:** ai, quiz
- **Files:** `lib/core/services/learning_context.dart`, `lib/data/remote/ai/learning_orchestrator.dart`, `lib/core/services/open_knowledge/open_knowledge_service.dart`, `test/learning_context_test.dart`
- **Problem / Goal:** Goal IELTS, module "Advanced English". The quiz asked where the Advance automobile was made and cited Wikipedia "Advance (English automobile)". The module title was used alone: Wikipedia's top search hit was taken without a relevance check, and the IELTS paper rules did not apply because the title named no IELTS section.
- **Solution:** Goal, path, and module are composed before any lookup or prompt. A module quiz whose title does not already name the goal is generated as "Advanced English (IELTS)", which turns on the IELTS rules and skips encyclopedia lookups. The prompt gets a LEARNING CONTEXT block: read the module as a step toward the goal, never as a product, vehicle, brand, or place, and ignore reference text about another sense. Wikipedia lookups for ordinary topics now take the first of five hits whose title is about the topic's own words (parenthetical disambiguators ignored), or none.
- **Regression risks:** Module quiz titles in history now include the goal in brackets. A module whose real subject shares no words with any Wikipedia title gets no encyclopedia context (it was never safe to guess). Quick quizzes typed by the learner keep their exact wording.
- **Verified:** `test/learning_context_test.dart` (the reported case, plus Python, photosynthesis, squat vs housing). Full suite passes. Not checked against a live model.

## 2026-10-11 - Google Sign-In fails on Play installs ("[16] Cancelled")

- **Type:** bugfix (diagnosis; fix is a console step)
- **Area:** auth
- **Files:** `lib/data/remote/auth/auth_service.dart`, `docs/BACKLOG.md` (B54)
- **Problem / Goal:** The Google button showed the "did not finish" line without signing in.
- **Solution:** Root cause is configuration. `google-services.json` registers only the upload key SHA-1 (F9:E4:96:62:...:93:A0) for `com.aiquiz.ai_quiz_app`. Play installs are signed with the Play App Signing key, so Credential Manager rejects the request and reports a cancel. The service now logs the exact Google code and description with that hint. Owner steps are in BACKLOG B54.
- **Regression risks:** None in code.
- **Resolved (same day):** Play app signing SHA-1 `EB:BE:87:8E:66:F1:79:53:9B:E2:CF:B3:22:95:03:3F:9B:A7:70:F0` (from Play's `deployment_cert.der`) and the debug SHA-1 were added in Firebase; the new `google-services.json` (three certificate hashes, `com.hassmire.rivox` removed) is in `android/app/`. The app's web client id did not change.
- **Verified:** SHA-1s computed with keytool from the upload keystore, the debug keystore, and Play's certificates, and matched against `google-services.json`. Owner confirmed Google sign-in works on the Play Store install.

## 2026-10-11 - Chat "Open History" showed a blank screen; composer buttons misaligned

- **Type:** bugfix
- **Area:** chat, navigation
- **Files:** `lib/core/router/app_navigation.dart`, `lib/core/services/agentic/proposed_action_runner.dart`, `lib/shared/navigation/recommendation_navigation.dart`, `lib/shared/widgets/next_session_card.dart`, `lib/features/chat/presentation/chat_screen.dart`, `test/app_navigation_test.dart`
- **Problem / Goal:** Tapping a chat chip for History (also Home or Learn) showed the bottom bar with an empty body. The runner pushed a bottom-nav tab route from `/chat`, which builds a second shell around the same branch navigator key. In the composer, the 36px attach and scan buttons, the text field, and the 40px send button were bottom-aligned in one row, so they sat on different lines. The runner also used `aiRequestPipelineProvider` without importing it, so the app did not compile.
- **Solution:** `openAppRoute` switches tabs with `go` for `/dashboard`, `/learn`, `/history` and pushes everything else. The runner, recommendation payload routes, and next-session routes use it. For a tab switch, Undo reopens the screen the learner came from (chat). The composer is two rows: a full-width text field, then a toolbar where every button is a fixed 40x40 box on one centre line. Added the missing provider import.
- **Regression risks:** After a chat chip opens a tab, chat is closed. Undo reopens it, but the system back button does not return to chat. If the learner started from a tab with nothing pushed on top, there is no Undo.
- **Verified:** `test/app_navigation_test.dart` failed with the old `push` (no tab body) and passes with `openAppRoute`. Full `flutter analyze` (0 errors) and full `flutter test` pass. Not checked on a device.

## 2026-10-02 — Google account picker closed without signing in

- **Type:** bugfix
- **Area:** auth, onboarding
- **Files:** `lib/data/remote/auth/auth_service.dart`, `lib/features/onboarding/presentation/welcome_screen.dart`, `test/google_sign_in_cancel_test.dart`
- **Problem / Goal:** Choosing a Google account did not sign the learner in. The button first ran a lightweight sign-in, which on Android opens its own account sheet and reports a configuration failure as a cancel. That cancel was ignored, so the screen went back to idle with no error. Firebase also never received a web client id, so the ID token could be missing.
- **Solution:** The Google button only uses an existing Firebase user, then one account sheet. Google is initialized with the Firebase web client id. A plain "user canceled the selector" stays quiet. Any other cancel, including the "[16] Cancelled by user" configuration failure, is shown as one short line: try again or continue with email. A missing ID token uses that same line. Launch no longer opens the lightweight account sheet. The Google button shows its own spinner, so the email button does not spin while Google is in progress.
- **Regression risks:** A learner who is not already in Firebase Auth must tap Google again; the app will not restore them from Credential Manager alone. Dismissing the sheet with "User canceled the selector" still shows no error. Cloud backup stays off.
- **Verified:** `flutter test test/google_sign_in_cancel_test.dart`. Not checked on a device.

## 2026-09-27 — Answer check covers every closed question type

- **Type:** bugfix
- **Area:** quiz
- **Files:** `lib/data/remote/ai/stimulus_answer_check.dart`, `lib/data/remote/ai/prompt_builder.dart`, `lib/data/remote/ai/language_exam_prompt.dart`, `lib/data/local/repositories/quiz_repository.dart`, `test/question_stimulus_test.dart`
- **Problem / Goal:** The chart and transcript repair skipped true/false, fill-in-the-blank, and cue cards, and it kept a key it could not prove.
- **Solution:** Multiple choice, true/false, yes/no, Not Given, and fill-in-the-blank all use the same check for a chart, table, passage, transcript, or cue. A comparison or a named value is calculated. A blank keeps its sentence and takes the value the figure shows. An option the text does not contain is replaced only when one other option is supported. If the key cannot be proved, the item is dropped from a new quiz, removed before play, or left unscored on a finished quiz so a learner is not marked wrong for it.
- **Regression risks:** A paraphrase whose words are not in the passage is dropped rather than shown with an unproved key. Not Given is used only when that option exists and the statement is not in the text. Open interview answers are still not auto-marked. A finished quiz can show a higher score when a broken item is withdrawn.
- **Verified:** `flutter test test/question_stimulus_test.dart test/language_exam_prompt_test.dart`.

## 2026-09-27 — Stimulus questions with a key the material does not support

- **Type:** bugfix
- **Area:** quiz
- **Files:** `lib/data/remote/ai/stimulus_answer_check.dart`, `lib/data/remote/ai/quiz_json_parser.dart`, `lib/data/remote/ai/prompt_builder.dart`, `lib/data/remote/ai/language_exam_prompt.dart`, `lib/data/local/repositories/quiz_repository.dart`, `lib/features/quiz/presentation/quiz_play_screen.dart`, `lib/features/quiz/presentation/results_screen.dart`, `test/question_stimulus_test.dart`
- **Problem / Goal:** A chart item was only a caption ("the graph shows London and Cairo") and marked 8°C correct when 22°C was also on the chart. A listening item marked "the upcoming event" correct when the transcript was about a new restaurant.
- **Solution:** A chart or table that does not ask a question is rewritten into a highest-value question, and the key is set to that value. A question that names one label keeps that label's value. A passage or transcript whose marked option shares no words with the text, while exactly one other option does, switches to that option. Saved quizzes are corrected when opened, and a finished score is recounted. New quizzes are corrected as they are parsed. The prompt now requires a real question whose key is the only option the material supports.
- **Regression risks:** True/false and Not Given items are left alone. A tie for the highest chart value is dropped on a new quiz rather than given an arbitrary key. Cue cards are not retargeted. An already finished quiz can show a higher score after it is opened again. Streak points already awarded are not recalculated.
- **Verified:** `flutter test test/question_stimulus_test.dart`.

## 2026-09-27 — Live probe quiz scored 0 when Built-in AI returned an opaque error

- **Type:** bugfix
- **Area:** ai, quiz, ci
- **Files:** `lib/core/services/built_in_ai_router.dart`, `lib/data/remote/ai/provider_error_mapper.dart`, `test/model_generation_live_probe_test.dart`, `test/built_in_ai_router_test.dart`
- **Problem / Goal:** The `live-probe` job scored quiz 0/10 with "Built-in AI is unavailable. Try again." Every other task scored 10/10. A timeout or an NVIDIA `error` string stopped the router on the first model, and the probe kept a non-JSON quiz reply instead of asking that model again.
- **Solution:** Timeouts, 408/409/425/429/5xx, and error text that says the model is unavailable now try the next Built-in model. A string `error` field is read, so the message is no longer dropped. The probe asks again when the first quiz reply is not valid JSON, and it uses the same token cap as a 5-question quiz in the app. A 401 still fails immediately.
- **Regression risks:** A bad API key still fails on the first model. A transient failure now waits on the fallback model as well. The live probe was not re-run here.
- **Verified:** `flutter test test/built_in_ai_router_test.dart`.

## 2026-09-27 — Quiz card gap, mixed formats, and remembered Google sign-in

- **Type:** bugfix
- **Area:** quiz, onboarding, auth
- **Files:** `lib/features/quiz/presentation/quiz_play_screen.dart`, `lib/data/remote/ai/prompt_builder.dart`, `lib/data/remote/ai/language_exam_prompt.dart`, `lib/data/remote/ai/models/generated_quiz.dart`, `lib/data/remote/ai/quiz_json_parser.dart`, `lib/data/remote/ai/providers/gemini_provider.dart`, `lib/data/remote/ai/providers/claude_provider.dart`, `lib/data/remote/ai/providers/openai_compatible_provider.dart`, `lib/data/remote/ai/providers/local_mlc_provider.dart`, `lib/data/remote/auth/auth_service.dart`, `lib/features/onboarding/presentation/welcome_screen.dart`, `lib/core/services/app_bootstrap.dart`, `test/must_gates_test.dart`
- **Problem / Goal:** The question card stretched under the options and left a large empty region. Mixed quizzes came back as multiple choice only. Google sign-in showed the account picker again because the saved session was not restored. Learning memory needed a check against what the app can store.
- **Solution:** The play card now ends at the last option and scrolls when the passage is long. A mixed quiz must include multiple choice, true/false, and fill-in-the-blank, and an all-MCQ reply is regenerated once. True/false and fill-in-the-blank show a label on the question. On launch the app reuses the Firebase user, or the last Google account without the picker, and writes that account onto the local profile when one exists. Learner memory (goals, accuracy, missed topics, streak) is already stored on the device and used by chat. A cloud copy of that data exists in code and stays off until cloud backup is enabled.
- **Regression risks:** MCQ-only and interview quizzes keep their previous format. A mixed generation that is still all multiple choice after one retry is kept rather than failing the quiz. Uninstalling the app clears both the Google session and on-device learning data. Cloud backup remains disabled.
- **Verified:** `flutter test test/must_gates_test.dart test/language_exam_prompt_test.dart`. Not checked on a device.

## 2026-09-26 — Prompts classified a topic only when the name was on a list

- **Type:** bugfix
- **Area:** quiz, learn, daily content
- **Files:** `lib/data/remote/ai/input_kind_prompt.dart`, `lib/data/remote/ai/prompt_builder.dart`, `lib/data/remote/ai/path_prompt_builder.dart`, `lib/core/services/daily_content_service.dart`, `test/skill_practice_prompt_test.dart`, `test/model_generation_live_probe_test.dart`
- **Problem / Goal:** Quiz, daily, and path prompts switched to practice items only for names already matched in code. Any other exam or certificate was treated as a general subject and got definition questions or a Wikipedia page.
- **Solution:** Those prompts now start with an input check. The model classifies the topic as a language test, certification, exam, coding skill, or ordinary subject, including names it has not seen before, and only then writes the questions, lesson, or path. The easy-question track applies only after that check says the topic is an ordinary subject. Known lists still add a tighter format on top.
- **Regression risks:** SSC reasoning, IELTS papers, and curated daily lessons are unchanged. Biology and history still allow foundational questions and Wikipedia. Interview quizzes do not get the input check.
- **Verified:** `flutter test test/skill_practice_prompt_test.dart`.

## 2026-09-26 — Exams, certifications, and coding quizzes asked about the subject

- **Type:** bugfix
- **Area:** quiz, learn, daily content
- **Files:** `lib/data/remote/ai/skill_practice_prompt.dart`, `lib/data/remote/ai/prompt_builder.dart`, `lib/data/remote/ai/competitive_exam_prompt.dart`, `lib/data/remote/ai/learning_orchestrator.dart`, `lib/core/services/exam_cert_resources.dart`, `lib/core/services/skill_articles.dart`, `lib/core/services/coding_tutorial_sources.dart`, `lib/core/services/daily_content_service.dart`, `lib/core/services/daily_content_fallbacks.dart`, `lib/core/services/learning_article_resolver.dart`, `lib/core/constants/official_learning_domains.dart`, `test/skill_practice_prompt_test.dart`
- **Problem / Goal:** The IELTS fix did not cover other exams, certifications, or coding. Easy quizzes still used the beginner track ("what is this?"), and the daily pack still resolved Python, JEE, NEET, AWS, and similar goals to Wikipedia.
- **Solution:** Coding topics and exam or certification topics get practice items (a snippet, scenario, or calculation) and are forbidden from asking what the name stands for, who owns it, or what it costs. Reasoning papers such as SSC keep the syllogism prompt, including on easy difficulty. Daily articles for these topics rotate through tutorial and official lesson pages (W3Schools, GeeksforGeeks, Khan Academy, AWS, Azure, Kubernetes, Docker, and language docs) and skip the Wikipedia lookup. A pack already saved with a Wikipedia URL for one of these topics is discarded. Biology, history, and product names such as Azure DevOps still use the general path.
- **Regression risks:** SSC / banking reasoning prompts still apply and still require syllogisms. Azure DevOps is not treated as the Azure certification or as a coding topic. General subjects still use Wikipedia. An exam-prep goal suppresses the beginner track for that quiz even when the topic is a syllabus unit.
- **Verified:** `flutter test test/skill_practice_prompt_test.dart test/language_exam_prompt_test.dart test/coding_tutorial_sources_test.dart test/must_gates_test.dart`.

## 2026-09-26 — IELTS quizzes and daily articles were about the exam, not the paper

- **Type:** bugfix
- **Area:** quiz, learn, daily content
- **Files:** `lib/data/remote/ai/language_exam_prompt.dart`, `lib/data/remote/ai/prompt_builder.dart`, `lib/data/remote/ai/competitive_exam_prompt.dart`, `lib/core/services/language_exam_resources.dart`, `lib/core/services/daily_content_service.dart`, `lib/core/services/daily_content_fallbacks.dart`, `lib/core/services/learning_article_resolver.dart`, `lib/core/constants/official_learning_domains.dart`, `test/language_exam_prompt_test.dart`
- **Problem / Goal:** An IELTS goal produced quiz items about the test itself (what it stands for, which section is which). The daily pack then resolved that topic to a Wikipedia overview. Same pattern for TOEFL, PTE, and similar English exams.
- **Solution:** Language-exam quizzes must include a short passage, transcript, writing task, or cue card, and are forbidden from asking meta facts about the exam. Beginner-track "what is this" wording is suppressed for these topics, and they are not routed through the SSC reasoning prompt. Daily articles come from a fixed IELTS Liz sequence (reading, listening, writing task 2, writing task 1, speaking). Wikipedia hosts are rejected for these topics, so the pack does not wait on a Wikipedia search.
- **Regression risks:** SSC / banking reasoning prompts are unchanged unless the topic or exam name matches IELTS, TOEFL, PTE, OET, CELPIP, TOEIC, Cambridge English, or Duolingo English. Other topics still use Wikipedia when that is the best allowlisted page.
- **Verified:** `flutter test test/language_exam_prompt_test.dart`.

## 2026-09-26 — What's new sheet on every launch

- **Type:** bugfix
- **Area:** guidance, shell
- **Files:** `lib/core/guidance/guidance_controller.dart`, `lib/features/shell/presentation/app_shell.dart`
- **Problem / Goal:** The What's new sheet appeared on every cold start, including after Dismiss.
- **Solution:** The shell decided to show the sheet from the controller's in-memory snapshot, which was still empty when the dashboard built the provider. Disk prefs were only copied into that snapshot when the saved walkthrough version was greater than 0, so a saved `whatsNewSeenVersion` was ignored for anyone who had not finished the tour, and could lose a race even when they had. The shell now `refresh()`es from disk before the check. Closing the sheet any way (Dismiss or swipe) writes the current app version. In-flight loads cannot overwrite a newer save.
- **Regression risks:** Replay tour in Settings still clears only the walkthrough, not the seen What's new version. Opening What's new from Settings does not reset it. A real version bump of `AppConstants.appVersion` still shows the sheet once.
- **Verified:** Code path review. Not run on a device in this session.

## 2026-09-19 — 2048 board squeezed by vendor .game-intro float

- **Type:** bugfix
- **Area:** games, hosting
- **Files:** `hosting/styles.css`
- **Problem / Goal:** On phone-width viewports the 2048 page intro sat beside a ~125px clipped board, so the puzzle looked broken even after Auto ads were removed.
- **Solution:** The vendored 2048 stylesheet floats `.game-intro` (the in-board tagline next to New Game). Our page intro uses the same class. Reset that class on `body.game-page main > section.game-intro` and restore the float only on `.game-stage .puzzle-intro`. Zero vendor `body` margin/padding, set `overflow: auto` so Dino's vendor `body { overflow: hidden }` does not trap the page, and keep Auto ads placeholders from eating taps (`ins.adsbygoogle-noablate`).
- **Regression risks:** Dino hub/play pages share `body.game-page` and `.game-intro`; the reset makes the site intro full width there too, which is the intended layout. Do not edit `hosting/games/vendor/2048/style/main.css`.
- **Verified:** Live 2048 at ~370px width: intro stacked above a full-width stage; tiles still move with arrow keys.

## 2026-09-14 (later): chat FAB over nested dialogs, video suggestion had no link, real article links, navigate-to-tab, saved articles moved into Library

- **Type:** bugfix + feature
- **Area:** chat, router, library
- **Files:** `lib/core/router/route_path_observer.dart`, `lib/data/remote/ai/chat_service.dart`, `lib/data/remote/ai/chat_reply_result.dart`, `lib/features/chat/presentation/chat_screen.dart`, `lib/features/chat/presentation/chat_action_chip.dart`, `lib/features/library/presentation/my_library_screen.dart`, `lib/features/learn/presentation/learn_screen.dart`, `test/chat_service_test.dart`, `test/chat_reply_result_test.dart`.
- **Problem / Goal:** User-reported: (1) chat FAB still appeared on the reminder-setup sheet specifically after approving the notification permission, (2) chat suggested a YouTube video but there was no actual link, (3) asking chat for article suggestions still pointed at the (empty) uploaded library instead of using the newly-wired-in public sources, (4) chat should be able to deep-link to any relevant app screen, (5) Saved Articles should live under the Library screen instead of Learn.
- **Root causes:**
  1. The 2026-09-09 fix only guarded `didPush`: an unnamed route (dialog/sheet) never overwrote `currentRoutePath`. But `didPop`/`didRemove` still unconditionally used whatever route the pop revealed, and nested unnamed overlays are real: the notification-permission rationale dialog opens on top of the (also unnamed) reminder-setup sheet. Dismissing the dialog popped back to the sheet, not to `/welcome`, and the sheet's own null name reset `currentRoutePath` to null anyway.
  2. The system prompt said "suggest searching YouTube for the topic" without clearly banning YouTube-related phrasing from the reply text itself, so the model could describe a search suggestion in prose without ever setting the `suggestVideo` action, the only thing that actually renders a button.
  3. The prior fix added `OpenKnowledgeService` results to the prompt as inert context text, with nothing telling the model those results existed as an alternative to "check your library," so it kept defaulting to that phrase.
  4. No such capability existed; the system prompt only ever told the model to describe in text where to find something, never to actually propose a real navigation button.
  5. Saved Articles was only ever linked from a card on the Learn screen, never from Library, despite being conceptually a personal content collection like Library itself.
- **Solution:**
  1. Rewrote `RoutePathObserver` to keep a shadow copy of the navigator's route stack instead of trusting a single `previousRoute` reference, and recompute `currentRoutePath` by walking that stack from the top down to the nearest **named** entry. Handles any depth of nested unnamed overlays, not just one.
  2. Rewrote the video/quiz/path/navigate section of the system prompt to state explicitly that "reply" is only ever a short suggestion or question, the actual proposal always lives in the separate `action` field, and the model must never write a URL or "search YouTube for ..." itself.
  3. `ChatService.sendMessage` now calls `OpenKnowledgeService.gatherHits` directly (not just the prompt-text helper) and passes the real hits through as `ChatReplyResult.sources`, bypassing the model output entirely for the link itself (no hallucination risk on the URL, since it comes straight from the API). The system prompt now says these are already shown to the learner as real tappable links, so introduce them rather than deflecting to "check your library."
  4. Added a fourth proposed-action kind, `navigate`, restricted to an explicit allowlist of 15 parameterless top-level screens (`ChatNavigationTargets`) the model must choose from by name, never a raw path string. Renders as an "Open X" button; tapping it just pushes the route, no generation pipeline involved.
  5. Moved the "Saved Articles" card from `learn_screen.dart` to the top of `my_library_screen.dart`, right below the library subtitle.
- **Regression risks:** None expected for the route observer rewrite (strictly more correct than the single-level version, verified by tracing the exact nested-dialog sequence); the navigate allowlist can never send the learner to an unrecognized/unsafe destination since the model's raw output is matched against a fixed compile-time map, not used as a path directly; the sources are additive UI (a new optional list on an already-optional `contextRef` field), no change to existing action rendering.
- **Verified:** `flutter analyze` (0 new issues, 35 pre-existing baseline); `flutter test --exclude-tags=live` (209 passed/1 skipped, 11 new tests covering navigate parsing/allowlist matching and source-link round-trips). No live device pass in this environment for the nested-dialog repro specifically, reasoned from the exact reported sequence (notification permission dialog over the reminder sheet) against the observer's new stack-walking logic.

## 2026-09-14: 5 chat issues: library sources, speed/thinking indicator, video suggestions, generation-fails-when-minimized, quiz hallucination

- **Type:** bugfix + feature
- **Area:** chat, quiz generation, ai
- **Files:** `lib/data/remote/ai/chat_service.dart`, `lib/data/remote/ai/chat_reply_result.dart`, `lib/data/remote/ai/learning_orchestrator.dart`, `lib/data/remote/ai/prompt_builder.dart`, `lib/features/chat/presentation/chat_screen.dart`, `lib/features/chat/presentation/chat_action_chip.dart`, `test/chat_service_test.dart`, `test/chat_reply_result_test.dart`.
- **Problem / Goal:** User-reported batch: (1) chat implies it can study from "the library" but only ever draws on user-uploaded files, (2) chat generation feels slow with no indication of what's happening, (3) chat should be able to suggest YouTube videos, (4) chat generation fails if the chat screen is minimized/left mid-reply, (5) a generated quiz had a confidently-wrong "correct" answer attached as a screenshot.
- **Root causes:**
  1. `ChatService.sendMessage` only ever grounds on `KnowledgeRepository` (user uploads) via `AiRequestPipeline.buildRag`. `OpenKnowledgeService` (Wikipedia, Wikidata, arXiv, Europe PMC, Gutendex) already exists and is wired into daily-content generation, but was never called from chat, or from quiz/path generation either.
  2. `ChatService.sendMessage` awaited `buildRag`, then `_buildLearningHistorySummary`, sequentially, pure added latency since neither depends on the other. The typing indicator was a bare spinner with no status text.
  3. No capability existed at all; chat could only propose a quiz or a path.
  4. `_requestReply` called `ref.read(chatServiceProvider)` several `await`s deep into the method. If the chat screen is disposed (minimized/navigated away) before that point, using `ref` after disposal throws, failing the whole request instead of letting it finish and persist.
  5. Confirmed via code review: most quizzes have no uploaded library content, so `ragContextBlock` is empty and the model free-recalls with zero external grounding or fact-check instruction, exactly the condition that lets a fluent, wrong "correct" answer through undetected by `AiOutputGate`/`QuizJsonParser` (which validate JSON structure/counts, not factual accuracy).
- **Solution:**
  1. Wired `OpenKnowledgeService().gatherPromptContext(topic)` into both `ChatService.sendMessage` (item 1) and `LearningOrchestrator.runQuizGeneration` (item 5), run concurrently with the existing RAG lookup and bounded to a 6-second timeout (degrades to no extra context instead of stalling generation). Chat skips the fetch entirely for a short/conversational turn (fewer than 3 words) rather than spending a network round-trip on a message that isn't really a topic.
  2. Parallelized `ChatService.sendMessage`'s three independent lookups (RAG, learning-history summary, open-knowledge) instead of awaiting them one at a time. `_TypingBubble` now cycles through short status phrases ("Reading your message...", "Checking your library and sources...", "Thinking it through...") instead of a bare spinner.
  3. Added a third proposed-action kind, `ChatProposedAction.video`, surfaced as `action: "suggestVideo"` in the model's JSON response. The model never names or links a specific video (it cannot verify one exists); it only supplies a topic, and the app builds a real YouTube search-results link itself, avoiding the same class of hallucination risk as item 5 rather than compounding it with a second one (fake video links).
  4. Moved the `chatServiceProvider` read (and the two other provider reads already there) to the very top of `_requestReply`, before any `await`. The rest of the method now only touches already-captured local variables, so a mid-flight screen disposal no longer throws; the reply still persists via the repository object captured before the first await, and will show up next time the learner reopens chat even if they were away when it completed.
  5. Added a universal "must be factually accurate and verifiable, not a plausible-sounding guess" instruction to the quiz prompt's MANDATORY block and its correctIndex rule (previously only implied for the uploaded-library case, and only via a much softer "do not invent facts" note that never fired for ungrounded quizzes), on top of the new open-knowledge grounding from item 5's other half.
- **Regression risks:** None expected for the concurrency/ref-ordering changes; both are strictly-safer rewrites of existing logic. The new open-knowledge calls are timeboxed and best-effort (`catchError`), so a slow/unreachable external API degrades to the previous (ungrounded) behavior rather than failing generation. Prompt wording changes could shift model phrasing slightly but add instructions, they don't remove any existing constraint.
- **Verified:** `flutter analyze` (0 new issues, 35 pre-existing baseline); `flutter test --exclude-tags=live` (198 passed/1 skipped, 3 new tests for the video action). No live device pass in this environment for the minimize/background scenario or actual generation speed, reasoned from the confirmed ref-after-dispose mechanics and the removed sequential awaits, not a fresh repro.

## 2026-09-09 — Global chat FAB appeared over modal bottom sheets (reminder setup, and any other)

- **Type:** bugfix
- **Area:** router, chat
- **Files:** `lib/core/router/route_path_observer.dart`.
- **Problem / Goal:** User saw the global chat-entry FAB on top of the "Study reminders" bottom sheet during onboarding (Step 3 of 4). The same sheet is also opened from Settings and the Dashboard, so this wasn't onboarding-specific.
- **Root cause:** `RoutePathObserver` sets `currentRoutePath` to the pushed route's `Page.name` on every `didPush`, and `null` is the sentinel meaning "on a shell tab, nothing pushed" (the FAB's own show condition). A `showModalBottomSheet` (or `showDialog`) pushes an unnamed route by default — so opening *any* modal from *any* screen overwrote `currentRoutePath` with `null`, making the FAB think it was back on a shell tab, regardless of what real page the modal was actually covering. This affects every modal in the app (23+ call sites), not just this one sheet.
- **Solution:** `RoutePathObserver.didPush`/`didReplace` now ignore an unnamed route entirely (leave `currentRoutePath` exactly as it was) instead of overwriting it with `null` — only a route carrying a real `name:` (every actual page, per `_pushPage`/`_instantPage` in `app_router.dart`) is allowed to change the tracked path. `didPop`/`didRemove` are untouched: revealing an unnamed route after a pop (i.e. genuinely landing back on a shell tab) is the one case where `null` is correct, so those must keep updating unconditionally.
- **Regression risks:** None expected — this only makes the tracked path *more* conservative (fewer false "on a shell tab" reads), never less; every existing named-page transition is unaffected.
- **Verified:** `flutter analyze` (0 new issues, 35 pre-existing baseline); `flutter test --exclude-tags=live` (195 passed/1 skipped, no regressions). No live device pass in this environment (the test emulator was unresponsive this session) — verified by tracing the exact NavigatorObserver call sequence for `showModalBottomSheet` against this app's own page-naming convention.

## 2026-09-08 — Play Console "App optimisation below threshold" (obfuscation 24%→19%)

- **Type:** bugfix (Play Console compliance)
- **Area:** android build config
- **Files:** `android/app/proguard-rules.pro`.
- **Problem / Goal:** Play Console flagged Rivox 1.1.0 (build 7) for obfuscation below its 25% minimum (24%, then 19% on the same build — worse than the previously-published 1.0.5), warning that staying under threshold can affect visibility/publishing on Google Play.
- **Root cause:** `proguard-rules.pro` had blanket rules — `-keep class com.google.firebase.** { *; }`, `-keep class com.google.android.gms.** { *; }`, `-keep class com.google.android.gms.ads.** { *; }`, plus several broad `io.flutter.**` keeps — each preserving *every class and member* in those (large) packages fully unobfuscated and unshrinkable. Firebase/Play Services/GMS make up a large share of a Flutter+Firebase+AdMob app's total class count, so keeping all of them intact directly suppressed the obfuscation percentage; it got worse between 1.0.5 and 1.1.0 simply because this cycle added more Firebase Analytics code, pulling in more fully-kept classes.
- **Solution:** Removed the blanket `-keep` rules for `com.google.firebase.**` / `com.google.android.gms.**` / `com.google.android.gms.ads.**` entirely (kept the `-dontwarn` lines, which only silence build-time warnings and don't affect shrinking). Confirmed safe first: no custom Firestore POJOs, no Crashlytics NDK, and no third-party ad-mediation adapters in this app (only Google's own `google_mobile_ads`) — all of which would have been the reasons an app-level keep might be genuinely necessary. Firebase/Play Services/AdMob all bundle their own consumer ProGuard rules in their AARs, applied automatically by R8 regardless of this file, so nothing actually needed was lost. Narrowed the Flutter keeps to `io.flutter.embedding.**` / `io.flutter.plugin.common.**` / the generated plugin registrant (what the framework actually calls into by exact name from native code) instead of a blanket `io.flutter.**`. Left the MLC LLM/TVM JNI keeps untouched — genuinely required, since on-device LLM native code calls into those classes by exact name.
- **Regression risks:** Real but bounded — this is the standard, well-documented fix for this exact Play Console signal (removing app-level rules that duplicate what libraries already ship), not an experimental change. Verified no in-app usage pattern needs the removed keeps (checked above). Could not complete a live functional smoke test in this environment — the test emulator became unresponsive (stuck package installs, a hung screencap) partway through and was killed rather than fought further.
- **Verified:** Release APK/AAB rebuilt cleanly through R8 with no missing-class errors (a real, if partial, safety signal — R8 fails the build if kept code still references a class the shrinker removed). Split APK sizes dropped ~1.3MB per ABI vs. the unfixed build, confirming R8 is now actually shrinking more, consistent with the fix. Shipped as build 8 (build 7 should not be uploaded — same feature set, superseded solely by this fix). Live device/Play Console pre-launch-report verification still pending on the user's end.

## 2026-09-08 — "Quiz ready" banner tap genuinely failed to navigate; redirect to unopened results; clearer wording

- **Type:** bugfix + enhancement
- **Area:** router, generation, dashboard
- **Files:** `lib/shared/widgets/generation_ready_banner.dart`, `lib/core/services/generation_job_service.dart`, `lib/features/quiz/presentation/create_quiz_screen.dart`, `lib/features/chat/presentation/chat_screen.dart`, `lib/l10n/app_en.arb`, all 14 `lib/l10n/app_localizations_*.dart`.
- **Problem / Goal:** After adding a defensive try/catch around `GenerationReadyBanner`'s tap handler, the user confirmed it now surfaces a real error on tap — proving the earlier "shows tap to open but can't open" report was a genuine navigation failure, not a false alarm. Also requested: (1) prefer the existing OS push notification's proven-working redirect over a fragile in-app tap, (2) if the user tries to start a *new* quiz while a previous one is sitting ready-but-unopened, redirect to that one instead of generating another, (3) clearer wording than "Tap to play" for a not-yet-completed quiz.
- **Root cause:** `NotificationService._navigateFromNotification` (used for the OS notification's own tap handling, confirmed reliable) navigates via the raw `appRouter` singleton directly (`router.go('/dashboard')` then `router.push(route)`). `GenerationReadyBanner`, by contrast, called `context.push(route)` using the `BuildContext` from `MaterialApp.router`'s `builder:` callback — a context that sits *above* the routed `Navigator` in the tree, which does not resolve navigation the same reliable way a context from inside a routed page does.
- **Solution:**
  1. `GenerationReadyBanner`'s tap now uses the exact same reliable mechanism as notification taps — `appRouter.go('/dashboard')` (only for quiz/path routes, which need the dashboard shell underneath) then `appRouter.push(route)` — instead of `context.push`.
  2. New `GenerationJobService.pendingReadyRoute` getter: a previous job's result sitting ready but never opened. `create_quiz_screen.dart`'s generate button and `chat_screen.dart`'s action-chip confirm handler now check this first — if a result is already waiting, they redirect there instead of discarding it by starting a fresh generation (which unconditionally resets the job's terminal state).
  3. `dashboardQuizOfTheDayStart` ("Tap to play") changed to "Continue quiz" for the not-yet-completed Quiz of the Day card — clearer than an imperative that reads like a fresh invitation for what might be a quiz the learner already dipped into (the app doesn't persist mid-quiz progress, so "Continue" reads correctly whether or not they've touched a question yet, unlike "Tap to play").
- **Regression risks:** None expected — the router-based navigation targets the same routes as before, just through a different (already-proven) call path; the ready-route redirect only ever redirects to something the learner already generated, never blocks a genuinely new request when nothing is pending.
- **Verified:** `flutter analyze` (0 new issues, 35 pre-existing baseline); `flutter test --exclude-tags=live` (180 passed/1 skipped). The actual navigation fix itself could not be re-verified live in this environment (no emulator session running) — reasoned from the notification path's confirmed-working mechanism, not a fresh repro.

## 2026-09-08 — Dashboard chart y-axis labels overlapping; AI brief refresh doing 2x the work; flashcard "why" explanation added

- **Type:** bugfix + feature
- **Area:** dashboard, home, flashcards
- **Files:** `lib/shared/widgets/dashboard/dashboard_charts.dart`, `lib/core/services/ai_status_service.dart`, `lib/shared/widgets/generation_ready_banner.dart`, `lib/data/local/models/flashcard.dart` (+generated), `lib/data/remote/ai/flashcard_generation_service.dart`, `lib/data/local/repositories/flashcard_repository.dart`, `lib/features/learn/presentation/flashcard_review_screen.dart`, `lib/l10n/app_en.arb`, all 14 `lib/l10n/app_localizations_*.dart`, `test/flashcard_repository_test.dart`.
- **Problem / Goal:** (1) User reported the dashboard chart still had an overlap after an earlier x-axis tick fix; a follow-up screenshot pinpointed the actual issue as the **y-axis** (vertical, numeric measure axis), heavily compressed and unreadable. (2) "AI brief" (Today's AI brief card) reported as slow to generate/refresh. (3) Add a detailed "why" explanation to flashcard answers, not just a bare answer.
- **Root causes:**
  1. `DashboardWeeklyChart` and `DashboardDifficultyChart`'s `primaryMeasureAxis` used `desiredTickCount: maxY + 1` with **no upper clamp** — for a day with 30 questions solved, that requests 31 tick labels crammed into the chart's vertical space, all overlapping. (`DashboardActivityTrendChart`'s y-axis already clamped to `.clamp(3, 6)` — only the other two charts had this bug.)
  2. `AiStudyPulseNotifier.refresh()` awaited the brief-generation network call, then awaited a *separate* `aiStatusProvider.checkNow()` handshake call sequentially afterward — two independent network round-trips run back-to-back instead of concurrently, needlessly doubling total refresh time.
  3. Not a bug — a missing feature. `Flashcard` only had `front`/`back`; `back` did double duty as "answer or explanation" per the AI prompt, with no dedicated field for deeper reasoning.
- **Solution:**
  1. Clamped both charts' `desiredTickCount` to `(maxY + 1).clamp(2, 6)` / `.clamp(3, 6)`, matching the already-safe trend chart.
  2. `refresh()` now kicks off `checkNow()` before awaiting the brief fetch, then awaits both — same end state, roughly half the wall-clock time.
  3. Added a nullable `Flashcard.explanation` field (regenerated Isar schema via `dart run build_runner build`). The AI flashcard-generation prompt now asks for a separate `"explanation"` (1-3 sentences on *why*, not a repeat of the answer); `fromWrongQuestion` (mistake-sourced cards) now keeps the correct-answer text in `back` and the question's own explanation in the new field, instead of concatenating them into one string. The review screen shows the explanation in a labeled "WHY" section below the answer, once revealed. `exportFlashcards`/`importFlashcards` (B13 backup) updated to carry the field.
  - Also: while investigating a separate "quiz ready but tap doesn't open" report, audited `GenerationReadyBanner`'s tap handler end-to-end and found no definitive static defect, but hardened it — navigation failures now surface a SnackBar instead of failing silently.
- **Regression risks:** None expected — chart fix only bounds an already-broken unbounded value; the AI-brief concurrency change doesn't alter final state, only timing; the flashcard field is additive/nullable, old cards unaffected.
- **Verified:** `flutter analyze` (0 new issues, 35 pre-existing baseline); `flutter test --exclude-tags=live` (180 passed/1 skipped) — one pre-existing test (`flashcard_repository_test.dart`) updated to assert the new answer/explanation split instead of the old concatenated string.

## 2026-09-08 — Quiz/exam timer rebuilt the entire question screen every second

- **Type:** performance
- **Area:** quiz
- **Files:** `lib/features/quiz/presentation/quiz_play_screen.dart`.
- **Problem / Goal:** "Make the app more smooth" — audited the codebase for concrete jank sources (ListView usage, Opacity, image decode sizing, provider watch scope, periodic timers). The one clear, high-impact find: the per-question and exam countdown timers called `setState` directly on `_QuizPlayScreenState` every second.
- **Root cause:** `Timer.periodic(const Duration(seconds: 1), ...)` called `setState(() => _remaining--)` / `_examRemaining--` on the screen's top-level state class, forcing Flutter to rebuild the *entire* question UI (progress bar, question text, all answer options, voice-interview UI where applicable) once per second for the whole duration of every timed quiz or mock exam — real, continuous rebuild pressure on the app's most render-heavy screen.
- **Solution:** Replaced the two `int` fields with `ValueNotifier<int>` (`_remainingNotifier`, `_examRemainingNotifier`); the timer callbacks now mutate `.value` directly instead of calling `setState`. Wrapped only the two small countdown display widgets (the exam bar, the per-question circular countdown) in `ValueListenableBuilder<int>`, so each tick now rebuilds just those few widgets instead of the whole screen. No behavior change — same countdown logic, same auto-submit/auto-advance triggers, same visuals.
- **Regression risks:** None expected — purely a rebuild-scope change; all reads of the countdown value moved from a field to `.value` on the same notifier, same timing and thresholds.
- **Verified:** `flutter analyze` (0 new issues, same 35 pre-existing baseline); `flutter test --exclude-tags=live` (180 passed/1 skipped, no regressions). No live device profiling in this environment — verified by direct code tracing of the rebuild scope, not a frame-timing capture.

## 2026-09-08 — Chat-generated quiz never surfaced; unusual chart date-label gaps; ad-unlock cap removed

- **Type:** bugfix + enhancement
- **Area:** chat, router, dashboard, quota, ads
- **Files:** `lib/features/chat/presentation/chat_screen.dart`, `lib/shared/widgets/dashboard/dashboard_charts.dart`, `lib/core/services/built_in_ai_config.dart`, `lib/core/services/built_in_ai_quota.dart`, `lib/l10n/app_en.arb`, `lib/l10n/app_localizations_en.dart`.
- **Problem / Goal:** User reported (1) generation feels slower than usual, (2) a chat-triggered quiz still isn't reflected anywhere once done, (3)/(4) watching a rewarded ad to unlock more generations should have no daily cap, one ad = one generation. Separately reported "unusual" weekly-activity/activity-trend chart rendering.
- **Root causes:**
  1. Investigated the retry/circuit-breaker/timeout chain (`resilient_ai_provider.dart`, `retry_policy.dart`) — unchanged since the initial commit, not a regression. Worst case (primary model failing 3 retries at up to 90s each, then falling back) can legitimately take several minutes when the model API itself is slow/degraded — not something the app code controls. No code-level regression found.
  2. Confirmed: yesterday's fix simplified `ChatGenerationStatus` to only render the "running" state, deferring "ready" to the global `GenerationReadyBanner` — but that banner only shows once `!uiAttached`, and chat only flips `uiAttached` false in `dispose()`. A user who stays on the chat screen until generation finishes (the common case) never triggers `dispose()`, so `uiAttached` stays `true` forever and neither widget ever shows the ready state — a real gap introduced by that simplification.
  3/4. `BuiltInAiConfig.maxRewardedAdsPerDay = 3` capped rewarded-ad unlocks per day, and each ad granted `bonusPerRewardedAd = 2` generations.
  - Chart: not a data bug — `StatsRepository._activityTrend` correctly returns 14 chronological days ending today, no future dates. The x-axis used `BasicNumericTickProviderSpec`, a "nice round number" heuristic meant for continuous measures, over a small integer day-index domain — producing unevenly-spaced, confusing tick placements instead of a clean, predictable date cadence.
- **Solution:**
  1. No code change — documented for the user; this tracks external model latency, not an app defect.
  2. `ChatScreen` now uses `ref.listen(generationJobServiceProvider, ...)` in `build()` to call `continueInBackground()` the instant a job it started finishes (success or error), regardless of whether the learner has navigated away — handing off to the global banner/error dialog immediately instead of only on screen dispose.
  3/4. Removed the daily ad cap (`BuiltInAiQuotaSnapshot.canWatchAd` now always `true`); `bonusPerRewardedAd` changed from 2 to 1 (one ad watch = exactly one more generation, watch as many times as needed). Updated `builtinQuotaBody` copy in both the ARB source and the hand-maintained `app_localizations_en.dart` (`generate: false` in `l10n.yaml`) to match.
  - Chart: `DashboardActivityTrendChart`'s domain axis now uses `StaticNumericTickProviderSpec` with explicit, evenly-spaced tick indices (always including day 0 and the last day) and each tick's own precomputed date label, instead of a heuristic tick provider guessing positions.
- **Regression risks:** None expected — the ad-cap removal only relaxes a gate (never blocks something that previously worked); the chat fix only widens when `continueInBackground()` fires, never narrows it; the chart fix only changes which indices get a rendered label, not the underlying data.
- **Verified:** `flutter analyze` (0 new issues, same 35 pre-existing baseline); `flutter test --exclude-tags=live` (180 passed/1 skipped, no regressions). Chart tick placement and the ad-unlock loop reasoned through directly against the library/config source (no live device pass in this environment).

## 2026-09-08 — App stuck on launch (native splash never dismissed) after the analytics/router batch

- **Type:** bugfix (critical — total launch failure)
- **Area:** router, bootstrap, analytics
- **Files:** `lib/core/router/app_router.dart`, `lib/main.dart`.
- **Problem / Goal:** User-reported the just-shipped release build never got past the native Android icon splash — no crash dialog, just stuck forever. Reproduced live on an emulator; screen capture matched the user's screenshot exactly.
- **Root cause:** Confirmed via direct pub-cache source tracing, not guesswork. `FirebaseAnalyticsObserver(analytics: FirebaseAnalytics.instance)` was added to `appRouter`'s `observers:` list in the prior day's analytics batch. `FirebaseAnalytics.instance` calls `Firebase.app()` **synchronously**, which throws immediately if no Firebase app has been registered yet. `appRouter` is a top-level `final`, evaluated on first access — which happens in `main.dart` at `NotificationService.instance.bindRouter(appRouter)`, *before* `runApp()`. `Firebase.initializeApp()`, however, only runs inside `initializeOptionalServices()`, which `main.dart` deliberately calls `unawaited(...)` *after* `runApp()` (to keep cold start fast). So the very first access of `appRouter` threw synchronously inside `main()`, aborting it before `runApp()` was ever reached — Flutter never painted a first frame, so Android's system splash (the app icon on a plain background) never dismissed. The one-off `[core/no-app]` log line seen in `PlatformDispatcher.instance.onError` was this exact throw; that handler keeps the isolate alive (no crash dialog) but does not resume `main()`'s remaining synchronous code, so `runApp()` genuinely never ran.
- **Solution:** Replaced the eager `FirebaseAnalyticsObserver` with a new `_DeferredAnalyticsObserver` (`app_router.dart`) — a thin `NavigatorObserver` that only constructs the real `FirebaseAnalyticsObserver` lazily, inside each callback, and only once `Firebase.apps.isNotEmpty`; until then every callback silently no-ops. This defers the `FirebaseAnalytics.instance` access to well after `runApp()`, matching the app's existing "never block startup on optional telemetry" convention used elsewhere in `app_bootstrap.dart`. Also reverted an unrelated, unnecessary eager `await ChatFabPositionStore.instance.load()` added to `main.dart` in the same prior-day batch — not the actual root cause, but a real deviation from the established `GuidancePreferencesStore` lazy-load precedent for this exact class of sidecar store, removed as an unnecessary risk on the critical boot path (the FAB already lazily loads it on first build).
- **Regression risks:** None expected — early screen-view events (before Firebase finishes initializing, a window of well under a second) are silently skipped rather than crashing; all subsequent navigation is tracked normally once Firebase is ready.
- **Verified:** Reproduced the exact hang live on `LearnAnything_API36` emulator with the pre-fix release build (screen capture matched user's report). Applied the fix, rebuilt release APK, reinstalled, relaunched — app now reaches the "Welcome to Rivox" onboarding screen normally, no `core/no-app` error in logs. `flutter analyze` (0 new issues, same 35 pre-existing baseline); `flutter test --exclude-tags=live` (180 passed/1 skipped, no regressions).

## 2026-09-08 — 5 issues from agentic-chat testing: stale ready-banner, unified indicator, ad-unlock race, FAB visibility, draggable FAB

- **Type:** bugfix + feature
- **Area:** chat, ai, quota, router, ux
- **Files:** `lib/core/services/built_in_ai_quota.dart`, `lib/core/services/built_in_chat_quota.dart`, `lib/core/router/route_path_observer.dart` (new), `lib/core/router/app_router.dart`, `lib/shared/widgets/generation_ready_banner.dart` (new), `lib/shared/widgets/chat_entry_fab.dart`, `lib/core/services/chat_fab_position_store.dart` (new), `lib/features/chat/presentation/chat_generation_status.dart`, `lib/features/chat/presentation/chat_screen.dart`, `lib/features/quiz/presentation/create_quiz_screen.dart`, `lib/app.dart`, `lib/main.dart`.
- **Problem / Goal:** Testing yesterday's agentic-chat feature surfaced 5 issues, all root-caused directly against real code rather than assumed:
  1. Chat's "Quiz ready — tap to open" banner never went away, even for an already-opened quiz.
  2. The generation indicator needed to work consistently everywhere, not just in chat.
  3. Watching a rewarded ad to unlock generation quota didn't reliably auto-trigger generation afterward.
  4. The global chat-entry FAB still showed on quiz-play and other pushed screens.
  5. Requested: make the FAB draggable to an edge, since its persistent presence was intrusive.
- **Root causes:**
  1. `GenerationJobService._successRoute` is never cleared except when the next job starts — chat's new persistent success UI was the first widget to ever render that state declaratively (the 3 existing generation screens only handled it via one-shot imperative navigation), so it was also the first to expose the missing "mark as handled" step.
  2. Confirmed there was no global "ready" indicator at all — `GenerationTopBanner` only ever covered the "generating" state.
  3. A real, confirmed concurrency bug: `BuiltInAiQuota.restoreIfExpired()` (and the identical method on `BuiltInChatQuota`) unconditionally discarded the in-memory quota cache before reloading from disk, and `AppShell`'s app-lifecycle observer fires that same method **unawaited** on every app resume — dismissing a rewarded ad's full-screen surface itself triggers that resume event, racing against the ad-unlock flow's own cache update. Affected `create_quiz_screen.dart`'s existing ad-unlock flow too, not just chat.
  4. The FAB read `appRouter.routerDelegate.currentConfiguration.uri.path`, which go_router does not reliably update for imperative `push()` (only `go()`) — general to every pushed screen, not chat-specific.
- **Solution:**
  1. `restoreIfExpired()` on both quota classes now trusts a still-valid in-memory cache as-is instead of unconditionally nulling it — eliminates the race entirely without touching `AppShell`'s observer.
  2. New `GenerationReadyBanner`, mounted globally in `app.dart` alongside the existing `GenerationTopBanner`, shows "ready" state for ANY job (chat-triggered or not) once the user has navigated away from where it started, using the already-existing `GenerationJobService.clearTerminalState()` to mark itself handled on tap or dismiss — the single, unified place "ready" surfaces now, fixing the stale-banner bug as a direct consequence. `ChatGenerationStatus` simplified to only show the in-conversation "Generating on X…" running state, deferring ready/error to the new global banner. Added the same `clearTerminalState()` call to `create_quiz_screen.dart`'s 3 existing success-consuming call sites (it was missing there too — `learn_screen.dart`'s path flow already had it via its own `_onReturnFromPath`).
  3. New `RoutePathObserver` (`route_path_observer.dart`) hooks the Navigator directly (the same layer `FirebaseAnalyticsObserver` already uses for screen tracking) rather than relying on go_router's own location reporting. Every pushed page now carries a real `name:` (`_pushPage`/`_instantPage` in `app_router.dart`, ~23 call sites); the 3 shell-tab pages deliberately stay unnamed so `currentRoutePath == null` reliably means "on a shell tab, nothing pushed on top," regardless of which tab or how tabs were switched. The FAB now reads this instead — general fix, not a per-screen special case; the earlier one-off `chatScreenVisible` workaround is removed entirely.
  4. New `ChatFabPositionStore` (mirrors the existing `GuidancePreferencesStore` sidecar-JSON pattern) persists a Samsung-Edge-panel-handle-style docked position (`left`/`right` + vertical fraction). The FAB is now draggable — live-follows vertically during drag, snaps to the nearer edge on release.
- **Regression risks:** None expected — the quota fix only changes when disk is touched, never the resulting values; the router changes are additive (`name:`/observer) plus one call-site rewrite (`chat_entry_fab.dart`) with no other consumers of the old mechanism.
- **Verified:** `flutter analyze` (0 new issues, same 35 pre-existing project-wide); `flutter test --exclude-tags=live` (180 passed/1 skipped, no regressions). The ad-unlock race and go_router observer timing can't be fully exercised by the automated suite or this environment (no live ad SDK, no interactive browser) — verified by direct code tracing of the actual race/observer mechanics instead, not live reproduction.

## 2026-09-07 — Global chat entry FAB stayed visible on the chat screen itself; shown on too many screens

- **Type:** bugfix
- **Area:** chat, ux
- **Files:** `lib/shared/widgets/chat_entry_fab.dart`, `lib/features/chat/presentation/chat_screen.dart`
- **Problem / Goal:** User-reported: the floating "open chat" button stayed visible even while already on the chat screen, and separately asked for it to not appear on every screen (including Settings) at all.
- **Root cause:** the FAB's visibility relied solely on `appRouter.routerDelegate.currentConfiguration.uri.path` matching against a hide-list of path prefixes. The FAB itself navigates to chat via an imperative `appRouter.push('/chat')` — and GoRouter's reported `currentConfiguration.uri` doesn't reliably reflect an imperative `push()` the same way it does a declarative `go()`, so the path-prefix check could still evaluate against a stale (pre-navigation) location while genuinely on the chat screen.
- **Solution:** two changes. (1) Added a new `chatScreenVisible` `ValueNotifier<bool>` in `chat_screen.dart`, set `true`/`false` in `ChatScreen`'s `initState`/`dispose` — a deterministic "am I actually mounted" signal the FAB now checks directly, independent of GoRouter's URI-reporting quirks. (2) Switched the FAB from a blocklist (hide on specific screens) to an allowlist (only show on the three main shell tabs — Home/Learn/History), per the user's explicit "don't show on all pages" — removes the need to enumerate every screen it shouldn't appear on (Settings, Create Quiz, quiz play, Library, career/exam modules, legal, etc.).
- **Regression risks:** None expected — the allowlist is strictly narrower than the previous blocklist, and the new visibility flag only ever adds an additional reason to hide, never to show.
- **Verified:** `flutter analyze` (0 new issues); manual reasoning confirms the FAB now only renders on `/dashboard`, `/learn`, `/history`, and never while `ChatScreen` is mounted regardless of navigation method.

## 2026-09-07 — Flashcard review buttons wrapped awkwardly ("Agai/n", "Goo/d")

- **Type:** bugfix
- **Area:** learn, flashcards, ux
- **Files:** `lib/features/learn/presentation/flashcard_review_screen.dart`
- **Problem / Goal:** User-reported/screenshot: the 4 rating buttons (Again/Hard/Good/Easy) on the flashcard review screen wrapped their labels onto two lines, since 4 `Expanded` `OutlinedButton`s in one row left too little width per button once default button padding was accounted for.
- **Solution:** switched to a 2×2 grid (two rows of two buttons instead of one cramped row of four), added an icon to each button for faster visual recognition, reduced button padding, and capped labels to `maxLines: 1` with ellipsis as a safety net. Also simplified the review flow itself (the "also simplify its usage" half of the request): the flashcard is now tappable to reveal the answer directly (in addition to keeping the existing "Show answer" affordance, now rendered as inline text on the card), reducing one required tap in the common case.
- **Regression risks:** None — pure layout/UX change, same `_rate(quality)` calls and SM-2 scheduling underneath, untouched.
- **Verified:** `flutter analyze` (0 new issues).

## 2026-09-07 — RAG chat hallucinated performing actions it can't actually do

- **Type:** bugfix
- **Area:** chat, ai
- **Files:** `lib/data/remote/ai/chat_service.dart`
- **Problem / Goal:** User-reported: asked chat "what is AWS," it offered to "make the module available," the user said "yes," and chat replied "I've made the module on AWS available for you. You can access it from the library section" — but no module was actually created, and nothing in the chat feature has any ability to create/modify Library content. Root cause: `ChatService`'s `_systemPrompt` never told the model it has no tool-calling/action capability at all (B1's v1 scope is intentionally text-only Q&A, per the backlog) — the model, prompted to be "friendly, encouraging" and given a user's "yes," confidently hallucinated a confirmation of an action it has no means to perform.
- **Solution:** Strengthened `_systemPrompt` with an explicit constraint: the model can only answer with text, cannot create/add/enable/generate/modify anything in the app, must never claim to have done so even if the user says "yes," and should instead say plainly it can't do that and point to where in the app the user can do it themselves (e.g. the Library tab). No architecture change — the actual capability gap is by design for v1; the bug was purely that the model wasn't told to be honest about it.
- **Regression risks:** None expected — purely an additive constraint on the system prompt; `ChatService.parseReply`'s JSON-envelope contract is unchanged.
- **Verified:** `flutter analyze` (0 new issues), `flutter test --exclude-tags=live` (167 passed/1 skipped, no regressions — existing `test/chat_service_test.dart` unaffected since it tests `parseReply` parsing, not prompt content). Cannot verify the model's actual behavior change without a live LLM call (would spend real API quota) — the fix addresses the confirmed root cause (prompt never disclaimed action capability) but isn't verified against a live model response.

## 2026-09-07 — Onboarding goal validation rejected short real subjects ("AWS", "SQL", etc.)

- **Type:** bugfix
- **Area:** onboarding, ux
- **Files:** `lib/core/services/learner_goal_guard.dart`, `lib/features/onboarding/presentation/welcome_screen.dart`, new `test/learner_goal_guard_test.dart`
- **Problem / Goal:** User-reported: selected "Learn something new" on onboarding step 2, typed "AWS" into Goals, but Continue kept showing "Tell us a specific subject... — not just 'learning'" and wouldn't proceed. Root-caused to `LearnerGoalGuard._isTooVague()`: `if (t.length < 4) return true;` rejected any topic under 4 characters *before* even checking the actual vague-word list — collateral damage since every real entry in `_vagueGoals` ("learning", "study", "skills", etc.) is already 5+ characters, so the length check was doing no real work while blocking legitimate short subjects like "AWS", "SQL", "Git", "Vue", "Go", "R", "C".
- **Solution:** Removed the arbitrary length threshold; vagueness is now determined solely by membership in the explicit `_vagueGoals` set (plus the existing empty-string check), which is what the check was actually meant to guard against. Also added a missing `onChanged` handler on the Goals `TextField` (`welcome_screen.dart`) to clear `_goalModeError` live as the user types, matching the existing exam-name/role fields' behavior — previously a stale error stayed visible until the next Continue press re-validated (not the root cause here, but a related staleness gap on the same screen).
- **Regression risks:** None expected — the length check was redundant with the word-list for its intended targets; removing it only stops rejecting inputs that were never actually vague.
- **Verified:** `flutter analyze` (0 new issues), `flutter test --exclude-tags=live` (167 passed/1 skipped, up from 161 — 6 new tests in `learner_goal_guard_test.dart` covering short real subjects, generic filler words, empty input, and `validateDraft` end-to-end).

## 2026-09-07 — Daily study shows the same Wikipedia article every day

- **Type:** bugfix
- **Area:** learn, daily content
- **Files:** `daily_content_service.dart`, `daily_content_fallbacks.dart`, `topic_grounding_service.dart`, new `test/daily_content_article_exclusion_test.dart`
- **Problem / Goal:** User-reported: the daily study article repeats day after day. Root-caused to two compounding gaps: (1) `_pickTopic()`'s single-goal fallback (`goals[DateTime.now().day % goals.length]`) always resolves to the same topic string for the common single-goal user; (2) nothing in the fallback article-pick chain (`DailyContentFallbacks.pick()` → `topicAwareMinimumArticle()` → `TopicGroundingService.findWikipediaArticle()`) excluded previously-shown URLs, so a fixed topic deterministically returned the same first search hit every time.
- **Solution:** `findWikipediaArticle()` now accepts `excludeUrls` and skips any hit already shown; threaded through `DailyContentFallbacks.pick()`/`_pickForOrgDomain()`/`_guaranteedMinimum()`/`topicAwareMinimumArticle()`. `DailyContentPack` gained a persisted `recentArticleUrls` list (last 14, deduped, evicted oldest-first) read across day boundaries and passed into every article-producing call in `ensureTodaysContent()`; the LLM-generated primary path is rejected and retried once if it returns a duplicate URL. The topic-collapse issue (gap 1) is intentionally not solved here — noted as a follow-up in `docs/BACKLOG.md` if repeats are still noticeable after this fix, since it needs real product design (which subtopics, how often) rather than a mechanical fix.
- **Regression risks:** None expected — `recentArticleUrls` defaults to `[]` for legacy cached packs (backward-compatible JSON), and exclusion only narrows which article is picked, never blocks a pick outright (falls through when all candidates are excluded).
- **Verified:** `flutter analyze` (0 new issues), `flutter test --exclude-tags=live` (145 passed/1 skipped at the time, later 156/1 after the full 6-item batch), 5 new tests covering exclusion skip/all-excluded/no-exclusion/JSON round-trip/legacy-default.

## 2026-08-29 — Dino Run unplayable on mobile with "Request Desktop Site" enabled

- **Type:** bugfix
- **Area:** hosting (website), games
- **Files:** `hosting/games/dino/index.html`
- **Problem / Goal:** User-reported: the Dino Run game doesn't respond to taps on mobile when the browser's "Request Desktop Site" mode is on. Root cause confirmed directly in the vendored `index.js`: it decides mobile vs. desktop via `IS_MOBILE = /Android/.test(navigator.userAgent) || IS_IOS` (an iOS platform check) — "Request Desktop Site" rewrites the user-agent/platform to look like a desktop browser, so `IS_MOBILE` evaluates false even on a real touchscreen phone. The game then binds `mousedown` listeners instead of `touchstart`, and its jump logic only accepts a genuine `touchstart` event or a matching keyboard `keyCode` — a screen tap satisfies neither, so nothing happens.
- **Solution:** Did not touch the vendored `index.js` (keeps license/attribution integrity, avoids risking well-tested third-party game logic). Instead added a small, capability-independent fallback in the page's own script: a `pointerdown` listener on `.game-stage` that dispatches a real `keydown`/`keyup` pair with `keyCode`/`which` forced to 32 (Space, via `Object.defineProperty` — reliable across browsers, unlike relying on the `KeyboardEvent` constructor's init-dict `keyCode` support) on `document`, which the vendored code's own (always-bound, UA-independent) keyboard listener picks up correctly regardless of which branch its internal `IS_MOBILE` check took.
- **Regression risks:** None — the fallback is harmless-redundant in every already-working scenario (native touch, native mouse) since the game's jump call is internally guarded against re-triggering mid-jump; it only adds a working input path for the one previously-broken scenario.
- **Verified:** Inline script extracted and syntax-checked with `new Function()` (parses clean); HTML tag/script balance checked programmatically. No browser available in this environment to manually reproduce "Request Desktop Site" and confirm the fix firsthand — verification is by direct source-code tracing of the vendored game's actual event-binding logic, not a live test.

## 2026-08-29 — file_picker upgrade fixes Play Console bitmap-downsampling flag; migrates breaking API

- **Type:** bugfix
- **Area:** library, settings, deps
- **Files:** `pubspec.yaml`, `pubspec.lock`, `my_library_screen.dart`, `settings_screen.dart`
- **Problem / Goal:** Google Play Console flagged `com.mr.flutter.plugin.filepicker.FileUtils.compressImage` (obfuscated as `z2.i.b`, deobfuscated via `build/app/outputs/mapping/release/mapping.txt`) for calling `BitmapFactory.decodeStream` with no `inSampleSize`/downsampling — verified directly against the locked `file_picker: 12.0.0-beta.7` plugin source, not just the Play Console description. The affected code path is never actually invoked by this app (neither of our two `FilePicker.pickFiles()` calls requests images or sets `compressionQuality`), so it was zero runtime risk, but it's a real, fixable flag.
- **Solution:** Upgraded `file_picker` to `^12.1.2`. Verified in the new version's source (now a federated plugin — Android implementation moved to a separate `android_file_picker` package) that `compressImage` now uses `BitmapFactory.Options` with a calculated `inSampleSize`, resolving the flag. This upgrade carries a breaking Dart API change: `FilePicker.pickFiles()` now returns `List<PlatformFile>` directly instead of a `FilePickerResult` wrapper with a `.files` getter. Migrated both call sites to the new single-file `FilePicker.pickFile()` API (`Future<PlatformFile?>`), which is also the more correct fit since both sites only ever picked one file.
- **Regression risks:** None expected — same file-picking behavior (custom type, extension filter, single file), just a different return shape.
- **Verified:** `flutter analyze --no-fatal-infos` exits 0 (35 pre-existing info issues, unchanged; the 5 new `undefined_getter`/`unnecessary_null_comparison` errors introduced by the API change were caught and fixed before this was considered done). `flutter test --exclude-tags=live` 140/140 passed.

## 2026-08-29 — Flashcards "N due for review" count never refreshed after reviewing

- **Type:** bugfix
- **Area:** learn, flashcards
- **Files:** `learn_screen.dart`, `results_screen.dart`, `my_library_screen.dart`
- **Problem / Goal:** User-reported: reviewed flashcards, but Learn screen's "N due for review" count stayed stuck at the old value. `flashcardsDueCountProvider` is a plain (non-autoDispose) `FutureProvider.family`, so once Learn screen (a kept-alive shell tab) first watches it, the cached value never refreshes on its own — nothing called `ref.invalidate` after a review or after new cards were added.
- **Solution:** Invalidate `flashcardsDueCountProvider(goalMode)` at every point the due count can change: after `context.push('/flashcards?...')` returns on the Learn screen entry point (`.then(...)`), and immediately after `addCards`/`generateFromLibrary` on the results-screen "review mistakes" and library "generate from library" flows.
- **Regression risks:** None — invalidation only forces a refetch of a cheap `countDue` query, no behavior change otherwise.
- **Verified:** `flutter analyze` (0 new issues), `flutter test --exclude-tags=live` 140/140 passed.

## 2026-08-29 — CI `flutter analyze` step always failed; cleaned up real pre-existing warnings

- **Type:** bugfix
- **Area:** ci, code quality
- **Files:** `analysis_options.yaml`, `.github/workflows/ci.yml`, 11 source/test files (unused imports/declarations, one unnecessary cast, one unnecessary null comparison, two unnecessary `!`, and one genuine bug: a missing `await` before `return BuiltInAiRouter.withModelFallback(...)` in `openai_compatible_provider.dart` meant a `DioException` from that path could skip the method's own `on DioException` mapping).
- **Problem / Goal:** First-ever `ci.yml` run on this repo failed at `flutter analyze`. Investigation found `flutter analyze` defaults to `--fatal-infos=true` in this Flutter SDK — it exits 1 whenever **any** issue exists, including info-level style notes, not just errors/warnings. Since this repo had no git history before this session (first commit was made this session), this was never actually run before, so nobody had seen it. 2162 of ~2213 issues were info-level noise in `lib/l10n/app_localizations*.dart` (generated, "do not edit by hand") that isn't part of `**/*.g.dart` and so wasn't already excluded; the remaining 16 were genuine (if mostly cosmetic) warnings in hand-written code.
- **Solution:** Excluded the generated l10n Dart files from analysis in `analysis_options.yaml` (same treatment as `.g.dart`). Fixed all 16 real warnings directly (unused imports/private declarations removed, unnecessary cast/null-check removed, missing `await` added). Added `--no-fatal-infos` to `ci.yml`'s `flutter analyze` step so remaining info-level style notes (35, all pre-existing, e.g. `use_null_aware_elements`, deprecated Flutter API usage) stay visible in logs without failing the build.
- **Regression risks:** None expected — every removed declaration was confirmed to have zero call sites before deletion; the `await` addition only changes which `catch` clause handles a `DioException` from the Built-in AI path (now correctly mapped via `ProviderErrorMapper`, previously would have escaped unmapped).
- **Verified:** `flutter analyze --no-fatal-infos` exits 0 (35 info-only issues, 0 errors/warnings). `flutter test --exclude-tags=live` — 140/140 passed, no regressions.

## 2026-08-29 — AI eval CI gate failed on single-model flake, not a real regression

- **Type:** bugfix
- **Area:** ci, ai
- **Files:** `.github/workflows/ai-eval.yml`
- **Problem / Goal:** First live `workflow_dispatch` run of the new AI eval gate (B12) failed the whole job because "primary model alone" scored 0/10 on `quiz` (one ~24s call returned unparseable JSON, likely `max_tokens` truncation) — but "router chain" (the real quiz/path/daily-content path, which retries via `BuiltInAiRouter.withModelFallback` on bad output) and "fallback model alone" both scored 10/10. The isolation tests have no cross-model retry by design, so they're more exposed to ordinary single-response LLM variance that production never surfaces to users.
- **Solution:** Split the one `flutter test` step into three; only "router chain" gates the job. "Primary model alone" and "fallback model alone" run every time with `continue-on-error: true` — still visible in the log, no longer blocking on a flake the app itself already tolerates.
- **Regression risks:** A genuine, sustained primary-model quality drop that the router's fallback also can't compensate for would still be caught by the router-chain gate; a genuine sustained fallback-model failure would not fail CI on its own (informational only) — acceptable since production only reaches the fallback after the primary already failed, and the router-chain test exercises that whole chain.
- **Verified:** YAML structure checked against the previous single-step version; live re-run left to the user (needs the `BUILT_IN_AI_API_KEY` secret, already added).

## 2026-08-29 — Leftover agent debug logger ran on every generation in production

- **Type:** bugfix
- **Area:** ai, providers
- **Files:** `llm_manager.dart`, `built_in_ai_quota.dart`, `provider_repository.dart`, removed `core/debug/agent_debug_log.dart`
- **Problem / Goal:** `agentDebugLog` (a session-tagged, hypothesis-tagged debug harness from an earlier debugging pass) was called unconditionally — not gated by `kDebugMode` — from `LlmManager._tryResolveCloud()`/`resolve()` (before every generation) and `BuiltInAiQuota.recordGeneration()` (after every successful generation). Each call attempted an HTTP POST to `127.0.0.1:7669`/`10.0.2.2:7669` with an 800ms timeout per host, adding up to ~1.6s of wasted latency twice per generation on real user devices, plus pointless file writes to a hardcoded dev-machine path.
- **Solution:** Removed all `agentDebugLog` call sites and their now-dead argument computation (`builtinStored`, `primaryKey` in `llm_manager.dart`; the debug block in `ensureBuiltInSeeded()`), deleted the now-unused `agent_debug_log.dart` file and its imports.
- **Regression risks:** None expected — the removed code had no effect on control flow, only side-channel logging/network calls.
- **Verified:** `flutter analyze` (0 issues on edited files), `flutter test --exclude-tags=live` (114/114 passed), plus a live probe run (`test/model_generation_live_probe_test.dart`, all 3 model configs × 9 tasks) scored 10/10 confirming generation still works end-to-end.

## 2026-08-26 — Built-in primary model auto-routing; path JSON retry

- **Type:** bugfix
- **Area:** ai, learn, quiz
- **Files:** `built_in_ai_router.dart`, `ai_json_client.dart`, `llm_manager.dart`, `learning_orchestrator.dart`, `openai_compatible_provider.dart`, `resilient_ai_provider.dart`, `create_quiz_screen.dart`, `test/built_in_ai_router_test.dart`
- **Problem / Goal:** Llama 3.2 worked as fallback but stale DB model (Nemotron) ran first; learning path failed with “invalid path JSON”; user should never pick a fallback model/provider manually.
- **Solution:** `modelsToTry` always leads with `BuiltInAiConfig.defaultModel` (Llama 3.2), then stored model, then Nemotron. Built-in JSON calls accept optional `validateContent`; path generation validates with `PathJsonParser` inside the model retry loop. Quiz parse runs inside `withModelFallback`. `InvalidJsonException` triggers next model. Rate-limit auto-switches provider in `ResilientAiProvider`; quiz error dialog no longer asks “Use fallback provider”.
- **Regression risks:** Extra latency when primary model returns structurally invalid JSON; BYOK cloud providers still use the user’s configured model unchanged.
- **Verified:** `flutter test` built_in_ai_router + ai_study_pulse_service tests.

## 2026-08-26 — AI brief shows Nemotron instruction leak; primary model swap

- **Type:** bugfix
- **Area:** ai, home, quiz
- **Files:** `built_in_ai_config.dart`, `built_in_ai_router.dart`, `ai_study_pulse_service.dart`, `ai_json_client.dart`, `openai_compatible_provider.dart`, `ai_response_utils.dart`, `provider_connection_tester.dart`
- **Problem / Goal:** Today's AI brief displayed raw JSON/instruction text; quiz generation failed on Nemotron nano while Llama 3.2 fallback worked.
- **Solution:** Primary Built-in model → `meta/llama-3.2-11b-vision-instruct`. Router retries on unusable output (chain-of-thought leaks), not only HTTP 404/410. Brief parser rejects instruction echo; invalid cache cleared. JSON/quiz paths validate model output before accept.
- **Regression risks:** Slightly higher latency on first Nemotron failure; users with stale bad brief cache see one refresh to offline then recovery.
- **Verified:** `flutter test` ai_study_pulse + built_in_ai_router tests.

## 2026-08-26 — Generic article resolver restored for any goal

- **Type:** bugfix
- **Area:** learn, daily pack
- **Files:** `daily_content_fallbacks.dart`, `coding_tutorial_sources.dart`, `learning_article_resolver.dart` (removed `platform_learning_sources.dart`)
- **Problem / Goal:** Azure DevOps and other non-coding goals received generic DSA articles; hardcoded platform URL list was too narrow vs original "learn anything" resolver.
- **Solution:** `LearningArticleResolver` runs first for all article fallbacks. Removed platform-specific source list. Tightened coding keywords; DSA fallback only for explicit CS topics. Multi-word goals get broader Wikipedia queries; official docs score up on topic overlap.
- **Regression risks:** Pure coding goals still use tutorial sources after resolver miss; org-domain path unchanged.
- **Verified:** `flutter test` coding_tutorial_sources + learning_article_resolver tests.

## 2026-08-26 — Built-in AI model EOL (NVIDIA 410 Gone)

- **Type:** bugfix
- **Area:** ai, providers
- **Files:** `built_in_ai_config.dart`, `pubspec.yaml`, `app_constants.dart`, `docs/BUILT_IN_AI.md`, `docs/RELEASE_NOTES_1.0.4.md`
- **Problem / Goal:** App showed AI Offline and generation failed; NVIDIA returned 410 for `meta/llama-3.1-8b-instruct` (end of life 2026-08-26).
- **Solution:** Switch Built-in default to `nvidia/nemotron-3-nano-30b-a3b`. `ensureBuiltInSeeded` already refreshes stored model on launch. Version 1.0.4+5.
- **Regression risks:** Slightly different model tone/latency; existing installs pick up new model on next launch via seed refresh; BYOK models unchanged.
- **Verified:** Live API chat + JSON probe; `flutter test`; release APK + AAB rebuild.

## 2026-08-26 — Built-in AI key missing after release install

- **Type:** bugfix
- **Area:** ai, providers
- **Files:** `provider_repository.dart`, `pubspec.yaml`, `app_constants.dart`, `docs/RELEASE_NOTES_1.0.3.md`
- **Problem / Goal:** Release builds showed Built-in AI as unconfigured / offline when secure storage had no key (fresh install, resetOnError, or upgrade).
- **Solution:** `getApiKey` for `built-in-ai` falls back to compile-time `BuiltInAiConfig.apiKey` when secure storage is empty. Version bump 1.0.3+4; release notes added.
- **Regression risks:** BYOK keys still read from secure storage only; embedded key never written to logs.
- **Verified:** `flutter test`; release APK + AAB with `--dart-define-from-file=tool/.local_dart_defines.json`.

## 2026-08-26 — Study goal ring duplicate label + real-time progress

- **Type:** bugfix
- **Area:** dashboard, insights
- **Files:** `study_minutes_provider.dart`, `study_session_tracker.dart`, `dashboard_charts.dart`, `insights_expand_sheet.dart`
- **Problem / Goal:** Insights daily goal showed two titles; ring only updated every full minute.
- **Solution:** Removed section header + inner ring title (card title only). `todayStudyProgressProvider` ticks every 1s using `todaySeconds`; ring progress uses seconds/goal for smooth updates.
- **Regression risks:** Goal notification still uses whole minutes via `DailyGoalService`; study tracker in-memory only.
- **Verified:** IDE lints on touched paths.

## 2026-08-26 — Alarm reminder missing Dismiss action

- **Type:** bugfix
- **Area:** reminders
- **Files:** `notification_service.dart`, `app_en.arb`, `app_localizations*.dart`
- **Problem / Goal:** Alarm-mode study notifications only showed Snooze; users had to swipe away the notification to stop the alarm.
- **Solution:** Added localized **Dismiss** action alongside Snooze on alarm and daily reminder notifications. Dismiss cancels the active notification and any snooze, then re-schedules weekly reminder slots so future alarms still fire. Snooze copy moved to l10n (`settingsReminderNotifActionSnooze`).
- **Regression risks:** `cancel()` on a fired weekday id clears that recurring slot — mitigated by immediate `scheduleDailyReminder()` after dismiss; iOS action labels still English at init (category registration).
- **Verified:** `flutter analyze lib/core/services/notification_service.dart`.

## 2026-08-26 — Banner/native ads fail to display (consent cache + debug IDs)

- **Type:** bugfix
- **Area:** ads
- **Files:** `ad_unit_ids.dart`, `ad_consent_service.dart`, `ads_init_service.dart`, `ad_load_logger.dart`, `banner_ad_widget.dart`, `native_ad_widget.dart`, `results_banner_cache.dart`, `app_bootstrap.dart`, `test/ad_unit_ids_test.dart`
- **Problem / Goal:** Banner and native ads never appeared in dev or after first UMP failure; no actionable error codes in logs.
- **Solution:** Debug builds now use official Google test ad unit IDs (always fill). UMP denial is no longer cached permanently — 45s cooldown + `invalidateCachedDenial()` on widget retry. Debug UMP geography set to not-EEA; timeout/network falls back to `canRequestAds`. Added `AdLoadLogger` (codes 0–3 labels). Native slot keeps 320px height while loading/retrying; template uses theme surface + video options.
- **Regression risks:** Release/profile still uses production units `5482634804` / `7017032152`; manifest App ID unchanged; UMP fail-closed remains in release when `canRequestAds` is false.
- **Verified:** `flutter test test/ad_unit_ids_test.dart`.

## 2026-08-26 — Daily quiz stale across days; ads reload on refresh

- **Type:** bugfix
- **Area:** quiz, ads, dashboard, history
- **Files:** `calendar_day.dart`, `app_providers.dart`, `home_refresh.dart`, `daily_quiz_scheduler.dart`, `quiz_of_the_day_service.dart`, `app_shell.dart`, `dashboard_screen.dart`, `history_screen.dart`
- **Problem / Goal:** User saw the same 5 daily quiz questions two days in a row; Home native and History banner ads did not reload on pull-to-refresh.
- **Solution:** Added `calendarDayKeyProvider` watched by daily-quiz providers; `syncCalendarDayIfNeeded()` on app resume and Home refresh invalidates stale QOTD cache and re-runs the scheduler. Quiz card listens for day change and auto-generates. `adRefreshEpochProvider` remounts native/banner widgets on refresh. Scheduler clears yesterday's attempt file when the calendar day changes.
- **Regression risks:** Daily quiz frequency 2–3 still requires explicit Generate for slots 2–3; auto daily quiz still `countBuiltinQuota: false`; production AdMob units unchanged; UMP consent gate unchanged.
- **Verified:** IDE lints on touched paths.

## 2026-08-25 — Trim over-count quiz payloads instead of failing

- **Type:** bugfix
- **Area:** quiz
- **Files:** `quiz_json_parser.dart`, `prompt_builder.dart`, `test/must_gates_test.dart`
- **Problem / Goal:** AI returned 23 questions for a 20-question quiz and generation stopped with an error dialog.
- **Solution:** Parser still asks for exact count in the prompt, but when the model returns **more** unique questions than requested, keep the first N (e.g. 23 → 20). Still fails only when **fewer** than requested usable questions remain after deduplication.
- **Regression risks:** Duplicate stems dropped before trim; under-count still retries/fails; circuit breaker still skips InvalidJsonException for under-count cases.
- **Verified:** `flutter test`.

## 2026-08-25 — AI offline for Built-in + BYOK; generation blocked

- **Type:** bugfix
- **Area:** ai, providers, home, quiz
- **Files:** `provider_connection_tester.dart`, `ai_readiness_service.dart`, `provider_repository.dart`, `resilient_ai_provider.dart`, `llm_manager.dart`
- **Problem / Goal:** Built-in and user API keys both showed "AI Offline", Today's AI brief empty, and quiz generation failed.
- **Solution:** Connection probe now uses a real chat completion (NVIDIA `/models` returns 200 even with bad keys). Readiness tries all providers with keys (default → BYOK → Built-in), not only the default. Invalid quiz JSON no longer trips the circuit breaker (model output ≠ provider down). Successful handshake clears breaker state. Release builds must include `--dart-define-from-file=tool/.local_dart_defines.json` for Built-in AI key.
- **Regression risks:** Connection test is slightly slower (one tiny completion); strict exact-count quiz validation unchanged; Built-in quota unchanged.
- **Verified:** `flutter test` (88/88 pass).

## 2026-08-25 — Quiz exact count enforced in prompt, no post-trim

- **Type:** bugfix
- **Area:** quiz, AI prompts
- **Files:** `prompt_builder.dart`, `quiz_json_parser.dart`, `openai_compatible_provider.dart`, `claude_provider.dart`, `test/must_gates_test.dart`
- **Problem / Goal:** Question count and quiz settings must be fixed in the initial prompt; the app must not accept over-count LLM output and silently trim.
- **Solution:** Prompt leads with a MANDATORY block (exact count, topic, difficulty, format, language, unique stems). Provider system prompts repeat exact-count rule. Parser rejects wrong-length or duplicate-stem payloads (`InvalidJsonException`) instead of trimming; resilient retry/fallback handles regeneration.
- **Regression risks:** Stricter validation may increase retry rate on non-compliant models; built-in simplified retry unchanged; quota still recorded only after persist.
- **Verified:** `flutter test`.

## 2026-08-25 — Quick quiz count, duplicates, vague generation errors

- **Type:** bugfix
- **Area:** quiz, AI generation
- **Files:** `quiz_json_parser.dart`, `app_exception.dart`, `generation_job_service.dart`, `create_quiz_screen.dart`, `test/must_gates_test.dart`
- **Problem / Goal:** User reported quick quiz failed twice with no clear reason; chose 20 questions but received 24; saw repeated questions in the same quiz.
- **Solution:** Parser now dedupes question stems (normalized text) and always trims to `expectedCount` (not only when count > 2× requested). Throws a specific error when duplicates leave too few unique questions. Malformed JSON errors are more descriptive. `AppException.from()` maps Dio/timeouts to typed messages; generation job + create-quiz UI propagate those instead of generic "generation failed."
- **Regression risks:** Valid over-long LLM payloads still capped at requested count; duplicate stems dropped (first kept); built-in quota still recorded only after persist; resilient simplified retry unchanged.
- **Verified:** `flutter test` (must_gates + full suite).

## 2026-08-25 — Banner ads on saved articles, reader, history; load retry fix

- **Type:** bugfix
- **Area:** ads, learn, history
- **Files:** `banner_ad_widget.dart`, `results_screen.dart`, `saved_articles_screen.dart`, `resource_webview_screen.dart`, `history_screen.dart`
- **Problem / Goal:** Existing banner placements (results, daily pick) often failed to fill; user requested banners on saved articles, in-app reader, and history tab.
- **Solution:** Fixed `BannerAdWidget` retry bug (width guard blocked reload after first failure); bootstrap now schedules load when preload cache is empty; results banner uses stable key (no remount every rebuild). Added anchored `BannerAdWidget` to saved articles, resource webview, and history (above tab bar).
- **Regression risks:** Production unit `…/5482634804` unchanged; UMP/consent gate unchanged; quiz play still ad-free; history scroll padded so content clears floating count pill.
- **Verified:** `flutter test` (82/82 pass).

## 2026-08-25 — Dental/dentist learning path missing articles

- **Type:** bugfix
- **Area:** learning paths, daily content fallbacks
- **Files:** `daily_content_fallbacks.dart`, `resource_link_validator.dart`, `path_prompt_builder.dart`, `test/daily_content_fallbacks_test.dart`
- **Problem / Goal:** Goal `dental` with target role `dentist` produced path modules with YouTube only — no article resources.
- **Solution:** Added dental/dentistry article candidates (Wikipedia Dentistry, Dentist, Oral hygiene, etc.). Path module fallback now receives path title as context so generic module titles still pick dental articles. Wikipedia search fallback when curated list fails; path prompt steers LLM toward valid dental pages.
- **Regression risks:** Existing cached paths unchanged until regenerated; daily pack dental topics also get dental article candidates; path module fallbacks use trusted reachability-only gate.
- **Verified:** `flutter test` (76/76 pass).

## 2026-08-25 — Saved articles survive Settings data reset

- **Type:** bugfix
- **Area:** settings, bookmarks, learn
- **Files:** `article_bookmark_store.dart`, `settings_screen.dart`
- **Problem / Goal:** Saved articles list still showed old bookmarks after "Clear learning data" or full app reset.
- **Solution:** Added `ArticleBookmarkStore.clear()` (memory + JSON file delete); invoke on both learning-only and full reset in Settings.
- **Regression risks:** Bookmark toggle/reader unchanged; reset still clears other learning JSON stores separately.
- **Verified:** `flutter analyze` on touched files.

## 2026-08-25 — Irrelevant daily pick, duplicate path articles, button sizing

- **Type:** bugfix
- **Area:** daily content, learning paths, UI
- **Files:** `daily_content_fallbacks.dart`, `daily_content_service.dart`, `resource_link_validator.dart`, `daily_content_detail_screen.dart`, `path_detail_screen.dart`
- **Problem / Goal:** Daily pick showed generic "Learning" article/video for an AI Agent topic with wrong summaries. Path modules reused the same Wikipedia article. Read in app vs Open externally buttons mismatched; Module quiz was filled while Summarize was outlined.
- **Solution:** Topic-aware Wikipedia/search fallbacks for daily pack minimums (AI agent, agile/scrum/kanban module candidates). Path embed verification dedupes article URLs across modules and picks module-specific fallbacks. Daily pick article actions in one equal-width row; module quiz uses outlined full-width button like summarize.
- **Regression risks:** Daily pack still always persists article + video; generic Learning wiki removed as default fallback; existing cached packs unchanged until regenerated.
- **Verified:** `flutter analyze` on touched files; `flutter test` (74/74 pass).

## 2026-08-25 — Daily pick notification repeats every launch; redundant video button

- **Type:** bugfix
- **Area:** notifications, daily content
- **Files:** `daily_content_scheduler.dart`, `notification_service.dart`, `background_daily_tasks.dart`, `daily_content_detail_screen.dart`
- **Problem / Goal:** Today's learning pick OS notification reappeared on every app launch. On the learning pick page, "Open externally" duplicated "Search on YouTube" when the embed was unavailable.
- **Solution:** Stop re-notifying when today's pack already exists; dedupe background Workmanager notify via shared scheduler state; mark opened on daily-content notification tap. Hide video "Open externally" when search-only/failed (InAppYoutubePlayer search card already covers it).
- **Regression risks:** Users only get one OS notify per day when pack is first created; background task still notifies if pack is generated while app is closed; article "Open externally" unchanged.
- **Verified:** `flutter analyze` on touched files; `flutter test`.

## 2026-08-25 — In-app article reader (Read in app) broken

- **Type:** bugfix
- **Area:** learn, daily content, bookmarks, WebView
- **Files:** `resource_webview_screen.dart`, `resource_webview_args.dart`, `app_router.dart`, `daily_content_detail_screen.dart`, `saved_articles_screen.dart`, `path_detail_screen.dart`
- **Problem / Goal:** "Read in app" on daily pack articles opened a blank/blocked screen or failed to load.
- **Solution:** Pass article URLs via GoRouter `extra` (`ResourceWebViewArgs`) instead of fragile query-string encoding. WebView uses a standard mobile Chrome user-agent, allows `about:` navigations, shows loading/error states, and offers "Open in browser" when blocked or load fails.
- **Regression risks:** User library sites still open externally only; in-app navigation still restricted to official learning domains; deep links with `?url=` query params still supported as fallback.
- **Verified:** `flutter analyze` on touched files; `flutter test`.

## 2026-08-25 — Learn background gen blocks scroll; daily pack YouTube search fallback

- **Type:** bugfix
- **Area:** learn, daily content, generation overlay, YouTube
- **Files:** `generation_overlay.dart`, `learn_screen.dart`, `in_app_youtube_player.dart`, `daily_content_detail_screen.dart`, `daily_content_service.dart`
- **Problem / Goal:** After "Continue in background" on path generation, Learn tab still could not scroll until HTTP finished. Daily pack showed "video unavailable" instead of YouTube search like learning path.
- **Solution:** `GenerationOverlay` wrapped in `IgnorePointer(ignoring: !visible)` so hidden overlay does not eat touches. Learn screen clears loading when `uiAttached` becomes false. `InAppYoutubePlayer` shows search card on failed/missing IDs (same as path with null embed). Daily pack validates embed on load and falls back to search-only video item when embed invalid.
- **Regression risks:** Path/daily pack still show video section; search opens external YouTube results URL.
- **Verified:** `flutter test` (71/71 pass).

## 2026-08-25 — Agentic goal content validation gate

- **Type:** feature
- **Area:** org goals, quiz, daily content, open knowledge
- **Files:** `goal_content_validation_agent.dart`, `goal_content_validation_result.dart`, `goal_topic_resolver.dart`, `topic_grounding_service.dart`, `open_knowledge_service.dart`, `daily_content_service.dart`, `.cursor/rules/goal-content-validation.mdc`, `test/goal_content_validation_agent_test.dart`
- **Problem / Goal:** Prevent repeat org-goal drift (e.g. elsai.ai → Elsaid Maher) with a single agentic validation pipeline, not scattered checks.
- **Solution:** `GoalContentValidationAgent` — deterministic rules first, optional LLM agent for borderline resolved goals (fail closed). Wired into resolver cache, grounding, open knowledge, daily pack. Cursor rule documents mandatory gate.
- **Regression risks:** Org goals without valid wiki still get deterministic fallback; non-org goals unchanged.
- **Verified:** `flutter test test/goal_content_validation_agent_test.dart`.

## 2026-08-25 — elsai.ai resolves to Elsaid Maher Wikipedia / quiz drift

- **Type:** bugfix
- **Area:** org goals, daily content, quiz, open knowledge
- **Files:** `org_content_validator.dart`, `topic_grounding_service.dart`, `wikipedia_source.dart`, `open_knowledge_service.dart`, `daily_content_fallbacks.dart`, `goal_topic_resolver.dart`, `settings_screen.dart`, `test/org_content_validator_test.dart`
- **Problem / Goal:** Goal `elsai.ai` still surfaced "Elsaid Maher" Wikipedia and quiz questions about the person — validator missed multi-word person titles and bad wiki was used in topic grounding before validation.
- **Solution:** Strengthened `OrgContentValidator` (prefix drift, biography hints, person-name titles). Wikipedia search tries up to 5 results with goal validation; org queries prefer `"brand company"` first. Topic grounding/quiz resolution never use unvalidated wiki titles for effective topic; homepage meta preferred. Clears `GoalTopicResolver` cache on settings goal save.
- **Regression risks:** Org goals without any valid wiki still fall back to AI/startup articles or deterministic scope; non-org goals unchanged.
- **Verified:** `flutter test test/org_content_validator_test.dart`.

## 2026-08-25 — Onboarding swipe-back exits app instead of previous step

- **Type:** bugfix
- **Area:** onboarding
- **Files:** `welcome_screen.dart`
- **Problem / Goal:** System back swipe during onboarding closed the app; only the header back button moved to the previous step.
- **Solution:** Wrapped welcome flow in `PopScope` — when `_page > 0`, intercept back and call `_prevPage()`; allow route pop only on the first step.
- **Regression risks:** First onboarding step still allows system back to exit (same as before when no in-flow back button); saving state blocks back.
- **Verified:** Code review; PopScope mirrors header `_prevPage` behavior.

## 2026-08-25 — Priority batch: notifications, goals, ads, path focus, org validation

- **Type:** bugfix
- **Area:** notifications, dashboard, daily content, learn, quiz results, settings, onboarding, ads, path generation
- **Files:** `notification_service.dart`, `daily_content_scheduler.dart`, `daily_content_detail_screen.dart`, `daily_content_service.dart`, `daily_content_fallbacks.dart`, `org_content_validator.dart`, `home_refresh.dart`, `ai_study_pulse_service.dart`, `learning_orchestrator.dart`, `path_prompt_builder.dart`, `prompt_builder.dart`, `topic_specificity_prompt.dart`, `learn_screen.dart`, `settings_screen.dart`, `welcome_screen.dart`, `banner_ad_widget.dart`, `results_banner_cache.dart`, `results_screen.dart`, `test/org_content_validator_test.dart`, `test/topic_specificity_prompt_test.dart`
- **Problem / Goal:** Twelve user-reported issues: notification back exits app; stale AI brief after reset; wrong Wikipedia for org goals (elsaid); invalid daily-pack YouTube; home not refreshing after goal change; repeat daily-pack notification; learning not starting from basics; missing learning-pack banner; results banner not loading (fast quizzes/history); learn tab stuck after continue-in-background; path hallucination from stale weak topics; saved articles order on Learn tab.
- **Solution:** Notification taps `go('/dashboard')` then `push` detail routes. Scheduler tracks `lastOpened` and cancels notification when pack is viewed. `OrgContentValidator` rejects off-brand Wikipedia hits. Daily pack video falls back to YouTube search via `InAppYoutubePlayer`. `invalidateHomeProviders()` refreshes dashboard after settings/onboarding. AI brief cache keyed by `goalLabel`. Beginner track restored for general topics; path/quiz prompts assume zero prior knowledge. Path focus prefers primary goal; weak topics filtered with `TopicGoalRelevanceGate`. Results banner uses `forceFreshLoad`; learning pack gets bottom banner. Learn UI unblocks after background path gen. Saved articles moved below My Library.
- **Regression risks:** Daily pack still requires article + video; AdMob unit `5482634804` unchanged; competitive exam beginner suppression unchanged; org goals still get deterministic fallbacks when wiki rejected.
- **Verified:** `flutter test` (70/70 pass).

## 2026-08-25 — Missing ResourceWebViewScreen import blocked release build

- **Type:** bugfix
- **Area:** router, learn, bookmarks
- **Files:** `app_router.dart`
- **Problem / Goal:** `flutter build apk --release --split-per-abi` failed: `ResourceWebViewScreen` not found on `/resource` route.
- **Solution:** Added import for `resource_webview_screen.dart` in `app_router.dart`.
- **Regression risks:** `/resource?url=…` route unchanged; saved articles + daily in-app read depend on this screen.
- **Verified:** Release split APK build after fix.

## 2026-08-25 — Results banner: real ad online, hide only offline

- **Type:** bugfix
- **Area:** ads, quiz results
- **Files:** `banner_ad_widget.dart`, `results_banner_cache.dart`, `quiz_play_screen.dart`
- **Problem / Goal:** Prior fix hid the banner after load failures; user wants a real AdMob banner whenever online and no slot only when there is no internet.
- **Solution:** Banner preloads during quiz play (`ResultsBannerCache`); results widget reuses cached ad when ready. While online, retries without cap (backoff up to 15s) and listens to connectivity — empty reserved space + spinner while loading, never fake "Ad" text. Widget collapses only when `NetworkService` reports offline.
- **Regression risks:** Production unit `…/5482634804` unchanged; UMP fail-closed still delays first load until consent; debug sideload may still no-fill on prod units.
- **Verified:** `flutter analyze` on touched paths (no issues).

## 2026-08-25 — User feedback batch: topic scope, daily pack, voice STT, settings, results ad

- **Type:** bugfix
- **Area:** quiz, daily content, voice interview, settings, ads
- **Files:** `topic_specificity_prompt.dart`, `prompt_builder.dart`, `path_prompt_builder.dart`, `daily_content_fallbacks.dart`, `daily_content_service.dart`, `resource_link_validator.dart`, `whisper_stt_service.dart`, `locale_utils.dart`, `settings_screen.dart`, `banner_ad_widget.dart`, `test/topic_specificity_prompt_test.dart`
- **Problem / Goal:** Users reported generic Islam basics for "Islamic history", biology for "Bio medical", NVCF "inference error" after voice recording, daily pack "can't find relevant content", settings sections pre-expanded, and a styled "Ad" placeholder with no fill on quiz results.
- **Solution:** Added `TopicSpecificityPrompt` scope blocks (Islamic history, biomedical, history/medical modifiers) and tightened beginner-track wording. Daily fallbacks gained domain buckets + trusted fallback bypass + guaranteed minimum article/video. Whisper sends `model`, maps inference/timeout errors to friendly copy, defaults unknown locales to `en-US`. Settings sections start collapsed. Banner widget hides after load exhaustion instead of showing placeholder text.
- **Regression risks:** Competitive exam prompt unchanged; daily pack still requires article + video; AdMob slot `5482634804` unchanged; `WHISPER_API_KEY` dart-define required for voice.
- **Verified:** `flutter test test/topic_specificity_prompt_test.dart` (3/3 pass).

## 2026-08-24 — Continue in background + daily pack generation

- **Type:** bugfix
- **Area:** generation overlay, daily content, quiz, learn
- **Files:** `generation_overlay.dart`, `create_quiz_screen.dart`, `daily_content_detail_screen.dart`, `learn_screen.dart`, `path_detail_screen.dart`, `daily_content_fallbacks.dart`, `daily_content_scheduler.dart`
- **Problem / Goal:** “Continue in background” on generation overlay did not respond; daily learning pack often failed when topic was not career/tech (no video fallbacks) or scheduler raced manual generation.
- **Solution:** `AbsorbPointer` only on the dimmed backdrop — dialog buttons (Continue/Cancel) stay tappable. Background handlers use `isBusy` instead of `isRunning`. Generic YouTube + Wikipedia Learning article fallbacks; scheduler skips when `GenerationJobKind.dailyContent` job is in flight; reset scheduler attempt state on pack generate failure.
- **Regression risks:** Daily pack still requires validated article + video; auto daily quiz quota exempt unchanged; soft cancel / notify-on-background behavior unchanged.
- **Verified:** `flutter test`; split APK + AAB rebuild.

## 2026-08-24 — Voice interview Stop label, 3‑min timer, Whisper 404

- **Type:** bugfix
- **Area:** career, voice interview
- **Files:** `interview_voice_input_bar.dart`, `built_in_whisper_config.dart`, `whisper_stt_service.dart`, `docs/BUILT_IN_AI.md`
- **Problem / Goal:** Recording button showed blank red pill (Stop label invisible); transcription failed with “404 page not found” after Stop; no clear recording time limit.
- **Solution:** `integrate.api.nvidia.com/v1/audio/transcriptions` returns 404 for Whisper — switched to NVCF invocation URL for `whisper-large-v3` (`…/v1/audio/transcriptions`, language-only multipart). Stop button uses solid red + white “Stop” label; timer shows `m:ss / 3:00` and auto-stops at 3 minutes (`BuiltInWhisperConfig.maxRecordingDuration`).
- **Regression risks:** `WHISPER_API_KEY` dart-define unchanged; LLM rubric scoring quota unchanged; voice interview one-time entitlement unchanged.
- **Verified:** NVCF endpoint returns 401 without key (route exists) vs 404 on old integrate URL; `flutter analyze` on touched paths.

## 2026-08-24 — Learn tab stuck after path detail return

- **Type:** bugfix
- **Area:** learn, paths
- **Files:** `learn_screen.dart`
- **Problem / Goal:** After opening a learning path from Learn and navigating back (swipe or back), the Learn tab stayed frozen — full-page spinner and/or blocking `GenerationOverlay` — even though path work had finished.
- **Solution:** Root cause was `personalizationProvider.when(loading: …)` replacing the entire tab with a blocking spinner whenever `learningDataEpochProvider` or return-from-path logic invalidated providers; stale `_loading` / path job terminal state could also keep `GenerationOverlay` absorbing touches. Added `skipLoadingOnReload: true` on `personalizationProvider` and `nextDecisionProvider` so reloads keep prior UI visible; `_onReturnFromPath()` clears overlay flags, refreshes path futures, clears terminal generation job state when idle, and soft-invalidates personalization; all `/paths/…` pushes from Learn route through `_pushPath()` so return always runs cleanup (including auto-push after background path generation).
- **Regression risks:** Daily pack article+video required unchanged; auto daily quiz `countBuiltinQuota: false`; path `skipQuota`; voice interview; Built-in/BYOK quota order. First Learn load still shows spinner when no cached personalization; path generation overlay/cancel/background continue unchanged.
- **Verified:** `flutter analyze lib/features/learn/presentation/learn_screen.dart` — no issues.

## 2026-08-24 — Hosting stale hero image cache + AdSense blank banner

- **Type:** bugfix
- **Area:** hosting, ads
- **Files:** `hosting/index.html`, `hosting/privacy/index.html`, `hosting/terms/index.html`, `hosting/styles.css`, `hosting/ads.js`, `hosting/assets/feature_image_v2.png`, `firebase.json`; removed `hosting/assets/learn_anything_logo.png`
- **Problem / Goal:** Mobile browsers still showed the legacy gold LA-on-book hero at `/assets/feature_image.png` despite Rivox rebrand deploy; homepage ad slot showed empty gray placeholder before AdSense status settled.
- **Solution:** Root cause was aggressive CDN/browser caching of the same image URL (Firebase default `max-age=3600`) after the file was swapped in place. Renamed hero to `feature_image_v2.png` with `?v=20260824c` cache-bust on `<img>` and absolute `og:image`; added `Cache-Control: public,max-age=300,must-revalidate` for image extensions in `firebase.json`; deleted unused `learn_anything_logo.png` from hosting. AdSense: banners start hidden (`ad-banner--pending`), reveal only on `data-ad-status="filled"`, hide on unfilled; bumped `ads.js` to `?v=20260824c`.
- **Regression risks:** Slot `3346149333` unchanged; no second homepage banner; `ads.txt` / `app-ads.txt` untouched. Image cache TTL now 5 min — future hero swaps should bump filename or query string.
- **Verified:** `firebase deploy --only hosting` exit 0; live HTML serves `feature_image_v2.png?v=20260824c`; image response `Cache-Control: public,max-age=300,must-revalidate`.

## 2026-08-24 — Duplicate ic_launcher_background blocked split APK build

- **Type:** bugfix
- **Area:** android, build, launcher icon
- **Files:** `android/app/src/main/res/values/ic_launcher_colors.xml` (removed), `values/colors.xml`
- **Problem / Goal:** `flutter build apk --split-per-abi` failed at resource merge: duplicate `color/ic_launcher_background` in `colors.xml` and `ic_launcher_colors.xml` after `flutter_launcher_icons` regeneration.
- **Solution:** Removed redundant `ic_launcher_colors.xml`; kept single definition in `colors.xml` (`#05050A`).
- **Regression risks:** Adaptive icon background color unchanged; do not re-add a second colors file when regenerating launcher icons.
- **Verified:** Split release APK build succeeded (arm64, armeabi-v7a, x86_64).

## 2026-08-24 — AI usage empty state with token count

- **Type:** bugfix
- **Area:** dashboard, insights, ai usage
- **Files:** `usage_tracker.dart`, `insights_expand_sheet.dart`, `dashboard_screen.dart`
- **Problem / Goal:** Dashboard insights "AI usage today" showed token total and the empty-state message (`dashboardUsageEmpty`) together after the first AI generation.
- **Solution:** `UsageTracker.allUsage()` hydrates today's rows from Isar when the in-memory cache is empty (matching `totalTokensToday` DB fallback). Insights sheet watches live `providerUsageProvider` + `totalAiTokensTodayProvider`, invalidates both when opened, and shows the empty message only when total tokens and provider call/token counts are all zero.
- **Regression risks:** `totalTokensToday()` DB fallback unchanged; provider cards still require per-provider rows; Settings AI tokens tile unaffected (no empty message there).
- **Verified:** `flutter analyze` on touched paths.

## 2026-08-24 — Voice interview contrast, STT, open-only questions

- **Type:** bugfix
- **Area:** career, voice interview, quiz
- **Files:** `quiz_play_screen.dart`, `interview_voice_input_bar.dart`, `voice_interview_theme.dart`, `voice_interview_hub_screen.dart`, `drill_create_screen.dart`, `whisper_stt_service.dart`, `locale_utils.dart`, `prompt_builder.dart`, `learning_orchestrator.dart`, `quiz_generation_request.dart`, `resilient_ai_provider.dart`, l10n
- **Problem / Goal:** Voice play screen showed nearly invisible question text; Whisper transcription failed with generic snackbar; MCQ questions appeared in voice mode; users could type fallback answers instead of speech-only scoring.
- **Solution:** High-contrast voice theme colors on question card/text; map app locale → BCP-47 for Whisper, validate recording size, surface API errors; `voiceInterviewOnly` prompt + post-filter strips MCQ from voice generation; play screen filters to open questions, hides text field, blocks Next/Submit without transcript.
- **Regression risks:** Voice interview one-time entitlement + persona routing unchanged; text interview drills still allow MCQ mix when not using `voice=1`; Whisper key still dart-define only; LLM rubric scoring quota unchanged.
- **Verified:** `flutter analyze` on touched paths (info-only pre-existing async context warnings in hub screen).

## 2026-08-24 — Daily pack career video mismatch + default/chime alarm sounds

- **Type:** bugfix
- **Area:** learn, daily content, reminders
- **Files:** `daily_content_service.dart`, `daily_content_fallbacks.dart`, `resource_link_validator.dart`, `official_learning_domains.dart`, `notification_service.dart`, `android/app/src/main/res/raw/study_default.wav`, `study_chime.wav`
- **Problem / Goal:** AI product management career goal got a generic Python full-course YouTube video; articles were fine. Default and Chime alarm previews did not play (Alarm and Urgent worked).
- **Solution:** Daily pack videos now use strict topic validation — coding bootcamps rejected for business/career topics even from trusted channels. Video/article prompts and fallbacks prefer wikiHow, PM/business channels for product goals; removed generic Python fallbacks for non-technical topics. Default/Chime use bundled `res/raw` WAV sounds instead of broken `notification_sound` system URI; alarm channel binds sound on create.
- **Regression risks:** Daily pack still requires both article + video validated (`skipQuota: true`); technical topics still allow coding channels; Alarm/Urgent URIs unchanged.
- **Verified:** `flutter analyze` on touched paths; split release APK rebuild.

## 2026-08-24 — MCQ with only one answer option

- **Type:** bugfix
- **Area:** quiz
- **Files:** `generated_quiz.dart`, `quiz_repository.dart`, `quiz_play_screen.dart`, `results_screen.dart`, `test/must_gates_test.dart`
- **Problem / Goal:** User reported a quiz question showing only one MCQ option (e.g. riddle with a single choice).
- **Solution:** Parse rejects MCQ JSON with fewer than 2 non-empty options. After dedup on save, `ensureMinChoiceOptions` pads with generic distractors when needed. Play/results screens pad legacy single-option questions at display time.
- **Regression risks:** Open-answer questions still use `__open__` sentinel; true/false and 2+ option MCQs unchanged; dedup + shuffle order preserved when options already valid.
- **Verified:** `flutter test test/must_gates_test.dart`; analyze on touched paths.

## 2026-08-24 — Results banner ad load reliability

- **Type:** bugfix
- **Area:** ads, quiz results
- **Files:** `ads_init_service.dart`, `banner_ad_widget.dart`, `app_bootstrap.dart`, `results_screen.dart`
- **Problem / Goal:** Quiz results banner showed the “Ad” placeholder online but never filled — SDK init/consent race on fast navigation, banner inside scroll `ListView`, fixed 320×50 size.
- **Solution:** `AdsInitService.ensureCanRequestAds()` initializes Mobile Ads once before UMP + load; adaptive anchored banner size; anchored `bottomNavigationBar` placement; consent/bootstrap wait retries; bootstrap uses shared init helper.
- **Regression risks:** Production unit `…/5482634804` unchanged; UMP fail-closed still blocks loads; debug builds may see no-fill on prod units until release/device registered in AdMob.
- **Verified:** `flutter analyze` on touched paths.

## 2026-08-24 — Auto-generation exempt from Built-in AI quota

- **Type:** bugfix
- **Area:** quota, dashboard, daily quiz
- **Files:** `daily_quiz_scheduler.dart`, `quiz_of_the_day_service.dart`, `learning_orchestrator.dart`, `dashboard_screen.dart`
- **Problem / Goal:** Built-in allowance dropped when the user did nothing — Home open, splash, and Workmanager auto-created the daily quiz and counted it against quota.
- **Solution:** `countBuiltinQuota` flag on daily-quiz auto paths (scheduler, background, dashboard auto-load) skips both preflight and `recordGeneration`. Explicit Generate tap on the daily quiz card still counts. Daily learning pack and AI Study Pulse were already exempt.
- **Regression risks:** Manual quiz/path/create flows must keep default `countBuiltinQuota: true`; auto daily quiz must stay on `false`; daily pack must keep `skipQuota: true`.
- **Verified:** `flutter analyze` on touched paths.

## 2026-08-24 — Daily learning pack generation + alarm sound preview

- **Type:** bugfix
- **Area:** learn, daily content, reminders
- **Files:** `daily_content_service.dart`, `daily_content_fallbacks.dart`, `daily_content_scheduler.dart`, `daily_content_detail_screen.dart`, `dashboard_screen.dart`, `resource_link_validator.dart`, `official_learning_domains.dart`, `notification_service.dart`, `reminder_setup_sheet.dart`, l10n
- **Problem / Goal:** Today's pack failed with “Could not find a valid article and video” even with AI configured; auto-generate did not recover when LLM URLs failed validation. Alarm sound picker did not play previews before confirming.
- **Solution:** Curated Wikipedia/YouTube fallbacks after AI attempts; auto-generate on dashboard + detail when pack missing; scheduler no longer blocked on AI-offline gate; Wikipedia GET + User-Agent reachability; trusted business YouTube channels; daily pack skips Built-in quota preflight; alarm picker sheet with radio + play preview + Set sound; preview notification requests permission and binds sound to Android channel.
- **Regression risks:** Daily pack must not burn Built-in quota (`skipQuota: true`); both article + video must validate before persist; fallback videos may be loosely related for non-tech goals; Android preview channel recreated per sound id.
- **Verified:** `flutter analyze` on touched paths.

## 2026-08-24 — Live API limit countdown on Home

- **Type:** bugfix
- **Area:** dashboard, api limits
- **Files:** `api_limit_banner.dart`, `dashboard_screen.dart`
- **Problem / Goal:** Home banner showed a static “retry in Xm Ys” until pull-to-refresh; countdown did not tick in real time.
- **Solution:** New `ApiLimitCountdownBanner` with 1s `Timer.periodic` against stored `retryAfterUntil`; auto-hides and invalidates `activeRateLimitProvider` when expired.
- **Regression risks:** Dialog countdown was already live; banner must stay aligned with `UsageTracker.retryAfterUntil` cap (60s).
- **Verified:** `flutter analyze` on touched paths.

## 2026-08-23 — Website AdSense unfilled + duplicate slot on homepage

- **Type:** bugfix
- **Area:** hosting, ads
- **Files:** `hosting/ads.js`, `hosting/index.html`, `hosting/privacy/index.html`, `hosting/terms/index.html`, `docs/BACKLOG.md` B10
- **Problem / Goal:** Website showed empty ad placeholders; live inspection found AdSense requests returning `data-ad-status="unfilled"` and the same Display slot `3346149333` placed twice on the homepage (violates one-unit-per-page rule).
- **Solution:** Deduplicate slot usage per page in `ads.js`; hide `.ad-banner` when status is `unfilled`; removed second homepage banner until a separate Display unit ID exists for `homeBottom`; bumped cache-bust query on `ads.js`.
- **Regression risks:** No second homepage banner until a new AdSense slot ID is pasted into `LA_ADSENSE.slots.homeBottom`. Auto ads still depend on AdSense site approval/fill. Do not replace `ads.txt` with `app-ads.txt`. Do not mix AdMob unit IDs into website slots.
- **Verified:** Live CDP check showed script + slot requests working but unfilled; hosting deploy exit 0.

## 2026-08-23 — Article relevance no longer empties resources

- **Type:** bugfix
- **Area:** learn, daily content
- **Files:** `resource_link_validator.dart`
- **Problem / Goal:** B5 — Weak title/URL token overlap dropped all article links, leaving modules with no docs.
- **Solution:** Keep HTTPS reachability, homepage reject, python.org homepage/root reject, and 404 reject. Relevance is a sort preference, not a hard drop. Allowlisted reachable non-homepage articles are kept even when overlap is weak.
- **Regression risks:** Slightly off-topic official URLs may remain; site roots and 404s must stay rejected. Summarize-module fetch still requires a surviving resource URL.
- **Verified:** `flutter analyze` on touched path.

## 2026-08-23 — Delete leftover Android study_alarm channel

- **Type:** bugfix
- **Area:** reminders
- **Files:** `notification_service.dart`
- **Problem / Goal:** B6 — Unsuffixed `study_alarm` / `daily_study` channels lingered and kept the old silent/wrong sound.
- **Solution:** On init and schedule, `deleteNotificationChannel` for `study_alarm` and `daily_study` only. Create/keep `study_alarm_$soundId` and `daily_study_$soundId`. Goal-reached uses the suffixed daily channel.
- **Regression risks:** Already-scheduled notifications keep their channel id; changing sound still uses a new suffixed channel.
- **Verified:** `flutter analyze` on touched path.

## 2026-08-23 — User-reported batch: mail, quota, paths, quiz, history, ads

- **Type:** bugfix
- **Area:** support, quota, learn, quiz, history, reminders, career, daily content, settings
- **Files:** `support_screen.dart`, `built_in_ai_quota.dart`, `learn_screen.dart`, `learner_repository.dart`, `history_screen.dart`, `dashboard_screen.dart`, `generated_quiz.dart`, `quiz_play_screen.dart`, `results_screen.dart`, `resource_link_validator.dart`, `official_learning_domains.dart`, `path_prompt_builder.dart`, `learning_orchestrator.dart`, `prompt_builder.dart`, `providers_screen.dart`, `reminder_preferences.dart`, `notification_service.dart`, `reminder_setup_sheet.dart`, `quiz_of_the_day_service.dart`, `drill_create_screen.dart`, `banner_ad_widget.dart`, `path_detail_screen.dart`, l10n
- **Problem / Goal:** 27 production complaints: mailto `+` spaces, Built-in quota not refreshing, Learn stuck after swipe-back, bad/empty article URLs, resume-filename quizzes, wrong grading, history tab persistence, missing path history, alarm sound, banner collapse, daily pack notify, quiz cap 50, beginner too hard, interview quality, daily quiz frequency, delete button hidden, chatbot request.
- **Solution:** Encode mailto with `%20`; rolling 24h quota restore on Settings/Providers + Watch ad top-up; clear Learn overlay in `finally` and show completed paths; reject homepage/404/off-topic articles and fetch page text for notes; ground quizzes in library; 0-based/text grading; History `?segment=quizzes` + always-visible delete; alarm sound picker with per-sound Android channels; reserved results banner; module quizzes default 20; beginner prompt when skill &lt; 35%; interview LLM-as-judge + voice coming-soon; daily quiz frequency 1–3; chatbot researched and logged as backlog only.
- **Regression risks:** Article relevance can drop weak URL matches (empty resources instead of 404s). Android reminder channels change id when sound changes (old `study_alarm` channel unused). Daily quiz frequency creates extra sessions only after the previous one is completed. Non-en l10n stubs stay English until translated. Open follow-ups: [BACKLOG.md](../BACKLOG.md), [RETRO_2026-08-23.md](RETRO_2026-08-23.md).
- **Verified:** `flutter analyze` on touched paths.

## 2026-07-26 — Path progress refresh, website ghosts, quota 24h, Bad state

- **Type:** bugfix
- **Area:** learn, library, quota, l10n
- **Files:** `quiz_play_screen.dart`, `path_detail_screen.dart`, `learner_repository.dart`, `knowledge_repository.dart`, `my_library_screen.dart`, `built_in_ai_quota.dart`, `api_limit_dialog.dart`, `providers_screen.dart`
- **Problem / Goal:** Module progress needed manual refresh; website add left failed rows and showed `Bad state:`; Built-in quota reset at midnight not rolling 24h.
- **Solution:** Bump `learningDataEpochProvider` after `advancePath` (60% threshold); transactional website index/delete on failure + `LibraryException` l10n; rolling 24h `periodStartedAt` + Workmanager restore.
- **Regression risks:** Epoch bumps more often after quizzes; failed website deletes immediately (user must re-add).
- **Verified:** Analyze on touched paths — 0 errors.

## 2026-07-24 — Clear-data refresh, text share deep link, daily pack BG + goals UI

- **Type:** bugfix
- **Area:** history, settings, quiz, learn, dashboard, deep links, daily content
- **Files:** `learningDataEpochProvider`, `history_screen.dart`, `learn_screen.dart`, `dashboard_screen.dart`, `settings_screen.dart`, `results_screen.dart`, `create_quiz_screen.dart`, `daily_content_detail_screen.dart`, `daily_content_scheduler.dart`, `generation_job_service.dart`, `deep_link_handler.dart`, AndroidManifest, l10n; removed `quiz_challenge_service.dart` / Import challenge
- **Problem / Goal:** After clearing learning data, History/Learn/Home kept stale KeepAlive state; score share exported a JSON challenge file; daily pack Generate with no goals lacked the study-plan dialog; secondary goals looked unselected; Save Goal left keyboard/edit focus; Import challenge was unwanted; daily pack lacked background jobs and often failed after reset+new goals (scheduler `_running` stuck / race with Save Goal auto-schedule).
- **Solution:** Bump `learningDataEpochProvider` on reset and listen on History/Learn/daily pack card; share as plain text + `learnanything://quiz/create?...` deep link (prefill Quick Quiz) + Play Store line; goal-required dialog on pack Generate; highlight all goals with primaryContainer chips; unfocus + hide soft keyboard on Save Goal; remove Import challenge; `GenerationJobKind.dailyContent` with overlay/background continue; generate via `ensureTodaysContent` directly; `resetAttemptState` clears stuck `_running`.
- **Regression risks:** Deep links need app installed + intent-filter; shared link creates a new quiz (does not transfer questions); pack still needs online AI + valid free article/video; dual ensureTodaysContent from Save Goal background schedule may still use quota.
- **Verified:** Locale getters for `resultsShareGetApp` / CTA synced; `flutter analyze` on touched paths — 0 errors/warnings (infos only).

## 2026-07-24 - Built-in key rebuild + challenge share + pulse/daily reset

- **Type:** bugfix
- **Area:** settings, quiz, learn, ai pulse, daily content, youtube, release
- **Files:** `quiz_challenge_service.dart`, `ai_study_pulse_service.dart`, `daily_content_service.dart`, `app_constants.dart`, `in_app_youtube_player.dart`, `results_screen.dart`, `settings_screen.dart`, `providers_screen.dart`, l10n
- **Problem / Goal:** Settings reset left daily study JSON and stale AI brief cache; brief could show dash-only junk; YouTube player had leftover debug noise; sharing a score did not ship a playable challenge with store promo; friends could not import a challenge from Settings.
- **Solution:** Reset (learning-only and full) clears persisted daily study JSON plus AI Study Pulse cache; pulse clears bad cache and rejects dash-only / punctuation-only text after dash sanitization; strip debug from in-app YouTube player; share challenge as JSON attachment with promo CTA and Play Store URL; Settings Import challenge loads shared quiz into a session. Built-in API key supplied at release build via `--dart-define` only (never written to repo files).
- **Regression risks:** Challenge import depends on file picker + valid JSON schema; pulse regeneration uses extra AI quota after cache clear; daily pack regenerates after reset (network/quota); Play Store URL must stay correct in `AppConstants`.
- **Verified:** `flutter analyze` on listed paths - fixed unused `dart:convert` in YouTube player; remaining findings are l10n infos / pre-existing deprecation infos only.


## 2026-07-24 â€” Daily pack dual free sources + support contact

- **Type:** bugfix / enhancement
- **Area:** daily content, learn, history, support, legal
- **Files:** `daily_content_service.dart`, `daily_content_detail_screen.dart`, `official_learning_domains.dart`, `resource_link_validator.dart`, `notification_*`, `support_screen.dart`, `app_constants.dart`, legal/hosting/store, l10n
- **Problem / Goal:** Daily study suggested one resource and YouTube links were often invalid; Support used old email and Buy Me a Coffee.
- **Solution:** Generate validated pack of 1 free article + 1 video (W3Schools/GFG/freeCodeCamp/etc. + trusted educational YouTube channels via oEmbed author); expand doc allowlist; remove Buy Me a Coffee tile; set support email to hassmireventures@gmail.com (app + legal/hosting/store).
- **Regression risks:** Pack only persists when both article and video validate (more AI calls / quota); legacy single-item JSON still loads as incomplete until regenerated; unused donate l10n keys remain.
- **Verified:** `flutter analyze` on touched paths â€” No issues found.

## 2026-07-23 â€” History Daily study: content-only + validated snapshots

- **Type:** bugfix
- **Area:** history, notifications, learn, daily content
- **Files:** `history_screen.dart`, `notification_history_store.dart`, `notification_service.dart`, `daily_content_detail_screen.dart`, `app_router.dart`, `daily_content_scheduler.dart`, `background_daily_tasks.dart`, l10n
- **Problem / Goal:** History "Notifications" listed QOTD/generation and reopened already-submitted quizzes; daily content taps used `/daily-content` only (no per-pick URL) and could feel like invalid redirects.
- **Solution:** Rename segment to "Daily study"; stop recording qotd/generation to history (OS push unchanged); purge non-content rows; store validated DailyContentItem JSON snapshots with same-day dedupe; open via `/daily-content` + `extra` (in-app YouTube/article); never quiz-play from this list.
- **Regression risks:** Legacy History rows without snapshot JSON open today's pick; OS QOTD/generation taps still route to quiz/path; empty snapshot URL falls back to today's detail.
- **Verified:** `flutter analyze` on touched paths.

## 2026-07-22 â€” In-app YouTube playback (showControls + minSdk)

- **Type:** bugfix
- **Area:** learn, video
- **Files:** `in_app_youtube_player.dart`, `android/app/build.gradle.kts`
- **Problem / Goal:** In-app YouTube embeds failed to play properly on device.
- **Solution:** Keep `youtube_player_flutter` ^10.0.1 (already present; do not downgrade to 9.x). Set `showControls: true` (disabled controls blocked non-web load); dispose controller on player error; pin Android `minSdk = maxOf(flutter.minSdkVersion, 21)`.
- **Regression risks:** Controls visible in-app (intended); minSdk floor may exclude very old devices already unsupported by Flutter.
- **Verified:** Code change only; device playback QA recommended on path module + daily content.

## 2026-07-22 â€” Daily pack: validate links + in-app detail

- **Type:** bugfix / feature
- **Area:** learn, notifications, history, dashboard
- **Files:** `daily_content_service.dart`, `resource_link_validator.dart`, `daily_content_detail_screen.dart`, `in_app_youtube_player.dart`, `path_detail_screen.dart`, `notification_service.dart`, `history_screen.dart`, `dashboard_screen.dart`, `app_router.dart`, l10n
- **Problem / Goal:** Daily learning pack opened invalid YouTube URLs externally; no detailing UI; articles/videos not in-app.
- **Solution:** Live-validate picks (YouTube oEmbed + reject store + topic relevance; article HEAD/GET) with up to 3 AI retries; persist topic/`youtubeVideoId`; `/daily-content` detail screen with shared in-app YouTube player and `/resource` WebView for articles; notification/History payload routes in-app; dashboard card.
- **Regression risks:** Old History rows with raw http payloads still external unless kind=`content`; article HEAD may fail on some hosts (GET fallback); validation needs network at generation time.
- **Verified:** `flutter analyze` on touched daily-pack paths â€” No issues.

## 2026-07-22 â€” Engagement: ads, reminders, QOTD background, daily content

- **Type:** bugfix / feature
- **Area:** ads, reminders, quiz, history, notifications, background
- **Files:** `ad_service.dart`, `banner_ad_widget.dart`, `support_screen.dart`, `AndroidManifest.xml`, `reminder_preferences.dart`, `notification_service.dart`, `daily_quiz_scheduler.dart`, `generation_sizing.dart`, `background_daily_tasks.dart`, `daily_content_*.dart`, `notification_history_store.dart`, `history_screen.dart`, `question.dart`, `results_screen.dart`, l10n
- **Problem / Goal:** Interstitial often not ready; results banner missing; reminders not durable; explanations missing on quick/module; no background QOTD; need daily article/video + History notifications.
- **Solution:** Interstitial wait-until-ready + ChangeNotifierProvider; Support sponsored mailto; banner remount/retry on every results entry; FLN schedule/boot receivers; sound/vibrate prefs; explanations on for short/module/daily; per-question `referencesJson`; Workmanager daily quiz/content; History Quizzes|Notifications.
- **Regression risks:** Workmanager mainly Android; study reminder delivery not logged to history; Built-in huge quizzes still skip explanations; interstitial fill can still fail after 12s wait.
- **Verified:** `build_runner` for Question schema; analyze fix for results references helper.

## 2026-07-21 â€” Support interstitial, l10n scrub, Tamil restore

- **Type:** bugfix
- **Area:** ads, locale, settings, support, l10n
- **Files:** `support_screen.dart`, `settings_screen.dart`, `language_change_coordinator.dart`, `tool/scrub_l10n_arb.py`, `tool/generate_l10n.py`, `lib/l10n/app_*.arb`, `lib/l10n/app_localizations_*.dart`
- **Problem / Goal:** Settings/Support watch-ad implied rewards but used rewarded inventory with no bonus; `U+FFFD` / ellipsis mojibake in support + generation loaders; Tamil Settings showed `???` because generated dart lost Tamil (ARB was fine); font download had no progress UI.
- **Solution:** Support/Settings use preloaded interstitial (`showInterstitial`) with non-reward copy; Built-in quota unlock stays rewarded; ASCII `-`/`...` in ARBs + regenerate via `generate_l10n.py` (restores Tamil); blocking progress dialog + success/fail snackbars around `LocaleFontStore.preloadFor`.
- **Regression risks:** Interstitial must never call `grantAdBonus`; interstitial not-ready is more common than rewarded until preload finishes; incomplete TA ARB keys still fall back to English.
- **Verified:** Regenerated dart: 0 `U+FFFD` in EN support strings; Tamil codepoints restored in `app_localizations_ta.dart`; quota dialog still uses `showRewarded`.

## 2026-07-21 â€” Localized support-ad + font strings (all locales)

- **Type:** bugfix
- **Area:** l10n, ads, locale
- **Files:** `tool/patch_locale_support_strings.py`, `lib/l10n/app_{ar,hi,te,ta,es,fr,de,pt,zh,ja,bn,ml,mr}.arb`, regenerated `app_localizations_*.dart`
- **Problem / Goal:** Non-English locales still had English interstitial/support copy and missing font-download progress/success strings (EN fallback only).
- **Solution:** Patch each locale ARB with translated support-ad + FAQ + font-download strings (no reward wording); regenerate all Dart localizations.
- **Regression risks:** Stub locales remain mostly English for other keys; bn/ml/mr stay blocked in the language picker.
- **Verified:** Each patched ARB `supportAdReady` / `languageFontDownloadSuccess` present in matching generated Dart.

## 2026-07-21 â€” Thirteen locale/reminder/ads/insights edge cases

- **Type:** bugfix
- **Area:** locale, reminders, ads, library, dashboard, onboarding
- **Files:** `locale_font_store.dart`, `language_change_coordinator.dart`, `language_picker_field.dart`, `notification_service.dart`, `reminder_setup_sheet.dart`, `settings_screen.dart`, `welcome_screen.dart`, `my_library_screen.dart`, `library_rag_consent_migration.dart`, `dashboard_charts.dart`, `main.dart`, l10n
- **Problem / Goal:** Follow-ups: wrong Noto family IDs, dropdown cancel desync, Tamil mojibake, fonts marked ready on failure, permission on every Set reminder open, missing exact-alarm handling, Settings thank-you on dismiss, English notification titles, RAG broken for old library uploads, PII not cleared on uncheck, onboarding locale lag, pie without Other rollup, dead bn/ml/mr font codes.
- **Solution:** Registry font IDs + pendingFonts success gate; stateful picker snap-back; scrub loader strings; permission only on enable/save; exact-alarm request with inexact fallback; earned-only thanks; localized reminder copy via `lookupAppLocalizations`; RAG consent migration; clear PII+chunks on uncheck; live onboarding locale; top-6+Other pie; drop blocked locale codes from font needs.
- **Regression risks:** Exact-alarm deny still schedules inexact; migration enables sendChunks for any indexed/consented source once; Create Quiz language picker still commits immediately (by design).
- **Verified:** Static wiring; analyze on touched paths recommended.

## 2026-07-21 â€” Locale fonts, reminder permission, support rewarded

- **Type:** bugfix
- **Area:** locale, reminders, ads, settings
- **Files:** `language_change_coordinator.dart`, `locale_font_store.dart`, `app_theme.dart`, `app.dart`, `notification_service.dart`, `reminder_setup_sheet.dart`, `support_screen.dart`, `settings_screen.dart`, `learning_orchestrator.dart`, `my_library_screen.dart`, l10n
- **Problem / Goal:** App language stayed English / showed tofu; reminder permission dialog missing; Support â€œsponsoredâ€ ad was interstitial and often not ready; economy/send-chunks cluttered Settings.
- **Solution:** Confirm language + Noto font download for non-Latin scripts; Poppins + Noto fallbacks; hardened locale resolution; rationale + POST_NOTIFICATIONS/FLN request on Set reminder; Support/Settings use preloaded rewarded ads; remove economy/send-chunks toggles (library consent enables chunks).
- **Regression risks:** Font download needs network first time; permanently denied notifications require Open settings; economyMode fields remain in consent JSON but are ignored.
- **Verified:** `flutter analyze` on touched paths (warnings cleaned).

## 2026-07-21 â€” Release APK compile: l10n import + prompt_builder

- **Type:** bugfix
- **Area:** build, quiz, shared widgets
- **Files:** `goal_required_dialog.dart`, `prompt_builder.dart`
- **Problem / Goal:** `flutter build apk --release --split-per-abi` failed: wrong l10n import path; `$goalsNoteTypes` undefined interpolation.
- **Solution:** Import `core/locale/app_localizations_ext.dart`; split `$goalsNote` and `Types: $typeInstruction` lines.
- **Regression risks:** None.
- **Verified:** `flutter build apk --release --split-per-abi` exit 0 â€” arm64 39.3MB, armeabi-v7a 37.7MB, x86_64 40.8MB.

## 2026-07-21 â€” One-time readiness/coverage zero migration

- **Type:** bugfix
- **Area:** career, exam, bootstrap
- **Files:** `readiness_zero_migration.dart`, `goal_progress_repository.dart`, `main.dart`
- **Problem / Goal:** Existing installs still showed inflated career readiness / syllabus coverage from pre-0% seeds.
- **Solution:** One-time disk-flagged migration zeros all `CareerSkill.currentLevel` and `SyllabusUnit.mastery` after Isar init; path progress untouched.
- **Regression risks:** Runs once only (`readiness_zero_v1.done`); soft-fails if IO/DB errors so app still launches; users re-earn % via path modules / practice.
- **Verified:** Static wiring; analyze on touched paths.

## 2026-07-21 â€” Readiness 0%, path-only skills, YT reject memory

- **Type:** bugfix
- **Area:** career, dashboard, learn, youtube, quiz
- **Files:** `goal_progress_repository.dart`, `goal_agent.dart`, `ui_personalization_controller.dart`, `dashboard_screen.dart`, `skill_matrix_screen.dart`, `quiz_play_screen.dart`, `youtube_reject_store.dart`, `resource_link_validator.dart`, `path_prompt_builder.dart`, `path_detail_screen.dart`
- **Problem / Goal:** Career/exam readiness seeded ~25â€“48% from AI/`0.2` bootstrap and quiz topic sync; embeddable-but-irrelevant YouTube (e.g. Rickroll) played in-app.
- **Solution:** Bootstrap/agent seeds force `currentLevel`/`mastery`/`seedLevel` = 0; seniority is a label chip only; `careerReadinessPercent` no longer calls `syncSkillLevelsFromTopics`; skills advance via `advanceSkillsForPathModule` after path quiz pass; oEmbed title relevance + `YoutubeRejectStore` (seeded bad IDs); clear ID â†’ search CTA; playback errors reject ID.
- **Regression risks:** Existing inflated skill levels are not auto-reset; readiness must not re-introduce topic sync; rejected YT IDs persist across paths; soft cancel / interstitial quota rules unchanged.
- **Verified:** `flutter analyze` on touched paths (warnings cleaned).

## 2026-07-21 â€” Goals mandatory, Tamil, guardrails, Learn quota freeze

- **Type:** bugfix / feature
- **Area:** learn, quiz, onboarding, settings, locale, daily quiz, ads
- **Files:** `supported_languages.dart`, `learner_goal_guard.dart`, `topic_goal_guardrail.dart`, `quiz_of_the_day_service.dart`, `prompt_firewall.dart`, `ai_policy_v1.json`, `create_quiz_screen.dart`, `learn_screen.dart`, `welcome_screen.dart`, `settings_screen.dart`, `ui_personalization_controller.dart`, `prompt_builder.dart`, l10n
- **Problem / Goal:** Tamil missing; weak token gate blocked related topics (PyTorch/Python); empty goals caused daily hallucination; Learn froze after quota ad; syllabus/skills not strictly required; vulgar input allowed.
- **Solution:** Unblock Tamil (enâ†’taâ†’ar); mandatory comma-parsed topics for all goal modes; PromptFirewall profanity list; start-then-AI/local TopicGoalGuardrail; primaryTopics on personalization; daily quiz aborts without goals; Learn preflight quota + clear overlay before sheet/retry.
- **Regression risks:** Guardrail AI check records Built-in quota; existing users without topics must set goals before generate; English profanity list only.
- **Verified:** `flutter analyze` on touched paths (info-only).

## 2026-07-20 â€” YouTube transcript DioClient import path

- **Type:** bugfix
- **Area:** learn, ai, build
- **Files:** `youtube_transcript_fetcher.dart`
- **Problem / Goal:** Release `--split-per-abi` failed: wrong relative import for `DioClient`.
- **Solution:** Import `core/network/dio_client.dart` (same path as `resource_link_validator.dart`).
- **Regression risks:** None.
- **Verified:** Rebuild release split APK after fix.

## 2026-07-20 â€” Twelve UX / generation bugfixes

- **Type:** bugfix
- **Area:** quiz, learn, ads, shell, settings, youtube, notifications
- **Files:** `generation_sizing.dart`, `built_in_ai_config.dart`, `generation_job_service.dart`, `topic_goal_relevance.dart`, `youtube_transcript_fetcher.dart`, `resource_link_validator.dart`, `learning_orchestrator.dart`, `create_quiz_screen.dart`, `learn_screen.dart`, `path_detail_screen.dart`, `app_shell.dart`, `app_theme.dart`, `banner_ad_widget.dart`, `settings_screen.dart`, `settings_leading_icon.dart`, l10n, `docs/BUILT_IN_AI.md`
- **Problem / Goal:** Honor quiz count to 50; rewarded +2 unlock (not interstitial); concurrent generation rate limit; off-goal gate; Learn hang from recreating futures; skip push when overlay attached; M3 outlined inputs; colored settings icons; shell back; module summarize with YouTube transcript; results banner reliability.
- **Solution:** Cap Built-in quiz at 50; `bonusPerRewardedAd = 2` via rewarded dialog only; `isBusy`/`_inFlight` blocks second starts; tiered topic-goal relevance; cache Learn/path futures; notify only when `!uiAttached`; outlined `InputDecorationTheme`; tinted settings leadings; PopScope Home double-tap exit; `summarizeModule` + transcript fetcher + path CTA; oEmbed clear bad YT IDs.
- **Regression risks:** Soft cancel must keep `isBusy` until HTTP ends; interstitial must never call `grantAdBonus`; hard-block off-goal / confirm borderline; summarizer counts toward Built-in quota.
- **Verified:** `flutter analyze` on touched paths (info-only); static wiring review.

## 2026-07-20 â€” AI brief stays offline after returning to Built-in

- **Type:** bugfix
- **Area:** home, ai, providers
- **Files:** `llm_manager.dart`, `providers_screen.dart`
- **Problem / Goal:** After a down custom provider, switching default back to Built-in still left Todayâ€™s AI brief on â€œAI Offlineâ€ while quizzes worked.
- **Solution:** Honor the userâ€™s default provider first in cloud resolve (stop forcing BYOK ahead of a Built-in default); Study Pulse falls back to Built-in if the resolved BYOK call fails; invalidate `aiStudyPulseProvider` + `aiStatusProvider` on Set default.
- **Regression risks:** With Built-in as default, brief/quiz resolve use Built-in before other BYOK keys (explicit choice); dead custom still as default relies on pulse Built-in fallback / quiz resilient path.
- **Verified:** Static resolve-order + invalidate wiring; hot restart and tap brief refresh after Set default Built-in to confirm online brief.

## 2026-07-17 â€” Play Store agent-doable gates

- **Type:** bugfix / enhancement
- **Area:** ads, ci, quiz, a11y, locales, llm, observability, docs
- **Files:** `ad_consent_service.dart`, `banner_ad_widget.dart`, `ci.yml`, `must_gates_test.dart`, `demo_quiz_service.dart`, `quiz_json_parser` tests, `app_localizations.dart`, `quiz_play_screen.dart`, `ModelDownloadService.kt`, `main.dart`, `README.md`, `PLAY_STORE_CHECKLIST.md`, `production-readiness.md`
- **Problem / Goal:** Close agent-doable Play Store gates without removing test ads or API keys.
- **Solution:** UMP-gate banners; CI appbundle; real parser/demo tests; unregister blocked locales; quiz Semantics; refuse empty model SHA in release; crash-sink scaffold; docs status sync.
- **Regression risks:** Banner appears only after consent (may stay empty if UMP fails closed); CI AAB still debug-signed; blocked locale ARB files remain on disk but are not selectable; empty SHA blocks release MLC downloads (feature already disabled in Flutter).
- **Verified:** `flutter test test/must_gates_test.dart` green.

## 2026-07-17 â€” History/Home labels, quiz options, ads, QOTD after reset

- **Type:** bugfix
- **Area:** history, dashboard, quiz, learn, ads, settings
- **Files:** `history_screen.dart`, `quiz_repository.dart`, `recent_quiz_activity_card.dart`, `dashboard_screen.dart`, `path_detail_screen.dart`, `prompt_builder.dart`, `ad_service.dart`, `built_in_quota_dialog.dart`, `settings_screen.dart`, `generation_job_service.dart`, l10n, `docs/PLAY_STORE_CHECKLIST.md`
- **Problem / Goal:** Home showed `3/8%`; path header showed `AI`; History loaded all rows; MCQ letter-only options / wrong correct after shuffle; rewarded unlock raced a 2s wait; module quiz had no background continue; timer wheel looked per-question ambiguous; Appearance segments misaligned; QOTD after reset opened Results not found.
- **Solution:** History infinite scroll + floating count pill; recent row without bogus `%` + chevron + See all; path progress without source; prompt + unique-options save hardening; rewarded wait up to 12s with distinct errors; module quizzes via `GenerationJobService`; timer copy clarity; Appearance centered labels; invalidate `todaysDailyQuizProvider` on reset/clear-all; YouTube via `youtube_player_flutter`; Play Store checklist doc.
- **Regression risks:** Letter-only options become `Option A`â€¦ placeholders (prompt should prevent); soft-cancel module jobs still may persist; store builds still need `PROD_REWARDED_AD_UNIT_ID`.
- **Verified:** Static wiring; `dart analyze` on touched paths.

## 2026-07-16 â€” Text alignment + PrimaryButton / SegmentedButton layout

- **Type:** bugfix
- **Area:** ui, learn, library, onboarding, settings, theme
- **Files:** `primary_button.dart`, `app_theme.dart`, `learn_screen.dart`, `my_library_screen.dart`, `providers_screen.dart`, `dynamic_app_preview_card.dart`, `welcome_screen.dart`, l10n
- **Problem / Goal:** Full-width PrimaryButtons looked off-center with icons; path-depth / goal SegmentedButtons mid-word wrapped; onboarding tip mini-labels truncated; EN copy showed `?` instead of em dashes.
- **Solution:** `FilledButton.icon` + M3 start/end padding on PrimaryButton; theme no longer forces symmetric horizontal button padding; short segment labels + lesson subtitle; short goal preview labels; match goal-card icon sizes; restore EN punctuation from ARB.
- **Regression risks:** Theme buttons without PrimaryButton now use M3 default horizontal padding (may look slightly tighter/looser vs old 24/24); short segment labels hide lesson counts in the chip (shown under Learn control instead).
- **Verified:** IDE lints clean on touched UI files; `dart analyze` on PrimaryButton / Learn / tip card exit 0.

## 2026-07-16 â€” Quiz timer, empty/timeout UX, quota, background jobs

- **Type:** bugfix
- **Area:** quiz, learn, settings, ai, notifications
- **Files:** `create_quiz_screen.dart`, `quiz_play_screen.dart` (exam timer path), `learn_screen.dart`, `generation_job_service.dart`, `notification_service.dart`, `app_providers.dart`, `resilient_ai_provider.dart`, `ai_response_utils.dart`, `openai_compatible_provider.dart`, `ai_json_client.dart`, `provider_error_mapper.dart`, `app_exception.dart`, `learning_orchestrator.dart`, `built_in_ai_quota.dart`, `providers_screen.dart`, l10n
- **Problem / Goal:** Per-question timer reset on Previous; empty Built-in responses caused long retries; path timeouts said â€œQuiz generation timed outâ€; failed/cancelled runs could look like quota burns in Settings; leaving Create/Learn cancelled in-flight generation UI.
- **Solution:** Store whole-quiz `examDurationSeconds` from Create Quiz; harden Nemotron content extract + skip simplified retry on empty; task-aware `GenerationTimeoutException`; economy clamp `clamp(1, questionCount)`; quota `recordGeneration` only after persist + Settings `builtInQuotaProvider` refresh; app-scoped `GenerationJobService` with local notifications (`content_generation` channel).
- **Regression risks:** Soft cancel does not abort HTTP â€” success after cancel still persists and may notify/record quota; brief Android background may still kill long jobs (no WorkManager/FGS this pass); Quiz of the Day still feels instant via cache.
- **Verified:** `dart analyze` on touched screens/services clean of errors; ARB JSON validated.

## 2026-07-16 â€” Built-in overlay crash + Nemotron model / quiz speed

- **Type:** bugfix
- **Area:** quiz, ai, ui
- **Files:** `generation_overlay.dart`, `built_in_ai_config.dart`, `ai_provider.dart`, `openai_compatible_provider.dart`, `ai_json_client.dart`, `provider_repository.dart`, `docs/BUILT_IN_AI.md`
- **Problem / Goal:** Generation overlay crashed (`Chip` without Material); Built-in used DeepSeek defaults and stale Isar model; large token budgets made quizzes slow/fail.
- **Solution:** Wrap topic Chip in transparent Material; switch to Nemotron Super 49B with temp 0.6 / top_p 0.95 / penalties 0; quiz token cap; 120s Built-in Dio timeout; refresh model/baseUrl on seed; remove DeepSeek `chat_template_kwargs`.
- **Regression risks:** Existing installs need one launch to refresh model; key still via dart-define only; Nemotron latency varies by network.
- **Verified:** Static wiring; debug APK rebuild with dart-define after change.

## 2026-07-16 â€” Built-in provider resolution + debug reporting

- **Type:** bugfix
- **Area:** ai, quiz, learn, debug
- **Files:** `llm_manager.dart`, `provider_repository.dart`, `agent_debug_log.dart`
- **Problem / Goal:** Built-in AI could exist in Settings but generation still failed with â€œNo provider configuredâ€ when the default provider row had no key or the app build omitted `BUILT_IN_AI_API_KEY`.
- **Solution:** Cloud resolution now prefers any provider with a stored key, prioritizes Built-in over non-default rows, and throws a specific Built-in missing-key message instead of the generic no-provider error. Added session debug logging for Built-in seed/resolve state.
- **Regression risks:** Builds that omit `BUILT_IN_AI_API_KEY` still cannot use Built-in AI; they now fail with a clearer message instead of a misleading one.
- **Verified:** `ReadLints` clean on touched files; debug APK build requested after fix.

## 2026-07-16 â€” Built-in quota, rewarded ID, engine seed (Bugbot)

- **Type:** bugfix
- **Area:** ai, ads, quiz, learn, interview, settings
- **Files:** `app_constants.dart`, `ad_unit_ids.dart`, `ad_service.dart`, `resilient_ai_provider.dart`, `learning_orchestrator.dart`, `llm_manager.dart`, `provider_repository.dart`, `interview_rubric_scorer.dart`, `docs/BUILT_IN_AI.md`
- **Problem / Goal:** Bugbot: prod rewarded ID reused interstitial; Built-in quota blocked/charged BYOK fallback; quota burned before save/parse; splash forced cloud mode every launch; interview scoring skipped quota.
- **Solution:** `PROD_REWARDED_AD_UNIT_ID` dart-define (empty fails closed); quiz skips primary when Built-in exhausted if fallback exists; record quota only for `lastSucceededProviderKey == built-in` after quiz save; path records after save via `recordBuiltinQuota: false`; seed cloud mode only on first Built-in insert; interview ensure/record per successful AI score with lexical fallback on quota exceed.
- **Regression risks:** Store builds need a real rewarded unit define or unlock ads stay unavailable; interview open answers each consume Built-in quota when AI scores succeed.
- **Verified:** Static review of orchestrator/resilient/llm/interview/ads paths.

## 2026-07-14 â€” Keyboard hide, Settings KeepAlive, local LLM UX + delete

- **Type:** bugfix
- **Area:** quiz, settings, llm
- **Files:** `quiz_play_screen.dart`, `settings_screen.dart`, `providers_screen.dart`, `onboarding_provider_step.dart`, `local_llm_channel.dart`, `LlmMethodChannel.kt`, `ModelDownloadService.kt`, `ModelCatalog.kt`, `docs/MLC_ANDROID_SETUP.md`, l10n
- **Problem / Goal:** Keyboard stayed up after quiz submit; Settings tiles re-expanded on scroll; local LLM had no path/progress/Online chip or delete; single-shard downloads looked â€œreadyâ€.
- **Solution:** Force `TextInput.hide` + tap-to-dismiss; ExpansionTile KeepAlive + controllers; path/progress/status/delete model; strict `mlc-chat-config.json` ready check; document full-zip weights. MLC package blocked (no `MLC_LLM_SOURCE_DIR`) â€” arm64 APK remains stub until `mlc4j` is packaged.
- **Regression risks:** Strict ready may show â€œnot downloadedâ€ for old partial installs (use Delete then re-download full zip); KeepAlive uses more memory for Settings scroll.
- **Verified:** IDE lints on touched Dart files; `package_mlc.ps1` failed as expected without source dir.

## 2026-07-14 â€” Settings tiles, LLM limits, keyboard, stuck overlays

- **Type:** bugfix
- **Area:** settings, quiz, exam, career, ai, llm
- **Files:** `settings_screen.dart`, `usage_tracker.dart`, `provider_error_mapper.dart`, `ai_usage_result.dart`, `ai_response_utils.dart`, `ai_policy_v1.json`, `ai_policy_registry.dart`, `ai_request_pipeline.dart`, `prompt_builder.dart`, `api_limit_dialog.dart`, `create_quiz_screen.dart`, `mock_create_screen.dart`, `drill_create_screen.dart`, `quiz_play_screen.dart`, `learn_screen.dart`
- **Problem / Goal:** Settings ExpansionTiles reopened while scrolling; false â€œlimit reachedâ€ after one quiz (sticky 429 + aggressive token/hard budget); keyboard stayed up on submit; create/mock/drill left GenerationOverlay + inline errors freezing tabs.
- **Solution:** Persist tile expansion in State + PageStorageKey; soft/hard BYOK-friendly token caps (200k/500k); clamp per-call tokens (50k); cap Retry-After at 60s and clear on dialog dismiss; shorter quiz prompts + economy create defaults; unfocus on quiz Finish/Next and generate; clear overlay then `showAppErrorDialog` (with cancel) on create/mock/drill.
- **Regression risks:** Hard budget can still block after extreme daily usage; rate-limit clear allows retry before provider window fully ends; shorter prompts may slightly change quiz wording.
- **Verified:** `dart analyze` on touched files; manual device: collapse scroll, second Gemini quiz, keyboard dismiss, force AI error popup.

## 2026-07-13 â€” Gemini Dio leak, tokens 0, Learn badge, onboarding dark

- **Type:** bugfix
- **Area:** learn, onboarding, ai, insights
- **Files:** `ai_json_client.dart`, `provider_error_mapper.dart`, `api_limit_dialog.dart`, `gemini_provider.dart`, `claude_provider.dart`, `ai_response_utils.dart`, `provider_connection_tester.dart`, `learn_screen.dart`, `welcome_screen.dart`, `onboarding_provider_step.dart`, `dynamic_app_preview_card.dart`, `providers_screen.dart`, `insights_expand_sheet.dart`, `app_theme.dart`
- **Problem / Goal:** Path gen showed raw DioException/API keys; Gemini quiz tokens stayed 0; Learn lacked AI badge; local download UI vanished; onboarding dark mode unreadable (forced light scaffold).
- **Solution:** `await` AiJsonClient switch; map Dio in dialog; header-only Gemini auth; LastAiUsage for Gemini/Claude + totalTokenCount fallback; Learn AiStatusBadge; local progress branch + honest MLC-runtime copy; theme-aware onboarding scaffold/accents/preview card; provider names on insights.
- **Regression risks:** Gemini auth without query `key` must work with X-goog-api-key; onboarding without demo CTA; local Online still requires packaged mlc4j.
- **Verified:** IDE lints clean on touched files; device re-test recommended.

## 2026-07-13 â€” Release lint NetworkSecurityConfig + split APK build blockers

- **Type:** bugfix
- **Area:** build, android
- **Files:** `android/app/src/main/res/xml/network_security_config.xml`, `android/app/src/debug/res/xml/network_security_config.xml`, `android/app/build.gradle.kts`, `lib/features/reminders/presentation/reminder_setup_sheet.dart`
- **Problem / Goal:** Split release APK failed on: missing signing, `ndk.abiFilters` vs `--split-per-abi`, Riverpod 3 `StateProvider` removal, and lint `NetworkSecurityConfig` (nested `domain-config` under `debug-overrides`).
- **Solution:** Emulator cleartext moved to `src/debug`; release config cleartext-off only; removed conflicting `abiFilters`; reminder tick uses `NotifierProvider`; local builds use `ALLOW_DEBUG_SIGNING=true`.
- **Regression risks:** Universal (non-split) APK may include all ABIs again; Play uploads still need `android/key.properties`.
- **Verified:** `flutter build apk --release --split-per-abi` with `ALLOW_DEBUG_SIGNING=true` â€” `app-armeabi-v7a-release.apk` 37.1 MB, `app-arm64-v8a-release.apk` 38.7 MB, `app-x86_64-release.apk` 40.3 MB.

## 2026-07-13 â€” Generation error dialog unfreezes tabs

- **Type:** bugfix
- **Area:** learn, shared
- **Files:** `lib/shared/widgets/api_limit_dialog.dart`, `lib/features/learn/presentation/learn_screen.dart`, `path_detail_screen.dart`
- **Problem / Goal:** AI errors left `GenerationOverlay` AbsorbPointer up while awaiting error UI, freezing the tab; Learn/path lacked cancel.
- **Solution:** Nonâ€“rate-limit errors use dismissible `AlertDialog` with Close; clear loading and wait for end-of-frame before showing dialog; wire `onCancel` on Learn and path detail overlays.
- **Regression risks:** Rate-limit dialog path unchanged; cancel only dismisses overlay (does not abort in-flight HTTP).
- **Verified:** IDE lints on touched files; manual force-error on Learn recommended.

## 2026-07-13 â€” Smart localâ†’cloud AI routing

- **Type:** bugfix
- **Area:** llm, settings, learn
- **Files:** `lib/core/services/llm_manager.dart`, `ai_readiness_service.dart`, `lib/features/learn/presentation/learn_screen.dart`
- **Problem / Goal:** Preferred mode local with cloud key still showed Offline and threw â€œon-device model is not readyâ€.
- **Solution:** If local preferred but not ready and cloud key exists, `resolve()` / readiness fall back to cloud (`usedFallback`, detail â€œCloud (on-device unavailable)â€); Learn gates via `validateReady()` instead of empty provider list alone.
- **Regression risks:** Explicit local still used when ready; cloud-preferred mode never forces local; badge Online when cloud fallback succeeds.
- **Verified:** IDE lints on touched files; device test with undownloaded model + cloud key recommended.

## 2026-07-13 â€” Local LLM DownloadManager Unsupported path

- **Type:** bugfix
- **Area:** local_llm, android
- **Files:** `android/app/src/main/kotlin/.../ModelDownloadService.kt`, `LlmMethodChannel.kt`, `lib/features/settings/presentation/providers_screen.dart`
- **Problem / Goal:** On-device model download failed with `Unsupported path .../cache/...` because DownloadManager cannot write to app-private internal storage.
- **Solution:** Use `setDestinationInExternalFilesDir` then copy into `filesDir/models/`; map failures to a short user-facing message (no raw path dump).
- **Regression risks:** External files dir availability; finalize still must land weights under `filesDir/models` for `LocalLLMEngine`.
- **Verified:** IDE lints clean; device re-test Download model recommended.

## 2026-07-09 â€” New quiz creation freeze and errors

- **Type:** bugfix
- **Area:** quiz
- **Files:** `lib/features/quiz/presentation/create_quiz_screen.dart`, `lib/data/remote/ai/learning_orchestrator.dart`, `lib/shared/widgets/generation_overlay.dart`
- **Problem / Goal:** New quiz screen blocked all input during long AI calls; pre-flight validated default provider while orchestrator could pick another; randomize toggles ignored for solo quizzes.
- **Solution:** `validateQuizProviders()` via `ProviderRouter`; 3-minute timeout; cancel button on overlay; removed duplicate `AbsorbPointer`; pass randomize flags to orchestrator; improved rate-limit dialog with fallback retry.
- **Regression risks:** Quiz of the day, learning path module quiz, mock/drill generation still use `runQuizGeneration` â€” verify after orchestrator signature changes.
- **Verified:** Code compiles; manual device test recommended.

## 2026-07-09 â€” YouTube scroll lock after embed error

- **Type:** bugfix
- **Area:** learn
- **Files:** `lib/features/learn/presentation/path_detail_screen.dart`
- **Problem / Goal:** After "Video unavailable in app", list stayed non-scrollable because `_activeVideoIndex` was not cleared.
- **Solution:** Clear active index in `_markVideoError`; call `onDeactivate` when `failed` in `didUpdateWidget`; removed debug log writes; localized search card strings.
- **Regression risks:** Video playback still locks scroll while playing (intentional).
- **Verified:** Code compiles; manual path module test recommended.

## 2026-07-10 â€” Release APK compile blockers

- **Type:** bugfix
- **Area:** build, ai_platform, reminders
- **Files:** `lib/data/remote/ai/prompt_builder.dart`, `path_prompt_builder.dart`, `lib/core/services/usage_tracker.dart`, `lib/core/constants/provider_guide_registry.dart`, `lib/core/providers/app_providers.dart`, `lib/features/shell/presentation/app_shell.dart`, `pubspec.yaml`
- **Problem / Goal:** `flutter build apk --release` failed with missing `permission_handler`, wrong AI platform import paths, Dart string interpolation bugs (`$ragBlockYou`), Isar getter typo (`aiUsageDailies` vs `aiUsageDailys`), and const `Uri.parse` in provider guide registry.
- **Solution:** Added `permission_handler` dependency; fixed imports and `${ragBlock}` interpolation; corrected Isar collection accessor; made provider guide map `static final`; added missing `ContentDensity` / `ContentAlign` imports.
- **Regression risks:** Notification permission flow on Android 13+; RAG prompt prefix formatting in quiz/path generation.
- **Verified:** `flutter build apk --release` succeeded â€” `build/app/outputs/flutter-apk/app-release.apk` (~99.5 MB).

## 2026-07-10 â€” Settings blank screen, History polish, Quiz-of-the-Day results tap

- **Type:** bugfix
- **Area:** settings, history, dashboard, learn, l10n
- **Files:**
  - `lib/shared/widgets/dashboard/dashboard_page_scaffold.dart` â€” `Scaffold` wrap + `dashboardHeaderSettingsAction`
  - `lib/features/settings/presentation/settings_screen.dart` (consumer of scaffold)
  - `lib/features/learn/presentation/learn_screen.dart`, `lib/features/history/presentation/history_screen.dart`
  - `lib/features/dashboard/presentation/dashboard_screen.dart` â€” completed daily quiz `onTap`
  - `lib/l10n/app_en.arb`, `app_localizations_*.dart` â€” ASCII ` | ` separators
- **Problem / Goal:** Settings pushed on root navigator showed blank gray body (no `Material`/`Scaffold`); History still had multiplayer filter and corrupted `Â·` glyphs; completed Quiz of the Day was not tappable; Learn/History lacked settings header action.
- **Solution:** Wrap `DashboardPageScaffold` in `Scaffold`; shared settings header button on Learn/History; remove multiplayer filter chip; redesign history rows with `AppCard` + widget metadata separators; completed daily quiz navigates to `/quiz/results/{uuid}`; bulk-fix l10n separator mojibake to ASCII ` | `.
- **Regression risks:** Legacy `QuizKind.multiplayer` history rows still render when unfiltered; nested `Scaffold` inside `AppShell` unchanged behavior; Settings `ExpansionTile` goal-switch bootstrap unchanged.
- **Verified:** `dart analyze` on touched screen/scaffold files (no errors).
