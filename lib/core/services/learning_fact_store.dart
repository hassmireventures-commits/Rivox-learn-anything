import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

/// One short learning fact shown as a notification: a definition or key idea
/// about something the learner is studying. Not a reminder.
class LearningFact {
  const LearningFact({required this.topic, required this.text, this.dueAt});

  final String topic;
  final String text;

  /// When it is scheduled to be shown. Null until a slot is assigned.
  final DateTime? dueAt;

  LearningFact withDue(DateTime? due) =>
      LearningFact(topic: topic, text: text, dueAt: due);

  Map<String, dynamic> toJson() => {
    'topic': topic,
    'text': text,
    if (dueAt != null) 'dueAt': dueAt!.toIso8601String(),
  };

  static LearningFact? fromJson(Object? json) {
    if (json is! Map) return null;
    final text = json['text']?.toString().trim() ?? '';
    if (text.isEmpty) return null;
    return LearningFact(
      topic: json['topic']?.toString().trim() ?? '',
      text: text,
      dueAt: DateTime.tryParse(json['dueAt']?.toString() ?? ''),
    );
  }
}

/// Cleaning and checking for facts that come back from the AI.
abstract final class LearningFactText {
  static const int minLength = 20;
  static const int maxLength = 140;

  /// Single line, no dash punctuation (house style), no emoji, trimmed.
  static String clean(String raw) {
    var s = raw.replaceAll(RegExp(r'\s+'), ' ').trim();
    s = s.replaceAll('—', ', ').replaceAll('–', '-');
    s = s.replaceAll(
      RegExp(r'[\u{1F000}-\u{1FFFF}\u{2600}-\u{27BF}\u{FE0F}]', unicode: true),
      '',
    );
    s = s
        .replaceAll(RegExp(r'\s+,'), ',')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    return s;
  }

  /// A usable notification line: one sentence of a sensible length, not a
  /// question and not a prompt to go and do something.
  static bool isValid(String text) {
    if (text.length < minLength || text.length > maxLength) return false;
    if (text.endsWith('?')) return false;
    final lower = text.toLowerCase();
    const reminders = [
      'don\'t forget',
      'remember to',
      'time to ',
      'reminder',
      'come back',
      'keep your streak',
    ];
    if (reminders.any(lower.contains)) return false;
    return true;
  }

  /// Key used to spot repeats ("Water boils at 100C." vs "water boils at 100c").
  static String key(String text) =>
      text.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), ' ').trim();

  /// Facts from the model's reply: `{"facts":[{"topic":"..","fact":".."}]}`,
  /// tolerant of surrounding prose or fences. Invalid lines are dropped.
  static List<LearningFact> parse(String raw) {
    final start = raw.indexOf('{');
    final end = raw.lastIndexOf('}');
    if (start < 0 || end <= start) return const [];
    Object? decoded;
    try {
      decoded = jsonDecode(raw.substring(start, end + 1));
    } catch (_) {
      return const [];
    }
    final list = decoded is Map ? decoded['facts'] : null;
    if (list is! List) return const [];
    final out = <LearningFact>[];
    for (final item in list) {
      final text = item is Map ? item['fact'] ?? item['text'] : item;
      if (text is! String) continue;
      final cleaned = clean(text);
      if (!isValid(cleaned)) continue;
      final topic = item is Map ? clean(item['topic']?.toString() ?? '') : '';
      out.add(
        LearningFact(topic: topic.length > 40 ? '' : topic, text: cleaned),
      );
    }
    return out;
  }
}

/// Where a fact goes: this fact, at this time.
class PlannedFact {
  const PlannedFact(this.fact, this.at);
  final LearningFact fact;
  final DateTime at;
}

/// Result of planning: what to schedule, the queue to keep, and what has
/// been shown since the last run.
class FactPlan {
  const FactPlan({
    required this.slots,
    required this.queue,
    required this.shown,
  });
  final List<PlannedFact> slots;
  final List<LearningFact> queue;
  final List<LearningFact> shown;
}

/// Pure planning so it can be tested without a device. Facts whose time has
/// passed count as shown; each future slot keeps the fact already promised to
/// it, otherwise takes the next unassigned fact, so running this on every app
/// start never reshuffles or repeats what is already scheduled.
FactPlan planFactSlots({
  required List<LearningFact> queue,
  required List<DateTime> slotTimes,
  required DateTime now,
}) {
  final shown = <LearningFact>[];
  final pending = <LearningFact>[];
  for (final f in queue) {
    if (f.dueAt != null && !f.dueAt!.isAfter(now)) {
      shown.add(f);
    } else {
      pending.add(f);
    }
  }
  final used = List<bool>.filled(pending.length, false);
  final version = List<LearningFact>.generate(
    pending.length,
    (i) => pending[i].withDue(null),
  );
  final forSlot = <int, int>{};
  for (var s = 0; s < slotTimes.length; s++) {
    final i = pending.indexWhere(
      (f) =>
          f.dueAt != null &&
          f.dueAt!.isAtSameMomentAs(slotTimes[s]) &&
          !used[pending.indexOf(f)],
    );
    if (i >= 0) {
      used[i] = true;
      version[i] = pending[i];
      forSlot[s] = i;
    }
  }
  for (var s = 0; s < slotTimes.length; s++) {
    if (forSlot.containsKey(s)) continue;
    final i = used.indexOf(false);
    if (i < 0) break;
    used[i] = true;
    version[i] = pending[i].withDue(slotTimes[s]);
    forSlot[s] = i;
  }
  final slots = [
    for (final e in forSlot.entries)
      PlannedFact(version[e.value], slotTimes[e.key]),
  ]..sort((a, b) => a.at.compareTo(b.at));
  return FactPlan(slots: slots, queue: version, shown: shown);
}

/// The queue of facts waiting to be shown and a short history, so the same
/// fact is not sent twice. A small JSON file, like the other stores.
class LearningFactStore {
  LearningFactStore._();
  static final instance = LearningFactStore._();

  static const _fileName = 'learning_facts.json';
  static const int maxHistory = 120;
  static const int maxQueue = 12;

  @visibleForTesting
  Future<Directory> Function() directoryProvider =
      getApplicationDocumentsDirectory;

  Future<File> _file() async =>
      File('${(await directoryProvider()).path}/$_fileName');

  Future<({List<LearningFact> queue, List<String> history})> load() async {
    try {
      final file = await _file();
      if (!file.existsSync()) {
        return (queue: <LearningFact>[], history: <String>[]);
      }
      final json = jsonDecode(await file.readAsString());
      if (json is! Map) return (queue: <LearningFact>[], history: <String>[]);
      final queue = [
        for (final q in (json['queue'] as List? ?? const []))
          ?LearningFact.fromJson(q),
      ];
      final history = [
        for (final h in (json['history'] as List? ?? const [])) h.toString(),
      ];
      return (queue: queue, history: history);
    } catch (_) {
      return (queue: <LearningFact>[], history: <String>[]);
    }
  }

  Future<void> save({
    required List<LearningFact> queue,
    required List<String> history,
  }) async {
    try {
      final trimmed = history.length > maxHistory
          ? history.sublist(history.length - maxHistory)
          : history;
      final file = await _file();
      final tmp = File('${file.path}.tmp');
      await tmp.writeAsString(
        jsonEncode({
          'queue': queue.take(maxQueue).map((f) => f.toJson()).toList(),
          'history': trimmed,
        }),
        flush: true,
      );
      await tmp.rename(file.path);
    } catch (_) {}
  }
}

/// Notification ids for the "did you know" lines.
class LearningFactIds {
  LearningFactIds._();

  /// Scheduled facts use base + day offset (0..[daysAhead]-1). The id after
  /// that range is used by the debug "show now" button.
  static const int base = 6300;
  static const int daysAhead = 3;
}
