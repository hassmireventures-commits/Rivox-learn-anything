import 'package:ai_quiz_app/core/theme/app_theme.dart';
import 'package:ai_quiz_app/l10n/app_localizations.dart';
import 'package:ai_quiz_app/shared/widgets/undo_snack_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('showUndoSnackBar displays message and triggers onUndo', (
    tester,
  ) async {
    var undone = false;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () {
                showUndoSnackBar(
                  context,
                  message: 'Item removed',
                  onUndo: () => undone = true,
                );
              },
              child: const Text('Remove'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Remove'));
    await tester.pumpAndSettle();
    expect(find.text('Item removed'), findsOneWidget);
    expect(find.text('Undo'), findsOneWidget);

    await tester.tap(find.text('Undo'));
    await tester.pump();
    expect(undone, isTrue);
  });
}
