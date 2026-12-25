import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:screenshot/screenshot.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/rivox_tokens.dart';

/// A fixed-size, brand-styled card meant to be rendered off-screen and
/// captured as a PNG for sharing (results, learning-path progress, etc).
/// Kept generic (eyebrow/title/big stat/meta) so both call sites reuse the
/// same widget instead of near-duplicate layouts.
class ShareCard extends StatelessWidget {
  const ShareCard({
    super.key,
    required this.eyebrow,
    required this.title,
    required this.statValue,
    required this.statLabel,
    required this.metaLine,
    this.footerLine,
    this.icon = Icons.auto_awesome_rounded,
  });

  final String eyebrow;
  final String title;
  final String statValue;
  final String statLabel;
  final String metaLine;
  final String? footerLine;
  final IconData icon;

  static const double width = 360;
  static const double height = 450;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final bg = AppTheme.barColor(scheme);
    final fg = AppTheme.onBarColor(scheme);
    final subtleFg = fg.withValues(alpha: 0.85);

    return Container(
      width: width,
      height: height,
      padding: const EdgeInsets.fromLTRB(28, 32, 28, 24),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: RivoxRadius.lgAll,
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.35),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: fg, size: 22),
              const SizedBox(width: RivoxSpace.sm),
              Expanded(
                child: Text(
                  eyebrow,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: fg,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.4,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            title,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.headlineSmall?.copyWith(
              color: fg,
              fontWeight: FontWeight.w700,
              height: 1.25,
            ),
          ),
          const Spacer(),
          Text(
            statValue,
            style: theme.textTheme.displayLarge?.copyWith(
              color: fg,
              fontWeight: FontWeight.w800,
              height: 1,
            ),
          ),
          const SizedBox(height: RivoxSpace.xs),
          Text(
            statLabel,
            style: theme.textTheme.titleMedium?.copyWith(
              color: subtleFg,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            metaLine,
            style: theme.textTheme.bodySmall?.copyWith(color: subtleFg),
          ),
          const Spacer(),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              ClipRRect(
                borderRadius: RivoxRadius.smAll,
                child: Image.asset(
                  'assets/branding/rivox_logo.png',
                  width: 24,
                  height: 24,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: RivoxSpace.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      AppConstants.appName,
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: fg,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (footerLine != null && footerLine!.trim().isNotEmpty)
                      Text(
                        footerLine!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: subtleFg,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Builds the B58 shareable path-completion card reusing [ShareCard] and
/// including the Play Store listing URL.
ShareCard buildPathCompletionShareCard({
  required String pathTitle,
  required int moduleCount,
  int currentStreak = 0,
}) {
  final streakLine = currentStreak > 0 ? ' · $currentStreak-day streak' : '';
  return ShareCard(
    eyebrow: 'PRACTICE COMPLETE',
    title: pathTitle,
    statValue: '$moduleCount',
    statLabel: moduleCount == 1 ? 'module finished' : 'modules finished',
    metaLine: 'Practice record, not a certificate$streakLine',
    footerLine: AppConstants.playStoreUrl,
    icon: Icons.route_rounded,
  );
}

/// Plain-text message shared alongside the B58 completion card image.
String buildPathCompletionShareText({
  required String pathTitle,
  required int moduleCount,
}) {
  final unit = moduleCount == 1 ? 'module' : 'modules';
  return 'I finished "$pathTitle" ($moduleCount $unit) on ${AppConstants.appName}.\n'
      'Get ${AppConstants.appName} on Google Play:\n'
      '${AppConstants.playStoreUrl}';
}

/// Captures [card] off-screen as a PNG and opens the platform share sheet.
/// Shared by results and learning-path screens so the capture/temp-file/share
/// plumbing exists in exactly one place.
Future<void> shareCardAsImage(
  ShareCard card, {
  String fileNamePrefix = 'rivox_share',
  String? shareText,
}) async {
  final controller = ScreenshotController();
  final bytes = await controller.captureFromWidget(
    Directionality(
      textDirection: TextDirection.ltr,
      child: Material(color: Colors.transparent, child: card),
    ),
    pixelRatio: 3,
  );
  final dir = await getTemporaryDirectory();
  final file = File(
    '${dir.path}/${fileNamePrefix}_${DateTime.now().millisecondsSinceEpoch}.png',
  );
  await file.writeAsBytes(bytes);
  await SharePlus.instance.share(
    ShareParams(
      files: [XFile(file.path)],
      text: (shareText != null && shareText.trim().isNotEmpty)
          ? shareText
          : null,
    ),
  );
}
