import 'dart:convert';
import 'dart:math' as math;

import 'ats_checker.dart';

/// How one part of the resume scores, out of 10.
class DimensionScore {
  const DimensionScore({
    required this.id,
    required this.label,
    required this.score,
    required this.comment,
  });

  final String id;
  final String label;
  final double score;
  final String comment;
}

/// One thing to change, with how much it matters.
class ResumeFix {
  const ResumeFix({required this.priority, required this.text});

  /// `high`, `medium` or `low`.
  final String priority;
  final String text;

  bool get isHigh => priority == 'high';
}

enum ReviewVerdict { ready, almost, needsWork, rewrite }

/// A resume rated out of 10, with the reasons, the fixes, the ATS check and a
/// conclusion.
class ResumeReview {
  const ResumeReview({
    required this.overall,
    required this.verdict,
    required this.dimensions,
    required this.strengths,
    required this.fixes,
    required this.ats,
    required this.summary,
    required this.aiReviewed,
  });

  /// 0 to 10, one decimal.
  final double overall;
  final ReviewVerdict verdict;
  final List<DimensionScore> dimensions;
  final List<String> strengths;
  final List<ResumeFix> fixes;
  final AtsReport ats;

  /// The reviewer's conclusion in two or three sentences.
  final String summary;

  /// False when the AI was not available and only the offline checks ran.
  final bool aiReviewed;

  String get verdictLabel => ResumeRating.verdictLabel(verdict);

  /// The three changes that would help most.
  List<ResumeFix> get nextSteps => fixes.take(3).toList();
}

/// The 10-point rating: six parts with fixed weights, strict caps so a 10 is
/// earned and not given, and one gate every AI answer must pass before it counts.
abstract final class ResumeRating {
  static const dimensions = <({String id, String label, double weight})>[
    (id: 'impact', label: 'Impact and results', weight: 0.25),
    (id: 'keywords', label: 'Role keywords', weight: 0.20),
    (id: 'clarity', label: 'Clarity and wording', weight: 0.15),
    (id: 'structure', label: 'Structure and length', weight: 0.15),
    (id: 'ats', label: 'ATS compatibility', weight: 0.15),
    (id: 'professionalism', label: 'Professional tone', weight: 0.10),
  ];

  static const _priorityOrder = {'high': 0, 'medium': 1, 'low': 2};

  static double round1(num v) => (v.toDouble() * 10).round() / 10;

  static double clampScore(num v) => round1(v.toDouble().clamp(0.0, 10.0));

  /// The weighted mean of the six parts.
  static double overall(Map<String, double> scores) {
    var total = 0.0;
    var weights = 0.0;
    for (final d in dimensions) {
      final s = scores[d.id];
      if (s == null) continue;
      total += s * d.weight;
      weights += d.weight;
    }
    return weights == 0 ? 0 : round1(total / weights);
  }

  /// The caps that keep the rating honest. A resume with a serious problem
  /// cannot score high on the strength of its other parts, and a 10 needs every
  /// part at 9.5 or more with nothing left to fix.
  static double applyCaps({
    required double overall,
    required Map<String, double> scores,
    required List<ResumeFix> fixes,
    required double atsScore,
  }) {
    var cap = 10.0;
    final highs = fixes.where((f) => f.isHigh).length;
    if (highs >= 3) {
      cap = math.min(cap, 6.9);
    } else if (highs >= 1) {
      cap = math.min(cap, 8.4);
    }
    if (atsScore < 7) cap = math.min(cap, 7.9);
    if (scores.values.any((s) => s < 4)) cap = math.min(cap, 6.5);
    if (fixes.isNotEmpty) cap = math.min(cap, 9.4);
    final perfect = scores.values.every((s) => s >= 9.5) && fixes.isEmpty;
    if (!perfect) cap = math.min(cap, 9.9);
    return round1(math.min(overall, cap));
  }

  static ReviewVerdict verdictFor(double score) {
    if (score >= 9.0) return ReviewVerdict.ready;
    if (score >= 7.5) return ReviewVerdict.almost;
    if (score >= 5.5) return ReviewVerdict.needsWork;
    return ReviewVerdict.rewrite;
  }

  static String verdictLabel(ReviewVerdict v) => switch (v) {
        ReviewVerdict.ready => 'Ready to send',
        ReviewVerdict.almost => 'Almost there',
        ReviewVerdict.needsWork => 'Needs work',
        ReviewVerdict.rewrite => 'Rewrite recommended',
      };

  static bool _isStub(String text) {
    final t = text.trim();
    if (t.length < 12) return true;
    if (RegExp(r'^[.\s]+$').hasMatch(t)) return true;
    final lower = t.toLowerCase();
    return lower.contains('lorem ipsum') || lower == 'string' || lower == 'comment';
  }

  static Map<String, dynamic>? _decode(String raw) {
    try {
      final start = raw.indexOf('{');
      final end = raw.lastIndexOf('}');
      if (start < 0 || end <= start) return null;
      final decoded = jsonDecode(raw.substring(start, end + 1));
      return decoded is Map ? Map<String, dynamic>.from(decoded) : null;
    } catch (_) {
      return null;
    }
  }

  /// The gate: an AI answer counts only when all six parts have a score from 0
  /// to 10 and a real comment, there is at least one strength, and every fix
  /// is specific. A stub or a half answer is rejected, and asked for again.
  static bool isValidAiJson(String raw) {
    final map = _decode(raw);
    if (map == null) return false;
    final dims = map['dimensions'];
    if (dims is! List) return false;
    final seen = <String>{};
    var allHigh = true;
    for (final d in dims) {
      if (d is! Map) return false;
      final id = d['id']?.toString() ?? '';
      final score = d['score'];
      if (!dimensions.any((x) => x.id == id) || score is! num) return false;
      if (score < 0 || score > 10) return false;
      if (_isStub(d['comment']?.toString() ?? '')) return false;
      if (score < 9) allHigh = false;
      seen.add(id);
    }
    if (seen.length != dimensions.length) return false;
    final strengths = map['strengths'];
    if (strengths is! List || strengths.isEmpty) return false;
    if (strengths.any((s) => _isStub(s.toString()))) return false;
    final fixes = map['fixes'];
    if (fixes is! List) return false;
    if (fixes.isEmpty && !allHigh) return false;
    for (final f in fixes) {
      if (f is! Map) return false;
      if (!_priorityOrder.containsKey(f['priority']?.toString())) return false;
      if (_isStub(f['text']?.toString() ?? '')) return false;
    }
    return !_isStub(map['summary']?.toString() ?? '');
  }

  /// Builds the review from a valid AI answer and the offline [ats] check. The
  /// ATS part is always the offline score (it is measured, not opinion), and
  /// the keyword part is averaged with the measured coverage when a role or job
  /// description was given.
  static ResumeReview? fromAiJson(String raw, AtsReport ats) {
    final map = _decode(raw);
    if (map == null || !isValidAiJson(raw)) return null;
    final aiScores = <String, double>{};
    final comments = <String, String>{};
    for (final d in map['dimensions'] as List) {
      final m = d as Map;
      final id = m['id'].toString();
      aiScores[id] = clampScore(m['score'] as num);
      comments[id] = m['comment'].toString().trim();
    }
    final scores = Map<String, double>.of(aiScores);
    scores['ats'] = clampScore(ats.score);
    comments['ats'] = _atsComment(ats);
    final coverage = ats.keywordCoverage;
    if (coverage != null) {
      scores['keywords'] = clampScore((aiScores['keywords']! + coverage / 10) / 2);
    }

    final fixes = <ResumeFix>[
      for (final f in map['fixes'] as List)
        ResumeFix(
          priority: (f as Map)['priority'].toString(),
          text: f['text'].toString().trim(),
        ),
    ];
    // A measured problem the AI did not mention is still a problem.
    for (final c in ats.failed) {
      if (c.ratio >= 0.5) continue;
      final word = c.label.toLowerCase().split(' ').first;
      if (fixes.any((f) => f.text.toLowerCase().contains(word))) continue;
      fixes.add(ResumeFix(priority: 'high', text: c.detail));
    }
    fixes.sort(
      (a, b) => _priorityOrder[a.priority]!.compareTo(_priorityOrder[b.priority]!),
    );
    final kept = fixes.take(8).toList();

    final capped = applyCaps(
      overall: overall(scores),
      scores: scores,
      fixes: kept,
      atsScore: scores['ats']!,
    );
    return ResumeReview(
      overall: capped,
      verdict: verdictFor(capped),
      dimensions: _ordered(scores, comments),
      strengths: [
        for (final s in (map['strengths'] as List).take(5)) s.toString().trim(),
      ],
      fixes: kept,
      ats: ats,
      summary: map['summary'].toString().trim(),
      aiReviewed: true,
    );
  }

  /// The review when no AI is available: the same six parts and caps, scored
  /// from the measured checks alone.
  static ResumeReview offline(AtsReport ats) {
    double ratio(String id) => (ats.byId(id)?.ratio ?? 0.0).clamp(0.0, 1.0);
    double avg(List<String> ids) => ids.map(ratio).reduce((a, b) => a + b) / ids.length;
    final coverage = ats.keywordCoverage;
    final scores = <String, double>{
      'impact': clampScore(10 * avg(['quantified', 'verbs'])),
      'keywords': clampScore(coverage != null ? math.min(10.0, coverage / 7) : 6.0),
      'clarity': clampScore(10 * avg(['bullets', 'weak'])),
      'structure': clampScore(10 * avg(['sections', 'length', 'dates', 'contact'])),
      'ats': clampScore(ats.score),
      'professionalism': clampScore(10 * avg(['person', 'weak', 'layout'])),
    };
    final comments = <String, String>{
      'impact': '${ats.byId('quantified')?.detail ?? ''} ${ats.byId('verbs')?.detail ?? ''}'.trim(),
      'keywords': ats.byId('keywords')?.detail ??
          'Add the role you are aiming for, or paste its job description, to score this part.',
      'clarity': '${ats.byId('bullets')?.detail ?? ''} ${ats.byId('weak')?.detail ?? ''}'.trim(),
      'structure': '${ats.byId('sections')?.detail ?? ''} ${ats.byId('length')?.detail ?? ''}'.trim(),
      'ats': _atsComment(ats),
      'professionalism': '${ats.byId('person')?.detail ?? ''} ${ats.byId('layout')?.detail ?? ''}'.trim(),
    };
    final fixes = <ResumeFix>[
      for (final c in ats.failed)
        ResumeFix(priority: c.ratio < 0.5 ? 'high' : 'medium', text: c.detail),
    ]..sort((a, b) => _priorityOrder[a.priority]!.compareTo(_priorityOrder[b.priority]!));
    final kept = fixes.take(8).toList();
    final capped = applyCaps(
      overall: overall(scores),
      scores: scores,
      fixes: kept,
      atsScore: scores['ats']!,
    );
    final verdict = verdictFor(capped);
    return ResumeReview(
      overall: capped,
      verdict: verdict,
      dimensions: _ordered(scores, comments),
      strengths: [for (final c in ats.checks) if (c.passed) '${c.label}: ${c.detail}'].take(5).toList(),
      fixes: kept,
      ats: ats,
      summary: kept.isEmpty
          ? 'The offline checks found nothing to fix. The AI review adds a read of the content itself.'
          : 'This is the offline check, which measures structure, wording and keywords but not the content itself. '
              'Fix the ${kept.where((f) => f.isHigh).isNotEmpty ? 'high priority items' : 'items'} below, then run the review again.',
      aiReviewed: false,
    );
  }

  static String _atsComment(AtsReport ats) {
    final failed = ats.failed;
    if (failed.isEmpty) return 'Every ATS check passed.';
    return '${ats.checks.length - failed.length} of ${ats.checks.length} ATS checks passed. '
        'Open the ATS check for the list.';
  }

  static List<DimensionScore> _ordered(Map<String, double> scores, Map<String, String> comments) => [
        for (final d in dimensions)
          DimensionScore(
            id: d.id,
            label: d.label,
            score: scores[d.id] ?? 0,
            comment: comments[d.id] ?? '',
          ),
      ];
}
