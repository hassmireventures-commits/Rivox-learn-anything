# Competitor analysis and 12 Oct plan

Updates [COMPETITOR_ANALYSIS_2026-10-11](COMPETITOR_ANALYSIS_2026-10-11.md). Scores below are a product judgment of public positioning plus the Rivox source tree on 12 Oct 2026. They are not store telemetry. Features marked as public positioning should be re-checked before marketing copy.

## What changed since 11 Oct

In source, not yet on the Play build from 2 Oct (1.1.0 build 16):

- A report on a quiz, article, video, or path module applies a fix.
- Chat attaches a Fix it chip when the learner asks to fix a quiz, even if the model omits the quiz id. The replacement uses the complaint.
- Daily pack and learning path play a video in the app, with Search on YouTube under the player, and a quiz from that video.
- Module notes still appear when captions or the model reply fail.
- Share as image sits inside the path share button.

## Coverage (0 absent, 3 strongest in this set)

| Capability | Duolingo | Coursera | Quizlet | ChatGPT study | Rivox source |
|---|---|---|---|---|---|
| Any skill | 1 | 1 | 2 | 3 | 3 |
| Daily habit | 3 | 1 | 1 | 0 | 2 |
| Own notes | 0 | 0 | 3 | 2 | 3 |
| Exam practice | 1 | 2 | 1 | 1 | 3 |
| Fixes the plan | 0 | 1 | 0 | 1 | 2 |
| Video stays in the app | 2 | 3 | 1 | 0 | 2 |
| Finish and share | 1 | 3 | 1 | 0 | 1 |
| Friends | 3 | 0 | 1 | 0 | 0 |

Duolingo still wins the habit and friends. Coursera still wins a finished, shareable result and in-course video. Quizlet still wins a library of other people's sets. A general assistant still wins "ask anything with no setup." Rivox source leads on a plan for any goal, the learner's own files, and exam-shaped practice, and it is the only one in this set that replaces a bad quiz from the conversation.

## Rest of 12 Oct

1. Phone pass on the tutor loop already in source: report a bad quiz, ask chat to fix it, play a path video, quiz from that video, summarize a module.
2. Path completion card (B58): title, modules finished, streak. It says practice, not a credential. Image share already exists.
3. Four offline starter paths: IELTS, coding interview, fitness, drawing, shown before the first model call.

If those three are done: one monthly streak repair (an extra quick question restores yesterday).

Not today: leagues (B57), path-edit undo after restart, AGP 9, a voice-call tutor, an accredited-looking certificate, usage-access nudges. Play listing experiments stay in `docs/store/LISTING.md`.

A new Play binary waits until the phone pass is clean.

## Still open after 13 Oct

These stay in the backlog:

- Friends and a shared league. Rivox still has only the personal weekly XP line.
- A credential that looks like a Coursera certificate. The path card stays a practice record.
- Full-length courses. Paths and the in-app video stay as they are.
- Offline speech via sherpa-onnx. The spoken call uses the speech engine already in the app.
- NotebookLM. It wins when the learner wants a notebook of their own sources, citations back to those sources, and an audio overview. Rivox already grounds a quiz in uploaded notes and a resume. A citation notebook is not part of this pass.

