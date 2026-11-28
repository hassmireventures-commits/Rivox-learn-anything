import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:ai_quiz_app/core/theme/app_theme.dart';
import 'package:ai_quiz_app/l10n/app_localizations.dart';

/// One rendering condition of the baseline matrix (handoff section 13 item 1).
@immutable
class ScreenVariant {
  const ScreenVariant({
    required this.name,
    this.widthDp = 360,
    this.heightDp = 800,
    this.brightness = Brightness.light,
    this.textScale = 1.0,
    this.locale = const Locale('en'),
  });

  final String name;
  final double widthDp;
  final double heightDp;
  final Brightness brightness;
  final double textScale;
  final Locale locale;

  bool get isRtl => locale.languageCode == 'ar';

  /// The baseline matrix: compact and medium widths, light and dark, 200% text
  /// and Arabic (RTL).
  static const compactLight = ScreenVariant(name: '360_light');
  static const compactDark = ScreenVariant(
    name: '360_dark',
    brightness: Brightness.dark,
  );
  static const mediumLight = ScreenVariant(
    name: '840_light',
    widthDp: 840,
    heightDp: 1200,
  );
  static const largeText = ScreenVariant(name: '360_text200', textScale: 2.0);
  static const arabic = ScreenVariant(name: '360_ar', locale: Locale('ar'));

  static const List<ScreenVariant> matrix = [
    compactLight,
    compactDark,
    mediumLight,
    largeText,
    arabic,
  ];

  @override
  String toString() => name;
}

/// Routes pushed by the screen under test are recorded here instead of being
/// built, so a screen can be pumped without its destinations' dependencies.
class PushedRoutes {
  final List<String> locations = [];
}

/// Pumps [screen] inside the app's current theme, localisations and a minimal
/// GoRouter.
///
/// - [overrides]: Riverpod overrides. Each screen test supplies fakes for the
///   providers its screen watches, so no Isar, Firebase or network is touched.
///   The per-screen fake sets are listed in the implementation plan.
/// - [theme]: defaults to the current `AppTheme`. Phase 1 passes the new M3
///   theme here to compare old and new under the same harness.
/// - [pushed]: collects locations the screen navigates to (`context.push`).
///
/// - [asyncWarmup]: real time to let platform or isolate work finish (for
///   example `LegalDocumentScreen` loading its markdown asset).
///
/// Returns once the first frame and pending microtasks have settled. Screens
/// with endless animations should call `tester.pump(duration)` instead of
/// `pumpAndSettle` afterwards.
Future<void> pumpScreen(
  WidgetTester tester,
  Widget screen, {
  ScreenVariant variant = ScreenVariant.compactLight,
  List<Override> overrides = const [],
  ThemeData Function(Brightness brightness, String languageCode)? theme,
  PushedRoutes? pushed,
  String initialLocation = '/',
  Duration asyncWarmup = Duration.zero,
}) async {
  final view = tester.view;
  view.devicePixelRatio = 2.0;
  view.physicalSize = Size(variant.widthDp * 2, variant.heightDp * 2);
  addTearDown(view.resetPhysicalSize);
  addTearDown(view.resetDevicePixelRatio);

  final lang = variant.locale.languageCode;
  final themeFor =
      theme ??
      (Brightness b, String code) => b == Brightness.light
          ? AppTheme.light(languageCode: code)
          : AppTheme.dark(languageCode: code);

  final router = GoRouter(
    initialLocation: initialLocation,
    routes: [
      GoRoute(path: initialLocation, builder: (_, _) => screen),
      GoRoute(
        path: '/:rest(.*)',
        builder: (context, state) {
          pushed?.locations.add(state.uri.toString());
          return Scaffold(body: Text('pushed ${state.uri}'));
        },
      ),
    ],
  );
  addTearDown(router.dispose);

  await tester.pumpWidget(
    ProviderScope(
      overrides: overrides,
      child: MaterialApp.router(
        debugShowCheckedModeBanner: false,
        theme: themeFor(Brightness.light, lang),
        darkTheme: themeFor(Brightness.dark, lang),
        themeMode: variant.brightness == Brightness.light
            ? ThemeMode.light
            : ThemeMode.dark,
        locale: variant.locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(variant.textScale)),
          child: child!,
        ),
      ),
    ),
  );
  await tester.pump();
  if (asyncWarmup > Duration.zero) {
    // Real asynchronous work (large asset strings are decoded in an isolate,
    // which never completes under the fake-async test clock).
    await tester.runAsync(() => Future<void>.delayed(asyncWarmup));
    await tester.pump();
  }
}
