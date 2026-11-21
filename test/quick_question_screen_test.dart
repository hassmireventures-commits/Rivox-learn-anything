import 'package:flutter_test/flutter_test.dart';

import 'package:ai_quiz_app/core/services/notification_quick_question.dart';
import 'package:ai_quiz_app/features/notifications/presentation/quick_question_screen.dart';

import 'ui_invariants/pump_screen.dart';

const _q = QuickQuestion(
  text: 'Which gas do plants take in for photosynthesis?',
  options: ['Oxygen', 'Carbon dioxide', 'Nitrogen'],
  correctIndex: 1,
  explanation: 'Plants use CO2 and water to make sugar.',
);

void main() {
  test('the payload survives the trip through a route query', () {
    final route = '/quick-question?p=${Uri.encodeQueryComponent(_q.toPayload())}';
    final back = Uri.parse(route).queryParameters['p']!;
    final parsed = QuickQuestion.fromPayload(back);
    expect(parsed?.text, _q.text);
    expect(parsed?.options, _q.options);
    expect(parsed?.correctIndex, 1);
  });

  testWidgets('tapping the notification body opens the question with its options', (tester) async {
    await pumpScreen(tester, QuickQuestionScreen(payload: _q.toPayload()));
    await tester.pump();
    expect(find.text(_q.text), findsOneWidget);
    expect(find.text('A) Oxygen'), findsOneWidget);
    expect(find.text('B) Carbon dioxide'), findsOneWidget);
    expect(find.text('C) Nitrogen'), findsOneWidget);
  });

  testWidgets('answering shows the result and locks the options', (tester) async {
    await pumpScreen(tester, QuickQuestionScreen(payload: _q.toPayload()));
    await tester.pump();
    await tester.tap(find.text('B) Carbon dioxide'));
    await tester.pump();
    expect(find.text('Correct!'), findsOneWidget);
    expect(find.textContaining('Plants use CO2'), findsOneWidget);
    // A second tap does nothing.
    await tester.tap(find.text('A) Oxygen'));
    await tester.pump();
    expect(find.text('Correct!'), findsOneWidget);
  });

  testWidgets('a wrong answer shows the right one', (tester) async {
    await pumpScreen(tester, QuickQuestionScreen(payload: _q.toPayload()));
    await tester.pump();
    await tester.tap(find.text('C) Nitrogen'));
    await tester.pump();
    expect(find.text('Not quite'), findsOneWidget);
    expect(find.textContaining('B) Carbon dioxide'), findsWidgets);
  });

  testWidgets('an unreadable payload says so instead of failing', (tester) async {
    await pumpScreen(tester, const QuickQuestionScreen(payload: 'qa:{broken'));
    await tester.pump();
    expect(find.text('This question is no longer available.'), findsOneWidget);
  });
}
