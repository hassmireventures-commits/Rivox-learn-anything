import 'package:flutter/material.dart';

import '../../design_system/design_system.dart';

/// Material 3 tonal card shell with fixed aspect-ratio chart area.
class DashboardChartCard extends StatelessWidget {
  const DashboardChartCard({
    super.key,
    required this.title,
    required this.child,
    this.aspectRatio = 1.7,
  });

  final String title;
  final Widget child;
  final double aspectRatio;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GlassSurfaceCard(
      radius: RivoxRadius.md,
      padding: const EdgeInsets.all(RivoxSpace.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: RivoxSpace.sm),
          AspectRatio(aspectRatio: aspectRatio, child: child),
        ],
      ),
    );
  }
}
