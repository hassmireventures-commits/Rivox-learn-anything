import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/notification_history_store.dart';

/// How many saved notifications the learner has not opened yet, for the badge
/// on Home's bell. Invalidate it after returning from the notification list.
final unreadNotificationCountProvider = FutureProvider.autoDispose<int>((
  ref,
) async {
  try {
    final items = await NotificationHistoryStore.instance.list();
    return items.where((i) => !i.read).length;
  } catch (_) {
    return 0;
  }
});
