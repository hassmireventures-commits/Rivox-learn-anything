import 'package:ai_quiz_app/core/services/daily_content_quality.dart';
import 'package:ai_quiz_app/core/services/daily_content_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('DailyContentQuality', () {
    test('rejects guessed Wikipedia slug without real summary', () {
      const item = DailyContentItem(
        dateKey: '2026-10-31',
        type: 'article',
        title: 'Senior Business Analyst',
        url: 'https://en.wikipedia.org/wiki/Senior_Business_Analyst',
        summary: 'Free overview related to Senior Business Analyst.',
        topic: 'Senior Business Analyst',
      );
      expect(DailyContentQuality.isArticleUsable(item), isFalse);
    });

    test('accepts article with substantive summary', () {
      const item = DailyContentItem(
        dateKey: '2026-10-31',
        type: 'article',
        title: 'Business analysis',
        url: 'https://en.wikipedia.org/wiki/Business_analysis',
        summary:
            'Business analysis is a research discipline for identifying business needs and determining solutions.',
        topic: 'Senior Business Analyst',
      );
      expect(DailyContentQuality.isArticleUsable(item), isTrue);
    });

    test('rejects YouTube search URL as daily video', () {
      const item = DailyContentItem(
        dateKey: '2026-10-31',
        type: 'video',
        title: 'Topic',
        url: 'https://www.youtube.com/results?search_query=topic',
        summary: 'Search YouTube for tutorials on topic.',
        topic: 'Topic',
      );
      expect(DailyContentQuality.isVideoUsable(item), isFalse);
    });

    test('accepts embeddable watch URL', () {
      const item = DailyContentItem(
        dateKey: '2026-10-31',
        type: 'video',
        title: 'Lesson',
        url: 'https://www.youtube.com/watch?v=dQw4w9WgXcQ',
        summary: 'A tutorial video for your goal.',
        topic: 'Topic',
        youtubeVideoId: 'dQw4w9WgXcQ',
      );
      expect(DailyContentQuality.isVideoUsable(item), isTrue);
    });
  });
}
