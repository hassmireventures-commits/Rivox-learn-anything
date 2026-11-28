import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';

import 'package:path_provider/path_provider.dart';

import 'rivox_palettes.dart';

/// Remembers the palette the user picked in Settings.
///
/// A small JSON file in the app documents directory, loaded in `main()` before
/// the first frame so the app never flashes the wrong colours. It is kept out
/// of the Isar settings schema on purpose: no migration, no code generation.
/// A missing or unreadable file means the default palette.
class ThemePaletteStore {
  ThemePaletteStore._();
  static final instance = ThemePaletteStore._();

  static const _fileName = 'theme_palette.json';

  /// Resets the in-memory value. For tests.
  @visibleForTesting
  void resetForTest() => _current = RivoxPalette.defaultPalette;

  RivoxPalette _current = RivoxPalette.defaultPalette;

  /// The palette loaded at startup, or the one last saved.
  RivoxPalette get current => _current;

  /// Where the file lives. Tests point this at a temp directory.
  @visibleForTesting
  Future<Directory> Function() directoryProvider =
      getApplicationDocumentsDirectory;

  Future<File> _file() async {
    final dir = await directoryProvider();
    return File('${dir.path}/$_fileName');
  }

  Future<RivoxPalette> load() async {
    try {
      final file = await _file();
      if (file.existsSync()) {
        final json = jsonDecode(await file.readAsString());
        if (json is Map<String, dynamic>) {
          _current = RivoxPalette.fromId(json['palette'] as String?);
        }
      }
    } catch (_) {
      _current = RivoxPalette.defaultPalette;
    }
    return _current;
  }

  /// Saves [palette]. The in-memory value changes first, so a failed write
  /// never leaves the running app disagreeing with what the user chose.
  Future<void> save(RivoxPalette palette) {
    _current = palette;
    // Writes run one after another, so two quick choices cannot finish out of
    // order and leave the file holding the older one.
    return _pending = _pending.then((_) => _write(palette));
  }

  Future<void> _pending = Future<void>.value();

  /// Writes to a temporary file and renames it over the real one, so a crash
  /// mid-write never leaves a half-written file.
  Future<void> _write(RivoxPalette palette) async {
    try {
      final file = await _file();
      final tmp = File('${file.path}.tmp');
      await tmp.writeAsString(jsonEncode({'palette': palette.id}), flush: true);
      await tmp.rename(file.path);
    } catch (_) {}
  }
}
