# Rivox M3 redesign: provisional screen specs (Phases 3-4)

- **Status:** PROVISIONAL. Not part of the approved handoff.
- **Parent:** `docs/designs/rivox_m3_redesign_handoff.md` (section 8 keeps the Purpose, Issues and Must preserve for these screens).
- **Why separate:** EGM review round 1 (finding N4, `docs/designs/rivox_m3_review/`) found these specs were written before the decisions that shape them: seed variant, font delivery and adaptive scope. They are kept here so the work is not lost, and each one is re-confirmed against the decided system at the start of its phase.
- **Adaptive scope:** compact layout plus content max-width, and a navigation rail at 600dp and above (handoff 6.6). Multi-pane and list-detail layouts are deferred until Q4 is answered with usage data, so no expanded layouts are specified here.

---

## Phase 3: Learning loop

### 8.5 Learn (`/learn`)
- **Proposed:**
  - Large top app bar "Learn" with the AI badge.
  - **Primary block:** an active path shows a `Card.filled` with progress and a Continue `FilledButton`. With no path, a "Start a path" card with a depth `SegmentedButton` (4/5/6) and one Generate `FilledButton`, plus a tonal "From my content" button.
  - **Tools row:** three compact cards: Library, Flashcards (due count badge), Import pack.
  - "Recommended next" card (next decision).
  - "Quick practice" chips or cards for weak topics.
  - "Your paths" list (M3 list items with progress), "Completed", "Past learning" (grouped, collapsible).
  - No extended FAB: the primary block already holds the main action.
- **States:** progress indicator while loading; one empty state; errors with Retry; generation progress through the shared generation component; "AI not set up" explained with a button to providers.

### 8.6 Path detail (`/paths/:id`)
- **Proposed:**
  - Medium top app bar with title. Actions: view toggle (list / map, `SegmentedButton` in the app bar bottom) and a share menu.
  - Progress header.
  - Modules as an expandable list where the whole header row is the toggle (button semantics, state announced).
  - Expanded module: video player, Summarize (tonal), Report issue (text), resources (list items with an external-link icon where applicable), Module quiz (filled, current module only).
  - Locked modules shown with a lock icon and a disabled state plus a reason.
  - Notes in a modal bottom sheet with drag handle.
- **States:** loading, not found, error with Retry, share failure snackbar.

### 8.7 Daily content (`/daily-content`)
- **Proposed:**
  - Medium app bar.
  - Article card: chip, title, summary, then a `FilledButton` "Read" and an overflow menu (Open externally, Report issue). The bookmark goes in the app bar as a toggle icon button.
  - Video card: player, chapters as a wrapping chip set with 48dp targets, overflow menu.
  - Empty state with a Generate button.
- **States:** loading, empty, error with Retry (today a load exception shows the empty state).

### 8.8 Resource reader (`/resource`)
- **Proposed:**
  - Small app bar with title and domain as supporting text. Actions: bookmark, open in browser, overflow (Report, Refresh).
  - `LinearProgressIndicator` under the app bar while loading.
  - Distinct error state ("Could not load page" plus Retry) versus the blocked state.

### 8.10 Flashcard review (`/flashcards`)
- **Proposed:**
  - Small app bar with the counter as the title ("3 of 12") and a `LinearProgressIndicator`.
  - Large card, max width 560, front text in `headlineSmall`; a "Show answer" tonal button.
  - After reveal: the back, schedule caption and explanation, then four rating buttons in a connected row (Again / Hard / Good / Easy) with the next interval as supporting text.
  - Completion screen: cards reviewed, a summary, then "Done" (filled) and "Practise weak topics" (tonal).
- **States:** loading, error with Retry, nothing due (with next due time if available), complete.

### 8.11 Video search (`/video`)
- **Proposed:** small app bar with the topic; player card; "Not relevant" as an outlined button; more-videos list items with 16:9 thumbnails and 48dp rows; error state with Retry.

### 8.15 History (`/history-full`)
- **Proposed:**
  - Medium app bar "History"; actions: Clear all (overflow, confirm kept).
  - `SegmentedButton` Quizzes / Notifications.
  - Search: M3 `SearchBar` (debounce kept).
  - Filter chips (kind, difficulty) in a wrapping row.
  - Items as list items: leading accuracy indicator (circular, accessible label), title, kind label, meta in `bodySmall` with ellipsis.
  - Swipe to delete plus an overflow menu Delete; both give an Undo snackbar (register F13).
  - The "showing x of y" pill moves into the list footer.

### 8.16 My library (`/library`)
- **Proposed:**
  - Medium app bar.
  - Goal `SegmentedButton`.
  - Consent as a persistent info card with a switch, showing its stored value (only if Q10 / register F8 approve persistence).
  - "Add source" as an extended FAB that opens a bottom sheet: Upload notes/book (or resume/JD for career), Add website, Scan pages.
  - Sources list with status (indexed / indexing / failed) and an overflow menu (Reindex, Enable/Disable, Delete with confirm).
  - "Generate flashcards" tonal button when there are indexed sources; with no provider, explain and link to providers.

### 8.17 Camera scan (`/library/scan`)
- **Proposed:**
  - Immersive camera UI: app bar overlay with close.
  - Large circular shutter `FloatingActionButton.large` centred.
  - Thumbnail strip with 48dp remove buttons (tooltip "Remove page").
  - "Done (n)" as a filled button.
  - Permission-denied state with "Open settings".
  - The review step uses a full-screen text editor with Confirm in the app bar.

---

## Phase 4: Settings, goal tools and remaining surfaces

### 8.2 Welcome / onboarding (`/welcome`)
- **Proposed:**
  - Medium top app bar with a back arrow (tooltip "Back") and "Step n of 5" as supporting text.
  - `LinearProgressIndicator` under the app bar.
  - Content in a max-width 560 column.
  - Bottom-anchored action area: one `FilledButton` (Continue), plus a `TextButton` (Skip) where allowed.
  - Per step:
    - Account: "Continue with Google" as an outlined button with the Google logo (follow Google sign-in branding guidelines). Email form with `TextFormField`s, inline validation, a password visibility toggle with tooltip, and a "Forgot password" text button.
    - Identity: name field and language `DropdownMenu`.
    - Goal: three selectable outlined cards with radio semantics and the goal custom colours. Exam/career extras appear below via animated size. The date uses `showDatePicker`, displayed with `MaterialLocalizations`.
    - Habits: daily minutes `Slider` with value label, plus the reminder summary row.
    - Legal: checkbox list tile with linked Terms/Privacy.
- **States:** inline errors under fields; a persist failure shows an error dialog with Retry (register F4); the saving state disables the action and shows progress on it.

### 8.19 Settings (`/settings`, `/settings/study`, `/settings/account`, `/settings/ai`)
- **Proposed:**
  - Android Settings pattern: the landing page (`/settings`) lists categories. Each category opens its own section with a medium app bar.
  - Routing: the existing hub routes stay and keep their paths (`/settings/study` = Goals + Study habits, `/settings/account` = App + Data and privacy + About, `/settings/ai` = AI and library). Category pages within a hub are sections of that hub page, not new routes.
  - Goal editing stays in the Goals section with the same validation.
  - Destructive actions (Reset, Import) use confirm dialogs that state the consequences (register F13).
  - Slider persistence on `onChangeEnd` only if register F6 is approved.

### 8.20 AI providers (`/settings/providers`)
- **Proposed:**
  - Medium app bar with the AI status badge; extended FAB "Add provider".
  - Built-in engine card (quota, Watch ad tonal button).
  - Provider list items: name, model, Default chip, overflow menu (Set default, Edit, Test, Delete with confirm).
  - Editor as a full-screen dialog: form fields with inline validation, "How to get a key" link, Test connection (tonal) showing a result row in success/error colours, Save in the app bar. `http://` handling per register F12.

### 8.22 Study plan (`/exam/plan`)
- **Proposed:**
  - Medium app bar; exam card (name, days left) in the `goalExam` container.
  - Week navigator: previous/next icon buttons with tooltips around a localised range.
  - Days as a list of grouped sections; today highlighted with `primaryContainer`. Items as list items with kind icon and minutes.
  - "Start mock" as an extended FAB.

### 8.23 Mock exam setup (`/exam/mock/create`)
- **Proposed:** a form with `SegmentedButton`s (duration, pass mark), a `DropdownMenu` (count), a difficulty `SegmentedButton`, units as a checklist with "Select all", and Generate disabled with a helper text when no units are selected or available (register F9, done in Track A).

### 8.24 Skill matrix (`/career/matrix`)
- **Proposed:**
  - Medium app bar; extended FAB "Add skill".
  - Readiness card (percentage hidden by flag, respected).
  - Skill items: title, category chip, gap text, progress (current vs target marker), overflow (Practice, Edit, Delete with undo).
  - Editor as a full-screen dialog with inline validation.

### 8.25 Voice interview hub (`/career/voice-interview`)
- **Proposed:**
  - Keep an immersive dark presentation, derived from the dark `ColorScheme` (`inverseSurface`-based) so it follows the brand.
  - Persona selection as two large selectable cards.
  - Theme and tone as `FilterChip`/`SegmentedButton`.
  - "Begin" as a bottom-anchored filled button.
  - The used state is explained in a card with Drill and Feedback actions.

### 8.26 Interview drill setup (`/career/drill/create`)
- **Proposed:** a form like 8.23: theme field with suggestion chips, count and difficulty `SegmentedButton`s (localised labels, not raw ids), Generate filled, Voice interview tonal.

### 8.30 Support (`/support`)
- **Proposed:** medium app bar; grouped list of actions with leading tonal icons; FAQ as expansion tiles; mailto failure falls back to copying the address with a snackbar. Donate and Rate per Q11.

### 8.31 Reminder sheet
- **Proposed:**
  - One time format via `MaterialLocalizations`.
  - A visible "Set time for this day" affordance instead of a hidden long-press.
  - Save behaviour per Q12 (register F16).
  - Wrap `_save` scheduling errors.

### 8.32 Home-screen streak widget (Android)
- **Proposed (XML RemoteViews; Glance rejected in handoff 5A row 9):**
  - Background `?android:attr/colorBackground`-based with `@android:dimen/system_app_widget_background_radius` (API 31+; fallback 16dp).
  - Text from M3 widget colour roles.
  - Label moved to `strings.xml` and localised.
  - `android:description` and `previewLayout` added.
  - `targetCellWidth`/`targetCellHeight` for Android 12+.
