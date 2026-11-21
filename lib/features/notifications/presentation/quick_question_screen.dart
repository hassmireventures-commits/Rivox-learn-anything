import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers/unread_notifications_provider.dart';
import '../../../core/services/notification_history_store.dart';
import '../../../core/services/notification_quick_question.dart';
import '../../../core/services/notification_service.dart';
import '../../../core/theme/rivox_tokens.dart';
import '../../../shared/design_system/future/rivox_future.dart';
import '../../../shared/widgets/dashboard/geometric_wavy_header.dart';
import '../../../shared/widgets/quick_question_dialog.dart';

/// The notification quiz as a full page, opened by tapping the notification
/// itself (as opposed to its A, B, C buttons). Before this, tapping the body
/// opened Ask Rivox, so a notification sitting below others (where only the
/// body is easy to hit) seemed to "disappear" into the chat instead of letting
/// the learner answer. Answering here logs the answer, removes the
/// notification and marks its copy in the bell list as read.
class QuickQuestionScreen extends ConsumerWidget {
  const QuickQuestionScreen({super.key, required this.payload});

  /// The notification payload (`qa:` plus JSON).
  final String payload;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final question = QuickQuestion.fromPayload(payload);
    final theme = Theme.of(context);
    return Scaffold(
      body: Column(
        children: [
          GeometricWavyHeader(
            title: 'Quick question',
            leading: IconButton(
              tooltip: MaterialLocalizations.of(context).backButtonTooltip,
              icon: const Icon(Icons.arrow_back_rounded),
              onPressed: () => context.canPop() ? context.pop() : context.go('/dashboard'),
            ),
          ),
          Expanded(
            child: question == null
                ? const _Unavailable()
                : ListView(
                    padding: const EdgeInsets.all(RivoxSpace.lg),
                    children: [
                      GlassSurfaceCard(
                        featured: true,
                        radius: RivoxFuture.radiusFeature,
                        padding: const EdgeInsets.all(RivoxSpace.xl),
                        child: Text(
                          question.text,
                          style: theme.textTheme.titleLarge?.copyWith(
                            color: theme.colorScheme.onSurface,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(height: RivoxSpace.lg),
                      QuickQuestionOptions(
                        question: question,
                        onAnswered: () async {
                          await NotificationService.instance.dismissQuickQuestion(payload);
                          await NotificationHistoryStore.instance.markReadByPayload(payload);
                          ref.invalidate(unreadNotificationCountProvider);
                        },
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _Unavailable extends StatelessWidget {
  const _Unavailable();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(RivoxSpace.xl),
        child: Text(
          'This question is no longer available.',
          style: Theme.of(context).textTheme.titleMedium,
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
