import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/quiz_kind.dart';
import '../../core/providers/app_providers.dart';

/// Asks what is wrong, then the caller applies a fix from that note.
class ReportIssueButton extends StatelessWidget {
  const ReportIssueButton({
    super.key,
    required this.onSubmit,
    this.tooltip = 'Report a problem',
    this.label,
  });

  final Future<void> Function(String note) onSubmit;
  final String tooltip;

  /// When set, the control is a labeled button instead of an icon.
  final String? label;

  @override
  Widget build(BuildContext context) {
    final text = label;
    if (text != null) {
      return OutlinedButton.icon(
        onPressed: () => _open(context),
        icon: const Icon(Icons.report_outlined),
        label: Text(text),
      );
    }
    return IconButton(
      tooltip: tooltip,
      icon: const Icon(Icons.report_outlined),
      onPressed: () => _open(context),
    );
  }

  Future<void> _open(BuildContext context) async {
    final note = await showDialog<String>(
      context: context,
      builder: (context) => const _ReportDialog(),
    );
    if (note == null || note.trim().isEmpty) return;
    await onSubmit(note.trim());
  }
}

class _ReportDialog extends StatefulWidget {
  const _ReportDialog();

  @override
  State<_ReportDialog> createState() => _ReportDialogState();
}

class _ReportDialogState extends State<_ReportDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Tell Rivox what is wrong'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        minLines: 2,
        maxLines: 5,
        textInputAction: TextInputAction.done,
        decoration: const InputDecoration(
          hintText:
              'Wrong topic, bad video, missing passage, unclear question…',
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            final note = _controller.text.trim();
            if (note.isEmpty) return;
            Navigator.pop(context, note);
          },
          style: FilledButton.styleFrom(
            backgroundColor: Theme.of(context).colorScheme.primary,
          ),
          child: const Text('Fix this'),
        ),
      ],
    );
  }
}

/// Starts a replacement quiz that has to correct [note].
Future<String?> startCorrectedQuiz(
  WidgetRef ref, {
  required String topic,
  required String note,
  String quizKind = QuizKind.quick,
  String? pathId,
  int? moduleIndex,
  String? sourceText,
}) async {
  final cleanTopic = topic.trim();
  if (cleanTopic.isEmpty) return null;
  final source = sourceText == null || sourceText.trim().isEmpty
      ? ''
      : '\n\nSource the quiz must follow:\n${sourceText.trim()}';
  final job = ref.read(generationJobServiceProvider);
  await job.startQuiz(
    topic: cleanTopic,
    quizKind: quizKind,
    pathId: pathId,
    moduleIndex: moduleIndex,
    groundingText:
        'The learner reported a problem: $note$source\n'
        'Write a replacement on "$cleanTopic" that corrects that problem. '
        'Do not repeat the broken material.',
  );
  return ref.read(generationJobServiceProvider).successRoute;
}
