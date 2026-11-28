/// Pulls the main themes out of text the learner was shown (an article, a news
/// headline), so the knowledge graph can steer quizzes toward what they have
/// actually been reading.
///
/// Pure and deterministic, so it works offline and can be tested. A theme is a
/// name (Reserve Bank, UPI, India) or a phrase or word that comes up more than
/// once (repo rate), not a stop word and not just the learner's own goal words.
abstract final class ContentThemeExtractor {
  static const _stop = {
    'the', 'a', 'an', 'and', 'or', 'but', 'of', 'to', 'in', 'on', 'for', 'with',
    'from', 'by', 'at', 'as', 'is', 'are', 'was', 'were', 'be', 'been', 'being',
    'it', 'its', 'this', 'that', 'these', 'those', 'which', 'who', 'whom',
    'whose', 'what', 'when', 'where', 'why', 'how', 'than', 'then', 'there',
    'their', 'they', 'them', 'he', 'she', 'his', 'her', 'we', 'you', 'your',
    'our', 'not', 'no', 'so', 'if', 'about', 'into', 'over', 'under', 'after',
    'before', 'between', 'during', 'can', 'could', 'will', 'would', 'should',
    'may', 'might', 'must', 'has', 'have', 'had', 'do', 'does', 'did', 'also',
    'such', 'more', 'most', 'some', 'any', 'each', 'other', 'both', 'all',
    'just', 'only', 'very', 'often', 'while', 'because', 'however', 'through',
    'per', 'up', 'out', 'off', 'one', 'two', 'three', 'new', 'said', 'says',
  };

  /// Words that are common in any article and say nothing about its subject.
  static const _generic = {
    'article', 'articles', 'news', 'year', 'years', 'according', 'first',
    'made', 'make', 'makes', 'used', 'using', 'use', 'include', 'includes',
    'including', 'known', 'called', 'number', 'many', 'part', 'people', 'world',
    'time', 'times', 'master', 'minutes', 'daily', 'today', 'free', 'video',
    'learn', 'learning', 'basics', 'introduction', 'overview', 'guide',
    'source', 'read', 'write', 'writing',
    // Days and months are dates, not subjects.
    'monday', 'tuesday', 'wednesday', 'thursday', 'friday', 'saturday',
    'sunday', 'january', 'february', 'march', 'april', 'june', 'july',
    'august', 'september', 'october', 'november', 'december',
    // Web page furniture that a fetched article drags along.
    'page', 'pages', 'edit', 'talk', 'menu', 'search', 'login', 'navigation',
    'contents', 'content', 'privacy', 'policy', 'cookie', 'cookies', 'terms',
    'donate', 'contact', 'wikipedia', 'wikimedia', 'wikibooks', 'foundation',
    'subscribe', 'sign', 'share', 'copyright', 'retrieved', 'archived',
  };

  static final _wordPattern = RegExp(r"[A-Za-z][A-Za-z0-9'+#&-]*");
  static final _sentenceBreak = RegExp(r'[.!?;:\n\r]+|\s[-–—]\s');

  static String _fold(String word) {
    final w = word.toLowerCase();
    final plural = w.length > 3 && w.endsWith('s') && !w.endsWith('ss');
    return plural ? w.substring(0, w.length - 1) : w;
  }

  static bool _isAcronym(String word) =>
      word.length >= 2 && word.length <= 6 && word == word.toUpperCase();

  static bool _capitalised(String word) =>
      word.isNotEmpty && word[0] == word[0].toUpperCase() && word[0] != word[0].toLowerCase();

  /// Up to [limit] themes of [text], most important first. [ignore] holds the
  /// learner's own goal words: a theme that is only one of those is dropped, but
  /// a phrase that contains one ("banking regulation") is kept.
  static List<String> extract(
    String text, {
    Iterable<String> ignore = const [],
    int limit = 8,
  }) {
    final ignored = <String>{
      for (final phrase in ignore)
        for (final m in _wordPattern.allMatches(phrase)) _fold(m.group(0)!),
    };

    final counts = <String, int>{};
    final shown = <String, String>{};
    final firstSeen = <String, int>{};
    final proper = <String>{};
    var order = 0;

    for (final sentence in text.split(_sentenceBreak)) {
      final words = _wordPattern.allMatches(sentence).map((m) => m.group(0)!).toList();
      for (var i = 0; i < words.length; i++) {
        for (var n = 1; n <= 3 && i + n <= words.length; n++) {
          final gram = words.sublist(i, i + n);
          final lows = gram.map((w) => w.toLowerCase()).toList();
          if (_stop.contains(lows.first) || _stop.contains(lows.last)) continue;
          if (_generic.contains(lows.first) || _generic.contains(lows.last)) continue;
          if (lows.any((w) => w.length < 2)) continue;
          if (n == 1) {
            final word = gram.first;
            if (word.length < 5 && !_isAcronym(word)) continue;
            if (ignored.contains(_fold(word))) continue;
          }
          final key = lows.map(_fold).join(' ');
          counts[key] = (counts[key] ?? 0) + 1;
          shown.putIfAbsent(key, () => gram.join(' '));
          firstSeen.putIfAbsent(key, () => order++);
          // A name: every word is capitalised or an acronym. The first word of
          // a sentence is capitalised anyway, so it only counts as a name when
          // it is an acronym or the phrase continues with other names.
          final names = [
            for (var j = 0; j < gram.length; j++)
              _capitalised(gram[j]) && (i + j > 0 || _isAcronym(gram[j]) || n > 1),
          ];
          if (names.every((b) => b) && (n > 1 || _isAcronym(gram.first) || i > 0)) {
            proper.add(key);
          }
        }
      }
    }

    double weight(String key) {
      final n = key.split(' ').length;
      final base = switch (n) {
        1 => 1.0,
        2 => 1.8,
        _ => 2.2,
      };
      return counts[key]! * base + (proper.contains(key) ? 1.5 : 0);
    }

    final eligible = [
      for (final key in counts.keys)
        if (counts[key]! >= 2 || proper.contains(key)) key,
    ]..sort((a, b) {
        final byWeight = weight(b).compareTo(weight(a));
        return byWeight != 0 ? byWeight : firstSeen[a]!.compareTo(firstSeen[b]!);
      });

    final kept = <String>[];
    for (final key in eligible) {
      // A shorter theme that sits inside a longer one already kept, and is not
      // more common than it, adds nothing ("bank" next to "reserve bank").
      final covered = kept.any(
        (k) => k != key && ' $k '.contains(' $key ') && counts[k]! >= counts[key]!,
      );
      if (covered) continue;
      kept.add(key);
      if (kept.length >= limit) break;
    }
    return [for (final key in kept) shown[key]!];
  }
}
