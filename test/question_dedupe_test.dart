import 'package:flutter_test/flutter_test.dart';

import 'package:ai_quiz_app/core/services/question_dedupe.dart';

void main() {
  group('isRepeat', () {
    test('the same question reworded is a repeat', () {
      expect(
        QuestionDedupe.isRepeat(
          'What is the repo rate set by the RBI?',
          'Which rate is the repo rate that the RBI sets?',
        ),
        isTrue,
      );
    });

    test('plural and filler words do not hide a repeat', () {
      expect(
        QuestionDedupe.isRepeat(
          'Which banks are regulated by the Reserve Bank of India?',
          'What bank is regulated by Reserve Bank of India?',
        ),
        isTrue,
      );
    });

    test('a question on a different fact is not a repeat', () {
      expect(
        QuestionDedupe.isRepeat(
          'What is the repo rate set by the RBI?',
          'Who appoints the Governor of the Reserve Bank of India?',
        ),
        isFalse,
      );
    });

    test('two empty or filler-only questions only match when identical', () {
      expect(QuestionDedupe.isRepeat('Which is the?', 'What is this?'), isFalse);
      expect(QuestionDedupe.isRepeat('What is the?', 'what is the?'), isTrue);
    });
  });

  group('fresh', () {
    test('drops questions asked before and keeps the order of the rest', () {
      final kept = QuestionDedupe.fresh<String>(
        [
          'What is the repo rate set by the RBI?',
          'How does UPI settle payments between banks?',
          'What does NPA stand for in banking?',
        ],
        (q) => q,
        ['Which rate is the repo rate that the RBI sets?'],
      );
      expect(kept, [
        'How does UPI settle payments between banks?',
        'What does NPA stand for in banking?',
      ]);
    });

    test('also drops a repeat inside the new list itself', () {
      final kept = QuestionDedupe.fresh<String>(
        [
          'What does NPA stand for in banking?',
          'In banking, what does the term NPA stand for?',
          'What is the cash reserve ratio?',
        ],
        (q) => q,
        const [],
      );
      expect(kept, hasLength(2));
      expect(kept.first, 'What does NPA stand for in banking?');
      expect(kept.last, 'What is the cash reserve ratio?');
    });

    test('with nothing asked before, everything is kept', () {
      expect(
        QuestionDedupe.fresh<String>(['One fact here', 'Another distinct matter'], (q) => q, const []),
        hasLength(2),
      );
    });
  });
}
