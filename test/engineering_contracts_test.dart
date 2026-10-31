import 'package:flutter_test/flutter_test.dart';

import 'package:ai_quiz_app/core/constants/notification_channels.dart';

void main() {
  test('notification channels are isolated per product surface', () {
    expect(NotificationChannels.quickQuestion, isNot(NotificationChannels.streakSaver));
    expect(NotificationChannels.quickQuestion, isNot(NotificationChannels.quizOfTheDay));
    expect(NotificationChannels.streakSaver, isNot(NotificationChannels.quizOfTheDay));
  });

  test('channel ids include version suffix for Android immutability', () {
    expect(NotificationChannels.quickQuestion, contains('_v'));
    expect(NotificationChannels.quizOfTheDay, contains('_v'));
  });
}
