import 'package:flutter/material.dart';

import '../../../core/services/progression.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/local/models/quiz_session.dart';
import '../../../data/local/repositories/stats_repository.dart';

/// Points from this quiz, in plain language (not a loot-box tone).
class XpEarnedChip extends StatelessWidget {
  const XpEarnedChip({super.key, required this.session, this.stats});

  final QuizSession session;
  final DashboardStats? stats;

  int get _earned => Progression.xp(
        quizzesCompleted: 1,
        correctAnswers: session.correctCount ?? 0,
        quickAnswers: 0,
        quickCorrect: 0,
      );

  @override
  Widget build(BuildContext context) {
    final earned = _earned;
    if (earned <= 0) return const SizedBox.shrink();

    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppTheme.accentOrange.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.accentOrange.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.bolt_rounded, color: AppTheme.accentOrange, size: 20),
          const SizedBox(width: 6),
          Text(
            _label(earned),
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: scheme.onSurface,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ),
    );
  }

  String _label(int earned) {
    final level = stats?.level ?? Progression.level(earned);
    return '+$earned points · Lv ${level.level}';
  }
}
