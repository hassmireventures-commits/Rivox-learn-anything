# Rivox design system

The rules, tokens and components that make every Rivox screen look and behave the same. Built on Material 3 (the Google look), with a thin layer on top for what Material does not give us.

Code: `lib/core/theme/` (tokens, theme) and `lib/shared/design_system/` (components). One import for all of it:

```dart
import 'package:ai_quiz_app/shared/design_system/design_system.dart';
```

## 1. Where this came from

The structure and the rules are adapted from the shadcn/ui design system (`ui-main`, a React and Tailwind project). Its code does not apply to Flutter, so only the ideas were taken, and only the ones that solve a problem Rivox has.

| Idea in shadcn/ui | Used here as | Why it earned a place |
|---|---|---|
| Every colour is a semantic pair, `name` and `name-foreground`, never a raw value | Material `ColorScheme` roles plus `RivoxColors` (`success`/`onSuccess`, and so on) | The app had about 170 raw colours in widgets, which broke in dark mode and failed contrast in places |
| Custom colours (a `--warning`) are added as tokens with a light and a dark value | `RivoxColors` extension: success, warning, info, each with container and on-container | Material has no success or warning role; raw greens and oranges were used instead |
| One `--radius`, other radii derived from it | `RivoxRadius.base` with `xs` to `xl` derived | 87 hard-coded radii of many different values |
| A closed set of component variants and sizes (`variant="outline"`, `size="sm"`) | `RivoxButton`, `RivoxBadge`, `RivoxAlert` enums | Screens hand-styled the same button and callout many ways |
| "Built-in variants first; className for layout only, not colour" | Rule 3 below | Stops one-off restyling at the source |
| Loading is composed (spinner plus disabled), not a special mode | `RivoxButton(loading: true)` | One behaviour everywhere |
| Dialogs must have a title; icon buttons must be labelled | `RivoxIconButton` requires `tooltip` | An unlabeled icon button cannot be written |
| Empty, Alert, Badge, Skeleton, Card header as standard parts | `RivoxEmptyState`, `RivoxAlert`, `RivoxBadge`, `RivoxSkeleton`, `RivoxCardHeader` | Each was being rebuilt by hand per screen |
| Rules are written down and checked | `docs/DESIGN_SYSTEM.md` and `test/design_system_lint_test.dart` | A rule nobody checks is not a rule |

Left out on purpose, because it does not fit a phone app or Material 3:

- OKLCH colour values, CSS variables and Tailwind: Material's tonal palettes (HCT) do the same job.
- Web-sized controls (36dp buttons, 24dp "xs" buttons): too small for touch. Sizes here are 32, 40 and 56dp visual height with a 48dp tap target.
- The chat component set, command palette, sidebar, menubar, hover cards, data tables: not needed.
- Copy-the-source distribution, the CLI and registry: Flutter packages are already local code.
- Shadows for depth: Material 3 uses tonal surfaces instead.

## 2. Principles

1. **One look, from one place.** A colour, radius, space or size comes from a token. If a number appears twice, it is a missing token.
2. **Semantic over literal.** Say what a colour means (`error`, `success`, `onSurfaceVariant`), never what it is (`Colors.red`, `0xFF1E8E3E`).
3. **Variants first.** Need something different? Use a variant. Need a new look? Add a variant to the component. Do not restyle at the call site.
4. **Light and dark are free.** Tokens carry both. Never write `if (dark) ... else ...` for colour in a widget.
5. **Accessible by construction.** Tap targets are 48dp, icon buttons need a tooltip, every colour pair meets WCAG AA (4.5:1), motion respects the system "remove animations" setting.
6. **Compose, do not configure.** Cards are header, content, footer. Loading is a spinner inside a disabled control. Lists show skeletons in the shape of their rows.
7. **Few parts, used everywhere.** Add a component only when two screens need it.

## 3. Tokens

### 3.1 Colour

**Material roles** (from `Theme.of(context).colorScheme`, generated from the palette the user chose in Settings, Indigo `#4F46E5` by default, with the content variant, ADR 0003 as amended). Always use the pair:

| Surface (background) | Content on it |
|---|---|
| `surface`, `surfaceContainerLow`..`Highest` | `onSurface`, `onSurfaceVariant` (secondary text) |
| `primary` | `onPrimary` |
| `primaryContainer` | `onPrimaryContainer` |
| `secondaryContainer`, `tertiaryContainer` | `onSecondaryContainer`, `onTertiaryContainer` |
| `errorContainer` | `onErrorContainer` |
| `outline`, `outlineVariant` | (borders, dividers) |

Top bars use `AppTheme.barColor(scheme)` and `AppTheme.onBarColor(scheme)`: `primary` in light mode and `primaryContainer` in dark mode.

**Status roles** (from `context.rivoxColors`, `RivoxColors`): `success`, `warning`, `info`, each with `onX`, `xContainer` and `onXContainer`. Generated from Google green, amber and blue, harmonised toward indigo once, and fixed: they do not change with the palette. All text pairs are at least 6.4:1.

| Meaning | Use |
|---|---|
| Positive, done, active | `successContainer` / `onSuccessContainer` |
| Needs attention, low quota, due soon | `warningContainer` / `onWarningContainer` |
| Neutral information | `infoContainer` / `onInfoContainer` |
| Error, destructive | `errorContainer` / `onErrorContainer`, or `error` / `onError` for a solid |

### 3.2 Spacing (`RivoxSpace`, 4dp grid)

| Token | dp | Use |
|---|---|---|
| `xs` | 4 | icon to text, tight chips |
| `sm` | 8 | related controls |
| `md` | 12 | compact cards, list rows |
| `lg` | 16 | gap between cards, card padding |
| `xl` | 24 | page margin, between sections |
| `xxl` | 32 | large section breaks |
| `xxxl` | 48 | hero spacing, bottom scroll padding |

### 3.3 Radius (`RivoxRadius`)

`base` is 12; the rest derive from it: `xs` 4, `sm` 8, `md` 12 (cards, alerts, inputs), `lg` 16, `xl` 28 (dialogs, sheets), `full` (pills, badges, buttons). Ready-made `BorderRadius` values: `RivoxRadius.mdAll` and so on. Change `base` to re-round the whole app.

### 3.4 Size (`RivoxSize`)

Button visual heights `controlSm` 32, `controlMd` 40, `controlLg` 56; every button keeps a 48dp tap target (`minTapTarget`). Icons: `iconSm` 18, `iconMd` 24, `iconLg` 32. Badge height 24. Text column limits: `maxReadingWidth` 720, `maxFormWidth` 560.

### 3.5 Type

The Material 3 type scale, unchanged (Roboto on Android). Use `Theme.of(context).textTheme` roles (`titleLarge`, `bodyMedium`, `labelLarge`). Do not set `fontSize:` or a font family in a widget.

### 3.6 Elevation and motion

Depth comes from tonal surfaces, not shadows. Motion uses the Material duration and easing tokens; honour `MediaQuery.disableAnimationsOf(context)`.

## 4. Components

All in `lib/shared/design_system/`.

| Component | Variants and sizes | Use it for |
|---|---|---|
| `RivoxButton` | `filled`, `tonal`, `outlined`, `text`, `destructive`; `sm`, `md`, `lg`; `icon`, `loading`, `expand` | Every labelled action |
| `RivoxIconButton` | `standard`, `filled`, `tonal`, `outlined`; `tooltip` required | Icon-only actions |
| `RivoxBadge` | `primary`, `secondary`, `outline`, `destructive`, `success`, `warning`, `info` | Statuses and counts |
| `RivoxAlert` | `neutral`, `destructive`, `success`, `warning`, `info`; `title`, `description`, `action` | Inline callouts: rate limit, missing key, offline, save failed |
| `RivoxEmptyState` | `icon`, `title`, `description`, `action` | Any list or screen that can be empty |
| `RivoxSkeleton` | rectangle, `.circle` | Loading placeholders shaped like the content |
| `RivoxCardHeader` | `leading`, `title`, `description`, `trailing` | The top of a card |
| `AppCard` | `onTap`, `padding` | The card surface (tonal, no shadow) |
| `TonalIcon` | `primary`, `secondary`, `tertiary`, `error` | Icon tile in lists and headers |

Examples:

```dart
// A primary action that saves.
RivoxButton(label: 'Save', icon: Icons.check_rounded, loading: saving, onPressed: save);

// A warning with a fix.
RivoxAlert(
  variant: RivoxAlertVariant.warning,
  title: 'No AI provider yet',
  description: 'Add an API key to generate quizzes.',
  action: RivoxButton(label: 'Add', variant: RivoxButtonVariant.text, size: RivoxButtonSize.sm, onPressed: add),
);

// A status.
const RivoxBadge('Due soon', variant: RivoxBadgeVariant.warning, icon: Icons.schedule_rounded);

// An empty list.
RivoxEmptyState(
  icon: Icons.style_rounded,
  title: 'No flashcards due',
  description: 'Finish a quiz to add cards.',
  action: RivoxButton(label: 'Start a quiz', variant: RivoxButtonVariant.tonal, onPressed: start),
);

// A card.
AppCard(child: RivoxCardHeader(leading: TonalIcon(Icons.flag_rounded), title: 'Goals', description: 'Daily minutes and reminders'));
```

`PrimaryButton` is the older button and stays until its callers move to `RivoxButton`.

## 5. Rules

Checked by `test/design_system_lint_test.dart`. Existing violations are listed in `test/design_system_lint_allowlist.txt`; the list can only shrink.

| Rule | Do | Do not |
|---|---|---|
| **rawColor** | `scheme.primary`, `scheme.onSurfaceVariant`, `context.rivoxColors.success` | `Color(0xFF...)`, `Colors.red`, `Colors.white` (only `Colors.transparent` is allowed) |
| **rawRadius** | `RivoxRadius.mdAll`, `BorderRadius.circular(RivoxRadius.md)` | `BorderRadius.circular(16)` |

Rules that are reviewed rather than scanned:

1. **Pairs, always.** A background colour and its on-colour come together (`primaryContainer` with `onPrimaryContainer`).
2. **No dark-mode branches for colour.** Tokens already switch.
3. **Variant, then token, then new variant.** In that order. Never restyle a component's colour at the call site.
4. **Status by meaning.** A positive state is `success`, not "green". If a meaning is missing, add a token.
5. **Icon buttons use `RivoxIconButton`** so a tooltip is mandatory. A bare `IconButton` needs a tooltip too.
6. **Single-line labels ellipsize.** Buttons and badges never wrap their label.
7. **Spacing from `RivoxSpace`.** No raw `SizedBox(height: 14)`.
8. **Loading placeholders keep the layout.** Use `RivoxSkeleton` for lists and cards; a spinner only for a single action.
9. **Dialogs and sheets have a visible title.** (The accessible name of the surface.)
10. **Colour is never the only signal.** A status also has an icon or text.

## 6. Extending the system

**Add a colour:** add the four fields (`name`, `onName`, `nameContainer`, `onNameContainer`) to `RivoxColors` with a light and a dark value, update `copyWith` and `lerp`, and add the pair to the contrast test. Generate values with Material's tonal palette from a harmonised source colour so contrast is guaranteed.

**Add a variant:** add an enum value, map it to a token pair in the component, add it to the gallery page in `test/ui_invariants/screens/design_system_components_test.dart`. The page runs the tap-target, label and contrast checks on every variant at 360dp, 840dp, dark, 200% text and Arabic.

**Add a component:** only if two screens need it. Put it in `lib/shared/design_system/`, export it from `design_system.dart`, add it to the gallery test, and add a row to the table in section 4.

## 7. Migrating existing code

| Found | Replace with |
|---|---|
| `AppTheme.accentGreen`, `Colors.green` for a positive state | `context.rivoxColors.success` (text) or `successContainer` (background) |
| `AppTheme.accentOrange`, `Colors.orange` for a warning | `context.rivoxColors.warning` / `warningContainer` |
| `AppTheme.accentBlue` for information | `context.rivoxColors.info` / `infoContainer` |
| `Colors.red`, `AppTheme.coralStart` for errors | `scheme.error` / `scheme.errorContainer` |
| `AppTheme.mutedSlate` for secondary text | `scheme.onSurfaceVariant` |
| `Color(0xFF...)` fills with alpha tints | the nearest container role |
| `BorderRadius.circular(16)` | `RivoxRadius.lgAll` |
| `PrimaryButton(label:, onPressed:)` | `RivoxButton(label:, onPressed:, expand: true)` |
| hand-built coloured `Container` callouts | `RivoxAlert` |
| hand-built rounded status `Text` | `RivoxBadge` |
| centred spinner for a list | a few `RivoxSkeleton` rows |

Do it a screen at a time, and lower the counts in the allowlist as you go: `RIVOX_WRITE_ALLOWLIST=1 flutter test test/design_system_lint_test.dart`.

## 8. Status (2026-11-08)

- Tokens, status colours, nine components and the lint ratchet exist and are tested: contrast of every status pair, behaviour of each component, and the accessibility invariants (tap target, labels, contrast, no layout exceptions) on a gallery page that uses every variant at 360dp light, 360dp dark, 840dp, 200% text and Arabic.
- The theme registers `RivoxColors`, so `context.rivoxColors` works everywhere.
- First migration done as proof: the Home exam-urgency banner is now a `RivoxAlert` (it was a hand-built callout with raw `Colors.orange`).
- Starting debt recorded in `test/design_system_lint_allowlist.txt`: **178 raw colours and 84 hard-coded radii** across 69 file entries. Largest: voice interview hub (25), quiz play (20), YouTube player (17), Home (17), voice input bar (15), horizontal feature card (14).
- Not migrated yet: every other screen, and `PrimaryButton` callers.
- Nothing was copied from shadcn/ui (MIT licensed): only the ideas in section 1.

## 9. Icons

One family: **Material rounded** (`Icons.name_rounded`) for every icon, so strokes and corners match. Outlined variants (`Icons.name_outlined`) are only for a resting or unselected state next to a filled selected one (the bottom navigation does this through `RivoxIcons`); never mix outlined and rounded for the same kind of control.

- 2026-11-08 audit: 364 rounded, 68 outlined, 11 legacy plain icons. The plain ones (`close`, `flag`, `expand_more`, `expand_less`, `error_outline`, `light_mode`, `dark_mode`, `brightness_auto`, `work_outline`, `smart_display`) were moved to rounded. Two `Icons.circle` status dots are left as they are.
- Where icons come from: Flutter's built-in Material icon font only, no extra icon package, so nothing is added to the APK. The reference design system (shadcn/ui) ships no icon artwork; it only maps names onto external libraries (Lucide, Phosphor, Tabler and others) installed from npm. Adopting one would mean a new dependency and a new font, and was not done. If a Material icon is missing, add the icon to `RivoxIcons` rather than to a screen.
- Icon-only buttons use `RivoxIconButton`, which requires a tooltip.

### 3.1.1 Colour palettes (user choice)

Settings offers seven palettes (Indigo default, Blue, Sky, Violet, Fuchsia, Teal, Graphite), defined in `lib/core/theme/rivox_palettes.dart` and specified in `docs/designs/rivox_palette_picker.md`. Rule for all UI code: a brand colour comes from the scheme (`primary`, `tertiary`, the containers, `AppTheme.brandGradient(scheme)`), never from a hex value, because the scheme is what follows the user's palette and dark mode. Status colours and the few fixed accents listed in the spec do not change with the palette.
