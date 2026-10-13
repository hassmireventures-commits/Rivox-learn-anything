import 'package:ai_quiz_app/core/personalization/starter_paths.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('IELTS, coding, fitness, and drawing each get their pack', () {
    expect(StarterPaths.match('IELTS band 7')!.id, 'ielts');
    expect(StarterPaths.match('coding interview')!.id, 'coding-interview');
    expect(StarterPaths.match('a fitness plan')!.id, 'fitness');
    expect(StarterPaths.match('learn drawing')!.id, 'drawing');
  });

  test('NEET is not forced onto one of the four packs', () {
    expect(StarterPaths.offer('Technical Scrum Master'), isEmpty);
    expect(StarterPaths.offer('IELTS band 7').single.id, 'ielts');
  });

  test('each pack stores four modules with a title and a summary', () {
    for (final pack in StarterPaths.packs) {
      expect(pack.steps, hasLength(4));
      for (final step in pack.steps) {
        expect((step['title'] as String).trim(), isNotEmpty);
        expect((step['summary'] as String).trim(), isNotEmpty);
        expect(step.containsKey('youtubeVideoId'), isFalse);
      }
    }
  });
}
