import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ai_quiz_app/core/providers/theme_palette_provider.dart';
import 'package:ai_quiz_app/core/theme/app_theme.dart';
import 'package:ai_quiz_app/core/theme/rivox_colors.dart';
import 'package:ai_quiz_app/core/theme/rivox_palettes.dart';
import 'package:ai_quiz_app/core/theme/theme_palette_store.dart';
import 'package:ai_quiz_app/features/settings/presentation/palette_picker.dart';
import 'package:ai_quiz_app/l10n/app_localizations.dart';

import '../invariants.dart';
import '../pump_screen.dart';

double _contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final hi = la > lb ? la : lb;
  final lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

void main() {
  group('palette set', () {
    test('has the seven palettes in the spec, indigo first and default', () {
      expect(RivoxPalette.values.map((p) => p.id), [
        'indigo',
        'blue',
        'sky',
        'violet',
        'fuchsia',
        'teal',
        'graphite',
      ]);
      expect(RivoxPalette.defaultPalette, RivoxPalette.indigo);
    });

    test('ids are unique and stable', () {
      expect(
        RivoxPalette.values.map((p) => p.id).toSet().length,
        RivoxPalette.values.length,
      );
    });

    test('unknown, empty and null ids fall back to the default', () {
      expect(RivoxPalette.fromId('nope'), RivoxPalette.indigo);
      expect(RivoxPalette.fromId(''), RivoxPalette.indigo);
      expect(RivoxPalette.fromId(null), RivoxPalette.indigo);
      expect(RivoxPalette.fromId('teal'), RivoxPalette.teal);
    });

    test(
      'hues stay clear of the status colours (red, orange, yellow, green)',
      () {
        // Selection rule 1 in docs/designs/rivox_palette_picker.md: a primary
        // action must never be mistaken for an error, warning or success.
        for (final p in RivoxPalette.values) {
          if (p == RivoxPalette.graphite) {
            continue; // neutral: no hue to confuse
          }
          final hue = HSLColor.fromColor(p.seed).hue;
          // Error red ~27, warning ~62, success ~164 (Material HCT hues); in HSL
          // terms the excluded band is roughly 0 to 150 degrees.
          expect(
            hue,
            greaterThan(150),
            reason: '${p.id} seed hue $hue is in the status band',
          );
        }
      },
    );
  });

  group('palette distinctness and non-text contrast', () {
    test(
      'chromatic palettes are at least 12 degrees apart on the hue wheel',
      () {
        final hued = RivoxPalette.values
            .where((p) => p != RivoxPalette.graphite)
            .toList();
        for (var i = 0; i < hued.length; i++) {
          for (var j = i + 1; j < hued.length; j++) {
            final d =
                (HSLColor.fromColor(hued[i].seed).hue -
                        HSLColor.fromColor(hued[j].seed).hue)
                    .abs();
            expect(
              d > 180 ? 360 - d : d,
              greaterThanOrEqualTo(12),
              reason: '${hued[i].id} vs ${hued[j].id}',
            );
          }
        }
      },
    );

    test('hued palettes keep at least 10 degrees from the success green', () {
      for (final b in Brightness.values) {
        final success = HSLColor.fromColor(
          RivoxColors.forBrightness(b).success,
        ).hue;
        for (final p in RivoxPalette.values.where(
          (p) => p != RivoxPalette.graphite,
        )) {
          final d = (HSLColor.fromColor(p.seed).hue - success).abs();
          expect(
            d,
            greaterThanOrEqualTo(10),
            reason: '${p.id} vs success ${b.name}',
          );
        }
      }
    });

    test(
      'every palette: primary against surface is at least 3:1 in both modes (non-text)',
      () {
        for (final p in RivoxPalette.values) {
          for (final b in Brightness.values) {
            final s = p.scheme(b);
            expect(
              _contrast(s.primary, s.surface),
              greaterThanOrEqualTo(3.0),
              reason: '${p.id} ${b.name}',
            );
          }
        }
      },
    );

    test(
      'graphite builds and its containers are distinguishable from the surface',
      () {
        for (final b in Brightness.values) {
          final s = RivoxPalette.graphite.scheme(b);
          expect(
            _contrast(s.primaryContainer, s.surface),
            greaterThan(1.1),
            reason: b.name,
          );
        }
        expect(
          AppTheme.light(palette: RivoxPalette.graphite).colorScheme.brightness,
          Brightness.light,
        );
      },
    );
  });

  group('contrast for every palette in light and dark', () {
    for (final palette in RivoxPalette.values) {
      for (final brightness in Brightness.values) {
        final name = '${palette.id} ${brightness.name}';
        final s = palette.scheme(brightness);
        final pairs = <String, (Color, Color)>{
          'primary': (s.primary, s.onPrimary),
          'primaryContainer': (s.primaryContainer, s.onPrimaryContainer),
          'secondaryContainer': (s.secondaryContainer, s.onSecondaryContainer),
          'tertiaryContainer': (s.tertiaryContainer, s.onTertiaryContainer),
          'errorContainer': (s.errorContainer, s.onErrorContainer),
          'surface': (s.surface, s.onSurface),
          'surfaceVariant text': (s.surface, s.onSurfaceVariant),
          'card (surfaceContainerLow)': (s.surfaceContainerLow, s.onSurface),
          'card text variant': (s.surfaceContainerLow, s.onSurfaceVariant),
          'secondary': (s.secondary, s.onSecondary),
          'tertiary': (s.tertiary, s.onTertiary),
          'error': (s.error, s.onError),
          'inverse surface': (s.inverseSurface, s.onInverseSurface),
          'top bar': (AppTheme.barColor(s), AppTheme.onBarColor(s)),
        };
        for (final pair in pairs.entries) {
          test('$name ${pair.key} is at least 4.5:1', () {
            expect(
              _contrast(pair.value.$1, pair.value.$2),
              greaterThanOrEqualTo(4.5),
              reason: '$name ${pair.key}',
            );
          });
        }

        test(
          '$name hero card text on secondaryContainer is at least 4.5:1',
          () {
            expect(
              _contrast(s.secondaryContainer, s.onSecondaryContainer),
              greaterThanOrEqualTo(4.5),
            );
          },
        );

        test(
          '$name status colours stay readable as icons on the palette surface (3:1)',
          () {
            final status = RivoxColors.forBrightness(brightness);
            for (final c in [
              status.success,
              status.warning,
              status.info,
              s.error,
            ]) {
              expect(_contrast(c, s.surface), greaterThanOrEqualTo(3.0));
            }
          },
        );
      }
    }
  });

  group('AppTheme', () {
    test(
      'builds every palette in both modes with the seed hue in the containers',
      () {
        for (final p in RivoxPalette.values.where(
          (p) => p != RivoxPalette.graphite,
        )) {
          final light = AppTheme.light(palette: p);
          final dark = AppTheme.dark(palette: p);
          expect(light.colorScheme.brightness, Brightness.light);
          expect(dark.colorScheme.brightness, Brightness.dark);
          // The content variant keeps the seed hue in the containers (it may adjust
          // lightness for contrast), so the hues must agree closely.
          final seedHue = HSLColor.fromColor(p.seed).hue;
          final containerHue = HSLColor.fromColor(
            light.colorScheme.primaryContainer,
          ).hue;
          final diff = (seedHue - containerHue).abs();
          expect(
            diff > 180 ? 360 - diff : diff,
            lessThan(12),
            reason: "${p.id}: container hue $containerHue vs seed hue $seedHue",
          );
          expect(light.extension<RivoxColors>(), isNotNull);
        }
      },
    );

    test('palettes produce different colour schemes', () {
      final primaries = RivoxPalette.values
          .map((p) => AppTheme.light(palette: p).colorScheme.primary)
          .toSet();
      expect(primaries.length, RivoxPalette.values.length);
    });

    test('default palette is indigo', () {
      expect(
        AppTheme.light().colorScheme.primary,
        AppTheme.light(palette: RivoxPalette.indigo).colorScheme.primary,
      );
    });
  });

  group('persistence', () {
    late Directory dir;
    late Future<Directory> Function() original;

    setUp(() async {
      dir = await Directory.systemTemp.createTemp('palette_store_test');
      original = ThemePaletteStore.instance.directoryProvider;
      ThemePaletteStore.instance.directoryProvider = () async => dir;
      ThemePaletteStore.instance.resetForTest();
    });

    tearDown(() async {
      ThemePaletteStore.instance.directoryProvider = original;
      ThemePaletteStore.instance.resetForTest();
      await dir.delete(recursive: true);
    });

    test(
      'no file means the default (existing installs see no change)',
      () async {
        expect(await ThemePaletteStore.instance.load(), RivoxPalette.indigo);
      },
    );

    test('a saved choice survives a reload (app restart)', () async {
      await ThemePaletteStore.instance.save(RivoxPalette.violet);
      ThemePaletteStore.instance.resetForTest();
      expect(ThemePaletteStore.instance.current, RivoxPalette.indigo);
      expect(await ThemePaletteStore.instance.load(), RivoxPalette.violet);
    });

    test('a corrupt file falls back to the default without throwing', () async {
      File('${dir.path}/theme_palette.json').writeAsStringSync('{ not json');
      expect(await ThemePaletteStore.instance.load(), RivoxPalette.indigo);
    });

    test(
      'an unknown palette id in the file falls back to the default',
      () async {
        File(
          '${dir.path}/theme_palette.json',
        ).writeAsStringSync('{"palette":"chartreuse"}');
        expect(await ThemePaletteStore.instance.load(), RivoxPalette.indigo);
      },
    );

    test('a write failure keeps the in-memory choice', () async {
      ThemePaletteStore.instance.directoryProvider = () async =>
          Directory('${dir.path}/missing/deeper');
      await ThemePaletteStore.instance.save(RivoxPalette.fuchsia);
      expect(ThemePaletteStore.instance.current, RivoxPalette.fuchsia);
    });

    test('the notifier updates state and persists', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      expect(container.read(themePaletteProvider), RivoxPalette.indigo);
      await container
          .read(themePaletteProvider.notifier)
          .select(RivoxPalette.blue);
      expect(container.read(themePaletteProvider), RivoxPalette.blue);
      ThemePaletteStore.instance.resetForTest();
      expect(await ThemePaletteStore.instance.load(), RivoxPalette.blue);
    });
  });

  group('picker', () {
    testWidgets(
      'shows all seven swatches with names and marks the current one',
      (tester) async {
        final handle = tester.ensureSemantics();
        await pumpScreen(
          tester,
          const Scaffold(
            body: Padding(padding: EdgeInsets.all(16), child: PalettePicker()),
          ),
        );
        for (final name in [
          'Indigo',
          'Blue',
          'Sky',
          'Violet',
          'Fuchsia',
          'Teal',
          'Graphite',
        ]) {
          expect(find.text(name), findsOneWidget);
        }
        expect(find.text('Colour palette'), findsOneWidget);
        expect(find.byIcon(Icons.check_rounded), findsOneWidget);
        final indigo = tester.getSemantics(find.bySemanticsLabel('Indigo'));
        expect(indigo.flagsCollection.isSelected.toBoolOrNull(), isTrue);
        final blue = tester.getSemantics(find.bySemanticsLabel('Blue'));
        expect(blue.flagsCollection.isSelected.toBoolOrNull(), isFalse);
        handle.dispose();
      },
    );

    testWidgets('tapping a swatch recolours a MaterialApp built like app.dart', (
      tester,
    ) async {
      // No real file I/O inside a widget test (it never completes under the fake
      // clock): a failing directory makes the store skip the write.
      final original = ThemePaletteStore.instance.directoryProvider;
      ThemePaletteStore.instance.directoryProvider = () async =>
          throw const FileSystemException("no disk in widget tests");
      ThemePaletteStore.instance.resetForTest();
      addTearDown(() {
        ThemePaletteStore.instance.directoryProvider = original;
        ThemePaletteStore.instance.resetForTest();
      });

      Color? seenPrimary;
      await tester.pumpWidget(
        ProviderScope(
          child: Consumer(
            builder: (context, ref, _) {
              final palette = ref.watch(themePaletteProvider);
              return MaterialApp(
                theme: AppTheme.light(palette: palette),
                darkTheme: AppTheme.dark(palette: palette),
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
                home: Builder(
                  builder: (context) {
                    seenPrimary = Theme.of(context).colorScheme.primary;
                    return const Scaffold(body: PalettePicker());
                  },
                ),
              );
            },
          ),
        ),
      );
      await tester.pumpAndSettle();
      final before = seenPrimary;
      expect(
        before,
        AppTheme.light(palette: RivoxPalette.indigo).colorScheme.primary,
      );

      await tester.tap(find.text('Fuchsia'));
      await tester.pumpAndSettle();
      expect(
        seenPrimary,
        AppTheme.light(palette: RivoxPalette.fuchsia).colorScheme.primary,
      );
      expect(seenPrimary, isNot(before));
    });
  });

  group('picker accessibility and layout', () {
    for (final variant in ScreenVariant.matrix) {
      testWidgets('picker $variant', (tester) async {
        await pumpScreen(
          tester,
          const Scaffold(
            body: Padding(padding: EdgeInsets.all(16), child: PalettePicker()),
          ),
          variant: variant,
        );
        await tester.pumpAndSettle();
        await expectUiInvariants(
          tester,
          // Non-Ahem Arabic fallback glyphs on Windows anti-alias thin strokes,
          // tripping pixel-sampled textContrast on valid Material pairs.
          knownViolations: variant.isRtl && !Platform.isLinux
              ? const {UiRule.textContrast}
              : const {},
          label: 'palette picker $variant',
        );
      });
    }

    for (final palette in RivoxPalette.values) {
      for (final brightness in Brightness.values) {
        testWidgets(
          'picker under ${palette.id} ${brightness.name} has no layout exception',
          (tester) async {
            await pumpScreen(
              tester,
              const Scaffold(
                body: Padding(
                  padding: EdgeInsets.all(16),
                  child: PalettePicker(),
                ),
              ),
              variant: ScreenVariant(
                name: 'p',
                brightness: brightness,
                textScale: 2.0,
              ),
              theme: (b, code) => b == Brightness.light
                  ? AppTheme.light(languageCode: code, palette: palette)
                  : AppTheme.dark(languageCode: code, palette: palette),
            );
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull);
            await expectUiInvariants(
              tester,
              label: 'picker ${palette.id} ${brightness.name}',
            );
          },
        );
      }
    }
  });
}
