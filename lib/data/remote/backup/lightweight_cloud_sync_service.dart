import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/models/saved_goal.dart';
import '../../../core/services/app_logger.dart';
import '../../../core/services/secondary_goals_store.dart';
import '../../local/repositories/learner_repository.dart';
import '../../local/repositories/profile_repository.dart';
import '../auth/auth_service.dart';

/// Thrown when account deletion is requested while no user is signed in.
class LightweightSyncNotSignedInException implements Exception {
  const LightweightSyncNotSignedInException();

  @override
  String toString() => 'Sign in before deleting your account and cloud data.';
}

/// Thrown when Firebase Auth requires a fresh sign-in before deleting the user.
class AccountDeletionRequiresRecentLoginException implements Exception {
  const AccountDeletionRequiresRecentLoginException({this.cause});

  final FirebaseAuthException? cause;

  @override
  String toString() =>
      'Please sign in again before deleting your account.';
}

/// Persists lightweight sync flags (`pendingSync`, `lastSyncedAt`,
/// `lastSyncedUid`) in a small local JSON file outside Isar.
class LightweightSyncStateStore {
  LightweightSyncStateStore._({
    bool inMemory = false,
    Future<File> Function()? fileProvider,
  })  : _inMemory = inMemory,
        _fileProvider = fileProvider;

  static final LightweightSyncStateStore instance =
      LightweightSyncStateStore._();

  @visibleForTesting
  factory LightweightSyncStateStore.inMemory() =>
      LightweightSyncStateStore._(inMemory: true);

  @visibleForTesting
  factory LightweightSyncStateStore.withFile(
    Future<File> Function() fileProvider,
  ) =>
      LightweightSyncStateStore._(fileProvider: fileProvider);

  static const _fileName = 'lightweight_sync_state_v1.json';

  final bool _inMemory;
  final Future<File> Function()? _fileProvider;

  bool _loaded = false;
  bool _pendingSync = false;
  DateTime? _lastSyncedAt;
  String? _lastSyncedUid;

  bool get pendingSync => _pendingSync;
  DateTime? get lastSyncedAt => _lastSyncedAt;
  String? get lastSyncedUid => _lastSyncedUid;

  Future<File> _file() async {
    if (_fileProvider != null) return _fileProvider();
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/$_fileName');
  }

  Future<void> load() async {
    if (_loaded || _inMemory) {
      _loaded = true;
      return;
    }
    _loaded = true;
    try {
      final file = await _file();
      if (!file.existsSync()) return;
      final decoded = jsonDecode(await file.readAsString());
      if (decoded is Map<String, dynamic>) {
        _pendingSync = decoded['pendingSync'] == true;
        final rawTime = decoded['lastSyncedAt'] as String?;
        _lastSyncedAt = rawTime != null ? DateTime.tryParse(rawTime) : null;
        final rawUid = decoded['lastSyncedUid'] as String?;
        _lastSyncedUid =
            (rawUid != null && rawUid.trim().isNotEmpty) ? rawUid : null;
      }
    } catch (_) {
      // Best-effort read; defaults keep local learning safe.
    }
  }

  Future<void> save({
    bool? pendingSync,
    DateTime? lastSyncedAt,
    bool clearLastSyncedAt = false,
    String? lastSyncedUid,
    bool clearLastSyncedUid = false,
  }) async {
    await load();
    if (pendingSync != null) _pendingSync = pendingSync;
    if (clearLastSyncedAt) {
      _lastSyncedAt = null;
    } else if (lastSyncedAt != null) {
      _lastSyncedAt = lastSyncedAt;
    }
    if (clearLastSyncedUid) {
      _lastSyncedUid = null;
    } else if (lastSyncedUid != null) {
      _lastSyncedUid = lastSyncedUid;
    }

    if (_inMemory) return;
    try {
      final file = await _file();
      await file.writeAsString(
        jsonEncode({
          'pendingSync': _pendingSync,
          'lastSyncedAt': _lastSyncedAt?.toUtc().toIso8601String(),
          'lastSyncedUid': _lastSyncedUid,
        }),
      );
    } catch (_) {
      // Non-fatal if local filesystem write fails.
    }
  }

  Future<void> clear() async {
    _loaded = true;
    _pendingSync = false;
    _lastSyncedAt = null;
    _lastSyncedUid = null;
    if (_inMemory) return;
    try {
      final file = await _file();
      if (file.existsSync()) await file.delete();
    } catch (_) {}
  }
}

/// Parsed representation of the remote `users/{uid}` Firestore document.
class LightweightCloudSnapshot {
  const LightweightCloudSnapshot({
    required this.uid,
    this.email,
    this.displayName,
    this.authProvider,
    this.name,
    this.language,
    this.preferShorterSessions,
    this.layoutModeOverride,
    this.hasActiveGoal = false,
    this.goalMode,
    this.goalContext,
    this.goals,
    this.dailyMinutesGoal,
    this.examDate,
    this.examType,
    this.roleSeniority,
    this.secondaryGoals = const [],
    this.updatedAt,
  });

  final String uid;
  final String? email;
  final String? displayName;
  final String? authProvider;
  final String? name;
  final String? language;
  final bool? preferShorterSessions;
  final String? layoutModeOverride;
  final bool hasActiveGoal;
  final String? goalMode;
  final String? goalContext;
  final List<String>? goals;
  final int? dailyMinutesGoal;
  final DateTime? examDate;
  final String? examType;
  final String? roleSeniority;
  final List<SavedGoal> secondaryGoals;
  final DateTime? updatedAt;

  bool get hasGoalData =>
      (goalContext ?? '').trim().isNotEmpty ||
      (goals?.isNotEmpty ?? false) ||
      secondaryGoals.isNotEmpty ||
      (goalMode ?? '').trim().isNotEmpty;

  factory LightweightCloudSnapshot.fromMap(
    String uid,
    Map<String, dynamic> data,
  ) {
    final account = _asMap(data['account']);
    final preferences = _asMap(data['preferences']);
    final activeGoalRaw = data['activeGoal'];
    final activeGoal = _asMap(activeGoalRaw);
    final syncMeta = _asMap(data['syncMeta']);

    final secondaryList = <SavedGoal>[];
    final rawSecondary = data['secondaryGoals'];
    if (rawSecondary is List) {
      for (final item in rawSecondary) {
        if (item is Map) {
          secondaryList.add(SavedGoal.fromJson(Map<String, dynamic>.from(item)));
        }
      }
    }

    final rawGoals = activeGoal['goals'];
    final parsedGoals = rawGoals is List
        ? rawGoals.map((e) => e.toString()).toList()
        : null;

    return LightweightCloudSnapshot(
      uid: uid,
      email: _asNonEmptyString(account['email']),
      displayName: _asNonEmptyString(account['displayName']),
      authProvider: _asNonEmptyString(account['authProvider']),
      name: _asString(preferences['name']),
      language: _asNonEmptyString(preferences['language']),
      preferShorterSessions: preferences['preferShorterSessions'] is bool
          ? preferences['preferShorterSessions'] as bool
          : null,
      layoutModeOverride: _asNonEmptyString(preferences['layoutModeOverride']),
      hasActiveGoal: activeGoalRaw is Map,
      goalMode: _asNonEmptyString(activeGoal['goalMode']),
      goalContext: _asString(activeGoal['goalContext']),
      goals: parsedGoals,
      dailyMinutesGoal: (activeGoal['dailyMinutesGoal'] as num?)?.toInt(),
      examDate: _parseDate(activeGoal['examDate']),
      examType: _asNonEmptyString(activeGoal['examType']),
      roleSeniority: _asNonEmptyString(activeGoal['roleSeniority']),
      secondaryGoals: secondaryList,
      updatedAt: _parseDate(syncMeta['updatedAt']),
    );
  }

  static Map<String, dynamic> _asMap(dynamic value) {
    if (value is Map<String, dynamic>) return value;
    if (value is Map) return Map<String, dynamic>.from(value);
    return const {};
  }

  static String? _asString(dynamic value) =>
      value is String ? value : null;

  static String? _asNonEmptyString(dynamic value) {
    if (value is! String) return null;
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  static DateTime? _parseDate(dynamic value) {
    if (value is DateTime) return value;
    if (value is Timestamp) return value.toDate();
    if (value is String && value.trim().isNotEmpty) {
      return DateTime.tryParse(value.trim());
    }
    return null;
  }
}

/// Remote persistence boundary for `users/{uid}` lightweight sync.
/// Defaults to Firebase Firestore + Storage; unit tests can supply an
/// in-memory implementation without subclassing sealed Firebase types.
abstract interface class LightweightCloudRemoteStore {
  bool get isAvailable;

  Future<void> writeUserDoc(String uid, Map<String, dynamic> data);

  Future<Map<String, dynamic>?> readUserDoc(String uid);

  Future<void> deleteUserCloudData(String uid);
}

class _FirestoreLightweightCloudRemoteStore
    implements LightweightCloudRemoteStore {
  _FirestoreLightweightCloudRemoteStore({
    FirebaseFirestore? firestore,
    FirebaseStorage? storage,
  })  : _firestoreOverride = firestore,
        _storageOverride = storage;

  final FirebaseFirestore? _firestoreOverride;
  final FirebaseStorage? _storageOverride;

  @override
  bool get isAvailable => _firestoreOverride != null || Firebase.apps.isNotEmpty;

  FirebaseFirestore get _firestore =>
      _firestoreOverride ?? FirebaseFirestore.instance;

  FirebaseStorage get _storage => _storageOverride ?? FirebaseStorage.instance;

  @override
  Future<void> writeUserDoc(String uid, Map<String, dynamic> data) async {
    await _firestore
        .collection('users')
        .doc(uid)
        .set(data, SetOptions(merge: true));
  }

  @override
  Future<Map<String, dynamic>?> readUserDoc(String uid) async {
    final doc = await _firestore.collection('users').doc(uid).get();
    if (!doc.exists) return null;
    return doc.data();
  }

  @override
  Future<void> deleteUserCloudData(String uid) async {
    if (isAvailable) {
      final userRef = _firestore.collection('users').doc(uid);
      final metaSnap = await userRef.collection('backup_metadata').get();
      for (final doc in metaSnap.docs) {
        await doc.reference.delete();
      }
      await userRef.delete();
    }

    if (_storageOverride != null || Firebase.apps.isNotEmpty) {
      try {
        await _storage.ref('users/$uid/backups/latest.enc').delete();
      } on FirebaseException catch (e) {
        if (e.code != 'object-not-found' && e.code != 'unimplemented') {
          AppLogger.warning(
            'LightweightCloudSync',
            'Storage backup cleanup skipped',
            e,
          );
        }
      } catch (e) {
        AppLogger.warning(
          'LightweightCloudSync',
          'Storage backup cleanup skipped',
          e,
        );
      }
    }
  }
}

/// B92 lightweight account, preference, and goal sync backed by `users/{uid}`
/// in Firestore. Runs independently of B13 heavy encrypted backup (`kCloudBackupEnabled`).
///
/// Never stores passwords, AI provider keys, or uploaded resume/library files.
class LightweightCloudSyncService extends ChangeNotifier {
  LightweightCloudSyncService({
    required AuthService authService,
    required ProfileRepository profileRepository,
    required LearnerRepository learnerRepository,
    SecondaryGoalsStore? secondaryGoalsStore,
    LightweightSyncStateStore? stateStore,
    LightweightCloudRemoteStore? remoteStore,
    FirebaseFirestore? firestore,
    FirebaseStorage? storage,
  })  : _authService = authService,
        _profileRepository = profileRepository,
        _learnerRepository = learnerRepository,
        _secondaryGoalsStore =
            secondaryGoalsStore ?? SecondaryGoalsStore.instance,
        _stateStore = stateStore ?? LightweightSyncStateStore.instance,
        _remoteStore = remoteStore ??
            _FirestoreLightweightCloudRemoteStore(
              firestore: firestore,
              storage: storage,
            );

  final AuthService _authService;
  final ProfileRepository _profileRepository;
  final LearnerRepository _learnerRepository;
  final SecondaryGoalsStore _secondaryGoalsStore;
  final LightweightSyncStateStore _stateStore;
  final LightweightCloudRemoteStore _remoteStore;

  Future<bool>? _syncInFlight;
  bool _resyncRequested = false;
  bool _isSyncing = false;
  int _suppressSyncDepth = 0;

  bool get _canUseFirestore => _remoteStore.isAvailable;

  bool get isSyncing => _isSyncing;
  bool get hasPendingSync => _stateStore.pendingSync;
  DateTime? get lastSyncedAt => _stateStore.lastSyncedAt;
  String? get lastSyncedUid => _stateStore.lastSyncedUid;

  Future<void> loadState() async {
    await _stateStore.load();
    notifyListeners();
  }

  Future<void> clearLocalState() async {
    await _stateStore.clear();
    notifyListeners();
  }

  static String resolveAuthProvider(User user) {
    final hasGoogle = user.providerData.any(
      (info) => info.providerId == 'google.com',
    );
    if (hasGoogle) return 'google';
    return 'password';
  }

  /// Builds the `users/{uid}` Firestore payload from local state.
  Future<Map<String, dynamic>> buildPayload(User user) async {
    final userProfile = await _profileRepository.getProfile();
    final appSettings = await _profileRepository.getSettings();
    final learnerProfile = await _learnerRepository.getOrCreateProfile();
    await _secondaryGoalsStore.load();
    final secondaryGoals = _secondaryGoalsStore.current;
    final goals = _learnerRepository.goalsOf(learnerProfile);

    final profileName = userProfile?.name.trim() ?? '';
    final resolvedName = profileName.isNotEmpty
        ? profileName
        : (user.displayName?.trim() ?? '');
    final nowIso = DateTime.now().toUtc().toIso8601String();
    final createdAt = user.metadata.creationTime?.toUtc().toIso8601String() ??
        userProfile?.createdAt.toUtc().toIso8601String() ??
        nowIso;
    final lastLoginAt =
        user.metadata.lastSignInTime?.toUtc().toIso8601String() ?? nowIso;

    return {
      'account': {
        'uid': user.uid,
        'email': user.email,
        'displayName': user.displayName,
        'authProvider': resolveAuthProvider(user),
        'createdAt': createdAt,
        'lastLoginAt': lastLoginAt,
        'appVersion': AppConstants.appVersion,
      },
      'preferences': {
        'name': resolvedName,
        'language': appSettings.language,
        'preferShorterSessions': learnerProfile.preferShorterSessions,
        'layoutModeOverride': learnerProfile.layoutModeOverride,
      },
      'activeGoal': {
        'goalMode': learnerProfile.goalMode,
        'goalContext': learnerProfile.goalContext,
        'goals': goals,
        'dailyMinutesGoal': learnerProfile.dailyMinutesGoal,
        'examDate': learnerProfile.examDate?.toUtc().toIso8601String(),
        'examType': learnerProfile.examType,
        'roleSeniority': learnerProfile.roleSeniority,
      },
      'secondaryGoals': secondaryGoals.map((g) => g.toJson()).toList(),
      'syncMeta': {
        'updatedAt': nowIso,
      },
    };
  }

  /// Non-blocking fire-and-forget trigger used by repository mutation hooks.
  void scheduleSync() {
    if (_suppressSyncDepth > 0) return;
    if (_authService.currentUser == null) return;
    unawaited(syncNow());
  }

  /// Alias for [syncNow].
  Future<bool> syncCurrentState() => syncNow();

  /// Uploads `users/{uid}` if signed in. Never throws; marks `pendingSync` on
  /// failure or offline state so a later launch can retry.
  Future<bool> syncNow() {
    if (_suppressSyncDepth > 0) return Future.value(false);
    final user = _authService.currentUser;
    if (user == null) return Future.value(false);

    if (_syncInFlight != null) {
      _resyncRequested = true;
      return _syncInFlight!;
    }

    final future = _runSyncLoop();
    _syncInFlight = future;
    return future;
  }

  Future<bool> _runSyncLoop() async {
    _isSyncing = true;
    notifyListeners();
    var lastSuccess = false;
    try {
      do {
        _resyncRequested = false;
        lastSuccess = await _performSingleSync();
      } while (_resyncRequested);
    } finally {
      _syncInFlight = null;
      _isSyncing = false;
      notifyListeners();
    }
    return lastSuccess;
  }

  Future<bool> _performSingleSync() async {
    await _stateStore.load();
    final user = _authService.currentUser;
    if (user == null) return false;

    if (!_canUseFirestore) {
      await _stateStore.save(pendingSync: true);
      return false;
    }

    try {
      final payload = await buildPayload(user);
      await _remoteStore.writeUserDoc(user.uid, payload);
      await _stateStore.save(
        pendingSync: false,
        lastSyncedAt: DateTime.now(),
        lastSyncedUid: user.uid,
      );
      return true;
    } catch (e, st) {
      AppLogger.warning(
        'LightweightCloudSync',
        'Failed to sync users/${user.uid}; queued for retry',
        e,
        st,
      );
      await _stateStore.save(pendingSync: true);
      return false;
    }
  }

  /// Flushes any locally queued `pendingSync` when a signed-in user and
  /// Firestore are available.
  Future<bool> flushPendingSync() async {
    await _stateStore.load();
    if (!_stateStore.pendingSync) return true;
    final user = _authService.currentUser;
    if (user == null || !_canUseFirestore) return false;
    return syncNow();
  }

  /// Fetches the remote `users/{uid}` snapshot if present, or returns null
  /// when unavailable or missing.
  Future<LightweightCloudSnapshot?> fetchRemoteSnapshot(String uid) async {
    final trimmedUid = uid.trim();
    if (trimmedUid.isEmpty || !_canUseFirestore) return null;
    try {
      final data = await _remoteStore.readUserDoc(trimmedUid);
      if (data == null) return null;
      return LightweightCloudSnapshot.fromMap(trimmedUid, data);
    } catch (e, st) {
      AppLogger.warning(
        'LightweightCloudSync',
        'Failed to fetch remote snapshot for $trimmedUid',
        e,
        st,
      );
      return null;
    }
  }

  /// Applies remote `preferences`, `activeGoal`, and `secondaryGoals` locally
  /// without re-triggering an upload loop.
  Future<bool> restoreFromRemote(
    String uid, {
    LightweightCloudSnapshot? snapshot,
  }) async {
    final resolved = snapshot ?? await fetchRemoteSnapshot(uid);
    if (resolved == null) return false;

    _suppressSyncDepth++;
    try {
      final existingProfile = await _profileRepository.getProfile();
      final candidateName = resolved.name?.trim() ?? '';
      final fallbackName = existingProfile?.name.trim() ?? '';
      final resolvedName = candidateName.isNotEmpty
          ? candidateName
          : (fallbackName.isNotEmpty
                ? fallbackName
                : (resolved.displayName?.trim() ?? ''));
      final resolvedEmail = resolved.email ?? _authService.currentUser?.email;

      await _profileRepository.saveProfile(
        resolvedName,
        authUid: uid,
        authEmail: resolvedEmail,
      );

      if (resolved.language != null && resolved.language!.isNotEmpty) {
        await _profileRepository.updateSettings(language: resolved.language);
      }

      if (resolved.hasActiveGoal ||
          resolved.preferShorterSessions != null ||
          resolved.layoutModeOverride != null) {
        await _learnerRepository.updateProfile(
          goalMode: resolved.goalMode,
          goalContext: resolved.goalContext,
          goals: resolved.goals,
          dailyMinutesGoal: resolved.dailyMinutesGoal,
          examDate: resolved.examDate,
          clearExamDate: resolved.hasActiveGoal && resolved.examDate == null,
          examType: resolved.examType,
          clearExamType: resolved.hasActiveGoal && resolved.examType == null,
          roleSeniority: resolved.roleSeniority,
          clearRoleSeniority:
              resolved.hasActiveGoal && resolved.roleSeniority == null,
          preferShorterSessions: resolved.preferShorterSessions,
          layoutModeOverride: resolved.layoutModeOverride,
        );
      }

      await _secondaryGoalsStore.save(resolved.secondaryGoals);
      await _stateStore.save(
        pendingSync: false,
        lastSyncedAt: DateTime.now(),
        lastSyncedUid: uid,
      );
      notifyListeners();
      return true;
    } finally {
      _suppressSyncDepth--;
    }
  }

  /// Deletes `users/{uid}`, any `backup_metadata` docs, optional Storage backup
  /// blob, local sync state, and finally the Firebase Auth user.
  ///
  /// Throws [LightweightSyncNotSignedInException] if signed out, or
  /// [AccountDeletionRequiresRecentLoginException] if Firebase Auth rejects
  /// deletion because the session is stale.
  Future<void> deleteAccountAndCloudData() async {
    final user = _authService.currentUser;
    if (user == null) {
      throw const LightweightSyncNotSignedInException();
    }
    final uid = user.uid;

    // Firestore/Storage rules require `request.auth.uid == uid`, so remote
    // documents must be deleted before `user.delete()` revokes auth.
    await _remoteStore.deleteUserCloudData(uid);

    try {
      await user.delete();
    } on FirebaseAuthException catch (e) {
      if (e.code == 'requires-recent-login') {
        throw AccountDeletionRequiresRecentLoginException(cause: e);
      }
      rethrow;
    }

    await clearLocalState();
    _suppressSyncDepth++;
    try {
      final existingProfile = await _profileRepository.getProfile();
      if (existingProfile != null &&
          (existingProfile.authUid != null ||
              existingProfile.authEmail != null)) {
        await _profileRepository.saveProfile(
          existingProfile.name,
          clearAuth: true,
        );
      }
    } finally {
      _suppressSyncDepth--;
    }
    try {
      await _authService.signOut();
    } catch (_) {
      // Auth user is already deleted; Google sign-out is best-effort.
    }
  }
}
