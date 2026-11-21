# ADR 0007 - Design system: tokens, status colours, variant components, enforced rules

**Status:** Accepted
**Date:** 2026-11-08
**Owners:** Product
**Accepted by:** product owner, 2026-11-08 (requested: "get inspiration from this and take only what is necessary")
**Source:** `docs/DESIGN_SYSTEM.md`; external reference: the shadcn/ui repository (`ui-main`, MIT)

## Context

After the Material 3 theme (ADR 0003, ADR 0005 amendment) the app still had 181 raw colours and 84 hard-coded radii in widgets, status colours built by hand (greens, oranges, `Colors.red`), and the same button and callout styled many ways. Material 3 gives roles and component themes but no success, warning or info roles and no rule that screens must use them.

## Decision

Adopt the ideas of shadcn/ui that solve those problems, translated to Flutter and Material 3. No code or assets were copied.

Taken: semantic colour pairs; custom status colours as tokens with light and dark values; one base radius with derived radii; a closed set of component variants and sizes; "variants first, layout only at the call site"; loading as composition; mandatory accessible names; Empty, Alert, Badge, Skeleton and Card header as standard parts; written rules that are checked.

Not taken: OKLCH, Tailwind and CSS variables (Material's tonal palettes do this), web-sized controls, chat/command/sidebar components, the CLI and registry, shadow-based depth.

Delivered:
- `lib/core/theme/rivox_tokens.dart` (`RivoxSpace`, `RivoxRadius`, `RivoxSize`) and `rivox_colors.dart` (`RivoxColors` theme extension: success, warning, info).
- `lib/shared/design_system/`: `RivoxButton`, `RivoxIconButton`, `RivoxBadge`, `RivoxAlert`, `RivoxEmptyState`, `RivoxSkeleton`, `RivoxCardHeader`, plus the barrel `design_system.dart`.
- `test/design_system_lint_test.dart` with an allowlist that can only shrink.

## Consequences

- New UI uses tokens and variants; a raw colour or radius in a new file fails CI.
- The 178 raw colours and 84 radii that remain are recorded in `test/design_system_lint_allowlist.txt` and are removed as screens are migrated (migration table in `docs/DESIGN_SYSTEM.md` section 7).
- `PrimaryButton` is superseded by `RivoxButton` but stays until its callers move.
- The status palette is generated, not hand-picked: change the source colours and regenerate with Material's tonal palettes so contrast stays guaranteed.
