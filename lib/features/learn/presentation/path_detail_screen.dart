import 'dart:io';

import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/network/network_service.dart';
import '../../../core/services/generation_job_service.dart';
import '../../../core/services/in_app_review_service.dart';
import '../../../core/services/learning_context.dart';
import '../../../core/services/module_notes_cache.dart';
import '../../../core/services/rivox_pack_service.dart';
import '../../../core/services/study_session_tracker.dart';
import '../../../core/services/youtube_reject_store.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/official_learning_domains.dart';
import '../../../core/constants/quiz_kind.dart';
import '../../../core/layout/responsive_layout.dart';
import '../../../core/locale/app_localizations_ext.dart';
import '../../../core/locale/l10n_helpers.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/theme/rivox_tokens.dart';
import '../../../data/local/models/learning_path.dart';
import '../../../data/local/path_steps_storage.dart';
import '../../../data/local/repositories/learner_repository.dart';
import '../../../data/remote/ai/models/learning_pattern_context.dart';
import '../../../data/remote/ai/youtube_transcript_fetcher.dart';
import '../../../shared/widgets/api_limit_dialog.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/async_state_view.dart';
import '../../../shared/widgets/generation_overlay.dart';
import '../../../shared/widgets/in_app_youtube_player.dart';
import '../../../shared/widgets/primary_button.dart';
import '../../../shared/widgets/report_issue_button.dart';
import '../../../shared/widgets/share_card.dart';
import 'path_map_view.dart';
import 'resource_webview_args.dart';

class PathDetailScreen extends ConsumerStatefulWidget {
  const PathDetailScreen({super.key, required this.pathId});

  final String pathId;

  @override
  ConsumerState<PathDetailScreen> createState() => _PathDetailScreenState();
}

class _PathDetailScreenState extends ConsumerState<PathDetailScreen> {
  final Set<int> _expanded = {};
  final Map<int, bool> _videoErrors = {};
  final Map<int, String> _playingVideoIds = {};
  final Map<int, ModuleNotesCacheEntry> _cachedNotes = {};
  int? _activeVideoIndex;
  bool _summarizing = false;
  int? _summarizingIndex;
  late Future<LearningPath?> _pathFuture;
  Future<List<PathStepData>>? _stepsFuture;
  bool _sharingPack = false;
  bool _showMapView = false;
  bool _reviewPromptChecked = false;

  @override
  void initState() {
    super.initState();
    _pathFuture = ref.read(learnerRepositoryProvider).getPath(widget.pathId);
    StudySessionTracker.instance.beginStudy();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final module = GoRouterState.of(context).uri.queryParameters['module'];
      final index = int.tryParse(module ?? '');
      if (index != null && mounted) {
        setState(() => _expanded.add(index));
      }
    });
  }

  void _refreshPath() {
    setState(() {
      _pathFuture = ref.read(learnerRepositoryProvider).getPath(widget.pathId);
      _stepsFuture = null;
      _reviewPromptChecked = false;
    });
  }

  Future<void> _shareAsImage(LearningPath path, List<PathStepData> steps) async {
    final l10n = context.l10n;
    final total = steps.length;
    final completed = total == 0 ? 0 : path.currentIndex.clamp(0, total);
    final percent = total == 0 ? 0 : ((completed / total) * 100).round();
    await shareCardAsImage(
      ShareCard(
        eyebrow: l10n.shareCardPathEyebrow,
        title: path.title,
        statValue: '$percent%',
        statLabel: l10n.shareCardCompleteLabel,
        metaLine: '$completed/$total modules',
        footerLine: AppConstants.playStoreUrl,
        icon: Icons.route_rounded,
      ),
      fileNamePrefix: 'rivox_path_progress',
      shareText:
          'Studying "${path.title}" ($completed/$total modules) on ${AppConstants.appName}.\n'
          '${AppConstants.playStoreUrl}',
    );
  }

  Future<void> _shareCompletion(LearningPath path, List<PathStepData> steps) async {
    var streak = 0;
    try {
      final stats = await ref.read(statsRepositoryProvider).getDashboardStats();
      streak = stats.currentStreak;
    } catch (_) {}
    if (!mounted) return;
    final total = steps.length;
    await shareCardAsImage(
      buildPathCompletionShareCard(
        pathTitle: path.title,
        moduleCount: total,
        currentStreak: streak,
      ),
      fileNamePrefix: 'rivox_path_complete',
      shareText: buildPathCompletionShareText(
        pathTitle: path.title,
        moduleCount: total,
      ),
    );
  }

  Future<void> _shareAsPack(LearningPath path) async {
    if (_sharingPack) return;
    final l10n = context.l10n;
    setState(() => _sharingPack = true);
    try {
      final rawSteps = await PathStepsStorage.instance.loadSteps(path.uuid);
      final topics = ref.read(learnerRepositoryProvider).pathTopics(path);
      final pin = generateSharePin();
      final packJson = await buildLearningPathPack(
        pin: pin,
        title: path.title,
        topics: topics,
        steps: rawSteps,
      );
      final dir = await getTemporaryDirectory();
      final safeName = path.title.replaceAll(RegExp(r'[^A-Za-z0-9]+'), '_').toLowerCase();
      final file = File('${dir.path}/${safeName}_${DateTime.now().millisecondsSinceEpoch}.rivox');
      await file.writeAsString(packJson);
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(l10n.rivoxSharePinTitle),
          content: Text(l10n.rivoxSharePinBody(pin)),
          actions: [
            FilledButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(l10n.rivoxShareFileButton),
            ),
          ],
        ),
      );
      await SharePlus.instance.share(ShareParams(files: [XFile(file.path)]));
    } finally {
      if (mounted) setState(() => _sharingPack = false);
    }
  }

  @override
  void dispose() {
    _activeVideoIndex = null;
    StudySessionTracker.instance.endStudy();
    super.dispose();
  }

  Future<void> _practiceModule(PathStepData step, int index, int total) async {
    final job = ref.read(generationJobServiceProvider);
    if (job.isBusy) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.generationJobInProgress)),
      );
      return;
    }

    try {
      await NetworkService.instance.ensureConnected();
      final weak = await ref.read(learnerRepositoryProvider).weakTopics(limit: 3);
      final node = await ref.read(learnerRepositoryProvider).allTopics();
      final match = node.where((n) => n.topic.toLowerCase() == step.title.toLowerCase()).firstOrNull;
      final accuracy = match != null && match.attempts > 0 ? match.correctCount / match.attempts : null;

      await job.startQuiz(
        topic: step.title,
        questionCount: 20,
        difficulty: step.difficulty,
        quizKind: QuizKind.module,
        pathId: widget.pathId,
        moduleIndex: index,
        learningPattern: LearningPatternContext(
          moduleTitle: step.title,
          pathPosition: index,
          pathLength: total,
          priorAccuracy: accuracy,
          weakSubtopics: weak.map((e) => e.topic).toList(),
        ),
      );
      if (!mounted) return;
      final latest = ref.read(generationJobServiceProvider);
      final route = latest.successRoute;
      if (route != null && !latest.userCancelled && latest.uiAttached) {
        context.push(route).then((_) {
          if (mounted) _refreshPath();
        });
      }
    } catch (e) {
      if (mounted) {
        await WidgetsBinding.instance.endOfFrame;
        if (mounted) await showAppErrorDialog(context, e);
      }
    }
  }

  Future<void> _quizFromVideo(PathStepData step, int index) async {
    final job = ref.read(generationJobServiceProvider);
    if (job.isBusy) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.generationJobInProgress)),
      );
      return;
    }
    final videoId = _playingVideoIds[index] ?? step.youtubeVideoId;
    var source = 'Video title: ${step.title}';
    if (videoId != null && videoId.isNotEmpty) {
      final transcript = await YoutubeTranscriptFetcher.fetchTranscript(videoId);
      if (transcript.trim().isNotEmpty) {
        source = 'Video title: ${step.title}\nTranscript:\n$transcript';
      }
    }
    if (!mounted) return;
    try {
      await job.startQuiz(
        topic: step.title,
        questionCount: 10,
        difficulty: step.difficulty,
        quizKind: QuizKind.module,
        pathId: widget.pathId,
        moduleIndex: index,
        groundingText: source,
      );
      if (!mounted) return;
      final route = ref.read(generationJobServiceProvider).successRoute;
      if (route != null) {
        context.push(route).then((_) {
          if (mounted) _refreshPath();
        });
      }
    } catch (e) {
      if (mounted) await showAppErrorDialog(context, e);
    }
  }

  Future<void> _reportModule(PathStepData step, int index, String note) async {
    final lower = note.toLowerCase();
    final aboutVideo = lower.contains('video') || lower.contains('youtube');
    final aboutQuiz = lower.contains('quiz') || lower.contains('question');
    if (aboutVideo) {
      final id = _playingVideoIds[index] ?? step.youtubeVideoId;
      if (id != null && id.isNotEmpty) {
        await YoutubeRejectStore.reject(id, reason: 'learner_flagged');
      }
      if (mounted) {
        setState(() {
          _videoErrors[index] = true;
          _playingVideoIds.remove(index);
        });
      }
    }
    if (aboutQuiz) {
      await startCorrectedQuiz(
        ref,
        topic: step.title,
        note: note,
        quizKind: QuizKind.module,
        pathId: widget.pathId,
        moduleIndex: index,
      );
      if (!mounted) return;
      final route = ref.read(generationJobServiceProvider).successRoute;
      if (route != null) context.push(route);
      return;
    }
    await _summarizeModule(step, index, regenerate: true, learnerNote: note);
  }

  void _cancelGeneration() {
    ref.read(generationJobServiceProvider).cancel();
  }

  void _continueInBackground() {
    final job = ref.read(generationJobServiceProvider);
    if (!job.isBusy || job.kind != GenerationJobKind.quiz) return;
    job.continueInBackground();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(context.l10n.generationRunningInBackground)),
    );
    if (context.canPop()) {
      context.pop();
    }
  }

  void _markVideoError(int index, {String? videoId}) {
    if (_videoErrors[index] == true) return;
    if (videoId != null && videoId.isNotEmpty) {
      YoutubeRejectStore.reject(videoId, reason: 'playback_error');
    }
    setState(() {
      _videoErrors[index] = true;
      _playingVideoIds.remove(index);
      if (_activeVideoIndex == index) {
        _activeVideoIndex = null;
      }
    });
  }

  Future<void> _summarizeModule(
    PathStepData step,
    int index, {
    bool regenerate = false,
    String? learnerNote,
  }) async {
    if (!regenerate) {
      final mem = _cachedNotes[index];
      if (mem != null && mem.notes.isNotEmpty) {
        await _showNotesSheet(mem, step: step, index: index);
        return;
      }
      final disk = await ModuleNotesCache.load(widget.pathId, index);
      if (disk != null && mounted) {
        setState(() => _cachedNotes[index] = disk);
        await _showNotesSheet(disk, step: step, index: index);
        return;
      }
    }
    if (_summarizing) return;
    setState(() {
      _summarizing = true;
      _summarizingIndex = index;
    });
    try {
      await NetworkService.instance.ensureConnected();
      final result = await ref.read(learningOrchestratorProvider).summarizeModule(
            moduleTitle: step.title,
            moduleSummary: step.summary,
            youtubeVideoId: _playingVideoIds[index] ?? step.youtubeVideoId,
            resources: step.resources,
            learnerNote: learnerNote,
            pathId: widget.pathId,
          );
      if (!mounted) return;
      final entry = ModuleNotesCacheEntry(
        notes: result.notes,
        usedTranscript: result.usedTranscript,
      );
      await ModuleNotesCache.save(widget.pathId, index, entry);
      setState(() => _cachedNotes[index] = entry);
      await _showNotesSheet(entry, step: step, index: index);
    } catch (e) {
      if (!mounted) return;
      await showAppErrorDialog(context, e);
    } finally {
      if (mounted) {
        setState(() {
          _summarizing = false;
          _summarizingIndex = null;
        });
      }
    }
  }

  Future<void> _showNotesSheet(
    ModuleNotesCacheEntry entry, {
    required PathStepData step,
    required int index,
  }) async {
    final l10n = context.l10n;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) {
        final sheetTheme = Theme.of(ctx);
        return SafeArea(
          child: Padding(
            padding: EdgeInsets.only(
              left: 20,
              right: 20,
              bottom: MediaQuery.viewInsetsOf(ctx).bottom + 20,
              top: 8,
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.sizeOf(ctx).height * 0.75,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l10n.moduleSummaryTitle,
                    style: sheetTheme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: Markdown(
                      data: entry.notes,
                      selectable: true,
                      styleSheet: MarkdownStyleSheet.fromTheme(sheetTheme).copyWith(
                        h1: sheetTheme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        h2: sheetTheme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                        h3: sheetTheme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                        p: sheetTheme.textTheme.bodyMedium,
                        code: sheetTheme.textTheme.bodySmall?.copyWith(
                          fontFamily: 'monospace',
                          backgroundColor: sheetTheme.colorScheme.surfaceContainerHighest,
                        ),
                        codeblockDecoration: BoxDecoration(
                          color: sheetTheme.colorScheme.surfaceContainerHighest,
                          borderRadius: RivoxRadius.mdAll,
                        ),
                        blockquoteDecoration: BoxDecoration(
                          border: BorderDirectional(
                            start: BorderSide(color: Theme.of(context).colorScheme.primary, width: 3),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    entry.usedTranscript
                        ? l10n.moduleNotesFromTranscriptFooter
                        : l10n.moduleNotesNoTranscriptFooter,
                    style: sheetTheme.textTheme.bodySmall?.copyWith(
                      color: sheetTheme.colorScheme.onSurfaceVariant,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.pop(ctx);
                        _summarizeModule(step, index, regenerate: true);
                      },
                      icon: const Icon(Icons.refresh_rounded, size: 20),
                      label: Text(l10n.moduleNotesRegenerate),
                    ),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: Text(l10n.commonDismiss),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final layout = responsiveLayoutOf(context);
    final genJob = ref.watch(generationJobServiceProvider);
    final quizJobRunning =
        genJob.isRunning && genJob.kind == GenerationJobKind.quiz;
    final showOverlay = quizJobRunning && genJob.uiAttached;
    final showStrip = quizJobRunning && !genJob.uiAttached;

    ref.listen<int>(learningDataEpochProvider, (prev, next) {
      if (prev != next) _refreshPath();
    });

    ref.listen<GenerationJobService>(generationJobServiceProvider, (prev, next) {
      if (!mounted) return;
      if (prev?.isRunning == true &&
          !next.isRunning &&
          next.kind == GenerationJobKind.quiz &&
          !next.uiAttached &&
          !next.userCancelled &&
          next.successRoute != null) {
        context.push(next.successRoute!).then((_) {
          if (mounted) _refreshPath();
        });
      }
    });

    return FutureBuilder(
      future: _pathFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return Scaffold(
            body: Center(
              child: CircularProgressIndicator(
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
          );
        }
        if (snapshot.hasError) {
          return Scaffold(
            appBar: AppBar(),
            body: AsyncStateView(
              loading: false,
              error: snapshot.error,
              onRetry: _refreshPath,
              child: const SizedBox.shrink(),
            ),
          );
        }
        final path = snapshot.data;
        if (path == null) {
          return Scaffold(
            appBar: AppBar(),
            body: Center(child: Text(l10n.pathNotFound)),
          );
        }
        final repo = ref.read(learnerRepositoryProvider);
        final stepsFuture = _stepsFuture ??= repo.pathStepsAsync(path);
        return FutureBuilder(
          future: stepsFuture,
          builder: (context, stepsSnapshot) {
            if (stepsSnapshot.connectionState != ConnectionState.done &&
                stepsSnapshot.data == null) {
              return Scaffold(
                appBar: AppBar(title: Text(path.title)),
                body: const Center(
                  child: CircularProgressIndicator(),
                ),
              );
            }
            if (stepsSnapshot.hasError && stepsSnapshot.data == null) {
              return Scaffold(
                appBar: AppBar(title: Text(path.title)),
                body: AsyncStateView(
                  loading: false,
                  error: stepsSnapshot.error,
                  onRetry: _refreshPath,
                  child: const SizedBox.shrink(),
                ),
              );
            }
            final steps = stepsSnapshot.data ?? repo.pathSteps(path);
            if (path.status == 'completed' && !_reviewPromptChecked) {
              _reviewPromptChecked = true;
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted) {
                  InAppReviewService.instance.maybeRequestForPathCompletion(
                    isPathCompleted: true,
                  );
                }
              });
            }

            return Stack(
              children: [
                Scaffold(
                  appBar: AppBar(
                    title: Text(path.title),
                    actions: [
                      IconButton(
                        tooltip: _showMapView ? l10n.pathListViewButton : l10n.pathMapViewButton,
                        icon: Icon(_showMapView ? Icons.view_list_rounded : Icons.route_rounded),
                        onPressed: () => setState(() => _showMapView = !_showMapView),
                      ),
                      PopupMenuButton<String>(
                        tooltip: l10n.rivoxShareModuleButton,
                        enabled: !_sharingPack,
                        icon: _sharingPack
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Icon(Icons.ios_share_rounded),
                        onSelected: (value) {
                          if (value == 'image') {
                            if (path.status == 'completed') {
                              _shareCompletion(path, steps);
                            } else {
                              _shareAsImage(path, steps);
                            }
                          } else {
                            _shareAsPack(path);
                          }
                        },
                        itemBuilder: (context) => [
                          PopupMenuItem(
                            value: 'pack',
                            child: Text(l10n.rivoxShareModuleButton),
                          ),
                          PopupMenuItem(
                            value: 'image',
                            child: Text(l10n.shareAsImageButton),
                          ),
                        ],
                      ),
                    ],
                  ),
                  body: _showMapView
                      ? PathMapView(
                          steps: steps,
                          currentIndex: path.currentIndex,
                          isModuleUnlocked: (index) => repo.isModuleUnlocked(path, index),
                          onTapModule: (index) => setState(() {
                            _showMapView = false;
                            _expanded.add(index);
                          }),
                        )
                      : ListView(
                    physics: showOverlay
                        ? const NeverScrollableScrollPhysics()
                        : const AlwaysScrollableScrollPhysics(),
                    padding: layout.pagePadding,
                    children: [
                      if (showStrip) ...[
                        AppCard(
                          child: Row(
                            children: [
                              const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  l10n.generationInProgressStrip,
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                              ),
                              if (genJob.successRoute != null)
                                TextButton(
                                  onPressed: () => context
                                      .push(genJob.successRoute!)
                                      .then((_) {
                                    if (mounted) _refreshPath();
                                  }),
                                  child: Text(l10n.generationOpenWhenReady),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],
                      AppCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.pathProgressHeader(
                                path.currentIndex,
                                steps.length,
                                '',
                              ),
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                            ),
                            const SizedBox(height: 8),
                            LinearProgressIndicator(
                              value: steps.isEmpty ? 0 : path.currentIndex / steps.length,
                              backgroundColor:
                                  Theme.of(context).colorScheme.surfaceContainerHighest,
                              borderRadius: RivoxRadius.xsAll,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              l10n.learnModulesProgress(path.currentIndex, steps.length),
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                                  ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: layout.sectionGap),
                      if (path.status == 'completed') ...[
                        AppCard(
                          color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.08),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.pathCompletedGenerateAnotherTitle,
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                l10n.pathCompletedGenerateAnotherBody,
                                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                                    ),
                              ),
                              const SizedBox(height: 14),
                              PrimaryButton(
                                label: 'Share completion',
                                icon: Icons.ios_share_rounded,
                                onPressed: () => _shareCompletion(path, steps),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'A practice record. It is not a certificate.',
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                                    ),
                              ),
                              const SizedBox(height: 8),
                              OutlinedButton.icon(
                                onPressed: () {
                                  context.pop();
                                  context.go('/learn?generatePath=1');
                                },
                                icon: const Icon(Icons.route_rounded, size: 18),
                                label: Text(l10n.pathCompletedGenerateAnotherCta),
                              ),
                              const SizedBox(height: 8),
                              TextButton(
                                onPressed: () => context.pop(),
                                child: Text(l10n.pathCompletedDismiss),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: layout.sectionGap),
                      ],
                      ...steps.asMap().entries.map((entry) {
                        final index = entry.key;
                        final step = entry.value;
                        final unlocked = repo.isModuleUnlocked(path, index);
                        final done = index < path.currentIndex;
                        final current = index == path.currentIndex;
                        final expanded = _expanded.contains(index);
                        final status = L10nHelpers.pathModuleStatus(l10n, done: done, current: current);

                        return Padding(
                          padding: EdgeInsets.only(bottom: layout.sectionGap * 0.75),
                          child: AppCard(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                ListTile(
                                  contentPadding: EdgeInsets.zero,
                                  leading: Icon(
                                    !unlocked
                                        ? Icons.lock_rounded
                                        : done
                                            ? Icons.check_circle_rounded
                                            : current
                                                ? Icons.play_circle_fill_rounded
                                                : Icons.circle_outlined,
                                  ),
                                  title: Text(step.title, style: const TextStyle(fontWeight: FontWeight.w700)),
                                  subtitle: Text(
                                    unlocked
                                        ? l10n.pathModuleSubtitle(
                                            L10nHelpers.difficultyLabel(l10n, step.difficulty),
                                            step.estimatedMinutes,
                                            status,
                                          )
                                        : l10n.pathModuleLocked,
                                  ),
                                  trailing: IconButton(
                                    tooltip: expanded
                                        ? l10n.pathModuleCollapse
                                        : l10n.pathModuleExpand,
                                    icon: Icon(expanded ? Icons.expand_less_rounded : Icons.expand_more_rounded),
                                    onPressed: () {
                                      if (!unlocked) {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(content: Text(l10n.pathModuleLocked)),
                                        );
                                        return;
                                      }
                                      setState(() {
                                        if (expanded) {
                                          _expanded.remove(index);
                                          if (_activeVideoIndex == index) {
                                            _activeVideoIndex = null;
                                          }
                                        } else {
                                          _expanded.add(index);
                                        }
                                      });
                                    },
                                  ),
                                ),
                                if (step.summary.isNotEmpty) Text(step.summary),
                                if (expanded && unlocked) ...[
                                  const SizedBox(height: 12),
                                  InAppYoutubePlayer(
                                    videoId: _videoErrors[index] == true
                                        ? null
                                        : (_playingVideoIds[index] ?? step.youtubeVideoId),
                                    title: step.title,
                                    searchTopic: LearningContext.compose(
                                      topic: step.title,
                                      pathTitle: path.title,
                                      isModule: true,
                                    ).generationTopic,
                                    failed: false,
                                    isActive: _activeVideoIndex == index,
                                    onActivate: () => setState(() => _activeVideoIndex = index),
                                    onDeactivate: () => setState(() {
                                      if (_activeVideoIndex == index) {
                                        _activeVideoIndex = null;
                                      }
                                    }),
                                    onVideoId: (id) => _playingVideoIds[index] = id,
                                    onQuiz: () => _quizFromVideo(step, index),
                                    onError: () => _markVideoError(
                                      index,
                                      videoId: _playingVideoIds[index] ?? step.youtubeVideoId,
                                    ),
                                  ),
                                  Align(
                                    alignment: Alignment.centerRight,
                                    child: ReportIssueButton(
                                      onSubmit: (note) => _reportModule(step, index, note),
                                    ),
                                  ),
                                  ...step.resources.map(
                                    (r) => ListTile(
                                      contentPadding: EdgeInsets.zero,
                                      leading: Icon(r.type == 'video' ? Icons.play_circle : Icons.menu_book_rounded),
                                      title: Text(r.title),
                                      subtitle: Text(r.domain),
                                      onTap: () {
                                        final uri = Uri.parse(r.url);
                                        if (OfficialLearningDomains.isAllowedDoc(uri.host)) {
                                          openResourceInApp(
                                            context,
                                            url: r.url,
                                            title: r.title,
                                          );
                                        } else {
                                          launchUrl(uri, mode: LaunchMode.externalApplication);
                                        }
                                      },
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  SizedBox(
                                    width: double.infinity,
                                    child: OutlinedButton.icon(
                                      onPressed: (_summarizing && _summarizingIndex == index)
                                          ? null
                                          : () => _summarizeModule(step, index),
                                      icon: (_summarizing && _summarizingIndex == index)
                                          ? const SizedBox(
                                              width: 18,
                                              height: 18,
                                              child: CircularProgressIndicator(strokeWidth: 2),
                                            )
                                          : const Icon(Icons.notes_rounded, size: 20),
                                      label: Text(
                                        (_summarizing && _summarizingIndex == index)
                                            ? l10n.moduleSummaryLoading
                                            : l10n.moduleSummarize,
                                      ),
                                    ),
                                  ),
                                ],
                                if (current && path.status == 'active') ...[
                                  const SizedBox(height: 10),
                                  SizedBox(
                                    width: double.infinity,
                                    child: OutlinedButton.icon(
                                      onPressed: quizJobRunning || genJob.isBusy
                                          ? null
                                          : () => _practiceModule(step, index, steps.length),
                                      icon: const Icon(Icons.quiz_rounded, size: 20),
                                      label: Text(l10n.pathModuleQuiz),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        );
                      }),
                    ],
                  ),
                ),
                GenerationOverlay(
                  visible: showOverlay,
                  topic: genJob.topic ??
                      (steps.isNotEmpty && path.currentIndex < steps.length
                          ? steps[path.currentIndex].title
                          : null),
                  onCancel: _cancelGeneration,
                  onContinueInBackground: _continueInBackground,
                ),
              ],
            );
          },
        );
      },
    );
  }
}
