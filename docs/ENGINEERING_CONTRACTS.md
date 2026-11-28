# Engineering contracts (Rivox)

Agents and reviewers treat these as **non-regression** requirements unless a log entry explicitly changes them.

## 1. Ad UX contract

**Rule:** Never reserve fixed banner height without a loaded creative. Grey placeholders hurt trust more than no ad.

**Enforcement:** `AdUxContract` in `lib/core/constants/ad_ux_contract.dart`; `BannerAdWidget` collapses to `SizedBox.shrink()` when not loaded (small spinner only while `_loading`). Quiz shell: `QuizBottomBannerAd` — no solid `Material` slab under the ad.

**Tests:** `test/ad_ux_contract_test.dart`, `test/quiz_bottom_banner_ad_test.dart`.

## 2. Notification channel isolation

**Rule:** One product surface per Android channel (quick question vs streak saver vs quiz of the day). Bump channel id when importance or behavior changes.

**Enforcement:** `NotificationChannels` in `lib/core/constants/notification_channels.dart`; streak saver must not reuse quick-question channel.

**Tests:** `test/engineering_contracts_test.dart`.

## 3. Library-first generation

**Rule:** When resume/JD (or other enabled library sources) exist, pass explicit excerpts and use grounded RAG (higher chunk/token budget for resume/JD).

**Enforcement:** `KnowledgeRepository.interviewGroundingExcerpt`, `RagContextBuilder` resume/JD limits; voice hub + career drill create pass `groundingText` + `generationMode: grounded`.

## 4. Parallel context gathering

**Rule:** RAG, open knowledge, and DB source lookups should overlap where dependencies allow.

**Enforcement:** `LearningOrchestrator.runQuizGeneration` — `Future.wait` on RAG + open knowledge; path generation — parallel topic resolution, source UUID/types, and open knowledge; path RAG + open knowledge awaited together.

## 5. Voice interview turn-taking

**Rule:** TTS finishes (or user stops it) before STT opens — avoids clipped questions and bad transcripts.

**Enforcement:** `QuizPlayScreen` `_ttsSpeaking` + `InterviewVoiceInputBar.recordingBlocked`; TTS stopped on `onRecordingStart`.

**Tests:** Widget/unit coverage via `VoiceInterviewSpeechCoaching.waitForQuestion` copy; manual voice path on device.

## 6. Learner knowledge graph for generation

**Rule:** When the learner has goals, quiz generation, path generation, and daily pack topic selection must use `LearnerKnowledgeGraphService` for ranked topic focus and the compact `promptBlock` (alongside existing `LearningContext` / RAG / open knowledge).

**Enforcement:** `LearnerKnowledgeGraphService` in `lib/core/knowledge_graph/`; `learningOrchestratorProvider` injects it; `DailyContentService` uses `pickTopicForDailyPack()`; cache invalidated via `invalidateHomeProviders` and library ingest.

**Tests:** `test/learner_knowledge_graph_test.dart`.
