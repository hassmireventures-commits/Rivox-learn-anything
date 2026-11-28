import 'package:flutter/material.dart';

import '../../design_system/future/rivox_gradient_header.dart';

/// Top bar shared by the tab screens (Today, Ask, Path, You) and the screens
/// that follow the same layout: the Rivox brand gradient with large rounded
/// bottom corners. It sizes to its content, so it stays compact and grows with
/// large text instead of clipping.
///
/// The class name is historical; keeping it avoids touching every call site.
/// The drawing lives in [RivoxGradientHeader].
class GeometricWavyHeader extends StatelessWidget {
  const GeometricWavyHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.actions = const [],
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return RivoxGradientHeader(
      title: title,
      subtitle: subtitle,
      leading: leading,
      actions: actions,
    );
  }
}
