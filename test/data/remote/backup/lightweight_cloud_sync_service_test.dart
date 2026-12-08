import 'dart:convert';

import 'package:ai_quiz_app/core/constants/app_constants.dart';
import 'package:ai_quiz_app/core/models/saved_goal.dart';
import 'package:ai_quiz_app/core/providers/app_providers.dart';
import 'package:ai_quiz_app/core/providers/backup_providers.dart';
import 'package:ai_quiz_app/core/services/secondary_goals_store.dart';
import 'package:ai_quiz_app/data/local/isar_service.dart';
import 'package:ai_quiz_app/data/local/models/app_settings.dart';
import 'package:ai_quiz_app/data/local/models/learner_profile.dart';
import 'package:ai_quiz_app/data/local/models/user_profile.dart';
import 'package:ai_quiz_app/data/local/repositories/learner_repository.dart';
import 'package:ai_quiz_app/data/local/repositories/profile_repository.dart';
import 'package:ai_quiz_app/data/remote/auth/auth_service.dart';
import 'package:ai_quiz_app/data/remote/backup/lightweight_cloud_sync_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeUserInfo extends Fake implements UserInfo {
  _FakeUserInfo(this.providerId);

  @override
  final String providerId;
}

class _FakeUserMetadata extends Fake implements UserMetadata {
  _FakeUserMetadata({this.creationTime, this.lastSignInTime});

  @override
  final DateTime? creationTime;

  @override
  final DateTime? lastSignInTime;
}

class _FakeUser extends Fake implements User {
  _FakeUser({
    required this.uid,
    this.email,
    this.displayName,
    List<UserInfo>? providerData,
    UserMetadata? metadata,
  })  : providerData = providerData ?? [_FakeUserInfo('google.com')],
        metadata = metadata ??
            _FakeUserMetadata(
              creationTime: DateTime.utc(2026, 1, 10, 8),
              lastSignInTime: DateTime.utc(2026, 12, 8, 11),
            );

  @override
  final String uid;

  @override
  final String? email;

  @override
  final String? displayName;

  @override
  final List<UserInfo> providerData;

  @override
  final UserMetadata metadata;

  Object? deleteError;
  bool deleted = false;

  @override
  Future<void> delete() async {
    if (deleteError != null) throw deleteError!;
    deleted = true;
  }
}

class _FakeAuthService extends Fake implements AuthService {
  _FakeAuthService({User? user}) : _user = user;

  User? _user;
  int signOutCount = 0;

  void setUser(User? user) => _user = user;

  @override
  User? get currentUser => _user;

  @override
  bool get isReady => true;

  @override
  Future<void> signOut() async {
    signOutCount++;
    _user = null;
  }
}

class _FakeSecondaryGoalsStore extends Fake implements SecondaryGoalsStore {
  List<SavedGoal> _goals = [];

  @override
  List<SavedGoal> get current => List.unmodifiable(_goals);

  @override
  Future<List<SavedGoal>> load() async => current;

  @override
  Future<void> save(List<SavedGoal> goals) async {
    _goals = List.of(goals);
  }
}

class _InMemoryProfileRepository extends ProfileRepository {
  _InMemoryProfileRepository({
    UserProfile? initialProfile,
    AppSettings? initialSettings,
    super.onSyncRequested,
  })  : _profile = initialProfile,
        _settings = initialSettings ??
            (AppSettings()
              ..themeMode = 'system'
              ..language = 'en'
              ..roomExpiryHours = 24),
        super(IsarService.instance);

  UserProfile? _profile;
  final AppSettings _settings;

  @override
  Future<UserProfile?> getProfile() async => _profile;

  @override
  Future<void> persistUserProfile(UserProfile profile) async {
    _profile = profile;
  }

  @override
  Future<AppSettings> getSettings() async => _settings;

  @override
  Future<void> persistAppSettings(AppSettings settings) async {}
}

class _InMemoryLearnerRepository extends LearnerRepository {
  _InMemoryLearnerRepository({
    LearnerProfile? initialProfile,
    super.onSyncRequested,
    super.secondaryGoalsStore,
  })  : _profile = initialProfile ??
            (LearnerProfile()
              ..layoutMode = 'beginner'
              ..density = 'comfortable'
              ..layoutModeOverride = 'auto'
              ..goalsJson = '[]'
              ..preferredFormatsJson = jsonEncode({'quiz': 1.0, 'interactive': 0.5})
              ..goalMode = 'learning'
              ..goalContext = ''
              ..navOrderJson = jsonEncode(AppConstants.defaultNavOrder)
              ..navAffinityJson = '{}'
              ..skillLevel = 0.2
              ..helpImproveOptIn = false
              ..updatedAt = DateTime.utc(2026, 12, 1)),
        super(IsarService.instance);

  LearnerProfile _profile;

  @override
  Future<LearnerProfile> getOrCreateProfile() async => _profile;

  @override
  Future<void> persistLearnerProfile(LearnerProfile profile) async {
    _profile = profile;
  }

  @override
  Future<void> archiveGoalContext(String previousGoalContext) async {}
}

class _InMemoryRemoteStore implements LightweightCloudRemoteStore {
  final Map<String, Map<String, dynamic>> userDocs = {};
  final Map<String, Map<String, Map<String, dynamic>>> backupMetadataDocs = {};
  final Set<String> storageBackupUids = {};
  Object? nextWriteError;
  Object? nextReadError;
  int writeCount = 0;

  @override
  bool get isAvailable => true;

  @override
  Future<void> writeUserDoc(String uid, Map<String, dynamic> data) async {
    if (nextWriteError != null) throw nextWriteError!;
    writeCount++;
    final copied = jsonDecode(jsonEncode(data)) as Map<String, dynamic>;
    final existing = userDocs[uid];
    userDocs[uid] = existing == null ? copied : {...existing, ...copied};
  }

  @override
  Future<Map<String, dynamic>?> readUserDoc(String uid) async {
    if (nextReadError != null) throw nextReadError!;
    final doc = userDocs[uid];
    return doc == null ? null : Map<String, dynamic>.from(doc);
  }

  @override
  Future<void> deleteUserCloudData(String uid) async {
    if (nextWriteError != null) throw nextWriteError!;
    backupMetadataDocs.remove(uid);
    userDocs.remove(uid);
    storageBackupUids.remove(uid);
  }
}

void main() {
  group('LightweightCloudSyncService', () {
    late _FakeAuthService auth;
    late _FakeSecondaryGoalsStore secondaryStore;
    late _InMemoryProfileRepository profileRepo;
    late _InMemoryLearnerRepository learnerRepo;
    late LightweightSyncStateStore stateStore;
    late _InMemoryRemoteStore remoteStore;
    late LightweightCloudSyncService syncService;

    setUp(() {
      auth = _FakeAuthService(
        user: _FakeUser(
          uid: 'uid-123',
          email: 'learner@example.com',
          displayName: 'Asha',
        ),
      );
      secondaryStore = _FakeSecondaryGoalsStore();
      profileRepo = _InMemoryProfileRepository(
        initialProfile: UserProfile()
          ..name = 'Asha'
          ..createdAt = DateTime.utc(2026, 12, 1)
          ..authUid = 'uid-123'
          ..authEmail = 'learner@example.com',
      );
      learnerRepo = _InMemoryLearnerRepository(
        secondaryGoalsStore: secondaryStore,
      );
      stateStore = LightweightSyncStateStore.inMemory();
      remoteStore = _InMemoryRemoteStore();
      syncService = LightweightCloudSyncService(
        authService: auth,
        profileRepository: profileRepo,
        learnerRepository: learnerRepo,
        secondaryGoalsStore: secondaryStore,
        stateStore: stateStore,
        remoteStore: remoteStore,
      );
    });

    test('serializes and uploads users/{uid} without secrets', () async {
      await profileRepo.updateSettings(language: 'ta');
      await learnerRepo.updateProfile(
        goalMode: 'exam_prep',
        goalContext: 'IELTS Academic',
        goals: ['Writing Task 2', 'Reading'],
        dailyMinutesGoal: 30,
        examDate: DateTime.utc(2027, 2, 15),
        examType: 'competitive',
        preferShorterSessions: true,
        layoutModeOverride: 'intermediate',
      );
      await secondaryStore.save([
        const SavedGoal(
          mode: 'career',
          context: 'Flutter Engineer',
          topics: ['Dart', 'State Management'],
          roleSeniority: 'senior',
        ),
      ]);

      final ok = await syncService.syncNow();
      expect(ok, isTrue);
      expect(syncService.hasPendingSync, isFalse);
      expect(syncService.lastSyncedUid, 'uid-123');
      expect(syncService.lastSyncedAt, isNotNull);

      final doc = remoteStore.userDocs['uid-123'];
      expect(doc, isNotNull);
      expect(doc!['account'], {
        'uid': 'uid-123',
        'email': 'learner@example.com',
        'displayName': 'Asha',
        'authProvider': 'google',
        'createdAt': '2026-01-10T08:00:00.000Z',
        'lastLoginAt': '2026-12-08T11:00:00.000Z',
        'appVersion': AppConstants.appVersion,
      });
      expect(doc['preferences'], {
        'name': 'Asha',
        'language': 'ta',
        'preferShorterSessions': true,
        'layoutModeOverride': 'intermediate',
      });
      expect(doc['activeGoal'], {
        'goalMode': 'exam_prep',
        'goalContext': 'IELTS Academic',
        'goals': ['Writing Task 2', 'Reading'],
        'dailyMinutesGoal': 30,
        'examDate': '2027-02-15T00:00:00.000Z',
        'examType': 'competitive',
        'roleSeniority': null,
      });
      expect(doc['secondaryGoals'], [
        {
          'mode': 'career',
          'context': 'Flutter Engineer',
          'topics': ['Dart', 'State Management'],
          'roleSeniority': 'senior',
        },
      ]);
      expect(
        DateTime.tryParse((doc['syncMeta'] as Map)['updatedAt'] as String),
        isNotNull,
      );

      final encoded = jsonEncode(doc).toLowerCase();
      expect(encoded.contains('password'), isFalse);
      expect(encoded.contains('apikey'), isFalse);
      expect(encoded.contains('api_key'), isFalse);
      expect(encoded.contains('resume'), isFalse);
    });

    test('resolves password authProvider when google.com is absent', () async {
      auth.setUser(
        _FakeUser(
          uid: 'uid-pw',
          email: 'pw@example.com',
          displayName: 'Dev',
          providerData: [_FakeUserInfo('password')],
        ),
      );
      await syncService.syncNow();
      final doc = remoteStore.userDocs['uid-pw'];
      expect((doc!['account'] as Map)['authProvider'], 'password');
    });

    test('fetchRemoteSnapshot and restoreFromRemote apply state without upload loop',
        () async {
      late LightweightCloudSyncService hookedSync;
      final hookedProfileRepo = _InMemoryProfileRepository(
        onSyncRequested: () => hookedSync.scheduleSync(),
      );
      final hookedLearnerRepo = _InMemoryLearnerRepository(
        secondaryGoalsStore: secondaryStore,
        onSyncRequested: () => hookedSync.scheduleSync(),
      );
      hookedSync = LightweightCloudSyncService(
        authService: auth,
        profileRepository: hookedProfileRepo,
        learnerRepository: hookedLearnerRepo,
        secondaryGoalsStore: secondaryStore,
        stateStore: stateStore,
        remoteStore: remoteStore,
      );

      remoteStore.userDocs['uid-123'] = {
        'account': {
          'uid': 'uid-123',
          'email': 'learner@example.com',
          'displayName': 'Asha',
          'authProvider': 'google',
        },
        'preferences': {
          'name': 'Asha Rao',
          'language': 'hi',
          'preferShorterSessions': true,
          'layoutModeOverride': 'advanced',
        },
        'activeGoal': {
          'goalMode': 'career',
          'goalContext': 'Staff Mobile Engineer',
          'goals': ['Architecture', 'Testing'],
          'dailyMinutesGoal': 25,
          'roleSeniority': 'senior',
        },
        'secondaryGoals': [
          {
            'mode': 'learning',
            'context': 'Systems Design',
            'topics': ['Caching', 'Queues'],
          },
        ],
        'syncMeta': {
          'updatedAt': '2026-12-08T10:00:00.000Z',
        },
      };

      final snapshot = await hookedSync.fetchRemoteSnapshot('uid-123');
      expect(snapshot, isNotNull);
      expect(snapshot!.goalContext, 'Staff Mobile Engineer');

      final originalUpdatedAt =
          (remoteStore.userDocs['uid-123']!['syncMeta'] as Map)['updatedAt'];
      final writesBeforeRestore = remoteStore.writeCount;
      final restored =
          await hookedSync.restoreFromRemote('uid-123', snapshot: snapshot);
      await Future<void>.delayed(Duration.zero);

      expect(restored, isTrue);
      expect(remoteStore.writeCount, writesBeforeRestore);
      expect(
        (remoteStore.userDocs['uid-123']!['syncMeta'] as Map)['updatedAt'],
        originalUpdatedAt,
      );

      final localProfile = await hookedProfileRepo.getProfile();
      expect(localProfile?.name, 'Asha Rao');
      expect(localProfile?.authUid, 'uid-123');
      expect(localProfile?.authEmail, 'learner@example.com');

      final localSettings = await hookedProfileRepo.getSettings();
      expect(localSettings.language, 'hi');

      final localLearner = await hookedLearnerRepo.getOrCreateProfile();
      expect(localLearner.goalMode, 'career');
      expect(localLearner.goalContext, 'Staff Mobile Engineer');
      expect(hookedLearnerRepo.goalsOf(localLearner), ['Architecture', 'Testing']);
      expect(localLearner.dailyMinutesGoal, 25);
      expect(localLearner.roleSeniority, 'senior');
      expect(localLearner.preferShorterSessions, isTrue);
      expect(localLearner.layoutModeOverride, 'advanced');

      expect(secondaryStore.current, hasLength(1));
      expect(secondaryStore.current.first.context, 'Systems Design');
      expect(hookedSync.hasPendingSync, isFalse);
    });

    test('sets pendingSync on failure and flushes when connectivity returns',
        () async {
      remoteStore.nextWriteError = FirebaseException(
        plugin: 'cloud_firestore',
        code: 'unavailable',
      );
      await learnerRepo.updateProfile(
        goalMode: 'learning',
        goalContext: 'Rust Ownership',
      );

      final failedResult = await syncService.syncNow();
      expect(failedResult, isFalse);
      expect(syncService.hasPendingSync, isTrue);
      expect(remoteStore.userDocs.containsKey('uid-123'), isFalse);

      remoteStore.nextWriteError = null;
      final flushed = await syncService.flushPendingSync();
      expect(flushed, isTrue);
      expect(syncService.hasPendingSync, isFalse);
      expect(
        (remoteStore.userDocs['uid-123']!['activeGoal'] as Map)['goalContext'],
        'Rust Ownership',
      );
    });

    test('deleteAccountAndCloudData deletes cloud data, local state, and Auth user',
        () async {
      remoteStore.userDocs['uid-123'] = {'account': {'uid': 'uid-123'}};
      remoteStore.backupMetadataDocs['uid-123'] = {
        'current': {'saltBase64': 'abc'},
      };
      remoteStore.storageBackupUids.add('uid-123');
      await stateStore.save(
        pendingSync: true,
        lastSyncedAt: DateTime.utc(2026, 12, 8),
        lastSyncedUid: 'uid-123',
      );

      final user = auth.currentUser as _FakeUser;
      await syncService.deleteAccountAndCloudData();

      expect(remoteStore.userDocs.containsKey('uid-123'), isFalse);
      expect(remoteStore.backupMetadataDocs.containsKey('uid-123'), isFalse);
      expect(remoteStore.storageBackupUids.contains('uid-123'), isFalse);
      expect(user.deleted, isTrue);
      expect(auth.signOutCount, 1);
      expect(syncService.hasPendingSync, isFalse);
      expect(syncService.lastSyncedAt, isNull);
      expect(syncService.lastSyncedUid, isNull);
    });

    test('deleteAccountAndCloudData surfaces requires-recent-login cleanly',
        () async {
      final user = auth.currentUser as _FakeUser;
      user.deleteError = FirebaseAuthException(code: 'requires-recent-login');

      await expectLater(
        syncService.deleteAccountAndCloudData(),
        throwsA(isA<AccountDeletionRequiresRecentLoginException>()),
      );
      expect(user.deleted, isFalse);
    });

    test('repository hooks trigger sync when signed in and no-op when signed out',
        () async {
      late LightweightCloudSyncService hookedSync;
      final hookedProfileRepo = _InMemoryProfileRepository(
        onSyncRequested: () => hookedSync.scheduleSync(),
      );
      final hookedLearnerRepo = _InMemoryLearnerRepository(
        secondaryGoalsStore: secondaryStore,
        onSyncRequested: () => hookedSync.scheduleSync(),
      );
      hookedSync = LightweightCloudSyncService(
        authService: auth,
        profileRepository: hookedProfileRepo,
        learnerRepository: hookedLearnerRepo,
        secondaryGoalsStore: secondaryStore,
        stateStore: stateStore,
        remoteStore: remoteStore,
      );

      await hookedProfileRepo.saveProfile('Riya', authUid: 'uid-123');
      await Future<void>.delayed(Duration.zero);
      expect(
        (remoteStore.userDocs['uid-123']!['preferences'] as Map)['name'],
        'Riya',
      );

      await hookedProfileRepo.updateSettings(language: 'te');
      await Future<void>.delayed(Duration.zero);
      expect(
        (remoteStore.userDocs['uid-123']!['preferences'] as Map)['language'],
        'te',
      );

      await hookedLearnerRepo.updateProfile(
        goalMode: 'learning',
        goalContext: 'Linear Algebra',
        goals: ['Eigenvalues'],
      );
      await Future<void>.delayed(Duration.zero);
      expect(
        (remoteStore.userDocs['uid-123']!['activeGoal'] as Map)['goalContext'],
        'Linear Algebra',
      );

      await hookedLearnerRepo.addSecondaryGoal(
        const SavedGoal(
          mode: 'exam_prep',
          context: 'GRE Quant',
          topics: ['Probability'],
        ),
      );
      await Future<void>.delayed(Duration.zero);
      expect(
        remoteStore.userDocs['uid-123']!['secondaryGoals'],
        hasLength(1),
      );

      await hookedLearnerRepo.switchPrimaryGoal(
        const SavedGoal(
          mode: 'exam_prep',
          context: 'GRE Quant',
          topics: ['Probability'],
        ),
      );
      await Future<void>.delayed(Duration.zero);
      final afterSwitch = remoteStore.userDocs['uid-123']!;
      expect((afterSwitch['activeGoal'] as Map)['goalContext'], 'GRE Quant');
      expect(
        ((afterSwitch['secondaryGoals'] as List).first as Map)['context'],
        'Linear Algebra',
      );

      // Signed-out updates must no-op safely without setting pendingSync.
      auth.setUser(null);
      remoteStore.userDocs.clear();
      await hookedLearnerRepo.updateProfile(goalContext: 'Offline Local Only');
      await hookedLearnerRepo.addSecondaryGoal(
        const SavedGoal(mode: 'learning', context: 'Local Topic'),
      );
      await hookedProfileRepo.saveProfile('Local User');
      await hookedProfileRepo.updateSettings(language: 'en');
      await Future<void>.delayed(Duration.zero);

      expect(remoteStore.userDocs, isEmpty);
      expect(hookedSync.hasPendingSync, isFalse);
    });

    test('Riverpod providers wire repositories and sync service without cycles',
        () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final learner = container.read(learnerRepositoryProvider);
      final profile = container.read(profileRepositoryProvider);
      final service = container.read(lightweightCloudSyncServiceProvider);

      expect(learner, isNotNull);
      expect(profile, isNotNull);
      expect(service, isNotNull);
    });
  });
}
