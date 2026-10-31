import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/app_providers.dart';
import 'achievement_unlock_service.dart';
import '../../../data/local/repositories/stats_repository.dart';
import 'achievement_celebration.dart';

/// Runs once when [stats] are available and shows unlock celebrations.
class AchievementUnlockListener extends ConsumerStatefulWidget {
  const AchievementUnlockListener({super.key, required this.stats, required this.child});

  final DashboardStats stats;
  final Widget child;

  @override
  ConsumerState<AchievementUnlockListener> createState() => _AchievementUnlockListenerState();
}

class _AchievementUnlockListenerState extends ConsumerState<AchievementUnlockListener> {
  bool _ran = false;

  @override
  void didUpdateWidget(covariant AchievementUnlockListener oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.stats.xp != widget.stats.xp ||
        oldWidget.stats.longestStreak != widget.stats.longestStreak) {
      _ran = false;
      _maybeCelebrate();
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _maybeCelebrate());
  }

  Future<void> _maybeCelebrate() async {
    if (_ran) return;
    _ran = true;
    final fresh = await AchievementUnlockService.syncNewUnlocks(widget.stats);
    if (!mounted || fresh.isEmpty) return;
    await showAchievementCelebrationQueue(context, fresh);
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// Refreshes unlock sync after quiz completion (call from results screen).
Future<void> celebrateAchievementsIfAny(WidgetRef ref, BuildContext context) async {
  final stats = await ref.read(dashboardStatsProvider.future);
  final fresh = await AchievementUnlockService.syncNewUnlocks(stats);
  if (!context.mounted || fresh.isEmpty) return;
  await showAchievementCelebrationQueue(context, fresh);
}
