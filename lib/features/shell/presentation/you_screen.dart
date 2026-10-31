import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/product_experience_flags.dart';
import '../../../core/locale/app_localizations_ext.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/dashboard/dashboard_page_scaffold.dart';

/// Profile hub: settings, history, and account shortcuts (replaces History tab).
class YouScreen extends ConsumerWidget {
  const YouScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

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
                  child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(Icons.flag_outlined, color: theme.colorScheme.primary),
                    title: Text(l10n.settingsHubStudyTitle),
                    subtitle: Text(l10n.settingsHubStudySubtitle),
                    trailing: const Icon(Icons.chevron_right_rounded),
                  ),
                ),
                const SizedBox(height: AppTheme.cardGap),
                AppCard(
                  onTap: () => context.push('/settings/account'),
                  child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(Icons.person_outline_rounded, color: theme.colorScheme.primary),
                    title: Text(l10n.settingsHubAccountTitle),
                    subtitle: Text(l10n.settingsHubAccountSubtitle),
                    trailing: const Icon(Icons.chevron_right_rounded),
                  ),
                ),
                const SizedBox(height: AppTheme.cardGap),
                AppCard(
                  onTap: () => context.push('/settings/ai'),
                  child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(Icons.smart_toy_outlined, color: theme.colorScheme.secondary),
                    title: Text(l10n.settingsHubAiTitle),
                    subtitle: Text(l10n.settingsHubAiSubtitle),
                    trailing: const Icon(Icons.chevron_right_rounded),
                  ),
                ),
                const SizedBox(height: AppTheme.cardGap),
              ] else
                AppCard(
                  onTap: () => context.push('/settings'),
                  child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(Icons.tune_rounded, color: theme.colorScheme.primary),
                    title: Text(l10n.settingsTitle),
                    subtitle: Text(l10n.youSettingsSubtitle),
                    trailing: const Icon(Icons.chevron_right_rounded),
                  ),
                ),
              if (ProductExperienceFlags.settingsHubSplit)
                AppCard(
                  onTap: () => context.push('/settings'),
                  child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(Icons.tune_rounded, color: theme.colorScheme.primary),
                    title: Text(l10n.settingsHubAllSettings),
                    subtitle: Text(l10n.youSettingsSubtitle),
                    trailing: const Icon(Icons.chevron_right_rounded),
                  ),
                ),
              const SizedBox(height: AppTheme.cardGap),
              AppCard(
                onTap: () => context.push('/history-full'),
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.history_rounded, color: theme.colorScheme.secondary),
                  title: Text(l10n.navHistory),
                  subtitle: Text(l10n.youHistorySubtitle),
                  trailing: const Icon(Icons.chevron_right_rounded),
                ),
              ),
              const SizedBox(height: AppTheme.cardGap),
              AppCard(
                onTap: () => context.push('/support'),
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.favorite_rounded, color: AppTheme.accentOrange),
                  title: Text(l10n.supportTitle),
                  subtitle: Text(l10n.youSupportSubtitle),
                  trailing: const Icon(Icons.chevron_right_rounded),
                ),
              ),
              const SizedBox(height: 96),
            ]),
          ),
        ),
      ],
    );
  }
}
