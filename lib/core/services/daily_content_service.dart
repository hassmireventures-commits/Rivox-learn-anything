import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../../core/ai_platform/ai_request_pipeline.dart';
import '../../core/ai_platform/rag_context_builder.dart';
import '../../core/knowledge_graph/content_theme_store.dart';
import '../../core/knowledge_graph/learner_knowledge_graph_service.dart';
import '../../data/local/repositories/knowledge_repository.dart';
import '../../data/local/repositories/learner_repository.dart';
import '../../data/local/repositories/quiz_repository.dart';
import '../../data/remote/ai/input_kind_prompt.dart';
import '../../data/remote/ai/resource_link_validator.dart';
import '../error/app_exception.dart';
import 'agentic/goal_content_validation_agent.dart';
import 'daily_content_fallbacks.dart';
import 'daily_content_quality.dart';
import 'goal_topic_resolver.dart';
import 'language_exam_resources.dart';
import 'learner_goal_guard.dart';
import 'skill_articles.dart';
import 'llm_manager.dart';
import 'open_knowledge/open_article_finder.dart';
import 'open_knowledge/open_knowledge_service.dart';
import 'video_chapter.dart';

class DailyContentItem {
  const DailyContentItem({
    required this.dateKey,
    required this.type,
    required this.title,
    required this.url,
    required this.summary,
    required this.topic,
    this.youtubeVideoId,
    this.chapters,
  });

  final String dateKey;
  final String type; // article | video
  final String title;
  final String url;
  final String summary;
  final String topic;
  final String? youtubeVideoId;

  /// B35 — AI-derived chapter markers, cached once generated. Null means
  /// "not yet attempted"; an empty list means "attempted, no usable
  /// transcript was found" — both render the same (no chapter row).
  final List<VideoChapter>? chapters;

  DailyContentItem copyWithChapters(List<VideoChapter> chapters) =>
      DailyContentItem(
        dateKey: dateKey,
        type: type,
        title: title,
        url: url,
        summary: summary,
        topic: topic,
        youtubeVideoId: youtubeVideoId,
        chapters: chapters,
      );

  Map<String, dynamic> toJson() => {
    'date': dateKey,
    'type': type,
    'title': title,
    'url': url,
    'summary': summary,
    'topic': topic,
    'youtubeVideoId': youtubeVideoId,
    if (chapters != null) 'chapters': chapters!.map((c) => c.toJson()).toList(),
  };

  factory DailyContentItem.fromJson(Map<String, dynamic> json) {
    final chaptersRaw = json['chapters'];
    return DailyContentItem(
      dateKey: json['date']?.toString() ?? '',
      type: json['type']?.toString() ?? 'article',
      title: json['title']?.toString() ?? '',
      url: json['url']?.toString() ?? '',
      summary: json['summary']?.toString() ?? '',
      topic: json['topic']?.toString() ?? '',
      youtubeVideoId: json['youtubeVideoId']?.toString(),
      chapters: chaptersRaw is List
          ? chaptersRaw
                .whereType<Map>()
                .map((m) => VideoChapter.fromJson(Map<String, dynamic>.from(m)))
                .whereType<VideoChapter>()
                .toList()
          : null,
    );
  }
}

/// Today's validated study pack: exactly one article + one video when complete.
class DailyContentPack {
  const DailyContentPack({
    required this.dateKey,
    required this.topic,
    this.article,
    this.video,
    this.recentArticleUrls = const [],
    this.recentVideoIds = const [],
  });

  final String dateKey;
  final String topic;
  final DailyContentItem? article;
  final DailyContentItem? video;

  /// Article URLs shown in recent daily packs (oldest first, capped), kept
  /// across days so a fixed topic doesn't resolve to the same article every
  /// time. See [DailyContentService.kMaxRecentArticleUrls].
  final List<String> recentArticleUrls;

  /// YouTube video IDs from recent daily packs (oldest first, capped).
  final List<String> recentVideoIds;

  DailyContentPack copyWithVideo(DailyContentItem video) => DailyContentPack(
    dateKey: dateKey,
    topic: topic,
    article: article,
    video: video,
    recentArticleUrls: recentArticleUrls,
    recentVideoIds: recentVideoIds,
  );

  bool get isComplete => DailyContentQuality.isPackUsable(this);

  List<DailyContentItem> get items => [
    if (article != null && article!.url.isNotEmpty) article!,
    if (video != null && video!.url.isNotEmpty) video!,
  ];

  Map<String, dynamic> toJson() => {
    'date': dateKey,
    'topic': topic,
    'article': article?.toJson(),
    'video': video?.toJson(),
    'recentArticleUrls': recentArticleUrls,
    'recentVideoIds': recentVideoIds,
  };

  factory DailyContentPack.fromJson(Map<String, dynamic> json) {
    // Legacy single-item file: { type, url, ... }
    if (json.containsKey('url') &&
        json.containsKey('type') &&
        !json.containsKey('article')) {
      final item = DailyContentItem.fromJson(json);
      return DailyContentPack(
        dateKey: item.dateKey,
        topic: item.topic,
        article: item.type == 'article' ? item : null,
        video: item.type == 'video' ? item : null,
      );
    }
    DailyContentItem? article;
    DailyContentItem? video;
    final a = json['article'];
    final v = json['video'];
    if (a is Map) {
      article = DailyContentItem.fromJson(Map<String, dynamic>.from(a));
    }
    if (v is Map) {
      video = DailyContentItem.fromJson(Map<String, dynamic>.from(v));
    }
    final recentRaw = json['recentArticleUrls'];
    final recentArticleUrls = recentRaw is List
        ? recentRaw
              .map((e) => e?.toString() ?? '')
              .where((e) => e.isNotEmpty)
              .toList()
        : <String>[];
    final recentVideoRaw = json['recentVideoIds'];
    final recentVideoIds = recentVideoRaw is List
        ? recentVideoRaw
              .map((e) => e?.toString() ?? '')
              .where((e) => e.length == 11)
              .toList()
        : <String>[];
    return DailyContentPack(
      dateKey:
          json['date']?.toString() ?? article?.dateKey ?? video?.dateKey ?? '',
      topic: json['topic']?.toString() ?? article?.topic ?? video?.topic ?? '',
      article: article,
      video: video,
      recentArticleUrls: recentArticleUrls,
      recentVideoIds: recentVideoIds,
    );
  }
}

/// AI-picked daily article + video for an on-goal topic. Persists to JSON (not Isar).
class DailyContentService {
  DailyContentService({
    required this.quizRepository,
    required this.learnerRepository,
    required this.llmManager,
    required this.knowledgeGraphService,
    required this.aiPipeline,
    required this.knowledgeRepository,
    this.openArticleFinder,
  });

  /// Tests pass a fake; the app uses the real open sources.
  final OpenArticleFinder? openArticleFinder;
  late final OpenArticleFinder _openArticles =
      openArticleFinder ?? OpenArticleFinder();

  final QuizRepository quizRepository;
  final LearnerRepository learnerRepository;
  final LlmManager llmManager;
  final LearnerKnowledgeGraphService knowledgeGraphService;
  final AiRequestPipeline aiPipeline;
  final KnowledgeRepository knowledgeRepository;
  static final GoalContentValidationAgent _validator =
      GoalContentValidationAgent();

  static const _fileName = 'daily_content_v1.json';
  static const _maxAttempts = 4;

  /// How many recently-shown article URLs to remember (oldest evicted first).
  static const kMaxRecentArticleUrls = 14;
  static const kMaxRecentVideoIds = 14;

  Future<File> _file() async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/$_fileName');
  }

  /// Reads the persisted recent-article-URL history regardless of whether
  /// the persisted pack matches today's date (unlike [findTodaysPack], which
  /// discards stale packs) — this history must survive across days.
  Future<List<String>> _readRecentDailyTopics() async {
    try {
      final file = await _file();
      if (!await file.exists()) return const [];
      final decoded = jsonDecode(await file.readAsString());
      if (decoded is! Map) return const [];
      final pack = DailyContentPack.fromJson(
        Map<String, dynamic>.from(decoded),
      );
      final topic = pack.topic.trim();
      return topic.isEmpty ? const [] : [topic];
    } catch (_) {
      return const [];
    }
  }

  Future<({List<String> articleUrls, List<String> videoIds})>
  _readRecentHistory() async {
    try {
      final file = await _file();
      if (!await file.exists()) {
        return (articleUrls: const <String>[], videoIds: const <String>[]);
      }
      final decoded = jsonDecode(await file.readAsString());
      if (decoded is! Map) {
        return (articleUrls: const <String>[], videoIds: const <String>[]);
      }
      final pack = DailyContentPack.fromJson(
        Map<String, dynamic>.from(decoded),
      );
      return (
        articleUrls: pack.recentArticleUrls,
        videoIds: pack.recentVideoIds,
      );
    } catch (_) {
      return (articleUrls: const <String>[], videoIds: const <String>[]);
    }
  }

  /// Appends [url] to [existing] (moving it to the end if already present)
  /// and evicts the oldest entries past [kMaxRecentArticleUrls].
  static List<String> _withRecentUrl(List<String> existing, String? url) {
    if (url == null || url.isEmpty) return existing;
    final updated = [...existing.where((u) => u != url), url];
    if (updated.length > kMaxRecentArticleUrls) {
      return updated.sublist(updated.length - kMaxRecentArticleUrls);
    }
    return updated;
  }

  static List<String> _withRecentVideoId(
    List<String> existing,
    String? videoId,
  ) {
    final id = videoId?.trim();
    if (id == null || id.length != 11) return existing;
    final updated = [...existing.where((v) => v != id), id];
    if (updated.length > kMaxRecentVideoIds) {
      return updated.sublist(updated.length - kMaxRecentVideoIds);
    }
    return updated;
  }

  String _dateKey(DateTime dt) => '${dt.year}-${dt.month}-${dt.day}';

  Future<DailyContentPack?> findTodaysPack() async {
    try {
      final file = await _file();
      if (!await file.exists()) return null;
      final decoded = jsonDecode(await file.readAsString());
      if (decoded is! Map) return null;
      final pack = DailyContentPack.fromJson(
        Map<String, dynamic>.from(decoded),
      );
      if (pack.dateKey != _dateKey(DateTime.now())) return null;
      if (!pack.isComplete) {
        try {
          await file.delete();
        } catch (_) {}
        return null;
      }
      if (_isStaleExamOverview(pack)) return null;
      if (!DailyContentQuality.isPackUsable(pack)) {
        try {
          await file.delete();
        } catch (_) {}
        return null;
      }
      return pack;
    } catch (_) {
      return null;
    }
  }

  /// Legacy helper — returns the article when present, else the video.
  Future<DailyContentItem?> findTodaysContent() async {
    final pack = await findTodaysPack();
    if (pack == null) return null;
    return pack.article ?? pack.video;
  }

  Future<void> _persist(DailyContentPack pack) async {
    final file = await _file();
    await file.writeAsString(jsonEncode(pack.toJson()));
  }

  /// B35 — persists generated chapter markers onto today's video item, so
  /// they're computed once and read back on later views instead of
  /// re-fetched every time. Silently no-ops if today's pack (or its video)
  /// no longer exists — this is cache-population, never a required write.
  Future<void> saveVideoChapters(List<VideoChapter> chapters) async {
    try {
      final pack = await findTodaysPack();
      final video = pack?.video;
      if (pack == null || video == null) return;
      await _persist(pack.copyWithVideo(video.copyWithChapters(chapters)));
    } catch (_) {}
  }

  /// Deletes today's pack file (Settings reset / clear).
  Future<void> clearPersisted() async {
    try {
      final file = await _file();
      if (await file.exists()) await file.delete();
    } catch (_) {}
    try {
      final dir = await getApplicationDocumentsDirectory();
      final scheduler = File('${dir.path}/daily_content_scheduler.json');
      if (await scheduler.exists()) await scheduler.delete();
    } catch (_) {}
  }

  /// Ensures today's complete pack (1 article + 1 video). Returns null when
  /// goals missing, AI unavailable, or validation fails for either resource.
  Future<DailyContentPack?> ensureTodaysContent() async {
    final existing = await findTodaysPack();
    if (existing != null) return existing;

    final profile = await learnerRepository.getOrCreateProfile();
    if (!LearnerGoalGuard.hasUsableGoal(
      profile,
      learnerRepository: learnerRepository,
    )) {
      return null;
    }

    final goals = learnerRepository.goalsOf(profile);
    final recentDailyTopics = await _readRecentDailyTopics();
    final topicPick = await knowledgeGraphService.pickTopicForDailyPack(
      recentDailyTopics: recentDailyTopics,
    );
    final pickedTopic = topicPick.topic;
    if (pickedTopic.isEmpty) return null;

    final graphBlock = knowledgeGraphService.promptBlock(
      topicPick.snapshot,
      task: 'daily',
    );

    final resolver = GoalTopicResolver(llmManager: llmManager);
    final resolved = await resolver.resolve(pickedTopic);
    final resolvedTopic = resolved?.effectiveTopic ?? pickedTopic;
    var resolutionBlock = resolved?.promptBlock ?? '';

    final practiceTopic = SkillArticles.preferredTopic(
      resolved: resolvedTopic,
      picked: pickedTopic,
      goalContext: profile.goalContext,
      goals: goals,
    );
    final contentTopic = practiceTopic ?? resolvedTopic;

    final enabledSources = await knowledgeRepository.enabledSourceUuids(
      profile.goalMode,
    );
    final sourceTypes = await knowledgeRepository.enabledSourceTypes(
      profile.goalMode,
    );
    final ragFuture = aiPipeline.buildRag(
      AiRequestContext(
        task: 'daily',
        providerKey: 'pending',
        goalMode: profile.goalMode,
        topic: contentTopic,
        enabledSourceUuids: enabledSources,
        sourceTypes: sourceTypes,
        generationMode: enabledSources.isNotEmpty ? 'grounded' : null,
      ),
    );
    final openFuture =
        practiceTopic == null && !resolutionBlock.contains('OPEN KNOWLEDGE')
        ? OpenKnowledgeService()
              .gatherPromptContext(resolvedTopic)
              .timeout(const Duration(seconds: 6), onTimeout: () => '')
              .catchError((_) => '')
        : Future<String>.value('');
    final contextParts = await Future.wait<Object>([ragFuture, openFuture]);
    final rag = contextParts[0];
    final openBlock = contextParts[1] as String;
    resolutionBlock = [
      graphBlock,
      resolutionBlock,
      if (rag is RagContext && rag.promptBlock.isNotEmpty) rag.promptBlock,
      if (openBlock.isNotEmpty) openBlock,
    ].where((s) => s.isNotEmpty).join('\n\n');

    // Article URLs shown in recent packs — excluded below so a fixed topic
    // doesn't resolve to the same article every day.
    final history = await _readRecentHistory();
    final recentArticleUrls = history.articleUrls;
    final recentArticleUrlSet = recentArticleUrls.toSet();
    final recentVideoIds = history.videoIds;
    final recentVideoIdSet = recentVideoIds.toSet();

    final dateKey = _dateKey(DateTime.now());
    // The sources take turns: on most days one of the open sources (Simple
    // Wikipedia, Wikibooks, Wikiversity, arXiv, Europe PMC, Gutenberg) goes
    // first, on the others the model's pick from the curated hosts does, so
    // the pack is not always Wikipedia.
    final preferOpen = OpenArticleFinder.dayNumber(dateKey) % 3 != 0;
    var openTried = false;
    DailyContentItem? article;
    if (preferOpen) {
      openTried = true;
      article = await _openSourceArticle(
        contentTopic,
        dateKey,
        recentArticleUrlSet,
      );
    }
    article ??= await _generateValidated(
      type: 'article',
      topic: contentTopic,
      dateKey: dateKey,
      topicResolutionBlock: resolutionBlock,
      recentArticleUrls: recentArticleUrlSet,
    );
    var video = await _generateValidated(
      type: 'video',
      topic: contentTopic,
      dateKey: dateKey,
      topicResolutionBlock: resolutionBlock,
      recentVideoIds: recentVideoIdSet,
    );
    article ??= await DailyContentFallbacks.pick(
      type: 'article',
      topic: contentTopic,
      dateKey: dateKey,
      excludeUrls: recentArticleUrlSet,
    );
    video ??= await DailyContentFallbacks.pick(
      type: 'video',
      topic: contentTopic,
      dateKey: dateKey,
      excludeVideoIds: recentVideoIdSet,
    );
    article ??= await DailyContentFallbacks.pick(
      type: 'article',
      topic: contentTopic,
      dateKey: dateKey,
      trustedOnly: true,
      excludeUrls: recentArticleUrlSet,
    );
    video ??= await DailyContentFallbacks.pick(
      type: 'video',
      topic: contentTopic,
      dateKey: dateKey,
      trustedOnly: true,
      excludeVideoIds: recentVideoIdSet,
    );
    article ??= await DailyContentFallbacks.topicAwareMinimumArticle(
      topic: contentTopic,
      dateKey: dateKey,
      excludeUrls: recentArticleUrlSet,
    );
    video ??= await DailyContentFallbacks.topicAwareMinimumVideo(
      topic: contentTopic,
      dateKey: dateKey,
      excludeVideoIds: recentVideoIdSet,
    );
    if (!openTried) {
      article ??= await _openSourceArticle(
        contentTopic,
        dateKey,
        recentArticleUrlSet,
      );
    }

    // Everything above skips what was shown in the last two weeks. For a narrow
    // goal that can exclude the whole pool, which left no pack at all after
    // about a week. A repeat is better than an empty day, so ask again without
    // the exclusions, then on the goal itself.
    if (article == null || video == null) {
      article ??= await _openSourceArticle(contentTopic, dateKey, const {});
      article ??= await DailyContentFallbacks.topicAwareMinimumArticle(
        topic: contentTopic,
        dateKey: dateKey,
      );
      if (article == null && goals.isNotEmpty && goals.first != contentTopic) {
        article = await _openSourceArticle(goals.first, dateKey, const {});
        article ??= await DailyContentFallbacks.topicAwareMinimumArticle(
          topic: goals.first,
          dateKey: dateKey,
        );
      }
      video ??= await DailyContentFallbacks.topicAwareMinimumVideo(
        topic: contentTopic,
        dateKey: dateKey,
      );
      // A general study video only when the article shows the network works.
      if (article != null) {
        video ??= DailyContentFallbacks.offlineMinimumVideo(
          topic: contentTopic,
          dateKey: dateKey,
        );
      }
    }

    if (article != null && !DailyContentQuality.isArticleUsable(article)) {
      article = null;
    }
    if (video != null && !DailyContentQuality.isVideoUsable(video)) {
      video = null;
    }
    if (article == null || video == null) return null;

    final pack = DailyContentPack(
      dateKey: dateKey,
      topic: contentTopic,
      article: article,
      video: video,
      recentArticleUrls: _withRecentUrl(recentArticleUrls, article.url),
      recentVideoIds: _withRecentVideoId(
        recentVideoIds,
        video.youtubeVideoId ??
            ResourceLinkValidator.extractYouTubeId(video.url),
      ),
    );
    await _persist(pack);
    // The knowledge graph learns from what was shown (see ContentThemeStore).
    unawaited(_recordThemes(pack, goals));
    return pack;
  }

  /// Reads the pack's article (and notes the video's title) for its main
  /// themes, so later quizzes and packs can follow what the learner reads.
  /// Best effort: a page that will not load still contributes its summary.
  Future<void> _recordThemes(DailyContentPack pack, List<String> goals) async {
    try {
      final article = pack.article;
      if (article != null) {
        var body = '';
        try {
          body = await ResourceLinkValidator.fetchArticleText(
            article.url,
            maxChars: 6000,
          ).timeout(const Duration(seconds: 12), onTimeout: () => '');
        } catch (_) {}
        await ContentThemeStore.instance.record(
          kind: 'article',
          title: article.title,
          text: '${article.summary}. $body',
          ignore: goals,
        );
      }
      final video = pack.video;
      if (video != null) {
        await ContentThemeStore.instance.record(
          kind: 'video',
          title: video.title,
          text: video.summary,
          ignore: goals,
        );
      }
    } catch (_) {}
  }

  /// Today's article from the open sources, checked the same way as any other
  /// pick (allow-listed host, reachable, on topic, readable). Null when none of
  /// the first few candidates passes.
  Future<DailyContentItem?> _openSourceArticle(
    String topic,
    String dateKey,
    Set<String> excludeUrls,
  ) async {
    try {
      final all = await _openArticles.candidates(topic);
      final skip = {...excludeUrls};
      for (var i = 0; i < 4; i++) {
        final pick = OpenArticleFinder.pick(
          all,
          dateKey: dateKey,
          excludeUrls: skip,
        );
        if (pick == null) return null;
        skip.add(pick.url);
        final accepted = await ResourceLinkValidator.acceptDailyResource(
          type: 'article',
          url: pick.url,
          topic: topic,
          title: pick.title,
        );
        if (!accepted.ok) continue;
        if (!_validator
            .validateOpenKnowledgeArticle(
              goal: topic,
              title: pick.title,
              summary: pick.summary,
            )
            .approved) {
          continue;
        }
        final item = DailyContentItem(
          dateKey: dateKey,
          type: 'article',
          title: pick.title,
          url: accepted.url,
          summary: pick.summary,
          topic: topic,
        );
        if (DailyContentQuality.isArticleUsable(item)) return item;
      }
    } catch (_) {
      // An unreachable source is the same as no candidate.
    }
    return null;
  }

  Future<DailyContentItem?> _generateValidated({
    required String type,
    required String topic,
    required String dateKey,
    String topicResolutionBlock = '',
    Set<String> recentArticleUrls = const {},
    Set<String> recentVideoIds = const {},
  }) async {
    final avoidUrls = <String>{};
    final avoidVideoIds = <String>{...recentVideoIds};
    for (var attempt = 0; attempt < _maxAttempts; attempt++) {
      try {
        final raw = await llmManager.completeJson(
          userPrompt: type == 'video'
              ? _videoPrompt(topic, topicResolutionBlock: topicResolutionBlock)
              : _articlePrompt(
                  topic,
                  topicResolutionBlock: topicResolutionBlock,
                  avoidUrls: avoidUrls,
                ),
          systemPrompt:
              'You are a curriculum curator. Respond with a single valid JSON object only. No markdown.',
          recordBuiltinQuota: false,
          skipQuota: true,
        );
        final item = await _parseAndValidate(
          raw,
          expectedType: type,
          dateKey: dateKey,
          topic: topic,
        );
        if (item != null) {
          if (type == 'article') {
            if (recentArticleUrls.contains(item.url)) {
              avoidUrls.add(item.url);
              continue;
            }
            if (!DailyContentQuality.isArticleUsable(item)) continue;
          }
          if (type == 'video') {
            final vid =
                item.youtubeVideoId ??
                ResourceLinkValidator.extractYouTubeId(item.url);
            if (vid != null && avoidVideoIds.contains(vid)) {
              avoidVideoIds.add(vid);
              continue;
            }
            if (!DailyContentQuality.isVideoUsable(item)) continue;
          }
          return item;
        }
      } on NoProviderConfiguredException {
        break;
      } on ProviderUnavailableException {
        break;
      } on BuiltInQuotaExceededException {
        break;
      } catch (_) {
        // Retry on parse/validation failure.
      }
    }
    return DailyContentFallbacks.pick(
      type: type,
      topic: topic,
      dateKey: dateKey,
      excludeUrls: type == 'article' ? recentArticleUrls : const {},
      excludeVideoIds: type == 'video' ? recentVideoIds : const {},
    );
  }

  String _articlePrompt(
    String topic, {
    String topicResolutionBlock = '',
    Set<String> avoidUrls = const {},
  }) {
    if (LanguageExamResources.matches(topic)) {
      return '''
Pick one FREE article that teaches an IELTS skill, starting from the basics of that skill. Topic: "$topic".
Return a single JSON object only:
{"type":"article","title":"...","url":"https://...","summary":"1-2 sentences"}

Rules:
- The article must practice or explain a real task: reading question types, listening sections, writing task 1 or 2, or speaking parts 1–3.
- Do NOT pick a Wikipedia page, a page about the history of the exam, fees, or "what IELTS stands for".
- Use ONLY https URLs on: ieltsliz.com, takeielts.britishcouncil.org, www.ielts.org, ielts.idp.com
- Prefer this order when it is a new learner: reading techniques, then listening, then writing, then speaking.
- URL must be a real article page (not a homepage or search results).
${avoidUrls.isEmpty ? '' : '- Do not suggest any of these URLs again: ${avoidUrls.join(', ')}\n'}''';
    }
    if (SkillArticles.isPracticeTopic(topic)) {
      return '''
Pick one FREE lesson that teaches a skill for "$topic", starting from the basics of that skill.
Return a single JSON object only:
{"type":"article","title":"...","url":"https://...","summary":"1-2 sentences"}

Rules:
- The page must teach a task: a tutorial, a worked example, or the first chapter of an official guide.
- Do NOT pick a Wikipedia page, a page about the history of the exam or language, fees, or "what $topic stands for".
- Use ONLY https URLs on: www.w3schools.com, www.geeksforgeeks.org, developer.mozilla.org, www.khanacademy.org, docs.python.org, react.dev, docs.flutter.dev, dart.dev, docs.aws.amazon.com, learn.microsoft.com, cloud.google.com, kubernetes.io, docs.docker.com, go.dev, kotlinlang.org, javascript.info, realpython.com, www.freecodecamp.org
- URL must be a real lesson page (not a homepage or search results).
${avoidUrls.isEmpty ? '' : '- Do not suggest any of these URLs again: ${avoidUrls.join(', ')}\n'}''';
    }
    return '''
${topicResolutionBlock.isNotEmpty ? '$topicResolutionBlock\n' : ''}${InputKindPrompt.articleRules(topic)}
Pick one FREE, real article/tutorial for this topic: "$topic".
Return a single JSON object only:
{"type":"article","title":"...","url":"https://...","summary":"1-2 sentences"}

Rules:
- Title and summary must be clearly about "$topic".
- Treat every word in the topic as mandatory scope (e.g. "Islamic history" = historical periods/events, NOT generic religious practice trivia; "Biomedical" = clinical/bioengineering, NOT general high-school biology).
- Use ONLY https URLs on these hosts (pick the best match for the topic):
  en.wikipedia.org, www.wikihow.com, www.howtogeek.com, www.khanacademy.org,
  www.investopedia.com, www.britannica.com, www.ted.com, developer.mozilla.org,
  www.w3schools.com, www.geeksforgeeks.org, www.freecodecamp.org,
  www.tutorialspoint.com, javascript.info, realpython.com, docs.python.org,
  docs.flutter.dev, dart.dev, react.dev
- For computer science, coding, or programming topics PREFER hands-on tutorial sites:
  GeeksforGeeks, W3Schools, MDN, freeCodeCamp, TutorialsPoint, Real Python, or official docs — NOT generic Wikipedia overviews unless no tutorial exists.
- For business / product / career topics prefer Wikipedia, wikiHow, How-To Geek, Investopedia, Khan Academy, or TED — not generic coding tutorials.
- URL must be a real article page (not a site homepage or search results).
- Never invent paths. Prefer a different URL on each retry.
${avoidUrls.isEmpty ? '' : '- Do not suggest any of these URLs again, pick a different real article: ${avoidUrls.join(', ')}\n'}''';
  }

  String _videoPrompt(String topic, {String topicResolutionBlock = ''}) {
    if (LanguageExamResources.matches(topic)) {
      return '''
Pick one FREE YouTube lesson that teaches an IELTS skill (reading, listening, writing, or speaking), not an overview of the exam brand. Topic: "$topic".
Return a single JSON object only:
{"type":"video","title":"...","url":"https://www.youtube.com/watch?v=VIDEO_ID","summary":"1-2 sentences"}

Rules:
- Prefer channels: IELTS Liz, E2 IELTS, IELTS Advantage, British Council.
- Do NOT suggest a video whose title is only "What is IELTS" or a band-score chart.
- URL must be a real watch URL (https://www.youtube.com/watch?v=VIDEO_ID) with an 11-character ID. Never invent IDs.
''';
    }
    if (SkillArticles.isPracticeTopic(topic)) {
      return '''
Pick one FREE YouTube lesson that teaches a skill for "$topic", starting from the basics. Not an overview of the brand or the exam.
Return a single JSON object only:
{"type":"video","title":"...","url":"https://www.youtube.com/watch?v=VIDEO_ID","summary":"1-2 sentences"}

Rules:
- Prefer a worked example, a first lesson, or a practice walkthrough.
- Do NOT suggest a video whose title is only "What is $topic" or a fee or syllabus chart.
- URL must be a real watch URL (https://www.youtube.com/watch?v=VIDEO_ID) with an 11-character ID. Never invent IDs.
''';
    }
    return '''
${topicResolutionBlock.isNotEmpty ? '$topicResolutionBlock\n' : ''}${InputKindPrompt.videoRules(topic)}
Pick one FREE, real YouTube tutorial video for this topic: "$topic".
Return a single JSON object only:
{"type":"video","title":"...","url":"https://www.youtube.com/watch?v=VIDEO_ID","summary":"1-2 sentences"}

Rules:
- Title and summary must be clearly about "$topic".
- Treat every word in the topic as mandatory scope (e.g. "Islamic history" = historical periods/events, NOT generic religious practice trivia; "Biomedical" = clinical/bioengineering, NOT general high-school biology).
- For business, product, or career topics prefer: Product School, Harvard Business Review,
  Google Careers, TED / TED-Ed, MIT Sloan — NOT generic coding bootcamp channels.
- For computer science, coding, or programming topics prefer: freeCodeCamp.org, Traversy Media, Programming with Mosh,
  The Net Ninja, Corey Schafer, Academind, Fireship, Web Dev Simplified, Tech With Tim,
  Bro Code, CodeWithHarry, Telusko, Apna College, CS50.
- Never suggest a multi-hour programming course when the topic is product management,
  business, marketing, or career skills.
- URL must be a real watch URL (https://www.youtube.com/watch?v=VIDEO_ID) with an 11-character ID
  that exists and is publicly embeddable today. Never invent or guess IDs.
- Prefer a different video each retry.
''';
  }

  Future<DailyContentItem?> _parseAndValidate(
    String raw, {
    required String expectedType,
    required String dateKey,
    required String topic,
  }) async {
    try {
      final start = raw.indexOf('{');
      final end = raw.lastIndexOf('}');
      if (start < 0 || end <= start) return null;
      final map = jsonDecode(raw.substring(start, end + 1));
      if (map is! Map) return null;
      final data = Map<String, dynamic>.from(map);
      final type = (data['type']?.toString() ?? expectedType).toLowerCase();
      if (type != expectedType) return null;
      final url = data['url']?.toString().trim() ?? '';
      final title = data['title']?.toString().trim();
      final summary = data['summary']?.toString().trim() ?? '';
      if (url.isEmpty) return null;

      if (type == 'article' && SkillArticles.isPracticeTopic(topic)) {
        final host = Uri.tryParse(url)?.host.toLowerCase() ?? '';
        if (host.contains('wikipedia') ||
            host.contains('wikihow') ||
            host.contains('britannica')) {
          return null;
        }
      }

      final accepted = await ResourceLinkValidator.acceptDailyResource(
        type: type == 'video' ? 'video' : 'article',
        url: url,
        topic: topic,
        title: title,
      );
      if (!accepted.ok) return null;

      final resolvedTitle = (title != null && title.isNotEmpty)
          ? title
          : accepted.title;
      if (type == 'article') {
        if (summary.length < 20) return null;
        final host = Uri.tryParse(accepted.url)?.host.toLowerCase() ?? '';
        if (host.contains('wikipedia') && summary.length < 40) return null;
        if (!_validator
            .validateOpenKnowledgeArticle(
              goal: topic,
              title: resolvedTitle,
              summary: summary,
            )
            .approved) {
          return null;
        }
      }

      if (type == 'video' &&
          (accepted.youtubeVideoId == null ||
              accepted.youtubeVideoId!.isEmpty)) {
        return _searchOnlyVideoItem(
          dateKey: dateKey,
          topic: topic,
          title: resolvedTitle,
          summary: summary,
        );
      }

      return DailyContentItem(
        dateKey: dateKey,
        type: type == 'video' ? 'video' : 'article',
        title: resolvedTitle,
        url: accepted.url,
        summary: summary,
        topic: topic,
        youtubeVideoId: accepted.youtubeVideoId,
      );
    } catch (_) {
      return null;
    }
  }

  static DailyContentItem _searchOnlyVideoItem({
    required String dateKey,
    required String topic,
    required String title,
    required String summary,
  }) {
    final query = Uri.encodeComponent('$topic tutorial');
    return DailyContentItem(
      dateKey: dateKey,
      type: 'video',
      title: title,
      url: 'https://www.youtube.com/results?search_query=$query',
      summary: summary.isNotEmpty
          ? summary
          : 'Search YouTube for tutorials on $topic.',
      topic: topic,
      youtubeVideoId: null,
    );
  }

  static bool _isStaleExamOverview(DailyContentPack pack) {
    final aboutSkill =
        SkillArticles.isPracticeTopic(pack.topic) ||
        SkillArticles.isPracticeTopic(pack.article?.topic ?? '');
    if (!aboutSkill) return false;
    final host =
        Uri.tryParse(pack.article?.url ?? '')?.host.toLowerCase() ?? '';
    return host.contains('wikipedia') ||
        host.contains('wikihow') ||
        host.contains('britannica');
  }
}
