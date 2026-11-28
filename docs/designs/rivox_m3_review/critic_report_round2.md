# Stage 7 re-audit (round 2): Critic Review

**Target:** `docs/designs/rivox_m3_redesign_handoff.md` revision 3, FeatureRange lines 1-939.
**Reviewers:** fresh `egm-design`, `egm-structural`, `egm-style`, each with the round-1 reports and the settled (ND) list.
**Result:** 0 Blocker (round 1: 2), 12 Major, 21 Nit.

**Cap:** EGM allows one re-audit per stage in this mode, so this stage is not re-audited again. The residual findings were fixed directly. See the fix log at the end of this file.

**Confirmed fixed in round 2:**
- Alternatives, Goals/Non-goals, routes, the M/O mapping, the sheet stubs, the front matter.
- The provider list, the Related column, counts and radii.
- The Verified/Inferred column, contrast wording, the toolchain record.
- A3, A6, A8, A9-A14, A16-A18, A22, A23.

The required sections of the feature-spec standard are now present.

## Majors

| ID | Reviewer | Status | Finding |
|---|---|---|---|
| D2-M1 | design | NEW | Local `Theme` wrappers contradict re-theming shared widgets in place. Re-themed `AppCard` and the other shared widgets change on unmigrated screens too. The theme for the shell surfaces (NavigationBar, What's New, global banners, GenerationOverlay) is unassigned |
| D2-M2 | design | NEW | The trigger description for Home side effects is wrong. `GenerationLimitReminder.schedule` runs once per process (static flag, `generation_limit_reminder.dart:15-19`). `syncStreakReminder` runs every build, de-duplicated by a day/streak key (`home_refresh.dart:46-58`). Moving them breaks the 10.1 structural rule, and the move is not in the register |
| D2-M3 / S2-M4 | design, structural | REOPENED A7/T18 | Behaviour changes in section 8 are not in the register: the What's New call removal (and the two calls are not duplicates: the shell call covers swipe or back dismissal), the submit confirm (must exclude auto-submits), tappable links in Results and Legal, the mic settings flows, Retry by error type, New conversation (Q9), the Support mailto fallback and Donate/Rate (Q11), the Flashcards completion summary |
| D2-M4 | design | NEW (gap in A13) | Goal 3 (states) and most of Goal 1 (type, shape, spacing, motion) have no measurable acceptance criterion |
| S2-M1 | structural | REOPENED T8 | The register's Files column uses phrases and bare filenames. The six F13 files are not named anywhere |
| S2-M2 | structural | NEW | 5A row 1 and 6.6 rest on a "brief" that no readable file links to |
| S2-M3 | structural | REOPENED T3 | No "see 12.2" pointer in the range. F12 (security) has no Q-item, owner or risk entry |
| S2-M5 | structural | NEW | 7.2 still says Settings categories open pages "on routes listed in 8.19", which contradicts the route freeze |
| Y2-R5 | style | REOPENED Y5 | Unlabelled rendering claims: daily content Row "overflow" (8.7) and "known clipping risks" (6.2). This contradicts "every inferred claim is labelled" |
| Y2-N1 | style | NEW | The section 8 template header says "Issues (verified)", but some Issues are inferred |
| Y2-N2 | style | NEW | 5A row 2 says "keeps 140+ call sites unchanged", but the ~45 `color:` sites change |

## Nits (grouped)

- **Design:**
  - Retry rows lack idempotency notes (F3, F4, F14).
  - Goldens still say "expanded".
  - Component tests are labelled with the wrong phase.
  - Dynamic colour is inconsistent (the widget, the Q2/ADR 0003 status).
  - The harmonisation script is unnamed, as is its dev_dependency.
  - Expressive adoption needs a higher Flutter floor.
  - Purpose is missing in 8.18, 8.21, 8.27, 8.28, 8.29.
- **Structural:**
  - Template drift: Purpose missing, field order, variant labels.
  - The path convention is inconsistent (`lib/` prefixes, root folders, section 3 relative paths, `res/` without `android/`).
  - No consolidated architecture list.
  - "Expanded" is undefined.
  - Heading suffix case (1A/5A vs 8.3a); missing `---` before section 6.
  - The "Status" column holds evidence values; F15 conflicts with the "no new features" non-goal.
- **Style:**
  - The live-region claim has no line number.
  - The widget-root "issue" states no consequence.
  - The requirement-met claim rests on the brief.
  - "Several" and "many" in the summary.
  - "Several MB" for CJK fonts.
  - "Restrained", "honest", "reasonable".
  - Width-class terms.
  - "Fixed now"; "Q4, accepted"; "the about 45"; the EGM provenance.

## Fix log (applied 2026-11-07, revision 4)

Every Major and every Nit above was fixed in the target, except:

- **The "not to clone Gmail" wording:** not re-raised, since it falls under the ND item Y18.
- **The heading suffix case:** normalised to uppercase (8.3A, 8.3B).

The new register rows are F18-F26, mirrored in `docs/BACKLOG.md` as B82-B90.
