import 'package:flutter/material.dart';

import 'rivox_future.dart';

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

/// A Material 3 navigation bar in a floating, rounded glass container: a soft
/// pill behind the selected destination, bold selected label, labels always
/// shown, 48dp or larger targets, and the system navigation inset respected.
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

  static const double _radius = 28;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = theme.colorScheme;
    final shape = const BorderRadius.all(Radius.circular(_radius));

    final navTheme = NavigationBarThemeData(
      backgroundColor: const Color(0x00000000),
      elevation: 0,
      height: 68,
      indicatorColor: s.primary.withValues(
        alpha: s.brightness == Brightness.dark ? 0.28 : 0.14,
      ),
      indicatorShape: const StadiumBorder(),
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return theme.textTheme.labelMedium?.copyWith(
          color: selected ? s.primary : s.onSurfaceVariant,
          fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
        );
      }),
      iconTheme: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return IconThemeData(color: selected ? s.primary : s.onSurfaceVariant);
      }),
    );

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: RivoxFuture.glass(s),
            borderRadius: shape,
            border: Border.all(color: RivoxFuture.glassEdge(s)),
            boxShadow: RivoxFuture.shadow(s, strength: 0.8),
          ),
          child: ClipRRect(
            borderRadius: shape,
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
        ),
      ),
    );
  }
}
