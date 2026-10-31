import 'package:flutter/material.dart';

import '../../core/constants/quiz_kind.dart';
import 'banner_ad_widget.dart';

/// Whether a bottom anchored banner is shown during / after this quiz kind.
bool quizKindShowsBottomBanner(String? quizKind) {
  if (quizKind == QuizKind.mock || quizKind == QuizKind.interview) return false;
  if (quizKind == QuizKind.multiplayer) return false;
  return true;
}

/// Fixed bottom [BannerAdWidget] for quiz play and results — keeps Prev/Next above the ad.
class QuizBottomBannerAd extends StatelessWidget {
  const QuizBottomBannerAd({
    super.key,
    this.enabled = true,
    this.forceFreshLoad = false,
  });

  final bool enabled;
  final bool forceFreshLoad;

  @override
  Widget build(BuildContext context) {
    if (!enabled) return const SizedBox.shrink();
    return SafeArea(
      top: false,
      child: BannerAdWidget(forceFreshLoad: forceFreshLoad),
    );
  }
}
