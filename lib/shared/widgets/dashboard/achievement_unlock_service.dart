import '../../../core/services/achievement_unlock_store.dart';
import '../../../data/local/repositories/stats_repository.dart';
import 'achievement_badges.dart';

/// Detects newly earned badges and persists first-unlock moments.
class AchievementUnlockService {
  AchievementUnlockService._();

  /// Returns badges that became unlocked since the last persisted snapshot.
  static Future<List<AchievementDef>> syncNewUnlocks(DashboardStats stats) async {
    var stored = await AchievementUnlockStore.readAll();
    final now = DateTime.now();

    // First run after install/upgrade: record already-earned badges silently.
    if (stored.isEmpty) {
      final bootstrap = <String, DateTime>{};
      for (final def in kAchievements) {
        if (def.isUnlocked(stats)) bootstrap[def.id] = now;
      }
      if (bootstrap.isNotEmpty) {
        await AchievementUnlockStore.writeAll(bootstrap);
      }
      stored = bootstrap;
    }

    final updated = Map<String, DateTime>.from(stored);
    final fresh = <AchievementDef>[];

    for (final def in kAchievements) {
      if (!def.isUnlocked(stats)) continue;
      if (updated.containsKey(def.id)) continue;
      updated[def.id] = now;
      fresh.add(def);
    }

    if (fresh.isNotEmpty) {
      await AchievementUnlockStore.writeAll(updated);
    }
    return fresh;
  }

  static Future<DateTime?> unlockedAt(String achievementId) async {
    final all = await AchievementUnlockStore.readAll();
    return all[achievementId];
  }

  static Future<Map<String, DateTime>> allUnlockTimes() => AchievementUnlockStore.readAll();
}
