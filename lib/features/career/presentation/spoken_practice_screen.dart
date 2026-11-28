import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/quiz_kind.dart';
import '../../../core/error/app_exception.dart';
import '../../../core/providers/ai_platform_providers.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/services/generation_job_service.dart';
import '../../../core/services/interview_tts_service.dart';
import '../../../core/services/learner_memory_scheduler.dart';
import '../../../core/services/screen_secure.dart';
import '../../../data/local/models/question.dart';
import '../../../shared/widgets/generation_overlay.dart';
import '../../../shared/widgets/primary_button.dart';

/// Voice interview: a short spoken call, plus a written test that cannot be copied.
class SpokenPracticeScreen extends ConsumerStatefulWidget {
  const SpokenPracticeScreen({super.key});

  @override
  ConsumerState<SpokenPracticeScreen> createState() => _SpokenPracticeScreenState();
}

class _SpokenPracticeScreenState extends ConsumerState<SpokenPracticeScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs;
  bool _loading = true;
  bool _hasResume = false;
  bool _skippedResume = false;
  String _role = '';
  String _resume = '';

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 2, vsync: this);
    _tabs.addListener(_onTab);
    _load();
  }

  @override
  void dispose() {
    _tabs.removeListener(_onTab);
    _tabs.dispose();
    ScreenSecure.setEnabled(false);
    super.dispose();
  }

  void _onTab() {
    ScreenSecure.setEnabled(_tabs.index == 1);
  }

  Future<void> _load() async {
    final profile = await ref.read(learnerRepositoryProvider).getOrCreateProfile();
    final knowledge = ref.read(knowledgeRepositoryProvider);
    final hasResume = await knowledge.hasIndexedType(profile.goalMode, 'resume');
    final excerpt = hasResume ? await knowledge.resumeExcerpt(profile.goalMode) : '';
    if (!mounted) return;
    setState(() {
      _role = profile.goalContext.trim();
      _hasResume = hasResume && excerpt.trim().isNotEmpty;
      _resume = excerpt;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (!_hasResume && !_skippedResume) {
      return _ResumeAsk(
        onUpload: () async {
          final mode =
              (await ref.read(learnerRepositoryProvider).getOrCreateProfile()).goalMode;
          if (!context.mounted) return;
          await context.push('/library?goal=$mode');
          if (mounted) await _load();
        },
        onSkip: () => setState(() => _skippedResume = true),
      );
    }
    return Scaffold(
      appBar: AppBar(
        title: const Text('Voice interview'),
        bottom: TabBar(
          controller: _tabs,
          tabs: const [
            Tab(text: 'Speak'),
            Tab(text: 'Written'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabs,
        children: [
          _SpeakCall(role: _role, resume: _hasResume ? _resume : ''),
          const _WrittenTest(),
        ],
      ),
    );
  }
}

class _ResumeAsk extends StatelessWidget {
  const _ResumeAsk({required this.onUpload, required this.onSkip});

  final VoidCallback onUpload;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Voice interview')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Add your resume', style: theme.textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text(
              'The interview will use what is actually in your resume. You can skip and practice the role only.',
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 24),
            PrimaryButton(label: 'Upload resume', icon: Icons.upload_file_rounded, onPressed: onUpload),
            const SizedBox(height: 12),
            OutlinedButton(onPressed: onSkip, child: const Text('Skip for now')),
          ],
        ),
      ),
    );
  }
}

class _SpeakCall extends ConsumerStatefulWidget {
  const _SpeakCall({required this.role, required this.resume});

  final String role;
  final String resume;

  @override
  ConsumerState<_SpeakCall> createState() => _SpeakCallState();
}

class _SpeakCallState extends ConsumerState<_SpeakCall> {
  late final InterviewTtsService _tts;
  final _turns = <String>[];
  String _tutorLine = '';
  String _caption = '';
  String _nextStep = '';
  bool _busy = false;
  bool _recording = false;
  bool _slower = false;
  bool _ended = false;
  int _learnerTurns = 0;

  @override
  void initState() {
    super.initState();
    _tts = ref.read(interviewTtsServiceProvider);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _tutorLine.isEmpty && !_busy) unawaited(_start());
    });
  }

  @override
  void dispose() {
    unawaited(_tts.stop());
    super.dispose();
  }

  String get _roleLabel => widget.role.isEmpty ? 'this role' : widget.role;

  Future<void> _start() async {
    setState(() => _busy = true);
    try {
      final line = await _tutorTurn(learnerSaid: null, finished: false);
      if (!mounted) return;
      setState(() => _tutorLine = line);
      await _tts.speak(line);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _toggleRecord() async {
    final stt = ref.read(whisperSttServiceProvider);
    if (_recording) {
      setState(() {
        _recording = false;
        _busy = true;
        _caption = 'Transcribing…';
      });
      try {
        final text = await stt.stopAndTranscribeInterview();
        if (!mounted) return;
        if (text.trim().isEmpty) {
          setState(() => _caption = '');
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('I didn\'t catch that. Speak for at least one second and try again.')),
          );
          return;
        }
        setState(() => _caption = text.trim());
        await _replyTo(text.trim());
      } catch (e) {
        if (!mounted) return;
        setState(() => _caption = '');
        final message = e is UnknownException ? e.message : '$e';
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
      } finally {
        if (mounted) setState(() => _busy = false);
      }
      return;
    }
    try {
      await _tts.stop();
      await stt.startRecording();
      if (mounted) setState(() => _recording = true);
    } catch (e) {
      if (!mounted) return;
      final message = e is UnknownException ? e.message : '$e';
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
    }
  }

  Future<void> _replyTo(String said) async {
    _learnerTurns += 1;
    _turns.add('Learner: $said');
    final finished = _learnerTurns >= 4;
    final line = await _tutorTurn(learnerSaid: said, finished: finished);
    if (!mounted) return;
    if (finished) {
      final step = _nextStep.isEmpty ? 'Practice one example from your own work out loud.' : _nextStep;
      await ref.read(learnerMemorySchedulerProvider).savePracticeNote(step);
      setState(() {
        _tutorLine = line;
        _ended = true;
        _nextStep = step;
      });
    } else {
      setState(() => _tutorLine = line);
    }
    await _tts.speak(line);
  }

  Future<String> _tutorTurn({required String? learnerSaid, required bool finished}) async {
    final history = _turns.join('\n');
    final resume = widget.resume.trim();
    final prompt = StringBuffer()
      ..writeln('You are a coach for a short spoken practice call about the role "$_roleLabel".')
      ..writeln('Reply with one JSON object: {"say":"...","nextStep":""}.')
      ..writeln('say is 1 to 3 sentences, spoken aloud, and ends with a question unless this is the last turn.')
      ..writeln('One gentle correction only, and only when the learner just spoke. No score.')
      ..writeln('Do not invent an employer, job title, or project that is not in the resume.')
      ..writeln(resume.isEmpty
          ? 'No resume was provided. Use the role only.'
          : 'Resume excerpt:\n$resume')
      ..writeln(history.isEmpty ? 'This is the opening. Speak first.' : 'So far:\n$history');
    if (learnerSaid != null) {
      _turns.add('Tutor will answer: $learnerSaid');
    }
    if (finished) {
      prompt.writeln('This is the last turn. say is a short close. nextStep is one thing to try next.');
    }
    try {
      final raw = await ref.read(llmManagerProvider).completeJson(
            userPrompt: prompt.toString(),
            systemPrompt: 'Respond with a single JSON object only.',
            recordBuiltinQuota: false,
          );
      final decoded = jsonDecode(raw);
      if (decoded is Map) {
        final say = decoded['say']?.toString().trim() ?? '';
        final step = decoded['nextStep']?.toString().trim() ?? '';
        if (step.isNotEmpty) _nextStep = step;
        if (say.isNotEmpty) {
          _turns.add('Tutor: $say');
          return say;
        }
      }
    } catch (_) {}
    final fallback = resume.isEmpty
        ? 'Let\'s practice $_roleLabel. Tell me about a piece of work you would walk through for this role.'
        : 'I have your resume. Walk me through one project that is actually on it.';
    _turns.add('Tutor: $fallback');
    return fallback;
  }

  Future<void> _repeat() async {
    if (_tutorLine.isEmpty) return;
    await _tts.speak(_tutorLine);
  }

  Future<void> _toggleSlower() async {
    _slower = !_slower;
    await _tts.setSlower(_slower);
    if (_tutorLine.isNotEmpty) await _tts.speak(_tutorLine);
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (_ended) {
      return Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('One thing to try next', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(_nextStep, style: theme.textTheme.bodyLarge),
            const SizedBox(height: 16),
            Text(_tutorLine, style: theme.textTheme.bodyMedium),
          ],
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _tutorLine.isEmpty ? 'A short practice call. The tutor speaks first.' : _tutorLine,
            style: theme.textTheme.titleMedium,
          ),
          if (_caption.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(_caption, style: theme.textTheme.bodyMedium),
          ],
          const Spacer(),
          if (_tutorLine.isEmpty)
            PrimaryButton(
              label: _busy ? 'Starting…' : 'Start',
              icon: Icons.mic_rounded,
              onPressed: _busy ? null : _start,
            )
          else ...[
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _busy ? null : _toggleSlower,
                    child: Text(_slower ? 'Normal speed' : 'Say that slower'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton(
                    onPressed: _busy ? null : _repeat,
                    child: const Text('Repeat that'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            PrimaryButton(
              label: _recording ? 'Stop' : 'Answer',
              icon: _recording ? Icons.stop_rounded : Icons.mic_none_rounded,
              onPressed: _busy && !_recording ? null : _toggleRecord,
            ),
            const SizedBox(height: 8),
            Text('Turn $_learnerTurns of 4', style: theme.textTheme.labelMedium),
          ],
        ],
      ),
    );
  }
}

class _WrittenTest extends ConsumerStatefulWidget {
  const _WrittenTest();

  @override
  ConsumerState<_WrittenTest> createState() => _WrittenTestState();
}

class _WrittenTestState extends ConsumerState<_WrittenTest> {
  bool _showOverlay = false;
  String? _topic;
  List<Question> _questions = const [];
  final _picks = <int, int>{};

  Future<void> _generate() async {
    final job = ref.read(generationJobServiceProvider);
    if (job.isBusy) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('A generation is already running.')),
      );
      return;
    }
    final profile = await ref.read(learnerRepositoryProvider).getOrCreateProfile();
    final knowledge = ref.read(knowledgeRepositoryProvider);
    final hasResume = await knowledge.hasIndexedType(profile.goalMode, 'resume');
    final role = profile.goalContext.trim().isEmpty ? 'this role' : profile.goalContext.trim();
    final topic = 'Written interview check: $role';
    setState(() {
      _topic = topic;
      _showOverlay = true;
      _questions = const [];
    });
    try {
      await job.startQuiz(
        topic: topic,
        questionCount: 5,
        difficulty: 'medium',
        questionType: 'mcq',
        quizKind: QuizKind.interview,
        generationMode: hasResume ? 'grounded' : null,
      );
      final route = job.successRoute;
      if (route != null && mounted && _questions.isEmpty) {
        await _loadRoute(route);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
      }
    } finally {
      if (mounted) setState(() => _showOverlay = false);
    }
  }

  Future<void> _loadRoute(String route) async {
    final id = Uri.parse(route).pathSegments.lastWhere((s) => s.isNotEmpty, orElse: () => '');
    if (id.isEmpty) return;
    final questions = await ref.read(quizRepositoryProvider).getQuestions(id);
    if (!mounted) return;
    setState(() {
      _questions = questions;
      _showOverlay = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final job = ref.watch(generationJobServiceProvider);
    ref.listen<GenerationJobService>(generationJobServiceProvider, (prev, next) {
      if (next.kind != GenerationJobKind.quiz) return;
      final route = next.successRoute;
      if (route != null && route != prev?.successRoute && _questions.isEmpty) {
        _loadRoute(route);
      }
    });
    final building = job.isRunning && job.kind == GenerationJobKind.quiz;
    return Stack(
      children: [
        SelectionContainer.disabled(
          child: _questions.isEmpty
              ? Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('A short written check from the same plan. Screenshots of this tab come out blank.'),
                      const SizedBox(height: 16),
                      PrimaryButton(
                        label: building ? 'Building the written test' : 'Build the written test',
                        icon: Icons.edit_note_rounded,
                        onPressed: building ? null : _generate,
                      ),
                      if (job.errorMessage != null) ...[
                        const SizedBox(height: 12),
                        Text(job.errorMessage!),
                      ],
                    ],
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(20),
                  itemCount: _questions.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 16),
                  itemBuilder: (context, index) {
                    final question = _questions[index];
                    final options = _options(question);
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${index + 1}. ${question.text}'),
                        const SizedBox(height: 8),
                        RadioGroup<int>(
                          groupValue: _picks[index],
                          onChanged: (value) {
                            if (value == null || _picks.containsKey(index)) return;
                            setState(() => _picks[index] = value);
                          },
                          child: Column(
                            children: [
                              for (var i = 0; i < options.length; i++)
                                RadioListTile<int>(
                                  value: i,
                                  title: Text(options[i]),
                                ),
                            ],
                          ),
                        ),
                      ],
                    );
                  },
                ),
        ),
        GenerationOverlay(
          visible: _showOverlay && job.uiAttached,
          topic: _topic,
          onContinueInBackground: () {
            ref.read(generationJobServiceProvider).continueInBackground();
            setState(() => _showOverlay = false);
          },
          onCancel: () {
            ref.read(generationJobServiceProvider).cancel();
            setState(() => _showOverlay = false);
          },
        ),
      ],
    );
  }

  List<String> _options(Question question) {
    try {
      final decoded = jsonDecode(question.optionsJson);
      if (decoded is List) {
        return decoded.map((e) => e.toString()).where((e) => e != '__open__').toList();
      }
    } catch (_) {}
    return const [];
  }
}
