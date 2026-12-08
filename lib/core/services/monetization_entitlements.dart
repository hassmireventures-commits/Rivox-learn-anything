/// Client-side entitlement, budget guardrail, and IAP readiness hooks (B15, B30).
///
/// Server-side budget enforcement and Play Billing product setup are external
/// prerequisites: [kIapEnabled] stays false until Play Console subscription
/// products and a verification endpoint are configured.
const bool kIapEnabled = false;

enum RivoxPlanTier { free, pro }

/// Client-side soft guardrails matching the planned hosted-AI spend caps (B15).
class HostedBudgetGuardrail {
  const HostedBudgetGuardrail({
    this.dailyTokenCap = 60000,
    this.monthlyTokenCap = 1000000,
  });

  final int dailyTokenCap;
  final int monthlyTokenCap;

  bool allowsCall({
    required int tokensUsedToday,
    required int tokensUsedThisMonth,
  }) {
    return tokensUsedToday < dailyTokenCap &&
        tokensUsedThisMonth < monthlyTokenCap;
  }
}

class EntitlementSnapshot {
  const EntitlementSnapshot({
    this.tier = RivoxPlanTier.free,
    this.expiresAt,
  });

  final RivoxPlanTier tier;
  final DateTime? expiresAt;

  bool get isActivePro =>
      kIapEnabled &&
      tier == RivoxPlanTier.pro &&
      (expiresAt == null || DateTime.now().isBefore(expiresAt!));

  bool get isAdFree => isActivePro;
  bool get hasUnlimitedBuiltInAi => isActivePro;
}

/// Holds the active plan tier and budget guardrail for the app process.
class EntitlementService {
  EntitlementService._();
  static final instance = EntitlementService._();

  static const String proMonthlySkuId = 'rivox_pro_monthly';
  static const String proAnnualSkuId = 'rivox_pro_annual';

  EntitlementSnapshot _current = const EntitlementSnapshot();
  HostedBudgetGuardrail guardrail = const HostedBudgetGuardrail();

  EntitlementSnapshot get current => _current;
  bool get isAdFree => _current.isAdFree;
  bool get hasUnlimitedBuiltInAi => _current.hasUnlimitedBuiltInAi;

  /// Updates the in-memory entitlement state (e.g. from verified Play Billing).
  void update(EntitlementSnapshot snapshot) {
    _current = snapshot;
  }

  /// Resets to the default free tier (e.g. on sign-out or reset).
  void reset() {
    _current = const EntitlementSnapshot();
  }
}
