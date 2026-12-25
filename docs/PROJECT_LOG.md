# Learn Anything â€” Project Log

Master index for all changes. **Agents must read this file and the relevant section log before making code changes.**

## Section logs

| Log | Purpose |
|-----|---------|
| [FEATURES_LOG.md](logs/FEATURES_LOG.md) | Shipped capabilities and major feature deliveries |
| [ENHANCEMENTS_LOG.md](logs/ENHANCEMENTS_LOG.md) | UX and quality improvements |
| [BUGFIX_LOG.md](logs/BUGFIX_LOG.md) | Bug fixes and regression notes |
| [BACKLOG.md](BACKLOG.md) | Open / Coming soon / partial work (not shipped) |
| [ENGINEERING_CONTRACTS.md](ENGINEERING_CONTRACTS.md) | Non-regression product/engineering contracts |
| [RETRO_2026-08-23.md](logs/RETRO_2026-08-23.md) | 27-bug + hosting + ads workstream retro |

## Chronological index

| Date | Type | Title | Log |
|------|------|-------|-----|
| 2026-12-25 | release | Rivox 1.5.1 (build 38) release bump, AAB, and Material 3 UI-level update | [RELEASE_NOTES_1.5.1](RELEASE_NOTES_1.5.1.md) |
| 2026-12-25 | enhancement | Material 3 UI-level update across Voice Interview, History, Settings, ShareCard, Splash, You, and shared widgets | [ENHANCEMENTS_LOG](logs/ENHANCEMENTS_LOG.md) |
| 2026-12-16 | release | Rivox 1.5.0 (build 37) AAB + release notes (Scan-to-Quiz Lens, Concept Mastery Map, B58 share cards, in-app review) | [RELEASE_NOTES_1.5.0](RELEASE_NOTES_1.5.0.md) |
| 2026-12-16 | feature | Instant Scan-to-Quiz Lens fast-path (B34) and Visual Concept Mastery Map (B62 UI) | [FEATURES_LOG](logs/FEATURES_LOG.md) |
| 2026-12-16 | enhancement | Organic growth loop: polite in-app review prompts, B58 completion share card Play Store URL, and hosting CTA audit | [ENHANCEMENTS_LOG](logs/ENHANCEMENTS_LOG.md) |
| 2026-12-15 | release | Rivox 1.4.0 (build 36) AAB + release notes (clean M3 UI, B92 cloud sync, updated NVIDIA models) | [RELEASE_NOTES_1.4.0](RELEASE_NOTES_1.4.0.md) |
| 2026-12-15 | bugfix | Replace retired NVIDIA vision/OCR/embedding models, restore distinct LLM fallback, bump to 1.4.0+36 | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-12-15 | enhancement | Clean Material 3 Home and shared UI polish (removed gradients, orbs, watermarks, shadows) | [ENHANCEMENTS_LOG](logs/ENHANCEMENTS_LOG.md) |
| 2026-12-08 | feature | B92 lightweight account and goal cloud sync (`users/{uid}`), restore prompt, Settings card, and account deletion | [FEATURES_LOG](logs/FEATURES_LOG.md) |
| 2026-12-08 | release | Rivox 1.3.0 (build 34) AAB + release notes (Track A, UX/M3, l10n, dormant proxy/IAP hooks) | [RELEASE_NOTES_1.3.0](RELEASE_NOTES_1.3.0.md) |
| 2026-12-07 | bugfix | Track A reliability, safety, and colour-blindness fixes (B65-B68, B72, B76, B83, B87, B-palette) | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-12-07 | enhancement | Rivox 1.3.0 UX, M3 adaptive shell, l10n translations, and proxy/entitlement hooks | [ENHANCEMENTS_LOG](logs/ENHANCEMENTS_LOG.md) |
| 2026-12-01 | enhancement | Tag all hosting pages with GA4 measurement ID G-RXFWN9SD39 | [ENHANCEMENTS_LOG](logs/ENHANCEMENTS_LOG.md) |
| 2026-11-08 | enhancement | Design system (tokens, status colours, 9 components, lint ratchet), inspired by shadcn/ui | [DESIGN_SYSTEM](DESIGN_SYSTEM.md) · [ADR 0007](adr/0007-design-system-from-shadcn-principles.md) |
| 2026-11-08 | refactor | M3 redesign Phase 0: removed 4 permanent home/shell flags and their dead branches (ADR 0006); UI invariant harness; visual baseline; deep-link bug F27 found | [rivox_m3_implementation_plan](designs/rivox_m3_implementation_plan.md) · [BACKLOG B81, B91](BACKLOG.md) |
| 2026-10-31 | release | Rivox 1.1.2 (build 25) AAB + release notes | [RELEASE_NOTES_1.1.2_build25](RELEASE_NOTES_1.1.2_build25.md) |
| 2026-10-31 | bugfix | Remove onboarding demo quiz; blank tabs after reset + goal switch | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-10-31 | enhancement | Learn hub search, blog theme, typing and flashcard games | [ENHANCEMENTS_LOG](logs/ENHANCEMENTS_LOG.md) |
| 2026-10-31 | enhancement | Futuristic hosting, /learn SEO hub, four mini games | [ENHANCEMENTS_LOG](logs/ENHANCEMENTS_LOG.md) |
| 2026-10-31 | bugfix | Voice interview hub routing; goal practice on Today | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-10-31 | bugfix | Skip repeat onboarding demo quiz; Quick Quiz all goals | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-10-31 | bugfix | Blank shell tabs after career goal switch | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-10-31 | bugfix | Ask Home prompts; QOTD notification + Today card | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-10-31 | bugfix | Results scroll ad, progress insights ad, History back, Quick Quiz | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-10-31 | enhancement | REA agentic UX: minimal Today, Ask-first, settings hubs, Path tab | [ENHANCEMENTS_LOG](logs/ENHANCEMENTS_LOG.md) · [PREMIUM_AGENTIC_UPGRADE](PREMIUM_AGENTIC_UPGRADE.md) |
| 2026-10-31 | enhancement | Gamification tone pass (REA, human copy, daily goal on Home) | [ENHANCEMENTS_LOG](logs/ENHANCEMENTS_LOG.md) |
| 2026-10-31 | enhancement | Gamification: unlock celebrations, weekly XP chart, results XP | [ENHANCEMENTS_LOG](logs/ENHANCEMENTS_LOG.md) |
| 2026-10-31 | feature | Learner Knowledge Graph (local v1) | [FEATURES_LOG](logs/FEATURES_LOG.md) · [ENGINEERING_CONTRACTS](ENGINEERING_CONTRACTS.md) |
| 2026-10-31 | enhancement | Play R8 optimization: mapping upload, full mode, build 24 | [ENHANCEMENTS_LOG](logs/ENHANCEMENTS_LOG.md) · [R8_PLAY_OPTIMIZATION](R8_PLAY_OPTIMIZATION.md) |
| 2026-10-31 | enhancement | Five engineering contracts (ads, notifications, library AI, voice) | [ENHANCEMENTS_LOG](logs/ENHANCEMENTS_LOG.md) · [ENGINEERING_CONTRACTS](ENGINEERING_CONTRACTS.md) |
| 2026-10-31 | bugfix | Quiz ad grey bar, quick notification, library grounding | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-10-31 | bugfix | Daily pack: no empty wiki articles, rotating unique YouTube picks | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-10-31 | enhancement | Today shell: no FAB/settings dupes, cloud AI badge, UI tokens | [ENHANCEMENTS_LOG](logs/ENHANCEMENTS_LOG.md) |
| 2026-10-25 | release | Rivox 1.1.2 (build 23): agentic shell AAB + ASO release notes | [RELEASE_NOTES_1.1.2](RELEASE_NOTES_1.1.2.md) · [REA gate](REA_RELEASE_GATE_2026-10-25.md) |
| 2026-10-25 | enhancement | Bottom banner ads on daily/standard quiz play and results | [ENHANCEMENTS_LOG](logs/ENHANCEMENTS_LOG.md) |
| 2026-10-25 | enhancement | Premium agentic shell + Home session director (NVIDIA keys unchanged) | [ENHANCEMENTS_LOG](logs/ENHANCEMENTS_LOG.md) · [PREMIUM_AGENTIC_UPGRADE](PREMIUM_AGENTIC_UPGRADE.md) |
| 2026-10-16 | release | Rivox 1.1.1 (build 22): quiz, video, voice, and notification fixes | [RELEASE_NOTES_1.1.0](RELEASE_NOTES_1.1.0.md) |
| 2026-10-16 | bugfix | Notification back closed the app | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-10-16 | bugfix | Streak reminder after quizzes already done, and it opened chat | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-10-16 | enhancement | Quiz answers in color, and rounded navigation icons | [ENHANCEMENTS_LOG](logs/ENHANCEMENTS_LOG.md) |
| 2026-10-16 | bugfix | YouTube error 153, and a voice interview that never spoke | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-10-16 | feature | Several quiz types, past learning by goal, and one ad reminder | [FEATURES_LOG](logs/FEATURES_LOG.md) |
| 2026-10-16 | bugfix | Fill-in gaps, a generic Practice card, a spent ad, and a video inside the list | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-10-13 | release | Rivox 1.1.0 (build 21): version code 20 was already used | [RELEASE_NOTES_1.1.0](RELEASE_NOTES_1.1.0.md) |
| 2026-10-13 | enhancement | Site copy matches the spoken interview and the flashcard schedule | [ENHANCEMENTS_LOG](logs/ENHANCEMENTS_LOG.md) |
| 2026-10-13 | enhancement | Flashcard schedule line and notification wording that sticks | [ENHANCEMENTS_LOG](logs/ENHANCEMENTS_LOG.md) |
| 2026-10-13 | feature | Spoken practice call, a locked written test, and a quieter chat bar | [FEATURES_LOG](logs/FEATURES_LOG.md) |
| 2026-10-13 | bugfix | Quiz JSON, silent transcription, a 3% readiness score, and a quiet quiz generation | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-10-13 | feature | Chat is the front door, with a live spoken turn | [FEATURES_LOG](logs/FEATURES_LOG.md) |
| 2026-10-13 | bugfix | Unrelated starter paths, a video that would not play, and a hidden voice interview | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-10-12 | release | Rivox 1.1.0 (build 20): tutor follow-through AAB | [RELEASE_NOTES_1.1.0](RELEASE_NOTES_1.1.0.md) |
| 2026-10-12 | bugfix | Chat camera and file buttons were hidden | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-10-12 | bugfix | IELTS looked like a fourth goal, and quiz feedback was only an icon | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-10-12 | bugfix | Semantic cache survived source delete and Reset app | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-10-12 | bugfix | Module notes and videos used the title alone | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-10-12 | feature | Chat can edit the career skill matrix | [FEATURES_LOG](logs/FEATURES_LOG.md) |
| 2026-10-12 | feature | Chat can edit the exam syllabus | [FEATURES_LOG](logs/FEATURES_LOG.md) |
| 2026-10-12 | feature | Weekly XP against your own last four weeks | [FEATURES_LOG](logs/FEATURES_LOG.md) |
| 2026-10-12 | bugfix | Path undo after restart, and a monthly streak repair | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-10-12 | feature | Path completion card and four starter paths | [FEATURES_LOG](logs/FEATURES_LOG.md) |
| 2026-10-12 | review | Competitor analysis and the rest-of-day plan | [COMPETITOR_ANALYSIS_2026-10-12](reviews/COMPETITOR_ANALYSIS_2026-10-12.md) |
| 2026-10-12 | bugfix | Chat could not fix a quiz | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-10-12 | feature | Report a problem, in-app path video, quiz from that video | [FEATURES_LOG](logs/FEATURES_LOG.md) |
| 2026-10-12 | bugfix | Could not summarize this module | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-10-12 | bugfix | Reading box missing, fill-in gap sat on the last line | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-10-12 | bugfix | IELTS plus Advanced English quizzed the automobile | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-10-02 | feature | Agentic pivot Must-haves M1–M5 (next session, action bus, preflight) | [FEATURES_LOG](logs/FEATURES_LOG.md) |
| 2026-10-02 | release | Rivox 1.1.0 (build 16): chat files and Google sign-in AAB — see [RELEASE_NOTES_1.1.0.md](RELEASE_NOTES_1.1.0.md) | (n/a) |
| 2026-10-02 | enhancement | Cleaner chat composer and sign-in error | [ENHANCEMENTS_LOG](logs/ENHANCEMENTS_LOG.md) |
| 2026-10-02 | enhancement | Chat attach, scan, edit, stop, and resend | [ENHANCEMENTS_LOG](logs/ENHANCEMENTS_LOG.md) |
| 2026-10-02 | bugfix | Google account picker closed without signing in | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-09-27 | release | Rivox 1.1.0 (build 15): competitive-exam practice AAB — see [RELEASE_NOTES_1.1.0.md](RELEASE_NOTES_1.1.0.md) | (n/a) |
| 2026-09-27 | bugfix | Answer check covers every closed question type | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-09-27 | bugfix | Stimulus answer key contradicted the chart or transcript | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-09-27 | feature | IELTS, NEET, JEE Main, and UPSC practice posts (B25) | [FEATURES_LOG](logs/FEATURES_LOG.md) |
| 2026-09-27 | bugfix | Live probe quiz scored 0 on an opaque Built-in AI error | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-09-27 | bugfix | Quiz card gap, mixed question formats, remembered Google sign-in | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-09-27 | feature | Show passage, chart, table, or transcript on questions that need them (B46) | [FEATURES_LOG](logs/FEATURES_LOG.md) |
| 2026-09-26 | bugfix | Prompts classified a topic only when the name was on a list | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-09-26 | bugfix | Exams, certifications, and coding quizzes asked about the subject | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-09-26 | bugfix | IELTS quizzes and daily articles were about the exam, not the paper | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-09-26 | bugfix | What's new sheet on every launch | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-09-19 | release | Rivox 1.1.0 (build 14): backlog batch (B28/B34/B36/B18/B20/B37/B2/B19/B35/B39) — see [RELEASE_NOTES_1.1.0.md](RELEASE_NOTES_1.1.0.md) | (n/a) |
| 2026-09-19 | feature | Android home-screen streak widget (B19) | [FEATURES_LOG](logs/FEATURES_LOG.md) |
| 2026-09-19 | feature | B35 Daily Pack video chapters; B39 learning path map view | [ENHANCEMENTS_LOG](logs/ENHANCEMENTS_LOG.md) |
| 2026-09-19 | feature | B2 voice interview: TTS question readout | [ENHANCEMENTS_LOG](logs/ENHANCEMENTS_LOG.md) |
| 2026-09-19 | feature | B37 voice interview: WPM/filler feedback + persona-aware scoring tone | [ENHANCEMENTS_LOG](logs/ENHANCEMENTS_LOG.md) |
| 2026-09-19 | feature | Camera-to-Quiz: on-device OCR ingestion into Library (B34) | [FEATURES_LOG](logs/FEATURES_LOG.md) |
| 2026-09-19 | bugfix | 2048 board squeezed by vendor .game-intro float | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-09-19 | feature | B36 `.rivox` encrypted local sharing; B18 satisfied by it | [ENHANCEMENTS_LOG](logs/ENHANCEMENTS_LOG.md) |
| 2026-09-19 | feature | B28 shareable result/path images; B20 manual "shorter sessions" pacing preference | [ENHANCEMENTS_LOG](logs/ENHANCEMENTS_LOG.md) |
| 2026-09-19 | feature | B25 second batch: 4 study posts, human copy, playable games + ad placement | [FEATURES_LOG](logs/FEATURES_LOG.md) |
| 2026-09-19 | enhancement | Swapped hand-drawn Google G for Google's official icon asset (from user-supplied branding kit) | [ENHANCEMENTS_LOG](logs/ENHANCEMENTS_LOG.md) |
| 2026-09-14 | release | Rivox 1.1.0 (build 13): onboarding sign-in polish — see [RELEASE_NOTES_1.1.0.md](RELEASE_NOTES_1.1.0.md) | (n/a) |
| 2026-09-14 | enhancement | Google logo, show-password, reset email, username on signup | [ENHANCEMENTS_LOG](logs/ENHANCEMENTS_LOG.md) |
| 2026-09-14 | feature | Login step added to onboarding (email + Google, skippable); minimal auth linkage stored locally | [ENHANCEMENTS_LOG](logs/ENHANCEMENTS_LOG.md) |
| 2026-09-14 | enhancement | One-time chat intro on Home; chat personality/name/app-guidance upgrade; Google Sign-In diagnosis; YouTube player research | [ENHANCEMENTS_LOG](logs/ENHANCEMENTS_LOG.md) |
| 2026-09-14 | bugfix+feature | Chat FAB over nested dialogs, video link fix, real article links, navigate-to-tab, saved articles moved into Library | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-09-14 | bugfix+feature | 5 chat issues: library sources, speed/thinking indicator, video suggestions, generation-fails-when-minimized, quiz hallucination | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-09-09 | enhancement | Website copy cleanup (no emoji, no em-dash), new ad slots on hub pages, mobile-friendliness review | [ENHANCEMENTS_LOG](logs/ENHANCEMENTS_LOG.md) |
| 2026-09-09 | release | Rivox 1.1.0 (build 9, supersedes 7/8: chat FAB over modals fix), see [RELEASE_NOTES_1.1.0.md](RELEASE_NOTES_1.1.0.md) | (n/a) |
| 2026-09-09 | bugfix | Global chat FAB appeared over modal bottom sheets (reminder setup, and any other) | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-09-08 | release | Rivox 1.1.0 (build 8, supersedes 7 — Play Console obfuscation fix) — see [RELEASE_NOTES_1.1.0.md](RELEASE_NOTES_1.1.0.md) | — |
| 2026-09-08 | feature | Learner Memory: daily-refreshed goals/library/quiz-pattern snapshot for chat | [FEATURES_LOG](logs/FEATURES_LOG.md) |
| 2026-09-08 | bugfix | "Quiz ready" banner tap fixed (real nav bug); redirect to unopened results; clearer wording | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-09-08 | bugfix+feature | Chart y-axis overlap fixed; AI brief refresh 2x faster; flashcard "why" explanation added | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-09-08 | perf | Quiz/exam timer rebuilt the whole question screen every second | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-09-08 | bugfix | Chat-generated quiz never surfaced; unusual chart date gaps; ad-unlock cap removed | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-09-08 | bugfix | App stuck on launch (native splash never dismissed) — analytics observer threw before runApp() | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-09-08 | bugfix | 5 agentic-chat issues: stale ready-banner, unified indicator, ad-unlock race, FAB visibility, draggable FAB | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-09-07 | feature | Website blog (B25 first batch, 3 posts) + second mini game (2048, MIT) | [FEATURES_LOG](logs/FEATURES_LOG.md) |
| 2026-09-07 | enhancement | SEO follow-up pass: meta description length, OG/Twitter tags, schema image, content-keyword gaps | [ENHANCEMENTS_LOG](logs/ENHANCEMENTS_LOG.md) |
| 2026-09-07 | feature | Real Firebase Analytics (GA4) integration, gated behind existing "Help improve" opt-in | [FEATURES_LOG](logs/FEATURES_LOG.md) |
| 2026-09-07 | enhancement | Native ad on "Quiz of the Day" See all sheet | [ENHANCEMENTS_LOG](logs/ENHANCEMENTS_LOG.md) |
| 2026-09-07 | bugfix | Flashcard review buttons wrapped awkwardly; simplified review flow | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-09-07 | bugfix | Global chat entry FAB stayed visible on chat screen; shown on too many screens | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-09-07 | feature | Agentic RAG chat: propose-confirm quiz/path generation, all-library grounding, learning history | [FEATURES_LOG](logs/FEATURES_LOG.md) |
| 2026-09-07 | bugfix | RAG chat hallucinated performing actions it can't actually do | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-09-07 | bugfix | Onboarding goal validation rejected short real subjects ("AWS", "SQL", etc.) | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-09-07 | feature | Optional encrypted cloud backup/restore (backlog B13) — Google Sign-In, client-side E2E encryption | [FEATURES_LOG](logs/FEATURES_LOG.md) |
| 2026-09-07 | feature | Backlog: B40–B44 added from "how Google would build this" feedback (MoSCoW, fact-checked) | [BACKLOG](BACKLOG.md) |
| 2026-09-07 | feature | Backlog: B27–B39 added from early-beta user feedback report (MoSCoW, code-verified) | [BACKLOG](BACKLOG.md) |
| 2026-09-07 | feature | In-app RAG chat (backlog B1) | [FEATURES_LOG](logs/FEATURES_LOG.md) |
| 2026-09-07 | enhancement | Native ads on Settings/Home/Learn; daily quota 5→1; global generation banner; weekly support nag | [ENHANCEMENTS_LOG](logs/ENHANCEMENTS_LOG.md) |
| 2026-09-07 | bugfix | Daily study shows the same Wikipedia article every day | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-09-07 | feature | Backlog updated: B1 marked done (RAG chat shipped) | [BACKLOG](BACKLOG.md) |
| 2026-08-29 | feature | Backlog updated: B11 marked done, B22–B26 added (SEO/ASO follow-ups, MoSCoW) | [BACKLOG](BACKLOG.md) |
| 2026-08-29 | enhancement | ASO report fact-check; Play Store listing revision (title/desc + corrected fake advice) | [FEATURES_LOG](logs/FEATURES_LOG.md) |
| 2026-08-29 | bugfix | Dino Run unplayable on mobile with "Request Desktop Site" enabled | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-08-29 | release | Website deployed live to Firebase Hosting (learn-anything-43970.web.app) — mini games, ads, SEO fixes | — |
| 2026-08-29 | enhancement | Website SEO audit and fixes (site was not indexed at all) | [FEATURES_LOG](logs/FEATURES_LOG.md) |
| 2026-08-29 | feature | Website: native ads, opt-in support ad, mini games (Dino Run) | [FEATURES_LOG](logs/FEATURES_LOG.md) |
| 2026-08-29 | release | Rivox 1.0.5 (build 6) — see [RELEASE_NOTES_1.0.5.md](RELEASE_NOTES_1.0.5.md) | — |
| 2026-08-29 | bugfix | file_picker upgrade fixes Play Console bitmap-downsampling flag; migrates breaking API | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-08-29 | enhancement | Achievement slide carousel sorted by progress; native ad on Support | [ENHANCEMENTS_LOG](logs/ENHANCEMENTS_LOG.md) |
| 2026-08-29 | bugfix | Flashcards "N due for review" count never refreshed after reviewing | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-08-29 | bugfix | CI `flutter analyze` step always failed; cleaned up real pre-existing warnings | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-08-29 | bugfix | AI eval CI gate failed on single-model flake, not a real regression | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-08-29 | enhancement | Backlog batch: mark-for-review, achievement badges, AI eval CI, generation UX contract (B12/B14/B16/B17) | [ENHANCEMENTS_LOG](logs/ENHANCEMENTS_LOG.md) |
| 2026-08-29 | feature | MoSCoW feature research pass — B11–B21 added to backlog | [BACKLOG](BACKLOG.md) |
| 2026-08-29 | bugfix | Leftover agent debug logger ran on every generation in production | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-08-27 | enhancement | Every AI provider follows the 10/10 JSON gate | [ENHANCEMENTS_LOG](logs/ENHANCEMENTS_LOG.md) |
| 2026-08-26 | enhancement | Nemotron fallback 10/10; disable thinking for JSON | [ENHANCEMENTS_LOG](logs/ENHANCEMENTS_LOG.md) |
| 2026-08-26 | enhancement | Live model probe + AiOutputGate for BYOK | [ENHANCEMENTS_LOG](logs/ENHANCEMENTS_LOG.md) |
| 2026-08-26 | bugfix | Built-in primary auto-routing; path JSON retry | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-08-26 | bugfix | AI brief leak; Llama 3.2 primary model | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-08-26 | bugfix | Generic article resolver for any goal | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-08-26 | enhancement | Built-in model routing; AI greeting test | [ENHANCEMENTS_LOG](logs/ENHANCEMENTS_LOG.md) |
| 2026-08-26 | bugfix | Built-in AI model EOL → Nemotron Nano | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-08-26 | bugfix | Built-in AI key secure-storage fallback | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-08-26 | enhancement | Article reader ad-free | [ENHANCEMENTS_LOG](logs/ENHANCEMENTS_LOG.md) |
| 2026-08-26 | enhancement | Scrollable dismissible native ads | [ENHANCEMENTS_LOG](logs/ENHANCEMENTS_LOG.md) |
| 2026-08-26 | enhancement | Native ads bottom-only; banners removed | [ENHANCEMENTS_LOG](logs/ENHANCEMENTS_LOG.md) |
| 2026-08-26 | bugfix | Study goal ring label + real-time progress | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-08-26 | enhancement | Insights charts: live goal, trend, refresh, native ad | [ENHANCEMENTS_LOG](logs/ENHANCEMENTS_LOG.md) |
| 2026-08-26 | bugfix | Alarm reminder Dismiss action | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-08-26 | bugfix | Banner/native ads consent + debug test IDs | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-08-26 | enhancement | MCQ answer/explanation consistency prompts | [ENHANCEMENTS_LOG](logs/ENHANCEMENTS_LOG.md) |
| 2026-08-26 | enhancement | Daily pack video subtitle replaces AI summary | [ENHANCEMENTS_LOG](logs/ENHANCEMENTS_LOG.md) |
| 2026-08-26 | bugfix | Daily quiz day rollover + ad refresh on pull | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-08-25 | enhancement | Native ads on Home; banner ID verified | [ENHANCEMENTS_LOG](logs/ENHANCEMENTS_LOG.md) |
| 2026-08-25 | bugfix | Trim over-count quiz to requested N | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-08-25 | bugfix | AI offline Built-in + BYOK generation blocked | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-08-25 | enhancement | Quick quiz count options 5/10/15/20 | [ENHANCEMENTS_LOG](logs/ENHANCEMENTS_LOG.md) |
| 2026-08-25 | bugfix | Quiz exact count in prompt, no post-trim | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-08-25 | bugfix | Quick quiz count, duplicates, vague errors | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-08-25 | enhancement | Settings Support section separated | [ENHANCEMENTS_LOG](logs/ENHANCEMENTS_LOG.md) |
| 2026-08-25 | bugfix | Banner ads saved articles, reader, history | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-08-25 | enhancement | Multi-source article scoring | [ENHANCEMENTS_LOG](logs/ENHANCEMENTS_LOG.md) |
| 2026-08-25 | enhancement | Generic goal-aware article resolver | [ENHANCEMENTS_LOG](logs/ENHANCEMENTS_LOG.md) |
| 2026-08-25 | bugfix | Dental/dentist path missing articles | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-08-25 | bugfix | Saved articles not cleared on data reset | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-08-25 | bugfix | Irrelevant daily pick + duplicate path articles + button sizing | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-08-25 | bugfix | Daily pick notification repeat + redundant video button | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-08-25 | bugfix | In-app article reader (Read in app) | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-08-25 | bugfix | Learn background scroll + daily pack YouTube search | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-08-25 | feature | Agentic goal content validation gate | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-08-25 | bugfix | elsai.ai Elsaid Maher Wikipedia/quiz drift blocked | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-08-25 | bugfix | Onboarding swipe-back goes to previous step | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-08-25 | bugfix | Priority batch: notifications, goals, ads, path focus | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-08-25 | enhancement | CS/coding articles prefer GFG, W3Schools, tutorials | [ENHANCEMENTS_LOG](logs/ENHANCEMENTS_LOG.md) |
| 2026-08-25 | bugfix | Missing ResourceWebViewScreen import blocked release build | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-08-25 | feature | Open knowledge API layer + agent ingestion rules | [ENHANCEMENTS_LOG](logs/ENHANCEMENTS_LOG.md) |
| 2026-08-25 | enhancement | Org domain goals always resolve + daily pack never empty | [ENHANCEMENTS_LOG](logs/ENHANCEMENTS_LOG.md) |
| 2026-08-25 | enhancement | Web grounding for opaque goals (domain + Wikipedia) | [ENHANCEMENTS_LOG](logs/ENHANCEMENTS_LOG.md) |
| 2026-08-25 | enhancement | Goal topic think-step for org/domain goals | [ENHANCEMENTS_LOG](logs/ENHANCEMENTS_LOG.md) |
| 2026-08-25 | enhancement | Voice interview Whisper en-US + English coaching | [ENHANCEMENTS_LOG](logs/ENHANCEMENTS_LOG.md) |
| 2026-08-25 | bugfix | Results banner: real ad online, hide only offline | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-08-25 | feature | Article bookmarks | [FEATURES_LOG](logs/FEATURES_LOG.md) |
| 2026-08-25 | enhancement | Topic-specific quiz and daily content scope | [ENHANCEMENTS_LOG](logs/ENHANCEMENTS_LOG.md) |
| 2026-08-25 | bugfix | User feedback: topic scope, daily pack, voice, settings, ad | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-08-24 | bugfix | Continue in background + daily pack generation | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-08-24 | bugfix | Learn tab stuck after path detail return | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-08-24 | enhancement | Rivox full app rebrand (in-app + store assets) | [ENHANCEMENTS_LOG](logs/ENHANCEMENTS_LOG.md) |
| 2026-08-24 | bugfix | Hosting stale hero image cache + AdSense blank banner | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-08-24 | bugfix | Duplicate ic_launcher_background blocked split APK build | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-08-24 | enhancement | Hosting website feature image + content refresh | [ENHANCEMENTS_LOG](logs/ENHANCEMENTS_LOG.md) |
| 2026-08-24 | enhancement | Hosting website Rivox rebrand | [ENHANCEMENTS_LOG](logs/ENHANCEMENTS_LOG.md) |
| 2026-08-24 | enhancement | App launcher icon (R squircle rebrand) | [ENHANCEMENTS_LOG](logs/ENHANCEMENTS_LOG.md) |
| 2026-08-24 | bugfix | AI usage empty state with token count | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-08-24 | bugfix | Voice interview contrast, STT, open-only questions | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-08-24 | bugfix | Daily pack career video + default/chime alarm sounds | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-08-24 | enhancement | Competitive exam logical reasoning quiz quality | [ENHANCEMENTS_LOG](logs/ENHANCEMENTS_LOG.md) |
| 2026-08-24 | bugfix | MCQ with only one answer option | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-08-24 | enhancement | Remove on-device local LLM (Built-in + BYOK only) | [ENHANCEMENTS_LOG](logs/ENHANCEMENTS_LOG.md) |
| 2026-08-24 | feature | Voice interview hub (HR/Tech, captions, one-time use) | [FEATURES_LOG](logs/FEATURES_LOG.md) |
| 2026-08-24 | bugfix | Results banner ad load reliability | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-08-24 | bugfix | Auto-generation exempt from Built-in AI quota | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-08-24 | bugfix | Daily learning pack generation + alarm sound preview | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-08-24 | bugfix | Live API limit countdown on Home | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-08-24 | feature | Voice interview Whisper STT | [FEATURES_LOG](logs/FEATURES_LOG.md) |
| 2026-08-23 | bugfix | Website AdSense unfilled + duplicate slot fix | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-08-23 | enhancement | Hosting AdSense Display slot 3346149333 | [ENHANCEMENTS_LOG](logs/ENHANCEMENTS_LOG.md) |
| 2026-08-23 | enhancement | Persist 2026-08-23 l10n keys in every ARB | [ENHANCEMENTS_LOG](logs/ENHANCEMENTS_LOG.md) |
| 2026-08-23 | enhancement | Daily quiz frequency slot UX | [ENHANCEMENTS_LOG](logs/ENHANCEMENTS_LOG.md) |
| 2026-08-23 | enhancement | Local LLM stays deferred (existing API keys) | [ENHANCEMENTS_LOG](logs/ENHANCEMENTS_LOG.md) |
| 2026-08-23 | enhancement | Hosting AdSense display slots blocked-on-IDs | [ENHANCEMENTS_LOG](logs/ENHANCEMENTS_LOG.md) |
| 2026-08-23 | bugfix | Article relevance no longer empties resources | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-08-23 | bugfix | Delete leftover Android study_alarm channel | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-08-23 | feature | Product backlog + 27-bug workstream retro | [FEATURES_LOG](logs/FEATURES_LOG.md) |
| 2026-08-23 | enhancement | Production banner + rewarded interstitial units | [ENHANCEMENTS_LOG](logs/ENHANCEMENTS_LOG.md) |
| 2026-08-23 | bugfix | User-reported batch: mail, quota, paths, quiz, history, ads | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-08-23 | feature | Backlog: in-app learning chatbot | [FEATURES_LOG](logs/FEATURES_LOG.md) |
| 2026-08-23 | enhancement | Missing l10n getters + resultsNoAnswer | [ENHANCEMENTS_LOG](logs/ENHANCEMENTS_LOG.md) |
| 2026-08-23 | enhancement | app-ads.txt + official Play Store links | [ENHANCEMENTS_LOG](logs/ENHANCEMENTS_LOG.md) |
| 2026-07-29 | enhancement | Full PC migration backup zip + guide | [ENHANCEMENTS_LOG](logs/ENHANCEMENTS_LOG.md) |
| 2026-07-28 | enhancement | Fix hosting layout alignment / CSS load | [ENHANCEMENTS_LOG](logs/ENHANCEMENTS_LOG.md) |
| 2026-07-28 | enhancement | AdSense on Firebase Hosting | [ENHANCEMENTS_LOG](logs/ENHANCEMENTS_LOG.md) |
| 2026-07-28 | enhancement | Hosting minimalist landing redesign | [ENHANCEMENTS_LOG](logs/ENHANCEMENTS_LOG.md) |
| 2026-07-28 | enhancement | Hosting homepage brand, feature image, support | [ENHANCEMENTS_LOG](logs/ENHANCEMENTS_LOG.md) |
| 2026-07-28 | enhancement | Privacy/terms contact details on Firebase Hosting | [ENHANCEMENTS_LOG](logs/ENHANCEMENTS_LOG.md) |
| 2026-07-26 | feature | Library-first learning, interview grounding, From my content | [FEATURES_LOG](logs/FEATURES_LOG.md) |
| 2026-07-26 | enhancement | Quota restore, grounded paths, interview drill, l10n | [ENHANCEMENTS_LOG](logs/ENHANCEMENTS_LOG.md) |
| 2026-07-26 | enhancement | RAG sourceTypes + library excerpt priority in prompts | [ENHANCEMENTS_LOG](logs/ENHANCEMENTS_LOG.md) |
| 2026-07-26 | enhancement | Split release APK with Built-in AI key | [ENHANCEMENTS_LOG](logs/ENHANCEMENTS_LOG.md) |
| 2026-07-24 | bugfix | Clear-data refresh, text share deep link, daily pack BG + goals UI | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-07-24 | feature | Android deep links via app_links | [FEATURES_LOG](logs/FEATURES_LOG.md) |
|------|------|-------|-----|
| 2026-07-24 | bugfix | Built-in key rebuild + challenge share + pulse/daily reset | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-07-24 | enhancement | Challenge share/import l10n getters | [ENHANCEMENTS_LOG](logs/ENHANCEMENTS_LOG.md) |
| 2026-07-24 | bugfix/enhancement | Daily pack dual free sources + support contact | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-07-24 | enhancement | Daily content copy: article and video | [ENHANCEMENTS_LOG](logs/ENHANCEMENTS_LOG.md) |
| 2026-07-23 | bugfix | History Daily study: content-only + validated snapshots | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-07-22 | bugfix | In-app YouTube playback (showControls + minSdk) | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-07-22 | bugfix/feature | Daily pack: validate links + in-app detail | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-07-22 | bugfix/feature | Engagement: ads, reminders, QOTD background, daily content | [BUGFIX_LOG](logs/BUGFIX_LOG.md) / [FEATURES_LOG](logs/FEATURES_LOG.md) |
| 2026-07-21 | bugfix | Localized support-ad + font strings (all locales) | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-07-21 | bugfix | Support interstitial, l10n scrub, Tamil restore | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-07-21 | bugfix | Thirteen locale/reminder/ads/insights edge cases | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-07-21 | bugfix | Locale fonts, reminder permission, support rewarded | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-07-21 | enhancement | Insights tokens + topic legend; settings cleanup | [ENHANCEMENTS_LOG](logs/ENHANCEMENTS_LOG.md) |
| 2026-07-21 | bugfix | Release APK compile: l10n import + prompt_builder | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-07-21 | bugfix | One-time readiness/coverage zero migration | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-07-21 | enhancement | Transcript-first module notes + regenerate | [ENHANCEMENTS_LOG](logs/ENHANCEMENTS_LOG.md) |
| 2026-07-21 | bugfix | Readiness 0%, path-only skills, YT reject memory | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-07-21 | feature | Structured markdown module notes + cache | [FEATURES_LOG](logs/FEATURES_LOG.md) |
| 2026-07-21 | bugfix | Goals mandatory, Tamil, guardrails, Learn quota freeze | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-07-21 | feature | Tamil locale + mandatory goal topics + topic guardrail | [FEATURES_LOG](logs/FEATURES_LOG.md) |
| 2026-07-20 | bugfix | YouTube transcript DioClient import path | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-07-20 | bugfix | Twelve UX / generation bugfixes | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-07-20 | feature | Module summarizer + goal relevance gate | [FEATURES_LOG](logs/FEATURES_LOG.md) |
| 2026-07-20 | bugfix | AI brief stays offline after returning to Built-in | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-07-20 | enhancement | Keystore backup + signed split release APK | [ENHANCEMENTS_LOG](logs/ENHANCEMENTS_LOG.md) |
| 2026-07-19 | enhancement | Firebase Hosting for privacy / terms | [ENHANCEMENTS_LOG](logs/ENHANCEMENTS_LOG.md) |
| 2026-07-17 | enhancement | Prod AdMob, Crashlytics, Firestore rules, store drafts | [ENHANCEMENTS_LOG](logs/ENHANCEMENTS_LOG.md) |
| 2026-07-17 | enhancement | Firebase FlutterFire configure (learn-anything-43970) | [ENHANCEMENTS_LOG](logs/ENHANCEMENTS_LOG.md) |
| 2026-07-17 | bugfix | Play Store agent-doable gates | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-07-17 | bugfix | History/Home labels, quiz options, ads, QOTD after reset | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-07-17 | enhancement | Smart generation size + background wait | [ENHANCEMENTS_LOG](logs/ENHANCEMENTS_LOG.md) |
| 2026-07-17 | enhancement | Faster quiz/path generation (cloud-only, lean prompts) | [ENHANCEMENTS_LOG](logs/ENHANCEMENTS_LOG.md) |
| 2026-07-17 | enhancement | AI brief Home-only + connection tip dialog; no em dashes | [ENHANCEMENTS_LOG](logs/ENHANCEMENTS_LOG.md) |
| 2026-07-16 | enhancement | AI Study Pulse on Settings / Providers | [ENHANCEMENTS_LOG](logs/ENHANCEMENTS_LOG.md) |
| 2026-07-16 | enhancement | AI Study Pulse connection probe on Home | [ENHANCEMENTS_LOG](logs/ENHANCEMENTS_LOG.md) |
| 2026-07-16 | bugfix | Text alignment + PrimaryButton / SegmentedButton layout | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-07-16 | bugfix | Quiz timer, empty/timeout UX, quota, background jobs | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-07-16 | bugfix | Built-in overlay crash + Nemotron model / quiz speed | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-07-16 | bugfix | Built-in provider resolution + debug reporting | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-07-16 | bugfix | Built-in quota, rewarded ID, engine seed (Bugbot) | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-07-16 | enhancement | Built-in AI default + quotas + rewarded ads | [ENHANCEMENTS_LOG](logs/ENHANCEMENTS_LOG.md) |
| 2026-07-15 | enhancement | Local LLM Coming soon + split release | [ENHANCEMENTS_LOG](logs/ENHANCEMENTS_LOG.md) |
| 2026-07-15 | enhancement | MLC Windows package: TIR shims, blocked on tvm_ffi ABI | [ENHANCEMENTS_LOG](logs/ENHANCEMENTS_LOG.md) |
| 2026-07-14 | bugfix | Keyboard hide, Settings KeepAlive, local LLM UX + delete | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-07-14 | enhancement | Local LLM status UI + delete; MLC package blocked | [ENHANCEMENTS_LOG](logs/ENHANCEMENTS_LOG.md) |
| 2026-07-14 | bugfix | Settings tiles, LLM limits, keyboard, stuck overlays | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-07-14 | enhancement | MLC package script + on-device readiness path | [ENHANCEMENTS_LOG](logs/ENHANCEMENTS_LOG.md) |
| 2026-07-13 | bugfix | Gemini Dio leak, tokens 0, Learn badge, onboarding dark | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-07-13 | enhancement | Settings chips removed; goal buttons; appearance SegmentedButton | [ENHANCEMENTS_LOG](logs/ENHANCEMENTS_LOG.md) |
| 2026-07-13 | bugfix | Release lint NetworkSecurityConfig + split APK build blockers | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-07-13 | enhancement | UI/UX ARB Should-gate implementations | [ENHANCEMENTS_LOG](logs/ENHANCEMENTS_LOG.md) |
| 2026-07-13 | enhancement | ARB Must-gate production upgrades | [ENHANCEMENTS_LOG](logs/ENHANCEMENTS_LOG.md) |
| 2026-07-13 | enhancement | Multi-model ARB codebase review docs | [ENHANCEMENTS_LOG](logs/ENHANCEMENTS_LOG.md) |
| 2026-07-13 | enhancement | Settings rename top + reminder Save | [ENHANCEMENTS_LOG](logs/ENHANCEMENTS_LOG.md) |
| 2026-07-13 | bugfix | Smart localâ†’cloud AI routing | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-07-13 | bugfix | Generation error dialog unfreezes tabs | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-07-13 | bugfix | Local LLM DownloadManager Unsupported path | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-07-13 | enhancement | Settings dark contrast + compact headers | [ENHANCEMENTS_LOG](logs/ENHANCEMENTS_LOG.md) |
| 2026-07-12 | feature | Hybrid local LLM (MLC) + explicit engine choice | [FEATURES_LOG](logs/FEATURES_LOG.md) |
| 2026-07-09 | feature | Guidance layer (onboarding, help, legal, tour) | [FEATURES_LOG](logs/FEATURES_LOG.md) |
| 2026-07-09 | enhancement | Provider guidance and empty-state hints | [ENHANCEMENTS_LOG](logs/ENHANCEMENTS_LOG.md) |
| 2026-07-09 | enhancement | Dashboard visual redesign (inspired layout) | [ENHANCEMENTS_LOG](logs/ENHANCEMENTS_LOG.md) |
| 2026-07-09 | bugfix | New quiz creation freeze + provider validation | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-07-09 | bugfix | YouTube scroll lock after unavailable video | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-07-09 | feature | Project log workflow + cursor rule | [FEATURES_LOG](logs/FEATURES_LOG.md) |
| 2026-07-09 | enhancement | Goal persistence, switch/add secondary goals | [ENHANCEMENTS_LOG](logs/ENHANCEMENTS_LOG.md) |
| 2026-07-09 | enhancement | Dashboard insights sheet + Balanced button fix | [ENHANCEMENTS_LOG](logs/ENHANCEMENTS_LOG.md) |
| 2026-07-09 | feature | Reminder popup + alarm scheduling | [FEATURES_LOG](logs/FEATURES_LOG.md) |
| 2026-07-09 | enhancement | Onboarding flow redesign | [ENHANCEMENTS_LOG](logs/ENHANCEMENTS_LOG.md) |
| 2026-07-10 | feature | AI Platform layer (governance, security, optimization) | [FEATURES_LOG](logs/FEATURES_LOG.md) |
| 2026-07-10 | feature | Personal Knowledge Base + RAG | [FEATURES_LOG](logs/FEATURES_LOG.md) |
| 2026-07-10 | enhancement | AI cost dashboard and grounded mode | [ENHANCEMENTS_LOG](logs/ENHANCEMENTS_LOG.md) |
| 2026-07-10 | bugfix | Release APK compile blockers | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-07-10 | enhancement | Remove multiplayer and slim release APK | [ENHANCEMENTS_LOG](logs/ENHANCEMENTS_LOG.md) |
| 2026-07-10 | enhancement | Learn, History, Settings dashboard scaffold migration | [ENHANCEMENTS_LOG](logs/ENHANCEMENTS_LOG.md) |
| 2026-07-10 | enhancement | Onboarding UI alignment with dashboard design system | [ENHANCEMENTS_LOG](logs/ENHANCEMENTS_LOG.md) |
| 2026-07-10 | bugfix | Settings blank screen, History polish, Quiz-of-the-Day results tap | [BUGFIX_LOG](logs/BUGFIX_LOG.md) |
| 2026-07-10 | enhancement | Static wavy headers on dashboard tabs | [ENHANCEMENTS_LOG](logs/ENHANCEMENTS_LOG.md) |
| 2026-07-10 | enhancement | User-friendly ad policy (results banner + opt-in only) | [ENHANCEMENTS_LOG](logs/ENHANCEMENTS_LOG.md) |

## Workflow

1. Read this index and open the relevant section log.
2. Check **Regression risks** for the area you are editing.
3. Implement the change.
4. Append a dated entry to the correct section log and add a row here.

## 2026-11-08, colour palette picker
Settings now has a Colour palette control under the System, Light, Dark control: seven palettes (Indigo default, Blue, Sky, Violet, Fuchsia, Teal, Graphite) from the design system, recolouring the brand roles app wide in light and dark, saved in `theme_palette.json`. The fixed brand constants were removed in favour of scheme roles. Spec and EGM review (stages 5 to 9, approved with documentation conditions now closed): `docs/designs/rivox_palette_picker.md`, `docs/designs/rivox_palette_review/`. Tests: 262 palette tests, full suite 711 passing. Not covered: backup round trip, per-screen recolour sweep, physical devices.

## 2026-11-09, notifications, quick question and banner ads (build 27)
New "Did you know" one-line fact notification (queue in `learning_fact_store.dart`, AI refill in `learning_fact_service.dart`, scheduled in `NotificationService.scheduleLearningFacts`), opt-out switches for it and for "Daily quiz ready", option text on the quick-question buttons, notification permission asked once on Home and on each switch, cold-start notification tap handled (`getNotificationAppLaunchDetails`), `res/raw/keep.xml`, compact 320x50 banner with blank-slot watchdog. Tests: `test/learning_fact_test.dart`. Not verified: quick question answered with the app fully closed on a release build on a real phone.

## 2026-11-21, Rivox Future Home redesign
Home, tab headers and bottom navigation restyled after the design reference (gradient hero header, glass Next session card with gradient Start, three-column progress card, Quiz of the day with learning-pick card, floating navigation), palette-aware and with a matching dark theme. Components in `lib/shared/design_system/future/`. Record and review: `docs/designs/rivox_future_home.md`, `docs/designs/rivox_future_home_review.md`. Tests: `test/ui_invariants/screens/home_redesign_test.dart` (49), full suite 778 passing. Not verified on a device.

## 2026-11-21, Home follow-up: every control navigates
Round path button beside Start, bell to the notification list with unread badge, View all to quiz history, progress columns to the progress sheet and daily goal settings, AI status pill to AI settings, hero header scrolls with the page, localisable strings, depth on the illustration tiles. Tests: `home controls navigate` group in `home_redesign_test.dart` (53 tests there), full suite 782 passing.

## 2026-11-21, ads fix, daily quiz pool, news, bell list, brand mark
- **Ads:** the "learning facts" step added to app start ran before the ads SDK and could hold it for up to 25 seconds; it now runs last and unawaited. The quiz banner's blank-slot watchdog waits 10 seconds and ignores covered screens.
- **Daily quizzes:** `daily_quiz_pool.dart` keeps three quizzes written ahead (kind `daily_ready`, hidden until claimed), topics from the knowledge graph with a 14-day cooldown, recent questions passed to the model as "already asked"; the background task tops it up, claiming one starts the next. Not done: sharing quizzes between users (needs a server and moderation).
- **News:** `learning_news.dart` and `learning_news_refresh.dart`: one real headline a day about the learner's topics from the public Google News RSS search, two lines (headline, source and age), no repeats, nothing when there is no fresh story; checked at app start and every 3 hours by a background task; switch and hour in Set reminder.
- **Bell list:** quick-question quizzes (answerable in the app), facts and news are saved in the notification history, hidden until delivered, with the unread count on the bell.
- **Top bar:** one brand mark (`RivoxMark`) instead of the bank illustration and the opaque logo.
- Tests: `daily_quiz_pool_test.dart`, `learning_news_test.dart`; full suite 807 passing. Not verified on a device or with live ads, live news or live AI.

## 2026-11-21, Home fixes after testing (build 29)
- **Header:** the Home header is locked again (outside the scroll view); the big R watermarks are gone and the small mark is the real logo image.
- **Next session card:** the line above Start is now the AI note about the learner's current topics (the old planner reason only while it loads). Topics that do not match the current goal (old subjects from past quizzes, or the generic "Quick practice") are replaced by the goal (`SessionDirector.keepOnGoal`), and the AI note only sees on-goal topics (cache key now includes them). Start on a quiz suggestion opens the quiz maker on that topic instead of generating in the background, which failed the goal check with "topic irrelevant".
- **Ads:** Support no longer shows Donate / Buy me a coffee; it has a working "Watch a sponsored video" (the old tile did nothing). `AdService.showRewarded` now makes sure the SDK and consent are ready first and keeps the SDK error code, shown in the quota dialogs and the Support message. Release build on an emulator: the ads SDK starts and loads its core script, so R8 is not stripping it. Not verified: a rewarded ad actually filling on a real phone (the emulator has no Play Store).
- Tests: `session_director_goal_test.dart`.

## 2026-11-21, news in the app, ad check, settings, glass cards (build 30)
- **News:** a news story opens inside the app (`/news`, `news_reader_screen.dart`) from the notification and from the bell list; the browser is offered only if the page fails to load.
- **Ads:** Support has an Ad check (`/support/ad-check`) that requests each format with the production unit and with Google's test unit as a control and shows the exact error. The Support sponsored ad tries the standard interstitial first (as designed in the 2026-08 docs), then the rewarded unit. The blanket ads keep rules were removed on 2026-09-08 and no live ads smoke test was ever recorded after that; the Ad check is the first step to settle it.
- **Settings:** removed the "All settings" card on You and the "All settings" link at the bottom of each hub. Checked first: the Study, Account and AI hubs together show all seven sections and the profile header. The `/settings` route stays (Help center and the goal dialog link to it).
- **Design:** `AppCard` is glass by default (phase 1 of the rollout); coloured cards stay tonal.

## 2026-11-21, ad account finding, banner moved, next session card (build 32)
- **Ads root cause:** the Ad check on a phone shows Google answering code 3 "Account not approved yet" for every production unit while Google's test units load. The app and R8 are fine; the AdMob account (payment verification) was still pending. Ad unit IDs match the AdMob share email exactly. After approval, ads should fill with no new build.
- **Banner:** removed from the quiz screen; it now sits under the native ad on Home and on the results screen (\`ScrollableNativeAdSlot(withBanner: true)\`). The Ad check, the quota dialogs and Support say plainly when the account is not approved.
- **Next session card:** the goal illustration is now a faint background so the text uses the full width.
- Release notes: \`docs/RELEASE_NOTES_1.2.1.md\` (version 1.2.1+32).

## 2026-11-28, ten fixes and the resume screener
- **Ads:** Ad check removed (screen, route, tile). Banner ads removed everywhere (widget, cache, AdService code); native ads stay, now also on You and near the top of each settings page. `quizKindShowsAds` replaces `quizKindShowsBottomBanner`.
- **Repeated daily quizzes:** generated questions are now checked against recent ones (`QuestionDedupe`, word overlap) and the missing ones are asked for again once; the prompt hint alone did not stop repeats on a narrow goal.
- **Chat and paths:** an explicit request ("create a learning path for X") always gets a path button (`PathRequest`). A topic outside the goal now asks "Create anyway?" instead of a dead end (org or domain goals keep the hard stop). A generation job that never reports back no longer blocks later ones (10 minute watchdog). Not reproduced on a device, so the cause is the goal check and the stuck job, by reading the code.
- **Daily pack:** it went empty after about a week because the last 14 articles and videos are excluded and a narrow goal has a small pool. Now: sources take turns by day (`OpenArticleFinder`: Wikipedia, Simple Wikipedia, Wikibooks, Wikiversity, plus arXiv, Europe PMC and Gutenberg when the topic fits), and if everything is excluded it retries without the exclusions, then on the goal. New allow-listed hosts: wikibooks.org, wikiversity.org, arxiv.org, europepmc.org, gutenberg.org.
- **Knowledge graph:** reads the themes of the daily article (page text, best effort), video title and news headline (`ContentThemeStore`, on device) and uses them as ranked topics and as a line in every quiz and path prompt, so daily and module quizzes follow what the learner reads. Also: label normalisation, fading topics rank up, cache key now includes quiz results, wrong answers map to their quiz topic.
- **Notification quiz:** reopening an answered one shows the earlier answer and result and cannot be answered twice (`QuickQuestionLog.earlierAnswer`).
- **Resume screener** (`/career/resume`, career card button, chat target "Resume Screener"): free; rates out of 10 on six weighted parts with caps (a 10 needs every part at 9.5 and nothing to fix), measured ATS check, conclusion, improved resume from the review (never invents facts, [add number] placeholders), common ATS template. Works offline on the measured checks when the AI is unavailable.
- **Release:** version 1.2.2+33, AAB built and signed (102.4 MB), release notes `docs/RELEASE_NOTES_1.2.2.md`. Built only with the Gradle heap lowered to 2816m; at 4096m with the local model server running the daemon ran out of memory twice (`android/gradle.properties` restored). Not installed on a device.
