import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/locale/app_localizations_ext.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/router/ask_navigation.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_card.dart';
import '../../library/presentation/scan_to_quiz_contract.dart';
import 'home_goal_practice.dart';

/// Steers quiz/path creation through Ask; Quick Quiz + goal practice on Today.
class HomeAskShortcuts extends ConsumerWidget {
  const HomeAskShortcuts({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final goalMode =
        ref.watch(learnerProfileProvider).asData?.value.goalMode ?? 'learning';
    final practiceKind = homeGoalPracticeKindFor(goalMode);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppCard(
          onTap: () => context.push('/quiz/create'),
          child: ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(Icons.bolt_rounded, color: theme.colorScheme.primary),
            title: Text(l10n.quizKindQuick),
            subtitle: Text(l10n.dashboardNewQuiz),
            trailing: const Icon(Icons.chevron_right_rounded),
          ),
        ),
        if (practiceKind != HomeGoalPracticeKind.none) ...[
          const SizedBox(height: AppTheme.cardGap),
          AppCard(
            onTap: () => context.push(homeGoalPracticeRoute(practiceKind)),
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(
                practiceKind == HomeGoalPracticeKind.voiceInterview
                    ? Icons.mic_rounded
                    : Icons.timer_outlined,
                color: practiceKind == HomeGoalPracticeKind.voiceInterview
                    ? AppTheme.accentGreen
                    : const Color(0xFFE8710A),
              ),
              title: Text(
                practiceKind == HomeGoalPracticeKind.voiceInterview
                    ? l10n.interviewVoiceStart
                    : l10n.examStartMock,
              ),
              subtitle: Text(
                practiceKind == HomeGoalPracticeKind.voiceInterview
                    ? l10n.careerDrillTitle
                    : l10n.goalModeExamPrep,
              ),
              trailing: const Icon(Icons.chevron_right_rounded),
            ),
          ),
        ],
        const SizedBox(height: AppTheme.cardGap),
        Text(
          l10n.dashboardAskShortcutsTitle,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ActionChip(
              label: Text(l10n.dashboardAskShortcutToday),
              onPressed: () => openAsk(context, prompt: AskStarters.today),
            ),
            ActionChip(
              label: Text(l10n.dashboardAskShortcutQuiz),
              onPressed: () => openAsk(context, prompt: AskStarters.quiz),
            ),
            ActionChip(
              label: Text(l10n.dashboardAskShortcutPath),
              onPressed: () => openAsk(context, prompt: AskStarters.path),
            ),
            ActionChip(
              avatar: const Icon(Icons.document_scanner_rounded, size: 18),
              label: const Text('Scan to quiz'),
              onPressed: () async {
                final raw =
                    await context.push<String>('/library/scan?instantQuiz=1');
                if (raw == null || raw.trim().isEmpty || !context.mounted) {
                  return;
                }
                final decoded =
                    ScanToQuizContract.decodeQuizResult(raw) ?? raw.trim();
                if (decoded.isEmpty || !context.mounted) return;
                context.push(
                  '/quiz/create',
                  extra: ScanToQuizContract.buildCreateQuizArgs(decoded),
                );
              },
            ),
          ],
        ),
        const SizedBox(height: AppTheme.cardGap),
        AppCard(
          onTap: () => openAsk(context),
          child: ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.chat_bubble_outline_rounded),
            title: Text(l10n.navAsk),
            subtitle: Text(l10n.dashboardAskShortcutsSubtitle),
            trailing: const Icon(Icons.chevron_right_rounded),
          ),
        ),
      ],
    );
  }
}
