import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/product_experience_flags.dart';
import '../../../core/locale/app_localizations_ext.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/rivox_tokens.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/bottom_native_ad_slot.dart';
import '../../../shared/widgets/tonal_icon.dart';
import '../../../shared/widgets/dashboard/concept_mastery_map_view.dart';
import '../../../shared/widgets/dashboard/dashboard_page_scaffold.dart';

/// Profile hub: settings, history, and account shortcuts (replaces History tab).
class YouScreen extends ConsumerWidget {
  const YouScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;

    return DashboardPageScaffold(
      embedInShell: true,
      title: l10n.navYou,
      subtitle: l10n.youScreenSubtitle,
      actions: const [],
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: AppTheme.pageHorizontal),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              const SizedBox(height: AppTheme.cardGap),
              if (ProductExperienceFlags.settingsHubSplit) ...[
                AppCard(
                  onTap: () => context.push('/settings/study'),
                  semanticsLabel:
                      '${l10n.settingsHubStudyTitle}, ${l10n.settingsHubStudySubtitle}',
                  child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const TonalIcon(Icons.flag_rounded),
                    title: Text(l10n.settingsHubStudyTitle),
                    subtitle: Text(l10n.settingsHubStudySubtitle),
                    trailing: const Icon(Icons.chevron_right_rounded),
                  ),
                ),
                const SizedBox(height: AppTheme.cardGap),
                AppCard(
                  onTap: () => context.push('/settings/account'),
                  semanticsLabel:
                      '${l10n.settingsHubAccountTitle}, ${l10n.settingsHubAccountSubtitle}',
                  child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const TonalIcon(Icons.person_rounded, tone: TonalTone.info),
                    title: Text(l10n.settingsHubAccountTitle),
                    subtitle: Text(l10n.settingsHubAccountSubtitle),
                    trailing: const Icon(Icons.chevron_right_rounded),
                  ),
                ),
                const SizedBox(height: AppTheme.cardGap),
                AppCard(
                  onTap: () => context.push('/settings/ai'),
                  semanticsLabel:
                      '${l10n.settingsHubAiTitle}, ${l10n.settingsHubAiSubtitle}',
                  child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const TonalIcon(Icons.smart_toy_rounded, tone: TonalTone.secondary),
                    title: Text(l10n.settingsHubAiTitle),
                    subtitle: Text(l10n.settingsHubAiSubtitle),
                    trailing: const Icon(Icons.chevron_right_rounded),
                  ),
                ),
                const SizedBox(height: AppTheme.cardGap),
              ] else ...[
                AppCard(
                  onTap: () => context.push('/settings'),
                  semanticsLabel:
                      '${l10n.settingsTitle}, ${l10n.youSettingsSubtitle}',
                  child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const TonalIcon(Icons.tune_rounded),
                    title: Text(l10n.settingsTitle),
                    subtitle: Text(l10n.youSettingsSubtitle),
                    trailing: const Icon(Icons.chevron_right_rounded),
                  ),
                ),
                const SizedBox(height: AppTheme.cardGap),
              ],
              AppCard(
                onTap: () => showConceptMasterySheet(context),
                semanticsLabel:
                    '${l10n.youConceptMapTitle}, ${l10n.youConceptMapSubtitle}',
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const TonalIcon(Icons.hub_rounded, tone: TonalTone.info),
                  title: Text(l10n.youConceptMapTitle),
                  subtitle: Text(l10n.youConceptMapSubtitle),
                  trailing: const Icon(Icons.chevron_right_rounded),
                ),
              ),
              const SizedBox(height: AppTheme.cardGap),
              AppCard(
                onTap: () => context.push('/history-full'),
                semanticsLabel:
                    '${l10n.navHistory}, ${l10n.youHistorySubtitle}',
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const TonalIcon(Icons.history_rounded, tone: TonalTone.secondary),
                  title: Text(l10n.navHistory),
                  subtitle: Text(l10n.youHistorySubtitle),
                  trailing: const Icon(Icons.chevron_right_rounded),
                ),
              ),
              const SizedBox(height: AppTheme.cardGap),
              AppCard(
                onTap: () => context.push('/support'),
                semanticsLabel:
                    '${l10n.supportTitle}, ${l10n.youSupportSubtitle}',
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const TonalIcon(Icons.favorite_rounded, tone: TonalTone.info),
                  title: Text(l10n.supportTitle),
                  subtitle: Text(l10n.youSupportSubtitle),
                  trailing: const Icon(Icons.chevron_right_rounded),
                ),
              ),
              const ScrollableNativeAdSlot(slotId: 'you'),
              const SizedBox(height: RivoxSpace.xl),
            ]),
          ),
        ),
      ],
    );
  }
}
