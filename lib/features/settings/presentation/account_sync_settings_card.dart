import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../../core/locale/app_localizations_ext.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/providers/backup_providers.dart';
import '../../../core/providers/home_refresh.dart';
import '../../../core/services/exam_plan_sync.dart';
import '../../../data/remote/backup/lightweight_cloud_sync_service.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/design_system/rivox_alert.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/confirm_destructive_dialog.dart';
import '../../../shared/widgets/google_logo_icon.dart';

/// Account sign-in, lightweight goal sync status, and account/cloud deletion
/// controls in Settings (always visible regardless of `kCloudBackupEnabled`).
class AccountSyncSettingsCard extends ConsumerStatefulWidget {
  const AccountSyncSettingsCard({super.key});

  @override
  ConsumerState<AccountSyncSettingsCard> createState() =>
      _AccountSyncSettingsCardState();
}

class _AccountSyncSettingsCardState
    extends ConsumerState<AccountSyncSettingsCard> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController = TextEditingController();

  bool _showEmailForm = false;
  bool _isSignUp = false;
  bool _obscurePassword = true;
  bool _authBusy = false;
  bool _googleBusy = false;
  bool _actionBusy = false;
  String? _authError;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(ref.read(lightweightCloudSyncServiceProvider).loadState());
    });
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  String _formatTimestamp(DateTime dt) {
    final local = dt.toLocal();
    final hh = local.hour.toString().padLeft(2, '0');
    final mm = local.minute.toString().padLeft(2, '0');
    return '${local.day}/${local.month}/${local.year} $hh:$mm';
  }

  String _snapshotSummary(
    AppLocalizations l10n,
    LightweightCloudSnapshot snapshot,
  ) {
    final parts = <String>[];
    final name = snapshot.name?.trim() ?? '';
    if (name.isNotEmpty) {
      parts.add(l10n.authRestoreNameSummary(name));
    }
    final ctx = (snapshot.goalContext ?? '').trim();
    final topics = snapshot.goals ?? const [];
    final goalLabel = ctx.isNotEmpty ? ctx : topics.take(3).join(', ');
    if (goalLabel.isNotEmpty) {
      parts.add(l10n.authRestoreGoalSummary(goalLabel));
    }
    if (parts.isEmpty) {
      return snapshot.email ?? snapshot.displayName ?? snapshot.uid;
    }
    return parts.join(' | ');
  }

  bool _hasRestorableData(LightweightCloudSnapshot? snapshot) {
    if (snapshot == null) return false;
    return snapshot.hasGoalData ||
        (snapshot.name ?? '').trim().isNotEmpty ||
        (snapshot.language ?? '').trim().isNotEmpty;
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
        'user-not-found' ||
        'wrong-password' ||
        'invalid-credential' => l10n.authSignInError,
        _ => l10n.authSignInError,
      };
    }
    return l10n.authSignInError;
  }

  Future<void> _onSignedInFromSettings(
    User user, {
    String? fallbackName,
  }) async {
    final l10n = context.l10n;
    final profileRepo = ref.read(profileRepositoryProvider);
    final existing = await profileRepo.getProfile();
    final resolvedName = (existing?.name.trim().isNotEmpty ?? false)
        ? existing!.name
        : ((user.displayName?.trim().isNotEmpty ?? false)
              ? user.displayName!.trim()
              : (fallbackName?.trim() ?? ''));
    await profileRepo.saveProfile(
      resolvedName,
      authUid: user.uid,
      authEmail: user.email,
    );
    ref.invalidate(profileProvider);
    ref.invalidate(authStateProvider);

    final syncService = ref.read(lightweightCloudSyncServiceProvider);
    final snapshot = await syncService.fetchRemoteSnapshot(user.uid);
    if (!mounted) return;

    if (_hasRestorableData(snapshot)) {
      final shouldRestore = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(l10n.accountSyncRemoteFoundTitle),
          content: Text(
            l10n.accountSyncRemoteFoundBody(_snapshotSummary(l10n, snapshot!)),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: Text(l10n.accountSyncKeepLocalButton),
            ),
            FilledButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: Text(l10n.accountSyncRestoreButton),
            ),
          ],
        ),
      );
      if (!mounted) return;
      if (shouldRestore == true) {
        final ok = await syncService.restoreFromRemote(
          user.uid,
          snapshot: snapshot,
        );
        if (ok) {
          final learnerRepo = ref.read(learnerRepositoryProvider);
          final learner = await learnerRepo.getOrCreateProfile();
          await bootstrapGoalProgressForProfile(
            progress: ref.read(goalProgressRepositoryProvider),
            profile: learner,
            goals: learnerRepo.goalsOf(learner),
            vectorStore: ref.read(vectorStoreProvider),
          );
          ref.invalidate(profileProvider);
          ref.invalidate(settingsProvider);
          ref.invalidate(learnerProfileProvider);
          invalidateHomeProviders(ref);
          if (mounted) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(content: Text(l10n.accountSyncRestoredSuccess)),
              );
          }
          return;
        }
      }
    }

    await syncService.syncNow();
  }

  Future<void> _signInWithGoogle() async {
    final l10n = context.l10n;
    setState(() {
      _authBusy = true;
      _googleBusy = true;
      _authError = null;
    });
    try {
      final user = await ref.read(authServiceProvider).signInWithGoogle();
      if (!mounted) return;
      if (user == null) {
        setState(() {
          _authBusy = false;
          _googleBusy = false;
        });
        return;
      }
      setState(() {
        _authBusy = false;
        _googleBusy = false;
        _showEmailForm = false;
      });
      await _onSignedInFromSettings(user);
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

  Future<void> _signInWithEmail() async {
    final l10n = context.l10n;
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    final signupName = _nameController.text.trim();

    if (!email.contains('@') || !email.contains('.')) {
      setState(() => _authError = l10n.authInvalidEmailError);
      return;
    }
    if (_isSignUp && signupName.length < 2) {
      setState(() => _authError = l10n.welcomeNameValidation);
      return;
    }

    setState(() {
      _authBusy = true;
      _authError = null;
    });
    try {
      final auth = ref.read(authServiceProvider);
      final user = _isSignUp
          ? await auth.registerWithEmail(
              email,
              password,
              displayName: signupName,
            )
          : await auth.signInWithEmail(email, password);
      if (!mounted) return;
      if (user == null) {
        setState(() => _authBusy = false);
        return;
      }
      setState(() {
        _authBusy = false;
        _showEmailForm = false;
      });
      await _onSignedInFromSettings(
        user,
        fallbackName: _isSignUp ? signupName : null,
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

  Future<void> _forgotPassword() async {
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

  Future<void> _syncNow() async {
    final l10n = context.l10n;
    setState(() => _actionBusy = true);
    try {
      final ok = await ref.read(lightweightCloudSyncServiceProvider).syncNow();
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              ok ? l10n.accountSyncSuccess : l10n.accountSyncFailedQueued,
            ),
          ),
        );
    } finally {
      if (mounted) setState(() => _actionBusy = false);
    }
  }

  Future<void> _signOut() async {
    setState(() => _actionBusy = true);
    try {
      await ref.read(authServiceProvider).signOut();
      await ref.read(lightweightCloudSyncServiceProvider).clearLocalState();
      ref.invalidate(authStateProvider);
    } finally {
      if (mounted) setState(() => _actionBusy = false);
    }
  }

  Future<void> _deleteAccountAndCloudData() async {
    final l10n = context.l10n;
    final confirmed = await confirmDestructiveAction(
      context,
      title: l10n.accountDeleteConfirmTitle,
      message: l10n.accountDeleteConfirmBody,
      confirmLabel: l10n.accountDeleteConfirmButton,
    );
    if (!confirmed || !mounted) return;

    setState(() => _actionBusy = true);
    try {
      await ref
          .read(lightweightCloudSyncServiceProvider)
          .deleteAccountAndCloudData();
      ref.invalidate(authStateProvider);
      ref.invalidate(profileProvider);
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(l10n.accountDeleteSuccess)),
        );
    } on AccountDeletionRequiresRecentLoginException {
      if (!mounted) return;
      final shouldSignOut = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(l10n.accountDeleteRecentLoginTitle),
          content: Text(l10n.accountDeleteRecentLoginBody),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: Text(l10n.commonCancel),
            ),
            FilledButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: Text(l10n.accountDeleteSignOutRetry),
            ),
          ],
        ),
      );
      if (shouldSignOut == true && mounted) {
        await ref.read(authServiceProvider).signOut();
        await ref.read(lightweightCloudSyncServiceProvider).clearLocalState();
        ref.invalidate(authStateProvider);
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(l10n.accountDeleteFailed('$e'))),
        );
    } finally {
      if (mounted) setState(() => _actionBusy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final userAsync = ref.watch(authStateProvider);
    final syncService = ref.watch(lightweightCloudSyncServiceProvider);
    final user =
        userAsync.asData?.value ?? ref.read(authServiceProvider).currentUser;

    if (user == null) {
      return AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.accountSyncSignedOutSubtitle,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: _authBusy ? null : _signInWithGoogle,
              icon: _googleBusy
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const GoogleLogoIcon(size: 18),
              label: Text(l10n.authContinueWithGoogle),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: _authBusy
                  ? null
                  : () => setState(() {
                        _showEmailForm = !_showEmailForm;
                        _authError = null;
                      }),
              icon: const Icon(Icons.alternate_email_rounded),
              label: Text(l10n.accountSyncSignInWithEmail),
            ),
            if (_showEmailForm) ...[
              const SizedBox(height: 16),
              if (_isSignUp) ...[
                TextField(
                  controller: _nameController,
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
                onSubmitted: (_) {
                  if (!_authBusy) _signInWithEmail();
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
              if (!_isSignUp)
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: _authBusy ? null : _forgotPassword,
                    child: Text(l10n.authForgotPasswordLink),
                  ),
                ),
              if (_authError != null) ...[
                const SizedBox(height: 8),
                RivoxAlert(
                  variant: RivoxAlertVariant.destructive,
                  title: _authError!,
                ),
              ],
              const SizedBox(height: 12),
              FilledButton(
                onPressed: _authBusy ? null : _signInWithEmail,
                child: _authBusy && !_googleBusy
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(
                        _isSignUp
                            ? l10n.authCreateAccountButton
                            : l10n.authSignInButton,
                      ),
              ),
              Center(
                child: TextButton(
                  onPressed: _authBusy
                      ? null
                      : () => setState(() {
                            _isSignUp = !_isSignUp;
                            _authError = null;
                          }),
                  child: Text(
                    _isSignUp
                        ? l10n.authHaveAccountPrompt
                        : l10n.authNewHerePrompt,
                  ),
                ),
              ),
            ],
          ],
        ),
      );
    }

    final busy = _actionBusy || syncService.isSyncing;
    final statusIcon = syncService.isSyncing
        ? Icons.cloud_sync_rounded
        : (syncService.hasPendingSync
              ? Icons.cloud_upload_outlined
              : Icons.cloud_done_outlined);
    final statusText = syncService.isSyncing
        ? l10n.accountSyncSyncing
        : (syncService.hasPendingSync
              ? l10n.accountSyncPending
              : (syncService.lastSyncedAt != null
                    ? l10n.accountSyncLastSynced(
                        _formatTimestamp(syncService.lastSyncedAt!),
                      )
                    : l10n.accountSyncNotSyncedYet));
    final emailLabel = user.email ?? user.displayName ?? user.uid;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(statusIcon, color: theme.colorScheme.primary),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.accountSyncSignedInAs(emailLabel),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      statusText,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: syncService.hasPendingSync
                            ? theme.colorScheme.tertiary
                            : theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilledButton.tonalIcon(
                onPressed: busy ? null : _syncNow,
                icon: syncService.isSyncing
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.sync_rounded, size: 18),
                label: Text(l10n.accountSyncNowButton),
              ),
              OutlinedButton.icon(
                onPressed: busy ? null : _signOut,
                icon: const Icon(Icons.logout_rounded, size: 18),
                label: Text(l10n.authSignOutButton),
              ),
            ],
          ),
          const Divider(height: 24),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(
              Icons.delete_outline_rounded,
              color: theme.colorScheme.error,
            ),
            title: Text(
              l10n.accountDeleteButton,
              style: TextStyle(color: theme.colorScheme.error),
            ),
            onTap: busy ? null : _deleteAccountAndCloudData,
          ),
        ],
      ),
    );
  }
}
