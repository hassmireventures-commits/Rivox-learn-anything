import 'package:flutter/material.dart';

import '../../core/constants/product_experience_flags.dart';
import '../../core/locale/app_localizations_ext.dart';
import '../../core/guidance/tour_steps.dart';
import '../../core/theme/rivox_icons.dart';
import '../design_system/future/rivox_bottom_navigation.dart';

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

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    final useRivox = ProductExperienceFlags.useRivoxIconSet;
    final iconSize = useRivox ? RivoxIcons.navSize : null;
    final items = <RivoxNavItem>[
      RivoxNavItem(
        iconKey: tourHomeTabKey,
        icon: useRivox ? RivoxIcons.today : Icons.wb_sunny_outlined,
        selectedIcon: useRivox
            ? RivoxIcons.todaySelected
            : Icons.wb_sunny_rounded,
        label: l10n.navHome,
      ),
      RivoxNavItem(
        iconKey: tourAskTabKey,
        icon: useRivox ? RivoxIcons.ask : Icons.forum_outlined,
        selectedIcon: useRivox ? RivoxIcons.askSelected : Icons.forum_rounded,
        label: l10n.navAsk,
      ),
      RivoxNavItem(
        iconKey: tourLearnTabKey,
        icon: useRivox ? RivoxIcons.path : Icons.auto_stories_outlined,
        selectedIcon: useRivox
            ? RivoxIcons.pathSelected
            : Icons.auto_stories_rounded,
        label: l10n.navLearn,
      ),
      RivoxNavItem(
        iconKey: tourYouTabKey,
        icon: useRivox ? RivoxIcons.you : Icons.person_outline_rounded,
        selectedIcon: useRivox ? RivoxIcons.youSelected : Icons.person_rounded,
        label: l10n.navYou,
      ),
    ];

    return RivoxBottomNavigation(
      items: items,
      selectedIndex: currentBranchIndex,
      onSelected: onBranchSelected,
      iconSize: iconSize,
    );
  }
}
