import 'package:flutter/material.dart';

/// Chat tools stay behind a plus button. The plus becomes an X while the
/// row is open. Send stays pinned on the right.
class ChatComposerToolbar extends StatefulWidget {
  const ChatComposerToolbar({
    super.key,
    required this.enabled,
    required this.sending,
    required this.onCamera,
    required this.onFile,
    required this.onQuizMe,
    required this.onSend,
    required this.onStop,
    this.onMic,
    this.onLive,
    this.onGallery,
    this.onScan,
    this.recording = false,
    this.busyAttaching = false,
  });

  static const double toolSize = 40;

  final bool enabled;
  final bool sending;
  final VoidCallback onCamera;
  final VoidCallback onFile;
  final VoidCallback onQuizMe;
  final VoidCallback onSend;
  final VoidCallback onStop;
  final VoidCallback? onMic;
  final VoidCallback? onLive;
  final VoidCallback? onGallery;
  final VoidCallback? onScan;
  final bool recording;
  final bool busyAttaching;

  @override
  State<ChatComposerToolbar> createState() => _ChatComposerToolbarState();
}

class _ChatComposerToolbarState extends State<ChatComposerToolbar> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final quiet = IconButton.styleFrom(
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      fixedSize: const Size.square(ChatComposerToolbar.toolSize),
      minimumSize: const Size.square(ChatComposerToolbar.toolSize),
      padding: EdgeInsets.zero,
      foregroundColor: theme.colorScheme.onSurfaceVariant,
    );
    final canAttach = widget.enabled && !widget.busyAttaching;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        IconButton(
          tooltip: _open ? 'Close tools' : 'More tools',
          style: quiet,
          onPressed: () => setState(() => _open = !_open),
          icon: Icon(_open ? Icons.close_rounded : Icons.add_rounded, size: 22),
        ),
        Expanded(
          child: _open
              ? SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _tool(
                        quiet: quiet,
                        tooltip: widget.recording ? 'Stop and transcribe' : 'Speak your question',
                        onPressed: (widget.enabled || widget.recording) && widget.onMic != null
                            ? widget.onMic
                            : null,
                        icon: Icon(
                          widget.recording ? Icons.stop_rounded : Icons.mic_none_rounded,
                          size: 22,
                        ),
                      ),
                      SizedBox(
                        height: ChatComposerToolbar.toolSize,
                        child: TextButton.icon(
                          style: TextButton.styleFrom(
                            visualDensity: VisualDensity.compact,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            foregroundColor: theme.colorScheme.onSurfaceVariant,
                            shape: const StadiumBorder(),
                          ),
                          onPressed: widget.enabled ? widget.onQuizMe : null,
                          icon: const Icon(Icons.quiz_outlined, size: 18),
                          label: const Text('Quiz me'),
                        ),
                      ),
                      _tool(
                        quiet: quiet,
                        tooltip: 'Live conversation',
                        onPressed: widget.enabled && widget.onLive != null ? widget.onLive : null,
                        icon: const Icon(Icons.podcasts_rounded, size: 22),
                      ),
                      _tool(
                        quiet: quiet,
                        tooltip: 'Take a photo',
                        onPressed: canAttach ? widget.onCamera : null,
                        icon: widget.busyAttaching
                            ? const SizedBox.square(
                                dimension: 18,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Icon(Icons.photo_camera_outlined, size: 22),
                      ),
                      _tool(
                        quiet: quiet,
                        tooltip: 'Upload a file',
                        onPressed: canAttach ? widget.onFile : null,
                        icon: const Icon(Icons.attach_file_rounded, size: 22),
                      ),
                      if (widget.onGallery != null)
                        _tool(
                          quiet: quiet,
                          tooltip: 'Photo from your gallery',
                          onPressed: canAttach ? widget.onGallery : null,
                          icon: const Icon(Icons.photo_library_outlined, size: 22),
                        ),
                      if (widget.onScan != null)
                        _tool(
                          quiet: quiet,
                          tooltip: 'Scan pages to text',
                          onPressed: canAttach ? widget.onScan : null,
                          icon: const Icon(Icons.document_scanner_outlined, size: 22),
                        ),
                    ],
                  ),
                )
              : const SizedBox.shrink(),
        ),
        IconButton.filled(
          tooltip: widget.sending ? 'Stop' : 'Send',
          style: IconButton.styleFrom(
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            fixedSize: const Size.square(ChatComposerToolbar.toolSize),
            minimumSize: const Size.square(ChatComposerToolbar.toolSize),
            padding: EdgeInsets.zero,
          ),
          onPressed: widget.sending ? widget.onStop : widget.onSend,
          icon: Icon(widget.sending ? Icons.stop_rounded : Icons.arrow_upward_rounded, size: 22),
        ),
      ],
    );
  }

  Widget _tool({
    required ButtonStyle quiet,
    required String tooltip,
    required VoidCallback? onPressed,
    required Widget icon,
  }) {
    return IconButton(
      tooltip: tooltip,
      style: quiet,
      onPressed: onPressed,
      icon: icon,
    );
  }
}
