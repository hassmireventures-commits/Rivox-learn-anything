import 'dart:convert';

import '../../../data/local/models/syllabus_unit.dart';
import '../../../data/local/repositories/goal_progress_repository.dart';
import '../goal_topic_resolver.dart';
import 'goal_content_validation_agent.dart';

/// One change the chat agent wants to make to the active exam syllabus.
class SyllabusEditOp {
  const SyllabusEditOp._(this.kind, {this.index, this.title, this.toIndex});

  const SyllabusEditOp.add({required String title, int? index})
      : this._('add', title: title, index: index);
  const SyllabusEditOp.remove({required int index}) : this._('remove', index: index);
  const SyllabusEditOp.rename({required int index, required String title})
      : this._('rename', index: index, title: title);
  const SyllabusEditOp.move({required int index, required int toIndex})
      : this._('move', index: index, toIndex: toIndex);

  /// 'add' | 'remove' | 'rename' | 'move'
  final String kind;
  final int? index;
  final String? title;
  final int? toIndex;

  static const int maxTitleLength = 80;

  static SyllabusEditOp? fromJson(Map<String, dynamic> json) {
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

    switch (json['op']?.toString()) {
      case 'add':
        final title = clean(json['title']);
        if (title == null) return null;
        return SyllabusEditOp.add(title: title, index: idx('index', 'unit'));
      case 'remove':
        final i = idx('index', 'unit');
        return i == null ? null : SyllabusEditOp.remove(index: i);
      case 'rename':
        final i = idx('index', 'unit');
        final title = clean(json['title']);
        return i == null || title == null ? null : SyllabusEditOp.rename(index: i, title: title);
      case 'move':
        final i = idx('index', 'unit');
        final to = idx('toIndex', 'toUnit');
        return i == null || to == null ? null : SyllabusEditOp.move(index: i, toIndex: to);
      default:
        return null;
    }
  }
}

class SyllabusEditPlan {
  const SyllabusEditPlan({required this.ops, this.reason = ''});

  static const int maxOps = 6;

  final List<SyllabusEditOp> ops;
  final String reason;

  Map<String, dynamic> toJson() => {
        'ops': [
          for (final op in ops)
            {
              'op': op.kind,
              'index': ?op.index,
              'title': ?op.title,
              'toIndex': ?op.toIndex,
            },
        ],
        if (reason.isNotEmpty) 'reason': reason,
      };

  static SyllabusEditPlan? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final rawOps = raw['ops'];
    if (rawOps is! List) return null;
    final ops = rawOps
        .whereType<Map>()
        .map((m) => SyllabusEditOp.fromJson(Map<String, dynamic>.from(m)))
        .whereType<SyllabusEditOp>()
        .take(maxOps)
        .toList();
    if (ops.isEmpty) return null;
    return SyllabusEditPlan(ops: ops, reason: raw['reason']?.toString().trim() ?? '');
  }

  /// Drops add/rename ops whose title [acceptTitle] rejects. Null when nothing remains.
  SyllabusEditPlan? keeping(bool Function(String title) acceptTitle) {
    final kept = <SyllabusEditOp>[
      for (final op in ops)
        if (op.kind != 'add' && op.kind != 'rename' ||
            (op.title != null && acceptTitle(op.title!)))
          op,
    ];
    if (kept.isEmpty) return null;
    if (kept.length == ops.length) return this;
    return SyllabusEditPlan(ops: kept, reason: reason);
  }

  String describe() {
    final parts = <String>[];
    for (final op in ops) {
      final n = (op.index ?? 0) + 1;
      parts.add(switch (op.kind) {
        'add' => 'added "${op.title}"',
        'remove' => 'removed unit $n',
        'rename' => 'renamed unit $n to "${op.title}"',
        'move' => 'moved unit $n to position ${(op.toIndex ?? 0) + 1}',
        _ => op.kind,
      });
    }
    return parts.join(', ');
  }
}

/// One syllabus unit, enough to edit and to put back on Undo.
class SyllabusUnitDraft {
  const SyllabusUnitDraft({
    required this.uuid,
    required this.title,
    required this.weight,
    required this.mastery,
    required this.topicKeysJson,
    this.pathId,
    this.lastPracticedAt,
  });

  final String uuid;
  final String title;
  final double weight;
  final double mastery;
  final String topicKeysJson;
  final String? pathId;
  final DateTime? lastPracticedAt;

  factory SyllabusUnitDraft.fromUnit(SyllabusUnit unit) => SyllabusUnitDraft(
        uuid: unit.uuid,
        title: unit.title,
        weight: unit.weight,
        mastery: unit.mastery,
        topicKeysJson: unit.topicKeysJson,
        pathId: unit.pathId,
        lastPracticedAt: unit.lastPracticedAt,
      );

  SyllabusUnitDraft copyWith({String? title, String? topicKeysJson, double? weight}) {
    return SyllabusUnitDraft(
      uuid: uuid,
      title: title ?? this.title,
      weight: weight ?? this.weight,
      mastery: mastery,
      topicKeysJson: topicKeysJson ?? this.topicKeysJson,
      pathId: pathId,
      lastPracticedAt: lastPracticedAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'uuid': uuid,
        'title': title,
        'weight': weight,
        'mastery': mastery,
        'topicKeysJson': topicKeysJson,
        if (pathId != null && pathId!.isNotEmpty) 'pathId': pathId,
        if (lastPracticedAt != null) 'lastPracticedAt': lastPracticedAt!.toIso8601String(),
      };

  static SyllabusUnitDraft? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final title = raw['title']?.toString().trim() ?? '';
    if (title.isEmpty) return null;
    return SyllabusUnitDraft(
      uuid: raw['uuid']?.toString() ?? '',
      title: title,
      weight: (raw['weight'] as num?)?.toDouble() ?? 1,
      mastery: (raw['mastery'] as num?)?.toDouble() ?? 0,
      topicKeysJson: raw['topicKeysJson']?.toString() ?? jsonEncode([title]),
      pathId: raw['pathId']?.toString(),
      lastPracticedAt: DateTime.tryParse(raw['lastPracticedAt']?.toString() ?? ''),
    );
  }
}

class SyllabusEditResult {
  const SyllabusEditResult({required this.units, required this.applied});

  final List<SyllabusUnitDraft> units;
  final int applied;
}

class SyllabusSnapshot {
  const SyllabusSnapshot({required this.syllabusUuid, required this.units});

  static const String contextKey = 'syllabusSnapshot';

  final String syllabusUuid;
  final List<SyllabusUnitDraft> units;

  Map<String, dynamic> toJson() => {
        'syllabusUuid': syllabusUuid,
        'units': units.map((u) => u.toJson()).toList(),
      };

  static SyllabusSnapshot? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final id = raw['syllabusUuid']?.toString().trim() ?? '';
    final rawUnits = raw['units'];
    if (id.isEmpty || rawUnits is! List) return null;
    final units = rawUnits.map(SyllabusUnitDraft.fromJson).whereType<SyllabusUnitDraft>().toList();
    if (units.isEmpty) return null;
    return SyllabusSnapshot(syllabusUuid: id, units: units);
  }

  static SyllabusSnapshot? fromContextRef(String? contextRef) {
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

/// Applies chat edits to the active exam syllabus. At least one unit remains.
/// Add and rename titles on an org or domain goal must pass
/// [GoalContentValidationAgent]. The career skill matrix is not touched.
class SyllabusEditor {
  SyllabusEditor(this._repo);

  static const int minUnits = 1;
  static const int maxUnits = 30;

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

  static SyllabusEditResult applyOps(List<SyllabusUnitDraft> units, List<SyllabusEditOp> ops) {
    final out = [...units];
    var applied = 0;
    for (final op in ops) {
      switch (op.kind) {
        case 'add':
          if (out.length >= maxUnits || op.title == null) continue;
          final at = (op.index ?? out.length).clamp(0, out.length);
          final sample = out.isEmpty
              ? 1.0
              : out.fold<double>(0, (sum, unit) => sum + unit.weight) / out.length;
          out.insert(
            at,
            SyllabusUnitDraft(
              uuid: '',
              title: op.title!,
              weight: sample,
              mastery: 0,
              topicKeysJson: jsonEncode([op.title]),
            ),
          );
          _renormalize(out);
          applied++;
        case 'remove':
          final i = op.index ?? -1;
          if (i < 0 || i >= out.length || out.length <= minUnits) continue;
          out.removeAt(i);
          _renormalize(out);
          applied++;
        case 'rename':
          final i = op.index ?? -1;
          if (i < 0 || i >= out.length || op.title == null) continue;
          out[i] = out[i].copyWith(title: op.title, topicKeysJson: jsonEncode([op.title]));
          applied++;
        case 'move':
          final from = op.index ?? -1;
          final to = op.toIndex ?? -1;
          if (from < 0 || from >= out.length || to < 0 || to >= out.length || from == to) {
            continue;
          }
          final unit = out.removeAt(from);
          out.insert(to, unit);
          applied++;
      }
    }
    return SyllabusEditResult(units: out, applied: applied);
  }

  static void _renormalize(List<SyllabusUnitDraft> units) {
    if (units.isEmpty) return;
    final sum = units.fold<double>(0, (total, unit) => total + unit.weight);
    if (sum <= 0) {
      final share = 1.0 / units.length;
      for (var i = 0; i < units.length; i++) {
        units[i] = units[i].copyWith(weight: share);
      }
      return;
    }
    for (var i = 0; i < units.length; i++) {
      units[i] = units[i].copyWith(weight: units[i].weight / sum);
    }
  }

  Future<SyllabusSnapshot?> apply(
    SyllabusEditPlan plan, {
    required String goal,
    List<String> goalTopics = const [],
  }) async {
    final syllabus = await _repo.activeSyllabus();
    if (syllabus == null) return null;
    final filtered = plan.keeping(
      (title) => titleAllowed(title: title, goal: goal, goalTopics: goalTopics),
    );
    if (filtered == null) return null;
    final current = await _repo.unitsFor(syllabus.uuid);
    if (current.isEmpty) return null;
    final before = current.map(SyllabusUnitDraft.fromUnit).toList();
    final result = applyOps(before, filtered.ops);
    if (result.applied == 0) return null;
    await _repo.replaceSyllabusUnits(
      syllabusUuid: syllabus.uuid,
      units: result.units.map((unit) => unit.toJson()).toList(),
    );
    return SyllabusSnapshot(syllabusUuid: syllabus.uuid, units: before);
  }

  Future<void> restore(SyllabusSnapshot snapshot) => _repo.replaceSyllabusUnits(
        syllabusUuid: snapshot.syllabusUuid,
        units: snapshot.units.map((unit) => unit.toJson()).toList(),
      );
}
