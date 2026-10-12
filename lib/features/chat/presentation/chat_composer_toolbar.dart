import 'package:flutter/material.dart';

/// The chat tool row. Camera and file stay visible. Scan and the gallery
/// stay behind the plus button. The left side scrolls if the phone is narrow
/// so a new control cannot push camera or file off the screen.
class ChatComposerToolbar extends StatelessWidget {
  const ChatComposerToolbar({
    super.key,
    required this.enabled,
    required this.sending,
    required this.onCamera,
    required this.onFile,
    required this.onAdd,
    required this.onQuizMe,
    required this.onSend,
    required this.onStop,
    this.onMic,
    this.recording = false,
    this.busyAttaching = false,
  });

  static const double toolSize = 40;

  final bool enabled;
  final bool sending;
  final VoidCallback onCamera;
  final VoidCallback onFile;
  final VoidCallback onAdd;
  final VoidCallback onQuizMe;
  final VoidCallback onSend;
  final VoidCallback onStop;
  final VoidCallback? onMic;
  final bool recording;
  final bool busyAttaching;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final quiet = IconButton.styleFrom(
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      fixedSize: const Size.square(toolSize),
      minimumSize: const Size.square(toolSize),
      padding: EdgeInsets.zero,
      foregroundColor: theme.colorScheme.onSurfaceVariant,
    );
    final canAttach = enabled && !busyAttaching;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                IconButton(
                  tooltip: 'Take a photo',
                  style: quiet,
                  onPressed: canAttach ? onCamera : null,
                  icon: busyAttaching
                      ? const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.photo_camera_outlined, size: 22),
                ),
                IconButton(
                  tooltip: 'Upload a file',
                  style: quiet,
                  onPressed: canAttach ? onFile : null,
                  icon: const Icon(Icons.attach_file_rounded, size: 22),
                ),
                IconButton(
                  tooltip: 'Scan pages or choose a photo',
                  style: quiet,
                  onPressed: canAttach ? onAdd : null,
                  icon: const Icon(Icons.add_circle_outline_rounded, size: 24),
                ),
                IconButton(
                  tooltip: recording ? 'Stop and transcribe' : 'Speak your question',
                  style: recording
                      ? IconButton.styleFrom(
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          fixedSize: const Size.square(toolSize),
                          minimumSize: const Size.square(toolSize),
                          padding: EdgeInsets.zero,
                          backgroundColor: theme.colorScheme.errorContainer,
                          foregroundColor: theme.colorScheme.onErrorContainer,
                        )
                      : quiet,
                  onPressed: (enabled || recording) && onMic != null ? onMic : null,
                  icon: Icon(recording ? Icons.stop_rounded : Icons.mic_none_rounded, size: 22),
                ),
                const SizedBox(width: 4),
                SizedBox(
                  height: toolSize,
                  child: TextButton.icon(
                    style: TextButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      foregroundColor: theme.colorScheme.onSurfaceVariant,
                      shape: const StadiumBorder(),
                    ),
                    onPressed: enabled ? onQuizMe : null,
                    icon: const Icon(Icons.quiz_outlined, size: 18),
                    label: const Text('Quiz me'),
                  ),
                ),
              ],
            ),
          ),
        ),
        IconButton.filled(
          tooltip: sending ? 'Stop' : 'Send',
          style: IconButton.styleFrom(
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            fixedSize: const Size.square(toolSize),
            minimumSize: const Size.square(toolSize),
            padding: EdgeInsets.zero,
          ),
          onPressed: sending ? onStop : onSend,
          icon: Icon(sending ? Icons.stop_rounded : Icons.arrow_upward_rounded, size: 22),
        ),
      ],
    );
  }
}
