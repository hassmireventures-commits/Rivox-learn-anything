import 'dart:convert';

import '../llm_manager.dart';
import 'ats_checker.dart';
import 'resume_review.dart';
import 'resume_template.dart';

/// A rewritten resume and how the offline ATS check scores it.
class GeneratedResume {
  const GeneratedResume({required this.text, required this.changes, required this.ats});

  final String text;

  /// What was changed, in plain sentences.
  final List<String> changes;
  final AtsReport ats;
}

/// One AI call that returns JSON. The app passes the real manager (see
/// [ResumeService.withLlm]); tests pass a fake.
typedef ResumeCompleter = Future<String> Function({
  required String userPrompt,
  required String systemPrompt,
  bool Function(String content)? validateContent,
});

/// Reviews a resume out of 10 and writes an improved version. Free to use: the
/// calls do not count against the Built-in AI allowance. Without AI the review
/// still runs, on the offline checks alone.
class ResumeService {
  ResumeService({required ResumeCompleter complete}) : _complete = complete;

  factory ResumeService.withLlm(LlmManager llm) => ResumeService(
        complete: ({required userPrompt, required systemPrompt, validateContent}) =>
            llm.completeJson(
              userPrompt: userPrompt,
              systemPrompt: systemPrompt,
              recordBuiltinQuota: false,
              skipQuota: true,
              validateContent: validateContent,
            ),
      );

  final ResumeCompleter _complete;

  static const int minChars = 200;
  static const int maxChars = 12000;

  /// Line endings normalised, runs of blank lines collapsed, length capped.
  static String clean(String text) {
    final t = text
        .replaceAll('\r\n', '\n')
        .replaceAll('\r', '\n')
        .replaceAll(RegExp(r'\n{3,}'), '\n\n')
        .trim();
    return t.length > maxChars ? t.substring(0, maxChars) : t;
  }

  static const String reviewSystemPrompt =
      'You are a senior recruiter and ATS specialist. Rate resumes honestly and '
      'strictly: 9 to 10 is exceptional and rare, 7 to 8 is solid, 5 to 6 is average, '
      'below 5 is weak. Point at specific lines of the resume. Never invent facts '
      'about the candidate. Do not use emoji or em dashes. Respond with one JSON '
      'object only, no markdown.';

  static const String improveSystemPrompt =
      'You are a professional resume writer. Rewrite the resume into the layout given, '
      'keeping every true fact. Never invent employers, job titles, dates, degrees, '
      'certifications, tools or numbers. Where a result needs a number the candidate '
      'did not give, write [add number]. Do not use emoji or em dashes. Respond with '
      'one JSON object only, no markdown.';

  /// The prompt for the rating. The measured ATS findings go in so the AI does
  /// not repeat or contradict them.
  static String buildReviewPrompt({
    required String resume,
    required AtsReport ats,
    String targetRole = '',
    String jobDescription = '',
  }) {
    final role = targetRole.trim();
    final jd = jobDescription.trim();
    final measured = ats.failed.isEmpty
        ? 'None. Every measured check passed.'
        : ats.failed.map((c) => '- ${c.label}: ${c.detail}').join('\n');
    final dims = ResumeRating.dimensions
        .map((d) => '- "${d.id}": ${d.label}')
        .join('\n');
    return '''
Rate this resume out of 10 on each of these six parts:
$dims

Target role: ${role.isEmpty ? '(not given)' : role}
${jd.isEmpty ? '' : 'Job description (excerpt):\n${jd.length > 3000 ? jd.substring(0, 3000) : jd}\n'}
Measured problems already found by an automatic ATS check (do not repeat them as new findings):
$measured

Rules:
- "score" is a number from 0 to 10, one decimal. Be strict: most resumes score between 4 and 8.
- "comment" is one or two sentences that point at something specific in the resume.
- "strengths" lists two to five real strengths.
- "fixes" lists the changes that would raise the score most, each with a "priority" of "high", "medium" or "low" and a specific "text". Use "high" only for problems that could get the resume rejected.
- "summary" is a two or three sentence conclusion that states what the resume does well and the one thing to fix first.

Return this JSON object:
{"dimensions":[{"id":"impact","score":7.0,"comment":"..."},{"id":"keywords","score":7.0,"comment":"..."},{"id":"clarity","score":7.0,"comment":"..."},{"id":"structure","score":7.0,"comment":"..."},{"id":"ats","score":7.0,"comment":"..."},{"id":"professionalism","score":7.0,"comment":"..."}],"strengths":["..."],"fixes":[{"priority":"high","text":"..."}],"summary":"..."}

RESUME:
$resume
''';
  }

  /// The prompt for the rewrite, with the layout, the fixes to apply and the
  /// honesty rule.
  static String buildImprovePrompt({
    required String resume,
    required ResumeReview review,
    String targetRole = '',
    String jobDescription = '',
  }) {
    final role = targetRole.trim();
    final jd = jobDescription.trim();
    final fixes = review.fixes.isEmpty
        ? '- Keep the content, tighten the wording.'
        : review.fixes.map((f) => '- ${f.text}').join('\n');
    final missing = review.ats.missingKeywords.take(12).join(', ');
    return '''
Rewrite the resume below as a one-column, ATS-friendly resume in exactly this layout (plain text, these headings, no tables):

${ResumeTemplate.text}
Apply these fixes:
$fixes

Target role: ${role.isEmpty ? '(not given)' : role}
${jd.isEmpty ? '' : 'Job description (excerpt):\n${jd.length > 3000 ? jd.substring(0, 3000) : jd}\n'}${missing.isEmpty ? '' : 'Role keywords missing from the resume (use one only where the candidate\'s real experience supports it): $missing\n'}
Rules:
- Keep every true fact. Do not add employers, titles, dates, degrees, certifications, tools or numbers the resume does not contain.
- Start every bullet with an action verb, then what was done, then the result. Where the result has no number in the resume, write [add number] so the candidate can fill it in.
- Drop "I", "my", "responsible for" and "worked on".
- Keep it to one or two pages.

Return this JSON object:
{"resume":"the full resume as plain text with line breaks","changes":["one sentence on each main change"]}

RESUME:
$resume
''';
  }

  /// True when the rewrite is a real resume: long enough, with at least two of
  /// the three standard headings, and a list of changes.
  static bool isValidImproveJson(String raw) {
    try {
      final start = raw.indexOf('{');
      final end = raw.lastIndexOf('}');
      if (start < 0 || end <= start) return false;
      final map = jsonDecode(raw.substring(start, end + 1));
      if (map is! Map) return false;
      final resume = map['resume']?.toString().trim() ?? '';
      if (resume.length < 300) return false;
      final sections = AtsChecker.check(resume).byId('sections');
      if (sections == null || sections.ratio < 0.6) return false;
      final changes = map['changes'];
      return changes is List && changes.any((c) => c.toString().trim().length > 10);
    } catch (_) {
      return false;
    }
  }

  /// Rates the resume. Never throws for an AI problem: with no provider, no
  /// network or a bad answer it returns the offline review instead, marked as
  /// such.
  Future<ResumeReview> review({
    required String resumeText,
    String targetRole = '',
    String jobDescription = '',
  }) async {
    final text = clean(resumeText);
    final ats = AtsChecker.check(text, targetRole: targetRole, jobDescription: jobDescription);
    try {
      final raw = await _complete(
        userPrompt: buildReviewPrompt(
          resume: text,
          ats: ats,
          targetRole: targetRole,
          jobDescription: jobDescription,
        ),
        systemPrompt: reviewSystemPrompt,
        validateContent: ResumeRating.isValidAiJson,
      );
      return ResumeRating.fromAiJson(raw, ats) ?? ResumeRating.offline(ats);
    } catch (_) {
      return ResumeRating.offline(ats);
    }
  }

  /// Writes the improved resume. Throws when the AI cannot (the caller shows the
  /// error and points at the template).
  Future<GeneratedResume> improve({
    required String resumeText,
    required ResumeReview review,
    String targetRole = '',
    String jobDescription = '',
  }) async {
    final text = clean(resumeText);
    final raw = await _complete(
      userPrompt: buildImprovePrompt(
        resume: text,
        review: review,
        targetRole: targetRole,
        jobDescription: jobDescription,
      ),
      systemPrompt: improveSystemPrompt,
      validateContent: isValidImproveJson,
    );
    final map = jsonDecode(raw.substring(raw.indexOf('{'), raw.lastIndexOf('}') + 1)) as Map;
    final improved = clean(map['resume'].toString());
    final changes = [
      for (final c in (map['changes'] as List))
        if (c.toString().trim().isNotEmpty) c.toString().trim(),
    ];
    return GeneratedResume(
      text: improved,
      changes: changes.take(8).toList(),
      ats: AtsChecker.check(improved, targetRole: targetRole, jobDescription: jobDescription),
    );
  }
}
