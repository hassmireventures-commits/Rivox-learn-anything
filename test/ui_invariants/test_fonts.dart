import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

/// Test-only fonts, loaded from `test/fonts/` so nothing is added to
/// `pubspec.yaml` and nothing ships in the APK (handoff section 11, Phase 0).
///
/// Two mechanisms:
/// 1. [FontLoader] registers plain families used by the theme directly:
///    `Roboto` (platform default), `MaterialIcons`, and the locale fallback
///    families from `LocaleFontStore.fallbackFamiliesFor` (`NotoSans`,
///    `NotoNaskhArabic`).
/// 2. The current theme builds its text theme with `GoogleFonts.poppins*`,
///    which fetches over HTTP at runtime. Tests have no network, so runtime
///    fetching is turned off and the Poppins files are served through a mock
///    `flutter/assets` channel that google_fonts resolves as bundled assets
///    (`<Family>-<Weight>.ttf`). Other asset keys fall through to the real
///    test asset directory (`build/unit_test_assets`).
abstract final class TestFonts {
  static const String _dir = 'test/fonts';
  static const String _assetPrefix = 'test_fonts/';
  static const String _unitTestAssets = 'build/unit_test_assets';

  /// google_fonts weight names, in weight order (w100..w900).
  static const List<String> _weightNames = [
    'Thin',
    'ExtraLight',
    'Light',
    'Regular',
    'Medium',
    'SemiBold',
    'Bold',
    'ExtraBold',
    'Black',
  ];

  /// Poppins weights present in `test/fonts/`; other weights alias to the
  /// nearest available file.
  static const Map<String, String> _poppinsFiles = {
    'Regular': 'Poppins-Regular.ttf',
    'Medium': 'Poppins-Medium.ttf',
    'SemiBold': 'Poppins-SemiBold.ttf',
    'Bold': 'Poppins-Bold.ttf',
    'ExtraBold': 'Poppins-ExtraBold.ttf',
  };

  static bool _familiesLoaded = false;
  static Map<String, String>? _assetToFile;
  static ByteData? _manifest;

  /// Call once per test file (from `flutter_test_config.dart`).
  static Future<void> load() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    installAssetShim();
    if (_familiesLoaded) return;
    _familiesLoaded = true;
    await _loadFamily('Roboto', [
      'Roboto-Regular.ttf',
      'Roboto-Medium.ttf',
      'Roboto-Bold.ttf',
    ]);
    // NotoSans is the last fallback for every locale; Roboto stands in for it
    // in tests (same Latin coverage, avoids another 600 KB file).
    await _loadFamily('NotoSans', ['Roboto-Regular.ttf', 'Roboto-Bold.ttf']);
    await _loadFamily('NotoNaskhArabic', ['NotoNaskhArabic.ttf']);
    await _loadFamily('MaterialIcons', ['MaterialIcons-Regular.otf']);
  }

  static Future<void> _loadFamily(String family, List<String> files) async {
    final loader = FontLoader(family);
    for (final f in files) {
      final bytes = File('$_dir/$f').readAsBytesSync();
      loader.addFont(Future.value(ByteData.sublistView(bytes)));
    }
    await loader.load();
  }

  static Map<String, String> _buildAssetMap() {
    final map = <String, String>{};
    for (var i = 0; i < _weightNames.length; i++) {
      final name = _weightNames[i];
      final file = _poppinsFiles[name] ?? _nearestPoppins(i);
      // google_fonts asks for `<Family>-<Weight>` and `<Family>-<Weight>Italic`
      // (`Italic` alone for w400 italic).
      map['${_assetPrefix}Poppins-$name.ttf'] = file;
      map['${_assetPrefix}Poppins-${name == 'Regular' ? '' : name}Italic.ttf'] =
          file;
    }
    return map;
  }

  static String _nearestPoppins(int weightIndex) {
    var best = 'Regular';
    var bestDistance = 99;
    for (var i = 0; i < _weightNames.length; i++) {
      if (!_poppinsFiles.containsKey(_weightNames[i])) continue;
      final d = (i - weightIndex).abs();
      if (d < bestDistance) {
        bestDistance = d;
        best = _weightNames[i];
      }
    }
    return _poppinsFiles[best]!;
  }

  /// Installs the mock `flutter/assets` handler. Safe to call repeatedly.
  static void installAssetShim() {
    // Cached futures from a previous test belong to that test's fake-async
    // zone and may never complete in the next one.
    rootBundle.clear();
    _assetToFile ??= _buildAssetMap();
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMessageHandler('flutter/assets', (
      ByteData? message,
    ) async {
      final key = Uri.decodeFull(
        const StringCodec().decodeMessage(message) ?? '',
      );
      final fontFile = _assetToFile![key];
      if (fontFile != null) {
        return ByteData.sublistView(File('$_dir/$fontFile').readAsBytesSync());
      }
      if (key == 'AssetManifest.bin') {
        return _manifest ??= _mergedManifest();
      }
      final real = File('$_unitTestAssets/$key');
      if (real.existsSync()) {
        return ByteData.sublistView(real.readAsBytesSync());
      }
      return null;
    });
  }

  static ByteData _mergedManifest() {
    const codec = StandardMessageCodec();
    final merged = <Object?, Object?>{};
    final real = File('$_unitTestAssets/AssetManifest.bin');
    if (real.existsSync()) {
      final decoded = codec.decodeMessage(
        ByteData.sublistView(real.readAsBytesSync()),
      );
      if (decoded is Map) merged.addAll(decoded);
    }
    for (final key in _assetToFile!.keys) {
      merged[key] = <Object?>[
        <Object?, Object?>{'asset': key},
      ];
    }
    return codec.encodeMessage(merged)!;
  }
}
