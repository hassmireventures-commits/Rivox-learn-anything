import 'package:flutter_test/flutter_test.dart';

import 'package:ai_quiz_app/core/constants/quiz_kind.dart';
import 'package:ai_quiz_app/shared/widgets/quiz_bottom_banner_ad.dart';

void main() {
  test('daily and quick quizzes show bottom banner', () {
    expect(quizKindShowsBottomBanner(QuizKind.daily), isTrue);
    expect(quizKindShowsBottomBanner(QuizKind.quick), isTrue);
    expect(quizKindShowsBottomBanner(QuizKind.demo), isTrue);
  });

  test('mock and interview hide bottom banner', () {
    expect(quizKindShowsBottomBanner(QuizKind.mock), isFalse);
    expect(quizKindShowsBottomBanner(QuizKind.interview), isFalse);
    expect(quizKindShowsBottomBanner(QuizKind.multiplayer), isFalse);
  });
}
