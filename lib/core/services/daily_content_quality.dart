import '../../data/remote/ai/resource_link_validator.dart';
import 'daily_content_service.dart';

/// Reachability and relevance gates for persisted daily packs.
abstract final class DailyContentQuality {
  static const _minArticleSummary = 20;
  static const _minWikiSummary = 40;

  static bool isArticleUsable(DailyContentItem item) {
    final title = item.title.trim();
    final summary = item.summary.trim();
    final url = item.url.trim();
    if (title.isEmpty || url.isEmpty) return false;
    if (summary.length < _minArticleSummary) return false;
    if (_isGuessedWikipediaSlug(item)) return false;

    final host = Uri.tryParse(url)?.host.toLowerCase() ?? '';
    if (host.contains('wikipedia.org') && summary.length < _minWikiSummary) {
      return false;
    }
    return true;
  }

  static bool isVideoUsable(DailyContentItem item) {
    final title = item.title.trim();
    final url = item.url.trim();
    if (title.isEmpty || url.isEmpty) return false;
    if (url.contains('youtube.com/results') || url.contains('search_query=')) {
      return false;
    }
    final id =
        item.youtubeVideoId ?? ResourceLinkValidator.extractYouTubeId(url);
    return id != null && id.length == 11;
  }

  static bool isPackUsable(DailyContentPack pack) {
    final article = pack.article;
    final video = pack.video;
    if (article == null || video == null) return false;
    return isArticleUsable(article) && isVideoUsable(video);
  }

  /// URL built from topic slug without a Wikipedia summary fetch (empty pages).
  static bool _isGuessedWikipediaSlug(DailyContentItem item) {
    final uri = Uri.tryParse(item.url);
    if (uri == null) return false;
    if (!(uri.host.contains('wikipedia.org'))) return false;
    final summary = item.summary.trim();
    if (summary.startsWith('Free overview related to')) return true;
    if (summary == 'Free overview related to ${item.topic.trim()}.') return true;
    return false;
  }
}
