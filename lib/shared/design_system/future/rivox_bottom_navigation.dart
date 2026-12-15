import 'package:flutter/material.dart';

/// One destination of [RivoxBottomNavigation].
class RivoxNavItem {
  const RivoxNavItem({
    required this.icon,
    required this.selectedIcon,
    required this.label,
    this.iconKey,
  });

  final IconData icon;
  final IconData selectedIcon;
  final String label;

  /// Key placed on the icon, used by the guided tour to point at the tab.
  final GlobalKey? iconKey;
}

/// A grounded, edge-to-edge Material 3 [NavigationBar] on
/// [ColorScheme.surfaceContainer] with a subtle top hairline divider,
/// [ColorScheme.secondaryContainer] active indicator, and zero drop shadow.
class RivoxBottomNavigation extends StatelessWidget {
  const RivoxBottomNavigation({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
    this.iconSize,
  });

  final List<RivoxNavItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final double? iconSize;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = theme.colorScheme;

    final navTheme = NavigationBarThemeData(
      backgroundColor: const Color(0x00000000),
      elevation: 0,
      height: 68,
      indicatorColor: s.secondaryContainer,
      indicatorShape: const StadiumBorder(),
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return theme.textTheme.labelMedium?.copyWith(
          color: selected ? s.onSurface : s.onSurfaceVariant,
          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
        );
      }),
      iconTheme: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return IconThemeData(
          color: selected ? s.onSecondaryContainer : s.onSurfaceVariant,
        );
      }),
    );

    return DecoratedBox(
      decoration: BoxDecoration(
        color: s.surfaceContainer,
        border: Border(
          top: BorderSide(
            color: s.outlineVariant.withValues(alpha: 0.6),
            width: 1,
          ),
        ),
      ),
      child: SafeArea(
        top: false,
        // The SafeArea above already handled the system inset.
        child: MediaQuery.removePadding(
          context: context,
          removeBottom: true,
          child: NavigationBarTheme(
            data: navTheme,
            child: NavigationBar(
              selectedIndex: selectedIndex.clamp(0, items.length - 1),
              onDestinationSelected: onSelected,
              labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
              destinations: [
                for (final d in items)
                  NavigationDestination(
                    icon: Icon(d.icon, key: d.iconKey, size: iconSize),
                    selectedIcon: Icon(d.selectedIcon, size: iconSize),
                    label: d.label,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
