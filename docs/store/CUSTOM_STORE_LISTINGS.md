# Custom Store Listings (B24): Organic Search Drafts for Rivox

Status: Ready for manual entry in Google Play Console (purely additive; does not alter, overwrite, or split-test the live main Play Store listing).
Package: `com.aiquiz.ai_quiz_app` (Rivox 1.5.0, build 37)
Website and legal URLs: `https://learn-anything-43970.web.app` (stay on Firebase Hosting; no custom domain).

## Why Custom Store Listings (and guardrails)

- Play Console supports up to 50 Custom Store Listings (CSLs), including **By search terms** targeting (`Grow users` -> `Store presence` -> `Custom store listings`).
- Each CSL only changes the store listing shown to users who search those specific terms on Google Play. It is a zero-risk conversion lever that leaves the default main store listing untouched.
- Character limits verified against Google Play Console rules: Title `<= 30` chars, Short description `<= 80` chars, Full description `<= 4000` chars. No emojis, no em dashes, British/Australian spelling.

## Character Count Summary

| CSL | Search Cluster | Title (max 30) | Short Desc (max 80) | Full Desc (max 4000) |
|---|---|---|---|---|
| 1 | `voice interview preparation` | 27 | 77 | 2,106 |
| 2 | `IELTS preparation` | 28 | 75 | 2,039 |
| 3 | `NEET JEE practice` | 27 | 79 | 1,942 |

---

## Screenshot Readiness (1.4.0 Material 3 UI vs Baseline Captures)

`docs/designs/rivox_m3_baseline/360_light/` (and `360_dark/`) contains `1080x1920` captures taken **before** the clean Material 3 redesign in `1.4.0` (for example, `03_home.png` still shows the legacy gradient header and `25_voice_interview_hub.png` shows an overlapping action button fixed in `1.4.0`). Do **not** upload those pre-1.4.0 baseline PNGs directly to Play Console.

Instead, capture fresh `1080x1920` portrait PNG screenshots from a `1.4.0` build matching each baseline slot listed below (minimum 2 required by Play Console, 6 recommended per CSL, with slot 1 matching the searcher's intent). You can reuse `docs/store/featureGraphic_ai_tutor.png` (`1024x500`) or inherit the main feature graphic.

---

## CSL 1: Voice Interview Preparation

### Play Console Targeting

- **Listing name (internal):** `B24 - Voice Interview Preparation`
- **Audience / Targeting:** `By search terms` (Organic Search)
- **Target search terms:**
  - `voice interview preparation`
  - `voice interview practice`
  - `AI mock interview`
  - `interview practice app`
  - `speaking interview prep`
  - `HR interview practice`

### Copy

**App name / Title (27/30 chars):**
```text
Rivox: Voice Interview Prep
```

**Short description (77/80 chars):**
```text
Practise HR and technical voice interviews with live captions and AI scoring.
```

**Full description:**
```text
Prepare for job interviews out loud with Rivox, your personal AI interview coach and study planner. Pick an interviewer persona, answer real HR and technical questions using your microphone, and get instant AI rubric feedback on your delivery and substance.

VOICE INTERVIEW PRACTICE
- Choose between an HR interviewer (behavioural STAR questions, leadership, culture fit) and a Technical interviewer (role-specific concepts and problem solving)
- Questions are read aloud automatically so the rehearsal feels like a real conversation, with a one-tap mute control
- Speak your answer naturally with live speech-to-text captions
- Review speech-delivery metrics including words per minute and filler-word feedback alongside an AI scoring rubric

GROUNDED IN YOUR OWN RESUME AND ROLE
- Upload your CV, resume, job description, or study notes into your private on-device Library
- Scan printed notes or job sheets with the camera
- Generate tailored interview drills and study checklists directly from the role you are targeting

TURN WEAK SPOTS INTO A DAILY PLAN
- Built-in AI tutor creates a structured module-by-module preparation path around your target role and interview date
- Adjust your plan anytime in chat: ask Rivox to add, rename, or replace topics or generate fresh practice questions
- Reinforce key concepts with quick multiple-choice quizzes and spaced-repetition flashcards built from your mistakes

BUILT FOR PRIVACY AND CONTROL
- Built-in AI works out of the box with a free daily allowance (includes 1 free voice interview session per install, plus rewarded-ad options or bring-your-own API key)
- Connect your own OpenAI-compatible, Gemini, or Claude API key whenever you want
- Local-first storage keeps your progress, library files, and API keys on your phone, with optional lightweight cloud sync for your profile and goals

Start practising out loud today and walk into your next interview ready.

Support: hassmireventures@gmail.com
Website: https://learn-anything-43970.web.app
Privacy: https://learn-anything-43970.web.app/privacy
Terms: https://learn-anything-43970.web.app/terms
```

### Screenshots Needed (1.4.0 captures, `1080x1920`)

1. **Voice interview hub (1.4.0 capture, replaces `360_light/25_voice_interview_hub.png` and `360_dark/25_voice_interview_hub.png`):** Caption: `Speak answers, get AI feedback`
2. **Voice interview active / results rubric (new 1.4.0 capture of `/quiz/play/:id?voice=1` and `14_results.png`):** Caption: `Live captions and rubric score`
3. **Career skill matrix / drill setup (1.4.0 capture, replaces `360_light/24_skill_matrix.png` or `26_drill_create.png`):** Caption: `HR and technical role drills`
4. **Library upload for CV / JD (1.4.0 capture, replaces `360_light/16_library.png`):** Caption: `Practise from your own CV`
5. **Ask AI tutor chat (1.4.0 capture, replaces `360_light/04_ask_conversation.png`):** Caption: `Fix weak spots with your tutor`
6. **Home dashboard with Next session (1.4.0 capture, replaces `360_light/03_home.png`):** Caption: `One clear session every day`

---

## CSL 2: IELTS Preparation

### Play Console Targeting

- **Listing name (internal):** `B24 - IELTS Preparation`
- **Audience / Targeting:** `By search terms` (Organic Search)
- **Target search terms:**
  - `IELTS preparation`
  - `IELTS practice`
  - `IELTS mock test`
  - `IELTS study plan`
  - `IELTS speaking practice`
  - `IELTS vocabulary flashcards`

### Copy

**App name / Title (28/30 chars):**
```text
Rivox: IELTS Prep & AI Tutor
```

**Short description (75/80 chars):**
```text
Build an IELTS study plan with timed mocks, flashcards and speaking drills.
```

**Full description:**
```text
Get ready for your IELTS exam date with Rivox, an AI tutor and study planner that builds your daily study schedule, runs timed practice tests, and turns every mistake into targeted revision.

STRUCTURED IELTS STUDY PLAN
- Tell Rivox your target band goal and exam date to generate a step-by-step study path
- One clear Next session on your Home screen each day so you stay consistent without guesswork
- Adapt your plan anytime in chat: ask your AI tutor to add grammar modules, swap topics, or focus on reading comprehension

TIMED MOCK EXAMS AND QUIZZES
- Configure timed mock exams (30, 60, 90, or 180 minutes) with custom pass marks and question counts
- Passage-grounded questions and flag-for-review controls during timed practice
- Detailed answer explanations after every quiz so you understand why an option is right or wrong

SPEAKING DRILLS AND VOCABULARY RETENTION
- Practise spoken answers aloud with microphone recording, speech-to-text captions, and delivery feedback
- Spaced-repetition flashcards (SM-2) automatically created from missed questions and saved notes, scheduled right before you forget
- Daily quick question right from your study notification

STUDY FROM YOUR OWN IELTS NOTES
- Upload study PDFs, vocabulary lists, or reading passages into your private Library, or scan a textbook page with your camera
- Watch curated in-app lesson videos alongside daily study packs
- Keep your streak moving with streak freezes, XP milestones, and evening reminders

TRANSPARENT AI AND PRIVACY
- Built-in AI starts immediately with a free daily allowance; no account required to begin
- Bring your own OpenAI, Gemini, or Claude key if you prefer unlimited usage
- Practice scores and progress estimates are for self-study preparation and are not official IELTS band scores

Start free, set your IELTS date, and study smarter every day.

Support: hassmireventures@gmail.com
Website: https://learn-anything-43970.web.app
Privacy: https://learn-anything-43970.web.app/privacy
Terms: https://learn-anything-43970.web.app/terms
```

### Screenshots Needed (1.4.0 captures, `1080x1920`)

1. **Study plan for IELTS goal (1.4.0 capture, replaces `360_light/22_study_plan.png`):** Caption: `Your IELTS plan by exam date`
2. **Timed mock exam setup (1.4.0 capture, replaces `360_light/23_mock_create.png`):** Caption: `Timed mocks with review flags`
3. **Quiz answered with explanation (1.4.0 capture, replaces `360_light/13_quiz_play_answered.png`):** Caption: `Instant feedback on every miss`
4. **Spaced-repetition flashcards (1.4.0 capture, replaces `360_light/10_flashcards.png`):** Caption: `Vocabulary flashcards that stick`
5. **Voice / spoken practice hub (1.4.0 capture, replaces `360_light/25_voice_interview_hub.png`):** Caption: `Practise speaking out loud`
6. **Home dashboard with streak (1.4.0 capture, replaces `360_light/03_home.png`):** Caption: `Daily streaks with freezes`

---

## CSL 3: NEET and JEE Practice

### Play Console Targeting

- **Listing name (internal):** `B24 - NEET and JEE Practice`
- **Audience / Targeting:** `By search terms` (Organic Search)
- **Target search terms:**
  - `NEET JEE practice`
  - `NEET practice`
  - `JEE practice`
  - `NEET mock test`
  - `JEE mock test`
  - `competitive exam study planner`

### Copy

**App name / Title (27/30 chars):**
```text
Rivox: NEET & JEE Mock Prep
```

**Short description (79/80 chars):**
```text
Timed NEET and JEE mock tests, AI quizzes, flashcards and syllabus study plans.
```

**Full description:**
```text
Stay on top of Physics, Chemistry, Biology, and Maths revision with Rivox, your personal AI tutor and exam study planner. Set your NEET or JEE target date and let Rivox organise your daily practice, timed mock exams, and mistake revision in one place.

SYLLABUS-DRIVEN STUDY PLANNER
- Build a module-by-module study plan tailored to your NEET or JEE topics and exam countdown
- Follow one clear Next session each day instead of wondering which chapter to revise next
- Edit your path directly in chat: ask Rivox to add high-weightage topics, split hard chapters, or generate a quick revision quiz

TIMED MOCK EXAMS AND QUESTION PRACTICE
- Run timed mock tests (30, 60, 90, or 180 minutes, 10 to 50 questions) with target pass-mark tracking
- Flag tricky questions for review before submitting, then inspect explanations for every mistake
- Practise chapter-wise MCQs, fill-in-the-blank checks, and daily weak-topic drills

FLASHCARDS AND NOTES SCANNER
- Scan textbook pages, formula sheets, or handwritten notes with your camera, or upload PDFs into your private Library
- Generate grounded practice quizzes straight from your own NCERT or coaching notes
- Automatically build spaced-repetition flashcards from the questions you miss so formulas and concepts stay fresh

CONSISTENT HABITS WITHOUT BURNOUT
- Track daily streaks, study minutes, syllabus coverage, and weak areas on your dashboard
- Streak freezes protect a missed day when mock schedules get busy
- Works free with Built-in AI daily limits, or connect your own OpenAI, Gemini, or Claude API key

Practice scores and readiness percentages are self-study estimates based on your in-app quizzes and are not official exam scores.

Pick your exam goal and start your next revision session today.

Support: hassmireventures@gmail.com
Website: https://learn-anything-43970.web.app
Privacy: https://learn-anything-43970.web.app/privacy
Terms: https://learn-anything-43970.web.app/terms
```

### Screenshots Needed (1.4.0 captures, `1080x1920`)

1. **Configure mock exam (1.4.0 capture, replaces `360_light/23_mock_create.png`):** Caption: `Timed NEET and JEE mock tests`
2. **Study plan with exam countdown (1.4.0 capture, replaces `360_light/22_study_plan.png`):** Caption: `Chapter-by-chapter study plan`
3. **Quiz play & explanation (1.4.0 capture, replaces `360_light/13_quiz_play_answered.png`):** Caption: `Detailed fix for every miss`
4. **Camera scan / Library notes (1.4.0 capture, replaces `360_light/17_camera_scan.png` or `16_library.png`):** Caption: `Scan notes into instant quizzes`
5. **Spaced-repetition flashcards (1.4.0 capture, replaces `360_light/10_flashcards.png`):** Caption: `Formula flashcards from misses`
6. **Home dashboard with insights (1.4.0 capture, replaces `360_light/03_home.png` or `03b_insights_sheet.png`):** Caption: `Track weak topics and streaks`

---

## Rollout Checklist (Manual Play Console Steps, After 1.5.0 Screenshots Are Ready)

1. Confirm `1.5.0` (build `37`) is live on Production and capture the clean Material 3 `1080x1920` screenshots listed above.
2. In Play Console -> `Grow users` -> `Store presence` -> `Custom store listings` -> `Create custom store listing`, create **one CSL at a time** using the exact copy and `By search terms` targeting above.
3. Keep the main default store listing completely unchanged while the CSLs run, and compare CSL conversion rates in `Store analysis` after at least 14 to 28 days of traffic.
