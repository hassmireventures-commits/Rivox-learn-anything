import 'dart:io';

import 'package:ai_quiz_app/core/services/notification_copy_bandit.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('NotificationCopyBandit.pickIndex', () {
    test('rotates by day until something is opened', () {
      expect(NotificationCopyBandit.pickIndex(opens: [0, 0, 0], variantCount: 3, dayIndex: 0), 0);
      expect(NotificationCopyBandit.pickIndex(opens: [0, 0, 0], variantCount: 3, dayIndex: 1), 1);
      expect(NotificationCopyBandit.pickIndex(opens: [0, 0, 0], variantCount: 3, dayIndex: 3), 0);
    });

    test('keeps the title that was opened most', () {
      expect(NotificationCopyBandit.pickIndex(opens: [0, 2, 1], variantCount: 3, dayIndex: 9), 1);
    });

    test('a tie rotates among the tied titles only', () {
      expect(NotificationCopyBandit.pickIndex(opens: [2, 2, 0], variantCount: 3, dayIndex: 0), 0);
      expect(NotificationCopyBandit.pickIndex(opens: [2, 2, 0], variantCount: 3, dayIndex: 1), 1);
      expect(NotificationCopyBandit.pickIndex(opens: [2, 2, 0], variantCount: 3, dayIndex: 2), 0);
    });
  });

  group('NotificationCopyStore', () {
    late Directory dir;

    setUp(() async {
      dir = await Directory.systemTemp.createTemp('notification_copy_');
    });

    tearDown(() async {
      if (await dir.exists()) await dir.delete(recursive: true);
    });

    test('an open locks the next title onto that wording', () async {
      final store = NotificationCopyStore(file: File('${dir.path}/copy.json'));
      final first = await store.pick('streak');
      expect(NotificationCopyBandit.variants['streak'], contains(first));
      await store.recordOpen('streak');
      final second = await store.pick('streak');
      expect(second, first);
    });

    test('an open before any title was scheduled is ignored', () async {
      final store = NotificationCopyStore(file: File('${dir.path}/copy.json'));
      await store.recordOpen('quick');
      final title = await store.pick('quick');
      expect(NotificationCopyBandit.variants['quick'], contains(title));
    });
  });
}