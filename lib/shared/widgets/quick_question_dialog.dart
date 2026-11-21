import 'package:flutter/material.dart';

import '../../core/services/notification_quick_question.dart';
import '../../core/theme/rivox_tokens.dart';

/// Answers a notification quiz inside the app, for the one saved in the bell
/// list. Same grading and answer log as answering from the notification
/// itself, so it counts toward the streak the same way. Returns true once the
/// learner has answered.
Future<bool> showQuickQuestionDialog(BuildContext context, QuickQuestion question) async {
  final answered = await showDialog<bool>(
    context: context,
    builder: (context) => _QuickQuestionDialog(question: question),
  );
  return answered ?? false;
}

class _QuickQuestionDialog extends StatefulWidget {
  const _QuickQuestionDialog({required this.question});

  final QuickQuestion question;

  @override
  State<_QuickQuestionDialog> createState() => _QuickQuestionDialogState();
}

class _QuickQuestionDialogState extends State<_QuickQuestionDialog> {
  bool _answered = false;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.question.text),
      content: SingleChildScrollView(
        child: QuickQuestionOptions(
          question: widget.question,
          onAnswered: () => setState(() => _answered = true),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(_answered),
          child: Text(_answered ? 'Done' : 'Close'),
        ),
      ],
    );
  }
}

/// The answer options of a quick question and, once one is picked, the result
/// and explanation. Logs the answer the same way the notification buttons do.
/// Shared by the dialog (bell list) and the full page (tapping the notification).
class QuickQuestionOptions extends StatefulWidget {
  const QuickQuestionOptions({super.key, required this.question, this.onAnswered});

  final QuickQuestion question;

  /// Called once, after the answer has been logged.
  final VoidCallback? onAnswered;

  @override
  State<QuickQuestionOptions> createState() => _QuickQuestionOptionsState();
}

class _QuickQuestionOptionsState extends State<QuickQuestionOptions> {
  int? _picked;

  Future<void> _answer(int option) async {
    if (_picked != null) return;
    setState(() => _picked = option);
    final q = widget.question;
    await QuickQuestionLog.append(
      question: q,
      option: option,
      correct: option == q.correctIndex,
    );
    widget.onAnswered?.call();
  }

  @override
  Widget build(BuildContext context) {
    final q = widget.question;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final result = _picked == null ? null : q.grade(_picked!);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < q.options.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: RivoxSpace.sm),
            child: _OptionButton(
              label: '${QuickQuestion.letters[i]}) ${q.options[i]}',
              state: _picked == null
                  ? _OptionState.idle
                  : i == q.correctIndex
                      ? _OptionState.correct
                      : i == _picked
                          ? _OptionState.wrong
                          : _OptionState.idle,
              onPressed: _picked == null ? () => _answer(i) : null,
            ),
          ),
        if (result != null) ...[
          const SizedBox(height: RivoxSpace.xs),
          Text(
            result.title,
            style: theme.textTheme.titleMedium?.copyWith(
              color: result.correct ? scheme.primary : scheme.error,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: RivoxSpace.xs),
          Text(result.body, style: theme.textTheme.bodyMedium),
        ],
      ],
    );
  }
}

enum _OptionState { idle, correct, wrong }

class _OptionButton extends StatelessWidget {
  const _OptionButton({required this.label, required this.state, required this.onPressed});

  final String label;
  final _OptionState state;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (bg, fg) = switch (state) {
      _OptionState.correct => (scheme.primaryContainer, scheme.onPrimaryContainer),
      _OptionState.wrong => (scheme.errorContainer, scheme.onErrorContainer),
      _OptionState.idle => (null, scheme.onSurface),
    };
    return OutlinedButton(
      style: OutlinedButton.styleFrom(
        backgroundColor: bg,
        foregroundColor: fg,
        alignment: AlignmentDirectional.centerStart,
        minimumSize: const Size.fromHeight(RivoxSize.minTapTarget),
        padding: const EdgeInsets.symmetric(horizontal: RivoxSpace.lg, vertical: RivoxSpace.md),
      ),
      onPressed: onPressed,
      child: Text(label, textAlign: TextAlign.start),
    );
  }
}
