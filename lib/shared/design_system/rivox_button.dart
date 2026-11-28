import 'package:flutter/material.dart';

import '../../core/theme/rivox_tokens.dart';

/// Visual weight of a [RivoxButton]. Pick the variant, never restyle colours.
enum RivoxButtonVariant {
  /// The main action on a screen. At most one per view.
  filled,

  /// A secondary action next to a [filled] one.
  tonal,

  /// A low-emphasis action with a border.
  outlined,

  /// The lowest emphasis: dialogs, inline actions.
  text,

  /// Irreversible or destructive actions (delete, reset).
  destructive,
}

/// Visual height of a [RivoxButton]. Every size keeps a 48dp tap target.
enum RivoxButtonSize { sm, md, lg }

/// The one button for the app: five variants and three sizes, built on the
/// Material 3 buttons so it inherits state layers, focus and ripple.
///
/// Loading is composed, not a separate mode: pass `loading: true` and the
/// button disables itself and shows a spinner in place of the icon. The label
/// stays on one line and ellipsizes.
class RivoxButton extends StatelessWidget {
  const RivoxButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = RivoxButtonVariant.filled,
    this.size = RivoxButtonSize.md,
    this.icon,
    this.loading = false,
    this.expand = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final RivoxButtonVariant variant;
  final RivoxButtonSize size;
  final IconData? icon;
  final bool loading;

  /// Fill the available width.
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final height = switch (size) {
      RivoxButtonSize.sm => RivoxSize.controlSm,
      RivoxButtonSize.md => RivoxSize.controlMd,
      RivoxButtonSize.lg => RivoxSize.controlLg,
    };
    final horizontal = switch (size) {
      RivoxButtonSize.sm => RivoxSpace.md,
      RivoxButtonSize.md => RivoxSpace.lg,
      RivoxButtonSize.lg => RivoxSpace.xl,
    };
    final labelStyle = switch (size) {
      RivoxButtonSize.sm => textTheme.labelMedium,
      RivoxButtonSize.md => textTheme.labelLarge,
      RivoxButtonSize.lg => textTheme.titleMedium,
    };

    final style = ButtonStyle(
      minimumSize: WidgetStatePropertyAll(Size(0, height)),
      padding: WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: horizontal),
      ),
      tapTargetSize: MaterialTapTargetSize.padded,
      textStyle: WidgetStatePropertyAll(labelStyle),
    );

    final enabled = onPressed != null && !loading;
    final VoidCallback? handler = enabled ? onPressed : null;

    final child = _Content(
      label: label,
      icon: icon,
      loading: loading,
      iconSize: size == RivoxButtonSize.sm
          ? RivoxSize.iconSm - 2
          : RivoxSize.iconSm,
    );

    final Widget button = switch (variant) {
      RivoxButtonVariant.filled => FilledButton(
        style: style,
        onPressed: handler,
        child: child,
      ),
      RivoxButtonVariant.tonal => FilledButton.tonal(
        style: style,
        onPressed: handler,
        child: child,
      ),
      RivoxButtonVariant.outlined => OutlinedButton(
        style: style,
        onPressed: handler,
        child: child,
      ),
      RivoxButtonVariant.text => TextButton(
        style: style,
        onPressed: handler,
        child: child,
      ),
      RivoxButtonVariant.destructive => FilledButton(
        style: style.copyWith(
          backgroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.disabled)
                ? scheme.onSurface.withValues(alpha: 0.12)
                : scheme.error,
          ),
          foregroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.disabled)
                ? scheme.onSurface.withValues(alpha: 0.38)
                : scheme.onError,
          ),
        ),
        onPressed: handler,
        child: child,
      ),
    };

    return Semantics(
      container: true,
      child: expand ? SizedBox(width: double.infinity, child: button) : button,
    );
  }
}

class _Content extends StatelessWidget {
  const _Content({
    required this.label,
    required this.icon,
    required this.loading,
    required this.iconSize,
  });

  final String label;
  final IconData? icon;
  final bool loading;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final Widget? leading;
    if (loading) {
      // The spinner takes the button's foreground colour, so it is visible on
      // every variant (a default spinner is primary-coloured and would vanish
      // on a filled button).
      final color =
          IconTheme.of(context).color ??
          DefaultTextStyle.of(context).style.color;
      leading = SizedBox(
        width: iconSize,
        height: iconSize,
        child: CircularProgressIndicator(strokeWidth: 2, color: color),
      );
    } else if (icon != null) {
      leading = Icon(icon, size: iconSize);
    } else {
      leading = null;
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (leading != null) ...[leading, const SizedBox(width: RivoxSpace.sm)],
        Flexible(
          child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
        ),
      ],
    );
  }
}

/// Visual style of a [RivoxIconButton].
enum RivoxIconButtonVariant { standard, filled, tonal, outlined }

/// An icon-only button. [tooltip] is required: it is the button's accessible
/// name and the long-press hint, so an unlabeled icon button cannot be written.
class RivoxIconButton extends StatelessWidget {
  const RivoxIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.variant = RivoxIconButtonVariant.standard,
    this.selected = false,
    this.selectedIcon,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final RivoxIconButtonVariant variant;
  final bool selected;
  final IconData? selectedIcon;

  @override
  Widget build(BuildContext context) {
    final iconWidget = Icon(icon);
    final selectedWidget = selectedIcon == null ? null : Icon(selectedIcon);
    return switch (variant) {
      RivoxIconButtonVariant.standard => IconButton(
        tooltip: tooltip,
        onPressed: onPressed,
        isSelected: selected,
        icon: iconWidget,
        selectedIcon: selectedWidget,
      ),
      RivoxIconButtonVariant.filled => IconButton.filled(
        tooltip: tooltip,
        onPressed: onPressed,
        isSelected: selected,
        icon: iconWidget,
        selectedIcon: selectedWidget,
      ),
      RivoxIconButtonVariant.tonal => IconButton.filledTonal(
        tooltip: tooltip,
        onPressed: onPressed,
        isSelected: selected,
        icon: iconWidget,
        selectedIcon: selectedWidget,
      ),
      RivoxIconButtonVariant.outlined => IconButton.outlined(
        tooltip: tooltip,
        onPressed: onPressed,
        isSelected: selected,
        icon: iconWidget,
        selectedIcon: selectedWidget,
      ),
    };
  }
}
