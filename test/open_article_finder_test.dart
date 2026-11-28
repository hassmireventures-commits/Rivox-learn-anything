import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ai_quiz_app/core/constants/official_learning_domains.dart';
import 'package:ai_quiz_app/core/services/open_knowledge/open_article_finder.dart';
import 'package:ai_quiz_app/core/services/open_knowledge/wikipedia_source.dart';

class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter(this.handler);

  final ResponseBody? Function(RequestOptions options) handler;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    return handler(options) ?? _json({}, 404);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody _json(Object body, [int status = 200]) => ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );

Map<String, dynamic> _mediaWiki(String title, String url, String extract, int index) => {
      'query': {
        'pages': [
          {'title': title, 'fullurl': url, 'extract': extract, 'index': index},
        ],
      },
    };

void main() {
  const long = 'A longer plain explanation of how banks take deposits and lend money to people and firms.';

  group('parseMediaWiki', () {
    test('reads title, url and extract and orders by search rank', () {
      final articles = OpenArticleFinder.parseMediaWiki({
        'query': {
          'pages': [
            {'title': 'Second', 'fullurl': 'https://en.wikibooks.org/wiki/Second', 'extract': long, 'index': 2},
            {'title': 'First', 'fullurl': 'https://en.wikibooks.org/wiki/First', 'extract': long, 'index': 1},
          ],
        },
      }, 'Wikibooks');
      expect(articles.map((a) => a.title), ['First', 'Second']);
      expect(articles.first.source, 'Wikibooks');
    });

    test('skips pages with no extract, a short extract or a non-https url', () {
      final articles = OpenArticleFinder.parseMediaWiki({
        'query': {
          'pages': [
            {'title': 'Empty', 'fullurl': 'https://en.wikibooks.org/wiki/Empty', 'extract': '', 'index': 1},
            {'title': 'Short', 'fullurl': 'https://en.wikibooks.org/wiki/Short', 'extract': 'Too short.', 'index': 2},
            {'title': 'Http', 'fullurl': 'http://en.wikibooks.org/wiki/Http', 'extract': long, 'index': 3},
            {'title': 'Good', 'fullurl': 'https://en.wikibooks.org/wiki/Good', 'extract': long, 'index': 4},
          ],
        },
      }, 'Wikibooks');
      expect(articles.map((a) => a.title), ['Good']);
    });

    test('an unexpected response gives no articles instead of throwing', () {
      expect(OpenArticleFinder.parseMediaWiki('not json', 'Wikibooks'), isEmpty);
      expect(OpenArticleFinder.parseMediaWiki({'error': 'x'}, 'Wikibooks'), isEmpty);
      expect(OpenArticleFinder.parseMediaWiki(null, 'Wikibooks'), isEmpty);
    });
  });

  group('pick', () {
    const a = OpenArticle(source: 'Wikipedia', title: 'A', summary: long, url: 'https://en.wikipedia.org/wiki/A');
    const b = OpenArticle(source: 'Wikibooks', title: 'B', summary: long, url: 'https://en.wikibooks.org/wiki/B');
    const c = OpenArticle(source: 'Wikiversity', title: 'C', summary: long, url: 'https://en.wikiversity.org/wiki/C');

    test('the sources take turns from one day to the next', () {
      final picked = {
        for (var day = 1; day <= 6; day++)
          OpenArticleFinder.pick([a, b, c], dateKey: '2026-11-$day')!.source,
      };
      expect(picked, {'Wikipedia', 'Wikibooks', 'Wikiversity'});
    });

    test('the same day always gives the same pick', () {
      expect(
        OpenArticleFinder.pick([a, b, c], dateKey: '2026-11-20')!.url,
        OpenArticleFinder.pick([a, b, c], dateKey: '2026-11-20')!.url,
      );
    });

    test('a recently shown article is skipped, and nothing left gives null', () {
      final day = OpenArticleFinder.pick([a, b], dateKey: '2026-11-20')!;
      final other = OpenArticleFinder.pick(
        [a, b],
        dateKey: '2026-11-20',
        excludeUrls: {day.url},
      )!;
      expect(other.url, isNot(day.url));
      expect(
        OpenArticleFinder.pick([a, b], dateKey: '2026-11-20', excludeUrls: {a.url, b.url}),
        isNull,
      );
    });
  });

  group('relevance and dates', () {
    test('an article that shares a content word with the topic is relevant', () {
      expect(OpenArticleFinder.isRelevant('Indian banking', 'Banking in India', long), isTrue);
      expect(OpenArticleFinder.isRelevant('Indian banking', 'Seed storage', 'Seeds kept cold for decades.'), isFalse);
    });

    test('day numbers rise by one per day and a bad key is zero', () {
      expect(
        OpenArticleFinder.dayNumber('2026-11-21') - OpenArticleFinder.dayNumber('2026-11-20'),
        1,
      );
      expect(OpenArticleFinder.dayNumber('nonsense'), 0);
    });
  });

  group('allowed hosts', () {
    test('the open sources can be opened in the app', () {
      for (final host in [
        'simple.wikipedia.org',
        'en.wikibooks.org',
        'en.wikiversity.org',
        'arxiv.org',
        'europepmc.org',
        'www.gutenberg.org',
      ]) {
        expect(OfficialLearningDomains.isAllowedDoc(host), isTrue, reason: host);
      }
      expect(OfficialLearningDomains.isAllowedDoc('example.com'), isFalse);
    });
  });

  group('candidates', () {
    Dio dioWith(ResponseBody? Function(RequestOptions o) handler) =>
        Dio()..httpClientAdapter = _FakeAdapter(handler);

    ResponseBody? serve(RequestOptions o) {
      final host = o.uri.host;
      if (host == 'en.wikipedia.org' && o.uri.path.endsWith('/w/api.php')) {
        return _json(['banking', ['Banking in India'], <String>[], <String>[]]);
      }
      if (host == 'en.wikipedia.org' && o.uri.path.contains('/page/summary/')) {
        return _json({
          'type': 'standard',
          'title': 'Banking in India',
          'extract': long,
          'content_urls': {
            'desktop': {'page': 'https://en.wikipedia.org/wiki/Banking_in_India'},
          },
        });
      }
      if (host == 'simple.wikipedia.org') {
        return _json(_mediaWiki('Bank', 'https://simple.wikipedia.org/wiki/Bank', long, 1));
      }
      if (host == 'en.wikibooks.org') {
        return _json(_mediaWiki('Banking basics', 'https://en.wikibooks.org/wiki/Banking_basics', long, 1));
      }
      if (host == 'en.wikiversity.org') {
        return _json({}, 500);
      }
      return null;
    }

    test('gathers articles from several sources and survives one failing', () async {
      final dio = dioWith(serve);
      final finder = OpenArticleFinder(dio: dio, wikipedia: WikipediaSource(dio: dio));
      final found = await finder.candidates('Indian banking');
      expect(found.map((a) => a.source).toSet(), {'Wikipedia', 'Simple Wikipedia', 'Wikibooks'});
      expect(found.every((a) => a.url.startsWith('https://')), isTrue);
    });

    test('nothing is returned for an empty topic or when every source fails', () async {
      final dio = dioWith((_) => _json({}, 500));
      final finder = OpenArticleFinder(dio: dio, wikipedia: WikipediaSource(dio: dio));
      expect(await finder.candidates('   '), isEmpty);
      expect(await finder.candidates('Zebra herding'), isEmpty);
    });
  });
}
