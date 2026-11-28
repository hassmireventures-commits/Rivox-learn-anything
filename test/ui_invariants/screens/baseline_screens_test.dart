import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ai_quiz_app/features/guidance/presentation/help_center_screen.dart';
import 'package:ai_quiz_app/features/legal/presentation/legal_document_screen.dart';

import '../invariants.dart';
import '../pump_screen.dart';

/// Phase 0 invariant baseline (handoff section 11): the first screens pumped
/// through the harness on the current theme. `knownViolations` records today's
/// state per screen and variant; the list may only shrink.
///
/// Screens needing provider fakes are added per phase as listed in
/// `docs/designs/rivox_m3_implementation_plan.md` section 2.
void main() {
  final cases =
      <
        String,
        ({
          Widget Function() build,
          Duration warmup,
          Map<String, Set<UiRule>> known,
        })
      >{
        'help_center': (
          build: () => const HelpCenterScreen(),
          warmup: Duration.zero,
          // Was recorded on the old theme with ink hidden behind AppCard's coloured
          // box and 4.03:1 chips. The Material 3 theme (tonal AppCard, scheme chips)
          // fixed both, so no violations remain.
          known: const {},
        ),
        'legal_privacy': (
          build: () => const LegalDocumentScreen(documentId: 'privacy'),
          warmup: const Duration(milliseconds: 500),
          // "Last updated" used a fixed grey at 4.28:1; it now uses onSurfaceVariant.
          known: const {},
        ),
      };

  for (final entry in cases.entries) {
    group(entry.key, () {
      for (final variant in ScreenVariant.matrix) {
        testWidgets('invariants $variant', (tester) async {
          await pumpScreen(
            tester,
            entry.value.build(),
            variant: variant,
            asyncWarmup: entry.value.warmup,
          );
          await tester.pumpAndSettle();
          await expectUiInvariants(
            tester,
            knownViolations: entry.value.known[variant.name] ?? const {},
            label: "${entry.key} $variant",
          );
        });
      }
    });
  }
}
