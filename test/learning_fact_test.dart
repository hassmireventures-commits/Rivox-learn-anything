import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:ai_quiz_app/core/services/learning_fact_store.dart';
import 'package:ai_quiz_app/core/services/notification_quick_question.dart';
import 'package:ai_quiz_app/core/services/reminder_preferences.dart';

LearningFact _f(String text, {DateTime? due, String topic = 'T'}) => LearningFact(topic: topic, text: text, dueAt: due);

void main() {
  quickQuestionTextTests();
  group('fact text', () {
    test('parses a normal reply and drops bad lines', () {
      final facts = LearningFactText.parse('''
Sure! {"facts":[
 {"topic":"Photosynthesis","fact":"Plants turn light, water and carbon dioxide into sugar and oxygen."},
 {"topic":"Bad","fact":"Short."},
 {"topic":"Question","fact":"Did you know that plants make their own food from sunlight?"},
 {"topic":"Reminder","fact":"Don't forget to study photosynthesis today for your exam."}
]} thanks''');
      expect(facts.length, 1);
      expect(facts.single.topic, 'Photosynthesis');
    });

    test('garbage and wrong shapes give no facts', () {
      expect(LearningFactText.parse('no json here'), isEmpty);
      expect(LearningFactText.parse('{"facts":"nope"}'), isEmpty);
      expect(LearningFactText.parse('{"facts":[1,2]}'), isEmpty);
    });

    test('clean removes em dashes, emoji and extra spaces', () {
      final s = LearningFactText.clean('Water boils at 100 C — at sea level \u{1F4A7}  exactly.');
      expect(s.contains('—'), isFalse);
      expect(s.contains('\u{1F4A7}'), isFalse);
      expect(s.contains('  '), isFalse);
    });

    test('length limits', () {
      expect(LearningFactText.isValid('x' * 19), isFalse);
      expect(LearningFactText.isValid('${'x' * 30}.'), isTrue);
      expect(LearningFactText.isValid('x' * 141), isFalse);
    });

    test('repeat key ignores case and punctuation', () {
      expect(LearningFactText.key('Water boils at 100C.'), LearningFactText.key('water boils at 100c'));
    });
  });

  group('planning', () {
    final now = DateTime(2026, 11, 9, 10);
    final slots = [for (var d = 0; d < 3; d++) DateTime(2026, 11, 9 + d, 17)];

    test('fills slots in order and never repeats a fact', () {
      final plan = planFactSlots(queue: [_f('a' * 30), _f('b' * 30), _f('c' * 30), _f('d' * 30)], slotTimes: slots, now: now);
      expect(plan.slots.map((s) => s.fact.text[0]).toList(), ['a', 'b', 'c']);
      expect(plan.slots.map((s) => s.at).toList(), slots);
      expect(plan.queue.length, 4);
      expect(plan.queue.last.dueAt, isNull);
    });

    test('running again keeps each fact on the day it was promised', () {
      final first = planFactSlots(queue: [_f('a' * 30), _f('b' * 30), _f('c' * 30)], slotTimes: slots, now: now);
      final second = planFactSlots(queue: first.queue, slotTimes: slots, now: now);
      expect(second.slots.map((s) => s.fact.text).toList(), first.slots.map((s) => s.fact.text).toList());
    });

    test('facts whose time has passed are shown and leave the queue next day', () {
      final queue = [_f('a' * 30, due: slots[0]), _f('b' * 30, due: slots[1])];
      final later = DateTime(2026, 11, 9, 18);
      final newSlots = [for (var d = 1; d < 4; d++) DateTime(2026, 11, 9 + d, 17)];
      final plan = planFactSlots(queue: queue, slotTimes: newSlots, now: later);
      expect(plan.shown.single.text[0], 'a');
      expect(plan.slots.single.fact.text[0], 'b');
      expect(plan.slots.single.at, newSlots[0]);
    });

    test('an empty queue plans nothing', () {
      final plan = planFactSlots(queue: const [], slotTimes: slots, now: now);
      expect(plan.slots, isEmpty);
    });

    test('a changed hour reassigns promised facts to the new slots', () {
      final first = planFactSlots(queue: [_f('a' * 30), _f('b' * 30)], slotTimes: slots, now: now);
      final moved = [for (var d = 0; d < 3; d++) DateTime(2026, 11, 9 + d, 20)];
      final second = planFactSlots(queue: first.queue, slotTimes: moved, now: now);
      expect(second.slots.map((s) => s.fact.text[0]).toList(), ['a', 'b']);
      expect(second.slots.first.at, moved.first);
    });
  });

  group('store', () {
    late Directory dir;
    late Future<Directory> Function() original;
    setUp(() async {
      dir = await Directory.systemTemp.createTemp('fact_store_test');
      original = LearningFactStore.instance.directoryProvider;
      LearningFactStore.instance.directoryProvider = () async => dir;
    });
    tearDown(() async {
      LearningFactStore.instance.directoryProvider = original;
      await dir.delete(recursive: true);
    });

    test('round trip keeps queue, due time and history', () async {
      final due = DateTime(2026, 11, 10, 17);
      await LearningFactStore.instance.save(queue: [_f('a' * 30, due: due)], history: ['old fact']);
      final loaded = await LearningFactStore.instance.load();
      expect(loaded.queue.single.dueAt, due);
      expect(loaded.history, ['old fact']);
    });

    test('missing or corrupt file is empty, not an error', () async {
      expect((await LearningFactStore.instance.load()).queue, isEmpty);
      File('${dir.path}/learning_facts.json').writeAsStringSync('{ nope');
      expect((await LearningFactStore.instance.load()).queue, isEmpty);
    });

    test('history is capped', () async {
      await LearningFactStore.instance.save(queue: const [], history: [for (var i = 0; i < 300; i++) 'f$i']);
      final loaded = await LearningFactStore.instance.load();
      expect(loaded.history.length, LearningFactStore.maxHistory);
      expect(loaded.history.last, 'f299');
    });
  });

  group('preferences', () {
    test('new notification switches are on by default and survive a round trip', () {
      final p = ReminderPreferences();
      expect(p.learningFactEnabled, isTrue);
      expect(p.dailyQuizPushEnabled, isTrue);
      expect(p.learningFactHour, 17);
      final off = ReminderPreferences.fromJson(p.copyWith(learningFactEnabled: false, dailyQuizPushEnabled: false, learningFactHour: 9).toJson());
      expect(off.learningFactEnabled, isFalse);
      expect(off.dailyQuizPushEnabled, isFalse);
      expect(off.learningFactHour, 9);
    });

    test('an older preferences file without the new keys keeps the defaults', () {
      final p = ReminderPreferences.fromJson({'dailyReminderEnabled': true});
      expect(p.learningFactEnabled, isTrue);
      expect(p.dailyQuizPushEnabled, isTrue);
    });
  });
}

// Quick-question notification text (kept here with the other notification tests).
void quickQuestionTextTests() {
  group('quick question text', () {
    const q = QuickQuestion(
      text: 'Which gas do plants take in?',
      options: ['Oxygen', 'Carbon dioxide', 'Nitrogen'],
      correctIndex: 1,
    );

    test('buttons show the option, not only its letter', () {
      expect(QuickQuestion.actionLabel(0, 'Oxygen'), 'A) Oxygen');
      expect(QuickQuestion.actionLabel(1, 'Carbon dioxide'), startsWith('B) Carbon'));
      expect(QuickQuestion.actionLabel(1, 'Carbon dioxide'), endsWith('…'));
    });

    test('long options are shortened for the button only', () {
      final label = QuickQuestion.actionLabel(2, 'A very long option that cannot fit a button');
      expect(label.length, lessThanOrEqualTo(3 + 12));
      expect(q.optionsLines.split('\n').length, 3);
      expect(q.optionsLine, contains('B) Carbon dioxide'));
    });

    test('one action per option with the answer id', () {
      final actions = q.androidActions();
      expect(actions.map((a) => a.id).toList(), ['qa_0', 'qa_1', 'qa_2']);
      expect(actions[1].title, startsWith('B) '));
    });
  });
}
