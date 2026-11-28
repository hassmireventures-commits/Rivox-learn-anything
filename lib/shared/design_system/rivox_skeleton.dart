import 'package:flutter/material.dart';

import '../../core/theme/rivox_tokens.dart';

/// A loading placeholder that has the shape of the content it stands in for.
///
/// Prefer it over a centred spinner for lists and cards: the layout does not
/// jump when data arrives. It pulses gently, and holds still when the user has
/// turned animations off.
class RivoxSkeleton extends StatefulWidget {
  const RivoxSkeleton({
    super.key,
    this.width,
    this.height = 16,
    this.radius = RivoxRadius.sm,
  });

  /// A circular placeholder (avatar, icon tile).
  const RivoxSkeleton.circle({super.key, required double size})
    : width = size,
      height = size,
      radius = RivoxRadius.full;

  final double? width;
  final double height;
  final double radius;

  @override
  State<RivoxSkeleton> createState() => _RivoxSkeletonState();
}

class _RivoxSkeletonState extends State<RivoxSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );
  late final Animation<double> _opacity = Tween<double>(
    begin: 0.45,
    end: 1,
  ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  bool? _animate;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final animate = !MediaQuery.disableAnimationsOf(context);
    if (animate == _animate) return;
    _animate = animate;
    if (animate) {
      _controller.repeat(reverse: true);
    } else {
      _controller
        ..stop()
        ..value = 1;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.surfaceContainerHighest;
    return ExcludeSemantics(
      child: FadeTransition(
        opacity: _opacity,
        child: Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(widget.radius),
          ),
        ),
      ),
    );
  }
}
