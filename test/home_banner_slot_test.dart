import 'package:flutter_test/flutter_test.dart';

import 'package:ai_quiz_app/shared/widgets/dashboard/home_banner_slot.dart';

void main() {
  test('rate limit wins over provider and chat intro', () {
    final kind = resolveHomeBanner(
      dismissedHintIds: const {},
      providersEmpty: true,
      rateLimitUntil: DateTime.now().add(const Duration(hours: 1)),
    );
    expect(kind, HomeBannerKind.rateLimit);
  });

  test('provider empty when no rate limit', () {
    final kind = resolveHomeBanner(
      dismissedHintIds: const {},
      providersEmpty: true,
      rateLimitUntil: null,
    );
    expect(kind, HomeBannerKind.addProvider);
  });

  test('chat intro when provider configured', () {
    final kind = resolveHomeBanner(
      dismissedHintIds: const {},
      providersEmpty: false,
      rateLimitUntil: null,
    );
    expect(kind, HomeBannerKind.chatIntro);
  });
}
