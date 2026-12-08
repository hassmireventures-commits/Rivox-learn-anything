import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/ai_platform/ai_policy_registry.dart';
import '../../../core/ai_platform/prompt_firewall.dart';
import '../../../core/constants/supported_languages.dart';
import '../../../core/locale/app_localizations_ext.dart';
import '../../../core/locale/language_change_coordinator.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/providers/backup_providers.dart';
import '../../../core/providers/home_refresh.dart';
import '../../../core/services/ai_study_pulse_service.dart';
import '../../../core/services/exam_plan_sync.dart';
import '../../../core/services/goal_topic_resolver.dart';
import '../../../core/services/learner_goal_guard.dart';
import '../../../core/services/notification_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/remote/backup/lightweight_cloud_sync_service.dart';
import '../../../l10n/app_localizations.dart';
import '../../../features/reminders/presentation/reminder_setup_sheet.dart';
import '../../../shared/design_system/rivox_alert.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/dashboard/dashboard_page_scaffold.dart';
import '../../../shared/widgets/dashboard/dashboard_section_header.dart';
import '../../../shared/widgets/dashboard/geometric_wavy_header.dart';
import '../../../shared/widgets/language_picker_field.dart';
import '../../../core/guidance/guidance_preferences_store.dart';
import '../../../core/guidance/guidance_controller.dart';
import '../../../shared/widgets/guidance/dynamic_app_preview_card.dart';
import '../../../shared/widgets/google_logo_icon.dart';
import '../../../shared/widgets/primary_button.dart';
class _GoalMode {
  const _GoalMode({
    required this.value,
    required this.icon,
    required this.color,
  });
  final String value;
  final IconData icon;
  final Color color;
}

const _goalModes = [
  _GoalMode(value: 'learning', icon: Icons.auto_stories_rounded, color: Color(0xFF5B4BDB)),
  _GoalMode(value: 'exam_prep', icon: Icons.emoji_events_rounded, color: Color(0xFFE8710A)),
  _GoalMode(value: 'career', icon: Icons.work_rounded, color: Color(0xFF27AE60)),
];

const _examTypes = ['cert', 'competitive', 'academic', 'other'];
const _seniorities = ['junior', 'mid', 'senior'];

class WelcomeScreen extends ConsumerStatefulWidget {
  const WelcomeScreen({super.key});

  @override
  ConsumerState<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends ConsumerState<WelcomeScreen> {
  final _nameController = TextEditingController();
  final _goalsController = TextEditingController();
  final _examNameController = TextEditingController();
  final _roleController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _authNameController = TextEditingController();
  final _pageController = PageController();

  int _dailyMinutes = 15;
  bool _saving = false;
  late String _languageCode;
  int _page = 0;
  static const int _totalPages = 5;
  bool _legalAccepted = false;

  String _goalMode = 'learning';
  DateTime? _examDate;
  String? _examType;
  String? _roleSeniority;
  String? _goalModeError;

  bool _authBusy = false;
  bool _googleBusy = false;
  bool _authIsSignUp = false;
  bool _obscurePassword = true;
  String? _authError;
  String? _signedInEmail;
  User? _signedInUser;
  LightweightCloudSnapshot? _remoteSnapshot;
  bool _checkingRemoteSnapshot = false;
  bool _restoringRemote = false;

  @override
  void initState() {
    super.initState();
    _languageCode = SupportedLanguages.defaultCodeForDevice(
      WidgetsBinding.instance.platformDispatcher.locale,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(_restoreSignedInAccount());
    });
  }

  /// Firebase starts after the first frame. Once it is up, reuse the account
  /// saved on this device so the Google sheet is not shown again.
  Future<void> _restoreSignedInAccount() async {
    final auth = ref.read(authServiceProvider);
    for (var i = 0; i < 25 && !auth.isReady; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 200));
      if (!mounted) return;
    }
    if (!mounted || !auth.isReady || _signedInEmail != null) return;
    final user = await auth.restoreSession();
    if (!mounted || user == null) return;
    final displayName = user.displayName;
    if (_nameController.text.trim().isEmpty && (displayName?.isNotEmpty ?? false)) {
      _nameController.text = displayName!;
    }
    setState(() {
      _signedInUser = user;
      _signedInEmail = user.email ?? user.displayName ?? user.uid;
    });
    await _checkRemoteSnapshotForUser(user, advanceIfNone: false);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _goalsController.dispose();
    _examNameController.dispose();
    _roleController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _authNameController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _persistOnboarding() async {
    await ref.read(guidanceControllerProvider.notifier).acceptLegal(
          GuidancePreferencesStore.currentLegalVersion,
        );
    final signedInUser = ref.read(authServiceProvider).currentUser;
    await ref.read(profileRepositoryProvider).saveProfile(
          _nameController.text,
          authUid: signedInUser?.uid,
          authEmail: signedInUser?.email,
        );
    await ref.read(profileRepositoryProvider).updateSettings(language: _languageCode);
    final goals = LearnerGoalGuard.parseCommaTopics(_goalsController.text);

    final goalContext = switch (_goalMode) {
      'exam_prep' => _examNameController.text.trim(),
      'career' => _roleController.text.trim(),
      _ => '',
    };

    await ref.read(learnerRepositoryProvider).updateProfile(
          goals: goals,
          dailyMinutesGoal: _dailyMinutes,
          goalMode: _goalMode,
          goalContext: goalContext,
          examDate: _goalMode == 'exam_prep' ? _examDate : null,
          clearExamDate: _goalMode != 'exam_prep',
          examType: _goalMode == 'exam_prep' ? _examType : null,
          clearExamType: _goalMode != 'exam_prep' || _examType == null,
          roleSeniority: _goalMode == 'career' ? _roleSeniority : null,
          clearRoleSeniority: _goalMode != 'career' || _roleSeniority == null,
        );
    final profile = await ref.read(learnerRepositoryProvider).getOrCreateProfile();
    await bootstrapGoalProgressForProfile(
      progress: ref.read(goalProgressRepositoryProvider),
      profile: profile,
      goals: goals,
      vectorStore: ref.read(vectorStoreProvider),
    );
    if (signedInUser != null) {
      unawaited(ref.read(lightweightCloudSyncServiceProvider).syncNow());
    }
    await ref.read(telemetryServiceProvider).emit('onboarding_completed', {
      'goals': goals.length,
      'dailyMinutes': _dailyMinutes,
      'language': _languageCode,
      'goalMode': _goalMode,
      'hasExamDate': _examDate != null,
      'examType': _examType,
      'roleSeniority': _roleSeniority,
      'hasGoalContext': goalContext.isNotEmpty,
    });
    ref.invalidate(profileProvider);
    ref.invalidate(settingsProvider);
    ref.invalidate(learnerProfileProvider);
    invalidateHomeProviders(ref);
    ref.invalidate(aiProvidersProvider);
    ref.invalidate(defaultAiProviderProvider);
    await AiStudyPulseService(llmManager: ref.read(llmManagerProvider)).clearCache();
    GoalTopicResolver.clearCache();
  }

  Future<void> _finishOnboarding() async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      await _persistOnboarding();
      if (!mounted) return;
      await ref.read(guidanceControllerProvider.notifier).markOnboardingDemoQuizCompleted();
      if (!mounted) return;
      context.go('/dashboard');
      WidgetsBinding.instance.addPostFrameCallback((_) {
        NotificationService.instance.flushPendingNotificationRoute();
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      final l10n = context.l10n;
      final retry = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          icon: Icon(
            Icons.error_outline_rounded,
            color: Theme.of(ctx).colorScheme.error,
          ),
          title: Text(l10n.onboardingSaveFailedTitle),
          content: Text(l10n.onboardingSaveFailedBody),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: Text(l10n.commonCancel),
            ),
            FilledButton.icon(
              onPressed: () => Navigator.of(ctx).pop(true),
              icon: const Icon(Icons.refresh_rounded),
              label: Text(l10n.errorTryAgain),
            ),
          ],
        ),
      );
      if (retry == true && mounted) {
        await _finishOnboarding();
      }
      return;
    } finally {
      if (mounted && _saving) setState(() => _saving = false);
    }
  }

  String _mapAuthError(AppLocalizations l10n, Object e) {
    if (e is GoogleSignInException) {
      if (e.code == GoogleSignInExceptionCode.canceled) {
        return 'Google sign-in did not finish. Try again, or continue with email.';
      }
      final detail = e.description?.trim();
      if (detail != null && detail.isNotEmpty) return detail;
      return l10n.authSignInError;
    }
    if (e is FirebaseAuthException) {
      return switch (e.code) {
        'invalid-email' => l10n.authInvalidEmailError,
        'weak-password' => l10n.authWeakPasswordError,
        'email-already-in-use' => l10n.authEmailInUseError,
        'invalid-credential' => _googleTokenMessage(e) ?? l10n.authSignInError,
        'user-not-found' || 'wrong-password' => l10n.authSignInError,
        _ => l10n.authSignInError,
      };
    }
    return l10n.authSignInError;
  }

  String? _googleTokenMessage(FirebaseAuthException e) {
    final message = e.message ?? '';
    if (!message.contains('sign-in token')) return null;
    return 'Google sign-in did not finish. Try again, or continue with email.';
  }

  bool _hasRestorableData(LightweightCloudSnapshot? snapshot) {
    if (snapshot == null) return false;
    return snapshot.hasGoalData ||
        (snapshot.name ?? '').trim().isNotEmpty ||
        (snapshot.language ?? '').trim().isNotEmpty;
  }

  String _remoteSummaryText(
    AppLocalizations l10n,
    LightweightCloudSnapshot snapshot,
  ) {
    final parts = <String>[];
    final name = snapshot.name?.trim() ?? '';
    if (name.isNotEmpty) {
      parts.add(l10n.authRestoreNameSummary(name));
    }
    final contextLabel = (snapshot.goalContext ?? '').trim();
    final topics = snapshot.goals ?? const [];
    final goalLabel = contextLabel.isNotEmpty
        ? contextLabel
        : topics.take(3).join(', ');
    if (goalLabel.isNotEmpty) {
      parts.add(l10n.authRestoreGoalSummary(goalLabel));
    }
    if (parts.isEmpty) {
      return snapshot.email ?? snapshot.displayName ?? snapshot.uid;
    }
    return parts.join(' | ');
  }

  Future<void> _checkRemoteSnapshotForUser(
    User user, {
    required bool advanceIfNone,
  }) async {
    if (mounted) {
      setState(() => _checkingRemoteSnapshot = true);
    }
    final snapshot = await ref
        .read(lightweightCloudSyncServiceProvider)
        .fetchRemoteSnapshot(user.uid);
    if (!mounted) return;
    final hasData = _hasRestorableData(snapshot);
    setState(() {
      _checkingRemoteSnapshot = false;
      _remoteSnapshot = hasData ? snapshot : null;
    });
    if (!hasData && advanceIfNone && _page == 0) {
      _advancePage();
    }
  }

  Future<void> _restoreRemoteProfileAndGoals() async {
    final user = _signedInUser ?? ref.read(authServiceProvider).currentUser;
    final snapshot = _remoteSnapshot;
    if (user == null || snapshot == null || _restoringRemote) return;
    final l10n = context.l10n;
    setState(() => _restoringRemote = true);
    try {
      final restored = await ref
          .read(lightweightCloudSyncServiceProvider)
          .restoreFromRemote(user.uid, snapshot: snapshot);
      if (!mounted) return;
      if (!restored) {
        setState(() => _restoringRemote = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.authRestoreFailed)),
        );
        return;
      }

      final userProfile = await ref.read(profileRepositoryProvider).getProfile();
      final appSettings = await ref.read(profileRepositoryProvider).getSettings();
      final learnerRepo = ref.read(learnerRepositoryProvider);
      final learner = await learnerRepo.getOrCreateProfile();
      final goals = learnerRepo.goalsOf(learner);

      await bootstrapGoalProgressForProfile(
        progress: ref.read(goalProgressRepositoryProvider),
        profile: learner,
        goals: goals,
        vectorStore: ref.read(vectorStoreProvider),
      );

      if (!mounted) return;
      _nameController.text = userProfile?.name ?? '';
      _languageCode = appSettings.language;
      _goalMode = learner.goalMode;
      _dailyMinutes = learner.dailyMinutesGoal ?? 15;
      _examDate = learner.examDate;
      _examType = learner.examType;
      _roleSeniority = learner.roleSeniority;
      _goalsController.text = goals.join(', ');
      if (learner.goalMode == 'exam_prep') {
        _examNameController.text = learner.goalContext;
      } else if (learner.goalMode == 'career') {
        _roleController.text = learner.goalContext;
      }

      if (snapshot.hasGoalData &&
          goals.isNotEmpty &&
          (userProfile?.name.trim().isNotEmpty ?? false)) {
        try {
          await ref.read(providerRepositoryProvider).ensureBuiltInSeeded();
        } catch (_) {}
        await ref.read(guidanceControllerProvider.notifier).acceptLegal(
              GuidancePreferencesStore.currentLegalVersion,
            );
        await ref
            .read(guidanceControllerProvider.notifier)
            .markOnboardingDemoQuizCompleted();
        ref.invalidate(profileProvider);
        ref.invalidate(settingsProvider);
        ref.invalidate(learnerProfileProvider);
        invalidateHomeProviders(ref);
        ref.invalidate(aiProvidersProvider);
        ref.invalidate(defaultAiProviderProvider);
        unawaited(
          AiStudyPulseService(
            llmManager: ref.read(llmManagerProvider),
          ).clearCache(),
        );
        GoalTopicResolver.clearCache();
        if (!mounted) return;
        setState(() => _restoringRemote = false);
        context.go('/dashboard');
        WidgetsBinding.instance.addPostFrameCallback((_) {
          NotificationService.instance.flushPendingNotificationRoute();
        });
        return;
      }

      ref.invalidate(profileProvider);
      ref.invalidate(settingsProvider);
      ref.invalidate(learnerProfileProvider);
      setState(() {
        _restoringRemote = false;
        _remoteSnapshot = null;
      });
      _advancePage();
    } catch (_) {
      if (!mounted) return;
      setState(() => _restoringRemote = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.authRestoreFailed)),
      );
    }
  }

  void _startFreshAfterRestorePrompt() {
    setState(() => _remoteSnapshot = null);
    _advancePage();
  }

  Future<void> _onAuthSuccess(User user, {String? fallbackName}) async {
    if (!mounted) return;
    final displayName = (user.displayName?.isNotEmpty ?? false) ? user.displayName : fallbackName;
    if (_nameController.text.trim().isEmpty && (displayName?.isNotEmpty ?? false)) {
      _nameController.text = displayName!;
    }
    setState(() {
      _authBusy = false;
      _googleBusy = false;
      _signedInUser = user;
      _signedInEmail = user.email ?? user.displayName ?? user.uid;
    });
    await _checkRemoteSnapshotForUser(user, advanceIfNone: true);
  }

  Future<void> _handleGoogleSignIn() async {
    final l10n = context.l10n;
    setState(() {
      _authBusy = true;
      _googleBusy = true;
      _authError = null;
    });
    try {
      final user = await ref.read(authServiceProvider).signInWithGoogle();
      if (user == null) {
        if (mounted) {
          setState(() {
            _authBusy = false;
            _googleBusy = false;
          });
        }
        return;
      }
      await _onAuthSuccess(user);
    } catch (e) {
      if (mounted) {
        setState(() {
          _authError = _mapAuthError(l10n, e);
          _authBusy = false;
          _googleBusy = false;
        });
      }
    }
  }

  Future<void> _handleEmailAuth() async {
    final l10n = context.l10n;
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    final signupName = _authNameController.text.trim();
    if (!email.contains('@') || !email.contains('.')) {
      setState(() => _authError = l10n.authInvalidEmailError);
      return;
    }
    if (_authIsSignUp && signupName.length < 2) {
      setState(() => _authError = l10n.welcomeNameValidation);
      return;
    }
    setState(() {
      _authBusy = true;
      _authError = null;
    });
    try {
      final auth = ref.read(authServiceProvider);
      final user = _authIsSignUp
          ? await auth.registerWithEmail(
              email,
              password,
              displayName: signupName,
            )
          : await auth.signInWithEmail(email, password);
      if (user == null) {
        if (mounted) setState(() => _authBusy = false);
        return;
      }
      await _onAuthSuccess(
        user,
        fallbackName: _authIsSignUp ? signupName : null,
      );
    } catch (e) {
      if (mounted) {
        setState(() {
          _authError = _mapAuthError(l10n, e);
          _authBusy = false;
        });
      }
    }
  }

  Future<void> _handleForgotPassword() async {
    final l10n = context.l10n;
    final email = _emailController.text.trim();
    if (!email.contains('@') || !email.contains('.')) {
      setState(() => _authError = l10n.authInvalidEmailError);
      return;
    }
    setState(() {
      _authBusy = true;
      _authError = null;
    });
    try {
      await ref.read(authServiceProvider).sendPasswordResetEmail(email);
      if (!mounted) return;
      setState(() => _authBusy = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.authResetEmailSent)),
      );
    } catch (e) {
      if (mounted) {
        setState(() {
          _authError = _mapAuthError(l10n, e);
          _authBusy = false;
        });
      }
    }
  }

  Future<void> _handleAuthSignOut() async {
    await ref.read(authServiceProvider).signOut();
    if (mounted) {
      setState(() {
        _signedInEmail = null;
        _signedInUser = null;
        _remoteSnapshot = null;
        _checkingRemoteSnapshot = false;
        _restoringRemote = false;
      });
    }
  }

    // Goal identity validation is handled in _nextFromGoalPage via LearnerGoalGuard.

  Future<void> _nextFromGoalPage(AppLocalizations l10n) async {
    final topics = LearnerGoalGuard.parseCommaTopics(_goalsController.text);
    final goalContext = switch (_goalMode) {
      'exam_prep' => _examNameController.text.trim(),
      'career' => _roleController.text.trim(),
      _ => '',
    };
    final err = LearnerGoalGuard.validateDraft(
      goalMode: _goalMode,
      goalContext: goalContext,
      topicsRaw: _goalsController.text,
      examDate: _examDate,
    );
    if (err != null) {
      final message = switch (err) {
        'syllabus' => l10n.goalSyllabusRequired,
        'skills' => l10n.goalSkillsRequired,
        'topics' => l10n.goalTopicsRequired,
        'tooVague' => l10n.goalTooVague,
        'examName' => l10n.goalExamNameRequired,
        'examDate' => l10n.goalExamDateRequired,
        'role' => l10n.goalRoleRequired,
        _ => l10n.goalTopicsRequired,
      };
      setState(() => _goalModeError = message);
      return;
    }

    final firewall = const PromptFirewall();
    await AiPolicyRegistry.load();
    final identity = goalContext.isNotEmpty ? goalContext : null;
    if (identity != null) {
      final idCheck = await firewall.sanitize(identity);
      if (idCheck.blocked) {
        setState(() => _goalModeError = l10n.topicLanguageNotAllowed);
        return;
      }
    }
    final topicBlock = await firewall.sanitizeTopics(topics);
    if (topicBlock != null) {
      setState(() => _goalModeError = l10n.topicLanguageNotAllowed);
      return;
    }

    setState(() => _goalModeError = null);
    _advancePage();
  }

  void _nextPage() {
    final l10n = context.l10n;
    if (_page == 1) {
      if (_nameController.text.trim().length < 2) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.welcomeNameValidation)),
        );
        return;
      }
    }
    if (_page == 2) {
      _nextFromGoalPage(l10n);
      return;
    }
    _advancePage();
  }

  void _advancePage() {
    _pageController.nextPage(
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
    );
    setState(() => _page++);
  }

  void _prevPage() {
    _pageController.previousPage(
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
    );
    setState(() => _page--);
  }

  Future<void> _pickExamDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _examDate ?? DateTime.now().add(const Duration(days: 30)),
      firstDate: DateTime.now().add(const Duration(days: 1)),
      lastDate: DateTime.now().add(const Duration(days: 730)),
    );
    if (picked != null) {
      setState(() {
        _examDate = picked;
        _goalModeError = null;
      });
    }
  }

  String _formatDate(DateTime dt) => '${dt.day}/${dt.month}/${dt.year}';

  String _examTypeLabel(AppLocalizations l10n, String value) => switch (value) {
        'cert' => l10n.goalExamTypeCert,
        'competitive' => l10n.goalExamTypeCompetitive,
        'academic' => l10n.goalExamTypeAcademic,
        _ => l10n.goalExamTypeOther,
      };

  String _seniorityLabel(AppLocalizations l10n, String value) => switch (value) {
        'junior' => l10n.goalRoleSeniorityJunior,
        'mid' => l10n.goalRoleSeniorityMid,
        _ => l10n.goalRoleSenioritySenior,
      };

  String _stepTitle(AppLocalizations l10n) => switch (_page) {
        0 => l10n.authOnboardTitle,
        1 => l10n.welcomeTitle,
        2 => l10n.onboardingGoalTitle,
        3 => l10n.onboardingHabitsTitle,
        4 => l10n.onboardingLegalTitle,
        _ => l10n.welcomeTitle,
      };

  String _stepSubtitle(AppLocalizations l10n) => switch (_page) {
        0 => l10n.authOnboardSubtitle,
        1 => l10n.welcomeSubtitle,
        2 => l10n.onboardingGoalSubtitle,
        3 => l10n.onboardingHabitsSubtitle,
        4 => l10n.onboardingLegalSubtitle,
        _ => l10n.onboardingStepProgress(_page + 1, _totalPages),
      };

  IconData _stepIcon() => switch (_page) {
        0 => Icons.login_rounded,
        1 => Icons.waving_hand_rounded,
        2 => Icons.auto_awesome_rounded,
        3 => Icons.schedule_rounded,
        4 => Icons.gavel_rounded,
        _ => Icons.info_outline_rounded,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    return PopScope(
      canPop: _page == 0 && !_saving,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop || _saving) return;
        if (_page > 0) _prevPage();
      },
      child: Scaffold(
      backgroundColor: theme.colorScheme.surface,
      body: Column(
        children: [
          Semantics(
            label: _stepTitle(l10n),
            value: l10n.onboardingStepProgress(_page + 1, _totalPages),
            child: GeometricWavyHeader(
              title: _stepTitle(l10n),
              subtitle: l10n.onboardingStepProgress(_page + 1, _totalPages),
              leading: _page > 0
                  ? IconButton(
                      tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                      onPressed: _saving ? null : _prevPage,
                      icon: const Icon(Icons.arrow_back_rounded),
                    )
                  : null,
              actions: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Icon(
                    _stepIcon(),
                    color: AppTheme.onBarColor(theme.colorScheme),
                    size: 28,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppTheme.pageHorizontal,
              12,
              AppTheme.pageHorizontal,
              0,
            ),
            child: Semantics(
              label: l10n.onboardingStepProgress(_page + 1, _totalPages),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: (_page + 1) / _totalPages,
                  minHeight: 4,
                  backgroundColor: theme.colorScheme.surfaceContainerHighest,
                  color: theme.colorScheme.primary,
                ),
              ),
            ),
          ),
          Expanded(
            child: PageView(
              controller: _pageController,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                _buildAuthPage(theme, l10n),
                _buildIdentityPage(theme, l10n),
                _buildGoalModePage(theme, l10n),
                _buildHabitsPage(theme, l10n),
                _buildLegalPage(theme, l10n),
              ],
            ),
          ),
          if (_saving)
            const Padding(
              padding: EdgeInsets.all(16),
              child: CircularProgressIndicator(),
            ),
        ],
      ),
    ),
    );
  }

  Widget _buildLegalPage(ThemeData theme, AppLocalizations l10n) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppTheme.pageHorizontal,
        AppTheme.cardGap,
        AppTheme.pageHorizontal,
        AppTheme.pageHorizontal,
      ),
      children: [
        DashboardAnimatedSection(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                _stepSubtitle(l10n),
                style: theme.textTheme.titleMedium?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.85),
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: AppTheme.cardGap),
              AppCard(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Checkbox(
                      value: _legalAccepted,
                      onChanged: (v) => setState(() => _legalAccepted = v ?? false),
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(l10n.legalAgreeCheckbox, style: theme.textTheme.bodyMedium),
                            Wrap(
                              spacing: 8,
                              children: [
                                TextButton(
                                  onPressed: () => context.push('/legal/terms'),
                                  child: Text(l10n.legalViewTerms),
                                ),
                                TextButton(
                                  onPressed: () => context.push('/legal/privacy'),
                                  child: Text(l10n.legalViewPrivacy),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppTheme.cardGap),
              PrimaryButton(
                label: l10n.welcomeContinueButton,
                icon: Icons.check_rounded,
                isLoading: _saving,
                onPressed: _legalAccepted && !_saving
                    ? () async {
                        try {
                          await ref
                              .read(providerRepositoryProvider)
                              .ensureBuiltInSeeded();
                        } catch (_) {}
                        await _finishOnboarding();
                      }
                    : null,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAuthPage(ThemeData theme, AppLocalizations l10n) {
    if (_signedInEmail != null) {
      final snapshot = _remoteSnapshot;
      return ListView(
        padding: const EdgeInsets.fromLTRB(
          AppTheme.pageHorizontal,
          AppTheme.cardGap,
          AppTheme.pageHorizontal,
          AppTheme.pageHorizontal,
        ),
        children: [
          DashboardAnimatedSection(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppCard(
                  child: Row(
                    children: [
                      Icon(Icons.check_circle_rounded, color: theme.colorScheme.primary),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          _signedInEmail!,
                          style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      TextButton(
                        onPressed: _restoringRemote ? null : _handleAuthSignOut,
                        child: Text(l10n.authSignOutButton),
                      ),
                    ],
                  ),
                ),
                if (_checkingRemoteSnapshot) ...[
                  const SizedBox(height: AppTheme.cardGap),
                  const AppCard(
                    child: Center(
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 8),
                        child: CircularProgressIndicator(),
                      ),
                    ),
                  ),
                ] else if (snapshot != null) ...[
                  const SizedBox(height: AppTheme.cardGap),
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.cloud_download_outlined,
                              color: theme.colorScheme.primary,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                l10n.authRestorePromptTitle,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          l10n.authRestorePromptBody(
                            _remoteSummaryText(l10n, snapshot),
                          ),
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        if (_restoringRemote) ...[
                          const SizedBox(height: 12),
                          Text(
                            l10n.authRestoringProgress,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.primary,
                            ),
                          ),
                        ],
                        const SizedBox(height: 16),
                        PrimaryButton(
                          label: l10n.authRestoreButton,
                          icon: Icons.cloud_download_rounded,
                          isLoading: _restoringRemote,
                          onPressed: _restoringRemote
                              ? null
                              : _restoreRemoteProfileAndGoals,
                        ),
                        const SizedBox(height: 8),
                        Center(
                          child: TextButton(
                            onPressed: _restoringRemote
                                ? null
                                : _startFreshAfterRestorePrompt,
                            child: Text(l10n.authStartFreshButton),
                          ),
                        ),
                      ],
                    ),
                  ),
                ] else ...[
                  const SizedBox(height: AppTheme.cardGap),
                  PrimaryButton(
                    label: l10n.welcomeContinueButton,
                    icon: Icons.arrow_forward_rounded,
                    onPressed: _advancePage,
                  ),
                ],
              ],
            ),
          ),
        ],
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppTheme.pageHorizontal,
        AppTheme.cardGap,
        AppTheme.pageHorizontal,
        AppTheme.pageHorizontal,
      ),
      children: [
        DashboardAnimatedSection(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                _stepSubtitle(l10n),
                style: theme.textTheme.titleMedium?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.85),
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: AppTheme.cardGap),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: _authBusy ? null : _handleGoogleSignIn,
                        icon: _googleBusy
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const GoogleLogoIcon(size: 20),
                        label: Text(l10n.authContinueWithGoogle),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(child: Divider(color: theme.colorScheme.outlineVariant)),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          child: Text(
                            l10n.authOrDivider,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                        Expanded(child: Divider(color: theme.colorScheme.outlineVariant)),
                      ],
                    ),
                    const SizedBox(height: 16),
                    if (_authIsSignUp) ...[
                      TextField(
                        controller: _authNameController,
                        textCapitalization: TextCapitalization.words,
                        textInputAction: TextInputAction.next,
                        decoration: InputDecoration(
                          labelText: l10n.welcomeNameLabel,
                          prefixIcon: const Icon(Icons.person_outline_rounded),
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                    TextField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      autofillHints: const [AutofillHints.email],
                      textInputAction: TextInputAction.next,
                      decoration: InputDecoration(
                        labelText: l10n.authEmailLabel,
                        prefixIcon: const Icon(Icons.alternate_email_rounded),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _passwordController,
                      obscureText: _obscurePassword,
                      autofillHints: _authIsSignUp
                          ? const [AutofillHints.newPassword]
                          : const [AutofillHints.password],
                      onSubmitted: (_) {
                        if (!_authBusy) _handleEmailAuth();
                      },
                      decoration: InputDecoration(
                        labelText: l10n.authPasswordLabel,
                        prefixIcon: const Icon(Icons.lock_outline_rounded),
                        suffixIcon: IconButton(
                          tooltip: _obscurePassword
                              ? l10n.authShowPassword
                              : l10n.authHidePassword,
                          onPressed: () =>
                              setState(() => _obscurePassword = !_obscurePassword),
                          icon: Icon(
                            _obscurePassword
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                          ),
                        ),
                      ),
                    ),
                    if (!_authIsSignUp)
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: _authBusy ? null : _handleForgotPassword,
                          child: Text(l10n.authForgotPasswordLink),
                        ),
                      ),
                    if (_authError != null) ...[
                      const SizedBox(height: 10),
                      RivoxAlert(
                        variant: RivoxAlertVariant.destructive,
                        title: _authError!,
                      ),
                    ],
                    const SizedBox(height: 16),
                    PrimaryButton(
                      label: _authIsSignUp ? l10n.authCreateAccountButton : l10n.authSignInButton,
                      isLoading: _authBusy && !_googleBusy,
                      onPressed: _authBusy ? null : _handleEmailAuth,
                    ),
                    const SizedBox(height: 8),
                    Center(
                      child: TextButton(
                        onPressed: _authBusy
                            ? null
                            : () => setState(() {
                                  _authIsSignUp = !_authIsSignUp;
                                  _authError = null;
                                  _obscurePassword = true;
                                }),
                        child: Text(
                          _authIsSignUp ? l10n.authHaveAccountPrompt : l10n.authNewHerePrompt,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppTheme.cardGap),
              Center(
                child: TextButton(
                  onPressed: _authBusy ? null : _advancePage,
                  child: Text(l10n.authSkipButton),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildIdentityPage(ThemeData theme, AppLocalizations l10n) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppTheme.pageHorizontal,
        AppTheme.cardGap,
        AppTheme.pageHorizontal,
        AppTheme.pageHorizontal,
      ),
      children: [
        DashboardAnimatedSection(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                _stepSubtitle(l10n),
                style: theme.textTheme.titleMedium?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.85),
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: AppTheme.cardGap),
              AppCard(
                child: Column(
                  children: [
                    TextField(
                      controller: _nameController,
                      textCapitalization: TextCapitalization.words,
                      decoration: InputDecoration(
                        labelText: l10n.welcomeNameLabel,
                        prefixIcon: const Icon(Icons.person_outline_rounded),
                        labelStyle: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        floatingLabelStyle: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    LanguagePickerField(
                      selectedCode: _languageCode,
                      label: l10n.welcomePreferredLanguage,
                      onChanged: (code) async {
                        final next = await LanguageChangeCoordinator.confirmAndPrepare(
                          context,
                          currentCode: _languageCode,
                          nextCode: code,
                        );
                        if (next == null || !mounted) return null;
                        setState(() => _languageCode = next);
                        await ref.read(profileRepositoryProvider).updateSettings(language: next);
                        ref.invalidate(settingsProvider);
                        return next;
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppTheme.cardGap),
              PrimaryButton(
                label: l10n.welcomeContinueButton,
                icon: Icons.arrow_forward_rounded,
                onPressed: _nextPage,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildHabitsPage(ThemeData theme, AppLocalizations l10n) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppTheme.pageHorizontal,
        AppTheme.cardGap,
        AppTheme.pageHorizontal,
        AppTheme.pageHorizontal,
      ),
      children: [
        DashboardAnimatedSection(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                _stepSubtitle(l10n),
                style: theme.textTheme.titleMedium?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.85),
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: AppTheme.cardGap),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    DashboardSectionHeader(title: l10n.onboardingHabitsTitle),
                    const SizedBox(height: 8),
                    Text(l10n.welcomeDailyMinutes(_dailyMinutes)),
                    Slider(
                      value: _dailyMinutes.toDouble(),
                      min: 5,
                      max: 60,
                      divisions: 11,
                      label: l10n.welcomeMinutesShort(_dailyMinutes),
                      activeColor: theme.colorScheme.primary,
                      onChanged: (v) => setState(() => _dailyMinutes = v.round()),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppTheme.cardGap),
              const ReminderSummaryButton(),
              const SizedBox(height: AppTheme.cardGap),
              PrimaryButton(
                label: l10n.welcomeContinueButton,
                icon: Icons.arrow_forward_rounded,
                onPressed: _nextPage,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildGoalModePage(ThemeData theme, AppLocalizations l10n) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppTheme.pageHorizontal,
        AppTheme.cardGap,
        AppTheme.pageHorizontal,
        AppTheme.pageHorizontal,
      ),
      children: [
        DashboardAnimatedSection(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                _stepSubtitle(l10n),
                style: theme.textTheme.titleMedium?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.85),
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: AppTheme.cardGap),
              ..._goalModes.map(
                (mode) => _GoalModeCard(
                  mode: mode,
                  label: _goalModeLabel(l10n, mode.value),
                  selected: _goalMode == mode.value,
                  onTap: () => setState(() {
                    _goalMode = mode.value;
                    _goalModeError = null;
                  }),
                  child: _buildGoalModeExtra(mode.value, theme, l10n),
                ),
              ),
              if (_goalModeError != null) ...[
                const SizedBox(height: 8),
                RivoxAlert(
                  variant: RivoxAlertVariant.destructive,
                  title: _goalModeError!,
                ),
              ],
              const SizedBox(height: AppTheme.cardGap),
              DynamicAppPreviewCard(goalMode: _goalMode),
              const SizedBox(height: AppTheme.cardGap),
              AppCard(
                child: TextField(
                  controller: _goalsController,
                  onChanged: (_) {
                    if (_goalModeError != null) setState(() => _goalModeError = null);
                  },
                  decoration: InputDecoration(
                    labelText: switch (_goalMode) {
                      'exam_prep' => l10n.onboardingSyllabusLabel,
                      'career' => l10n.onboardingSkillsLabel,
                      _ => l10n.welcomeGoalsLabel,
                    },
                    hintText: switch (_goalMode) {
                      'exam_prep' => l10n.onboardingSyllabusHint,
                      'career' => l10n.onboardingSkillsHint,
                      _ => l10n.welcomeGoalsHint,
                    },
                    prefixIcon: const Icon(Icons.flag_outlined),
                  ),
                ),
              ),
              const SizedBox(height: AppTheme.cardGap),
              PrimaryButton(
                label: l10n.welcomeContinueButton,
                icon: Icons.arrow_forward_rounded,
                onPressed: () => _nextFromGoalPage(l10n),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget? _buildGoalModeExtra(String mode, ThemeData theme, AppLocalizations l10n) {
    if (_goalMode != mode) return null;
    return switch (mode) {
      'exam_prep' => Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: _examNameController,
                textCapitalization: TextCapitalization.words,
                onChanged: (_) {
                  if (_goalModeError != null) setState(() => _goalModeError = null);
                },
                decoration: InputDecoration(
                  labelText: l10n.goalExamNameLabel,
                  hintText: l10n.goalExamNamePlaceholder,
                  prefixIcon: const Icon(Icons.school_outlined),
                  isDense: true,
                ),
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: _pickExamDate,
                icon: const Icon(Icons.calendar_today_rounded, size: 18),
                label: Text(
                  _examDate != null
                      ? '${l10n.goalExamDate}: ${_formatDate(_examDate!)}'
                      : l10n.goalExamDateNone,
                ),
              ),
              const SizedBox(height: 10),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  l10n.goalExamTypeLabel,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _examTypes.map((type) {
                  final selected = _examType == type;
                  return FilterChip(
                    label: Text(_examTypeLabel(l10n, type)),
                    selected: selected,
                    showCheckmark: false,
                    selectedColor: theme.colorScheme.primary.withValues(alpha: 0.18),
                    checkmarkColor: theme.colorScheme.primary,
                    labelStyle: TextStyle(
                      color: selected ? theme.colorScheme.primary : null,
                      fontWeight: selected ? FontWeight.w600 : null,
                    ),
                    side: BorderSide(
                      color: selected ? theme.colorScheme.primary : theme.colorScheme.outlineVariant,
                    ),
                    onSelected: (_) => setState(() {
                      _examType = selected ? null : type;
                    }),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      'career' => Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: _roleController,
                textCapitalization: TextCapitalization.words,
                onChanged: (_) {
                  if (_goalModeError != null) setState(() => _goalModeError = null);
                },
                decoration: InputDecoration(
                  labelText: l10n.goalRoleLabel,
                  hintText: l10n.goalRolePlaceholder,
                  prefixIcon: const Icon(Icons.work_outline_rounded),
                  isDense: true,
                ),
              ),
              const SizedBox(height: 10),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  l10n.goalRoleSeniorityLabel,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _seniorities.map((level) {
                  final selected = _roleSeniority == level;
                  return FilterChip(
                    label: Text(_seniorityLabel(l10n, level)),
                    selected: selected,
                    showCheckmark: false,
                    selectedColor: theme.colorScheme.primary.withValues(alpha: 0.18),
                    checkmarkColor: theme.colorScheme.primary,
                    labelStyle: TextStyle(
                      color: selected ? theme.colorScheme.primary : null,
                      fontWeight: selected ? FontWeight.w600 : null,
                    ),
                    side: BorderSide(
                      color: selected ? theme.colorScheme.primary : theme.colorScheme.outlineVariant,
                    ),
                    onSelected: (_) => setState(() {
                      _roleSeniority = selected ? null : level;
                    }),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      _ => null,
    };
  }

  // Removed legacy profile page - merged into identity + goal + habits steps.

  String _goalModeLabel(AppLocalizations l10n, String mode) => switch (mode) {
        'learning' => l10n.goalModeLearning,
        'exam_prep' => l10n.goalModeExamPrep,
        'career' => l10n.goalModeCareer,
        _ => mode,
      };
}

class _GoalModeCard extends StatelessWidget {
  const _GoalModeCard({
    required this.mode,
    required this.label,
    required this.selected,
    required this.onTap,
    this.child,
  });

  final _GoalMode mode;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = selected ? theme.colorScheme.primary : theme.colorScheme.outlineVariant;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: AnimatedContainer(
        duration: AppTheme.motionFast,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppTheme.dashboardCardRadius),
          border: Border.all(
            color: accent,
            width: selected ? 2 : 1,
          ),
          color: selected
              ? theme.colorScheme.primary.withValues(alpha: 0.12)
              : theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.45),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppTheme.dashboardCardRadius),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: (selected ? theme.colorScheme.primary : mode.color)
                            .withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        mode.icon,
                        color: selected ? theme.colorScheme.primary : mode.color,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        label,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                          color: selected ? theme.colorScheme.primary : null,
                        ),
                      ),
                    ),
                    AnimatedSwitcher(
                      duration: AppTheme.motionFast,
                      child: selected
                          ? Icon(
                              Icons.check_circle_rounded,
                              size: 22,
                              color: theme.colorScheme.primary,
                              key: const ValueKey(true),
                            )
                          : Icon(
                              Icons.circle_outlined,
                              size: 22,
                              color: theme.colorScheme.outlineVariant,
                              key: const ValueKey(false),
                            ),
                    ),
                  ],
                ),
                ?child,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
