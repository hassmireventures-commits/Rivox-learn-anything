import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

/// One real news item about something the learner studies.
class NewsItem {
  const NewsItem({
    required this.headline,
    required this.source,
    required this.link,
    required this.publishedAt,
    required this.topic,
  });

  final String headline;
  final String source;
  final String link;
  final DateTime publishedAt;
  final String topic;

  /// Stable key to recognise the same story again.
  String get key => LearningNewsText.key(headline);

  /// The notification title.
  String get title => topic.isEmpty ? 'In the news' : 'In the news: $topic';

  /// The two lines of the notification: the headline, then where and when.
  String body({DateTime? now}) =>
      '${LearningNewsText.shorten(headline)}\n${source.isEmpty ? '' : '$source, '}${LearningNewsText.ago(publishedAt, now: now)}';
}

/// Pure helpers for news text, so they can be tested without a network.
abstract final class LearningNewsText {
  static const int maxHeadline = 110;

  /// Collapses spaces, and removes dash punctuation (house style) and emoji.
  static String clean(String raw) {
    var s = raw
        .replaceAll(RegExp(r'<[^>]*>'), ' ')
        .replaceAll('&amp;', '&')
        .replaceAll('&quot;', '"')
        .replaceAll('&#39;', "'")
        .replaceAll('&apos;', "'")
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll('—', ', ')
        .replaceAll('–', '-');
    s = s.replaceAll(
      RegExp(r'[\u{1F000}-\u{1FFFF}\u{2600}-\u{27BF}\u{FE0F}]', unicode: true),
      '',
    );
    return s.replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  /// A headline fits on one line of a notification.
  static String shorten(String headline) {
    if (headline.length <= maxHeadline) return headline;
    final cut = headline.substring(0, maxHeadline - 1);
    final space = cut.lastIndexOf(' ');
    return '${(space > 60 ? cut.substring(0, space) : cut).trimRight()}…';
  }

  static String key(String headline) =>
      headline.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), ' ').trim();

  /// "5 min ago", "3h ago", "yesterday", "2 days ago".
  static String ago(DateTime at, {DateTime? now}) {
    final d = (now ?? DateTime.now()).difference(at);
    if (d.inMinutes < 1) return 'just now';
    if (d.inMinutes < 60) return '${d.inMinutes} min ago';
    if (d.inHours < 24) return '${d.inHours}h ago';
    if (d.inDays == 1) return 'yesterday';
    return '${d.inDays} days ago';
  }

  /// The headline part of a Google News title, "Headline - Source".
  static (String headline, String source) splitTitle(
    String title,
    String? source,
  ) {
    final t = clean(title);
    final src = clean(source ?? '');
    if (src.isNotEmpty && t.endsWith(' - $src')) {
      return (t.substring(0, t.length - src.length - 3).trim(), src);
    }
    final i = t.lastIndexOf(' - ');
    if (i > 20 && src.isEmpty) {
      return (t.substring(0, i).trim(), t.substring(i + 3).trim());
    }
    return (t, src);
  }

  static final _months = {
    'jan': 1,
    'feb': 2,
    'mar': 3,
    'apr': 4,
    'may': 5,
    'jun': 6,
    'jul': 7,
    'aug': 8,
    'sep': 9,
    'oct': 10,
    'nov': 11,
    'dec': 12,
  };

  /// RFC 822 dates as used in RSS: "Sun, 21 Nov 2026 08:30:00 GMT".
  static DateTime? parseRssDate(String raw) {
    final m = RegExp(
      r'(\d{1,2})\s+([A-Za-z]{3})[a-z]*\s+(\d{4})\s+(\d{2}):(\d{2})(?::(\d{2}))?',
    ).firstMatch(raw);
    if (m == null) return null;
    final month = _months[m.group(2)!.toLowerCase()];
    if (month == null) return null;
    return DateTime.utc(
      int.parse(m.group(3)!),
      month,
      int.parse(m.group(1)!),
      int.parse(m.group(4)!),
      int.parse(m.group(5)!),
      int.tryParse(m.group(6) ?? '0') ?? 0,
    );
  }

  /// News items from an RSS document. Items without a headline, link or date
  /// are skipped.
  static List<NewsItem> parseRss(String xml, {required String topic}) {
    final out = <NewsItem>[];
    for (final m in RegExp(r'<item>([\s\S]*?)</item>').allMatches(xml)) {
      final body = m.group(1)!;
      String? tag(String name) {
        final t = RegExp('<$name[^>]*>([\\s\\S]*?)</$name>').firstMatch(body);
        var v = t?.group(1);
        if (v == null) return null;
        final cdata = RegExp(r'<!\[CDATA\[([\s\S]*?)\]\]>').firstMatch(v);
        if (cdata != null) v = cdata.group(1)!;
        return v.trim();
      }

      final title = tag('title');
      final link = tag('link');
      final date = tag('pubDate');
      if (title == null || link == null || date == null) continue;
      final at = parseRssDate(date);
      if (at == null) continue;
      final (headline, source) = splitTitle(title, tag('source'));
      if (headline.length < 20) continue;
      out.add(
        NewsItem(
          headline: headline,
          source: source,
          link: link.trim(),
          publishedAt: at,
          topic: topic,
        ),
      );
    }
    return out;
  }

  /// The freshest unseen item: published within [maxAge], not in [seenKeys],
  /// newest first.
  static NewsItem? pickFresh(
    List<NewsItem> items, {
    required Set<String> seenKeys,
    DateTime? now,
    Duration maxAge = const Duration(hours: 72),
  }) {
    final at = now ?? DateTime.now();
    final fresh =
        items
            .where(
              (i) =>
                  !seenKeys.contains(i.key) &&
                  at.difference(i.publishedAt) <= maxAge,
            )
            .where(
              (i) => !i.publishedAt.isAfter(at.add(const Duration(hours: 1))),
            )
            .toList()
          ..sort((a, b) => b.publishedAt.compareTo(a.publishedAt));
    return fresh.isEmpty ? null : fresh.first;
  }
}

/// Fetches real headlines about a topic from the public Google News RSS
/// search, which needs no key. Quiet on failure.
class LearningNewsFetcher {
  LearningNewsFetcher({Dio? dio}) : _dio = dio ?? Dio();

  final Dio _dio;

  Future<List<NewsItem>> fetch(
    String topic, {
    String country = 'IN',
    String language = 'en',
  }) async {
    try {
      final q = Uri.encodeQueryComponent('$topic when:3d');
      final url =
          'https://news.google.com/rss/search?q=$q&hl=$language-$country&gl=$country&ceid=$country:$language';
      final res = await _dio.get<String>(
        url,
        options: Options(
          responseType: ResponseType.plain,
          receiveTimeout: const Duration(seconds: 12),
          sendTimeout: const Duration(seconds: 12),
        ),
      );
      return LearningNewsText.parseRss(res.data ?? '', topic: topic);
    } catch (_) {
      return const [];
    }
  }
}

/// What has been sent, so the same story is never sent twice and there is at
/// most one a day. A small JSON file, like the other stores.
class LearningNewsStore {
  LearningNewsStore._();
  static final instance = LearningNewsStore._();

  static const _fileName = 'learning_news.json';
  static const int maxKeys = 200;

  @visibleForTesting
  Future<Directory> Function() directoryProvider =
      getApplicationDocumentsDirectory;

  Future<File> _file() async =>
      File('${(await directoryProvider()).path}/$_fileName');

  Future<({Set<String> keys, String lastDay})> load() async {
    try {
      final file = await _file();
      if (!file.existsSync()) return (keys: <String>{}, lastDay: '');
      final json = jsonDecode(await file.readAsString());
      if (json is! Map) return (keys: <String>{}, lastDay: '');
      return (
        keys: {
          for (final k in (json['keys'] as List? ?? const [])) k.toString(),
        },
        lastDay: json['lastDay']?.toString() ?? '',
      );
    } catch (_) {
      return (keys: <String>{}, lastDay: '');
    }
  }

  Future<void> markSent(String key, String day) async {
    try {
      final cur = await load();
      final keys = [...cur.keys, key];
      final trimmed = keys.length > maxKeys
          ? keys.sublist(keys.length - maxKeys)
          : keys;
      final file = await _file();
      final tmp = File('${file.path}.tmp');
      await tmp.writeAsString(
        jsonEncode({'keys': trimmed, 'lastDay': day}),
        flush: true,
      );
      await tmp.rename(file.path);
    } catch (_) {}
  }

  static String dayKey(DateTime d) => '${d.year}-${d.month}-${d.day}';
}

/// Where a news link is opened: inside the app, on the news reader page, never
/// in the browser. Used by the notification, the bell list and anywhere else a
/// news story is tapped.
String newsReaderRoute(String url, {String title = ''}) {
  final q = StringBuffer('/news?u=${Uri.encodeQueryComponent(url)}');
  if (title.trim().isNotEmpty) {
    q.write('&t=${Uri.encodeQueryComponent(title.trim())}');
  }
  return q.toString();
}

/// True for a link the news reader may load.
bool isReadableNewsUrl(String url) {
  final uri = Uri.tryParse(url.trim());
  return uri != null &&
      (uri.scheme == 'https' || uri.scheme == 'http') &&
      uri.host.isNotEmpty;
}
