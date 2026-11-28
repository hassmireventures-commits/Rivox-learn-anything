/// One thing an applicant tracking system (ATS) or a recruiter checks.
class AtsCheck {
  const AtsCheck({
    required this.id,
    required this.label,
    required this.ratio,
    required this.threshold,
    required this.weight,
    required this.detail,
  });

  final String id;
  final String label;

  /// 0 to 1: how much of the check the resume meets.
  final double ratio;

  /// The ratio at which the check counts as passed.
  final double threshold;
  final double weight;
  final String detail;

  bool get passed => ratio >= threshold;
}

/// The result of [AtsChecker.check].
class AtsReport {
  const AtsReport({
    required this.checks,
    required this.matchedKeywords,
    required this.missingKeywords,
    required this.keywordCoverage,
  });

  final List<AtsCheck> checks;
  final List<String> matchedKeywords;
  final List<String> missingKeywords;

  /// 0 to 100, or null when no role or job description was given.
  final int? keywordCoverage;

  AtsCheck? byId(String id) {
    for (final c in checks) {
      if (c.id == id) return c;
    }
    return null;
  }

  /// 0 to 10, rounded to one decimal: the weighted share of every check met.
  double get score {
    var total = 0.0;
    var got = 0.0;
    for (final c in checks) {
      total += c.weight;
      got += c.weight * c.ratio.clamp(0.0, 1.0);
    }
    if (total == 0) return 0;
    return (10 * got / total * 10).round() / 10;
  }

  List<AtsCheck> get failed => checks.where((c) => !c.passed).toList();
}

/// A deterministic, offline ATS check of resume text: the things a parser needs
/// (contact details, standard section headings, readable layout) and the things
/// a recruiter scans for (action verbs, numbers, a sensible length, the words
/// of the role). Same text in, same answer out, so it can be tested and it works
/// with no AI at all.
abstract final class AtsChecker {
  static final _email = RegExp(r'[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}');
  static final _phone = RegExp(r'(?:\+?\d[\d\s().-]{8,}\d)');
  static final _bulletLine = RegExp(r'^\s*[-•*–·▪●>]\s+\S');
  static final _year = RegExp(r'\b(?:19|20)\d{2}\b');
  static final _onlyYears = RegExp(r'^(?:\s*(?:19|20)\d{2}\s*[-\u2013]?\s*)+$');

  /// A phone number, not a date range: 9 to 15 digits, and not just years.
  static bool _hasPhone(String text) {
    for (final m in _phone.allMatches(text)) {
      final raw = m.group(0)!;
      final digits = raw.replaceAll(RegExp(r'\D'), '').length;
      if (digits < 9 || digits > 15) continue;
      if (_onlyYears.hasMatch(raw)) continue;
      return true;
    }
    return false;
  }
  static final _hasNumber = RegExp(r'\d');

  static const _sectionPatterns = <String, String>{
    'experience':
        r'^(?:work |professional |relevant |employment )?(?:experience|history)|^employment|^career history',
    'education': r'^education|^academic|^qualifications',
    'skills': r'^(?:technical |key |core )?skills|^competenc|^expertise',
  };

  static const _actionVerbs = {
    'achieved', 'analysed', 'analyzed', 'architected', 'audited', 'automated',
    'built', 'collaborated', 'conducted', 'coordinated', 'created', 'cut',
    'delivered', 'designed', 'developed', 'directed', 'drove', 'established',
    'executed', 'expanded', 'generated', 'grew', 'implemented', 'improved',
    'increased', 'initiated', 'launched', 'led', 'maintained', 'managed',
    'mentored', 'negotiated', 'optimised', 'optimized', 'organised',
    'organized', 'oversaw', 'planned', 'prepared', 'processed', 'produced',
    'reconciled', 'reduced', 'resolved', 'reviewed', 'saved', 'secured',
    'simplified', 'spearheaded', 'streamlined', 'supervised', 'supported',
    'trained', 'underwrote', 'originated', 'verified', 'won', 'wrote',
    'assessed', 'advised', 'administered', 'appraised', 'approved', 'monitored',
    'handled', 'onboarded', 'migrated', 'owned', 'renegotiated', 'restructured',
  };

  static const _weakPhrases = [
    'responsible for', 'worked on', 'helped with', 'duties included',
    'assisted with', 'tasked with', 'various tasks', 'etc.', 'and so on',
  ];

  static const _jobWords = {
    'experience', 'team', 'teams', 'work', 'working', 'ability', 'skills',
    'strong', 'including', 'responsibilities', 'requirements', 'role', 'job',
    'company', 'candidate', 'years', 'year', 'must', 'will', 'should', 'able',
    'good', 'excellent', 'knowledge', 'understanding', 'preferred', 'required',
    'plus', 'etc', 'looking', 'join', 'opportunity', 'environment', 'across',
    'within', 'using', 'based', 'related', 'relevant', 'degree', 'bachelor',
    'master', 'about', 'their', 'your', 'our', 'with', 'from', 'that', 'this',
    'have', 'has', 'and', 'the', 'for', 'are', 'you', 'who', 'what', 'can',
    'also', 'such', 'other', 'more', 'than', 'into', 'out', 'all', 'any',
  };

  static String _fold(String word) {
    final w = word.toLowerCase();
    return w.length > 3 && w.endsWith('s') && !w.endsWith('ss') ? w.substring(0, w.length - 1) : w;
  }

  static List<String> _words(String text) => [
        for (final m in RegExp(r"[A-Za-z][A-Za-z0-9+#.'-]*").allMatches(text)) m.group(0)!,
      ];

  /// Role or job-description keywords: the most repeated content words, then the
  /// words of [targetRole]. At most [limit].
  static List<String> keywordsFor(String targetRole, String jobDescription, {int limit = 25}) {
    final out = <String>[];
    void add(String w) {
      final f = _fold(w);
      if (f.length < 3 || _jobWords.contains(f) || out.contains(f)) return;
      out.add(f);
    }

    final counts = <String, int>{};
    for (final w in _words(jobDescription)) {
      final f = _fold(w);
      if (f.length < 3 || _jobWords.contains(f)) continue;
      counts[f] = (counts[f] ?? 0) + 1;
    }
    final ranked = counts.keys.toList()
      ..sort((a, b) {
        final byCount = counts[b]!.compareTo(counts[a]!);
        return byCount != 0 ? byCount : a.compareTo(b);
      });
    for (final w in _words(targetRole)) {
      add(w);
    }
    for (final w in ranked) {
      if (out.length >= limit) break;
      add(w);
    }
    return out.take(limit).toList();
  }

  static AtsReport check(String resume, {String targetRole = '', String jobDescription = ''}) {
    final text = resume.replaceAll('\r\n', '\n');
    final lines = text.split('\n');
    final words = _words(text);
    final wordCount = words.length;
    final checks = <AtsCheck>[];

    // 1. Contact details a recruiter and a parser both look for.
    final hasEmail = _email.hasMatch(text);
    final hasPhone = _hasPhone(text);
    checks.add(
      AtsCheck(
        id: 'contact',
        label: 'Contact details',
        ratio: ((hasEmail ? 1 : 0) + (hasPhone ? 1 : 0)) / 2,
        threshold: 1,
        weight: 1.5,
        detail: hasEmail && hasPhone
            ? 'Email and phone number are present.'
            : 'Missing: ${[if (!hasEmail) 'an email address', if (!hasPhone) 'a phone number'].join(' and ')}.',
      ),
    );

    // 2. Standard section headings, as plain lines.
    final found = <String>[];
    for (final entry in _sectionPatterns.entries) {
      final pattern = RegExp(entry.value, caseSensitive: false);
      final present = lines.any((line) {
        final t = line.trim().replaceAll(RegExp(r'[:\-_=]+$'), '').trim();
        return t.isNotEmpty && t.split(' ').length <= 4 && pattern.hasMatch(t);
      });
      if (present) found.add(entry.key);
    }
    final missingSections = [
      for (final k in _sectionPatterns.keys)
        if (!found.contains(k)) k,
    ];
    checks.add(
      AtsCheck(
        id: 'sections',
        label: 'Standard section headings',
        ratio: found.length / _sectionPatterns.length,
        threshold: 1,
        weight: 2,
        detail: missingSections.isEmpty
            ? 'Experience, Education and Skills headings found.'
            : 'No clear heading for: ${missingSections.join(', ')}. Parsers look for plain headings such as "Work Experience".',
      ),
    );

    // 3. Length: one to two pages.
    final lengthRatio = wordCount < 250
        ? wordCount / 250
        : wordCount > 1100
            ? (1100 / wordCount)
            : 1.0;
    checks.add(
      AtsCheck(
        id: 'length',
        label: 'Length',
        ratio: lengthRatio.clamp(0.0, 1.0),
        threshold: 1,
        weight: 1,
        detail: wordCount < 250
            ? 'About $wordCount words is thin. Aim for 400 to 800 (one to two pages).'
            : wordCount > 1100
                ? 'About $wordCount words is long. Cut to two pages: keep the last 10 years and the strongest results.'
                : 'About $wordCount words: a good length.',
      ),
    );

    // 4. Bullets.
    final bullets = [
      for (final line in lines)
        if (_bulletLine.hasMatch(line)) line.trim().replaceFirst(RegExp(r'^[-•*–·▪●>]\s+'), ''),
    ];
    checks.add(
      AtsCheck(
        id: 'bullets',
        label: 'Bullet points',
        ratio: (bullets.length / 6).clamp(0.0, 1.0),
        threshold: 1,
        weight: 1,
        detail: bullets.length >= 6
            ? '${bullets.length} bullet points: easy to scan.'
            : 'Only ${bullets.length} bullet points. Write each role as short bullets, not paragraphs.',
      ),
    );

    // 5. Action verbs at the start of bullets (or of lines when there are none).
    final units = bullets.isNotEmpty
        ? bullets
        : [
            for (final l in lines)
              if (l.trim().split(' ').length >= 5) l.trim(),
          ];
    var verbStarts = 0;
    for (final u in units) {
      final first = _words(u).isEmpty ? '' : _words(u).first.toLowerCase();
      if (_actionVerbs.contains(first)) verbStarts++;
    }
    final verbRatio = units.isEmpty ? 0.0 : verbStarts / units.length;
    checks.add(
      AtsCheck(
        id: 'verbs',
        label: 'Strong action verbs',
        ratio: (verbRatio / 0.6).clamp(0.0, 1.0),
        threshold: 1,
        weight: 1.5,
        detail: units.isEmpty
            ? 'No bullet lines to check. Start each with a verb such as Led, Built or Reduced.'
            : '${(verbRatio * 100).round()}% of your lines start with an action verb (aim for 60% or more).',
      ),
    );

    // 6. Numbers: results that can be checked.
    final withNumbers = units.where(_hasNumber.hasMatch).length;
    final numberRatio = units.isEmpty ? 0.0 : withNumbers / units.length;
    checks.add(
      AtsCheck(
        id: 'quantified',
        label: 'Results with numbers',
        ratio: (numberRatio / 0.4).clamp(0.0, 1.0),
        threshold: 1,
        weight: 2,
        detail: units.isEmpty
            ? 'No bullet lines to check. Add results with numbers: %, amounts, time saved, team size.'
            : '${(numberRatio * 100).round()}% of your lines include a number (aim for 40% or more).',
      ),
    );

    // 7. Weak, vague phrases.
    final lower = text.toLowerCase();
    var weak = 0;
    for (final p in _weakPhrases) {
      weak += RegExp(RegExp.escape(p)).allMatches(lower).length;
    }
    checks.add(
      AtsCheck(
        id: 'weak',
        label: 'Vague phrases',
        ratio: weak <= 2 ? 1.0 : (1 - (weak - 2) / 8).clamp(0.0, 1.0),
        threshold: 1,
        weight: 1,
        detail: weak <= 2
            ? 'Little vague wording.'
            : '$weak vague phrases such as "responsible for" or "worked on". Say what you achieved instead.',
      ),
    );

    // 8. First person.
    final firstPerson = RegExp(r'\b(?:I|my|me|myself)\b').allMatches(text).length;
    checks.add(
      AtsCheck(
        id: 'person',
        label: 'No first person',
        ratio: firstPerson <= 2 ? 1.0 : (1 - (firstPerson - 2) / 8).clamp(0.0, 1.0),
        threshold: 1,
        weight: 0.5,
        detail: firstPerson <= 2
            ? 'Written without "I" and "my".'
            : 'Uses "I" or "my" $firstPerson times. Resumes drop the pronouns.',
      ),
    );

    // 9. Layout that breaks when text is extracted: tabs, wide gaps, many pipes.
    final wideGapLines = lines.where((l) => RegExp(r'\S {4,}\S').hasMatch(l) || l.contains('\t')).length;
    final pipes = '|'.allMatches(text).length;
    final layoutBad = wideGapLines > 5 || pipes > 8;
    checks.add(
      AtsCheck(
        id: 'layout',
        label: 'Simple layout',
        ratio: layoutBad ? 0.4 : 1.0,
        threshold: 1,
        weight: 1,
        detail: layoutBad
            ? 'The text looks like columns or a table (wide gaps or many "|"). Many ATS read these out of order. Use one column.'
            : 'Reads as a single column.',
      ),
    );

    // 10. Dates.
    final years = _year.allMatches(text).length;
    checks.add(
      AtsCheck(
        id: 'dates',
        label: 'Dates on roles',
        ratio: (years / 4).clamp(0.0, 1.0),
        threshold: 1,
        weight: 1,
        detail: years >= 4
            ? 'Dates are present, so your timeline can be read.'
            : 'Few dates found. Give every role and degree a start and end (Month Year).',
      ),
    );

    // 11. The words of the role.
    final keywords = keywordsFor(targetRole, jobDescription);
    final matched = <String>[];
    final missing = <String>[];
    int? coverage;
    if (keywords.isNotEmpty) {
      final resumeWords = {for (final w in words) _fold(w)};
      for (final k in keywords) {
        (resumeWords.contains(k) ? matched : missing).add(k);
      }
      coverage = (100 * matched.length / keywords.length).round();
      checks.add(
        AtsCheck(
          id: 'keywords',
          label: 'Role keywords',
          ratio: (coverage / 70).clamp(0.0, 1.0),
          threshold: 1,
          weight: 3,
          detail: '$coverage% of the role\'s key words appear (aim for 70% or more).'
              '${missing.isEmpty ? '' : ' Missing: ${missing.take(8).join(', ')}.'}',
        ),
      );
    }

    return AtsReport(
      checks: checks,
      matchedKeywords: matched,
      missingKeywords: missing,
      keywordCoverage: coverage,
    );
  }
}
