import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:ai_quiz_app/core/knowledge_graph/content_theme_extractor.dart';
import 'package:ai_quiz_app/core/knowledge_graph/content_theme_store.dart';
import 'package:ai_quiz_app/core/knowledge_graph/knowledge_graph.dart';
import 'package:ai_quiz_app/core/services/agentic/goal_content_validation_agent.dart';
import 'package:ai_quiz_app/core/services/agentic/goal_content_validation_result.dart';

const _news =
    'The Reserve Bank of India raised the repo rate on Friday. The repo rate '
    'affects home loans. Reserve Bank officials said inflation is easing. UPI '
    'payments crossed a record this month, UPI volumes grew.';

void main() {
  group('ContentThemeExtractor', () {
    test('finds names and repeated phrases, not filler', () {
      final themes = ContentThemeExtractor.extract(_news);
      expect(themes, contains('Reserve Bank'));
      expect(themes, contains('repo rate'));
      expect(themes, contains('UPI'));
      expect(themes.map((t) => t.toLowerCase()), isNot(contains('the')));
      expect(themes.map((t) => t.toLowerCase()), isNot(contains('friday')));
    });

    test('a theme inside a longer one is not listed twice', () {
      final themes = ContentThemeExtractor.extract(_news);
      expect(themes, isNot(contains('Reserve')));
    });

    test('the learner\'s own goal word is not a theme by itself', () {
      final themes = ContentThemeExtractor.extract(
        'Digitisation matters. Digitisation changes how Digitisation reaches branches.',
        ignore: ['Digitisation'],
      );
      expect(themes.map((t) => t.toLowerCase()), isNot(contains('digitisation')));
    });

    test('web page furniture is not a theme', () {
      final themes = ContentThemeExtractor.extract(
        'Main Page Wikipedia Edit Search. Wikipedia Edit Search. Wikipedia the free encyclopedia.',
      );
      expect(themes.map((t) => t.toLowerCase()), isNot(contains('wikipedia')));
      expect(themes.map((t) => t.toLowerCase()), isNot(contains('edit')));
    });

    test('empty or short text gives no themes and the limit is respected', () {
      expect(ContentThemeExtractor.extract(''), isEmpty);
      expect(ContentThemeExtractor.extract('Hello.'), isEmpty);
      expect(ContentThemeExtractor.extract(_news, limit: 2), hasLength(2));
    });
  });

  group('ContentThemeStore.aggregate', () {
    final now = DateTime(2026, 11, 28);

    ContentThemeEntry entry(int daysAgo, List<String> terms, {String title = 't'}) =>
        ContentThemeEntry(
          at: now.subtract(Duration(days: daysAgo)),
          kind: 'article',
          title: '$title$daysAgo',
          terms: terms,
        );

    test('a theme in several items outranks one in a single item', () {
      final themes = ContentThemeStore.aggregate([
        entry(1, ['Repo rate', 'UPI']),
        entry(2, ['repo rate', 'NPA']),
        entry(3, ['Repo Rate']),
      ], now: now);
      expect(themes.first.term.toLowerCase(), 'repo rate');
      expect(themes.first.mentions, 3);
      expect(themes.map((t) => t.term), containsAll(['UPI', 'NPA']));
    });

    test('among equal mentions the more recent item ranks first', () {
      final themes = ContentThemeStore.aggregate([
        entry(20, ['Old theme']),
        entry(1, ['New theme']),
      ], now: now);
      expect(themes.first.term, 'New theme');
    });

    test('items older than the window are ignored', () {
      final themes = ContentThemeStore.aggregate([
        entry(45, ['Ancient theme']),
        entry(1, ['Fresh theme']),
      ], now: now);
      expect(themes.map((t) => t.term), ['Fresh theme']);
    });

    test('the limit is respected', () {
      final themes = ContentThemeStore.aggregate([
        entry(1, ['a1', 'b1', 'c1', 'd1']),
      ], now: now, limit: 2);
      expect(themes, hasLength(2));
    });
  });

  group('ContentThemeStore on disk', () {
    late Directory dir;

    setUp(() async {
      dir = await Directory.systemTemp.createTemp('themes');
      ContentThemeStore.directoryOverride = dir;
    });

    tearDown(() async {
      ContentThemeStore.directoryOverride = null;
      await dir.delete(recursive: true);
    });

    test('records what was shown and reports the common themes', () async {
      final store = ContentThemeStore.instance;
      await store.record(kind: 'news', title: 'Repo rate raised', text: _news);
      await store.record(
        kind: 'article',
        title: 'How the repo rate works',
        text: 'The repo rate is the rate at which the Reserve Bank lends. The repo rate steers loans.',
      );
      final themes = await store.topThemes();
      expect(themes, isNotEmpty);
      final repo = themes.firstWhere((t) => t.term.toLowerCase() == 'repo rate');
      expect(repo.mentions, 2);
      // Seen in both items, so it is among the most common themes.
      expect(themes.first.mentions, 2);
    });

    test('the same item seen again replaces the earlier entry', () async {
      final store = ContentThemeStore.instance;
      await store.record(kind: 'news', title: 'Same headline', text: _news);
      await store.record(kind: 'news', title: 'Same headline', text: _news);
      final themes = await store.topThemes();
      expect(themes.every((t) => t.mentions == 1), isTrue);
    });

    test('a missing or broken file means no themes, not an error', () async {
      expect(await ContentThemeStore.instance.topThemes(), isEmpty);
      await File('${dir.path}/content_themes_v1.json').writeAsString('{broken');
      expect(await ContentThemeStore.instance.topThemes(), isEmpty);
    });
  });

  group('knowledge graph use of themes', () {
    test('the prompt block lists what the learner has been reading', () {
      const snapshot = LearnerKnowledgeSnapshot(
        primaryGoal: 'Indian banking',
        goals: ['Indian banking'],
        goalContext: '',
        goalMode: 'learning',
        contentThemes: ['Repo rate', 'UPI', 'Reserve Bank'],
      );
      final block = snapshot.promptBlock(task: 'quiz');
      expect(block, contains('articles and news'));
      expect(block, contains('Repo rate, UPI, Reserve Bank'));
    });

    test('with no themes the prompt block has no reading line', () {
      const snapshot = LearnerKnowledgeSnapshot(
        primaryGoal: 'Indian banking',
        goals: ['Indian banking'],
        goalContext: '',
        goalMode: 'learning',
      );
      expect(snapshot.promptBlock(task: 'quiz'), isNot(contains('articles and news')));
    });

    test('a theme of content shown is picked without a second goal check', () {
      const snapshot = LearnerKnowledgeSnapshot(
        primaryGoal: 'Indian banking',
        goals: ['Indian banking'],
        goalContext: '',
        goalMode: 'learning',
        candidates: [
          TopicCandidate(
            label: 'Repo rate',
            score: 60,
            reasons: [TopicCandidateReason.contentTheme],
          ),
        ],
      );
      final pick = LearnerKnowledgeGraphService.pickValidatedTopicWithAgent(
        snapshot,
        _RejectEverything(),
      );
      expect(pick.topic, 'Repo rate');
      expect(pick.usedFallback, isFalse);
    });

    test('an ordinary candidate still goes through the check', () {
      const snapshot = LearnerKnowledgeSnapshot(
        primaryGoal: 'Indian banking',
        goals: ['Indian banking'],
        goalContext: '',
        goalMode: 'learning',
        candidates: [TopicCandidate(label: 'Cooking', score: 60, reasons: [])],
      );
      final pick = LearnerKnowledgeGraphService.pickValidatedTopicWithAgent(
        snapshot,
        _RejectEverything(),
      );
      expect(pick.usedFallback, isTrue);
    });

    test('labels that differ only in case or plural are one label', () {
      expect(
        LearnerKnowledgeGraphService.labelKey('Repo Rates'),
        LearnerKnowledgeGraphService.labelKey('repo rate'),
      );
      expect(
        LearnerKnowledgeGraphService.labelKey('Bank, Reserve!'),
        isNot(LearnerKnowledgeGraphService.labelKey('Reserve Bank')),
      );
      expect(LearnerKnowledgeGraphService.labelKey('  '), isEmpty);
    });
  });
}

class _RejectEverything extends GoalContentValidationAgent {
  _RejectEverything() : super(llmManager: null);

  @override
  GoalContentValidationResult validateGenerationTopic({
    required String goal,
    required String topic,
    List<String> goalTopics = const [],
  }) {
    return GoalContentValidationResult.rejected('rejected');
  }
}
