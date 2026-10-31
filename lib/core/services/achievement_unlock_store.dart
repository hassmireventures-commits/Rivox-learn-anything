import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

/// Persisted first-unlock timestamps for milestone badges (JSON, local-first).
class AchievementUnlockRecord {
  const AchievementUnlockRecord({required this.achievementId, required this.unlockedAt});

  final String achievementId;
  final DateTime unlockedAt;

  Map<String, dynamic> toJson() => {
        'id': achievementId,
        'at': unlockedAt.toIso8601String(),
      };

  factory AchievementUnlockRecord.fromJson(Map<String, dynamic> json) {
    return AchievementUnlockRecord(
      achievementId: json['id']?.toString() ?? '',
      unlockedAt: DateTime.tryParse(json['at']?.toString() ?? '') ?? DateTime.now(),
    );
  }
}

class AchievementUnlockStore {
  AchievementUnlockStore._();

  static const _fileName = 'achievement_unlocks_v1.json';

  static Future<File> _file() async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/$_fileName');
  }

  static Future<Map<String, DateTime>> readAll() async {
    try {
      final file = await _file();
      if (!await file.exists()) return {};
      final decoded = jsonDecode(await file.readAsString());
      if (decoded is! List) return {};
      final map = <String, DateTime>{};
      for (final raw in decoded) {
        if (raw is! Map) continue;
        final rec = AchievementUnlockRecord.fromJson(Map<String, dynamic>.from(raw));
        if (rec.achievementId.isEmpty) continue;
        map[rec.achievementId] = rec.unlockedAt;
      }
      return map;
    } catch (_) {
      return {};
    }
  }

  static Future<void> writeAll(Map<String, DateTime> unlocks) async {
    final list = unlocks.entries
        .map(
          (e) => AchievementUnlockRecord(achievementId: e.key, unlockedAt: e.value).toJson(),
        )
        .toList();
    final file = await _file();
    await file.writeAsString(jsonEncode(list));
  }
}
