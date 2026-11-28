import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';

import 'arxiv_source.dart';
import 'europe_pmc_source.dart';
import 'gutendex_source.dart';
import 'open_knowledge_client.dart';
import 'open_knowledge_models.dart';
import 'open_knowledge_service.dart';
import 'wikipedia_source.dart';

/// One readable article from an open source, ready to show in the daily pack.
class OpenArticle {
  const OpenArticle({
    required this.source,
    required this.title,
    required this.summary,
    required this.url,
  });

  final String source;
  final String title;
  final String summary;
  final String url;
}

/// Finds articles for a topic across the free, open sources, so the daily pack
/// is not always one Wikipedia page.
///
/// Every source here has a stable, allow-listed host (the in-app reader and the
/// link check only accept those): Wikipedia, Simple English Wikipedia,
/// Wikibooks and Wikiversity for any topic, plus arXiv, Europe PMC and Project
/// Gutenberg when the topic is science, medicine or literature. No key is
/// needed for any of them.
class OpenArticleFinder {
  OpenArticleFinder({
    Dio? dio,
    WikipediaSource? wikipedia,
    ArxivSource? arxiv,
    EuropePmcSource? europePmc,
    GutendexSource? gutendex,
  })  : _dio = dio ?? OpenKnowledgeClient.create(),
        _wikipedia = wikipedia ?? WikipediaSource(),
        _arxiv = arxiv ?? ArxivSource(),
        _europePmc = europePmc ?? EuropePmcSource(),
        _gutendex = gutendex ?? GutendexSource();

  final Dio _dio;
  final WikipediaSource _wikipedia;
  final ArxivSource _arxiv;
  final EuropePmcSource _europePmc;
  final GutendexSource _gutendex;

  /// MediaWiki sites searched with the same query, as (label, host).
  static const mediaWikiSites = <(String, String)>[
    ('Simple Wikipedia', 'simple.wikipedia.org'),
    ('Wikibooks', 'en.wikibooks.org'),
    ('Wikiversity', 'en.wikiversity.org'),
  ];

  static const _stop = {
    'the', 'and', 'for', 'with', 'from', 'into', 'its', 'are', 'how', 'what',
    'about', 'basics', 'introduction', 'overview', 'guide', 'learn', 'learning',
  };

  /// Content words of [text] (lower case, plural endings folded).
  static Set<String> words(String text) {
    final out = <String>{};
    for (final raw in text.toLowerCase().split(RegExp(r'[^a-z0-9]+'))) {
      if (raw.length < 3 || _stop.contains(raw)) continue;
      out.add(_stem(raw));
    }
    return out;
  }

  /// A light stem: plural and the endings -ing and -ed, so "banking", "banks"
  /// and "banked" meet at "bank".
  static String _stem(String raw) {
    var w = raw;
    if (w.length > 3 && w.endsWith('s') && !w.endsWith('ss')) {
      w = w.substring(0, w.length - 1);
    }
    if (w.length > 5 && w.endsWith('ing')) return w.substring(0, w.length - 3);
    if (w.length > 4 && w.endsWith('ed')) return w.substring(0, w.length - 2);
    return w;
  }

  /// True when the article shares at least one content word with the [topic].
  /// The sources rank by relevance already; this drops a hit that only matched
  /// on something incidental.
  static bool isRelevant(String topic, String title, String summary) {
    final topicWords = words(topic);
    if (topicWords.isEmpty) return true;
    final articleWords = words('$title $summary');
    return topicWords.any(articleWords.contains);
  }

  /// Days since 1970 for a `yyyy-m-d` key, so the choice below is stable for a
  /// whole day and changes the next.
  static int dayNumber(String dateKey) {
    final parts = dateKey.split('-').map(int.tryParse).toList();
    if (parts.length != 3 || parts.any((p) => p == null)) return 0;
    return DateTime.utc(parts[0]!, parts[1]!, parts[2]!)
        .difference(DateTime.utc(1970))
        .inDays;
  }

  /// Today's pick: the sources take turns by day, and an article whose URL is
  /// in [excludeUrls] (shown recently) is skipped. Null when nothing is left.
  static OpenArticle? pick(
    List<OpenArticle> candidates, {
    required String dateKey,
    Set<String> excludeUrls = const {},
  }) {
    final usable = candidates.where((c) => !excludeUrls.contains(c.url)).toList();
    if (usable.isEmpty) return null;
    final sources = <String>[];
    for (final c in usable) {
      if (!sources.contains(c.source)) sources.add(c.source);
    }
    final source = sources[dayNumber(dateKey) % sources.length];
    return usable.firstWhere((c) => c.source == source);
  }

  /// Relevant articles from every source that answers in time.
  Future<List<OpenArticle>> candidates(String topic) async {
    final t = topic.trim();
    if (t.isEmpty) return const [];
    final jobs = <Future<List<OpenArticle>>>[
      _fromWikipedia(t),
      for (final site in mediaWikiSites) _fromMediaWiki(site.$1, site.$2, t),
      if (OpenKnowledgeService.topicIsStem(t)) _fromHit(() => _arxiv.findPaper(t)),
      if (OpenKnowledgeService.topicIsBiomedical(t))
        _fromHit(() => _europePmc.findArticle(t)),
      if (OpenKnowledgeService.topicIsLiterature(t))
        _fromHit(() => _gutendex.findBook(t)),
    ];
    final lists = await Future.wait(
      jobs.map(
        (j) => j
            .timeout(
              const Duration(seconds: 9),
              onTimeout: () => const <OpenArticle>[],
            )
            .catchError((Object _) => const <OpenArticle>[]),
      ),
    );
    final seen = <String>{};
    final out = <OpenArticle>[];
    for (final list in lists) {
      for (final a in list) {
        if (a.title.trim().isEmpty || a.summary.trim().length < 40) continue;
        if (!isRelevant(t, a.title, a.summary)) continue;
        if (seen.add(a.url)) out.add(a);
      }
    }
    return out;
  }

  Future<List<OpenArticle>> _fromWikipedia(String topic) async {
    final hits = await _wikipedia.searchArticles(topic, limit: 4);
    return hits.map(_fromOpenHit).whereType<OpenArticle>().toList();
  }

  Future<List<OpenArticle>> _fromHit(
    Future<OpenKnowledgeHit?> Function() find,
  ) async {
    final hit = await find();
    final article = hit == null ? null : _fromOpenHit(hit);
    return article == null ? const [] : [article];
  }

  static OpenArticle? _fromOpenHit(OpenKnowledgeHit hit) {
    final url = hit.url;
    if (url == null || url.isEmpty) return null;
    return OpenArticle(
      source: hit.source,
      title: hit.title,
      summary: _tidy(hit.summary),
      url: url.replaceFirst('http://', 'https://'),
    );
  }

  Future<List<OpenArticle>> _fromMediaWiki(
    String label,
    String host,
    String topic,
  ) async {
    final uri = Uri.https(host, '/w/api.php', {
      'action': 'query',
      'generator': 'search',
      'gsrsearch': topic,
      'gsrlimit': '5',
      'gsrnamespace': '0',
      'prop': 'extracts|info',
      'exintro': '1',
      'explaintext': '1',
      'exlimit': '5',
      'exchars': '450',
      'inprop': 'url',
      'format': 'json',
      'formatversion': '2',
    });
    final res = await _dio.getUri(uri);
    return parseMediaWiki(res.data, label);
  }

  /// Articles from a MediaWiki `generator=search` response, best match first.
  static List<OpenArticle> parseMediaWiki(dynamic data, String label) {
    Map<String, dynamic>? map;
    if (data is Map) map = Map<String, dynamic>.from(data);
    if (data is String) {
      try {
        final decoded = jsonDecode(data);
        if (decoded is Map) map = Map<String, dynamic>.from(decoded);
      } catch (_) {}
    }
    final query = map?['query'];
    final pages = query is Map ? query['pages'] : null;
    if (pages is! List) return const [];
    final parsed = <({int index, OpenArticle article})>[];
    for (final p in pages) {
      if (p is! Map) continue;
      final title = p['title']?.toString().trim() ?? '';
      final url = p['fullurl']?.toString().trim() ?? '';
      final extract = _tidy(p['extract']?.toString() ?? '');
      if (title.isEmpty || !url.startsWith('https://') || extract.length < 40) {
        continue;
      }
      parsed.add((
        index: (p['index'] as num?)?.toInt() ?? 999,
        article: OpenArticle(
          source: label,
          title: title,
          summary: extract,
          url: url,
        ),
      ));
    }
    parsed.sort((a, b) => a.index.compareTo(b.index));
    return parsed.map((e) => e.article).toList();
  }

  static String _tidy(String text) {
    final t = text.replaceAll(RegExp(r'\s+'), ' ').trim();
    return t.length > 220 ? '${t.substring(0, 217)}...' : t;
  }
}
