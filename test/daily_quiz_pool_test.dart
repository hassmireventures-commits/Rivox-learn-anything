import 'package:flutter_test/flutter_test.dart';

import 'package:ai_quiz_app/core/constants/quiz_kind.dart';
import 'package:ai_quiz_app/core/services/daily_quiz_pool.dart';

void main() {
  group('pickFreshTopic (no repeated daily topic)', () {
    test('skips topics used recently, in ranked order', () {
      final t = pickFreshTopic(
        ranked: ['Repo rate', 'Inflation', 'Basel norms'],
        recentTopicsNewestFirst: ['Repo rate'],
      );
      expect(t, 'Inflation');
    });

    test('a weak topic cannot come back every day', () {
      final recent = <String>[];
      final picked = <String>[];
      for (var day = 0; day < 4; day++) {
        final t = pickFreshTopic(
          ranked: ['Repo rate', 'Inflation', 'Basel norms', 'KYC'],
          recentTopicsNewestFirst: recent,
        )!;
        picked.add(t);
        recent.insert(0, t);
      }
      expect(picked.toSet().length, 4, reason: picked.join(', '));
    });

    test('comparison ignores case and spacing', () {
      final t = pickFreshTopic(
        ranked: ['Repo Rate', 'KYC'],
        recentTopicsNewestFirst: ['  repo rate '],
      );
      expect(t, 'KYC');
    });

    test('when every candidate was used, the least recently used wins', () {
      final t = pickFreshTopic(
        ranked: ['A', 'B', 'C'],
        recentTopicsNewestFirst: ['A', 'C', 'B'],
      );
      expect(t, 'B');
    });

    test('nothing ranked gives nothing', () {
      expect(pickFreshTopic(ranked: const [], recentTopicsNewestFirst: ['A']), isNull);
      expect(pickFreshTopic(ranked: ['  '], recentTopicsNewestFirst: const []), isNull);
    });
  });

  test('ready quizzes use their own kind, distinct from the daily kind', () {
    expect(QuizKind.dailyReady, isNot(QuizKind.daily));
    expect(QuizKind.dailyReady, 'daily_ready');
  });
}
