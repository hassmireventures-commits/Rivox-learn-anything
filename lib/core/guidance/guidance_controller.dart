import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'guidance_preferences_store.dart';

final guidancePreferencesProvider = FutureProvider<GuidancePreferences>((ref) async {
  return GuidancePreferencesStore.instance.load();
});

class GuidanceController extends Notifier<GuidancePreferences> {
  int _loadEpoch = 0;

  @override
  GuidancePreferences build() {
    _hydrate();
    return GuidancePreferencesStore.instance.current;
  }

  /// Loads disk prefs into [state]. A newer [_commit] or a later hydrate
  /// cancels an in-flight load so a dismiss is not overwritten by stale JSON.
  Future<void> _hydrate() async {
    final epoch = ++_loadEpoch;
    final loaded = await GuidancePreferencesStore.instance.load();
    if (epoch != _loadEpoch) return;
    state = loaded;
  }

  Future<void> refresh() => _hydrate();

  Future<void> _commit(GuidancePreferences next) async {
    _loadEpoch++;
    await GuidancePreferencesStore.instance.save(next);
    state = next;
  }

  bool get shouldShowWalkthrough {
    final v = state.walkthroughVersion;
    return v < GuidancePreferencesStore.currentWalkthroughVersion;
  }

  bool shouldShowWhatsNew(String appVersion) {
    return state.whatsNewSeenVersion != appVersion;
  }

  Future<void> completeWalkthrough() async {
    await _commit(
      state.copyWith(
        walkthroughCompletedAt: DateTime.now(),
        walkthroughVersion: GuidancePreferencesStore.currentWalkthroughVersion,
      ),
    );
  }

  Future<void> resetWalkthrough() async {
    await _commit(
      state.copyWith(
        clearWalkthroughCompletedAt: true,
        walkthroughVersion: 0,
      ),
    );
  }

  Future<void> markWhatsNewSeen(String version) async {
    await _commit(state.copyWith(whatsNewSeenVersion: version));
  }

  Future<void> acceptLegal(String version) async {
    await _commit(state.copyWith(legalAcceptedVersion: version));
  }

  Future<void> dismissHint(String hintId) async {
    if (state.dismissedHintIds.contains(hintId)) return;
    await _commit(
      state.copyWith(dismissedHintIds: [...state.dismissedHintIds, hintId]),
    );
  }

  Future<void> markOnboardingDemoQuizCompleted() async {
    if (state.onboardingDemoQuizCompletedAt != null) return;
    await _commit(state.copyWith(onboardingDemoQuizCompletedAt: DateTime.now()));
  }

  /// Full app reset → welcome should offer the demo quiz again.
  Future<void> clearOnboardingDemoQuizCompletion() async {
    if (state.onboardingDemoQuizCompletedAt == null) return;
    await _commit(state.copyWith(clearOnboardingDemoQuizCompletedAt: true));
  }
}

final guidanceControllerProvider =
    NotifierProvider<GuidanceController, GuidancePreferences>(GuidanceController.new);
