import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/rivox_tokens.dart';
import 'rivox_future.dart';

/// Clean, flat Material 3 editorial header rendered on [ColorScheme.surface].
///
/// Two sizes. The compact form (default) is a title bar for the tab and detail
/// screens with a subtle bottom hairline divider. The hero form is the Home
/// header: brand mark, status pill and bell, the goal line, and the greeting.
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

  static const String _logoAsset = 'assets/branding/rivox_logo.png';

  @override
  Widget build(BuildContext context) {
    // At large text sizes the tall hero would take most of the screen, so it
    // falls back to the compact bar (the greeting and goal still show).
    final bigText = MediaQuery.textScalerOf(context).scale(16) / 16 > 1.35;
    final hero = this.hero && !bigText;
    final theme = Theme.of(context);
    final s = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final topInset = MediaQuery.paddingOf(context).top;

    final barTheme = theme.copyWith(
      iconTheme: IconThemeData(color: s.onSurface),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(foregroundColor: s.onSurface),
      ),
    );

    final titleStyle = hero
        ? theme.textTheme.headlineMedium?.copyWith(
            color: s.onSurface,
            fontWeight: FontWeight.w700,
            height: 1.15,
          )
        : theme.textTheme.titleLarge?.copyWith(
            color: s.onSurface,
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
            style: theme.textTheme.titleSmall?.copyWith(
              color: s.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: RivoxSpace.xs),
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
              color: s.onSurfaceVariant,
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
          // Brand on the left, status and bell on the right; at large text
          // sizes the actions wrap under the brand instead of overflowing.
          SizedBox(
            width: double.infinity,
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              runSpacing: RivoxSpace.xs,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ClipRRect(
                      borderRadius: RivoxRadius.smAll,
                      child: Image.asset(
                        _logoAsset,
                        width: 36,
                        height: 36,
                        fit: BoxFit.cover,
                        excludeFromSemantics: true,
                        errorBuilder: (_, _, _) =>
                            RivoxMark(size: 28, color: s.primary),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      'RIVOX',
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: s.onSurface,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.1,
                      ),
                    ),
                  ],
                ),
                Row(mainAxisSize: MainAxisSize.min, children: actions),
              ],
            ),
          ),
          const SizedBox(height: RivoxSpace.lg),
          texts,
        ],
      );
    } else {
      content = ConstrainedBox(
        constraints: const BoxConstraints(minHeight: RivoxSize.minTapTarget),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            if (leading != null) ...[
              leading!,
              const SizedBox(width: RivoxSpace.xs),
            ],
            Expanded(child: texts),
            ...actions,
          ],
        ),
      );
    }

    final overlayStyle = (isDark
            ? SystemUiOverlayStyle.light
            : SystemUiOverlayStyle.dark)
        .copyWith(statusBarColor: const Color(0x00000000));

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: overlayStyle,
      child: Theme(
        data: barTheme,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: s.surface,
            border: hero
                ? null
                : Border(
                    bottom: BorderSide(
                      color: s.outlineVariant.withValues(alpha: 0.5),
                      width: 1,
                    ),
                  ),
          ),
          child: Padding(
            padding: EdgeInsetsDirectional.fromSTEB(
              leading != null && !hero ? RivoxSpace.xs : 20,
              topInset + (hero ? RivoxSpace.md : RivoxSpace.sm),
              actions.isEmpty || hero ? 20 : RivoxSpace.sm,
              hero ? RivoxSpace.lg : RivoxSpace.md,
            ),
            child: content,
          ),
        ),
      ),
    );
  }
}

/// A tonal circular button for the header (for example the notification bell).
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
    final theme = Theme.of(context);
    final s = theme.colorScheme;
    return Semantics(
      button: true,
      label: badgeCount > 0 ? '$label, $badgeCount new' : label,
      excludeSemantics: true,
      onTap: onPressed,
      child: SizedBox(
        width: RivoxSize.minTapTarget,
        height: RivoxSize.minTapTarget,
        child: Center(
          child: Material(
            color: s.surfaceContainerHigh,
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
                    Icon(icon, color: s.onSurfaceVariant, size: 22),
                    if (badgeCount > 0)
                      PositionedDirectional(
                        top: 4,
                        end: 2,
                        child: Container(
                          constraints: const BoxConstraints(
                            minWidth: 18,
                            minHeight: 18,
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: RivoxSpace.xs,
                          ),
                          decoration: BoxDecoration(
                            color: s.error,
                            borderRadius: RivoxRadius.fullAll,
                            border: Border.all(color: s.surface, width: 1.5),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            badgeCount > 9 ? '9+' : '$badgeCount',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: s.onError,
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
