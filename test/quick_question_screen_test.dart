import 'dart:io';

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

  testWidgets('a question answered earlier opens with that answer and cannot be answered again', (tester) async {
    final dir = Directory.systemTemp.createTempSync('qq_log');
    QuickQuestionLog.directoryOverride = dir;
    addTearDown(() {
      QuickQuestionLog.directoryOverride = null;
      try {
        dir.deleteSync(recursive: true);
      } catch (_) {}
    });
    // The learner answered from the notification buttons: wrong, option C.
    await tester.runAsync(() => QuickQuestionLog.append(question: _q, option: 2, correct: false));

    await pumpScreen(tester, QuickQuestionScreen(payload: _q.toPayload()));
    // The log is read from a real file in several steps; each step continues
    // only when the test pumps, so wait and pump a few times.
    for (var i = 0; i < 8; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 60)));
      await tester.pump();
    }

    expect(find.text('You answered this one earlier.'), findsOneWidget);
    expect(find.text('Not quite'), findsOneWidget);
    // Tapping another option does not change or repeat the attempt.
    await tester.tap(find.text('B) Carbon dioxide'));
    await tester.pump();
    expect(find.text('Not quite'), findsOneWidget);
    expect(find.text('Correct!'), findsNothing);
    final entries = await tester.runAsync(QuickQuestionLog.read);
    expect(entries, hasLength(1));
  });

  test('an answer given before the notification was created does not count', () async {
    final dir = await Directory.systemTemp.createTemp('qq_log2');
    QuickQuestionLog.directoryOverride = dir;
    addTearDown(() async {
      QuickQuestionLog.directoryOverride = null;
      await dir.delete(recursive: true);
    });
    await QuickQuestionLog.append(question: _q, option: 1, correct: true);
    expect(await QuickQuestionLog.earlierAnswer(_q), 1);
    final later = DateTime.now().add(const Duration(hours: 1));
    expect(await QuickQuestionLog.earlierAnswer(_q, since: later), isNull);
    expect(
      await QuickQuestionLog.earlierAnswer(
        const QuickQuestion(text: 'Another question?', options: ['x', 'y'], correctIndex: 0),
      ),
      isNull,
    );
  });

  testWidgets('an unreadable payload says so instead of failing', (tester) async {
    await pumpScreen(tester, const QuickQuestionScreen(payload: 'qa:{broken'));
    await tester.pump();
    expect(find.text('This question is no longer available.'), findsOneWidget);
  });
}
