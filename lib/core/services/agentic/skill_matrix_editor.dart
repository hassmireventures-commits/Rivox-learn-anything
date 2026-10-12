import 'dart:convert';

import '../../../data/local/models/career_skill.dart';
import '../../../data/local/repositories/goal_progress_repository.dart';
import '../goal_topic_resolver.dart';
import 'goal_content_validation_agent.dart';

/// One change the chat agent wants to make to the career skill matrix.
class SkillEditOp {
  const SkillEditOp._(this.kind, {this.index, this.title, this.toIndex, this.category});

  const SkillEditOp.add({required String title, int? index, String? category})
      : this._('add', title: title, index: index, category: category);
  const SkillEditOp.remove({required int index}) : this._('remove', index: index);
  const SkillEditOp.rename({required int index, required String title})
      : this._('rename', index: index, title: title);
  const SkillEditOp.move({required int index, required int toIndex})
      : this._('move', index: index, toIndex: toIndex);

  /// 'add' | 'remove' | 'rename' | 'move'
  final String kind;
  final int? index;
  final String? title;
  final int? toIndex;
  final String? category;

  static const int maxTitleLength = 80;
  static const categories = {'technical', 'behavioral', 'tool', 'domain'};

  static SkillEditOp? fromJson(Map<String, dynamic> json) {
    int? idx(String zeroKey, String oneKey) {
      final zero = json[zeroKey];
      if (zero is num) return zero.toInt();
      final one = json[oneKey];
      if (one is num) return one.toInt() - 1;
      return null;
    }

    String? clean(Object? raw) {
      final t = raw?.toString().trim() ?? '';
      if (t.isEmpty) return null;
      return t.length > maxTitleLength ? t.substring(0, maxTitleLength).trim() : t;
    }

    String? category(Object? raw) {
      final value = raw?.toString().trim().toLowerCase() ?? '';
      return categories.contains(value) ? value : null;
    }

    switch (json['op']?.toString()) {
      case 'add':
        final title = clean(json['title']);
        if (title == null) return null;
        return SkillEditOp.add(title: title, index: idx('index', 'skill'), category: category(json['category']));
      case 'remove':
        final i = idx('index', 'skill');
        return i == null ? null : SkillEditOp.remove(index: i);
      case 'rename':
        final i = idx('index', 'skill');
        final title = clean(json['title']);
        return i == null || title == null ? null : SkillEditOp.rename(index: i, title: title);
      case 'move':
        final i = idx('index', 'skill');
        final to = idx('toIndex', 'toSkill');
        return i == null || to == null ? null : SkillEditOp.move(index: i, toIndex: to);
      default:
        return null;
    }
  }
}

class SkillEditPlan {
  const SkillEditPlan({required this.ops, this.reason = ''});

  static const int maxOps = 6;

  final List<SkillEditOp> ops;
  final String reason;

  Map<String, dynamic> toJson() => {
        'ops': [
          for (final op in ops)
            {
              'op': op.kind,
              'index': ?op.index,
              'title': ?op.title,
              'toIndex': ?op.toIndex,
              if (op.category != null) 'category': op.category,
            },
        ],
        if (reason.isNotEmpty) 'reason': reason,
      };

  static SkillEditPlan? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final rawOps = raw['ops'];
    if (rawOps is! List) return null;
    final ops = rawOps
        .whereType<Map>()
        .map((m) => SkillEditOp.fromJson(Map<String, dynamic>.from(m)))
        .whereType<SkillEditOp>()
        .take(maxOps)
        .toList();
    if (ops.isEmpty) return null;
    return SkillEditPlan(ops: ops, reason: raw['reason']?.toString().trim() ?? '');
  }

  SkillEditPlan? keeping(bool Function(String title) acceptTitle) {
    final kept = <SkillEditOp>[
      for (final op in ops)
        if ((op.kind != 'add' && op.kind != 'rename') || (op.title != null && acceptTitle(op.title!)))
          op,
    ];
    if (kept.isEmpty) return null;
    if (kept.length == ops.length) return this;
    return SkillEditPlan(ops: kept, reason: reason);
  }

  String describe() {
    final parts = <String>[];
    for (final op in ops) {
      final n = (op.index ?? 0) + 1;
      parts.add(switch (op.kind) {
        'add' => 'added "${op.title}"',
        'remove' => 'removed skill $n',
        'rename' => 'renamed skill $n to "${op.title}"',
        'move' => 'moved skill $n to position ${(op.toIndex ?? 0) + 1}',
        _ => op.kind,
      });
    }
    return parts.join(', ');
  }
}

class SkillDraft {
  const SkillDraft({
    required this.uuid,
    required this.roleTitle,
    required this.title,
    required this.category,
    required this.targetLevel,
    required this.currentLevel,
    required this.evidenceTopic,
    required this.weight,
  });

  final String uuid;
  final String roleTitle;
  final String title;
  final String category;
  final double targetLevel;
  final double currentLevel;
  final String evidenceTopic;
  final double weight;

  factory SkillDraft.fromSkill(CareerSkill skill) => SkillDraft(
        uuid: skill.uuid,
        roleTitle: skill.roleTitle,
        title: skill.title,
        category: skill.category,
        targetLevel: skill.targetLevel,
        currentLevel: skill.currentLevel,
        evidenceTopic: skill.evidenceTopic,
        weight: skill.weight,
      );

  SkillDraft copyWith({
    String? title,
    String? evidenceTopic,
    String? category,
    double? weight,
  }) {
    return SkillDraft(
      uuid: uuid,
      roleTitle: roleTitle,
      title: title ?? this.title,
      category: category ?? this.category,
      targetLevel: targetLevel,
      currentLevel: currentLevel,
      evidenceTopic: evidenceTopic ?? this.evidenceTopic,
      weight: weight ?? this.weight,
    );
  }

  Map<String, dynamic> toJson() => {
        'uuid': uuid,
        'roleTitle': roleTitle,
        'title': title,
        'category': category,
        'targetLevel': targetLevel,
        'currentLevel': currentLevel,
        'evidenceTopic': evidenceTopic,
        'weight': weight,
      };

  static SkillDraft? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final title = raw['title']?.toString().trim() ?? '';
    if (title.isEmpty) return null;
    final category = raw['category']?.toString().trim().toLowerCase() ?? '';
    return SkillDraft(
      uuid: raw['uuid']?.toString() ?? '',
      roleTitle: raw['roleTitle']?.toString().trim().isNotEmpty == true
          ? raw['roleTitle'].toString().trim()
          : 'Target role',
      title: title,
      category: SkillEditOp.categories.contains(category) ? category : 'technical',
      targetLevel: (raw['targetLevel'] as num?)?.toDouble() ?? 0.8,
      currentLevel: (raw['currentLevel'] as num?)?.toDouble() ?? 0,
      evidenceTopic: raw['evidenceTopic']?.toString().trim().isNotEmpty == true
          ? raw['evidenceTopic'].toString().trim()
          : title,
      weight: (raw['weight'] as num?)?.toDouble() ?? 1,
    );
  }
}

class SkillEditResult {
  const SkillEditResult({required this.skills, required this.applied});

  final List<SkillDraft> skills;
  final int applied;
}

class SkillSnapshot {
  const SkillSnapshot({required this.skills});

  static const String contextKey = 'skillSnapshot';

  final List<SkillDraft> skills;

  Map<String, dynamic> toJson() => {
        'skills': skills.map((skill) => skill.toJson()).toList(),
      };

  static SkillSnapshot? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final rawSkills = raw['skills'];
    if (rawSkills is! List) return null;
    final skills = rawSkills.map(SkillDraft.fromJson).whereType<SkillDraft>().toList();
    if (skills.isEmpty) return null;
    return SkillSnapshot(skills: skills);
  }

  static SkillSnapshot? fromContextRef(String? contextRef) {
    if (contextRef == null || contextRef.isEmpty) return null;
    try {
      final decoded = jsonDecode(contextRef);
      if (decoded is! Map) return null;
      return fromJson(decoded[contextKey]);
    } catch (_) {
      return null;
    }
  }
}

/// Applies chat edits to the career skill matrix. At least one skill remains.
/// Add and rename titles on an org or domain goal must pass
/// [GoalContentValidationAgent]. The exam syllabus is not touched.
class SkillMatrixEditor {
  SkillMatrixEditor(this._repo);

  static const int minSkills = 1;
  static const int maxSkills = 30;

  final GoalProgressRepository _repo;

  static bool titleAllowed({
    required String title,
    required String goal,
    List<String> goalTopics = const [],
    GoalContentValidationAgent? agent,
  }) {
    final trimmed = title.trim();
    if (trimmed.isEmpty) return false;
    final labels = [goal, ...goalTopics].map((g) => g.trim()).where((g) => g.isNotEmpty);
    if (!labels.any(GoalTopicResolver.needsResolution)) return true;
    final goalLabel = goal.trim().isNotEmpty ? goal.trim() : labels.first;
    return (agent ?? GoalContentValidationAgent())
        .validateGenerationTopic(goal: goalLabel, topic: trimmed, goalTopics: goalTopics)
        .approved;
  }

  static SkillEditResult applyOps(List<SkillDraft> skills, List<SkillEditOp> ops) {
    final out = [...skills];
    var applied = 0;
    for (final op in ops) {
      switch (op.kind) {
        case 'add':
          if (out.length >= maxSkills || op.title == null) continue;
          final at = (op.index ?? out.length).clamp(0, out.length);
          final sample = out.isEmpty
              ? 1.0
              : out.fold<double>(0, (sum, skill) => sum + skill.weight) / out.length;
          final role = out.isEmpty ? 'Target role' : out.first.roleTitle;
          final target = out.isEmpty ? 0.8 : out.first.targetLevel;
          out.insert(
            at,
            SkillDraft(
              uuid: '',
              roleTitle: role,
              title: op.title!,
              category: op.category ?? 'technical',
              targetLevel: target,
              currentLevel: 0,
              evidenceTopic: op.title!,
              weight: sample,
            ),
          );
          _renormalize(out);
          applied++;
        case 'remove':
          final i = op.index ?? -1;
          if (i < 0 || i >= out.length || out.length <= minSkills) continue;
          out.removeAt(i);
          _renormalize(out);
          applied++;
        case 'rename':
          final i = op.index ?? -1;
          if (i < 0 || i >= out.length || op.title == null) continue;
          out[i] = out[i].copyWith(title: op.title, evidenceTopic: op.title);
          applied++;
        case 'move':
          final from = op.index ?? -1;
          final to = op.toIndex ?? -1;
          if (from < 0 || from >= out.length || to < 0 || to >= out.length || from == to) {
            continue;
          }
          final skill = out.removeAt(from);
          out.insert(to, skill);
          applied++;
      }
    }
    return SkillEditResult(skills: out, applied: applied);
  }

  static void _renormalize(List<SkillDraft> skills) {
    if (skills.isEmpty) return;
    final sum = skills.fold<double>(0, (total, skill) => total + skill.weight);
    if (sum <= 0) {
      final share = 1.0 / skills.length;
      for (var i = 0; i < skills.length; i++) {
        skills[i] = skills[i].copyWith(weight: share);
      }
      return;
    }
    for (var i = 0; i < skills.length; i++) {
      skills[i] = skills[i].copyWith(weight: skills[i].weight / sum);
    }
  }

  Future<SkillSnapshot?> apply(
    SkillEditPlan plan, {
    required String goal,
    List<String> goalTopics = const [],
  }) async {
    final current = await _repo.allCareerSkills();
    if (current.isEmpty) return null;
    final filtered = plan.keeping(
      (title) => titleAllowed(title: title, goal: goal, goalTopics: goalTopics),
    );
    if (filtered == null) return null;
    final before = current.map(SkillDraft.fromSkill).toList();
    final result = applyOps(before, filtered.ops);
    if (result.applied == 0) return null;
    await _repo.replaceCareerSkills(result.skills.map((skill) => skill.toJson()).toList());
    return SkillSnapshot(skills: before);
  }

  Future<void> restore(SkillSnapshot snapshot) =>
      _repo.replaceCareerSkills(snapshot.skills.map((skill) => skill.toJson()).toList());
}
