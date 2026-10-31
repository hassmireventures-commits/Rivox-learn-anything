import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

/// Best quiz accuracy per topic (local bragging rights, not a leaderboard).
class TopicBestStore {
  TopicBestStore._();

  static const _fileName = 'topic_best_accuracy_v1.json';

  static Future<File> _file() async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/$_fileName');
  }

  static Future<Map<String, double>> _readMap() async {
    try {
      final file = await _file();
      if (!await file.exists()) return {};
      final decoded = jsonDecode(await file.readAsString());
      if (decoded is! Map) return {};
      return decoded.map((k, v) => MapEntry(k.toString(), (v as num).toDouble()));
    } catch (_) {
      return {};
    }
  }

  static Future<void> _writeMap(Map<String, double> map) async {
    final file = await _file();
    await file.writeAsString(jsonEncode(map));
  }

  /// Updates stored best; returns true if this [accuracy] beats the old best for [topic].
  static Future<bool> recordBest({required String topic, required double accuracy}) async {
    final key = topic.trim().toLowerCase();
    if (key.isEmpty) return false;
    final map = await _readMap();
    final prev = map[key];
    if (prev != null && accuracy <= prev) return false;
    map[key] = accuracy;
    await _writeMap(map);
    return prev == null || accuracy > prev;
  }

  static Future<double?> bestFor(String topic) async {
    final map = await _readMap();
    return map[topic.trim().toLowerCase()];
  }
}
