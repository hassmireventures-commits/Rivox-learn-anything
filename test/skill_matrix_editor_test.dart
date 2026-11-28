import 'package:ai_quiz_app/core/services/agentic/skill_matrix_editor.dart';
import 'package:ai_quiz_app/data/remote/ai/chat_service.dart';
import 'package:flutter_test/flutter_test.dart';

SkillDraft _skill(String title, {double current = 0.4, String category = 'technical'}) {
  return SkillDraft(
    uuid: title.toLowerCase(),
    roleTitle: 'Backend engineer',
    title: title,
    category: category,
    targetLevel: 0.8,
    currentLevel: current,
    evidenceTopic: title,
    weight: 0.5,
  );
}

void main() {
  test('1-based skill numbers become indexes, and a bad category is ignored', () {
    final plan = SkillEditPlan.fromJson({
      'ops': [
        {'op': 'remove', 'skill': 2},
        {'op': 'add', 'title': 'System design', 'category': 'nope'},
        {'op': 'rename', 'skill': 1, 'title': 'API design'},
        {'op': 'move', 'skill': 3, 'toSkill': 1},
        {'op': 'explode'},
      ],
    })!;
    expect(plan.ops.map((op) => op.kind), ['remove', 'add', 'rename', 'move']);
    expect(plan.ops[0].index, 1);
    expect(plan.ops[1].category, isNull);
    expect(plan.ops[3].toIndex, 0);
  });

  test('an org person title is dropped and a role skill is kept', () {
    final plan = SkillEditPlan.fromJson({
      'ops': [
        {'op': 'rename', 'skill': 1, 'title': 'Elsaid Maher'},
        {'op': 'add', 'title': 'System design'},
      ],
    })!;
    expect(
      plan.keeping((title) => SkillMatrixEditor.titleAllowed(title: title, goal: 'elsai.ai')),
      isNull,
    );
    final kept = plan.keeping(
      (title) => SkillMatrixEditor.titleAllowed(title: title, goal: 'backend engineer'),
    );
    expect(kept!.ops.map((op) => op.title), ['Elsaid Maher', 'System design']);
  });

  test('rename keeps the current level, and the last skill stays', () {
    final renamed = SkillMatrixEditor.applyOps(
      [_skill('APIs', current: 0.6), _skill('Testing')],
      [const SkillEditOp.rename(index: 0, title: 'API design')],
    );
    expect(renamed.skills.first.currentLevel, 0.6);
    expect(renamed.skills.first.evidenceTopic, 'API design');
    expect(renamed.skills.first.roleTitle, 'Backend engineer');

    final removed = SkillMatrixEditor.applyOps(
      renamed.skills,
      [const SkillEditOp.remove(index: 1), const SkillEditOp.remove(index: 0)],
    );
    expect(removed.skills.map((skill) => skill.title), ['API design']);
    expect(removed.applied, 1);

    final added = SkillMatrixEditor.applyOps(
      removed.skills,
      [const SkillEditOp.add(title: 'System design', category: 'domain')],
    );
    expect(added.skills.last.category, 'domain');
    expect(added.skills.last.currentLevel, 0);
    final weight = added.skills.fold<double>(0, (sum, skill) => sum + skill.weight);
    expect(weight, closeTo(1, 0.001));
  });

  test('chat JSON carries a skill edit next to the reply', () {
    final result = ChatService.parseReplyWithAction(
      '{"reply":"I will add system design.","skillEdit":{"ops":[{"op":"add","title":"System design","category":"domain"}]}}',
    );
    expect(result.skillEdit!.ops.single.title, 'System design');
    expect(result.skillEdit!.ops.single.category, 'domain');
  });
}
