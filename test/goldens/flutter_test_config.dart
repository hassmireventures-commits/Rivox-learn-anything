import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import '../ui_invariants/test_fonts.dart';

/// Runs before every test file in this folder (Flutter test convention).
///
/// Loads the test fonts from `test/fonts/` (handoff section 11, Phase 0) so
/// screens render real glyphs instead of Ahem boxes, with no `pubspec.yaml`
/// entry and nothing added to the APK.
///
/// Scoped to the harness folders (`test/ui_invariants/`, `test/goldens/`)
/// rather than `test/`: initialising the widget test binding replaces HTTP
/// with a stub, which would break the existing live-probe tests.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  await TestFonts.load();
  setUp(TestFonts.installAssetShim);
  await testMain();
}
