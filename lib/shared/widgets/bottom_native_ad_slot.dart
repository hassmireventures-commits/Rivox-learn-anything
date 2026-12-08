import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/locale/app_localizations_ext.dart';
import '../../core/providers/app_providers.dart';
import '../../core/services/monetization_entitlements.dart';
import '../../core/theme/rivox_tokens.dart';
import 'native_ad_widget.dart';

/// Seam so widget and invariant tests can stub out platform native ads.
final adSlotBuilderProvider = Provider<Widget Function(BuildContext, String, int)>(
  (ref) => (context, slotId, epoch) =>
      NativeAdWidget(key: ValueKey('native_${slotId}_$epoch')),
);

/// Inline native ad for scrollable feeds — dismissible, remounts on ad refresh epoch.
class ScrollableNativeAdSlot extends ConsumerStatefulWidget {
  const ScrollableNativeAdSlot({
    super.key,
    required this.slotId,
    this.horizontalPadding = RivoxSpace.xl,
  });

  final String slotId;
  final double horizontalPadding;

  @override
  ConsumerState<ScrollableNativeAdSlot> createState() =>
      _ScrollableNativeAdSlotState();
}

class _ScrollableNativeAdSlotState extends ConsumerState<ScrollableNativeAdSlot> {
  bool _dismissed = false;

  @override
  Widget build(BuildContext context) {
    final epoch = ref.watch(adRefreshEpochProvider);
    ref.listen<int>(adRefreshEpochProvider, (previous, next) {
      if (previous != next && _dismissed) {
        setState(() => _dismissed = false);
      }
    });

    if (_dismissed || EntitlementService.instance.isAdFree) {
      return const SizedBox.shrink();
    }

    final theme = Theme.of(context);
    final adBuilder = ref.watch(adSlotBuilderProvider);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        widget.horizontalPadding,
        RivoxSpace.lg,
        widget.horizontalPadding,
        RivoxSpace.lg,
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          adBuilder(context, widget.slotId, epoch),
          Positioned(
            top: 2,
            right: 2,
            child: Material(
              color: theme.colorScheme.surface.withValues(alpha: 0.94),
              shape: const CircleBorder(),
              elevation: 2,
              shadowColor: theme.colorScheme.shadow.withValues(alpha: 0.26),
              child: IconButton(
                tooltip: context.l10n.commonDismiss,
                icon: Icon(
                  Icons.close_rounded,
                  size: 20,
                  color: theme.colorScheme.onSurface,
                ),
                onPressed: () => setState(() => _dismissed = true),
                constraints: const BoxConstraints(
                  minWidth: RivoxSize.minTapTarget,
                  minHeight: RivoxSize.minTapTarget,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}