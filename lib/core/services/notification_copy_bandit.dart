import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

/// Local wording test for the three study notifications.
///
/// Each kind has a few titles. Until one is opened, the title changes by
/// day. After that, the title people open most stays. Ties rotate among
/// the tied titles. Nothing leaves the device.
class NotificationCopyBandit {
  const NotificationCopyBandit._();

  static const variants = <String, List<String>>{
    'quick': [
      'Quick question',
      'One minute, one question',
      'Your daily question',
    ],
    'streak': [
      'Keep your streak going',
      'One question saves today',
      'Protect your streak',
    ],
    'daily': [
      "Today's pick is ready",
      'A short read for today',
      'Your daily pick',
    ],
  };

  /// [opens] is one count per variant. [dayIndex] only matters while the
  /// best count is shared (including when nothing has been opened yet).
  static int pickIndex({
    required List<int> opens,
    required int variantCount,
    required int dayIndex,
  }) {
    if (variantCount <= 0) return 0;
    final counts = [
      for (var i = 0; i < variantCount; i++) i < opens.length ? opens[i] : 0,
    ];
    var best = 0;
    for (final n in counts) {
      if (n > best) best = n;
    }
    final winners = <int>[
      for (var i = 0; i < counts.length; i++)
        if (counts[i] == best) i,
    ];
    if (winners.length == 1) return winners.first;
    final slot = dayIndex.abs() % winners.length;
    return winners[slot];
  }
}

/// Remembers open counts and which title is currently scheduled.
class NotificationCopyStore {
  NotificationCopyStore({File? file}) : _fileOverride = file;

  static final instance = NotificationCopyStore();

  final File? _fileOverride;
  Future<void> _tail = Future<void>.value();

  Future<T> _serialized<T>(Future<T> Function() body) {
    final run = _tail.then((_) => body());
    _tail = run.then((_) {}, onError: (_) {});
    return run;
  }

  Future<File> _file() async {
    final override = _fileOverride;
    if (override != null) return override;
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/notification_copy.json');
  }

  /// Title to show now. Remembers it as the one a later open should credit.
  Future<String> pick(String kind) {
    return _serialized(() async {
      final titles = NotificationCopyBandit.variants[kind];
      if (titles == null || titles.isEmpty) return '';
      final state = await _read();
      final entry = _entry(state, kind, titles.length);
      final index = NotificationCopyBandit.pickIndex(
        opens: entry.opens,
        variantCount: titles.length,
        dayIndex: _dayIndex(),
      );
      entry.pending = index;
      state[kind] = entry.toJson();
      await _write(state);
      return titles[index];
    });
  }

  /// Credits the title that was scheduled for [kind]. No-op until [pick].
  Future<void> recordOpen(String kind) {
    return _serialized(() async {
      final titles = NotificationCopyBandit.variants[kind];
      if (titles == null || titles.isEmpty) return;
      final state = await _read();
      final raw = state[kind];
      if (raw is! Map || !raw.containsKey('pending')) return;
      final entry = _entry(state, kind, titles.length);
      final pending = entry.pending;
      if (pending == null || pending < 0 || pending >= entry.opens.length) return;
      entry.opens[pending] = entry.opens[pending] + 1;
      state[kind] = entry.toJson();
      await _write(state);
    });
  }

  int _dayIndex() => DateTime.now().toUtc().difference(DateTime.utc(2026, 1, 1)).inDays;

  _CopyEntry _entry(Map<String, dynamic> state, String kind, int count) {
    final raw = state[kind];
    if (raw is! Map) return _CopyEntry.fresh(count);
    final opensRaw = raw['opens'];
    final opens = <int>[
      for (var i = 0; i < count; i++)
        if (opensRaw is List && i < opensRaw.length && opensRaw[i] is num)
          (opensRaw[i] as num).toInt()
        else
          0,
    ];
    final pending = raw['pending'];
    return _CopyEntry(
      opens: opens,
      pending: pending is num ? pending.toInt() : null,
    );
  }

  Future<Map<String, dynamic>> _read() async {
    try {
      final file = await _file();
      if (!await file.exists()) return {};
      final decoded = jsonDecode(await file.readAsString());
      if (decoded is Map) return Map<String, dynamic>.from(decoded);
    } catch (_) {}
    return {};
  }

  Future<void> _write(Map<String, dynamic> state) async {
    final file = await _file();
    await file.writeAsString(jsonEncode(state));
  }
}

class _CopyEntry {
  _CopyEntry({required this.opens, required this.pending});

  factory _CopyEntry.fresh(int count) => _CopyEntry(
        opens: List<int>.filled(count, 0),
        pending: null,
      );

  final List<int> opens;
  int? pending;

  Map<String, dynamic> toJson() => {
        'opens': opens,
        if (pending != null) 'pending': pending,
      };
}
