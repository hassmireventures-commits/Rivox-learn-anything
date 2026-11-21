import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Rules checked by [expectUiInvariants]. Names match the lint and register
/// vocabulary in the handoff (S7 labels, S8 targets, 6.9 contrast, 6.2 text
/// scale).
enum UiRule {
  /// Android 48x48dp minimum tap target (handoff S8, 6.9).
  tapTarget48,

  /// Every tappable element has a semantics label or tooltip (S7).
  labeledTapTargets,

  /// Text contrast meets WCAG AA (6.9). Flutter's guideline measures rendered
  /// pixels, so it is skipped for goldens-only runs on non-Linux hosts.
  textContrast,

  /// No framework exception or assertion during the frame: overflow at 200%
  /// text (6.2), and debug checks such as ink hidden behind a decorated box.
  noFrameworkException,
}

/// Checks the UI invariants on the currently pumped screen.
///
/// [knownViolations]: rules the current screen is known to break today.
/// Phase 0 records today's state; Track A and each migrated phase remove
/// entries. A rule listed here that no longer fails makes the test fail too,
/// so the list can only shrink (same ratchet as the lint allowlist).
Future<void> expectUiInvariants(
  WidgetTester tester, {
  Set<UiRule> knownViolations = const {},
  String? label,
}) async {
  final failures = <UiRule, String>{};

  final exception = tester.takeException();
  if (exception != null) {
    failures[UiRule.noFrameworkException] = '$exception';
  }

  final handle = tester.ensureSemantics();
  try {
    Future<void> check(UiRule rule, AccessibilityGuideline guideline) async {
      final result = await guideline.evaluate(tester);
      if (!result.passed) failures[rule] = result.reason ?? 'failed';
    }

    await check(UiRule.tapTarget48, androidTapTargetGuideline);
    await check(UiRule.labeledTapTargets, labeledTapTargetGuideline);
    await check(UiRule.textContrast, textContrastGuideline);
  } finally {
    handle.dispose();
  }

  // Record mode: print today's violations so a baseline can be written into
  // the test's knownViolations map. Used when a screen is first added
  // (implementation plan section 1.4); never in CI.
  if (Platform.environment['RIVOX_RECORD_INVARIANTS'] == '1') {
    final names = failures.keys.map((r) => 'UiRule.${r.name}').join(', ');
    // ignore: avoid_print
    print('RIVOX_KNOWN ${label ?? tester.testDescription} => {$names}');
    return;
  }

  final unexpected = failures.keys.toSet().difference(knownViolations);
  final fixed = knownViolations.difference(failures.keys.toSet());

  final buffer = StringBuffer();
  for (final rule in unexpected) {
    buffer.writeln('New violation ${rule.name}:\n${failures[rule]}');
  }
  for (final rule in fixed) {
    buffer.writeln(
      '${rule.name} now passes: remove it from knownViolations for this screen.',
    );
  }
  if (buffer.isNotEmpty) fail(buffer.toString());
}
