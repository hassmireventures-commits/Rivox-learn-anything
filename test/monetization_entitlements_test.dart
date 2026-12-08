import 'package:ai_quiz_app/core/services/built_in_ai_config.dart';
import 'package:ai_quiz_app/core/services/built_in_whisper_config.dart';
import 'package:ai_quiz_app/core/services/monetization_entitlements.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  tearDown(() {
    EntitlementService.instance.reset();
    EntitlementService.instance.guardrail = const HostedBudgetGuardrail();
  });

  group('HostedBudgetGuardrail (B15)', () {
    test('allows calls below daily and monthly token caps', () {
      const guardrail = HostedBudgetGuardrail(
        dailyTokenCap: 1000,
        monthlyTokenCap: 5000,
      );
      expect(
        guardrail.allowsCall(tokensUsedToday: 999, tokensUsedThisMonth: 4999),
        isTrue,
      );
    });

    test('blocks calls once daily or monthly cap is reached', () {
      const guardrail = HostedBudgetGuardrail(
        dailyTokenCap: 1000,
        monthlyTokenCap: 5000,
      );
      expect(
        guardrail.allowsCall(tokensUsedToday: 1000, tokensUsedThisMonth: 1000),
        isFalse,
      );
      expect(
        guardrail.allowsCall(tokensUsedToday: 100, tokensUsedThisMonth: 5000),
        isFalse,
      );
    });
  });

  group('EntitlementService (B30)', () {
    test('defaults to free tier with kIapEnabled false', () {
      expect(kIapEnabled, isFalse);
      expect(EntitlementService.instance.isAdFree, isFalse);
      expect(EntitlementService.instance.hasUnlimitedBuiltInAi, isFalse);
    });

    test('active pro remains gated behind kIapEnabled', () {
      EntitlementService.instance.update(
        EntitlementSnapshot(
          tier: RivoxPlanTier.pro,
          expiresAt: DateTime.now().add(const Duration(days: 30)),
        ),
      );
      expect(EntitlementService.instance.isAdFree, isFalse);
      expect(EntitlementService.instance.hasUnlimitedBuiltInAi, isFalse);
    });
  });

  group('Proxy configuration hooks (B60)', () {
    test('effectiveBaseUrl defaults to NVIDIA endpoints when proxy unset', () {
      expect(BuiltInAiConfig.useProxy, isFalse);
      expect(BuiltInAiConfig.effectiveBaseUrl, BuiltInAiConfig.baseUrl);
      expect(BuiltInWhisperConfig.useProxy, isFalse);
      expect(BuiltInWhisperConfig.effectiveBaseUrl, BuiltInWhisperConfig.baseUrl);
    });
  });
}
