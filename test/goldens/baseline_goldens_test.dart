@Tags(['golden'])
library;

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ai_quiz_app/features/guidance/presentation/help_center_screen.dart';
import 'package:ai_quiz_app/features/legal/presentation/legal_document_screen.dart';

import '../ui_invariants/pump_screen.dart';

/// Phase 0 golden baseline on the current theme, captured before any theme
/// change (handoff section 11).
///
/// Goldens are authoritative only on Linux (the CI runner, pinned Flutter
/// version): text rasterisation differs slightly between hosts. On other hosts
/// they are skipped. To create or refresh them, run the `update-goldens`
/// workflow (`.github/workflows/update-goldens.yml`), which runs
/// `flutter test --tags golden --update-goldens` on Linux and uploads the
/// images as an artifact to commit.
final bool _authoritativeHost =
    Platform.isLinux || Platform.environment['RIVOX_GOLDENS_ANY_HOST'] == '1';

void main() {
  final screens = <String, Widget Function()>{
    'help_center': () => const HelpCenterScreen(),
    'legal_privacy': () => const LegalDocumentScreen(documentId: 'privacy'),
  };

  for (final entry in screens.entries) {
    for (final variant in ScreenVariant.matrix) {
      testWidgets(
        '${entry.key} $variant',
        (tester) async {
          final golden = 'baseline/${entry.key}/$variant.png';
          if (!autoUpdateGoldenFiles &&
              !File('test/goldens/$golden').existsSync()) {
            markTestSkipped(
              'No golden yet for $golden: run the update-goldens workflow.',
            );
            return;
          }
          await pumpScreen(
            tester,
            entry.value(),
            variant: variant,
            asyncWarmup: const Duration(milliseconds: 500),
          );
          await tester.pumpAndSettle();
          await expectLater(
            find.byType(MaterialApp),
            matchesGoldenFile(golden),
          );
        },
        skip: !_authoritativeHost,
      );
    }
  }
}
