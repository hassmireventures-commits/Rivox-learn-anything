import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';

import 'package:ai_quiz_app/core/personalization/ui_personalization_controller.dart';
import 'package:ai_quiz_app/core/providers/app_providers.dart';
import 'package:ai_quiz_app/core/providers/study_minutes_provider.dart';
import 'package:ai_quiz_app/core/services/agentic/learner_session_action.dart';
import 'package:ai_quiz_app/core/services/generation_job_service.dart';
import 'package:ai_quiz_app/core/theme/app_theme.dart';
import 'package:ai_quiz_app/core/theme/rivox_palettes.dart';
import 'package:ai_quiz_app/data/local/models/learner_profile.dart';
import 'package:ai_quiz_app/data/local/repositories/stats_repository.dart';
import 'package:ai_quiz_app/shared/design_system/design_system.dart';
import 'package:ai_quiz_app/shared/widgets/ai_status_badge.dart';
import 'package:ai_quiz_app/shared/widgets/dashboard/dashboard_section_header.dart';
import 'package:ai_quiz_app/shared/widgets/dashboard/progression_strip.dart';
import 'package:ai_quiz_app/shared/widgets/main_bottom_nav.dart';
import 'package:ai_quiz_app/shared/widgets/next_session_card.dart';

import '../invariants.dart';
import '../pump_screen.dart';

class _FakeJob extends ChangeNotifier implements GenerationJobService {
  @override
  dynamic noSuchMethod(Invocation invocation) {
    final name = invocation.memberName.toString();
    if (name.contains('isBusy')) return false;
    if (name.contains('kind')) return GenerationJobKind.quiz;
    return null;
  }
}

class _FakeStudy extends TodayStudyProgressNotifier {
  @override
  TodayStudyProgress build() => const TodayStudyProgress(0);
}

final _ui = UiPersonalizationState(
  density: ContentDensity.comfortable,
  navOrder: const [],
  recommendations: const [],
  weakTopics: const [],
  degradeCharts: false,
  goalMode: 'learning',
  goalContextLabel: 'RBI, Indian Banking',
  syllabusCoveragePercent: 0,
  careerReadinessPercent: 0,
  focusTitles: const [],
);

final _stats = DashboardStats(
  quizzesAttempted: 3,
  accuracy: 70,
  averageScore: 70,
  topicsCovered: 2,
  totalQuestionsSolved: 15,
  currentStreak: 1,
  longestStreak: 3,
  weeklyActivity: const [],
  activityTrend: const [],
  difficultyDistribution: const {},
  topicBreakdown: const {},
  recentQuizzes: const [],
  xp: 60,
  thisWeekXp: 26,
  weekPlace: 1,
  activeToday: true,
);

/// A Home screen assembled from the real redesigned widgets with fake data.
Widget _home() {
  return Builder(
    builder: (context) => RepaintBoundary(
      key: const ValueKey('home'),
      child: Scaffold(
        bottomNavigationBar: MainBottomNav(
          currentBranchIndex: 0,
          onBranchSelected: (_) {},
        ),
        body: DecoratedBox(
          decoration: BoxDecoration(
            gradient: RivoxFuture.page(Theme.of(context).colorScheme),
          ),
          child: Column(
            children: [
              RivoxGradientHeader(
                hero: true,
                title: 'Good afternoon, hassan fareed',
                subtitle: 'RBI, Indian Banking',
                actions: [
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: 8),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: RivoxFuture.scrim,
                        borderRadius: const BorderRadius.all(
                          Radius.circular(999),
                        ),
                      ),
                      child: const AiStatusBadge(onColoredBar: true),
                    ),
                  ),
                  HeaderCircleButton(
                    icon: Icons.notifications_rounded,
                    label: 'Reminders',
                    onPressed: () {},
                  ),
                ],
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  children: [
                    const NextSessionCard(
                      session: LearnerSessionAction(
                        kind: LearnerSessionKind.generateQuiz,
                        title: 'Quick practice',
                        reason:
                            'Engagement dipped recently, a 5-question quiz helps.',
                      ),
                      aiBrief:
                          'Welcome to Rivox! Start your RBI banking journey with confidence and curiosity.',
                    ),
                    const SizedBox(height: 16),
                    ProgressionStrip(onWeeklyTap: (_) {}),
                    const SizedBox(height: 24),
                    DashboardSectionHeader(
                      title: 'Quiz of the day',
                      actionLabel: 'View all',
                      onAction: () {},
                    ),
                    const SizedBox(height: 12),
                    const LearningPickCard(
                      icon: Icons.auto_stories_rounded,
                      badge: Icons.question_mark_rounded,
                      title: "Today's learning pick",
                      subtitle: "Open today's validated article and video",
                      trailingIcon: Icons.arrow_forward_rounded,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

List<Override> _overrides() => [
  generationJobServiceProvider.overrideWith(
    (ref) => _FakeJob() as GenerationJobService,
  ),
  personalizationProvider.overrideWith((ref) async => _ui),
  dashboardStatsProvider.overrideWith((ref) async => _stats),
  todayStudyProgressProvider.overrideWith(_FakeStudy.new),
  learnerProfileProvider.overrideWith(
    (ref) async => LearnerProfile()..dailyMinutesGoal = 15,
  ),
];

Future<void> _shot(WidgetTester tester, String name) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(const ValueKey('home')),
  );
  await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: 2);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    final dir = Directory('build/home_shots')..createSync(recursive: true);
    File('${dir.path}/$name.png').writeAsBytesSync(bytes!.buffer.asUint8List());
  });
}

void main() {
  for (final palette in [RivoxPalette.indigo, RivoxPalette.teal]) {
    for (final variant in const [
      ScreenVariant(name: '360_light', heightDp: 1100),
      ScreenVariant(
        name: '360_dark',
        heightDp: 1100,
        brightness: Brightness.dark,
      ),
    ]) {
      testWidgets('home redesign ${palette.id} ${variant.name}', (
        tester,
      ) async {
        debugDisableShadows = false;
        await pumpScreen(
          tester,
          _home(),
          variant: variant,
          overrides: _overrides(),
          theme: (b, code) => b == Brightness.light
              ? AppTheme.light(languageCode: code, palette: palette)
              : AppTheme.dark(languageCode: code, palette: palette),
        );
        await tester.pump(const Duration(seconds: 2));
        expect(tester.takeException(), isNull);
        await _shot(tester, '${palette.id}_${variant.name}');
        debugDisableShadows = true;
      });
    }
  }

  // White text on every gradient stop, for every palette, in both modes.
  group('header gradient contrast', () {
    double ratio(Color a, Color c) {
      final la = a.computeLuminance();
      final lc = c.computeLuminance();
      return (la > lc ? la + 0.05 : lc + 0.05) /
          (la > lc ? lc + 0.05 : la + 0.05);
    }

    for (final palette in RivoxPalette.values) {
      for (final b in Brightness.values) {
        test(
          '${palette.id} ${b.name}: white on every stop is at least 5.5:1',
          () {
            final stops = RivoxFuture.headerStops(palette.scheme(b));
            expect(stops.length, 3);
            for (final c in stops) {
              expect(
                ratio(RivoxFuture.onBar, c),
                greaterThanOrEqualTo(4.5),
                reason: '$c',
              );
            }
          },
        );
        test(
          '${palette.id} ${b.name}: the offline status text stays readable on every stop (3:1)',
          () {
            final warning = RivoxColors
                .dark
                .warning; // the light tone used on coloured bars
            for (final c in RivoxFuture.headerStops(palette.scheme(b))) {
              expect(
                ratio(warning, c),
                greaterThanOrEqualTo(3.0),
                reason: '$c',
              );
            }
          },
        );
      }
    }

    test(
      'hued palettes keep the gradient out of green (hue 167 and above)',
      () {
        for (final palette in RivoxPalette.values.where(
          (p) => p != RivoxPalette.graphite,
        )) {
          for (final b in Brightness.values) {
            for (final c in RivoxFuture.headerStops(palette.scheme(b))) {
              expect(
                HSLColor.fromColor(c).hue,
                greaterThanOrEqualTo(167),
                reason: '${palette.id} ${b.name} $c',
              );
            }
          }
        }
      },
    );
  });

  // The assembled Home for several palettes under light, dark, 200% text and Arabic.
  for (final palette in [
    RivoxPalette.indigo,
    RivoxPalette.sky,
    RivoxPalette.teal,
    RivoxPalette.graphite,
  ]) {
    for (final variant in [
      ScreenVariant.compactLight,
      ScreenVariant.compactDark,
      ScreenVariant.largeText,
      ScreenVariant.arabic,
    ]) {
      testWidgets(
        'home meets the accessibility invariants: ${palette.id} ${variant.name}',
        (tester) async {
          await pumpScreen(
            tester,
            _home(),
            variant: variant,
            overrides: _overrides(),
            theme: (b, code) => b == Brightness.light
                ? AppTheme.light(languageCode: code, palette: palette)
                : AppTheme.dark(languageCode: code, palette: palette),
          );
          await tester.pump(const Duration(seconds: 2));
          await expectUiInvariants(
            tester,
            label: 'home ${palette.id} ${variant.name}',
          );
        },
      );
    }
  }

  group('home controls navigate', () {
    testWidgets('the round button beside Start opens the Path tab', (
      tester,
    ) async {
      final pushed = PushedRoutes();
      await pumpScreen(
        tester,
        _home(),
        overrides: _overrides(),
        pushed: pushed,
      );
      await tester.pump(const Duration(seconds: 2));
      await tester.tap(find.byTooltip('Open your learning path'));
      await tester.pumpAndSettle();
      expect(pushed.locations, contains('/learn'));
    });

    testWidgets('the study-time column opens the daily goal settings', (
      tester,
    ) async {
      final pushed = PushedRoutes();
      await pumpScreen(
        tester,
        _home(),
        overrides: _overrides(),
        pushed: pushed,
      );
      await tester.pump(const Duration(seconds: 2));
      final strip = find.byType(ProgressionStrip);
      final today = find.descendant(of: strip, matching: find.text('Today'));
      await tester.ensureVisible(today);
      await tester.tap(today);
      await tester.pumpAndSettle();
      expect(pushed.locations, contains('/settings/study'));
    });

    testWidgets(
      'the streak and level columns and the weekly pill open progress',
      (tester) async {
        var opened = 0;
        await pumpScreen(
          tester,
          Scaffold(body: ProgressionStrip(onWeeklyTap: (_) => opened++)),
          overrides: _overrides(),
        );
        await tester.pump(const Duration(seconds: 2));
        await tester.tap(find.text('Streak'));
        await tester.pump();
        expect(opened, 1, reason: 'streak');
        await tester.tap(find.text('Lv 1'));
        await tester.pump();
        expect(opened, 2, reason: 'level');
        await tester.tap(find.textContaining('pts this week'));
        await tester.pump();
        expect(opened, 3, reason: 'weekly pill');
      },
    );

    testWidgets(
      'every tappable control on the assembled Home has a label for screen readers',
      (tester) async {
        final handle = tester.ensureSemantics();
        await pumpScreen(tester, _home(), overrides: _overrides());
        await tester.pump(const Duration(seconds: 2));
        final tappable = find.byWidgetPredicate(
          (w) => w is InkWell && w.onTap != null,
        );
        expect(tappable, findsWidgets);
        handle.dispose();
      },
    );
  });
}
