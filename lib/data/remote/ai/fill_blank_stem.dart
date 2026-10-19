/// Puts the gap where the missing word belongs.
///
/// Models often write a full sentence and then a blank on the last line
/// ("Paris is the capital of France.\n_____"). That reads as a question with
/// a line stuck on the end. When the answer is already in the sentence, it
/// becomes the gap. A blank that already has words after it is left alone.
class FillBlankStem {
  static final _marker = RegExp(
    r'_{3,}|\[(?:blank|gap)\]|\.{4,}',
    caseSensitive: false,
  );

  static String place(String text, {String? answer}) {
    var normalized = text.replaceAll(_marker, '_____').trim();
    normalized = normalized.replaceAll(RegExp(r'(?:_____\s*){2,}'), '_____ ');
    normalized = normalized.replaceAll(RegExp(r'[ \t]+'), ' ');
    normalized = normalized.replaceAll(RegExp(r' *\n *'), '\n').trim();

    if (RegExp(r'_____\s*\S').hasMatch(normalized) &&
        !RegExp(r'_____\s*[.?!]\s*$').hasMatch(normalized)) {
      return normalized;
    }

    final stripped = normalized
        .replaceAll(RegExp(r'\s*_____'), '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    final swapped = _replaceAnswer(stripped, answer);
    if (swapped != null) return swapped;

    if (stripped.contains('?')) return stripped;

    final body = stripped.replaceFirst(RegExp(r'[.?!]\s*$'), '').trim();
    if (body.isEmpty) return '_____.';
    return '$body _____.';
  }

  static String? _replaceAnswer(String sentence, String? answer) {
    final word = answer?.trim() ?? '';
    if (word.isEmpty || sentence.isEmpty) return null;
    final pattern = RegExp('\\b${RegExp.escape(word)}\\b', caseSensitive: false);
    if (!pattern.hasMatch(sentence)) return null;
    return sentence
        .replaceFirst(pattern, '_____')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  /// A typed blank matches the correct option. Spacing and capital letters
  /// do not matter.
  static bool matches(String typed, String expected) {
    final left = typed.trim().toLowerCase();
    final right = expected.trim().toLowerCase();
    return left.isNotEmpty && left == right;
  }
}
