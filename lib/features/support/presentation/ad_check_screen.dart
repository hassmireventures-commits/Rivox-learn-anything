import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../../../core/constants/ad_unit_ids.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/services/ads_init_service.dart';
import '../../../core/theme/rivox_tokens.dart';
import '../../../shared/design_system/future/rivox_gradient_header.dart';
import 'package:go_router/go_router.dart';

/// One row of the check: what was asked for and what the ads SDK answered.
class AdCheckResult {
  const AdCheckResult({required this.label, required this.unitId, this.ok, this.detail = ''});

  final String label;
  final String unitId;

  /// null while waiting.
  final bool? ok;
  final String detail;
}

/// Support tool: asks the ads SDK for one ad of each format and shows the exact
/// answer. Each format is asked twice: with the production unit ID, and with
/// Google's test unit ID as a control. A test unit always fills, so:
///   - test OK, production not: the app is fine, the production unit gets no ad
///     (look at the unit or the account in AdMob);
///   - both fail: the app or the device cannot reach the ads service.
/// Nothing is shown to the learner and no reward is granted.
class AdCheckScreen extends StatefulWidget {
  const AdCheckScreen({super.key});

  @override
  State<AdCheckScreen> createState() => _AdCheckScreenState();
}

class _AdCheckScreenState extends State<AdCheckScreen> {
  final _results = <AdCheckResult>[];
  final _header = <String>[];
  bool _running = false;

  Future<void> _run() async {
    if (_running) return;
    setState(() {
      _running = true;
      _results.clear();
      _header.clear();
    });
    try {
      await _describeSdk();
      final specs = <(String, String, Future<String?> Function(String))>[
        ('Banner', AppConstants.prodBannerAdUnitId, _banner),
        ('Banner (test unit)', AdUnitIds.testBannerAdUnitId, _banner),
        ('Interstitial', AppConstants.prodInterstitialAdUnitId, _interstitial),
        ('Rewarded', AppConstants.prodRewardedAdUnitId, _rewarded),
        ('Rewarded (test unit)', AdUnitIds.testRewardedAdUnitId, _rewarded),
        (
          'Rewarded interstitial',
          AppConstants.prodRewardedInterstitialAdUnitId,
          _rewardedInterstitial,
        ),
        ('Native', AppConstants.prodNativeAdUnitId, _native),
      ];
      for (final (label, unit, load) in specs) {
        if (!mounted) return;
        setState(() => _results.add(AdCheckResult(label: label, unitId: unit)));
        final index = _results.length - 1;
        String? error;
        try {
          error = await load(unit).timeout(const Duration(seconds: 25));
        } on TimeoutException {
          error = 'no answer in 25 seconds';
        } catch (e) {
          error = 'exception: $e';
        }
        if (!mounted) return;
        setState(
          () => _results[index] = AdCheckResult(
            label: label,
            unitId: unit,
            ok: error == null,
            detail: error ?? 'loaded',
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _running = false);
    }
  }

  Future<void> _describeSdk() async {
    try {
      await AdsInitService.ensureMobileAdsInitialized();
      _header.add('Ads SDK started: yes');
    } catch (e) {
      _header.add('Ads SDK started: NO ($e)');
    }
    try {
      final version = await MobileAds.instance.getVersionString();
      _header.add('Ads SDK version: $version');
    } catch (_) {}
    try {
      final status = await ConsentInformation.instance.getConsentStatus();
      final can = await ConsentInformation.instance.canRequestAds();
      _header.add('Consent: ${status.name}, may request ads: $can');
    } catch (e) {
      _header.add('Consent: unknown ($e)');
    }
    _header.add('App ID: ${AppConstants.prodAdmobAppId}');
    if (mounted) setState(() {});
  }

  String _describe(LoadAdError e) => 'code ${e.code}: ${e.message}';

  Future<String?> _banner(String unit) {
    final done = Completer<String?>();
    late BannerAd ad;
    ad = BannerAd(
      adUnitId: unit,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (a) {
          a.dispose();
          if (!done.isCompleted) done.complete(null);
        },
        onAdFailedToLoad: (a, e) {
          a.dispose();
          if (!done.isCompleted) done.complete(_describe(e));
        },
      ),
    )..load();
    return done.future.whenComplete(() {
      try {
        ad.dispose();
      } catch (_) {}
    });
  }

  Future<String?> _interstitial(String unit) {
    final done = Completer<String?>();
    InterstitialAd.load(
      adUnitId: unit,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (a) {
          a.dispose();
          if (!done.isCompleted) done.complete(null);
        },
        onAdFailedToLoad: (e) {
          if (!done.isCompleted) done.complete(_describe(e));
        },
      ),
    );
    return done.future;
  }

  Future<String?> _rewarded(String unit) {
    final done = Completer<String?>();
    RewardedAd.load(
      adUnitId: unit,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (a) {
          a.dispose();
          if (!done.isCompleted) done.complete(null);
        },
        onAdFailedToLoad: (e) {
          if (!done.isCompleted) done.complete(_describe(e));
        },
      ),
    );
    return done.future;
  }

  Future<String?> _rewardedInterstitial(String unit) {
    final done = Completer<String?>();
    RewardedInterstitialAd.load(
      adUnitId: unit,
      request: const AdRequest(),
      rewardedInterstitialAdLoadCallback: RewardedInterstitialAdLoadCallback(
        onAdLoaded: (a) {
          a.dispose();
          if (!done.isCompleted) done.complete(null);
        },
        onAdFailedToLoad: (e) {
          if (!done.isCompleted) done.complete(_describe(e));
        },
      ),
    );
    return done.future;
  }

  Future<String?> _native(String unit) {
    final done = Completer<String?>();
    late NativeAd ad;
    ad = NativeAd(
      adUnitId: unit,
      request: const AdRequest(),
      nativeTemplateStyle: NativeTemplateStyle(templateType: TemplateType.small),
      listener: NativeAdListener(
        onAdLoaded: (a) {
          a.dispose();
          if (!done.isCompleted) done.complete(null);
        },
        onAdFailedToLoad: (a, e) {
          a.dispose();
          if (!done.isCompleted) done.complete(_describe(e));
        },
      ),
    )..load();
    return done.future.whenComplete(() {
      try {
        ad.dispose();
      } catch (_) {}
    });
  }

  /// A short plain-language reading of the results, or null until finished.
  String? get _verdict {
    if (_running || _results.isEmpty) return null;
    bool? ok(String label) {
      for (final r in _results) {
        if (r.label == label) return r.ok;
      }
      return null;
    }

    final accountBlocked = _results.any(
      (r) => r.ok == false && r.detail.toLowerCase().contains('not approved'),
    );
    if (accountBlocked) {
      return 'Google says the AdMob account is not approved yet, so no production ad can load. The app is working (test ads load). Finish the account review in AdMob (payments, address verification, policy center); ads start on their own once it is approved.';
    }
    final testWorks = ok('Banner (test unit)') == true || ok('Rewarded (test unit)') == true;
    final prodWorks = _results
        .where((r) => !r.label.contains('test unit'))
        .any((r) => r.ok == true);
    if (!testWorks) {
      return 'Even Google\'s test ads fail, so the app or this device cannot reach the ads service. Check the connection, Google Play services and the consent line above.';
    }
    if (prodWorks) {
      return 'At least one production ad loads. The ones that fail have no ad to show right now.';
    }
    return 'Test ads load but no production unit does. The app is working; the production units are not getting ads. In AdMob, check that each unit belongs to this app (com.aiquiz.ai_quiz_app), and read the message beside each failure.';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final verdict = _verdict;
    return Scaffold(
      body: Column(
        children: [
          RivoxGradientHeader(
            title: 'Ad check',
            leading: IconButton(
              tooltip: MaterialLocalizations.of(context).backButtonTooltip,
              icon: const Icon(Icons.arrow_back_rounded),
              onPressed: () =>
                  context.canPop() ? context.pop() : context.go('/support'),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(RivoxSpace.lg),
              children: [
                Text(
                  'Asks the ads service for one ad of each kind and shows its exact answer. Nothing is displayed and no reward is given.',
                  style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
                ),
                const SizedBox(height: RivoxSpace.md),
                FilledButton.icon(
                  onPressed: _running ? null : _run,
                  icon: _running
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.fact_check_rounded),
                  label: Text(_running ? 'Checking...' : 'Run ad check'),
                ),
                const SizedBox(height: RivoxSpace.lg),
                for (final line in _header)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: SelectableText(line, style: theme.textTheme.bodySmall),
                  ),
                if (_header.isNotEmpty) const SizedBox(height: RivoxSpace.md),
                for (final r in _results)
                  Card(
                    child: ListTile(
                      leading: r.ok == null
                          ? const SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Icon(
                              r.ok! ? Icons.check_circle_rounded : Icons.cancel_rounded,
                              color: r.ok! ? scheme.primary : scheme.error,
                            ),
                      title: Text(r.label),
                      subtitle: SelectableText('${r.detail}\n${r.unitId}'),
                      isThreeLine: true,
                    ),
                  ),
                if (verdict != null) ...[
                  const SizedBox(height: RivoxSpace.md),
                  Text(verdict, style: theme.textTheme.bodyMedium),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
