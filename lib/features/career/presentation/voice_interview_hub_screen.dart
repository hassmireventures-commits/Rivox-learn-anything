import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/constants/interview_persona.dart';
import '../../../core/constants/scoring_tone.dart';
import '../../../core/error/app_exception.dart';
import '../../../core/locale/app_localizations_ext.dart';
import '../../../core/locale/locale_utils.dart';
import '../../../core/network/network_service.dart';
import '../../../core/constants/quiz_kind.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/providers/ai_platform_providers.dart';
import '../../../core/services/voice_interview_entitlement.dart';
import '../../../shared/design_system/design_system.dart';
import '../../../shared/widgets/api_limit_dialog.dart';
import '../../../shared/widgets/generation_overlay.dart';
import 'interview_feedback_buttons.dart';
import 'voice_interview_speech_coaching.dart';
import 'voice_interview_theme.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Voice interview entry: pick HR or Technical interviewer, one free session per install.
class VoiceInterviewHubScreen extends ConsumerStatefulWidget {
  const VoiceInterviewHubScreen({super.key});

  @override
  ConsumerState<VoiceInterviewHubScreen> createState() =>
      _VoiceInterviewHubScreenState();
}

class _VoiceInterviewHubScreenState extends ConsumerState<VoiceInterviewHubScreen>
    with SingleTickerProviderStateMixin {
  InterviewPersona _persona = InterviewPersona.tech;
  ScoringTone _tone = ScoringTone.friendly;
  bool _loading = true;
  bool _generating = false;
  int _generationSeq = 0;
  bool _used = false;
  List<String> _themes = [];
  String _theme = '';
  late AnimationController _pulse;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    );
    // Deferred one frame: _bootstrap reads inherited widgets (context.l10n),
    // which is not allowed before initState completes (asserts in debug builds).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _bootstrap();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final disableAnimations =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (disableAnimations) {
      _pulse.stop();
      _pulse.value = 0.5;
    } else if (!_pulse.isAnimating) {
      _pulse.repeat();
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  Future<void> _bootstrap() async {
    final l10n = context.l10n;
    final used = await VoiceInterviewEntitlement.instance.hasUsedFreeSession();
    final progress = ref.read(goalProgressRepositoryProvider);
    final knowledge = ref.read(knowledgeRepositoryProvider);
    final profile = await ref.read(learnerRepositoryProvider).getOrCreateProfile();
    final skillThemes = await progress.interviewDrillThemes();
    final themes = <String>[];
    if (await knowledge.hasIndexedType(profile.goalMode, 'resume')) {
      themes.add(l10n.careerDrillSelfIntroTheme);
    }
    for (final t in skillThemes) {
      if (!themes.contains(t)) themes.add(t);
    }
    if (themes.isEmpty) themes.add('Behavioral & role fit');
    if (!mounted) return;
    setState(() {
      _used = used;
      _themes = themes;
      _theme = themes.first;
      _loading = false;
    });
  }

  Future<void> _showError(Object e) async {
    if (!mounted) return;
    setState(() => _generating = false);
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted) return;
    await showAppErrorDialog(
      context,
      e is AppException ? e : UnknownException(context.l10n.createQuizGenerateFailed),
      onRateLimitDismissed: () async {
        await ref.read(usageTrackerProvider).clearActiveRateLimits();
        ref.invalidate(activeRateLimitProvider);
      },
    );
  }

  void _cancelGeneration() {
    if (!_generating) return;
    _generationSeq++;
    setState(() => _generating = false);
  }

  Future<void> _beginInterview() async {
    if (_used) return;
    final hasKey = await ref.read(whisperSttServiceProvider).hasAnyApiKey();
    if (!mounted) return;
    if (!hasKey) {
      await _showError(UnknownException(context.l10n.interviewVoiceNoKey));
      return;
    }
    if (!await VoiceInterviewEntitlement.instance.canStartVoiceInterview()) {
      setState(() => _used = true);
      return;
    }

    final provider = await ref.read(defaultAiProviderProvider.future);
    if (provider == null) {
      await _showError(const NoProviderConfiguredException());
      return;
    }

    final seq = ++_generationSeq;
    setState(() => _generating = true);
    try {
      await NetworkService.instance.ensureConnected();
    } on NoInternetException catch (e) {
      if (seq == _generationSeq) await _showError(e);
      return;
    } catch (_) {}
    if (!mounted || seq != _generationSeq) return;

    try {
      final l10n = context.l10n;
      final settings = ref.read(settingsProvider).asData?.value;
      final language = aiLanguageName(settings?.language ?? 'en');
      final profile = await ref.read(learnerRepositoryProvider).getOrCreateProfile();
      final knowledge = ref.read(knowledgeRepositoryProvider);
      final role = profile.goalContext.trim();
      final company = await knowledge.extractCompanyFromJd(profile.goalMode);
      final personaLabel = _persona == InterviewPersona.hr
          ? l10n.voiceInterviewPersonaHr
          : l10n.voiceInterviewPersonaTech;
      final roleLabel = role.isEmpty
          ? (company != null ? '@ $company' : '')
          : (company != null ? '$role @ $company' : role);
      final topic = roleLabel.isEmpty
          ? 'Voice interview ($personaLabel): $_theme'
          : 'Voice interview ($personaLabel · $roleLabel): $_theme';

      final hasResume = await knowledge.hasIndexedType(profile.goalMode, 'resume');
      final hasJd = await knowledge.hasIndexedType(profile.goalMode, 'jd');
      final generationMode = (hasResume || hasJd) ? 'grounded' : null;
      final groundingText = (hasResume || hasJd)
          ? await knowledge.interviewGroundingExcerpt(profile.goalMode)
          : '';

      final quizId = await ref.read(learningOrchestratorProvider).runQuizGeneration(
            topic: topic,
            questionCount: 6,
            difficulty: 'medium',
            questionType: 'interview',
            language: language,
            explanations: true,
            quizKind: QuizKind.interview,
            passPercent: 60,
            generationMode: generationMode,
            groundingText: groundingText.isEmpty ? null : groundingText,
            interviewPersona: _persona.id,
            voiceInterviewOnly: true,
          );

      if (!mounted || seq != _generationSeq) return;
      await ref.read(telemetryServiceProvider).emit('voice_interview_started', {
        'persona': _persona.id,
        'theme': _theme,
        'tone': _tone.id,
      });

      if (!mounted || seq != _generationSeq) return;
      context.pushReplacement(
        '/quiz/play/$quizId?voice=1&persona=${_persona.id}&tone=${_tone.id}',
      );
    } on AppException catch (e) {
      if (seq == _generationSeq) await _showError(e);
    } catch (_) {
      if (mounted && seq == _generationSeq) {
        await _showError(UnknownException(context.l10n.createQuizGenerateFailed));
      }
    } finally {
      if (mounted && seq == _generationSeq) setState(() => _generating = false);
    }
  }

  Future<void> _showApiKeyDialog() async {
    final l10n = context.l10n;
    final stt = ref.read(whisperSttServiceProvider);
    final controller = TextEditingController(text: await stt.getUserApiKey() ?? '');
    if (!mounted) return;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.voiceInterviewApiKeyTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.voiceInterviewApiKeyDescription,
              style: Theme.of(dialogContext).textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              obscureText: true,
              decoration: InputDecoration(
                hintText: l10n.voiceInterviewApiKeyHint,
                border: const OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () async {
              await stt.clearUserApiKey();
              if (!dialogContext.mounted) return;
              Navigator.of(dialogContext).pop();
              if (!mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(l10n.voiceInterviewApiKeyCleared)),
              );
            },
            child: Text(l10n.voiceInterviewApiKeyClear),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () async {
              await stt.setUserApiKey(controller.text);
              if (!dialogContext.mounted) return;
              Navigator.of(dialogContext).pop();
              if (!mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(l10n.voiceInterviewApiKeySaved)),
              );
            },
            child: Text(l10n.voiceInterviewApiKeySave),
          ),
        ],
      ),
    );
    controller.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final disableAnimations =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final activeAccent = _persona == InterviewPersona.hr
        ? InterviewAccent.hr
        : InterviewAccent.tech;
    final accentColor = VoiceInterviewTheme.accentOf(scheme, activeAccent);
    final accentContainer = VoiceInterviewTheme.accentContainerOf(
      scheme,
      activeAccent,
    );
    final onAccentContainer = VoiceInterviewTheme.onAccentContainerOf(
      scheme,
      activeAccent,
    );

    final header = RivoxGradientHeader(
      title: l10n.voiceInterviewHubTitle,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_rounded),
        tooltip: MaterialLocalizations.of(context).backButtonTooltip,
        onPressed: () => context.pop(),
      ),
      actions: [
        IconButton(
          tooltip: l10n.voiceInterviewApiKeyMenuTooltip,
          icon: const Icon(Icons.vpn_key_outlined),
          onPressed: _showApiKeyDialog,
        ),
      ],
    );

    if (_loading) {
      return Scaffold(
        backgroundColor: scheme.surface,
        body: Column(
          children: [
            header,
            Expanded(
              child: Center(
                child: CircularProgressIndicator(color: scheme.primary),
              ),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      backgroundColor: scheme.surface,
      body: Stack(
        children: [
          Column(
            children: [
              header,
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(
                    RivoxSpace.lg,
                    RivoxSpace.lg,
                    RivoxSpace.lg,
                    RivoxSpace.xl,
                  ),
                  children: [
                    if (disableAnimations)
                      Container(
                        height: 4,
                        margin: const EdgeInsets.only(bottom: RivoxSpace.lg),
                        decoration: BoxDecoration(
                          borderRadius: RivoxRadius.xsAll,
                          color: accentColor,
                        ),
                      )
                    else
                      AnimatedBuilder(
                        animation: _pulse,
                        builder: (context, _) {
                          final sweep =
                              0.5 + 0.35 * math.sin(_pulse.value * math.pi * 2);
                          return Container(
                            height: 4,
                            margin: const EdgeInsets.only(bottom: RivoxSpace.lg),
                            decoration: BoxDecoration(
                              borderRadius: RivoxRadius.xsAll,
                              gradient: LinearGradient(
                                colors: [
                                  accentContainer,
                                  accentColor,
                                  accentContainer,
                                ],
                                stops: [0, sweep, 1],
                              ),
                            ),
                          );
                        },
                      ),
                    Text(
                      l10n.voiceInterviewHubSubtitle,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: scheme.onSurfaceVariant,
                        height: 1.45,
                      ),
                    ),
                    const SizedBox(height: RivoxSpace.md),
                    GlassSurfaceCard(
                      featured: true,
                      padding: const EdgeInsets.all(RivoxSpace.md + 2),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.tips_and_updates_outlined,
                            color: scheme.primary,
                            size: 22,
                          ),
                          const SizedBox(width: RivoxSpace.sm + 2),
                          Expanded(
                            child: Text(
                              VoiceInterviewSpeechCoaching.primaryTip,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: scheme.onSurface,
                                fontWeight: FontWeight.w600,
                                height: 1.4,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: RivoxSpace.md),
                    RivoxAlert(
                      variant: _used
                          ? RivoxAlertVariant.warning
                          : RivoxAlertVariant.info,
                      icon: _used
                          ? Icons.lock_outline_rounded
                          : Icons.stars_rounded,
                      title: _used
                          ? l10n.voiceInterviewUsedTitle
                          : l10n.voiceInterviewFreeOnce,
                      description: _used ? l10n.voiceInterviewUsedBody : null,
                    ),
                    if (_used) ...[
                      const SizedBox(height: RivoxSpace.lg),
                      InterviewFeedbackButtons(compact: true),
                      const SizedBox(height: RivoxSpace.md),
                      RivoxButton(
                        variant: RivoxButtonVariant.outlined,
                        icon: Icons.record_voice_over_outlined,
                        label: l10n.careerDrillGenerate,
                        expand: true,
                        onPressed: () => context.push('/career/drill/create'),
                      ),
                    ] else ...[
                      const SizedBox(height: RivoxSpace.xl),
                      Text(
                        l10n.voiceInterviewPickInterviewer,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: scheme.onSurface,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: RivoxSpace.md),
                      _PersonaCard(
                        selected: _persona == InterviewPersona.hr,
                        accent: InterviewAccent.hr,
                        title: l10n.voiceInterviewPersonaHr,
                        subtitle: l10n.voiceInterviewPersonaHrDesc,
                        icon: Icons.groups_rounded,
                        onTap: () =>
                            setState(() => _persona = InterviewPersona.hr),
                      ),
                      const SizedBox(height: RivoxSpace.md),
                      _PersonaCard(
                        selected: _persona == InterviewPersona.tech,
                        accent: InterviewAccent.tech,
                        title: l10n.voiceInterviewPersonaTech,
                        subtitle: l10n.voiceInterviewPersonaTechDesc,
                        icon: Icons.memory_rounded,
                        onTap: () =>
                            setState(() => _persona = InterviewPersona.tech),
                      ),
                      const SizedBox(height: RivoxSpace.lg + 4),
                      Text(
                        l10n.careerDrillThemeLabel,
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: RivoxSpace.sm),
                      Wrap(
                        spacing: RivoxSpace.sm,
                        runSpacing: RivoxSpace.sm,
                        children: _themes.map((t) {
                          final selected = _theme == t;
                          return FilterChip(
                            label: Text(t),
                            selected: selected,
                            showCheckmark: false,
                            labelStyle: theme.textTheme.labelLarge?.copyWith(
                              color: selected
                                  ? onAccentContainer
                                  : scheme.onSurfaceVariant,
                            ),
                            selectedColor: accentContainer,
                            backgroundColor: scheme.surfaceContainerLow,
                            side: BorderSide(
                              color: selected
                                  ? accentColor
                                  : scheme.outlineVariant,
                            ),
                            onSelected: (_) => setState(() => _theme = t),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: RivoxSpace.lg + 4),
                      Text(
                        l10n.voiceInterviewToneLabel,
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: RivoxSpace.sm),
                      Wrap(
                        spacing: RivoxSpace.sm,
                        runSpacing: RivoxSpace.sm,
                        children: ScoringTone.values.map((t) {
                          final selected = _tone == t;
                          final label = t == ScoringTone.strict
                              ? l10n.voiceInterviewToneStrict
                              : l10n.voiceInterviewToneFriendly;
                          return FilterChip(
                            label: Text(label),
                            selected: selected,
                            showCheckmark: false,
                            labelStyle: theme.textTheme.labelLarge?.copyWith(
                              color: selected
                                  ? scheme.onPrimaryContainer
                                  : scheme.onSurfaceVariant,
                            ),
                            selectedColor: scheme.primaryContainer,
                            backgroundColor: scheme.surfaceContainerLow,
                            side: BorderSide(
                              color: selected
                                  ? scheme.primary
                                  : scheme.outlineVariant,
                            ),
                            onSelected: (_) => setState(() => _tone = t),
                          );
                        }).toList(),
                      ),
                    ],
                  ],
                ),
              ),
              if (!_used)
                Container(
                  decoration: BoxDecoration(
                    color: scheme.surface,
                    border: Border(
                      top: BorderSide(
                        color: scheme.outlineVariant.withValues(alpha: 0.6),
                      ),
                    ),
                  ),
                  child: SafeArea(
                    top: false,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(
                        RivoxSpace.lg,
                        RivoxSpace.md,
                        RivoxSpace.lg,
                        RivoxSpace.md,
                      ),
                      child: GradientPrimaryButton(
                        label: l10n.voiceInterviewBegin,
                        icon: Icons.mic_rounded,
                        onPressed: _generating ? null : _beginInterview,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          GenerationOverlay(
            visible: _generating,
            topic: _theme,
            onCancel: _cancelGeneration,
          ),
        ],
      ),
    );
  }
}

class _PersonaCard extends StatelessWidget {
  const _PersonaCard({
    required this.selected,
    required this.accent,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  final bool selected;
  final InterviewAccent accent;
  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final accentColor = VoiceInterviewTheme.accentOf(scheme, accent);
    final containerColor = VoiceInterviewTheme.accentContainerOf(
      scheme,
      accent,
    );
    final onContainerColor = VoiceInterviewTheme.onAccentContainerOf(
      scheme,
      accent,
    );

    return GlassSurfaceCard(
      featured: selected,
      padding: const EdgeInsets.all(RivoxSpace.lg),
      onTap: onTap,
      semanticsLabel: '$title. $subtitle',
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: selected ? containerColor : scheme.surfaceContainerHigh,
              borderRadius: RivoxRadius.fullAll,
            ),
            child: Icon(
              icon,
              color: selected ? onContainerColor : scheme.onSurfaceVariant,
              size: 26,
            ),
          ),
          const SizedBox(width: RivoxSpace.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: scheme.onSurface,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: RivoxSpace.xs),
                Text(
                  subtitle,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
          if (selected) ...[
            const SizedBox(width: RivoxSpace.sm),
            Icon(Icons.check_circle_rounded, color: accentColor),
          ],
        ],
      ),
    );
  }
}
