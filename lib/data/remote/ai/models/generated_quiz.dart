import 'dart:convert';

import '../fill_blank_stem.dart';
import 'question_stimulus.dart';

class GeneratedQuiz {
  const GeneratedQuiz({required this.questions});

  final List<GeneratedQuestion> questions;

  factory GeneratedQuiz.fromJson(Map<String, dynamic> json) {
    final list = json['questions'];
    if (list is! List || list.isEmpty) {
      throw const FormatException('Missing questions array');
    }
    return GeneratedQuiz(
      questions: list
          .map((e) => GeneratedQuestion.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
    );
  }
}

class GeneratedQuestion {
  const GeneratedQuestion({
    required this.text,
    required this.options,
    required this.correctIndex,
    required this.type,
    this.explanation,
    this.referencesJson,
    this.stimulusJson,
  });

  final String text;
  final List<String> options;
  final int correctIndex;
  final String type;
  final String? explanation;
  final String? referencesJson;
  final String? stimulusJson;

  factory GeneratedQuestion.fromJson(Map<String, dynamic> json) {
    final text = json['text']?.toString() ??
        json['question_text']?.toString() ??
        json['question']?.toString();
    if (text == null || text.trim().isEmpty) {
      throw const FormatException('Question text is required');
    }

    final type = _canonicalType(json['type']?.toString() ?? 'mcq');
    final isOpen = type == 'short_answer' || type == 'behavioral' || type == 'open';

    final optionsRaw = json['options'];
    List<String> options;
    if (isOpen) {
      options = const ['__open__'];
    } else if (optionsRaw is Map) {
      options = _optionsFromLetterMap(optionsRaw);
      if (options.length < 2) {
        throw const FormatException('Each MCQ needs at least 2 options');
      }
    } else if (optionsRaw is List) {
      options = optionsRaw
          .map((e) => e.toString().trim())
          .where((s) => s.isNotEmpty)
          .toList();
      if (options.length < 2) {
        throw const FormatException('Each MCQ needs at least 2 options');
      }
    } else {
      throw const FormatException('Each question needs at least 2 options');
    }

    var correctIndex = json['correctIndex'] ?? json['correct_index'] ?? json['answerIndex'];
    if (correctIndex is String) {
      correctIndex = int.tryParse(correctIndex.trim());
    } else if (correctIndex is num && correctIndex is! int) {
      correctIndex = correctIndex.toInt();
    }
    final answerText = json['correctAnswer'] ??
        json['correct_answer'] ??
        json['answer'] ??
        json['correct'];
    if (answerText != null && !isOpen) {
      final answerStr = answerText.toString().trim();
      final letterIndex = _letterToIndex(answerStr);
      if (letterIndex != null) {
        correctIndex = letterIndex;
      } else {
        final idx = options.indexWhere(
          (o) => o.trim().toLowerCase() == answerStr.toLowerCase(),
        );
        if (idx >= 0) correctIndex = idx;
      }
    }
    if (isOpen) {
      correctIndex = 0;
    } else if (correctIndex is int &&
        correctIndex >= 1 &&
        correctIndex == options.length) {
      // 1-based last option (common LLM mistake).
      correctIndex = correctIndex - 1;
    } else if (correctIndex is! int ||
        correctIndex < 0 ||
        correctIndex >= options.length) {
      throw const FormatException('Invalid correctIndex');
    }

    final rubric = json['rubric'] ?? json['modelAnswer'] ?? json['model_answer'];
    final explanation = json['explanation']?.toString() ??
        (rubric?.toString());

    String? referencesJson;
    final refs = json['references'] ?? json['sources'];
    if (refs is List && refs.isNotEmpty) {
      final cleaned = <Map<String, String>>[];
      for (final item in refs) {
        if (item is! Map) continue;
        final title = item['title']?.toString().trim() ?? '';
        final url = item['url']?.toString().trim() ?? '';
        if (title.isEmpty && url.isEmpty) continue;
        cleaned.add({'title': title.isEmpty ? url : title, 'url': url});
      }
      if (cleaned.isNotEmpty) {
        referencesJson = jsonEncode(cleaned);
      }
    }

    // A bare string ("stimulus": "Read the text ...") is still material the
    // question depends on; treat it as a passage rather than dropping it.
    final stimulus = _stimulusFrom(json);

    final stem = type == 'fill_blank'
        ? FillBlankStem.place(
            text,
            answer: correctIndex >= 0 && correctIndex < options.length
                ? options[correctIndex]
                : null,
          )
        : text.trim();

    return GeneratedQuestion(
      text: stem,
      options: options,
      correctIndex: correctIndex,
      type: isOpen ? (type == 'behavioral' ? 'behavioral' : 'short_answer') : type,
      explanation: explanation,
      referencesJson: referencesJson,
      stimulusJson: stimulus?.toJson(),
    );
  }

  static QuestionStimulus? _stimulusFrom(Map<String, dynamic> json) {
    final raw = json['stimulus'] ?? json['passage'] ?? json['context'] ?? json['code'];
    if (raw is Map) {
      return QuestionStimulus.fromMap(Map<String, dynamic>.from(raw));
    }
    if (raw is List) {
      final body = raw
          .map((e) => e.toString().trim())
          .where((s) => s.isNotEmpty)
          .join('\n');
      if (body.length >= 20) {
        return QuestionStimulus.fromMap({'kind': 'passage', 'body': body});
      }
      return null;
    }
    if (raw is String && raw.trim().length >= 20) {
      return QuestionStimulus.fromMap({'kind': 'passage', 'body': raw});
    }
    return null;
  }

  static String _canonicalType(String raw) {
    final type = raw.trim().toLowerCase().replaceAll(RegExp(r'[\s/-]+'), '_');
    return switch (type) {
      'true_false' || 'truefalse' || 'boolean' || 'tf' => 'true_false',
      'fill_blank' || 'fill_in_the_blank' || 'fillblank' || 'cloze' => 'fill_blank',
      'multiple_choice' || 'multiplechoice' => 'mcq',
      _ => type.isEmpty ? 'mcq' : type,
    };
  }

  static List<String> _optionsFromLetterMap(Map<dynamic, dynamic> raw) {
    const letters = ['A', 'B', 'C', 'D', 'E', 'F'];
    final options = <String>[];
    for (final letter in letters) {
      final value = raw[letter] ?? raw[letter.toLowerCase()];
      if (value == null) {
        if (options.isNotEmpty) break;
        continue;
      }
      final text = value.toString().trim();
      if (text.isEmpty) break;
      options.add(text);
    }
    return options;
  }

  static int? _letterToIndex(String value) {
    final letter = value.toUpperCase();
    if (letter.length != 1) return null;
    const map = {'A': 0, 'B': 1, 'C': 2, 'D': 3, 'E': 4, 'F': 5};
    return map[letter];
  }
}
