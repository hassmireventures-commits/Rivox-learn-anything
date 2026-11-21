import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:ai_quiz_app/core/services/learning_news.dart';
import 'package:ai_quiz_app/core/services/notification_history_store.dart';
import 'package:ai_quiz_app/core/services/reminder_preferences.dart';

const _rss = '''<?xml version="1.0" encoding="UTF-8"?>
<rss version="2.0"><channel><title>"RBI" - Google News</title>
<item>
  <title>RBI keeps repo rate unchanged at 6.5% for the ninth time - The Hindu</title>
  <link>https://news.google.com/rss/articles/abc123</link>
  <pubDate>Sat, 21 Nov 2026 06:30:00 GMT</pubDate>
  <description>&lt;a href="x"&gt;RBI keeps repo rate&lt;/a&gt;</description>
  <source url="https://www.thehindu.com">The Hindu</source>
</item>
<item>
  <title><![CDATA[Banks told to tighten KYC checks &amp; report faster - Mint]]></title>
  <link>https://news.google.com/rss/articles/def456</link>
  <pubDate>Fri, 20 Nov 2026 02:00:00 GMT</pubDate>
  <source url="https://www.livemint.com">Mint</source>
</item>
<item>
  <title>Too short - X</title>
  <link>https://news.google.com/rss/articles/zzz</link>
  <pubDate>Sat, 21 Nov 2026 06:00:00 GMT</pubDate>
</item>
<item>
  <title>Old story from last month about the repo rate - Old Paper</title>
  <link>https://news.google.com/rss/articles/old</link>
  <pubDate>Mon, 19 Oct 2026 06:00:00 GMT</pubDate>
  <source url="https://old.example">Old Paper</source>
</item>
</channel></rss>''';

void main() {
  bellListTests();
  newsReaderTests();
  final now = DateTime.utc(2026, 11, 21, 9, 30);

  group('rss parsing', () {
    final items = LearningNewsText.parseRss(_rss, topic: 'RBI');

    test('reads headline, source, link and date; skips short headlines', () {
      expect(items.length, 3);
      expect(items.first.headline, 'RBI keeps repo rate unchanged at 6.5% for the ninth time');
      expect(items.first.source, 'The Hindu');
      expect(items.first.link, 'https://news.google.com/rss/articles/abc123');
      expect(items.first.publishedAt, DateTime.utc(2026, 11, 21, 6, 30));
    });

    test('decodes CDATA and entities', () {
      expect(items[1].headline, 'Banks told to tighten KYC checks & report faster');
      expect(items[1].source, 'Mint');
    });

    test('garbage gives no items', () {
      expect(LearningNewsText.parseRss('not xml', topic: 'x'), isEmpty);
      expect(LearningNewsText.parseRss('<item><title>only a title that is long enough</title></item>', topic: 'x'), isEmpty);
    });
  });

  group('choosing a story', () {
    final items = LearningNewsText.parseRss(_rss, topic: 'RBI');

    test('takes the newest story inside 72 hours', () {
      final pick = LearningNewsText.pickFresh(items, seenKeys: {}, now: now);
      expect(pick?.source, 'The Hindu');
    });

    test('never repeats a story already sent', () {
      final seen = {items.first.key};
      final pick = LearningNewsText.pickFresh(items, seenKeys: seen, now: now);
      expect(pick?.source, 'Mint');
    });

    test('old stories are never sent as news', () {
      final seen = {items[0].key, items[1].key};
      expect(LearningNewsText.pickFresh(items, seenKeys: seen, now: now), isNull);
    });

    test('nothing at all is better than filler', () {
      expect(LearningNewsText.pickFresh(const [], seenKeys: {}, now: now), isNull);
    });
  });

  group('the two lines', () {
    final item = LearningNewsText.parseRss(_rss, topic: 'Indian Banking').first;

    test('headline first, then where and when', () {
      expect(item.body(now: now).split('\n'), [
        'RBI keeps repo rate unchanged at 6.5% for the ninth time',
        'The Hindu, 3h ago',
      ]);
      expect(item.title, 'In the news: Indian Banking');
    });

    test('a long headline is cut to one line without a dash', () {
      final long = 'A very long headline ' * 12;
      final cut = LearningNewsText.shorten(long.trim());
      expect(cut.length, lessThanOrEqualTo(LearningNewsText.maxHeadline));
      expect(cut.endsWith('…'), isTrue);
    });

    test('ages read naturally', () {
      final t = DateTime.utc(2026, 11, 21, 12);
      expect(LearningNewsText.ago(t, now: t), 'just now');
      expect(LearningNewsText.ago(t.subtract(const Duration(minutes: 20)), now: t), '20 min ago');
      expect(LearningNewsText.ago(t.subtract(const Duration(hours: 5)), now: t), '5h ago');
      expect(LearningNewsText.ago(t.subtract(const Duration(hours: 30)), now: t), 'yesterday');
      expect(LearningNewsText.ago(t.subtract(const Duration(days: 3)), now: t), '3 days ago');
    });

    test('no em dashes survive cleaning', () {
      expect(LearningNewsText.clean('Rates hold — for now'), isNot(contains('—')));
    });
  });

  group('what has been sent', () {
    late Directory dir;
    late Future<Directory> Function() original;
    setUp(() async {
      dir = await Directory.systemTemp.createTemp('news_store_test');
      original = LearningNewsStore.instance.directoryProvider;
      LearningNewsStore.instance.directoryProvider = () async => dir;
    });
    tearDown(() async {
      LearningNewsStore.instance.directoryProvider = original;
      await dir.delete(recursive: true);
    });

    test('remembers stories and the day, so there is one a day', () async {
      await LearningNewsStore.instance.markSent('story one', '2026-11-21');
      final loaded = await LearningNewsStore.instance.load();
      expect(loaded.keys, {'story one'});
      expect(loaded.lastDay, '2026-11-21');
    });

    test('a missing file means nothing sent yet', () async {
      final loaded = await LearningNewsStore.instance.load();
      expect(loaded.keys, isEmpty);
      expect(loaded.lastDay, isEmpty);
    });
  });

  test('news is on by default, adjustable, and survives a round trip', () {
    final p = ReminderPreferences();
    expect(p.newsEnabled, isTrue);
    expect(p.newsHour, 9);
    final back = ReminderPreferences.fromJson(p.copyWith(newsEnabled: false, newsHour: 18).toJson());
    expect(back.newsEnabled, isFalse);
    expect(back.newsHour, 18);
    expect(ReminderPreferences.fromJson({}).newsEnabled, isTrue);
  });
}

// The bell list: saved notification quizzes, facts and news.
void bellListTests() {
  group('bell list (notification history)', () {
    late Directory dir;
    late Future<Directory> Function() original;
    setUp(() async {
      dir = await Directory.systemTemp.createTemp('history_store_test');
      original = NotificationHistoryStore.instance.directoryProvider;
      NotificationHistoryStore.instance.directoryProvider = () async => dir;
      NotificationHistoryStore.instance.resetForTest();
    });
    tearDown(() async {
      NotificationHistoryStore.instance.directoryProvider = original;
      NotificationHistoryStore.instance.resetForTest();
      await dir.delete(recursive: true);
    });

    final store = NotificationHistoryStore.instance;

    test('a scheduled quiz stays hidden until it is delivered', () async {
      await store.upsert(
        id: 'quick:future',
        kind: 'quick',
        title: 'Q?',
        body: 'A) x',
        payload: 'qa:{}',
        at: DateTime.now().add(const Duration(hours: 5)),
      );
      expect(await store.list(), isEmpty);
      await store.upsert(
        id: 'quick:past',
        kind: 'quick',
        title: 'Q2?',
        body: 'A) y',
        payload: 'qa:{2}',
        at: DateTime.now().subtract(const Duration(hours: 1)),
      );
      expect((await store.list()).map((e) => e.id), ['quick:past']);
    });

    test('rescheduling the same slot updates one row and keeps it read', () async {
      final at = DateTime.now().subtract(const Duration(hours: 2));
      await store.upsert(id: 'quick:1', kind: 'quick', title: 'old', body: '', payload: 'qa:1', at: at);
      await store.markRead('quick:1');
      await store.upsert(id: 'quick:1', kind: 'quick', title: 'new', body: '', payload: 'qa:1', at: at);
      final items = await store.list();
      expect(items.length, 1);
      expect(items.single.title, 'new');
      expect(items.single.read, isTrue);
    });

    test('answering from the notification marks the saved copy read', () async {
      await store.upsert(
        id: 'quick:2',
        kind: 'quick',
        title: 'Q',
        body: '',
        payload: 'qa:{"q":"x"}',
        at: DateTime.now().subtract(const Duration(minutes: 5)),
      );
      await store.markReadByPayload('qa:{"q":"x"}');
      expect((await store.list()).single.read, isTrue);
    });

    test('undelivered items that no longer match the schedule are dropped, delivered ones kept', () async {
      final soon = DateTime.now().add(const Duration(hours: 3));
      final past = DateTime.now().subtract(const Duration(hours: 3));
      await store.upsert(id: 'fact:soon', kind: 'fact', title: 't', body: 'b', payload: '/ask', at: soon);
      await store.upsert(id: 'fact:past', kind: 'fact', title: 't', body: 'b', payload: '/ask', at: past);
      await store.dropUndelivered('fact');
      expect((await store.list()).map((e) => e.id), ['fact:past']);
      // The future one is gone for good, not just hidden.
      store.resetForTest();
      await store.upsert(id: 'fact:keep', kind: 'fact', title: 't', body: 'b', payload: '/ask', at: soon);
      await store.dropUndelivered('fact', keepIds: {'fact:keep'});
      store.resetForTest();
      expect((await store.list()).map((e) => e.id), ['fact:past']);
    });

    test('unknown kinds are not kept', () async {
      final item = await store.add(kind: 'generation', title: 't', body: 'b');
      expect(item.read, isTrue);
      expect(await store.list(), isEmpty);
    });
  });
}

void newsReaderTests() {
  group('news opens inside the app', () {
    test('the route carries the link and title, and only web links are readable', () {
      final route = newsReaderRoute('https://example.com/a?b=1&c=2', title: 'Rates hold');
      final uri = Uri.parse(route);
      expect(uri.path, '/news');
      expect(uri.queryParameters['u'], 'https://example.com/a?b=1&c=2');
      expect(uri.queryParameters['t'], 'Rates hold');
      expect(isReadableNewsUrl('https://news.google.com/rss/articles/x'), isTrue);
      expect(isReadableNewsUrl('http://example.com/a'), isTrue);
      expect(isReadableNewsUrl('intent://scan/#Intent;end'), isFalse);
      expect(isReadableNewsUrl('javascript:alert(1)'), isFalse);
      expect(isReadableNewsUrl(''), isFalse);
    });
  });
}
