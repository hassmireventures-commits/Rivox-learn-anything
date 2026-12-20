import 'package:ai_quiz_app/core/constants/app_constants.dart';
import 'package:ai_quiz_app/shared/widgets/share_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('buildPathCompletionShareCard populates title, count, streak, and Play Store URL', () {
    final single = buildPathCompletionShareCard(
      pathTitle: 'IELTS Reading',
      moduleCount: 1,
      currentStreak: 0,
    );
    expect(single.eyebrow, 'PRACTICE COMPLETE');
    expect(single.title, 'IELTS Reading');
    expect(single.statValue, '1');
    expect(single.statLabel, 'module finished');
    expect(single.metaLine, 'Practice record, not a certificate');
    expect(single.footerLine, AppConstants.playStoreUrl);

    final multiWithStreak = buildPathCompletionShareCard(
      pathTitle: 'NEET Biology',
      moduleCount: 6,
      currentStreak: 9,
    );
    expect(multiWithStreak.statValue, '6');
    expect(multiWithStreak.statLabel, 'modules finished');
    expect(
      multiWithStreak.metaLine,
      'Practice record, not a certificate · 9-day streak',
    );
    expect(multiWithStreak.footerLine, AppConstants.playStoreUrl);
  });

  test('buildPathCompletionShareText includes Play Store URL without custom domain', () {
    final text = buildPathCompletionShareText(
      pathTitle: 'Python Fundamentals',
      moduleCount: 5,
    );
    expect(text, contains('Python Fundamentals'));
    expect(text, contains('5 modules'));
    expect(text, contains(AppConstants.playStoreUrl));
    expect(text, isNot(contains('learnanything.app')));
  });

  testWidgets('ShareCard renders path completion card and Play Store URL cleanly', (
    tester,
  ) async {
    final card = buildPathCompletionShareCard(
      pathTitle: 'System Design for Backend Roles',
      moduleCount: 4,
      currentStreak: 7,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(child: card),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('PRACTICE COMPLETE'), findsOneWidget);
    expect(find.text('System Design for Backend Roles'), findsOneWidget);
    expect(find.text('4'), findsOneWidget);
    expect(find.text('modules finished'), findsOneWidget);
    expect(
      find.text('Practice record, not a certificate · 7-day streak'),
      findsOneWidget,
    );
    expect(find.text(AppConstants.appName), findsOneWidget);
    expect(find.text(AppConstants.playStoreUrl), findsOneWidget);
  });
}
