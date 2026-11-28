# Stage 5 review: Inventive Catalyst (Mode: REVIEW)

Document: docs/designs/rivox_palette_picker.md. Read-only review. Severities: Blocker / Major / Minor / Idea.
No Blockers. The core architecture (enum of seeds, ColorScheme.fromSeed, theme roles instead of fixed constants, default unchanged) is sound and I detected no false compromise there.

## Findings

### 1. Major: selection rule 2 ("spread across the hue wheel") is not met by the chosen set
Hues listed: 181, 237, 264, 277, 293, 322. Indigo (277), Blue (264) and Violet (293) sit within 29 degrees, and Blue/Indigo are 13 degrees apart. Four of six palettes are in 237-293. Nothing exists between 322 and 181 going through the warm side, so "the one warm-leaning option" is a saturated magenta. The document states rule 2 as pass/fail and then fails it without saying so (acceptance criterion 7 would be hard to sign off honestly).
Resolution: state a minimum hue gap (for example 20 degrees) and apply it (drop or merge Blue/Indigo/Sky neighbours), or soften rule 2 to "visibly different on a phone" and prove it with a rendered strip of primary / primaryContainer / tertiary for all six.
Secondary liability: dropping Blue removes the most familiar choice; keeping it means admitting the set is clustered by design (the owner asked for "blue or violet").

### 2. Major: the "600 step" faithfulness claim is inaccurate, and "top" is not defined
In themes.ts the chromatic themes set light `primary` at about the 700 step (indigo oklch 0.457, cyan 0.52); the 600 step appears as `chart-3` and `sidebar-primary`. The doc says the seed is the 600 step "used for primary buttons in light mode". Tailwind 600 hex seeds are still a defensible Material seed choice, but the stated rationale is wrong. Also shadcn does not rank its themes, so "top" is the author's curation; say it is a rule-based subset, not a popularity ranking. Wording fix only.

### 3. Major: shadcn's actual default (neutral/graphite) is missing, and shadcn is two-axis
shadcn separates base colour (neutral, stone, zinc, mauve, olive, mist, taupe: surfaces and text) from accent theme (the 17 chromatic ones). The doc picks only accents. The most design-system-faithful option, a neutral monochrome primary, is not offered. It also has product value: no status-colour confusion (rule 1 becomes moot), a calm choice for users who dislike colour, a safe high-contrast option.
Resolution (Segmentation of accent from neutral): add a seventh palette, Graphite, seeded from shadcn neutral/zinc (very low chroma, for example #52525B) with the content variant. Verify it does not render flat grey where primary and surface are indistinguishable (focus rings, selected chips, progress); the contrast test should also cover 3:1 non-text for those.
Secondary liability: seven swatches (one more row at 200% text); low-chroma seeds can yield grey containers that weaken hierarchy; needs its own visual QA.

### 4. Major: the Teal exception is weaker than stated
Teal (181) is 17 degrees from success (164) and is excused only by "status is never colour alone" plus nostalgia. The invariant is asserted, not evidenced; one audit of success/error chips and progress bars would back it. Under the content variant a teal primaryContainer beside a green success container is exactly the confusion rule 1 forbids. Cyan (223) and Pink (350) are unused alternatives. The old teal brand also came with green-mixed accents this system no longer produces, so nostalgic users do not get the old look back anyway.
Resolution: keep Teal and cite the audit result in the document; or replace Teal with Cyan/Pink; or shift success hue away from Teal when Teal is active (Dynamics). The last option costs the "status colours never change" guarantee in section 4, so I do not recommend it.

### 5. Minor: content variant with very saturated seeds (Fuchsia, Violet, Indigo) tints every surface and container
ADR 0003 itself notes content makes containers saturated blocks. Fuchsia (#C026D3, high chroma) will make large primaryContainer areas hot magenta and pink-tint the surfaces. The contrast tests pass (they measure ratio, not comfort). Alternative: keep the neutral surface ramp calm (as shadcn does with base colour) and let only primary, secondary and tertiary follow the palette, for example surfaces from a capped-chroma variant.
Secondary liability: contradicts "no role overrides" in ADR 0003, needs a merged-scheme function and its own contrast tests, and the recolour feels less total. Recommend a visual spot check of Fuchsia in dark mode first; only act if it looks heavy.

### 6. Minor: two persistence stores for one Appearance setting
themeMode is in Isar settings (themeModeProvider in app_providers.dart); palette is in theme_palette.json via ThemePaletteStore. The reason (no migration, no codegen) is real, but it creates two sources of truth that backup/import, reset-app-data and account-delete must each remember. Confirm those paths clear the file, and that a failed save is surfaced or at least tolerated (a failed write silently reverts on next launch). Pattern: Intermediary (a single appearance facade) if a third option is ever added. Liability: an extra layer for two fields; acceptable to defer.

### 7. Minor: native chrome not addressed
Section 4 lists only the streak widget and launcher icon as not themed. It does not say whether the Android system bar colours, the launch/splash theme (colors.xml is modified in the working tree), or any web theme-color follow the palette or stay indigo. State it.

### 8. Idea: dynamic colour as an optional "System" choice
ADR 0003 rejected it and section 7 keeps it out of scope, consistently. If revisited: Android 12+ only, via dynamic_color. Liabilities: new dependency, contrast depends on wallpaper so the 4.5:1 test cannot cover it (needs a runtime contrast fallback), brand identity varies per user. Not recommended now.

### 9. Idea: preview before apply is already largely satisfied
Settings itself recolours on tap with an animated transition and the change is trivially reversible, so a confirm step is not genuinely better. One cheap optional addition: a mini card (button, chip, progress bar) inside the picker to judge container colour (finding 5) without leaving the screen.

## Counts
Blocker 0, Major 4, Minor 3, Idea 2.

## Checked and found sound
- Seed hex values match Tailwind 600s; indigo 277, blue 264, violet 293 are consistent with the shadcn registry.
- Excluding red/orange/amber/yellow/lime/green/emerald/rose on status-confusion grounds is a valid rule; omitting purple (near Violet) and cyan (near Sky) is reasonable.
- Constant status colours, Indigo default for existing installs, stable ids and fromId fallback are good decisions.
