import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'rivox_future.dart';

/// The top of a screen: the brand gradient with soft abstract shapes and large
/// rounded bottom corners, white text on top.
///
/// Two sizes. The compact form (default) is a title bar for the tab screens.
/// The hero form is the Home header: brand mark, status pill and bell, the goal
/// line, the greeting, and a large faint illustration from the learner's goal.
class RivoxGradientHeader extends StatelessWidget {
  const RivoxGradientHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.actions = const [],
    this.hero = false,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final List<Widget> actions;
  final bool hero;

  static const double _bottomRadius = 32;
  static const String _logoAsset = 'assets/branding/rivox_logo.png';

  @override
  Widget build(BuildContext context) {
    // At large text sizes the tall hero would take most of the screen, so it
    // falls back to the compact bar (the greeting and goal still show).
    final bigText = MediaQuery.textScalerOf(context).scale(16) / 16 > 1.35;
    final hero = this.hero && !bigText;
    final theme = Theme.of(context);
    final s = theme.colorScheme;
    final onBar = RivoxFuture.onBar;
    final topInset = MediaQuery.paddingOf(context).top;

    // Icon buttons and icons on the bar read the on-bar colour.
    final barTheme = theme.copyWith(
      iconTheme: IconThemeData(color: onBar),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(foregroundColor: onBar),
      ),
    );

    final titleStyle = hero
        ? theme.textTheme.headlineMedium?.copyWith(
            color: onBar,
            fontWeight: FontWeight.w800,
            height: 1.15,
          )
        : theme.textTheme.titleLarge?.copyWith(
            color: onBar,
            fontWeight: FontWeight.w700,
          );

    final texts = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (hero && subtitle != null) ...[
          Text(
            subtitle!,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleMedium?.copyWith(
              color: onBar.withValues(alpha: 0.92),
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
        ],
        Semantics(
          header: true,
          child: Text(
            title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: titleStyle,
          ),
        ),
        if (!hero && subtitle != null) ...[
          const SizedBox(height: 2),
          Text(
            subtitle!,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: onBar.withValues(alpha: 0.9),
            ),
          ),
        ],
      ],
    );

    final Widget content;
    if (hero) {
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Brand on the left, status and bell on the right; at large text sizes
          // the actions wrap under the brand instead of overflowing.
          SizedBox(
            width: double.infinity,
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              runSpacing: 4,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // The app's own logo (the same R as the launcher icon).
                    ClipRRect(
                      borderRadius: const BorderRadius.all(
                        Radius.circular(RivoxFuture.radiusTile * 0.7),
                      ),
                      child: Image.asset(
                        _logoAsset,
                        width: 40,
                        height: 40,
                        fit: BoxFit.cover,
                        excludeFromSemantics: true,
                        errorBuilder: (_, _, _) =>
                            const RivoxMark(size: 28),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      'RIVOX',
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: onBar,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ],
                ),
                Row(mainAxisSize: MainAxisSize.min, children: actions),
              ],
            ),
          ),
          const SizedBox(height: 16),
          // Keep the greeting clear of the illustration on the right.
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 48),
            child: texts,
          ),
        ],
      );
    } else {
      content = ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            if (leading != null) ...[leading!, const SizedBox(width: 4)],
            Expanded(child: texts),
            ...actions,
          ],
        ),
      );
    }

    final stops = RivoxFuture.headerStops(s);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: const Color(0x00000000),
      ),
      child: Padding(
        padding: EdgeInsets.only(bottom: hero ? 4 : 12),
        child: Theme(
          data: barTheme,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: RivoxFuture.header(s),
              borderRadius: const BorderRadius.vertical(
                bottom: Radius.circular(_bottomRadius),
              ),
              boxShadow: [
                BoxShadow(
                  color: stops[1].withValues(alpha: 0.30),
                  blurRadius: 24,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(
                bottom: Radius.circular(_bottomRadius),
              ),
              child: Stack(
                children: [
                  // Soft abstract shapes.
                  PositionedDirectional(
                    end: -50,
                    top: -40,
                    child: _Orb(
                      size: hero ? 220 : 150,
                      color: onBar.withValues(alpha: 0.06),
                    ),
                  ),
                  PositionedDirectional(
                    start: -60,
                    bottom: -90,
                    child: _Orb(
                      size: hero ? 210 : 140,
                      color: onBar.withValues(alpha: 0.04),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsetsDirectional.fromSTEB(
                      leading != null && !hero ? 4 : 20,
                      topInset + (hero ? 12 : 8),
                      actions.isEmpty || hero ? 20 : 8,
                      hero ? 28 : 16,
                    ),
                    child: content,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Orb extends StatelessWidget {
  const _Orb({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(shape: BoxShape.circle, color: color),
      ),
    );
  }
}

/// A translucent circular button for the header (the notification bell).
class HeaderCircleButton extends StatelessWidget {
  const HeaderCircleButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.badgeCount = 0,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  /// Unread count shown as a small badge; hidden at 0.
  final int badgeCount;

  @override
  Widget build(BuildContext context) {
    final onBar = RivoxFuture.onBar;
    return Semantics(
      button: true,
      label: badgeCount > 0 ? '$label, $badgeCount new' : label,
      excludeSemantics: true,
      onTap: onPressed,
      child: SizedBox(
        width: 48,
        height: 48,
        child: Center(
          child: Material(
            color: onBar.withValues(alpha: 0.18),
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: onPressed,
              child: SizedBox(
                width: 44,
                height: 44,
                child: Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.center,
                  children: [
                    Icon(icon, color: onBar, size: 22),
                    if (badgeCount > 0)
                      PositionedDirectional(
                        top: 4,
                        end: 2,
                        child: Container(
                          constraints: const BoxConstraints(
                            minWidth: 18,
                            minHeight: 18,
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.error,
                            borderRadius: const BorderRadius.all(
                              Radius.circular(9),
                            ),
                            border: Border.all(color: onBar, width: 1.5),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            badgeCount > 9 ? '9+' : '$badgeCount',
                            style: Theme.of(context).textTheme.labelSmall
                                ?.copyWith(
                                  color: Theme.of(context).colorScheme.onError,
                                  fontWeight: FontWeight.w800,
                                  height: 1.1,
                                ),
                          ),
                        ),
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
