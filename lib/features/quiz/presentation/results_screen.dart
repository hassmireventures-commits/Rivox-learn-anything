import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';
import 'package:uuid/uuid.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/constants/quiz_kind.dart';
import '../../../core/locale/app_localizations_ext.dart';
import '../../../core/locale/l10n_helpers.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/providers/ai_platform_providers.dart';
import '../../../data/local/models/document_chunk.dart';
import '../../../data/local/models/question.dart';
import '../../../data/local/models/quiz_session.dart';
import '../../../data/local/repositories/flashcard_repository.dart';
import '../../../data/local/repositories/quiz_repository.dart';
import '../../../data/local/repositories/stats_repository.dart';
import '../../../shared/design_system/design_system.dart';
import '../../../shared/widgets/api_limit_dialog.dart';
import '../../../shared/widgets/async_state_view.dart';
import '../../../shared/widgets/guidance/external_link_confirm_dialog.dart';
import '../../../shared/widgets/report_issue_button.dart';
import '../../../data/remote/ai/fill_blank_stem.dart';
import 'fill_blank_text.dart';
import 'question_stimulus_view.dart';
import '../../../shared/widgets/bottom_native_ad_slot.dart';
import '../../../core/services/gamification/level_snapshot_store.dart';
import '../../../core/services/gamification/topic_best_store.dart';
import '../../../core/services/in_app_review_service.dart';
import '../../../shared/widgets/dashboard/achievement_unlock_listener.dart';
import '../../../shared/widgets/dashboard/xp_earned_chip.dart';
import '../../../shared/widgets/primary_button.dart';
import '../../../shared/widgets/share_card.dart';
import '../../career/presentation/interview_feedback_buttons.dart';
import '../../../core/constants/interview_persona.dart';

class ResultsScreen extends ConsumerStatefulWidget {
  const ResultsScreen({
    super.key,
    required this.quizId,
    this.voiceInterview = false,
    this.interviewPersona,
  });

  final String quizId;
  final bool voiceInterview;
  final String? interviewPersona;

  @override
  ConsumerState<ResultsScreen> createState() => _ResultsScreenState();
}

class _ResultsScreenState extends ConsumerState<ResultsScreen>
    with SingleTickerProviderStateMixin {
  QuizSession? _session;
  List<Question> _questions = [];
  List<QuizSession> _mockTrend = [];
  List<String> _citationLabels = [];
  bool _loading = true;
  Object? _loadError;
  bool _newTopicBest = false;
  DashboardStats? _stats;
  bool _creatingFlashcards = false;
  late AnimationController _controller;
  late Animation<double> _scoreAnimation;
  final _uuid = const Uuid();

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _scoreAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
    );
    _load();
  }

  @override
  void dispose() {
    _controller.dispose();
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
      final questions = await repo.getQuestions(widget.quizId);
      await repo.reconcileStimulusAnswers(questions: questions, session: session);
      List<QuizSession> trend = const [];
      List<String> citationLabels = const [];
      if (session?.quizKind == QuizKind.mock) {
        trend = await repo.getRecentMocks(
          syllabusUuid: session?.syllabusUuid,
          limit: 8,
        );
      }
      if (session?.citationChunkIdsJson != null &&
          session!.citationChunkIdsJson!.isNotEmpty) {
        try {
          final ids = (jsonDecode(session.citationChunkIdsJson!) as List).cast<String>();
          if (ids.isNotEmpty) {
            final chunks = await ref.read(knowledgeRepositoryProvider).chunksForIds(ids);
            citationLabels = chunks
                .map((DocumentChunk c) {
                  final label = c.citationLabel ?? 'Source';
                  if (c.page != null) return '$label (p.${c.page})';
                  return label;
                })
                .toSet()
                .toList();
          }
        } catch (_) {}
      }
      var newBest = false;
      DashboardStats? stats;
      if (session != null && session.completedAt != null) {
        final accuracy = session.accuracy ?? 0;
        newBest = await TopicBestStore.recordBest(topic: session.topic, accuracy: accuracy);
        stats = await ref.read(statsRepositoryProvider).getDashboardStats();
        final leveled = await LevelSnapshotStore.noteLevel(stats.level.level);
        if (leveled && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Level ${stats.level.level} - nice.'),
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      }
      if (!mounted) return;
      setState(() {
        _session = session;
        _questions = questions;
        _mockTrend = trend;
        _citationLabels = citationLabels;
        _newTopicBest = newBest;
        _stats = stats;
        _loading = false;
      });
      _controller.forward();
      if (session != null) {
        await celebrateAchievementsIfAny(ref, context);
        if (!mounted) return;
        var pathCompleted = false;
        if (session.pathId != null && session.pathId!.isNotEmpty) {
          try {
            final path = await ref.read(learnerRepositoryProvider).getPath(session.pathId!);
            pathCompleted = path?.status == 'completed';
          } catch (_) {}
        }
        await InAppReviewService.instance.maybeRequestForQuizCompletion(
          accuracy: session.accuracy,
          questionCount: session.questionCount,
          isCompleted: session.completedAt != null,
          quizKind: session.quizKind,
          currentStreak: stats?.currentStreak ?? 0,
          activeToday: stats?.activeToday ?? false,
          isPathCompleted: pathCompleted,
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loadError = e;
        _loading = false;
      });
    }
  }

  Future<void> _share() async {
    final l10n = context.l10n;
    final s = _session;
    if (s == null) return;
    final topicEnc = Uri.encodeComponent(s.topic);
    final deepLink =
        '${AppConstants.deepLinkScheme}://quiz/create?topic=$topicEnc'
        '&difficulty=${Uri.encodeComponent(s.difficulty)}'
        '&count=${s.questionCount}'
        '&type=${Uri.encodeComponent(s.questionType)}';
    final text = '${l10n.resultsShareText(
      s.correctCount ?? 0,
      s.questionCount,
      (s.accuracy ?? 0).toStringAsFixed(0),
      s.topic,
    )}\n\n${l10n.resultsShareChallengeCta}\n$deepLink\n\n${l10n.resultsShareGetApp}\n${AppConstants.playStoreUrl}';
    await SharePlus.instance.share(ShareParams(text: text));
  }

  Future<void> _shareAsImage() async {
    final l10n = context.l10n;
    final s = _session;
    if (s == null) return;
    final accuracy = (s.accuracy ?? 0).round();
    final date = s.completedAt ?? s.startedAt;
    await shareCardAsImage(
      ShareCard(
        eyebrow: l10n.shareCardQuizEyebrow,
        title: s.topic,
        statValue: '${s.correctCount ?? 0}/${s.questionCount}',
        statLabel: l10n.shareCardCorrectLabel,
        metaLine: '$accuracy% · ${date.day}/${date.month}/${date.year}',
        footerLine: AppConstants.playStoreUrl,
        icon: Icons.emoji_events_rounded,
      ),
      fileNamePrefix: 'rivox_quiz_result',
      shareText:
          '${l10n.resultsShareText(s.correctCount ?? 0, s.questionCount, accuracy.toString(), s.topic)}\n'
          '${AppConstants.playStoreUrl}',
    );
  }

  List<Question> get _wrongQuestions =>
      _questions.where((q) => q.isCorrect == false).toList();

  Future<void> _reviewMistakesAsFlashcards() async {
    final wrong = _wrongQuestions;
    if (wrong.isEmpty || _creatingFlashcards) return;
    setState(() => _creatingFlashcards = true);
    try {
      final profile = await ref.read(learnerRepositoryProvider).getOrCreateProfile();
      final cards = wrong
          .map(
            (q) => FlashcardRepository.fromWrongQuestion(
              q,
              goalMode: profile.goalMode,
              uuid: _uuid.v4(),
            ),
          )
          .toList();
      await ref.read(flashcardRepositoryProvider).addCards(cards);
      ref.invalidate(flashcardsDueCountProvider(profile.goalMode));
      if (!mounted) return;
      context.push('/flashcards?goal=${profile.goalMode}');
    } finally {
      if (mounted) setState(() => _creatingFlashcards = false);
    }
  }

  Future<void> _reportQuiz(QuizSession session, String note) async {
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

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final status = context.rivoxColors;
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
    final session = _session;
    if (session == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(child: Text(l10n.resultsNotFound)),
      );
    }

    final accuracy = session.accuracy ?? 0;
    final passMark = session.passPercent ?? 60;
    final isMock = session.quizKind == QuizKind.mock;
    final passedMock = accuracy >= passMark;
    final passedModule = accuracy >= 60;
    final isModule = session.quizKind == QuizKind.module;
    final isMultiplayer = session.quizKind == QuizKind.multiplayer || session.source == 'multiplayer';
    final persona = InterviewPersona.fromId(widget.interviewPersona);
    final voiceResults = widget.voiceInterview && session.quizKind == QuizKind.interview;
    final pathId = session.pathId;
    final moduleIndex = session.moduleIndex;
    final showBottomBanner =
        !voiceResults && quizKindShowsAds(session.quizKind);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.resultsTitle),
        actions: [
          ReportIssueButton(onSubmit: (note) => _reportQuiz(session, note)),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
        children: [
          if (voiceResults) ...[
            GlassSurfaceCard(
              featured: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        persona == InterviewPersona.hr
                            ? Icons.groups_rounded
                            : Icons.memory_rounded,
                        color: persona == InterviewPersona.hr
                            ? theme.colorScheme.tertiary
                            : theme.colorScheme.primary,
                        size: 20,
                      ),
                      const SizedBox(width: RivoxSpace.sm),
                      Expanded(
                        child: Text(
                          persona == InterviewPersona.hr
                              ? l10n.voiceInterviewResultsHrTitle
                              : l10n.voiceInterviewResultsTechTitle,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: persona == InterviewPersona.hr
                                ? theme.colorScheme.tertiary
                                : theme.colorScheme.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: RivoxSpace.xs + 2),
                  Text(
                    l10n.voiceInterviewResultsSubtitle(accuracy.round()),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            if (session.avgWordsPerMinute != null) ...[
              AppCard(
                child: Row(
                  children: [
                    Icon(Icons.speed_rounded, color: theme.colorScheme.primary),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.resultsSpeechDeliveryTitle,
                            style: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${l10n.resultsSpeechPace(session.avgWordsPerMinute!.round())} · '
                            '${l10n.resultsSpeechFillerWords(session.totalFillerWords ?? 0)}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],
          ],
          AppCard(
            child: Column(
              children: [
                AnimatedBuilder(
                  animation: _scoreAnimation,
                  builder: (context, _) {
                    final value = (accuracy * _scoreAnimation.value).round();
                    return Text(
                      l10n.resultsAccuracyDisplay(value.toString()),
                      style: Theme.of(context).textTheme.displayMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: isMock
                                ? (passedMock ? status.success : status.warning)
                                : scheme.primary,
                          ),
                    );
                  },
                ),
                if (isMock) ...[
                  const SizedBox(height: 8),
                  Text(
                    passedMock
                        ? l10n.examMockPassed(accuracy.round(), passMark)
                        : l10n.examMockFailed(accuracy.round(), passMark),
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: passedMock ? status.success : status.warning,
                        ),
                    textAlign: TextAlign.center,
                  ),
                  if (session.attemptNumber != null)
                    Text(l10n.examMockAttemptLabel(session.attemptNumber!)),
                ],
                const SizedBox(height: 12),
                Center(child: XpEarnedChip(session: session, stats: _stats)),
                if (_newTopicBest) ...[
                  const SizedBox(height: 8),
                  Text(
                    'Best score you\'ve posted on this topic.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: status.success,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ],
                const SizedBox(height: 8),
                Text(
                  session.topic,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.resultsMeta(
                    L10nHelpers.difficultyLabel(l10n, session.difficulty),
                    session.questionCount,
                  ),
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
          if (isMock && _mockTrend.length > 1) ...[
            const SizedBox(height: 16),
            Text(
              l10n.examMockTrendTitle,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 10),
            AppCard(
              child: SizedBox(
                height: 120,
                child: _MockTrendChart(attempts: _mockTrend.reversed.toList()),
              ),
            ),
          ],
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _MiniStat(
                  label: l10n.resultsCorrect,
                  value: '${session.correctCount ?? 0}',
                  color: status.success,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _MiniStat(
                  label: l10n.resultsWrong,
                  value: '${session.wrongCount ?? 0}',
                  color: scheme.error,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _MiniStat(
                  label: l10n.resultsTime,
                  value: _formatTime(l10n, session.timeTakenSeconds ?? 0),
                  color: scheme.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _MiniStat(
                  label: l10n.statAccuracy,
                  value: l10n.resultsAccuracyDisplay(accuracy.toStringAsFixed(0)),
                  color: status.warning,
                ),
              ),
            ],
          ),
          if (_citationLabels.isNotEmpty) ...[
            const SizedBox(height: 16),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.resultsGroundedInLibrary,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 8),
                  ..._citationLabels.map(
                    (label) => Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Row(
                        children: [
                          Icon(
                            Icons.menu_book_outlined,
                            size: 16,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          const SizedBox(width: 8),
                          Expanded(child: Text(l10n.resultsSourceCitation(label))),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 24),
          Text(
            l10n.resultsExplanations,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          ..._questions.asMap().entries.map((entry) {
            final i = entry.key;
            final q = entry.value;
            final rawOptions = (jsonDecode(q.optionsJson) as List).cast<String>();
            final stem = q.type == 'fill_blank'
                ? FillBlankStem.place(
                    q.text,
                    answer: q.correctIndex >= 0 && q.correctIndex < rawOptions.length
                        ? rawOptions[q.correctIndex]
                        : null,
                  )
                : q.text;
            final isFillBlank = q.type == 'fill_blank';
            final isOpen = q.type == 'short_answer' ||
                q.type == 'behavioral' ||
                (rawOptions.length == 1 && rawOptions.first == '__open__');
            final options = isOpen
                ? rawOptions
                : QuizRepository.ensureMinChoiceOptions(rawOptions);
            final selected = int.tryParse(q.userAnswer ?? '');
            final yourAnswer = () {
              if (isOpen || isFillBlank) {
                final ans = (q.userAnswer ?? '').trim();
                return ans.isEmpty ? l10n.resultsNoAnswer : ans;
              }
              return selected != null &&
                      selected >= 0 &&
                      selected < options.length
                  ? options[selected]
                  : l10n.resultsNoAnswer;
            }();
            final unanswered = yourAnswer == l10n.resultsNoAnswer;
            final correct = q.isCorrect == true;
            final answerColor = unanswered
                ? scheme.onSurfaceVariant
                : correct
                    ? status.success
                    : scheme.error;
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: AppCard(
                padding: EdgeInsets.zero,
                child: ExpansionTile(
                  leading: Icon(
                    unanswered
                        ? Icons.remove_circle_outline_rounded
                        : correct
                            ? Icons.check_circle_rounded
                            : Icons.cancel_rounded,
                    color: answerColor,
                  ),
                  title: Text(
                    l10n.resultsQuestionTitle(i + 1, stem),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  children: [
                    if (q.stimulusJson != null && q.stimulusJson!.trim().isNotEmpty)
                      QuestionStimulusView(
                        key: ValueKey('result-stimulus-$i'),
                        raw: q.stimulusJson,
                      ),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: FillBlankText(
                        text: stem,
                        style: (Theme.of(context).textTheme.bodyMedium ?? const TextStyle()).copyWith(
                              height: 1.35,
                            ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        l10n.resultsYourAnswer(yourAnswer),
                        style: TextStyle(
                          color: answerColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    if (q.aiScore != null) ...[
                      const SizedBox(height: 6),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          l10n.careerAiScoreLabel((q.aiScore! * 100).round()),
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: (q.aiScore ?? 0) >= 0.6
                                ? status.success
                                : status.warning,
                          ),
                        ),
                      ),
                    ],
                    if (!(q.type == 'short_answer' || q.type == 'behavioral'))
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          l10n.resultsCorrectAnswer(
                            q.correctIndex >= 0 && q.correctIndex < options.length
                                ? options[q.correctIndex]
                                : l10n.resultsNoAnswer,
                          ),
                        ),
                      ),
                    if (q.explanation != null && q.explanation!.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(q.explanation!),
                      ),
                    ],
                    if (q.referencesJson != null &&
                        q.referencesJson!.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          l10n.resultsAnswerReferences,
                          style: Theme.of(context).textTheme.labelLarge,
                        ),
                      ),
                      ..._parseReferences(q.referencesJson!).map((item) {
                        final rawUrl = item['url'] ?? '';
                        final uri = rawUrl.isNotEmpty ? Uri.tryParse(rawUrl) : null;
                        final validWebUri = uri != null &&
                            (uri.scheme == 'https' || uri.scheme == 'http') &&
                            uri.host.isNotEmpty;
                        final label = item['title']!.isNotEmpty ? item['title']! : rawUrl;
                        if (!validWebUri) {
                          return Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              rawUrl.isNotEmpty ? '- $label ($rawUrl)' : '- $label',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          );
                        }
                        return Align(
                          alignment: Alignment.centerLeft,
                          child: InkWell(
                            onTap: () => confirmAndLaunchExternalUrl(
                              context,
                              providerName: uri.host,
                              url: uri,
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 6),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.open_in_new_rounded,
                                    size: 14,
                                    color: scheme.primary,
                                  ),
                                  const SizedBox(width: 6),
                                  Flexible(
                                    child: Text(
                                      label,
                                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                            color: scheme.primary,
                                            decoration: TextDecoration.underline,
                                          ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }),
                    ],
                  ],
                ),
              ),
            );
          }),
          const SizedBox(height: 16),
          PrimaryButton(
            label: l10n.commonGoHome,
            icon: Icons.home_rounded,
            onPressed: () => context.go('/dashboard'),
          ),
          if (voiceResults) ...[
            const SizedBox(height: 20),
            InterviewFeedbackButtons(
              quizId: widget.quizId,
              personaId: widget.interviewPersona,
            ),
          ],
          const SizedBox(height: 10),
          if (isModule && pathId != null) ...[
            if (passedModule)
              PrimaryButton(
                label: l10n.resultsNextModule,
                icon: Icons.arrow_forward_rounded,
                onPressed: () {
                  final next = (moduleIndex ?? 0) + 1;
                  context.push('/paths/$pathId?module=$next');
                },
              )
            else
              PrimaryButton(
                label: l10n.resultsRetryModuleQuiz,
                icon: Icons.refresh_rounded,
                onPressed: () => context.push('/paths/$pathId?module=${moduleIndex ?? 0}'),
              ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: () => context.push('/paths/$pathId?module=${moduleIndex ?? 0}'),
              icon: const Icon(Icons.menu_book_rounded),
              label: Text(passedModule ? l10n.resultsReviewPath : l10n.resultsBackToModuleStudy),
            ),
          ] else if (!isMultiplayer) ...[
            OutlinedButton.icon(
              onPressed: () => context.push(
                isMock
                    ? '/exam/mock/create'
                    : session.quizKind == QuizKind.interview
                        ? (voiceResults
                            ? '/career/voice-interview'
                            : '/career/drill/create')
                        : '/quiz/create',
              ),
              icon: const Icon(Icons.refresh_rounded),
              label: Text(
                isMock
                    ? l10n.examMockRetake
                    : session.quizKind == QuizKind.interview
                        ? l10n.careerDrillRetake
                        : l10n.resultsNewQuickQuiz,
              ),
            ),
          ],
          if (_wrongQuestions.isNotEmpty) ...[
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: _creatingFlashcards ? null : _reviewMistakesAsFlashcards,
              icon: _creatingFlashcards
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.style_rounded),
              label: Text(
                l10n.resultsReviewMistakesAsFlashcards(_wrongQuestions.length),
              ),
            ),
          ],
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: _share,
            icon: const Icon(Icons.share_rounded),
            label: Text(l10n.resultsShareScore),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: _shareAsImage,
            icon: const Icon(Icons.image_rounded),
            label: Text(l10n.shareAsImageButton),
          ),
          if (showBottomBanner) ...[
            const SizedBox(height: 8),
            ScrollableNativeAdSlot(slotId: 'results_${widget.quizId}'),
          ],
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  String _formatTime(dynamic l10n, int seconds) {
    final m = seconds ~/ 60;
    final s = seconds % 60;
    return l10n.resultsTimeFormat(m, s);
  }

  List<Map<String, String>> _parseReferences(String raw) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      final out = <Map<String, String>>[];
      for (final item in decoded) {
        if (item is! Map) continue;
        out.add({
          'title': item['title']?.toString() ?? '',
          'url': item['url']?.toString() ?? '',
        });
      }
      return out;
    } catch (_) {
      return const [];
    }
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({required this.label, required this.value, required this.color});

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        children: [
          Text(
            value,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: color,
                ),
          ),
          Text(label),
        ],
      ),
    );
  }
}

class _MockTrendChart extends StatelessWidget {
  const _MockTrendChart({required this.attempts});

  final List<QuizSession> attempts;

  @override
  Widget build(BuildContext context) {
    if (attempts.isEmpty) return const SizedBox.shrink();
    final maxY = 100.0;
    return CustomPaint(
      painter: _TrendPainter(
        values: attempts
            .map((a) => (a.scorePercent ?? a.accuracy ?? 0).toDouble())
            .toList(),
        maxY: maxY,
        color: context.rivoxColors.warning,
      ),
      child: const SizedBox.expand(),
    );
  }
}

class _TrendPainter extends CustomPainter {
  _TrendPainter({
    required this.values,
    required this.maxY,
    required this.color,
  });

  final List<double> values;
  final double maxY;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;
    final paint = Paint()
      ..color = color
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final fill = Paint()
      ..color = color.withValues(alpha: 0.12)
      ..style = PaintingStyle.fill;
    final path = Path();
    final fillPath = Path();
    for (var i = 0; i < values.length; i++) {
      final x = values.length == 1
          ? size.width / 2
          : i * size.width / (values.length - 1);
      final y = size.height - (values[i].clamp(0, maxY) / maxY) * size.height;
      if (i == 0) {
        path.moveTo(x, y);
        fillPath.moveTo(x, size.height);
        fillPath.lineTo(x, y);
      } else {
        path.lineTo(x, y);
        fillPath.lineTo(x, y);
      }
    }
    fillPath.lineTo(size.width, size.height);
    fillPath.close();
    canvas.drawPath(fillPath, fill);
    canvas.drawPath(path, paint);
    final dot = Paint()..color = color;
    for (var i = 0; i < values.length; i++) {
      final x = values.length == 1
          ? size.width / 2
          : i * size.width / (values.length - 1);
      final y = size.height - (values[i].clamp(0, maxY) / maxY) * size.height;
      canvas.drawCircle(Offset(x, y), 4, dot);
    }
  }

  @override
  bool shouldRepaint(covariant _TrendPainter oldDelegate) =>
      oldDelegate.values != values;
}
