import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

import '../../core/locale/app_localizations_ext.dart';
import '../../core/services/youtube_reject_store.dart';
import '../../core/services/youtube_search_service.dart';
import '../../core/theme/app_theme.dart';

const double kInAppYoutubeAspectRatio = 16 / 9;

/// Tap-to-play YouTube embed used by learning paths and daily learning pack.
///
/// When the saved id is missing or will not play, this finds an embeddable
/// video and plays it here. "Search on YouTube" sits under the player.
class InAppYoutubePlayer extends StatefulWidget {
  const InAppYoutubePlayer({
    super.key,
    required this.videoId,
    required this.title,
    this.searchTopic,
    required this.failed,
    required this.isActive,
    required this.onActivate,
    required this.onDeactivate,
    required this.onError,
    this.onControllerReady,
    this.onControllerDisposed,
    this.onVideoId,
    this.onQuiz,
    this.showActionsBelow = true,
  });

  /// May be null when validation stripped the id. The player then searches.
  final String? videoId;
  final String title;

  /// Search query when [title] is too short to be unambiguous, for example
  /// a module title plus its exam. The on-screen name stays [title].
  final String? searchTopic;

  String get _searchText {
    final extra = searchTopic?.trim() ?? '';
    return extra.isNotEmpty ? extra : title;
  }
  final bool failed;
  final bool isActive;
  final VoidCallback onActivate;
  final VoidCallback onDeactivate;
  final VoidCallback onError;

  /// B35 — called once playback starts, so a caller can seek to
  /// AI-generated chapter timestamps. Null until the learner taps play
  /// (this widget is tap-to-play, not autoplay-on-mount).
  final ValueChanged<YoutubePlayerController>? onControllerReady;
  final VoidCallback? onControllerDisposed;

  /// The id that will actually play, including one found by search.
  final ValueChanged<String>? onVideoId;

  /// Quiz grounded in the video that is on screen.
  final VoidCallback? onQuiz;

  /// Daily pack and learning path show search and quiz under the player.
  /// The video finder already has its own list, so it passes false.
  final bool showActionsBelow;

  @override
  State<InAppYoutubePlayer> createState() => _InAppYoutubePlayerState();
}

class _InAppYoutubePlayerState extends State<InAppYoutubePlayer> {
  YoutubePlayerController? _controller;
  bool _started = false;
  bool _resolving = false;
  String? _playId;
  int _resolveGen = 0;
  StreamSubscription<YoutubePlayerValue>? _sub;
  final YoutubeSearchService _search = YoutubeSearchService();

  @override
  void initState() {
    super.initState();
    final given = widget.videoId?.trim();
    if (!widget.failed && given != null && given.isNotEmpty) {
      _playId = given;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) widget.onVideoId?.call(given);
      });
    } else if (widget.showActionsBelow) {
      _resolving = true;
      _beginResolve(exclude: given);
    }
  }

  @override
  void didUpdateWidget(covariant InAppYoutubePlayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.isActive && _controller != null) {
      _disposeController();
    }
    final given = widget.videoId?.trim();
    final idChanged = given != oldWidget.videoId?.trim();
    final justFailed = widget.failed && !oldWidget.failed;
    if (idChanged || justFailed) {
      _disposeController();
      if (widget.isActive) widget.onDeactivate();
      if (!widget.failed && given != null && given.isNotEmpty) {
        _resolving = false;
        _playId = given;
        widget.onVideoId?.call(given);
      } else if (widget.showActionsBelow) {
        _playId = null;
        _resolving = true;
        _beginResolve(exclude: given);
      } else {
        _resolving = false;
        _playId = null;
      }
    }
  }

  void _beginResolve({String? exclude}) {
    final gen = ++_resolveGen;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted || gen != _resolveGen) return;
      if (exclude != null && exclude.isNotEmpty) {
        await YoutubeRejectStore.reject(exclude, reason: 'playback_error');
      }
      if (!mounted || gen != _resolveGen) return;
      final hits = await _search.search(widget._searchText);
      if (!mounted || gen != _resolveGen) return;
      final next = hits.isEmpty ? null : hits.first.videoId;
      setState(() {
        _resolving = false;
        _playId = next;
      });
      if (next != null) widget.onVideoId?.call(next);
    });
  }

  void _disposeController() {
    unawaited(_sub?.cancel());
    _sub = null;
    _controller?.close();
    _controller = null;
    _started = false;
    widget.onControllerDisposed?.call();
  }

  void _startPlayback() {
    final id = _playId;
    if (_started || id == null || id.isEmpty) return;

    // Native YouTube controls stay on. The Flutter wrapper forces them off
    // and draws its own overlay, which a scrolling page never receives, so
    // the poster play button does nothing.
    _controller = YoutubePlayerController.fromVideoId(
      videoId: id,
      autoPlay: true,
      params: const YoutubePlayerParams(
        showControls: true,
        showFullscreenButton: true,
        enableJavaScript: true,
        playsInline: true,
        strictRelatedVideos: true,
        origin: 'https://www.youtube.com',
        pointerEvents: PointerEvents.auto,
      ),
    );
    _sub = _controller!.listen((event) {
      if (!event.hasError) return;
      _disposeController();
      if (mounted) setState(() {});
      widget.onError();
    });
    _started = true;
    widget.onActivate();
    widget.onControllerReady?.call(_controller!);
    setState(() {});
  }

  @override
  void dispose() {
    widget.onDeactivate();
    _disposeController();
    super.dispose();
  }

  /// Secondary action under the player. Playback itself stays in the app.
  Future<void> _searchYouTube() async {
    final query = Uri.encodeComponent('${widget._searchText} tutorial');
    final uri = Uri.parse('https://www.youtube.com/results?search_query=$query');
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final frame = _frame(context);
    if (!widget.showActionsBelow) return frame;
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        frame,
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: _searchYouTube,
            icon: const Icon(Icons.search_rounded, size: 18),
            label: Text(l10n.pathVideoSearchButton),
          ),
        ),
        if (widget.onQuiz != null)
          OutlinedButton.icon(
            onPressed: _playId == null ? null : widget.onQuiz,
            icon: const Icon(Icons.quiz_rounded, size: 20),
            label: const Text('Quiz from this video'),
          ),
      ],
    );
  }

  Widget _frame(BuildContext context) {
    final l10n = context.l10n;
    if (_resolving) {
      return const InAppYoutubeFrame(
        child: ColoredBox(
          color: Colors.black87,
          child: Center(child: CircularProgressIndicator(color: Colors.white)),
        ),
      );
    }

    final id = _playId;
    final missing = id == null || id.isEmpty;
    if (missing || (widget.failed && !widget.showActionsBelow)) {
      return _VideoSearchCard(
        title: widget.title,
        onSearch: _searchYouTube,
        l10n: l10n,
        showButton: !widget.showActionsBelow,
      );
    }

    if (!_started || _controller == null) {
      return InAppYoutubeFrame(
        child: GestureDetector(
          onTap: _startPlayback,
          child: Stack(
            alignment: Alignment.center,
            fit: StackFit.expand,
            children: [
              Image.network(
                'https://img.youtube.com/vi/$id/hqdefault.jpg',
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => Container(
                  color: Colors.black87,
                  child: const Center(
                    child: Icon(
                      Icons.play_circle_fill_rounded,
                      color: Colors.white70,
                      size: 56,
                    ),
                  ),
                ),
              ),
              Container(
                decoration: BoxDecoration(
                  color: Colors.black45,
                  borderRadius: BorderRadius.circular(40),
                ),
                padding: const EdgeInsets.all(12),
                child: const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 40),
              ),
            ],
          ),
        ),
      );
    }

    return InAppYoutubeFrame(
      child: YoutubePlayer(
        controller: _controller!,
        aspectRatio: kInAppYoutubeAspectRatio,
        autoFullScreen: false,
        enableFullScreenOnVerticalDrag: false,
        gestureRecognizers: {
          Factory<EagerGestureRecognizer>(() => EagerGestureRecognizer()),
        },
      ),
    );
  }
}

class InAppYoutubeFrame extends StatelessWidget {
  const InAppYoutubeFrame({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: kInAppYoutubeAspectRatio,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
        child: child,
      ),
    );
  }
}

class _VideoSearchCard extends StatelessWidget {
  const _VideoSearchCard({
    required this.title,
    required this.onSearch,
    required this.l10n,
    required this.showButton,
  });

  final String title;
  final VoidCallback onSearch;
  final dynamic l10n;
  final bool showButton;

  @override
  Widget build(BuildContext context) {
    return InAppYoutubeFrame(
      child: Container(
        color: Colors.black87,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.smart_display_rounded, color: Colors.white70, size: 40),
            const SizedBox(height: 10),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Text(
              l10n.pathVideoSearchSubtitle,
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 12),
            ),
            if (showButton) ...[
              const SizedBox(height: 14),
              FilledButton.icon(
                style: FilledButton.styleFrom(backgroundColor: const Color(0xFFFF0000)),
                onPressed: onSearch,
                icon: const Icon(Icons.play_arrow_rounded, color: Colors.white),
                label: Text(l10n.pathVideoSearchButton, style: const TextStyle(color: Colors.white)),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
