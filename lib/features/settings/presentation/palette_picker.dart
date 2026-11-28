import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/locale/app_localizations_ext.dart';
import '../../../core/providers/theme_palette_provider.dart';
import '../../../core/theme/rivox_palettes.dart';
import '../../../core/theme/rivox_tokens.dart';
import '../../../l10n/app_localizations.dart';

/// Settings control for the colour palette: a row of swatches that recolours
/// the whole app, in light and dark mode. Lives under the light, dark or system
/// theme control in the Appearance card.
class PalettePicker extends ConsumerWidget {
  const PalettePicker({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final selected = ref.watch(themePaletteProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.settingsPaletteTitle, style: theme.textTheme.titleSmall),
        const SizedBox(height: RivoxSpace.xs),
        Text(
          l10n.settingsPaletteHint,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: RivoxSpace.md),
        Wrap(
          spacing: RivoxSpace.sm,
          runSpacing: RivoxSpace.sm,
          children: [
            for (final palette in RivoxPalette.values)
              PaletteSwatch(
                palette: palette,
                label: paletteName(l10n, palette),
                selected: palette == selected,
                onTap: () =>
                    ref.read(themePaletteProvider.notifier).select(palette),
              ),
          ],
        ),
      ],
    );
  }
}

/// The localised display name of [palette].
String paletteName(AppLocalizations l10n, RivoxPalette palette) =>
    switch (palette) {
      RivoxPalette.indigo => l10n.paletteIndigo,
      RivoxPalette.blue => l10n.paletteBlue,
      RivoxPalette.sky => l10n.paletteSky,
      RivoxPalette.violet => l10n.paletteViolet,
      RivoxPalette.fuchsia => l10n.paletteFuchsia,
      RivoxPalette.teal => l10n.paletteTeal,
      RivoxPalette.graphite => l10n.paletteGraphite,
    };

/// One selectable palette: a circle in the palette's seed colour with its name
/// underneath. The whole cell is the tap target (at least 48dp), the selected
/// one shows a check and a ring, and the name means colour is never the only
/// signal.
class PaletteSwatch extends StatelessWidget {
  const PaletteSwatch({
    super.key,
    required this.palette,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final RivoxPalette palette;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // Draw the swatch in the colour the palette really produces for its primary
    // container (the content variant keeps the seed's hue), and use that same
    // palette's matching on-colour for the check, so contrast is guaranteed.
    final preview = palette.scheme(Brightness.light);
    final seed = preview.primaryContainer;

    final checkColor = preview.onPrimaryContainer;

    // Layout: a 48dp circle button (the only node a screen reader sees, labelled
    // with the palette name) with the visible name underneath. The name is
    // tappable too but excluded from semantics so it is not announced twice,
    // and so the circle's colour never sits inside the text's own node.
    return ConstrainedBox(
      constraints: const BoxConstraints(
        minWidth: RivoxSize.minTapTarget + RivoxSpace.lg,
      ),
      child: IntrinsicWidth(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Semantics(
              button: true,
              selected: selected,
              inMutuallyExclusiveGroup: true,
              label: label,
              excludeSemantics: true,
              onTap: onTap,
              child: InkResponse(
                onTap: onTap,
                radius: RivoxSize.minTapTarget / 2,
                child: SizedBox(
                  width: RivoxSize.minTapTarget,
                  height: RivoxSize.minTapTarget,
                  child: Center(
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: seed,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: selected
                              ? theme.colorScheme.onSurface
                              : Colors.transparent,
                          width: 3,
                        ),
                      ),
                      child: selected
                          ? Icon(
                              Icons.check_rounded,
                              size: 22,
                              color: checkColor,
                            )
                          : null,
                    ),
                  ),
                ),
              ),
            ),
            // The whole gesture area is excluded from semantics (a GestureDetector adds
            // its own tap node otherwise); the circle above is the accessible control.
            ExcludeSemantics(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onTap,
                child: Padding(
                  padding: const EdgeInsets.only(top: RivoxSpace.xs),
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: selected
                          ? theme.colorScheme.onSurface
                          : theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
