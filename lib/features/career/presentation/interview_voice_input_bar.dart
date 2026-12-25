import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/constants/interview_persona.dart';
import '../../../core/error/app_exception.dart';
import '../../../core/locale/app_localizations_ext.dart';
import '../../../core/services/built_in_whisper_config.dart';
import '../../../core/services/speech_delivery_metrics.dart';
import '../../../core/services/whisper_stt_service.dart';
import '../../../shared/design_system/design_system.dart';
import 'voice_interview_speech_coaching.dart';
import 'voice_interview_theme.dart';

/// Mic + live caption panel for voice interview open answers (NVIDIA Whisper STT).
class InterviewVoiceInputBar extends StatefulWidget {
  const InterviewVoiceInputBar({
    super.key,
    required this.stt,
    required this.onTranscript,
    this.onSpeechMetrics,
    this.onRecordingStart,
    this.persona,
    this.darkTheme = false,
    this.recordingBlocked = false,
  });

  final WhisperSttService stt;
  final ValueChanged<String> onTranscript;

  /// B37 — called alongside [onTranscript] with this answer's speech-delivery
  /// metrics (words-per-minute, filler-word count), when a duration could be
  /// measured. Separate from [onTranscript] rather than changing its
  /// signature, so the existing single-String contract stays untouched.
  final ValueChanged<SpeechDeliveryMetrics>? onSpeechMetrics;

  /// B2 follow-up — called right as recording begins, so a caller reading
  /// the question aloud (TTS) can stop before the mic starts.
  final VoidCallback? onRecordingStart;
  final InterviewPersona? persona;
  final bool darkTheme;

  /// When true (e.g. TTS is reading the question), the mic stays disabled.
  final bool recordingBlocked;

  @override
  State<InterviewVoiceInputBar> createState() => _InterviewVoiceInputBarState();
}

class _InterviewVoiceInputBarState extends State<InterviewVoiceInputBar>
    with SingleTickerProviderStateMixin {
  bool _recording = false;
  bool _busy = false;
  String _liveCaption = '';
  String _finalCaption = '';
  Timer? _elapsedTimer;
  Timer? _coachingTimer;
  int _elapsedSec = 0;
  int _coachingTipIndex = 0;
  late AnimationController _wave;

  InterviewAccent get _accent => widget.persona == InterviewPersona.hr
      ? InterviewAccent.hr
      : InterviewAccent.tech;

  Color _accentColor(ColorScheme scheme) =>
      VoiceInterviewTheme.accentOf(scheme, _accent);

  Color _accentContainer(ColorScheme scheme) =>
      VoiceInterviewTheme.accentContainerOf(scheme, _accent);

  Color _onAccentContainer(ColorScheme scheme) =>
      VoiceInterviewTheme.onAccentContainerOf(scheme, _accent);

  @override
  void initState() {
    super.initState();
    _wave = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
  }

  @override
  void dispose() {
    _elapsedTimer?.cancel();
    _coachingTimer?.cancel();
    _wave.dispose();
    super.dispose();
  }

  void _startCoachingTimer() {
    _coachingTipIndex = 0;
    _coachingTimer?.cancel();
    _coachingTimer = Timer.periodic(const Duration(seconds: 3), (_) {
      if (!mounted || !_recording) return;
      setState(() {
        _coachingTipIndex =
            (_coachingTipIndex + 1) % VoiceInterviewSpeechCoaching.rotatingTips.length;
      });
    });
  }

  void _stopCoachingTimer() {
    _coachingTimer?.cancel();
    _coachingTimer = null;
  }

  void _startElapsedTimer() {
    _elapsedSec = 0;
    _elapsedTimer?.cancel();
    final maxSec = BuiltInWhisperConfig.maxRecordingDuration.inSeconds;
    _elapsedTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || !_recording) return;
      final next = _elapsedSec + 1;
      if (next >= maxSec) {
        setState(() => _elapsedSec = maxSec);
        unawaited(_finishRecording());
        return;
      }
      setState(() => _elapsedSec = next);
    });
  }

  String _formatRecordingTime() {
    final m = _elapsedSec ~/ 60;
    final s = _elapsedSec % 60;
    const maxM = 3;
    return '$m:${s.toString().padLeft(2, '0')} / $maxM:00';
  }

  Future<void> _finishRecording() async {
    if (!_recording || _busy) return;
    final l10n = context.l10n;
    setState(() {
      _busy = true;
      _liveCaption = l10n.interviewVoiceTranscribing;
    });
    _wave.stop();
    _stopElapsedTimer();
    _stopCoachingTimer();
    try {
      final text = await widget.stt.stopAndTranscribe(
        language: BuiltInWhisperConfig.interviewLanguage,
      );
      if (!mounted) return;
      setState(() {
        _finalCaption = text;
        _liveCaption = '';
      });
      widget.onTranscript(text);
      final duration = widget.stt.lastLiveDurationSeconds;
      if (duration != null && widget.onSpeechMetrics != null) {
        widget.onSpeechMetrics!(
          computeSpeechDeliveryMetrics(transcript: text, durationSeconds: duration),
        );
      }
    } catch (e) {
      if (!mounted) return;
      final msg = e is UnknownException ? e.message : '$e';
      _snack(msg);
      setState(() => _liveCaption = '');
    } finally {
      if (mounted) {
        setState(() {
          _recording = false;
          _busy = false;
        });
      }
    }
  }

  void _stopElapsedTimer() {
    _elapsedTimer?.cancel();
    _elapsedTimer = null;
  }

  Future<void> _toggleRecording() async {
    if (_busy) return;
    final l10n = context.l10n;

    if (!await widget.stt.hasAnyApiKey()) {
      _snack(l10n.interviewVoiceNoKey);
      return;
    }

    if (_recording) {
      await _finishRecording();
      return;
    }

    widget.onRecordingStart?.call();
    setState(() => _busy = true);
    try {
      await widget.stt.startRecording();
      if (mounted) {
        final disableAnimations =
            MediaQuery.maybeDisableAnimationsOf(context) ?? false;
        setState(() {
          _recording = true;
          _finalCaption = '';
          _liveCaption = VoiceInterviewSpeechCoaching.whileRecording;
        });
        if (!disableAnimations) {
          _wave.repeat();
        }
        _startElapsedTimer();
        _startCoachingTimer();
      }
    } catch (e) {
      final msg = e is UnknownException
          ? e.message
          : e.toString().toLowerCase().contains('permission')
              ? l10n.interviewVoiceMicDenied
              : '$e';
      _snack(msg);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _snack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  Widget _coachingBanner({required bool highlight}) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final accent = _accentColor(scheme);
    final rotating = _recording
        ? VoiceInterviewSpeechCoaching.rotatingTips[_coachingTipIndex]
        : null;
    return GlassSurfaceCard(
      featured: highlight,
      padding: const EdgeInsets.symmetric(
        horizontal: RivoxSpace.md + 2,
        vertical: RivoxSpace.md,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            _recording ? Icons.mic_rounded : Icons.record_voice_over_outlined,
            size: 22,
            color: highlight ? accent : scheme.primary,
          ),
          const SizedBox(width: RivoxSpace.sm + 2),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  VoiceInterviewSpeechCoaching.primaryTip,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurface,
                    fontWeight: FontWeight.w700,
                    height: 1.35,
                  ),
                ),
                if (rotating != null) ...[
                  const SizedBox(height: RivoxSpace.xs + 2),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    child: Text(
                      rotating,
                      key: ValueKey(rotating),
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: accent,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ] else ...[
                  const SizedBox(height: RivoxSpace.xs),
                  Text(
                    widget.recordingBlocked
                        ? VoiceInterviewSpeechCoaching.waitForQuestion
                        : VoiceInterviewSpeechCoaching.beforeRecord,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                      height: 1.35,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final accent = _accentColor(scheme);
    final accentContainer = _accentContainer(scheme);
    final onAccentContainer = _onAccentContainer(scheme);
    final disableAnimations =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final captionText = _finalCaption.isNotEmpty
        ? _finalCaption
        : (_liveCaption.isNotEmpty
              ? _liveCaption
              : VoiceInterviewSpeechCoaching.beforeRecord);
    final captionStyle = theme.textTheme.bodyMedium?.copyWith(
      color: scheme.onSurface,
      height: 1.4,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _coachingBanner(highlight: _recording),
        const SizedBox(height: RivoxSpace.md),
        GlassSurfaceCard(
          featured: _recording,
          radius: RivoxRadius.lg,
          padding: const EdgeInsets.all(RivoxSpace.md + 2),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    _recording
                        ? Icons.graphic_eq_rounded
                        : Icons.closed_caption_rounded,
                    size: 18,
                    color: _recording ? accent : scheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: RivoxSpace.sm),
                  Expanded(
                    child: Text(
                      l10n.voiceInterviewLiveCaptions,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: scheme.onSurface,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  if (_recording) ...[
                    const SizedBox(width: RivoxSpace.sm),
                    Text(
                      _formatRecordingTime(),
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: accent,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: RivoxSpace.sm + 2),
              if (_recording && !disableAnimations)
                AnimatedBuilder(
                  animation: _wave,
                  builder: (context, _) {
                    return SizedBox(
                      height: 28,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: List.generate(12, (i) {
                          final h =
                              8 +
                              18 *
                                  ((math.sin(_wave.value * math.pi * 2 + i) +
                                          1) /
                                      2);
                          return Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 1.5,
                              ),
                              child: Container(
                                height: h,
                                decoration: BoxDecoration(
                                  color: accent.withValues(
                                    alpha: 0.55 + i * 0.03,
                                  ),
                                  borderRadius: RivoxRadius.xsAll,
                                ),
                              ),
                            ),
                          );
                        }),
                      ),
                    );
                  },
                ),
              if (_recording && !disableAnimations)
                const SizedBox(height: RivoxSpace.sm),
              Text(
                captionText,
                style: captionStyle?.copyWith(
                  fontStyle: _finalCaption.isEmpty && !_recording
                      ? FontStyle.italic
                      : FontStyle.normal,
                  color: _recording ? accent : captionStyle.color,
                ),
              ),
              if (_recording) ...[
                const SizedBox(height: RivoxSpace.xs + 2),
                Text(
                  VoiceInterviewSpeechCoaching.stopReminder,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
              if (_finalCaption.isNotEmpty) ...[
                const SizedBox(height: RivoxSpace.xs + 2),
                Text(
                  l10n.voiceInterviewCaptionReady,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: RivoxSpace.md),
        FilledButton.icon(
          onPressed:
              (widget.recordingBlocked && !_recording) || (_busy && !_recording)
              ? null
              : _toggleRecording,
          icon: Icon(_recording ? Icons.stop_rounded : Icons.mic_rounded),
          label: Text(
            _recording ? l10n.interviewVoiceStop : l10n.interviewVoiceTapMic,
            style: theme.textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w700,
              color: _recording ? scheme.onError : onAccentContainer,
            ),
          ),
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(RivoxSize.minTapTarget),
            backgroundColor: _recording ? scheme.error : accentContainer,
            foregroundColor: _recording ? scheme.onError : onAccentContainer,
            padding: const EdgeInsets.symmetric(
              vertical: RivoxSpace.md,
              horizontal: RivoxSpace.lg,
            ),
          ),
        ),
        if (_busy)
          const Padding(
            padding: EdgeInsets.only(top: RivoxSpace.sm + 2),
            child: Center(
              child: SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          ),
      ],
    );
  }
}
