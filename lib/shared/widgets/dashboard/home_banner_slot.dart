import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/guidance/guidance_controller.dart';
import '../../../core/locale/app_localizations_ext.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/router/ask_navigation.dart';
import '../../../core/theme/rivox_tokens.dart';
import '../api_limit_banner.dart';
import '../app_card.dart';
import '../tonal_icon.dart';

/// At most one contextual banner on Home (rate limit beats provider setup beats chat intro).
enum HomeBannerKind { rateLimit, addProvider, chatIntro }

HomeBannerKind? resolveHomeBanner({
  required Set<String> dismissedHintIds,
  required bool providersEmpty,
  required DateTime? rateLimitUntil,
}) {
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
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final dismissedHints = ref
        .watch(guidanceControllerProvider)
        .dismissedHintIds;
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
        color: scheme.surfaceContainerHigh,
        onTap: () => context.push('/settings/providers'),
        child: Row(
          children: [
            const TonalIcon(Icons.key_rounded, tone: TonalTone.tertiary),
            const SizedBox(width: RivoxSpace.md),
            Expanded(
              child: Text(
                l10n.dashboardAddProviderPrompt,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurface,
                ),
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: scheme.onSurfaceVariant,
            ),
          ],
        ),
      ),
      HomeBannerKind.chatIntro => AppCard(
        color: scheme.surfaceContainerHigh,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const TonalIcon(
              Icons.chat_bubble_rounded,
              tone: TonalTone.secondary,
            ),
            const SizedBox(width: RivoxSpace.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.dashboardChatIntroTitle,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: scheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: RivoxSpace.xs),
                  Text(
                    l10n.dashboardChatIntroBody,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: RivoxSpace.md),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: () => ref
                            .read(guidanceControllerProvider.notifier)
                            .dismissHint(chatIntroHintId),
                        child: Text(l10n.commonDismiss),
                      ),
                      const SizedBox(width: RivoxSpace.sm),
                      FilledButton.tonal(
                        onPressed: () {
                          ref
                              .read(guidanceControllerProvider.notifier)
                              .dismissHint(chatIntroHintId);
                          openAsk(
                            context,
                            prompt:
                                'What should I do today based on my goal and progress?',
                          );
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
