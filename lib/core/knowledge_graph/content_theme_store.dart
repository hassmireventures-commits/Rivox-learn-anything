import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

import 'content_theme_extractor.dart';

/// One theme the learner keeps meeting in what they were shown.
class ContentTheme {
  const ContentTheme({required this.term, required this.mentions, required this.score});

  final String term;

  /// In how many different articles or headlines it came up.
  final int mentions;

  /// Mentions weighted toward recent ones.
  final double score;
}

/// The themes of one article or headline, as stored.
class ContentThemeEntry {
  const ContentThemeEntry({
    required this.at,
    required this.kind,
    required this.title,
    required this.terms,
  });

  final DateTime at;

  /// `article` or `news`.
  final String kind;
  final String title;
  final List<String> terms;

  Map<String, dynamic> toJson() => {
        'at': at.toIso8601String(),
        'kind': kind,
        'title': title,
        'terms': terms,
      };

  static ContentThemeEntry? fromJson(Map<String, dynamic> json) {
    final at = DateTime.tryParse(json['at']?.toString() ?? '');
    final terms = json['terms'];
    if (at == null || terms is! List) return null;
    return ContentThemeEntry(
      at: at,
      kind: json['kind']?.toString() ?? 'article',
      title: json['title']?.toString() ?? '',
      terms: terms.map((t) => t.toString()).where((t) => t.trim().isNotEmpty).toList(),
    );
  }
}

/// Remembers the main themes of the articles and news shown to the learner, on
/// the device, so the knowledge graph can steer daily quizzes, module quizzes
/// and the daily pack toward what they have been reading. Nothing leaves the
/// device.
class ContentThemeStore {
  ContentThemeStore._();

  static final ContentThemeStore instance = ContentThemeStore._();

  static const int maxEntries = 60;
  static const Duration window = Duration(days: 30);

  /// Tests point the store at a temporary folder.
  @visibleForTesting
  static Directory? directoryOverride;

  Future<File> _file() async {
    final dir = directoryOverride ?? await getApplicationDocumentsDirectory();
    return File('${dir.path}/content_themes_v1.json');
  }

  Future<List<ContentThemeEntry>> _load() async {
    try {
      final file = await _file();
      if (!file.existsSync()) return [];
      final decoded = jsonDecode(await file.readAsString());
      if (decoded is! List) return [];
      return decoded
          .whereType<Map>()
          .map((m) => ContentThemeEntry.fromJson(Map<String, dynamic>.from(m)))
          .whereType<ContentThemeEntry>()
          .toList();
    } catch (_) {
      return [];
    }
  }

  /// Reads [text] (the headline, the summary, the article body) and keeps its
  /// themes. The same [title] seen again replaces the earlier entry. [ignore]
  /// holds the learner's goal words, which are not themes by themselves.
  Future<void> record({
    required String kind,
    required String title,
    required String text,
    Iterable<String> ignore = const [],
    DateTime? now,
  }) async {
    try {
      final terms = ContentThemeExtractor.extract('$title. $text', ignore: ignore);
      if (terms.isEmpty) return;
      final entries = await _load();
      entries.removeWhere((e) => e.kind == kind && e.title == title);
      entries.add(
        ContentThemeEntry(at: now ?? DateTime.now(), kind: kind, title: title, terms: terms),
      );
      final kept = entries.length > maxEntries
          ? entries.sublist(entries.length - maxEntries)
          : entries;
      await (await _file()).writeAsString(jsonEncode(kept.map((e) => e.toJson()).toList()));
    } catch (_) {
      // Themes are a hint for steering; never fail the caller for them.
    }
  }

  /// The themes that come up most across what was shown recently.
  Future<List<ContentTheme>> topThemes({int limit = 10, DateTime? now}) async {
    return aggregate(await _load(), now: now ?? DateTime.now(), limit: limit);
  }

  /// Themes across [entries]: a theme in several different items outranks one
  /// in a single item, and recent items count for more.
  static List<ContentTheme> aggregate(
    List<ContentThemeEntry> entries, {
    required DateTime now,
    int limit = 10,
  }) {
    final cutoff = now.subtract(window);
    final mentions = <String, int>{};
    final score = <String, double>{};
    final shown = <String, String>{};
    for (final e in entries) {
      if (e.at.isBefore(cutoff)) continue;
      final ageDays = now.difference(e.at).inHours / 24.0;
      final recency = 1.0 / (1.0 + (ageDays < 0 ? 0 : ageDays) / 10.0);
      for (final term in e.terms.toSet()) {
        final key = term.toLowerCase();
        mentions[key] = (mentions[key] ?? 0) + 1;
        score[key] = (score[key] ?? 0) + recency;
        shown.putIfAbsent(key, () => term);
      }
    }
    final themes = [
      for (final key in mentions.keys)
        ContentTheme(term: shown[key]!, mentions: mentions[key]!, score: score[key]!),
    ]..sort((a, b) {
        final byMentions = b.mentions.compareTo(a.mentions);
        return byMentions != 0 ? byMentions : b.score.compareTo(a.score);
      });
    return themes.take(limit).toList();
  }
}
