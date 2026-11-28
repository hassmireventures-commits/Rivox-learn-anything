import 'package:flutter_test/flutter_test.dart';

import 'package:ai_quiz_app/core/constants/quiz_kind.dart';

void main() {
  test('daily, quick and demo quizzes show the native ad', () {
    expect(quizKindShowsAds(QuizKind.daily), isTrue);
    expect(quizKindShowsAds(QuizKind.quick), isTrue);
    expect(quizKindShowsAds(QuizKind.demo), isTrue);
  });

  test('mock, interview and multiplayer stay ad free', () {
    expect(quizKindShowsAds(QuizKind.mock), isFalse);
    expect(quizKindShowsAds(QuizKind.interview), isFalse);
    expect(quizKindShowsAds(QuizKind.multiplayer), isFalse);
  });
}
