import 'package:flutter/material.dart';

import '../../core/constants/product_experience_flags.dart';
import '../../core/locale/app_localizations_ext.dart';
import '../../core/guidance/tour_steps.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/rivox_icons.dart';

class MainBottomNav extends StatelessWidget {
  const MainBottomNav({
    super.key,
    required this.currentBranchIndex,
    required this.onBranchSelected,
  });

  final int currentBranchIndex;
  final ValueChanged<int> onBranchSelected;

  static const int homeBranch = 0;
  static const int askBranch = 1;
  static const int learnBranch = 2;
  static const int youBranch = 3;

  /// Legacy indices (three-tab shell).
  static const int historyBranch = youBranch;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final navSurface = theme.navigationBarTheme.backgroundColor ?? theme.colorScheme.surface;

    if (!ProductExperienceFlags.agenticFourTabShell) {
      return _legacyNav(context, l10n, navSurface);
    }

    final useRivox = ProductExperienceFlags.useRivoxIconSet;
    final iconSize = useRivox ? RivoxIcons.navSize : null;
    final destinations = <({GlobalKey key, IconData icon, IconData selectedIcon, String label})>[
      (
        key: tourHomeTabKey,
        icon: useRivox ? RivoxIcons.today : Icons.wb_sunny_outlined,
        selectedIcon: useRivox ? RivoxIcons.todaySelected : Icons.wb_sunny_rounded,
        label: l10n.navHome,
      ),
      (
        key: tourAskTabKey,
        icon: useRivox ? RivoxIcons.ask : Icons.forum_outlined,
        selectedIcon: useRivox ? RivoxIcons.askSelected : Icons.forum_rounded,
        label: l10n.navAsk,
      ),
      (
        key: tourLearnTabKey,
        icon: useRivox ? RivoxIcons.path : Icons.auto_stories_outlined,
        selectedIcon: useRivox ? RivoxIcons.pathSelected : Icons.auto_stories_rounded,
        label: l10n.navLearn,
      ),
      (
        key: tourYouTabKey,
        icon: useRivox ? RivoxIcons.you : Icons.person_outline_rounded,
        selectedIcon: useRivox ? RivoxIcons.youSelected : Icons.person_rounded,
        label: l10n.navYou,
      ),
    ];

    final navHeight = theme.navigationBarTheme.height ?? 72;

    return Container(
      decoration: BoxDecoration(
        color: navSurface,
        boxShadow: AppTheme.bottomNavShadow,
      ),
      child: SizedBox(
        height: navHeight,
        child: NavigationBar(
          selectedIndex: currentBranchIndex.clamp(0, destinations.length - 1),
          onDestinationSelected: onBranchSelected,
          backgroundColor: navSurface,
          indicatorColor: AppTheme.accentBlue.withValues(alpha: 0.12),
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
          destinations: [
            for (final d in destinations)
              NavigationDestination(
                icon: Icon(d.icon, key: d.key, size: iconSize),
                selectedIcon: Icon(d.selectedIcon, color: AppTheme.accentBlue, size: iconSize),
                label: d.label,
              ),
          ],
        ),
      ),
    );
  }

  Widget _legacyNav(BuildContext context, dynamic l10n, Color? navSurface) {
    final theme = Theme.of(context);
    final destinations = <({GlobalKey key, IconData icon, IconData selectedIcon, String label})>[
      (
        key: tourHomeTabKey,
        icon: Icons.home_rounded,
        selectedIcon: Icons.home_rounded,
        label: l10n.navHome,
      ),
      (
        key: tourLearnTabKey,
        icon: Icons.auto_stories_rounded,
        selectedIcon: Icons.auto_stories_rounded,
        label: l10n.navLearn,
      ),
      (
        key: tourHistoryTabKey,
        icon: Icons.history_rounded,
        selectedIcon: Icons.history_rounded,
        label: l10n.navHistory,
      ),
    ];
    final navHeight = theme.navigationBarTheme.height ?? 72;
    return Container(
      decoration: BoxDecoration(
        color: navSurface,
        boxShadow: AppTheme.bottomNavShadow,
      ),
      child: SizedBox(
        height: navHeight,
        child: NavigationBar(
          selectedIndex: currentBranchIndex.clamp(0, destinations.length - 1),
          onDestinationSelected: onBranchSelected,
          backgroundColor: navSurface,
          indicatorColor: AppTheme.purpleStart.withValues(alpha: 0.15),
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
          destinations: [
            for (final d in destinations)
              NavigationDestination(
                icon: Icon(d.icon, key: d.key),
                selectedIcon: Icon(d.selectedIcon, color: AppTheme.purpleStart),
                label: d.label,
              ),
          ],
        ),
      ),
    );
  }
}
