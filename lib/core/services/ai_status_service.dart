import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/app_providers.dart';
import 'ai_readiness_service.dart';
import 'ai_study_pulse_service.dart';
import 'topic_goal_relevance.dart';

enum AiProviderCheckStatus {
  connecting,
  online,
  offline,
  unavailable,
  noConnection,
}

/// Maps cloud readiness failures to header badge states (cloud-only product).
AiProviderCheckStatus aiCheckStatusForReadinessIssue(AiReadinessIssue issue) {
  return switch (issue) {
    AiReadinessIssue.noConnection => AiProviderCheckStatus.noConnection,
    AiReadinessIssue.noProvider => AiProviderCheckStatus.unavailable,
    AiReadinessIssue.unavailable => AiProviderCheckStatus.unavailable,
    AiReadinessIssue.none => AiProviderCheckStatus.offline,
  };
}

class AiProviderStatusState {
  const AiProviderStatusState({
    required this.status,
    this.providerName,
    this.detail,
    this.lastChecked,
    this.handshakeLatencyMs,
  });

  final AiProviderCheckStatus status;
  final String? providerName;
  final String? detail;
  final DateTime? lastChecked;
  final int? handshakeLatencyMs;

  AiProviderStatusState copyWith({
    AiProviderCheckStatus? status,
    String? providerName,
    String? detail,
    DateTime? lastChecked,
    int? handshakeLatencyMs,
  }) {
    return AiProviderStatusState(
      status: status ?? this.status,
      providerName: providerName ?? this.providerName,
      detail: detail ?? this.detail,
      lastChecked: lastChecked ?? this.lastChecked,
      handshakeLatencyMs: handshakeLatencyMs ?? this.handshakeLatencyMs,
    );
  }

  bool get isOnline => status == AiProviderCheckStatus.online;
}

class AiStatusNotifier extends Notifier<AiProviderStatusState>
    with WidgetsBindingObserver {
  Timer? _timer;

  @override
  AiProviderStatusState build() {
    WidgetsBinding.instance.addObserver(this);
    Future.microtask(() => _runCheck(isManual: true));
    _timer = Timer.periodic(const Duration(seconds: 60), (_) => _runCheck());
    ref.onDispose(() {
      WidgetsBinding.instance.removeObserver(this);
      _timer?.cancel();
    });
    ref.listen(aiStudyPulseProvider, (previous, next) {
      final pulse = next.asData?.value;
      if (pulse == null || !pulse.online || state.isOnline) return;
      state = AiProviderStatusState(
        status: AiProviderCheckStatus.online,
        providerName: pulse.providerName,
        detail: 'Cloud AI verified on Home',
        lastChecked: DateTime.now(),
      );
    });
    return const AiProviderStatusState(
      status: AiProviderCheckStatus.connecting,
    );
  }

  Future<void> checkNow() => _runCheck(isManual: true);

  AiReadinessService _readiness() {
    return AiReadinessService(
      providerRepository: ref.read(providerRepositoryProvider),
      usageTracker: ref.read(usageTrackerProvider),
      circuitBreaker: ref.read(circuitBreakerProvider),
    );
  }

  Future<void> _runCheck({bool isManual = false}) async {
    if (!ref.mounted) return;
    if (isManual) {
      _readiness().invalidateCache();
      state = state.copyWith(
        status: AiProviderCheckStatus.connecting,
        detail: null,
      );
    }

    final result = await _readiness().evaluate(forceRefresh: isManual);
    if (!ref.mounted) return;

    if (result.ready) {
      state = AiProviderStatusState(
        status: AiProviderCheckStatus.online,
        providerName: result.providerName,
        detail: result.detail,
        lastChecked: DateTime.now(),
        handshakeLatencyMs: result.handshakeLatencyMs,
      );
      return;
    }

    final pulse = ref.read(aiStudyPulseProvider);
    final pulseData = pulse.asData?.value;
    if (pulseData != null && pulseData.online) {
      state = AiProviderStatusState(
        status: AiProviderCheckStatus.online,
        providerName: pulseData.providerName ?? result.providerName,
        detail: result.detail ?? 'Cloud AI verified on Home',
        lastChecked: DateTime.now(),
      );
      return;
    }

    state = AiProviderStatusState(
      status: aiCheckStatusForReadinessIssue(result.issue),
      providerName: result.providerName,
      detail: result.detail,
      lastChecked: DateTime.now(),
      handshakeLatencyMs: result.handshakeLatencyMs,
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      _timer?.cancel();
      _timer = null;
    } else if (state == AppLifecycleState.resumed) {
      _timer ??= Timer.periodic(
        const Duration(seconds: 60),
        (_) => _runCheck(),
      );
      _runCheck();
    }
  }
}

final aiStatusProvider =
    NotifierProvider<AiStatusNotifier, AiProviderStatusState>(
      AiStatusNotifier.new,
    );

final aiStudyPulseProvider =
    AsyncNotifierProvider<AiStudyPulseNotifier, AiStudyPulseResult>(
      AiStudyPulseNotifier.new,
    );

class AiStudyPulseNotifier extends AsyncNotifier<AiStudyPulseResult> {
  @override
  Future<AiStudyPulseResult> build() => _fetch(forceRefresh: false);

  Future<void> refresh() async {
    state = const AsyncLoading();
    // Run concurrently, not sequentially — these are independent network
    // calls (brief generation vs. provider-readiness handshake) that were
    // needlessly doubling total refresh time back-to-back.
    final statusFuture = ref.read(aiStatusProvider.notifier).checkNow();
    state = await AsyncValue.guard(() => _fetch(forceRefresh: true));
    await statusFuture;
  }

  Future<AiStudyPulseResult> _fetch({required bool forceRefresh}) async {
    final personalization = await ref.read(personalizationProvider.future);
    final service = AiStudyPulseService(
      llmManager: ref.read(llmManagerProvider),
    );
    // Only topics that belong to the current goal: weak topics span everything
    // the learner ever practised, so an old subject must not steer the note.
    bool onGoal(String t) =>
        TopicGoalRelevanceGate.evaluate(
          topic: t,
          goalLabel: personalization.goalContextLabel,
          goalTopics: personalization.primaryTopics,
        ).level !=
        TopicGoalRelevance.offGoal;
    return service.load(
      goalMode: personalization.goalMode,
      goalLabel: personalization.goalContextLabel,
      weakTopics: personalization.weakTopics.where(onGoal).toList(),
      focusTitles: [
        ...personalization.primaryTopics,
        ...personalization.focusTitles.where(onGoal),
      ],
      forceRefresh: forceRefresh,
    );
  }
}
