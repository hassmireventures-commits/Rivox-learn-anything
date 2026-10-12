import 'dart:convert';

import 'package:ai_quiz_app/core/services/agentic/syllabus_editor.dart';
import 'package:ai_quiz_app/data/remote/ai/chat_service.dart';
import 'package:flutter_test/flutter_test.dart';

SyllabusUnitDraft _unit(String title, {double mastery = 0.4, double weight = 0.5}) {
  return SyllabusUnitDraft(
    uuid: title.toLowerCase(),
    title: title,
    weight: weight,
    mastery: mastery,
    topicKeysJson: jsonEncode([title]),
  );
}

void main() {
  group('SyllabusEditPlan', () {
    test('1-based unit numbers become indexes, and a bad op is dropped', () {
      final plan = SyllabusEditPlan.fromJson({
        'reason': 'off the exam',
        'ops': [
          {'op': 'remove', 'unit': 2},
          {'op': 'rename', 'unit': 1, 'title': 'Listening: maps'},
          {'op': 'add', 'title': 'Writing task 1'},
          {'op': 'move', 'unit': 3, 'toUnit': 1},
          {'op': 'explode', 'unit': 1},
        ],
      })!;
      expect(plan.ops.map((op) => op.kind), ['remove', 'rename', 'add', 'move']);
      expect(plan.ops[0].index, 1);
      expect(plan.ops[3].toIndex, 0);
      expect(plan.describe(), contains('removed unit 2'));
    });

    test('an org person title is dropped and a normal exam title is kept', () {
      final plan = SyllabusEditPlan.fromJson({
        'ops': [
          {'op': 'rename', 'unit': 1, 'title': 'Elsaid Maher'},
          {'op': 'add', 'title': 'Listening section'},
        ],
      })!;
      final org = plan.keeping(
        (title) => SyllabusEditor.titleAllowed(title: title, goal: 'elsai.ai'),
      );
      expect(org, isNull);
      final exam = plan.keeping(
        (title) => SyllabusEditor.titleAllowed(title: title, goal: 'IELTS'),
      );
      expect(exam!.ops.map((op) => op.title), ['Elsaid Maher', 'Listening section']);
    });
  });

  group('SyllabusEditor.applyOps', () {
    test('rename keeps mastery, remove stops at one unit, add appends', () {
      final renamed = SyllabusEditor.applyOps(
        [_unit('Reading', mastery: 0.7), _unit('Speaking')],
        [const SyllabusEditOp.rename(index: 0, title: 'Reading passages')],
      );
      expect(renamed.units.first.mastery, 0.7);
      expect(renamed.units.first.uuid, 'reading');
      expect(jsonDecode(renamed.units.first.topicKeysJson), ['Reading passages']);

      final removed = SyllabusEditor.applyOps(
        renamed.units,
        [const SyllabusEditOp.remove(index: 1), const SyllabusEditOp.remove(index: 0)],
      );
      expect(removed.units.map((unit) => unit.title), ['Reading passages']);
      expect(removed.applied, 1);

      final added = SyllabusEditor.applyOps(
        removed.units,
        [const SyllabusEditOp.add(title: 'Writing task 1')],
      );
      expect(added.units.map((unit) => unit.title), ['Reading passages', 'Writing task 1']);
      final weight = added.units.fold<double>(0, (sum, unit) => sum + unit.weight);
      expect(weight, closeTo(1, 0.001));
    });

    test('snapshot round-trips through a chat context', () {
      final snapshot = SyllabusSnapshot(
        syllabusUuid: 'syl-1',
        units: [_unit('Listening', mastery: 0.2)],
      );
      final raw = jsonEncode({SyllabusSnapshot.contextKey: snapshot.toJson()});
      final back = SyllabusSnapshot.fromContextRef(raw)!;
      expect(back.syllabusUuid, 'syl-1');
      expect(back.units.single.mastery, 0.2);
    });
  });

  test('chat JSON carries a syllabus edit next to the reply', () {
    final result = ChatService.parseReplyWithAction(
      '{"reply":"I will drop the off-exam unit.","syllabusEdit":{"ops":[{"op":"remove","unit":2}]}}',
    );
    expect(result.syllabusEdit!.ops.single.kind, 'remove');
    expect(result.syllabusEdit!.ops.single.index, 1);
  });
}
