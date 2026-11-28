import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../theme/rivox_palettes.dart';
import '../theme/theme_palette_store.dart';

/// The colour palette chosen in Settings. `AiQuizApp` watches this next to the
/// light, dark or system theme mode and rebuilds both themes when it changes.
class ThemePaletteNotifier extends Notifier<RivoxPalette> {
  @override
  RivoxPalette build() => ThemePaletteStore.instance.current;

  Future<void> select(RivoxPalette palette) async {
    if (palette == state) return;
    state = palette;
    await ThemePaletteStore.instance.save(palette);
  }
}

final themePaletteProvider =
    NotifierProvider<ThemePaletteNotifier, RivoxPalette>(
      ThemePaletteNotifier.new,
    );
