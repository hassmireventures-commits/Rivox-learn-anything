import 'package:flutter/material.dart';

import 'geometric_wavy_header.dart';

/// Shared dashboard-style page shell with notch-safe header and sliver body.
class DashboardPageScaffold extends StatelessWidget {
  const DashboardPageScaffold({
    super.key,
    required this.title,
    this.subtitle,
    this.actions = const [],
    this.leading,
    this.onRefresh,
    required this.slivers,
    this.embedInShell = false,
  });

  final String title;
  final String? subtitle;
  final List<Widget> actions;
  final Widget? leading;
  final Future<void> Function()? onRefresh;
  final List<Widget> slivers;

  /// When true, omits the inner [Scaffold] so tab pages inside [AppShell] match Home layout.
  final bool embedInShell;

  @override
  Widget build(BuildContext context) {
    final scrollView = CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: slivers,
    );

    final scrollBody = onRefresh == null
        ? scrollView
        : RefreshIndicator(
            onRefresh: onRefresh!,
            color: Theme.of(context).colorScheme.primary,
            child: scrollView,
          );

    final body = Column(
      children: [
        GeometricWavyHeader(
          title: title,
          subtitle: subtitle,
          leading: leading,
          actions: actions,
        ),
        Expanded(child: scrollBody),
      ],
    );

    if (embedInShell) {
      return SizedBox.expand(child: body);
    }

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: body,
    );
  }
}

/// Animated section wrapper for subtle entrance on first paint.
class DashboardAnimatedSection extends StatefulWidget {
  const DashboardAnimatedSection({
    super.key,
    required this.child,
    this.delayMs = 0,
  });

  final Widget child;
  final int delayMs;

  @override
  State<DashboardAnimatedSection> createState() =>
      _DashboardAnimatedSectionState();
}

class _DashboardAnimatedSectionState extends State<DashboardAnimatedSection>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    );
    _opacity = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _slide = Tween<Offset>(
      begin: const Offset(0, 0.04),
      end: Offset.zero,
    ).animate(_opacity);
    Future<void>.delayed(Duration(milliseconds: widget.delayMs), () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _opacity,
      child: SlideTransition(position: _slide, child: widget.child),
    );
  }
}
