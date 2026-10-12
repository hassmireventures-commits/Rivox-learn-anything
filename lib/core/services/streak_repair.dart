import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

/// One missed day, once a month, can be filled by answering a question.
class StreakRepair {
  StreakRepair._();

  static DateTime day(DateTime value) => DateTime(value.year, value.month, value.day);

  static DateTime yesterday(DateTime today) {
    final now = day(today);
    return DateTime(now.year, now.month, now.day - 1);
  }

  /// True when the run was alive the day before yesterday, yesterday is empty,
  /// and this calendar month has not already used the repair.
  static bool eligible({
    required Iterable<DateTime> activity,
    required DateTime today,
    DateTime? lastUsed,
  }) {
    final days = activity.map(day).toSet();
    final now = day(today);
    final missed = yesterday(now);
    final prior = DateTime(missed.year, missed.month, missed.day - 1);
    if (days.contains(missed) || !days.contains(prior)) return false;
    if (lastUsed != null && lastUsed.year == now.year && lastUsed.month == now.month) {
      return false;
    }
    return true;
  }
}

/// The last granted repair. [day] is the missed day that now counts.
class StreakRepairRecord {
  const StreakRepairRecord({required this.usedAt, required this.day});

  final DateTime usedAt;
  final DateTime day;
}

class StreakRepairLog {
  StreakRepairLog._();

  static Future<File> _file() async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/streak_repair.json');
  }

  static Future<StreakRepairRecord?> read() async {
    try {
      final file = await _file();
      if (!file.existsSync()) return null;
      final decoded = jsonDecode(await file.readAsString());
      if (decoded is! Map) return null;
      final usedAt = DateTime.tryParse(decoded['usedAt']?.toString() ?? '');
      final day = DateTime.tryParse(decoded['day']?.toString() ?? '');
      if (usedAt == null || day == null) return null;
      return StreakRepairRecord(usedAt: usedAt, day: StreakRepair.day(day));
    } catch (_) {
      return null;
    }
  }

  static Future<void> grant(DateTime missedDay) async {
    final record = {
      'usedAt': DateTime.now().toIso8601String(),
      'day': StreakRepair.day(missedDay).toIso8601String(),
    };
    await (await _file()).writeAsString(jsonEncode(record));
  }
}
