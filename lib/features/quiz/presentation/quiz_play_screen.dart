import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/error/app_exception.dart';
import '../../../core/constants/quiz_kind.dart';
import '../../../core/constants/scoring_tone.dart';
import '../../../core/locale/app_localizations_ext.dart';
import '../../../core/services/speech_delivery_metrics.dart';
import '../../../core/services/study_session_tracker.dart';
import '../../../core/guidance/guidance_controller.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/providers/home_refresh.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/rivox_colors.dart';
import '../../../core/theme/rivox_tokens.dart';
import '../../../data/local/models/question.dart';
import '../../../data/local/models/quiz_session.dart';
import '../../../data/local/repositories/learner_repository.dart';
import '../../../data/local/repositories/quiz_repository.dart';
import '../../../data/remote/ai/interview_rubric_scorer.dart';
import '../../../shared/design_system/rivox_badge.dart';
import '../../../shared/widgets/api_limit_dialog.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/async_state_view.dart';
import '../../../shared/widgets/confirm_destructive_dialog.dart';
import '../../../shared/widgets/report_issue_button.dart';
import '../../../data/remote/ai/fill_blank_stem.dart';
import 'fill_blank_text.dart';
import 'question_stimulus_view.dart';
import '../../career/presentation/interview_voice_input_bar.dart';
import '../../career/presentation/voice_interview_theme.dart';
import '../../../core/constants/interview_persona.dart';
import '../../../core/services/voice_interview_entitlement.dart';

class QuizPlayScreen extends ConsumerStatefulWidget {
  const QuizPlayScreen({
    super.key,
    required this.quizId,
    this.voiceMode = false,
    this.interviewPersona,
    this.scoringTone,
  });

  final String quizId;
  final bool voiceMode;
  final String? interviewPersona;
  final String? scoringTone;

  @override
  ConsumerState<QuizPlayScreen> createState() => _QuizPlayScreenState();
}

class _QuizPlayScreenState extends ConsumerState<QuizPlayScreen> {
  QuizSession? _session;
  List<Question> _questions = [];
  int _index = 0;
  int? _selectedIndex;
  final Set<int> _flaggedIndices = {};
  final Map<int, int?> _answers = {};
  final Map<int, String> _textAnswers = {};
  final Map<int, int> _timeSpent = {};
  final Map<int, TextEditingController> _textControllers = {};
  final Map<int, SpeechDeliveryMetrics> _speechMetricsByQuestion = {};
  Timer? _timer;
  Timer? _examTimer;
  // Ticking every second via a ValueNotifier (not setState) so only the
  // small countdown widgets rebuild each tick, not the whole question UI.
  final ValueNotifier<int> _remainingNotifier = ValueNotifier<int>(0);
  final ValueNotifier<int> _examRemainingNotifier = ValueNotifier<int>(0);
  DateTime? _questionStartedAt;
  DateTime? _quizStartedAt;
  bool _loading = true;
  Object? _loadError;
  bool _allowPop = false;
  bool _preferShorterSessions = false;
  bool _breakNudgeShownThisSession = false;
  bool _submitting = false;
  bool _ttsMuted = false;
  bool _ttsSpeaking = false;
  int? _ttsSpokenForIndex;

  bool get _voiceInterview => widget.voiceMode;

  bool get _isTimedMock =>
      _session?.examDurationSeconds != null || _session?.quizKind == QuizKind.mock;

  bool get _isMockExam => _session?.quizKind == QuizKind.mock;

  Future<void> _reportQuiz(String note) async {
    final session = _session;
    if (session == null) return;
    try {
      final route = await startCorrectedQuiz(
        ref,
        topic: session.topic,
        note: note,
        quizKind: session.quizKind,
        pathId: session.pathId,
        moduleIndex: session.moduleIndex,
      );
      if (!mounted || route == null) return;
      context.push(route);
    } catch (e) {
      if (mounted) await showAppErrorDialog(context, e);
    }
  }

  void _toggleFlag() {
    setState(() {
      if (_flaggedIndices.contains(_index)) {
        _flaggedIndices.remove(_index);
      } else {
        _flaggedIndices.add(_index);
      }
    });
  }

  bool _isFillBlank(Question q) => q.type.toLowerCase() == 'fill_blank';

  String? _fillBlankExpected(Question q) {
    try {
      final opts = (jsonDecode(q.optionsJson) as List).cast<String>();
      if (q.correctIndex >= 0 && q.correctIndex < opts.length) {
        return opts[q.correctIndex];
      }
    } catch (_) {}
    return null;
  }

  bool _isOpenQuestion(Question q) {
    final t = q.type.toLowerCase();
    if (t == 'short_answer' || t == 'behavioral' || t == 'open') return true;
    try {
      final opts = jsonDecode(q.optionsJson);
      return opts is List && opts.length == 1 && opts.first.toString() == '__open__';
    } catch (_) {
      return false;
    }
  }

  TextEditingController _controllerFor(int index) {
    return _textControllers.putIfAbsent(
      index,
      () => TextEditingController(text: _textAnswers[index] ?? ''),
    );
  }

  @override
  void initState() {
    super.initState();
    StudySessionTracker.instance.beginStudy();
    _load();
  }

  @override
  void dispose() {
    if (widget.voiceMode) {
      ref.read(whisperSttServiceProvider).cancelRecording();
      ref.read(interviewTtsServiceProvider).stop();
    }
    StudySessionTracker.instance.endStudy();
    _timer?.cancel();
    _examTimer?.cancel();
    _remainingNotifier.dispose();
    _examRemainingNotifier.dispose();
    for (final c in _textControllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _load() async {
    if (mounted) {
      setState(() {
        _loading = true;
        _loadError = null;
      });
    }
    try {
      final repo = ref.read(quizRepositoryProvider);
      final session = await repo.getSession(widget.quizId);
      var questions = await repo.getQuestions(widget.quizId);
      await repo.reconcileStimulusAnswers(questions: questions, session: session);
      if (_voiceInterview) {
        questions = questions.where(_isOpenQuestion).toList();
      }
      final learnerProfile =
          await ref.read(learnerRepositoryProvider).getOrCreateProfile();
      if (!mounted) return;
      setState(() {
        _session = session;
        _questions = questions;
        _loading = false;
        _quizStartedAt = DateTime.now();
        _preferShorterSessions = learnerProfile.preferShorterSessions;
      });
      if (_isTimedMock) {
        _startExamTimer();
      } else {
        _startQuestionTimer();
      }
      if (widget.voiceMode && session?.quizKind == QuizKind.interview) {
        await VoiceInterviewEntitlement.instance.markFreeSessionUsed(
          personaId: widget.interviewPersona ?? InterviewPersona.tech.id,
        );
      }
      _speakCurrentQuestionIfNeeded();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loadError = e;
        _loading = false;
      });
    }
  }

  /// B2 follow-up — reads the current question aloud once per index, so
  /// the interview feels read-to-you rather than read-by-you. Skipped
  /// entirely outside voice interviews, and a no-op if already spoken for
  /// this index (avoids re-speaking on unrelated rebuilds).
  void _speakCurrentQuestionIfNeeded() {
    if (!_voiceInterview || _ttsMuted || _questions.isEmpty) return;
    if (_ttsSpokenForIndex == _index) return;
    _ttsSpokenForIndex = _index;
    final tts = ref.read(interviewTtsServiceProvider);
    setState(() => _ttsSpeaking = true);
    tts.onDone(() {
      if (mounted) setState(() => _ttsSpeaking = false);
    });
    unawaited(
      tts.speak(_questions[_index].text).catchError((_) {
        if (mounted) setState(() => _ttsSpeaking = false);
      }),
    );
  }

  void _toggleTtsMuted() {
    setState(() => _ttsMuted = !_ttsMuted);
    if (_ttsMuted) {
      ref.read(interviewTtsServiceProvider).stop();
    } else {
      _ttsSpokenForIndex = null;
      _speakCurrentQuestionIfNeeded();
    }
  }

  void _startExamTimer() {
    _examTimer?.cancel();
    _timer?.cancel();
    _questionStartedAt = DateTime.now();
    final seconds = _session?.examDurationSeconds;
    if (seconds == null || seconds <= 0) return;
    _examRemainingNotifier.value = seconds;
    _examTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      if (_examRemainingNotifier.value <= 1) {
        timer.cancel();
        final l10n = context.l10n;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.examMockTimeUp)),
        );
        _submit();
      } else {
        _examRemainingNotifier.value--;
      }
    });
  }

  void _startQuestionTimer() {
    if (_isTimedMock) {
      _questionStartedAt = DateTime.now();
      return;
    }
    _timer?.cancel();
    _questionStartedAt = DateTime.now();
    final seconds = _session?.timerSeconds;
    if (seconds == null) return;
    _remainingNotifier.value = seconds;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      if (_remainingNotifier.value <= 1) {
        timer.cancel();
        _recordTime();
        _autoAdvance();
      } else {
        _remainingNotifier.value--;
      }
    });
  }

  void _recordTime() {
    if (_questionStartedAt == null) return;
    _timeSpent[_index] =
        DateTime.now().difference(_questionStartedAt!).inMilliseconds;
  }

  void _selectOption(int optionIndex) {
    setState(() {
      _selectedIndex = optionIndex;
      _answers[_index] = optionIndex;
    });
  }

  void _dismissKeyboard() {
    FocusScope.of(context).unfocus();
    FocusManager.instance.primaryFocus?.unfocus();
    SystemChannels.textInput.invokeMethod<void>('TextInput.hide');
  }

  String _voiceAnswerText(int index) => (_textAnswers[index] ?? '').trim();

  bool _hasVoiceAnswerFor(int index) => _voiceAnswerText(index).isNotEmpty;

  bool _requiresVoiceAnswer() =>
      _voiceInterview && _isOpenQuestion(_questions[_index]);

  bool _canAdvanceFromCurrent() {
    if (!_requiresVoiceAnswer()) return true;
    return _hasVoiceAnswerFor(_index);
  }

  void _showVoiceAnswerRequired() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(context.l10n.interviewVoiceAnswerRequired)),
    );
  }

  void _setVoiceTranscript(String text) {
    _textAnswers[_index] = text.trim();
    setState(() {});
  }

  void _setVoiceSpeechMetrics(SpeechDeliveryMetrics metrics) {
    _speechMetricsByQuestion[_index] = metrics;
  }

  void _goTo(int index) {
    if (index < 0 || index >= _questions.length) return;
    if (index > _index && !_canAdvanceFromCurrent()) {
      _showVoiceAnswerRequired();
      return;
    }
    _dismissKeyboard();
    _recordTime();
    if ((_isOpenQuestion(_questions[_index]) || _isFillBlank(_questions[_index])) &&
        !_voiceInterview) {
      _textAnswers[_index] = _controllerFor(_index).text;
    }
    setState(() {
      _index = index;
      _selectedIndex = _answers[index];
    });
    _startQuestionTimer();
    _speakCurrentQuestionIfNeeded();
  }

  void _autoAdvance() {
    _maybeShowBreakNudge();
    if (_index < _questions.length - 1) {
      _goTo(_index + 1);
    } else {
      _submit();
    }
  }

  void _maybeShowBreakNudge() {
    if (!_preferShorterSessions || _breakNudgeShownThisSession) return;
    if (_questions.length < 10) return;
    if (_index + 1 != _questions.length ~/ 2) return;
    _breakNudgeShownThisSession = true;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(context.l10n.quizBreakNudge)),
    );
  }

  int _unansweredCount() {
    var unanswered = 0;
    for (var i = 0; i < _questions.length; i++) {
      final q = _questions[i];
      if (_isOpenQuestion(q) || _isFillBlank(q)) {
        final raw = (i == _index && !_voiceInterview)
            ? _controllerFor(i).text
            : (_textAnswers[i] ?? '');
        if (raw.trim().isEmpty) unanswered++;
      } else if (_answers[i] == null) {
        unanswered++;
      }
    }
    return unanswered;
  }

  Future<void> _confirmAndSubmit() async {
    if (_submitting || _session == null) return;
    final unanswered = _unansweredCount();
    if (unanswered > 0) {
      final l10n = context.l10n;
      final proceed = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(l10n.quizPlaySubmitConfirmTitle),
          content: Text(l10n.quizPlaySubmitUnanswered(unanswered)),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: Text(l10n.commonCancel),
            ),
            FilledButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: Text(l10n.quizSubmit),
            ),
          ],
        ),
      );
      if (proceed != true || !mounted) return;
    }
    await _submit();
  }

  Future<void> _handleExitRequested() async {
    if (_allowPop || _submitting) return;
    final l10n = context.l10n;
    final leave = await confirmDestructiveAction(
      context,
      title: l10n.quizPlayExitConfirmTitle,
      message: l10n.quizPlayExitConfirmBody,
      confirmLabel: l10n.quizPlayExitLeave,
    );
    if (!leave || !mounted) return;
    setState(() => _allowPop = true);
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/dashboard');
    }
  }

  Future<void> _submit() async {
    if (_submitting || _session == null) return;
    if (!_canAdvanceFromCurrent()) {
      _showVoiceAnswerRequired();
      return;
    }
    _dismissKeyboard();
    setState(() {
      _submitting = true;
    });
    _timer?.cancel();
    _examTimer?.cancel();
    _recordTime();

    try {
      if ((_isOpenQuestion(_questions[_index]) || _isFillBlank(_questions[_index])) &&
          !_voiceInterview) {
        _textAnswers[_index] = _controllerFor(_index).text;
      }
      for (var i = 0; i < _questions.length; i++) {
        final q = _questions[i];
        q.timeSpentMs = _timeSpent[i] ?? 0;
        if (_isFillBlank(q)) {
          final answer = (_textAnswers[i] ?? _textControllers[i]?.text ?? '').trim();
          q.userAnswer = answer;
          final expected = _fillBlankExpected(q);
          q.isCorrect = expected != null && FillBlankStem.matches(answer, expected);
        } else if (_isOpenQuestion(q)) {
          final answer = _voiceInterview
              ? _voiceAnswerText(i)
              : (_textAnswers[i] ?? _textControllers[i]?.text ?? '').trim();
          q.userAnswer = answer;
          // Scored below for interviews; provisional until then.
          q.isCorrect = (q.userAnswer ?? '').isNotEmpty;
        } else {
          final selected = _answers[i];
          q.userAnswer = selected?.toString();
          var graded = selected != null && selected == q.correctIndex;
          if (!graded && selected != null) {
            try {
              final opts = (jsonDecode(q.optionsJson) as List).cast<String>();
              if (selected >= 0 &&
                  selected < opts.length &&
                  q.correctIndex >= 0 &&
                  q.correctIndex < opts.length) {
                graded = opts[selected].trim().toLowerCase() ==
                    opts[q.correctIndex].trim().toLowerCase();
              }
            } catch (_) {}
          }
          q.isCorrect = graded;
        }
      }

      // Interview: AI rubric score for open responses before finalizing accuracy.
      if (_session?.quizKind == QuizKind.interview) {
        try {
          final provider = await ref.read(defaultAiProviderProvider.future);
          final key = provider == null
              ? null
              : await ref.read(providerRepositoryProvider).getApiKey(provider.uuid);
          if (provider != null && key != null && key.isNotEmpty) {
            final profile = await ref.read(learnerRepositoryProvider).getOrCreateProfile();
            await const InterviewRubricScorer().scoreOpenAnswers(
              config: provider,
              apiKey: key,
              questions: _questions,
              roleContext: profile.goalContext,
              scoringTone: ScoringTone.fromId(widget.scoringTone),
            );
          }
        } catch (_) {}
      }

      final elapsed = _quizStartedAt == null
          ? 0
          : DateTime.now().difference(_quizStartedAt!).inSeconds;

      final speechSummary = aggregateSpeechDeliveryMetrics(_speechMetricsByQuestion.values.toList());
      final completed = await ref.read(quizRepositoryProvider).completeQuiz(
            quizUuid: widget.quizId,
            answeredQuestions: _questions,
            timeTakenSeconds: elapsed,
            avgWordsPerMinute: speechSummary?.wordsPerMinute,
            totalFillerWords: speechSummary?.fillerWordCount,
          );
      await ref.read(statsRepositoryProvider).recordCompletion(completed);
      invalidateHomeProviders(ref);

      final learner = ref.read(learnerRepositoryProvider);
      final perQuestion = elapsed / (_questions.isEmpty ? 1 : _questions.length);
      for (final q in _questions) {
        await learner.upsertTopic(
          topic: completed.topic,
          correct: q.isCorrect == true,
          timeSeconds: (q.timeSpentMs ?? 0) / 1000.0,
        );
      }

      final accuracy = completed.accuracy ?? 0;
      final params = mounted ? GoRouterState.of(context).uri.queryParameters : const {};
      final pathId = params['pathId'];
      final moduleIndex = int.tryParse(params['moduleIndex'] ?? '');

      try {
        await ref.read(vectorStoreProvider).upsertTopic(completed.topic);
        if (_questions.length >= 2) {
          await learner.addEdge(
            from: completed.topic,
            to: completed.topic,
            relation: 'related',
            weight: 0.1,
          );
        }
        final profile = await learner.getOrCreateProfile();
        final skill =
            ((profile.skillLevel * 0.8) + ((accuracy / 100) * 0.2)).clamp(0.0, 1.0);
        await learner.updateProfile(skillLevel: skill);

        // Move syllabus/skill gauges using session topic + unit titles.
        final practiced = <String>[completed.topic];
        if (completed.unitFilterJson != null && completed.unitFilterJson!.isNotEmpty) {
          try {
            final decoded = jsonDecode(completed.unitFilterJson!);
            final ids = decoded is List
                ? decoded.map((e) => e.toString()).toSet()
                : <String>{};
            final syllabus = await ref.read(goalProgressRepositoryProvider).activeSyllabus();
            if (syllabus != null && ids.isNotEmpty) {
              final units = await ref
                  .read(goalProgressRepositoryProvider)
                  .unitsFor(syllabus.uuid);
              practiced.addAll(
                units.where((u) => ids.contains(u.uuid)).map((u) => u.title),
              );
            }
          } catch (_) {}
        }
        // Also split "Mock: A · B" / "Interview (Role): Theme" style topics.
        if (completed.topic.contains('·') || completed.topic.startsWith('Mock:')) {
          practiced.addAll(
            completed.topic
                .replaceFirst(RegExp(r'^Mock:\s*'), '')
                .split('·')
                .map((e) => e.trim())
                .where((e) => e.isNotEmpty),
          );
        }
        if (completed.quizKind == QuizKind.interview) {
          practiced.addAll(
            completed.topic
                .replaceFirst(RegExp(r'^Interview(?:\s*\([^)]*\))?:\s*'), '')
                .split(RegExp(r'[:·,]'))
                .map((e) => e.trim())
                .where((e) => e.isNotEmpty),
          );
        }
        await ref.read(goalProgressRepositoryProvider).applyPracticeEvidence(
              practicedTopics: practiced,
              accuracyRatio: accuracy / 100,
            );

        if (profile.goalMode == 'exam_prep') {
          final minutes = ((completed.timeTakenSeconds ?? elapsed) / 60).ceil().clamp(1, 180);
          final preferredKind = completed.quizKind == QuizKind.mock ? 'mock' : 'study';
          await ref.read(goalProgressRepositoryProvider).creditStudyMinutes(
                when: DateTime.now(),
                minutes: minutes,
                preferredKind: preferredKind,
              );
        }

        await ref.read(telemetryServiceProvider).emit(
          completed.quizKind == QuizKind.mock
              ? 'mock_completed'
              : completed.quizKind == QuizKind.interview
                  ? 'drill_completed'
                  : 'quiz_completed',
          {
            'topic': completed.topic,
            'accuracy': accuracy,
            'questions': completed.questionCount,
            'seconds': elapsed,
            'perQuestionSeconds': perQuestion,
            'passPercent': completed.passPercent,
            'attempt': completed.attemptNumber,
            'quizKind': completed.quizKind,
            if (completed.quizKind == QuizKind.mock) ...{
              'scorePercent': completed.scorePercent ?? accuracy.round(),
              'passed': completed.passPercent != null &&
                  accuracy >= (completed.passPercent ?? 60),
            },
            if (completed.quizKind == QuizKind.interview)
              'avgAiScore': _questions
                  .where((q) => q.aiScore != null)
                  .map((q) => q.aiScore!)
                  .fold<double>(0, (a, b) => a + b) /
              (_questions.where((q) => q.aiScore != null).isEmpty
                  ? 1
                  : _questions.where((q) => q.aiScore != null).length),
          },
        );
        await ref.read(recommendationEngineProvider).refreshRecommendations();
        await ref.read(anonAnalyticsSyncProvider).syncIfOptedIn();
      } catch (_) {
        // Best-effort analytics - quiz is already saved.
      }

      if (pathId != null && moduleIndex != null) {
        final repo = ref.read(learnerRepositoryProvider);
        final path = await repo.getPath(pathId);
        final steps = path != null ? repo.pathSteps(path) : const <PathStepData>[];
        final moduleTitle = (moduleIndex >= 0 && moduleIndex < steps.length)
            ? steps[moduleIndex].title
            : '';
        final advanced = await repo.advancePath(
              pathId,
              moduleIndex: moduleIndex,
              accuracy: accuracy,
              passThreshold: 0.6,
            );
        if (advanced && moduleTitle.isNotEmpty) {
          await ref.read(goalProgressRepositoryProvider).advanceSkillsForPathModule(
                moduleTitle: moduleTitle,
                pathModuleCount: steps.isEmpty ? 6 : steps.length,
              );
        }
        if (!advanced && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(context.l10n.quizModuleNotAdvanced)),
          );
        }
      }

      if (completed.quizKind == QuizKind.demo) {
        await ref.read(guidanceControllerProvider.notifier).markOnboardingDemoQuizCompleted();
      }

      ref.invalidate(dashboardStatsProvider);
      ref.invalidate(personalizationProvider);
      ref.invalidate(nextDecisionProvider);
      ref.invalidate(todaysDailyQuizOfferProvider);
      ref.invalidate(todaysDailyQuizProvider);
      ref.read(learningDataEpochProvider.notifier).state++;

      if (!mounted) return;
      final resultParams = <String, String>{};
      if (pathId != null) resultParams['pathId'] = pathId;
      if (_voiceInterview) {
        resultParams['voice'] = '1';
        final persona = widget.interviewPersona;
        if (persona != null && persona.isNotEmpty) resultParams['persona'] = persona;
      }
      final suffix = resultParams.isEmpty
          ? ''
          : '?${resultParams.entries.map((e) => '${e.key}=${Uri.encodeComponent(e.value)}').join('&')}';
      context.pushReplacement('/quiz/results/${widget.quizId}$suffix');
    } on AppException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
      }
    } catch (e) {
      if (mounted) {
        final message = context.l10n.quizSubmitFailed;
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (_loading || _loadError != null) {
      return Scaffold(
        appBar: AppBar(),
        body: AsyncStateView(
          loading: _loading,
          error: _loadError,
          onRetry: _load,
          child: const SizedBox.shrink(),
        ),
      );
    }
    if (_session == null || _questions.isEmpty) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(child: Text(l10n.quizNotFound)),
      );
    }

    final question = _questions[_index];
    final isOpen = _isOpenQuestion(question);
    final isFillBlank = _isFillBlank(question);
    final rawOptions = isOpen
        ? const <String>[]
        : (jsonDecode(question.optionsJson) as List).cast<String>();
    final options = isOpen
        ? rawOptions
        : QuizRepository.ensureMinChoiceOptions(rawOptions);
    final blankAnswer = question.correctIndex >= 0 && question.correctIndex < rawOptions.length
        ? rawOptions[question.correctIndex]
        : null;
    final stem = question.type == 'fill_blank'
        ? FillBlankStem.place(question.text, answer: blankAnswer)
        : question.text;
    final progress = (_index + 1) / _questions.length;
    final sortedFlags = _flaggedIndices.toList()..sort();
    final persona = InterviewPersona.fromId(widget.interviewPersona);
    final accent = persona == InterviewPersona.hr
        ? VoiceInterviewTheme.hrAccent
        : VoiceInterviewTheme.techAccent;

    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final scaffold = PopScope(
      canPop: _allowPop || _submitting,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) unawaited(_handleExitRequested());
      },
      child: Scaffold(
      backgroundColor: _voiceInterview
          ? VoiceInterviewTheme.background
          : (isDark ? scheme.surface : scheme.surfaceContainerLowest),
      appBar: AppBar(
        backgroundColor: _voiceInterview ? Colors.transparent : null,
        elevation: _voiceInterview ? 0 : null,
        foregroundColor:
            _voiceInterview ? VoiceInterviewTheme.questionText : null,
        leading: IconButton(
          tooltip: l10n.quizPlayExitTooltip,
          icon: const Icon(Icons.close_rounded),
          onPressed: _handleExitRequested,
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.quizQuestionProgress(_index + 1, _questions.length)),
            if (_voiceInterview && persona != null)
              Text(
                persona == InterviewPersona.hr
                    ? l10n.voiceInterviewPersonaHr
                    : l10n.voiceInterviewPersonaTech,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: accent,
                      fontWeight: FontWeight.w600,
                    ),
              ),
          ],
        ),
        actions: [
          ReportIssueButton(onSubmit: _reportQuiz),
          if (_isMockExam)
            IconButton(
              tooltip: _flaggedIndices.contains(_index)
                  ? 'Unflag question'
                  : 'Flag for review',
              icon: Icon(
                _flaggedIndices.contains(_index) ? Icons.flag_rounded : Icons.flag_outlined,
                color: _flaggedIndices.contains(_index) ? Theme.of(context).colorScheme.primary : null,
              ),
              onPressed: _toggleFlag,
            ),
          if (_voiceInterview)
            IconButton(
              tooltip: _ttsMuted ? l10n.interviewTtsUnmute : l10n.interviewTtsMute,
              icon: Icon(_ttsMuted ? Icons.volume_off_rounded : Icons.volume_up_rounded),
              onPressed: _toggleTtsMuted,
            ),
          TextButton(
            onPressed: _submitting ? null : _confirmAndSubmit,
            child: Text(l10n.quizSubmit),
          ),
        ],
      ),
      body: GestureDetector(
        onTap: _dismissKeyboard,
        behavior: HitTestBehavior.opaque,
        child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Semantics(
              label: l10n.quizQuestionProgress(_index + 1, _questions.length),
              value: '${((_index + 1) / _questions.length * 100).round()}%',
              child: _voiceInterview
                  ? LinearProgressIndicator(
                      value: progress,
                      minHeight: 8,
                      borderRadius: BorderRadius.circular(8),
                      color: accent,
                    )
                  : ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: SizedBox(
                        height: 8,
                        child: Stack(
                          children: [
                            ColoredBox(color: scheme.surfaceContainerHighest),
                            FractionallySizedBox(
                              widthFactor: progress,
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  gradient: AppTheme.brandGradient(Theme.of(context).colorScheme),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
            ),
            if (_isTimedMock && _session!.examDurationSeconds != null) ...[
              const SizedBox(height: 12),
              ValueListenableBuilder<int>(
                valueListenable: _examRemainingNotifier,
                builder: (context, examRemaining, _) => Semantics(
                  label: 'Exam time remaining',
                  value: '$examRemaining seconds',
                  child: _ExamCountdownBar(
                    remaining: examRemaining,
                    total: _session!.examDurationSeconds!,
                  ),
                ),
              ),
            ] else if (_session!.timerSeconds != null) ...[
              const SizedBox(height: 16),
              ValueListenableBuilder<int>(
                valueListenable: _remainingNotifier,
                builder: (context, remaining, _) => Semantics(
                  label: 'Question timer',
                  value: '$remaining seconds remaining',
                  child: SizedBox(
                    width: 72,
                    height: 72,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        CircularProgressIndicator(
                          value: remaining / _session!.timerSeconds!,
                          strokeWidth: 6,
                          color: remaining <= 5
                              ? scheme.error
                              : scheme.primary,
                        ),
                        Center(
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (remaining <= 5)
                                Icon(
                                  Icons.warning_amber_rounded,
                                  size: 14,
                                  color: scheme.error,
                                ),
                              Text(
                                '$remaining',
                                style: Theme.of(context)
                                    .textTheme
                                    .titleLarge
                                    ?.copyWith(
                                      fontWeight: FontWeight.w800,
                                      color: remaining <= 5
                                          ? scheme.error
                                          : null,
                                    ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 20),
            Expanded(
              child: SingleChildScrollView(
                child: AppCard(
                  color: _voiceInterview ? VoiceInterviewTheme.surfaceElevated : null,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (question.stimulusJson != null &&
                          question.stimulusJson!.trim().isNotEmpty)
                        QuestionStimulusView(
                          key: ValueKey('stimulus-$_index'),
                          raw: question.stimulusJson,
                        ),
                      if (question.type == 'true_false' ||
                          question.type == 'fill_blank')
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: (question.type == 'true_false'
                                      ? Theme.of(context).colorScheme.tertiary
                                      : AppTheme.accentPink)
                                  .withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              child: Text(
                                question.type == 'true_false'
                                    ? l10n.questionTypeTrueFalse
                                    : l10n.questionTypeFillBlank,
                                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                                      color: question.type == 'true_false'
                                          ? Theme.of(context).colorScheme.tertiary
                                          : AppTheme.accentPink,
                                      fontWeight: FontWeight.w800,
                                    ),
                              ),
                            ),
                          ),
                        ),
                      Semantics(
                        header: true,
                        child: FillBlankText(
                          text: stem,
                          style: (Theme.of(context).textTheme.titleLarge ?? const TextStyle()).copyWith(
                                fontWeight: FontWeight.w700,
                                color: _voiceInterview
                                    ? VoiceInterviewTheme.questionText
                                    : null,
                                height: 1.35,
                              ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      if (isFillBlank)
                        Semantics(
                          label: l10n.quizOpenAnswerLabel,
                          textField: true,
                          child: TextField(
                            controller: _controllerFor(_index),
                            textCapitalization: TextCapitalization.sentences,
                            textInputAction: TextInputAction.done,
                            onEditingComplete: _dismissKeyboard,
                            onChanged: (v) => _textAnswers[_index] = v,
                            decoration: InputDecoration(
                              labelText: l10n.questionTypeFillBlank,
                              hintText: l10n.quizOpenAnswerLabel,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                          ),
                        )
                      else if (isOpen)
                        _voiceInterview
                            ? InterviewVoiceInputBar(
                                stt: ref.read(whisperSttServiceProvider),
                                persona: persona,
                                darkTheme: true,
                                recordingBlocked: _ttsSpeaking,
                                onTranscript: _setVoiceTranscript,
                                onSpeechMetrics: _setVoiceSpeechMetrics,
                                onRecordingStart: () {
                                  setState(() => _ttsSpeaking = false);
                                  ref.read(interviewTtsServiceProvider).stop();
                                },
                              )
                            : Semantics(
                                label: l10n.quizOpenAnswerLabel,
                                textField: true,
                                child: TextField(
                                  controller: _controllerFor(_index),
                                  maxLines: 8,
                                  minLines: 5,
                                  textCapitalization: TextCapitalization.sentences,
                                  textInputAction: TextInputAction.done,
                                  onEditingComplete: _dismissKeyboard,
                                  onChanged: (v) => _textAnswers[_index] = v,
                                  decoration: InputDecoration(
                                    labelText: l10n.quizOpenAnswerLabel,
                                    hintText: context.l10n.careerShortAnswerHint,
                                    alignLabelWithHint: true,
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                  ),
                                ),
                              )
                      else
                        for (var i = 0; i < options.length; i++) ...[
                          if (i > 0) const SizedBox(height: 10),
                          Builder(
                            builder: (context) {
                              final selected = _selectedIndex == i;
                              final status = context.rivoxColors;
                              final optionColors = [
                                scheme.primary,
                                scheme.tertiary,
                                scheme.secondary,
                                status.success,
                              ];
                              final optionColor = optionColors[i % optionColors.length];
                              final letter = String.fromCharCode(65 + (i % 26));
                              return Semantics(
                                button: true,
                                selected: selected,
                                label: l10n.quizOptionSemanticLabel(i + 1, options[i]),
                                child: Material(
                                  color: selected
                                      ? optionColor.withValues(alpha: 0.16)
                                      : scheme.surfaceContainerHighest.withValues(alpha: 0.7),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                    side: BorderSide(
                                      color: selected
                                          ? optionColor
                                          : optionColor.withValues(alpha: 0.45),
                                      width: selected ? 2 : 1,
                                    ),
                                  ),
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(16),
                                    onTap: () => _selectOption(i),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 14,
                                        vertical: 12,
                                      ),
                                      child: Row(
                                        children: [
                                          Container(
                                            width: 36,
                                            height: 36,
                                            alignment: Alignment.center,
                                            decoration: BoxDecoration(
                                              color: selected
                                                  ? optionColor
                                                  : optionColor.withValues(alpha: 0.16),
                                              shape: BoxShape.circle,
                                            ),
                                            child: Text(
                                              letter,
                                              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                                    color: selected ? Colors.white : optionColor,
                                                    fontWeight: FontWeight.w800,
                                                  ),
                                            ),
                                          ),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: Text(
                                              options[i],
                                              style: Theme.of(context).textTheme.titleMedium,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ],
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (_isMockExam && _flaggedIndices.isNotEmpty) ...[
              SizedBox(
                height: 36,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: sortedFlags.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, i) {
                    final flaggedIndex = sortedFlags[i];
                    final isCurrent = flaggedIndex == _index;
                    return ActionChip(
                      avatar: const Icon(Icons.flag_rounded, size: 16),
                      label: Text('Q${flaggedIndex + 1}'),
                      backgroundColor: isCurrent
                          ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.16)
                          : null,
                      onPressed: () => _goTo(flaggedIndex),
                    );
                  },
                ),
              ),
              const SizedBox(height: 12),
            ],
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 52,
                    child: OutlinedButton(
                      onPressed: _index == 0 ? null : () => _goTo(_index - 1),
                      child: Text(l10n.quizPrevious),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: SizedBox(
                    height: 52,
                    child: FilledButton(
                      onPressed: _submitting
                          ? null
                          : () {
                              if (_index == _questions.length - 1) {
                                _confirmAndSubmit();
                              } else {
                                _goTo(_index + 1);
                              }
                            },
                      child: _submitting
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(strokeWidth: 2.5),
                            )
                          : Text(
                              _index == _questions.length - 1
                                  ? l10n.quizFinish
                                  : l10n.quizNext,
                            ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      ),
      ),
    );
    if (!_voiceInterview) return scaffold;
    return Theme(
      data: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: VoiceInterviewTheme.background,
        colorScheme: ColorScheme.dark(
          primary: accent,
          onSurface: VoiceInterviewTheme.questionText,
          onSurfaceVariant: VoiceInterviewTheme.questionSubtext,
          surface: VoiceInterviewTheme.surface,
        ),
        textTheme: ThemeData.dark().textTheme.apply(
              bodyColor: VoiceInterviewTheme.questionText,
              displayColor: VoiceInterviewTheme.questionText,
            ),
      ),
      child: scaffold,
    );
  }
}

class _ExamCountdownBar extends StatelessWidget {
  const _ExamCountdownBar({required this.remaining, required this.total});

  final int remaining;
  final int total;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final status = context.rivoxColors;
    final minutes = remaining ~/ 60;
    final seconds = (remaining % 60).toString().padLeft(2, '0');
    final urgent = remaining <= 60;
    final ratio = total <= 0 ? 0.0 : remaining / total;
    final barColor = urgent ? scheme.error : status.warning;

    return Column(
      children: [
        Row(
          children: [
            Icon(
              urgent ? Icons.warning_amber_rounded : Icons.timer_outlined,
              size: 18,
              color: barColor,
            ),
            const SizedBox(width: RivoxSpace.sm),
            Expanded(
              child: Text(
                l10n.examMockGlobalTimeLeft(minutes, seconds),
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: barColor,
                    ),
              ),
            ),
            if (urgent)
              RivoxBadge(
                l10n.quizPlayTimerUrgent,
                variant: RivoxBadgeVariant.destructive,
              ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: RivoxRadius.xsAll,
          child: LinearProgressIndicator(
            value: ratio.clamp(0.0, 1.0),
            minHeight: 6,
            backgroundColor: barColor.withValues(alpha: 0.15),
            color: barColor,
          ),
        ),
      ],
    );
  }
}
