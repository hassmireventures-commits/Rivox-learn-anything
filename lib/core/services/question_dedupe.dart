import 'dart:math' as math;

/// Finds quiz questions that repeat, reword or re-test one asked before.
///
/// The prompt already tells the model what was asked recently, but a model can
/// ignore that, and for a narrow goal it often does. This is the check on the
/// output: pure, so it can be tested without a model.
abstract final class QuestionDedupe {
  static const _stop = {
    'the', 'a', 'an', 'of', 'to', 'in', 'on', 'for', 'and', 'or', 'is', 'are',
    'was', 'were', 'be', 'been', 'which', 'what', 'who', 'whom', 'whose', 'when',
    'where', 'why', 'how', 'does', 'do', 'did', 'following', 'statement',
    'true', 'false', 'best', 'most', 'these', 'this', 'that', 'it', 'its', 'as',
    'by', 'with', 'from', 'at', 'about', 'than', 'then', 'into', 'correct',
    'incorrect', 'option', 'answer', 'choose', 'select',
  };

  /// Content words of a question: lower case, no punctuation or filler, plural
  /// endings folded so "rates" and "rate" match.
  static Set<String> tokens(String text) {
    final out = <String>{};
    for (final raw in text.toLowerCase().split(RegExp(r'[^a-z0-9]+'))) {
      if (raw.length < 2 || _stop.contains(raw)) continue;
      final plural = raw.length > 3 && raw.endsWith('s') && !raw.endsWith('ss');
      out.add(plural ? raw.substring(0, raw.length - 1) : raw);
    }
    return out;
  }

  /// True when [a] and [b] ask about the same thing: nearly the same words, or
  /// one is the other plus a few extra words.
  static bool isRepeat(String a, String b) {
    final ta = tokens(a);
    final tb = tokens(b);
    if (ta.isEmpty || tb.isEmpty) {
      return a.trim().toLowerCase() == b.trim().toLowerCase();
    }
    final common = ta.intersection(tb).length;
    final union = ta.union(tb).length;
    final smaller = math.min(ta.length, tb.length);
    final jaccard = common / union;
    final containment = common / smaller;
    return jaccard >= 0.6 || (smaller >= 4 && containment >= 0.85);
  }

  /// [items] without any whose text repeats a question in [asked] or repeats an
  /// earlier item in the list. Order is kept.
  static List<T> fresh<T>(
    List<T> items,
    String Function(T item) textOf,
    Iterable<String> asked,
  ) {
    final seen = asked.where((q) => q.trim().isNotEmpty).toList();
    final kept = <T>[];
    for (final item in items) {
      final text = textOf(item);
      if (seen.any((q) => isRepeat(q, text))) continue;
      kept.add(item);
      seen.add(text);
    }
    return kept;
  }
}
