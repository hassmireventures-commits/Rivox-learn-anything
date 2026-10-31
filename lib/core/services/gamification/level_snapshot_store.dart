import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

/// Remembers last seen level so we only nudge on a real level-up.
class LevelSnapshotStore {
  LevelSnapshotStore._();

  static const _fileName = 'level_snapshot_v1.json';

  static Future<File> _file() async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/$_fileName');
  }

  static Future<int?> readLevel() async {
    try {
      final file = await _file();
      if (!await file.exists()) return null;
      final map = jsonDecode(await file.readAsString());
      if (map is! Map) return null;
      return map['level'] as int?;
    } catch (_) {
      return null;
    }
  }

  static Future<void> writeLevel(int level) async {
    final file = await _file();
    await file.writeAsString(jsonEncode({'level': level}));
  }

  /// Returns true the first time [level] exceeds the stored value.
  static Future<bool> noteLevel(int level) async {
    final prev = await readLevel();
    if (prev == null) {
      await writeLevel(level);
      return false;
    }
    if (level > prev) {
      await writeLevel(level);
      return true;
    }
    if (level != prev) await writeLevel(level);
    return false;
  }
}
