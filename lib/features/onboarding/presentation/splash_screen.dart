import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/constants/product_experience_flags.dart';
import '../../../core/locale/app_localizations_ext.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/services/daily_content_scheduler.dart';
import '../../../core/services/notification_service.dart';
import '../../../core/services/daily_quiz_scheduler.dart';
import '../../../core/services/home_widget_service.dart';
import '../../../core/services/learner_memory_scheduler.dart';
import '../../../shared/design_system/design_system.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  Object? _profileError;

  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    if (mounted && _profileError != null) {
      setState(() => _profileError = null);
    }
    final startTime = DateTime.now();
    try {
      await _bootstrapCore().timeout(const Duration(seconds: 10));
    } on TimeoutException {
      // Never block the user on optional startup work.
    } catch (_) {
      // Optional startup work should not hide a profile read error below.
    }

    // Show the logo for at least 400ms on fast devices; skip the wait if
    // bootstrap itself took longer (removes the old hard 700ms waste).
    const minimum = Duration(milliseconds: 400);
    final elapsed = DateTime.now().difference(startTime);
    if (elapsed < minimum) {
      await Future<void>.delayed(minimum - elapsed);
    }

    if (!mounted) return;

    dynamic profile;
    try {
      profile = await ref.read(profileRepositoryProvider).getProfile();
    } catch (e) {
      if (!mounted) return;
      setState(() => _profileError = e);
      return;
    }
    if (!mounted) return;

    if (profile == null) {
      context.go('/welcome');
      return;
    }

    if (ProductExperienceFlags.openAskAfterColdStart) {
      context.go('/ask?prompt=${Uri.encodeQueryComponent('What should I do today?')}');
    } else {
      context.go('/dashboard');
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      NotificationService.instance.flushPendingNotificationRoute();
    });
  }

  Future<void> _bootstrapCore() async {
    final telemetry = ref.read(telemetryServiceProvider);
    telemetry.startSession();
    await ref.read(learnerRepositoryProvider).getOrCreateProfile();
    try {
      await ref.read(providerRepositoryProvider).ensureBuiltInSeeded();
      ref.invalidate(aiProvidersProvider);
      ref.invalidate(defaultAiProviderProvider);
      ref.invalidate(aiEngineModeProvider);
    } catch (_) {}
    await ref.read(learningOrchestratorProvider).ensureStrategies();
    try {
      await ref.read(recommendationEngineProvider).refreshRecommendations();
      unawaited(ref.read(dailyQuizSchedulerProvider).trySchedule());
      unawaited(ref.read(dailyContentSchedulerProvider).trySchedule());
      unawaited(ref.read(learnerMemorySchedulerProvider).trySchedule());
      unawaited(
        ref.read(anonAnalyticsSyncProvider).syncIfOptedIn().catchError((_) {}),
      );
      unawaited(
        ref
            .read(statsRepositoryProvider)
            .getDashboardStats()
            .then(
              (stats) => HomeWidgetService.updateStreak(stats.currentStreak),
            )
            .catchError((_) {}),
      );
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Scaffold(
      backgroundColor: scheme.surface,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: RivoxSpace.xl,
              vertical: RivoxSpace.xl,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: RivoxSize.maxFormWidth),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ClipRRect(
                    borderRadius: RivoxRadius.xlAll,
                    child: Image.asset(
                      AppConstants.brandingLogoAsset,
                      height: 120,
                      fit: BoxFit.contain,
                      errorBuilder: (_, _, _) => Container(
                        padding: const EdgeInsets.all(RivoxSpace.xl),
                        decoration: BoxDecoration(
                          color: scheme.primaryContainer,
                          borderRadius: RivoxRadius.xlAll,
                        ),
                        child: Icon(
                          Icons.auto_awesome_rounded,
                          size: 72,
                          color: scheme.onPrimaryContainer,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: RivoxSpace.xl),
                  Text(
                    l10n.appName,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineLarge?.copyWith(
                      color: scheme.onSurface,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: RivoxSpace.sm),
                  Text(
                    l10n.splashByOrganization(l10n.organizationName),
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: scheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: RivoxSpace.sm),
                  Text(
                    l10n.organizationTagline,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: RivoxSpace.xxl + RivoxSpace.sm),
                  if (_profileError == null)
                    CircularProgressIndicator(color: scheme.primary)
                  else ...[
                    RivoxAlert(
                      variant: RivoxAlertVariant.destructive,
                      title: l10n.splashLoadFailedTitle,
                      description: l10n.splashLoadFailedBody,
                    ),
                    const SizedBox(height: RivoxSpace.lg),
                    RivoxButton(
                      label: l10n.errorTryAgain,
                      icon: Icons.refresh_rounded,
                      onPressed: _bootstrap,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
