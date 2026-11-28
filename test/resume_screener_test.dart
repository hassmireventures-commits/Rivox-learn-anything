import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import 'package:ai_quiz_app/core/services/resume/ats_checker.dart';
import 'package:ai_quiz_app/core/services/resume/resume_review.dart';
import 'package:ai_quiz_app/core/services/resume/resume_service.dart';
import 'package:ai_quiz_app/core/services/resume/resume_template.dart';

const _strong = '''
Asha Rao
Mumbai, India | +91 98765 43210 | asha.rao@example.com | linkedin.com/in/asharao

PROFESSIONAL SUMMARY
Credit analyst with six years of experience in retail and SME lending, skilled in underwriting, risk assessment and credit policy, aiming for a senior credit risk role.

SKILLS
Tools: Excel, SQL, Power BI, Finacle
Domain: credit underwriting, risk assessment, KYC, loan documentation, RBI regulations
Languages: English, Hindi, Marathi

WORK EXPERIENCE
Senior Credit Analyst, Example Bank, Mumbai
March 2021 to Present
- Underwrote 420 SME loan applications worth 85 crore, keeping the default rate below 1.8%
- Reduced loan processing time by 30% by automating document checks in Excel and SQL
- Led a team of 4 analysts and trained 12 new joiners on credit policy and RBI norms
- Built a Power BI dashboard that cut monthly reporting effort from 3 days to 4 hours
- Reviewed 150 borrower files each quarter and flagged 22 high-risk accounts for early action

Credit Analyst, Sample Finance, Pune
June 2018 to February 2021
- Assessed 600 retail loan files and improved approval accuracy by 12% through scorecard changes
- Prepared credit memos for loans up to 5 crore and presented them to the credit committee
- Resolved 95% of customer documentation queries within two working days
- Reconciled 40 portfolio accounts monthly and corrected 18 data errors found in audits
- Supported the audit team during 3 internal audits with zero major findings

PROJECTS
Credit Scorecard Revamp, Example Bank, 2022
- Redesigned the SME scorecard with 14 new variables and raised predictive accuracy by 9%
- Trained 25 relationship managers on the new scorecard and cut rework by 18%
- Presented the results to the risk committee and secured approval for a wider rollout in 2023

EDUCATION
MBA in Finance, Example University, 2018
B.Com, Sample College, 2016

CERTIFICATIONS
Certified Credit Professional, 2020
''';

const _weak = '''
I was responsible for helping with various tasks at my bank. I worked on loans and
did many things for customers and my manager. I am a hard working person who is a
quick learner and a team player etc.
''';

String _validAi({
  double score = 7.5,
  List<Map<String, String>>? fixes,
  String comment = 'The experience section names real results but the summary is generic.',
}) {
  return jsonEncode({
    'dimensions': [
      for (final id in ['impact', 'keywords', 'clarity', 'structure', 'ats', 'professionalism'])
        {'id': id, 'score': score, 'comment': comment},
    ],
    'strengths': ['Results are backed by numbers in the first role.', 'Clear one column layout.'],
    'fixes': fixes ??
        [
          {'priority': 'medium', 'text': 'Add a line in the summary naming the exact role you want next.'},
        ],
    'summary': 'A solid resume with real results. Name the target role in the summary first.',
  });
}

void main() {
  group('AtsChecker', () {
    test('a well built resume scores high and passes the core checks', () {
      final report = AtsChecker.check(_strong);
      for (final id in ['contact', 'sections', 'bullets', 'verbs', 'quantified', 'dates', 'layout', 'person']) {
        expect(report.byId(id)!.passed, isTrue, reason: '$id: ${report.byId(id)!.detail}');
      }
      expect(report.score, greaterThanOrEqualTo(8.0));
    });

    test('a weak paragraph resume fails the basics and scores low', () {
      final report = AtsChecker.check(_weak);
      expect(report.byId('contact')!.passed, isFalse);
      expect(report.byId('sections')!.passed, isFalse);
      expect(report.byId('quantified')!.passed, isFalse);
      expect(report.byId('weak')!.passed, isFalse);
      expect(report.byId('person')!.passed, isFalse);
      expect(report.score, lessThan(4.0));
    });

    test('a date range is not mistaken for a phone number', () {
      final report = AtsChecker.check('Jane Doe\njane@example.com\nWork Experience\nAnalyst, March 2019 - June 2023\n');
      final contact = report.byId('contact')!;
      expect(contact.passed, isFalse);
      expect(contact.detail, contains('phone'));
    });

    test('a real phone number is found in common formats', () {
      for (final phone in ['+91 98765 43210', '(555) 123-4567', '+1 555 123 4567', '9876543210']) {
        final report = AtsChecker.check('Name\nname@example.com\n$phone\n');
        expect(report.byId('contact')!.passed, isTrue, reason: phone);
      }
    });

    test('columns and tables are flagged', () {
      final tabs = List.generate(8, (i) => 'Skill $i\t\tLevel $i').join('\n');
      expect(AtsChecker.check(tabs).byId('layout')!.passed, isFalse);
    });

    test('role keywords are matched and the missing ones listed', () {
      const jd = 'We need a credit analyst skilled in underwriting, risk assessment, '
          'credit policy and covenant monitoring. Underwriting experience is key.';
      final report = AtsChecker.check(_strong, targetRole: 'Credit Analyst', jobDescription: jd);
      expect(report.keywordCoverage, isNotNull);
      expect(report.matchedKeywords, contains('underwriting'));
      expect(report.missingKeywords, contains('covenant'));
      expect(report.byId('keywords'), isNotNull);
    });

    test('without a role or job description there is no keyword check', () {
      final report = AtsChecker.check(_strong);
      expect(report.keywordCoverage, isNull);
      expect(report.byId('keywords'), isNull);
    });

    test('the same text always gives the same score', () {
      expect(AtsChecker.check(_strong).score, AtsChecker.check(_strong).score);
    });
  });

  group('ResumeRating caps', () {
    const allEights = {
      'impact': 8.0, 'keywords': 8.0, 'clarity': 8.0, 'structure': 8.0, 'ats': 8.0, 'professionalism': 8.0,
    };

    test('the overall is the weighted mean of the six parts', () {
      expect(ResumeRating.overall(allEights), 8.0);
      expect(
        ResumeRating.overall({...allEights, 'impact': 10.0, 'professionalism': 0.0}),
        closeTo(8.0 + (10 - 8) * 0.25 - 8 * 0.10, 0.06),
      );
    });

    test('one high priority fix caps the rating at 8.4', () {
      final capped = ResumeRating.applyCaps(
        overall: 9.2,
        scores: {...allEights, 'impact': 9.5},
        fixes: [const ResumeFix(priority: 'high', text: 'Add contact details to the top.')],
        atsScore: 9.0,
      );
      expect(capped, 8.4);
    });

    test('three high priority fixes cap it at 6.9', () {
      final fixes = [for (var i = 0; i < 3; i++) ResumeFix(priority: 'high', text: 'Fix number $i properly.')];
      expect(
        ResumeRating.applyCaps(overall: 9.0, scores: allEights, fixes: fixes, atsScore: 9.0),
        6.9,
      );
    });

    test('a weak ATS score caps it at 7.9 and a very weak part at 6.5', () {
      expect(
        ResumeRating.applyCaps(overall: 9.0, scores: allEights, fixes: const [], atsScore: 6.0),
        7.9,
      );
      expect(
        ResumeRating.applyCaps(
          overall: 9.0,
          scores: {...allEights, 'impact': 3.0},
          fixes: const [],
          atsScore: 9.0,
        ),
        6.5,
      );
    });

    test('any fix left caps it at 9.4, and 10 needs every part at 9.5 with nothing to fix', () {
      const high = {
        'impact': 9.8, 'keywords': 9.8, 'clarity': 9.8, 'structure': 9.8, 'ats': 9.8, 'professionalism': 9.8,
      };
      expect(
        ResumeRating.applyCaps(
          overall: 9.8,
          scores: high,
          fixes: const [ResumeFix(priority: 'low', text: 'Tighten the summary a little.')],
          atsScore: 9.8,
        ),
        9.4,
      );
      expect(
        ResumeRating.applyCaps(overall: 10.0, scores: high, fixes: const [], atsScore: 9.8),
        10.0,
      );
      expect(
        ResumeRating.applyCaps(
          overall: 10.0,
          scores: {...high, 'clarity': 9.0},
          fixes: const [],
          atsScore: 9.8,
        ),
        9.9,
      );
    });

    test('the verdict follows the score', () {
      expect(ResumeRating.verdictFor(9.2), ReviewVerdict.ready);
      expect(ResumeRating.verdictFor(8.0), ReviewVerdict.almost);
      expect(ResumeRating.verdictFor(6.0), ReviewVerdict.needsWork);
      expect(ResumeRating.verdictFor(3.0), ReviewVerdict.rewrite);
      expect(ResumeRating.verdictLabel(ReviewVerdict.ready), 'Ready to send');
    });
  });

  group('the AI answer gate', () {
    test('a complete answer passes', () {
      expect(ResumeRating.isValidAiJson(_validAi()), isTrue);
    });

    test('a stub comment, a missing part or a bad score is rejected', () {
      expect(ResumeRating.isValidAiJson(_validAi(comment: '...')), isFalse);
      expect(ResumeRating.isValidAiJson(_validAi(comment: 'short')), isFalse);
      final missing = jsonDecode(_validAi()) as Map<String, dynamic>;
      (missing['dimensions'] as List).removeLast();
      expect(ResumeRating.isValidAiJson(jsonEncode(missing)), isFalse);
      expect(ResumeRating.isValidAiJson(_validAi(score: 11)), isFalse);
      expect(ResumeRating.isValidAiJson('not json at all'), isFalse);
    });

    test('a fix needs a known priority and real text', () {
      expect(
        ResumeRating.isValidAiJson(
          _validAi(fixes: [
            {'priority': 'urgent', 'text': 'Add contact details to the top of the page.'},
          ]),
        ),
        isFalse,
      );
      expect(
        ResumeRating.isValidAiJson(
          _validAi(fixes: [
            {'priority': 'high', 'text': 'fix'},
          ]),
        ),
        isFalse,
      );
    });

    test('no fixes is accepted only when every part scores 9 or more', () {
      expect(ResumeRating.isValidAiJson(_validAi(score: 7.0, fixes: [])), isFalse);
      expect(ResumeRating.isValidAiJson(_validAi(score: 9.2, fixes: [])), isTrue);
    });
  });

  group('building the review', () {
    test('the ATS part is the measured score, whatever the AI said', () {
      final ats = AtsChecker.check(_strong);
      final review = ResumeRating.fromAiJson(_validAi(score: 3.0), ats)!;
      final atsPart = review.dimensions.firstWhere((d) => d.id == 'ats');
      expect(atsPart.score, ats.score);
      expect(review.aiReviewed, isTrue);
      expect(review.dimensions.map((d) => d.id), ResumeRating.dimensions.map((d) => d.id));
    });

    test('the keyword part averages the AI and the measured coverage', () {
      const jd = 'credit analyst underwriting risk assessment covenant monitoring';
      final ats = AtsChecker.check(_strong, targetRole: 'Credit Analyst', jobDescription: jd);
      final review = ResumeRating.fromAiJson(_validAi(score: 8.0), ats)!;
      final part = review.dimensions.firstWhere((d) => d.id == 'keywords');
      expect(part.score, closeTo((8.0 + ats.keywordCoverage! / 10) / 2, 0.06));
    });

    test('a measured problem the AI missed is added as a high priority fix first', () {
      final ats = AtsChecker.check(_weak);
      final review = ResumeRating.fromAiJson(_validAi(), ats)!;
      expect(review.fixes.first.isHigh, isTrue);
      expect(review.fixes.map((f) => f.text).join(' '), contains('email'));
      expect(review.overall, lessThanOrEqualTo(6.9));
    });

    test('a resume with no AI answer gets the offline review, marked as such', () {
      final review = ResumeRating.offline(AtsChecker.check(_weak));
      expect(review.aiReviewed, isFalse);
      expect(review.dimensions, hasLength(6));
      expect(review.overall, lessThan(5.0));
      expect(review.verdict, ReviewVerdict.rewrite);
      expect(review.fixes, isNotEmpty);
      expect(review.summary, contains('offline'));
    });

    test('a strong resume scores well offline and stays under 10', () {
      final review = ResumeRating.offline(AtsChecker.check(_strong));
      expect(review.overall, greaterThanOrEqualTo(7.5));
      expect(review.overall, lessThan(10.0));
    });
  });

  group('ResumeService', () {
    ResumeService serviceReturning(Future<String> Function() answer) => ResumeService(
          complete: ({required userPrompt, required systemPrompt, validateContent}) => answer(),
        );

    test('uses the AI answer when it passes the gate', () async {
      final service = serviceReturning(() async => _validAi());
      final review = await service.review(resumeText: _strong);
      expect(review.aiReviewed, isTrue);
    });

    test('falls back to the offline review when the AI fails or answers badly', () async {
      final failing = serviceReturning(() async => throw StateError('no network'));
      expect((await failing.review(resumeText: _strong)).aiReviewed, isFalse);
      final garbage = serviceReturning(() async => 'sorry, I cannot help');
      expect((await garbage.review(resumeText: _strong)).aiReviewed, isFalse);
    });

    test('the review prompt carries the resume, the role and the measured problems', () {
      final ats = AtsChecker.check(_weak, targetRole: 'Loan Officer');
      final prompt = ResumeService.buildReviewPrompt(resume: _weak, ats: ats, targetRole: 'Loan Officer');
      expect(prompt, contains('Loan Officer'));
      expect(prompt, contains('I was responsible'));
      expect(prompt, contains('Contact details'));
      for (final d in ResumeRating.dimensions) {
        expect(prompt, contains('"${d.id}"'));
      }
    });

    test('the rewrite prompt forbids inventing facts and carries the layout and the fixes', () {
      final ats = AtsChecker.check(_weak);
      final review = ResumeRating.offline(ats);
      final prompt = ResumeService.buildImprovePrompt(resume: _weak, review: review);
      expect(prompt, contains('Do not add employers'));
      expect(prompt, contains('[add number]'));
      expect(prompt, contains('WORK EXPERIENCE'));
      expect(prompt, contains(review.fixes.first.text));
    });

    test('a rewrite is accepted only when it is a real resume', () {
      expect(ResumeService.isValidImproveJson(jsonEncode({'resume': 'too short', 'changes': ['x']})), isFalse);
      expect(
        ResumeService.isValidImproveJson(
          jsonEncode({'resume': _strong, 'changes': ['Added numbers to the bullets of the first role.']}),
        ),
        isTrue,
      );
      expect(ResumeService.isValidImproveJson(jsonEncode({'resume': _strong, 'changes': []})), isFalse);
      expect(ResumeService.isValidImproveJson('{broken'), isFalse);
    });

    test('improve returns the rewrite with its own ATS score', () async {
      final service = serviceReturning(
        () async => jsonEncode({
          'resume': _strong,
          'changes': ['Added numbers to the bullets of the first role.'],
        }),
      );
      final review = ResumeRating.offline(AtsChecker.check(_weak));
      final improved = await service.improve(resumeText: _weak, review: review);
      expect(improved.ats.score, greaterThanOrEqualTo(8.0));
      expect(improved.changes, isNotEmpty);
    });

    test('clean normalises line endings and caps the length', () {
      expect(ResumeService.clean('a\r\n\r\n\r\n\r\nb'), 'a\n\nb');
      expect(ResumeService.clean('x' * 20000).length, ResumeService.maxChars);
    });
  });

  group('the template', () {
    test('the template passes its own ATS check on structure', () {
      final report = AtsChecker.check(ResumeTemplate.text);
      expect(report.byId('sections')!.passed, isTrue);
      expect(report.byId('bullets')!.passed, isTrue);
      expect(report.byId('layout')!.passed, isTrue);
    });

    test('the rules are listed and use no em dash', () {
      expect(ResumeTemplate.rules.length, greaterThanOrEqualTo(6));
      expect(ResumeTemplate.rules.join(' ').contains('—'), isFalse);
      expect(ResumeTemplate.text.contains('—'), isFalse);
    });
  });
}
