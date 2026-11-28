# Rivox (Flutter, package com.aiquiz.ai_quiz_app)

Keep this file short: it is read on every turn. Details live in `docs/`.

## Rules
- Never use emoji or em dashes, in code, docs or replies.
- Android package id is only `com.aiquiz.ai_quiz_app`. `com.hassmire.rivox` is removed; never use it.
- Before a change read `docs/PROJECT_LOG.md` and the Regression risks of the area (`docs/logs/`). After a change add a log entry.
- Never commit secrets: `tool/.local_dart_defines.json`, `android/key.properties`, keystores, `.mcp.json`, `*.hprof`.
- Do not claim something works unless it was run. Say what was not verified (device, live ads, live AI).

## Design
- Rivox Future glass look: `docs/DESIGN_SYSTEM_FUTURE.md` (rules, components, rollout) and `docs/DESIGN_SYSTEM.md` (tokens). No new raw colours or radii (`test/design_system_lint_test.dart`).
- Use `AppCard` (glass by default), `GradientPrimaryButton`, `RivoxGradientHeader`. Every control must navigate or act. Keep the Home header fixed (outside the scroll view).

## Build and test (Windows, low memory, C: nearly full)
- Stop the emulator and Java/Gradle daemons first; never run the emulator during a build.
- `export GRADLE_USER_HOME=D:/GradleHome`
- Split APK: `flutter build apk --release --split-per-abi --dart-define-from-file=tool/.local_dart_defines.json` (about 20 min, run in background).
- AAB: `flutter build appbundle --release --dart-define-from-file=tool/.local_dart_defines.json`
- Bump `pubspec.yaml` version; `AppConstants.appVersion` and `test/widget_test.dart` must match the name part. Last Play upload: build 27.
- Full `flutter test` takes a long time to compile; run focused tests while iterating. `flutter analyze` on the whole project is very slow, analyze changed files.
- No Python on this machine. Use Node scripts for bulk edits. Many files are CRLF; edit tools handle it, raw string replace must normalise line endings.

## Ads
- Production units live in `AppConstants`; debug builds use Google test IDs. Support, Ad check shows the exact answer per format. 2026-11-21: Google answered "Account not approved yet" for every production unit while test units loaded, so no code fix; check AdMob account approval first.

## Tools
- Dart and Flutter MCP (`dart mcp-server`) and REA are configured in `.mcp.json`. Extra MCP servers cost context on every turn; add only what a task needs.
- `D:\Tools\zx` (zx scripting), `D:\Tools\googlefonts.github.io` (font docs, read only).

## Local model (Ollama on this laptop)
- `node tool/local_llm.mjs summarize|errors|commit|ask "..." < file` offloads small text jobs (shrink a long log, list errors, draft a commit message) to `qwen3:4b-instruct-2507` so fewer tokens go to the main model. `status` checks it.
- Use it only for shrinking or drafting; it is a 4B model, so check anything it says before acting on it. Never use it for code changes or decisions.
- Never run it during a Gradle or Flutter build (8 GB RAM; two AAB builds crashed from memory). It frees its RAM after each call. If it prints `LOCAL_LLM_UNAVAILABLE`, do the job directly.
- Local models only: ignore the `gpt-oss:120b-cloud` entry in `ollama list`, it sends text off the machine.
