import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../data/local/repositories/stats_repository.dart';

/// Mini bar chart: this week vs the previous four (self league).
class WeeklyXpChart extends StatelessWidget {
  const WeeklyXpChart({super.key, required this.stats});

  final DashboardStats stats;

  @override
  Widget build(BuildContext context) {
    if (stats.weekPlace <= 0 && stats.thisWeekXp <= 0) {
      return const SizedBox.shrink();
    }

    final previous = stats.previousWeekXp;
    if (previous.length != 4) return const SizedBox.shrink();

    final values = [...previous.reversed, stats.thisWeekXp];
    final max = values.fold<int>(1, (m, v) => v > m ? v : m);
    final best = values.reduce((a, b) => a > b ? a : b);

    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final leading = stats.weekPlace == 1;

    return Semantics(
      label: 'Weekly XP comparison, ${stats.thisWeekXp} this week',
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: scheme.surface,
          borderRadius: BorderRadius.circular(AppTheme.dashboardCardRadius),
          border: Border.all(
            color: scheme.outlineVariant.withValues(alpha: 0.6),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Your last few weeks',
              style: textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              leading
                  ? 'This week is your strongest lately ($best XP).'
                  : 'Top week so far: $best XP — you are at ${stats.thisWeekXp}.',
              style: textTheme.labelMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 72,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (var i = 0; i < values.length; i++)
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(left: i == 0 ? 0 : 4),
                        child: _Bar(
                          value: values[i],
                          max: max,
                          highlight: i == values.length - 1,
                          label: i == values.length - 1
                              ? 'Now'
                              : '-${values.length - 1 - i}w',
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({
    required this.value,
    required this.max,
    required this.highlight,
    required this.label,
  });

  final int value;
  final int max;
  final bool highlight;
  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final h = max == 0 ? 0.0 : (value / max).clamp(0.08, 1.0);
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Text('$value', style: Theme.of(context).textTheme.labelSmall),
        const SizedBox(height: 2),
        Expanded(
          child: Align(
            alignment: Alignment.bottomCenter,
            child: FractionallySizedBox(
              heightFactor: h,
              widthFactor: 1,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: highlight
                      ? Theme.of(context).colorScheme.primary
                      : scheme.primaryContainer,
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(label, style: Theme.of(context).textTheme.labelSmall),
      ],
    );
  }
}
