import 'package:ai_quiz_app/features/library/presentation/camera_scan_screen.dart';
import 'package:ai_quiz_app/features/library/presentation/scan_to_quiz_contract.dart';
import 'package:ai_quiz_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _wrapWithL10n(Widget child) {
  return MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: child,
  );
}

void main() {
  group('ScanToQuizContract', () {
    test('encodes and decodes quiz-prefixed scan results', () {
      final encoded = ScanToQuizContract.encodeQuizResult('  Photosynthesis notes  ');
      expect(encoded, 'quiz:Photosynthesis notes');
      expect(ScanToQuizContract.decodeQuizResult(encoded), 'Photosynthesis notes');
      expect(ScanToQuizContract.decodeQuizResult('Plain library text'), isNull);
      expect(ScanToQuizContract.decodeQuizResult('image:/tmp/a.jpg'), isNull);
      expect(ScanToQuizContract.decodeQuizResult('quiz:   '), isNull);
    });

    test('derives concise topic from OCR text locally', () {
      const sample = '''
Page 12
12345
# Light Dependent Reactions of Photosynthesis
Chlorophyll absorbs photons in the thylakoid membrane.
''';
      expect(
        ScanToQuizContract.deriveTopicFromText(sample),
        'Light Dependent Reactions of Photosynthesis',
      );
    });

    test('truncates long headings on word boundary and falls back on symbols', () {
      const longHeading =
          'Understanding Macroeconomic Fiscal Policy Instruments and Central Bank Liquidity Operations';
      final derived = ScanToQuizContract.deriveTopicFromText(longHeading);
      expect(derived.length, lessThanOrEqualTo(60));
      expect(derived, startsWith('Understanding Macroeconomic'));

      expect(
        ScanToQuizContract.deriveTopicFromText('1234\n---'),
        ScanToQuizContract.fallbackTopic,
      );
    });

    test('buildCreateQuizArgs populates topic, groundingText, and autoGenerate', () {
      final args = ScanToQuizContract.buildCreateQuizArgs(
        'Newton Second Law\nForce equals mass times acceleration.',
      );
      expect(args.initialTopic, 'Newton Second Law');
      expect(
        args.groundingText,
        'Newton Second Law\nForce equals mass times acceleration.',
      );
      expect(args.autoGenerate, isTrue);
    });
  });

  group('CameraScanScreen Scan-to-Quiz review flow', () {
    testWidgets('instantQuizMode pops quiz-prefixed edited text on Generate quiz now', (
      tester,
    ) async {
      String? poppedResult;

      await tester.pumpWidget(
        _wrapWithL10n(
          Builder(
            builder: (context) => Scaffold(
              body: ElevatedButton(
                onPressed: () async {
                  poppedResult = await Navigator.of(context).push<String>(
                    MaterialPageRoute(
                      builder: (_) => const CameraScanScreen(
                        instantQuizMode: true,
                        initialReviewText: 'Initial OCR line',
                      ),
                    ),
                  );
                },
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'Cell respiration ATP');
      await tester.pump();

      await tester.tap(find.text('Generate quiz now'));
      await tester.pumpAndSettle();

      expect(poppedResult, 'quiz:Cell respiration ATP');
    });

    testWidgets('standard mode keeps Add to Library primary and offers Generate quiz now', (
      tester,
    ) async {
      String? poppedResult;

      await tester.pumpWidget(
        _wrapWithL10n(
          Builder(
            builder: (context) => Scaffold(
              body: ElevatedButton(
                onPressed: () async {
                  poppedResult = await Navigator.of(context).push<String>(
                    MaterialPageRoute(
                      builder: (_) => const CameraScanScreen(
                        instantQuizMode: false,
                        initialReviewText: 'Standard scan text',
                      ),
                    ),
                  );
                },
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      expect(find.text('Add to Library'), findsOneWidget);
      expect(find.text('Generate quiz now'), findsOneWidget);

      await tester.tap(find.text('Add to Library'));
      await tester.pumpAndSettle();

      expect(poppedResult, 'Standard scan text');
    });
  });
}
