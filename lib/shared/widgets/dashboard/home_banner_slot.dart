import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/product_experience_flags.dart';
import '../../../core/guidance/guidance_controller.dart';
import '../../../core/locale/app_localizations_ext.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../api_limit_banner.dart';
import '../../../core/router/ask_navigation.dart';
import '../app_card.dart';

/// At most one contextual banner on Home (rate limit beats provider setup beats chat intro).
enum HomeBannerKind { rateLimit, addProvider, chatIntro }

HomeBannerKind? resolveHomeBanner({
  required Set<String> dismissedHintIds,
  required bool providersEmpty,
  required DateTime? rateLimitUntil,
}) {
  if (!ProductExperienceFlags.homeSingleBannerQueue) return null;
  final now = DateTime.now();
  if (rateLimitUntil != null && rateLimitUntil.isAfter(now)) {
    return HomeBannerKind.rateLimit;
  }
  if (providersEmpty) return HomeBannerKind.addProvider;
  const chatIntroHintId = 'chat_intro';
  if (!dismissedHintIds.contains(chatIntroHintId)) {
    return HomeBannerKind.chatIntro;
  }
  return null;
}

class HomeBannerSlot extends ConsumerWidget {
  const HomeBannerSlot({super.key, required this.chatIntroHintId});

  final String chatIntroHintId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ProductExperienceFlags.homeSingleBannerQueue) {
      return const SizedBox.shrink();
    }
    final l10n = context.l10n;
    final dismissedHints = ref.watch(guidanceControllerProvider).dismissedHintIds;
    final providersAsync = ref.watch(aiProvidersProvider);
    final rateLimitAsync = ref.watch(activeRateLimitProvider);
    final providersEmpty = providersAsync.asData?.value.isEmpty ?? false;
    final limit = rateLimitAsync.asData?.value;
    final until = limit?.retryAfterUntil;

    final kind = resolveHomeBanner(
      dismissedHintIds: dismissedHints.toSet(),
      providersEmpty: providersEmpty,
      rateLimitUntil: until,
    );
    if (kind == null) return const SizedBox.shrink();

    return switch (kind) {
      HomeBannerKind.rateLimit => ApiLimitCountdownBanner(
          providerName: limit!.providerKey,
          retryAfterUntil: until!,
          onExpired: () => ref.invalidate(activeRateLimitProvider),
        ),
      HomeBannerKind.addProvider => AppCard(
          color: AppTheme.accentOrange.withValues(alpha: 0.18),
          onTap: () => context.push('/settings/providers'),
          child: Row(
            children: [
              const Icon(Icons.key_rounded, color: AppTheme.accentOrange),
              const SizedBox(width: 12),
              Expanded(child: Text(l10n.dashboardAddProviderPrompt)),
              const Icon(Icons.chevron_right_rounded),
            ],
          ),
        ),
      HomeBannerKind.chatIntro => AppCard(
          color: AppTheme.purpleStart.withValues(alpha: 0.10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.chat_bubble_rounded, color: AppTheme.purpleStart),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.dashboardChatIntroTitle,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      l10n.dashboardChatIntroBody,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: () => ref
                              .read(guidanceControllerProvider.notifier)
                              .dismissHint(chatIntroHintId),
                          child: Text(l10n.commonDismiss),
                        ),
                        const SizedBox(width: 4),
                        FilledButton(
                          onPressed: () {
                            ref.read(guidanceControllerProvider.notifier).dismissHint(chatIntroHintId);
                            if (ProductExperienceFlags.agenticFourTabShell) {
                              openAsk(
                                context,
                                prompt:
                                    'What should I do today based on my goal and progress?',
                              );
                            } else {
                              context.push('/chat');
                            }
                          },
                          child: Text(l10n.dashboardChatIntroAction),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
    };
  }
}
