import 'package:flutter/material.dart';

import '../../core/error/app_exception.dart';
import '../../core/locale/app_localizations_ext.dart';
import '../../core/theme/rivox_tokens.dart';
import '../../l10n/app_localizations.dart';
import '../design_system/rivox_alert.dart';
import '../design_system/rivox_button.dart';

/// Friendly, localized user message for [error] without leaking raw objects.
String friendlyErrorMessage(Object error, AppLocalizations l10n) {
  return switch (error) {
    NoInternetException() => l10n.errorNoInternet,
    RateLimitException() => l10n.errorRateLimit,
    GenerationTimeoutException() => l10n.errorTimeout,
    StorageException() => l10n.errorStorage,
    AppException(:final message) when message.trim().isNotEmpty => message,
    _ => l10n.errorSomethingWentWrong,
  };
}

/// Standard async state container: loading, error with Retry + optional details,
/// empty state, and data child.
class AsyncStateView extends StatefulWidget {
  const AsyncStateView({
    super.key,
    required this.loading,
    required this.child,
    this.error,
    this.onRetry,
    this.isEmpty = false,
    this.empty,
    this.errorTitle,
    this.errorDescription,
    this.loadingLabel,
  });

  final bool loading;
  final Object? error;
  final VoidCallback? onRetry;
  final bool isEmpty;
  final Widget? empty;
  final Widget child;
  final String? errorTitle;
  final String? errorDescription;
  final String? loadingLabel;

  @override
  State<AsyncStateView> createState() => _AsyncStateViewState();
}

class _AsyncStateViewState extends State<AsyncStateView> {
  bool _showDetails = false;

  @override
  void didUpdateWidget(covariant AsyncStateView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.error != widget.error) {
      _showDetails = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.loading) {
      return Center(
        child: Semantics(
          label: widget.loadingLabel,
          child: const CircularProgressIndicator(),
        ),
      );
    }

    if (widget.error != null) {
      final l10n = context.l10n;
      final theme = Theme.of(context);
      final title = widget.errorTitle ?? l10n.errorSomethingWentWrong;
      final friendly =
          widget.errorDescription ?? friendlyErrorMessage(widget.error!, l10n);
      final description = friendly == title ? null : friendly;
      final raw = widget.error.toString();
      final hasDistinctDetails = raw.isNotEmpty && raw != friendly;

      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(RivoxSpace.xl),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                RivoxAlert(
                  variant: RivoxAlertVariant.destructive,
                  title: title,
                  description: description,
                ),
                if (widget.onRetry != null) ...[
                  const SizedBox(height: RivoxSpace.lg),
                  RivoxButton(
                    label: l10n.errorTryAgain,
                    icon: Icons.refresh_rounded,
                    onPressed: widget.onRetry,
                    expand: true,
                  ),
                ],
                if (hasDistinctDetails) ...[
                  const SizedBox(height: RivoxSpace.sm),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: RivoxButton(
                      label: _showDetails
                          ? l10n.errorHideDetails
                          : l10n.errorShowDetails,
                      variant: RivoxButtonVariant.text,
                      size: RivoxButtonSize.sm,
                      onPressed: () =>
                          setState(() => _showDetails = !_showDetails),
                    ),
                  ),
                  if (_showDetails)
                    Container(
                      margin: const EdgeInsets.only(top: RivoxSpace.xs),
                      padding: const EdgeInsets.all(RivoxSpace.md),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surfaceContainerHigh,
                        borderRadius: RivoxRadius.mdAll,
                      ),
                      child: SelectableText(
                        raw,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                ],
              ],
            ),
          ),
        ),
      );
    }

    if (widget.isEmpty && widget.empty != null) {
      return widget.empty!;
    }

    return widget.child;
  }
}
