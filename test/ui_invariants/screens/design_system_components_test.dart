import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ai_quiz_app/core/theme/app_theme.dart';
import 'package:ai_quiz_app/shared/design_system/design_system.dart';

import '../invariants.dart';
import '../pump_screen.dart';

double _contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final hi = la > lb ? la : lb;
  final lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

/// One page that uses every component in every variant.
Widget _gallery({VoidCallback? onTap}) {
  return Scaffold(
    body: ListView(
      padding: const EdgeInsets.all(RivoxSpace.lg),
      children: [
        for (final v in RivoxButtonVariant.values) ...[
          RivoxButton(
            label: 'Button ${v.name}',
            variant: v,
            icon: Icons.add,
            onPressed: onTap,
          ),
          const SizedBox(height: RivoxSpace.sm),
        ],
        RivoxButton(label: 'Small', size: RivoxButtonSize.sm, onPressed: onTap),
        const SizedBox(height: RivoxSpace.sm),
        RivoxButton(
          label: 'Large',
          size: RivoxButtonSize.lg,
          expand: true,
          onPressed: onTap,
        ),
        const SizedBox(height: RivoxSpace.sm),
        RivoxButton(label: 'Saving', loading: true, onPressed: onTap),
        const SizedBox(height: RivoxSpace.sm),
        Row(
          children: [
            for (final v in RivoxIconButtonVariant.values)
              RivoxIconButton(
                icon: Icons.bookmark_border_rounded,
                tooltip: 'Save ${v.name}',
                variant: v,
                onPressed: onTap,
              ),
          ],
        ),
        const SizedBox(height: RivoxSpace.md),
        Wrap(
          spacing: RivoxSpace.sm,
          runSpacing: RivoxSpace.sm,
          children: [
            for (final v in RivoxBadgeVariant.values)
              RivoxBadge('Badge ${v.name}', variant: v),
          ],
        ),
        const SizedBox(height: RivoxSpace.md),
        for (final v in RivoxAlertVariant.values) ...[
          RivoxAlert(
            variant: v,
            title: 'Alert ${v.name}',
            description: 'Something you should know about.',
            action: RivoxButton(
              label: 'Fix',
              variant: RivoxButtonVariant.text,
              size: RivoxButtonSize.sm,
              onPressed: onTap,
            ),
          ),
          const SizedBox(height: RivoxSpace.sm),
        ],
        const AppCard(
          child: RivoxCardHeader(
            leading: TonalIcon(Icons.flag_rounded),
            title: 'Card title',
            description: 'Card description',
          ),
        ),
        const SizedBox(height: RivoxSpace.md),
        const Row(
          children: [
            RivoxSkeleton.circle(size: 40),
            SizedBox(width: RivoxSpace.md),
            Expanded(child: RivoxSkeleton(height: 16)),
          ],
        ),
        SizedBox(
          height: 320,
          child: RivoxEmptyState(
            icon: Icons.folder_open_rounded,
            title: 'No projects yet',
            description: 'Create one to get started.',
            action: RivoxButton(
              label: 'Create',
              variant: RivoxButtonVariant.tonal,
              onPressed: onTap,
            ),
          ),
        ),
      ],
    ),
  );
}

void main() {
  group('RivoxColors contrast', () {
    for (final entry in {
      'light': RivoxColors.light,
      'dark': RivoxColors.dark,
    }.entries) {
      final c = entry.value;
      final pairs = {
        'success': (c.success, c.onSuccess),
        'successContainer': (c.successContainer, c.onSuccessContainer),
        'warning': (c.warning, c.onWarning),
        'warningContainer': (c.warningContainer, c.onWarningContainer),
        'info': (c.info, c.onInfo),
        'infoContainer': (c.infoContainer, c.onInfoContainer),
      };
      for (final p in pairs.entries) {
        test('${entry.key} ${p.key} meets WCAG AA (4.5:1)', () {
          expect(_contrast(p.value.$1, p.value.$2), greaterThanOrEqualTo(4.5));
        });
      }
    }

    test('lerp blends and copyWith overrides', () {
      final mid = RivoxColors.light.lerp(RivoxColors.dark, 0.5);
      expect(
        mid.success,
        Color.lerp(RivoxColors.light.success, RivoxColors.dark.success, 0.5),
      );
      expect(
        RivoxColors.light.copyWith(success: Colors.red).success,
        Colors.red,
      );
      expect(
        RivoxColors.light.copyWith(success: Colors.red).info,
        RivoxColors.light.info,
      );
    });
  });

  group('tokens', () {
    test('radii derive from one base', () {
      expect(RivoxRadius.md, RivoxRadius.base);
      expect(RivoxRadius.sm, RivoxRadius.base - 4);
      expect(RivoxRadius.lg, RivoxRadius.base + 4);
      expect(RivoxRadius.xl, RivoxRadius.base + 16);
    });

    test('spacing is on the 4dp grid', () {
      for (final s in [
        RivoxSpace.xs,
        RivoxSpace.sm,
        RivoxSpace.md,
        RivoxSpace.lg,
        RivoxSpace.xl,
        RivoxSpace.xxl,
        RivoxSpace.xxxl,
      ]) {
        expect(s % 4, 0);
      }
    });
  });

  group('components', () {
    testWidgets('RivoxButton fires onPressed and ellipsizes to one line', (
      tester,
    ) async {
      var taps = 0;
      await pumpScreen(
        tester,
        Scaffold(
          body: Center(
            child: SizedBox(
              width: 120,
              child: RivoxButton(
                label: 'A very long button label that cannot fit',
                icon: Icons.open_in_new_rounded,
                onPressed: () => taps++,
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.byType(FilledButton));
      expect(taps, 1);
      final text = tester.widget<Text>(find.textContaining('A very long'));
      expect(text.maxLines, 1);
      expect(tester.takeException(), isNull);
    });

    testWidgets('RivoxButton loading disables the button and shows a spinner', (
      tester,
    ) async {
      var taps = 0;
      await pumpScreen(
        tester,
        Scaffold(
          body: Center(
            child: RivoxButton(
              label: 'Saving',
              loading: true,
              onPressed: () => taps++,
            ),
          ),
        ),
      );
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      await tester.tap(find.byType(FilledButton), warnIfMissed: false);
      expect(taps, 0);
    });

    testWidgets('RivoxButton expand fills the width', (tester) async {
      await pumpScreen(
        tester,
        Scaffold(
          body: Column(
            children: [
              RivoxButton(label: 'Wide', expand: true, onPressed: () {}),
            ],
          ),
        ),
      );
      final size = tester.getSize(find.byType(FilledButton));
      expect(size.width, tester.getSize(find.byType(Scaffold)).width);
    });

    testWidgets('RivoxButton sizes set the visual height', (tester) async {
      await pumpScreen(
        tester,
        Scaffold(
          body: Column(
            children: [
              for (final s in RivoxButtonSize.values)
                RivoxButton(label: 'x', size: s, onPressed: () {}),
            ],
          ),
        ),
      );
      final heights = tester
          .widgetList<FilledButton>(find.byType(FilledButton))
          .map((b) => b.style!.minimumSize!.resolve({})!.height)
          .toList();
      expect(heights, [
        RivoxSize.controlSm,
        RivoxSize.controlMd,
        RivoxSize.controlLg,
      ]);
    });

    testWidgets('RivoxIconButton exposes its tooltip as the accessible name', (
      tester,
    ) async {
      await pumpScreen(
        tester,
        Scaffold(
          body: Center(
            child: RivoxIconButton(
              icon: Icons.bookmark_border_rounded,
              tooltip: 'Save article',
              onPressed: () {},
            ),
          ),
        ),
      );
      expect(find.byTooltip('Save article'), findsOneWidget);
    });

    testWidgets(
      'RivoxAlert announces warnings and errors but not neutral notes',
      (tester) async {
        final handle = tester.ensureSemantics();
        await pumpScreen(
          tester,
          Scaffold(
            body: Column(
              children: const [
                RivoxAlert(
                  variant: RivoxAlertVariant.warning,
                  title: 'Careful',
                ),
                RivoxAlert(variant: RivoxAlertVariant.neutral, title: 'FYI'),
              ],
            ),
          ),
        );
        expect(
          tester.getSemantics(find.text('Careful')).label,
          contains('Careful'),
        );
        final live = find.byWidgetPredicate(
          (w) => w is Semantics && w.properties.liveRegion == true,
        );
        expect(live, findsOneWidget);
        handle.dispose();
      },
    );

    testWidgets('RivoxEmptyState shows title, description and action', (
      tester,
    ) async {
      await pumpScreen(
        tester,
        Scaffold(
          body: RivoxEmptyState(
            icon: Icons.inbox_rounded,
            title: 'Nothing here',
            description: 'Add something',
            action: RivoxButton(label: 'Add', onPressed: () {}),
          ),
        ),
      );
      expect(find.text('Nothing here'), findsOneWidget);
      expect(find.text('Add something'), findsOneWidget);
      expect(find.text('Add'), findsOneWidget);
    });

    testWidgets('RivoxSkeleton holds still when animations are disabled', (
      tester,
    ) async {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: MaterialApp(
            theme: AppTheme.light(),
            home: const Scaffold(body: RivoxSkeleton(width: 100)),
          ),
        ),
      );
      // Would never settle if the pulse were running.
      await tester.pumpAndSettle();
    });

    testWidgets('theme registers the status colours', (tester) async {
      late RivoxColors seen;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark(),
          home: Builder(
            builder: (context) {
              seen = context.rivoxColors;
              return const SizedBox();
            },
          ),
        ),
      );
      expect(seen.success, RivoxColors.dark.success);
      // Registered on the theme itself, not just the fallback in the context getter.
      expect(AppTheme.dark().extension<RivoxColors>(), isNotNull);
      expect(
        AppTheme.light().extension<RivoxColors>()!.success,
        RivoxColors.light.success,
      );
    });
  });

  group('accessibility invariants on a page using every component', () {
    for (final variant in ScreenVariant.matrix) {
      testWidgets('gallery $variant', (tester) async {
        await pumpScreen(tester, _gallery(onTap: () {}), variant: variant);
        // The skeleton and spinner animate forever, so pump a fixed time.
        await tester.pump(const Duration(milliseconds: 300));
        await expectUiInvariants(tester, label: 'design_system $variant');
      });
    }
  });
}
