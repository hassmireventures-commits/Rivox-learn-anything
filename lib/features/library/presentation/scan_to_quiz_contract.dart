/// Args passed via `GoRouter` `extra` when launching `/quiz/create` from
/// an instant Scan-to-Quiz flow.
class CreateQuizArgs {
  const CreateQuizArgs({
    this.initialTopic,
    this.groundingText,
    this.autoGenerate = false,
  });

  final String? initialTopic;
  final String? groundingText;
  final bool autoGenerate;
}

/// Pure, local-first helpers for the B34 instant "Scan to Quiz" fast-path.
abstract final class ScanToQuizContract {
  /// Prefix returned by `CameraScanScreen` when the user taps
  /// "Generate quiz now" instead of "Add to Library".
  static const String quizResultPrefix = 'quiz:';

  static const String fallbackTopic = 'Scanned study notes';
  static const int _maxTopicLength = 60;

  static String encodeQuizResult(String text) =>
      '$quizResultPrefix${text.trim()}';

  static String? decodeQuizResult(String? raw) {
    if (raw == null || !raw.startsWith(quizResultPrefix)) return null;
    final trimmed = raw.substring(quizResultPrefix.length).trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  /// Extracts a concise topic title locally from scanned OCR text without
  /// making any AI or network call.
  static String deriveTopicFromText(String rawText) {
    final lines = rawText
        .replaceAll('\r\n', '\n')
        .split('\n')
        .map(_cleanLine)
        .where((line) => line.isNotEmpty);

    for (final line in lines) {
      if (_isTrivialHeader(line)) continue;
      if (line.length <= _maxTopicLength) return line;
      final clipped = line.substring(0, _maxTopicLength);
      final lastSpace = clipped.lastIndexOf(' ');
      if (lastSpace >= 16) {
        return clipped.substring(0, lastSpace).trim();
      }
      return clipped.trim();
    }
    return fallbackTopic;
  }

  static CreateQuizArgs buildCreateQuizArgs(
    String scannedText, {
    bool autoGenerate = true,
  }) {
    final trimmed = scannedText.trim();
    return CreateQuizArgs(
      initialTopic: deriveTopicFromText(trimmed),
      groundingText: trimmed,
      autoGenerate: autoGenerate,
    );
  }

  static String _cleanLine(String raw) {
    var line = raw.trim();
    line = line.replaceFirst(RegExp(r'^#{1,6}\s*'), '');
    line = line.replaceFirst(RegExp(r'^[-*•]\s+'), '');
    line = line.replaceAll(RegExp(r'\s+'), ' ').trim();
    return line;
  }

  static bool _isTrivialHeader(String line) {
    final letters = RegExp(r'[A-Za-z]').allMatches(line).length;
    if (letters < 3) return true;
    final lower = line.toLowerCase();
    if (RegExp(r'^page\s+\d+(\s+of\s+\d+)?$').hasMatch(lower)) return true;
    return false;
  }
}
