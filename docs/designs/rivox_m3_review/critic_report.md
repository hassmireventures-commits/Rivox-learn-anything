# Stage 7: Critic Review

Target: `docs/designs/rivox_m3_redesign_handoff.md`, FeatureRange lines 1-868.

Reviewers, each in a fresh context:
- `egm-design` (feature-spec standard)
- `egm-structural` (feature-spec standard)
- `egm-style` (persona vectors)

This was one round. In consolidated mode, fixes are deferred to `egm-resolve`.

## egm-design: 1 Blocker, 10 Major, 5 Nit

The reviewer spot-confirmed these claims: the app_theme overrides, AppCard fill and shadow, 0 LayoutBuilder, 0 semanticLabel, 140 AppCard, 0 PopScope in quiz_play, the F1 handlers, mock_create `() {}`, cleartext off, `router.go` in the deep-link handler, side effects in Dashboard build, the orphan spoken-practice route, and the flag values.

| ID | Sev | Scope | Finding | Recommendation |
|---|---|---|---|---|
| D1 | Blocker | Whole range | No Alternatives section (feature-spec Alternatives Rule). There is no architecture-level evaluation of: (a) re-theming existing widgets vs replacing them; (b) a big-bang theme swap vs a ThemeExtension bridge; (c) the custom header themed to M3 vs SliverAppBar; (d) dynamic colour on vs off | Add "Alternatives considered" with concrete trade-offs per decision |
| D2 | Major (borderline Blocker) | L151 (S5), L218-219; `core/locale/locale_font_store.dart:14-18, 103-121` | Turning off google_fonts runtime fetching while "keeping per-script fallbacks" is contradictory. Those fallbacks (NotoSansTamil, Telugu, Devanagari, NotoNaskhArabic, NotoSansSC, NotoSansJP) are downloaded at runtime. Disabling fetch removes script fonts for 6 of the 11 shipped locales. Bundling them costs multiple MB (CJK), which works against the R8 shrinking branch | Choose a strategy per script (for example: bundle Latin and Indic, download CJK on demand or use system CJK), estimate the APK delta, and state offline behaviour per locale |
| D3 | Major | L147 (S1), L198-199 | `tonalSpot` lowers chroma, so seeding #00B4D8 yields a muted primary and the brand teal disappears. The S1 evidence is incomplete: tertiary equals primary only in light mode; secondary is overridden to coral in both modes; dark also overrides `surface`/`onSurfaceVariant`; `scaffoldBackgroundColor` is hard-coded | Compare tonalSpot, fidelity and content variants against the brand hex; list every override removed |
| D4 | Major | L6, L42 | No Goals/Non-goals and no measurable success criteria ("reads as M3", contrast pass rate, zero raw colours by lint); no performance or APK budget despite a bundled font, Symbols and dynamic_color | Add Goals, Non-goals and acceptance criteria, including an APK size budget |
| D5 | Major | 10.1 (L831-839) vs L79, L807, L679-680, L863, L812 | The contract contradicts the proposals: flags frozen vs dead-code removal and the Q7 cold-start question; routes frozen vs F10 removing spoken-practice; 8.19 category pages (new routes?); list-detail "instead of pushing" with no deep-link, notification or ProposedActionRunner resolution on expanded widths | Mark contract items "frozen pending decision"; define the routing model for settings sub-pages and list-detail panes, including deep links |
| D6 | Major | L37, L149, L322 | About 45 AppCard sites pass `color:` (tints such as sessionCardTint, careerCardTint, gradients). Card.filled does not fix them, so "one change fixes 140" is unsupported | List the coloured-card sites, map each to a role or RivoxColors container, and stage the swap behind a flag or per feature |
| D7 | Major | 10.2 (L841-846) | The golden matrix is mandated but there are 0 goldens in 66 test files. Goldens are non-deterministic while fonts are fetched at runtime. Around 8 x 30 = 240+ baselines, with no effort, tooling or CI cost stated | Golden infrastructure (bundled test fonts, tooling) as a Phase 0 prerequisite; decide full matrix vs sample |
| D8 | Major | Whole range | Design risks with no in-range mitigation: (a) APK impact of fonts, Symbols and CJK; Symbols fill-axis tree-shaking not verified; (b) undeclared `dynamic_color` dependency (only `material_color_utilities`, transitively); (c) predictive back vs PopScope and the shell double-back-to-exit (`app_shell.dart:146-164`), "check" with no plan; (d) no rollback strategy for the large-file migrations | List the risks inline, or confirm 12.2 covers each |
| D9 | Major | L71 vs L85 | `app_router.dart` has 35 `path:` entries: 2 instant, 2 redirect, 4 tabs, 27 pushed. L85 ("37 ... 29 pushed") is wrong | Fix to 35/27; list the settings hub routes explicitly |
| D10 | Major | L781 (8.32) | Glance is probably transitive, not a direct Gradle dependency. GlanceTheme means rewriting the RemoteViews widget in Compose/Glance (Compose dependency, Kotlin build, size). It is presented as drop-in | Default to the XML route (system radius, colour attributes, strings.xml); Glance as a costed alternative |
| D11 | Major | L77-79 | Flag list omits `demoQuizImmediatelyAfterOnboarding = false` (`product_experience_flags.dart:16`), which the L811 first-run flow depends on | List every flag |
| D12 | Nit | L230 | M3 puts snackbars and menus at extra-small (4dp), not 8 | Move to shapeXS, or state the deviation |
| D13 | Nit | L218 | The default family is Roboto; Roboto Flex is a sibling, not platform-bundled, so it adds APK cost | Correct the wording; include it in the budget |
| D14 | Nit | L149 | "theme #1A1A24" is `cardTheme.color` (app_theme.dart:187), not the scheme surface | Say "cardTheme colour" |
| D15 | Nit | L188 | pubspec.lock pins flutter >=3.44.0, so Expressive availability can be checked now | Verify and list the native Expressive widgets |
| D16 | Nit | L410, 474, 555 | OfflineBanner's "needs network" decision is left to each screen | Define the network-requirement contract in 7.3 |

## egm-structural: 1 Blocker, 8 Major, 10 Nit

Heading hierarchy is clean (one H1, numbered H2/H3, no skipped levels), except L18.

| ID | Sev | Scope | Finding | Recommendation |
|---|---|---|---|---|
| T1 | Blocker | Whole range | Same as D1: no Alternatives section. The scattered options (L188, L199-200, L218, L263, L325-327) mostly lack rejection rationale. The biggest choices (SliverAppBar vs fixing the header, AppCard rebuild, removing gradients and shadows, Settings category pages) have no alternatives | Dedicated Alternatives section |
| T2 | Major | L6, L42, L79, L188, L831-839 | No Goals & Non-Goals section; non-goals are scattered (10.1 is effectively the non-goals list) | Add Goals/Non-Goals H2 near section 1, cross-referencing 10.1 |
| T3 | Major | L165, 188, 218, 263, 836, 865 | No Risks & Mitigations in range; security items (F12 cleartext, library consent, ad placement) have no mitigation owner; migration risk (140 AppCard, golden churn) missing | Add a risks subsection or "see 12.2 R-n" cross-references beside each item |
| T4 | Major | Sections 6-7 (L192-351) | No Proposed Architecture: where RivoxColors, tokens and AdaptiveShell live; how window class reaches screens; list-detail vs GoRouter top-level pushes; how lints are enforced | Short theme and adaptive architecture subsection with data/ownership flow |
| T5 | Major | L356 vs L358-786 | Section 8 does not follow its declared template: "Components" never appears; Purpose missing from 8.6 onward; States and Responsive mostly missing; several screens collapse into one "Proposed" bullet; labels vary ("Proposed layout (compact)", "Proposed form", "Per step", "Voice mode") | Enforce the template with "n/a", or change L356 |
| T6 | Major | L16 vs L143, section 8, L820-825 | M/O and P0-P2 are never mapped; section 8 uses "(O ...)" as asides | State the mapping (for example P0 = M) and tag consistently |
| T7 | Major | L71 vs L85, table L87-122 | Same as D9/K7; `/settings*` collapses 4 routes; instant and redirect routes not named | Reconcile counts, name the routes, expand `/settings*` |
| T8 | Major | F1 (L854) and L362, 369, 399, 414, 460, 502, 543, 612, 628, 670, 689 | Line-only citations; F1 is ambiguous (three screens, two without filenames). 10.3 items need standalone traceability | Full `path/file.dart:line` in tables, ideally everywhere |
| T9 | Major | Rows 3a, 3b (L92-93) | Progress and Insights sheets are reachable but have no 8.n spec; L133 surfaces are only partly covered by 8.31/7.2 | Add 8.3a/8.3b, or state they inherit 8.3 |
| T10 | Nit | L3-6 | The front-matter lines render as one paragraph | Use a list or table |
| T11 | Nit | L18 | Only unnumbered H3 | "0.1 Evidence sources" |
| T12 | Nit | L170-172 | 4.2 is an empty redirect heading | Fold into 4.1 or add anchors |
| T13 | Nit | L64-69 | "Icons (outlined / filled)" column shows one name per cell | Rename or give both |
| T14 | Nit | L22 | Truncated sha256 | Give the full hash |
| T15 | Nit | L794-804 | Code fence has no info string | Use ```text |
| T16 | Nit | L413 | "Every provider read listed in the audit" is a dangling reference | Point to a concrete list |
| T17 | Nit | Various | Forward references are plain text, not anchors; Q4 and Q5 are not referenced in range | Link to heading anchors |
| T18 | Nit | 10.3 vs 4.1 vs 9.3 | Same defect under different IDs with no cross-reference (F3 = S9, F6 = 8.19, F9 = L315/8.23, F2 = 9.3) | "Related" column |
| T19 | Nit | L373-385 | "Per step" is a sibling of "Proposed layout" instead of its child | Nest it |

## egm-style: 0 Blocker, 7 Major, 11 Nit

Overall the prose is dry and direct, with no dashes or filler. The issues are calibration.

| ID | Sev | Scope | Finding | Action |
|---|---|---|---|---|
| Y1 | Major | L40 vs S9 (L155), S11 (L157), F3 (L856) | "Three destructive actions" vs six in S11; "At least 7 screens spin" vs 6 (Legal is a mounted-check issue) | Calibrate the counts or name the screens |
| Y2 | Major | L159 vs L236 | 7 named + 9 other = 16 radii vs "17 distinct radii" | Calibrate |
| Y3 | Major | L852 header vs F8, F11, F12 | "Defect (verified)" header, but F11 is inferred, F12's impact is inferred and F8 says "verify intent" | Add a Verified/Inferred column or split the table |
| Y4 | Major | L147, L209 | "Contrast is guaranteed" / "meet this by construction" are unmeasured absolutes that conflict with L148 and L209's own caveat | "Designed to meet AA; verify generated pairs" |
| Y5 | Major | L37, 38, 150, 166, 220 | Runtime rendering stated as fact ("break in dark mode", "looks broken", "clips") despite no run; L220 uses "risk" correctly | Use risk/inferred wording consistently; give the concrete defect |
| Y6 | Major | L412, L833 | Dangling contract references: "every provider read listed in the audit" (none exists); "every route path and query parameter in section 3" (query params are not there) | Add the lists or narrow the wording |
| Y7 | Major | L34, 149-152, 182 | Subjective judgments ("reasonable", "does not read as M3", "calmer", "heavy decoration", "Google-like voice", "poor tablet experience", "calm surfaces") | Replace with observable facts |
| Y8 | Nit | L153, 156, 157, 159, 161, 167 | One-word benefits ("Trust", "Safety", "Coherence", "Consistency for free", "WCAG 2.2 AA alignment", "Coherent identity") | State concrete outcomes (for example WCAG 4.1.2) or drop |
| Y9 | Nit | L22, L25 | "Likely obfuscated" is speculation | Check the build flags or drop |
| Y10 | Nit | L188 | A checkable hedge (Flutter version) | Check `pubspec.lock`, or move the caveat to 7.4 |
| Y11 | Nit | L199, 218, 290, 781 | Uncited claims: "teal used by more surfaces" (no count); Roboto Flex as default family (wrong); "overlay already announces" (no file:line); "Glance in APK" (not in the evidence table) | Cite or correct |
| Y12 | Nit | L779, L128 | The null contentDescription is listed as an issue and then called fine | Drop it from Issues; align L128 |
| Y13 | Nit | L763 | "(harmless today)" with no reason to fix | Drop, or give the reason |
| Y14 | Nit | L328, L79, L400 | "AlertDialog everywhere" (hyperbole); "a large part" vs "about half" (unmeasured and inconsistent) | Give counts or ranges |
| Y15 | Nit | L363, 369, 399 ... 854-855 | Shorthand `:68-93` is undefined (overlaps T8) | Define the convention or use file names |
| Y16 | Nit | L371-372, 395, 421-422 | Fragment bullets that do not state the defect ("A custom goal card.", "The wavy header.") | Add the defect or point to the S-id |
| Y17 | Nit | L361 | Packed parenthetical "(O: today it proceeds anyway; decision Q8)" | Split into a sentence |
| Y18 | Nit | L200, L435 | Name-dropping ("Google's own apps use it", "Gemini-style") | State the behaviour |

## Cross-reviewer overlaps

- D1 = T1: missing Alternatives (Blocker).
- D9 = T7 = K7 (Stage 6): route counts.
- D4 = T2: Goals/Non-goals.
- D8 = T3 (and Z9, C1/Z6 for goldens and dependencies): risks inline.
- D5 overlaps Z8/C4/K5/K8: contract vs proposals.
- D6 = C1 (Stage 5): AppCard `color:` sites.
- D7 = Z6/C1: golden infrastructure.
- T6 = K13: M/O vs P mapping.
- T8 = Y15: citation format.
- T16 = Y6: dangling provider-read list.
