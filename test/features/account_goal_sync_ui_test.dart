import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';

import 'package:ai_quiz_app/core/constants/app_constants.dart';
import 'package:ai_quiz_app/core/guidance/guidance_controller.dart';
import 'package:ai_quiz_app/core/guidance/guidance_preferences_store.dart';
import 'package:ai_quiz_app/core/models/saved_goal.dart';
import 'package:ai_quiz_app/core/providers/app_providers.dart';
import 'package:ai_quiz_app/core/providers/backup_providers.dart';
import 'package:ai_quiz_app/core/providers/firebase_providers.dart';
import 'package:ai_quiz_app/core/providers/session_director_provider.dart';
import 'package:ai_quiz_app/core/providers/study_minutes_provider.dart';
import 'package:ai_quiz_app/core/providers/theme_palette_provider.dart';
import 'package:ai_quiz_app/core/services/ad_service.dart';
import 'package:ai_quiz_app/core/services/agentic/learner_session_action.dart';
import 'package:ai_quiz_app/core/services/agentic/session_director.dart';
import 'package:ai_quiz_app/core/services/ai_status_service.dart';
import 'package:ai_quiz_app/core/services/ai_study_pulse_service.dart';
import 'package:ai_quiz_app/core/services/secondary_goals_store.dart';
import 'package:ai_quiz_app/core/telemetry/telemetry_service.dart';
import 'package:ai_quiz_app/core/theme/rivox_palettes.dart';
import 'package:ai_quiz_app/data/local/isar_service.dart';
import 'package:ai_quiz_app/data/local/models/ai_provider_config.dart';
import 'package:ai_quiz_app/data/local/models/app_settings.dart';
import 'package:ai_quiz_app/data/local/models/career_skill.dart';
import 'package:ai_quiz_app/data/local/models/learner_profile.dart';
import 'package:ai_quiz_app/data/local/models/syllabus.dart';
import 'package:ai_quiz_app/data/local/models/user_profile.dart';
import 'package:ai_quiz_app/data/local/repositories/goal_progress_repository.dart';
import 'package:ai_quiz_app/data/local/repositories/learner_repository.dart';
import 'package:ai_quiz_app/data/local/repositories/profile_repository.dart';
import 'package:ai_quiz_app/data/local/repositories/provider_repository.dart';
import 'package:ai_quiz_app/data/local/repositories/stats_repository.dart';
import 'package:ai_quiz_app/data/remote/ai/orchestrator_decision.dart';
import 'package:ai_quiz_app/data/remote/auth/auth_service.dart';
import 'package:ai_quiz_app/data/remote/backup/lightweight_cloud_sync_service.dart';
import 'package:ai_quiz_app/data/vector/knowledge_vector_store.dart';
import 'package:ai_quiz_app/features/onboarding/presentation/welcome_screen.dart';
import 'package:ai_quiz_app/features/settings/presentation/account_sync_settings_card.dart';
import 'package:ai_quiz_app/features/settings/presentation/settings_hub.dart';
import 'package:ai_quiz_app/features/settings/presentation/settings_screen.dart';
import 'package:ai_quiz_app/l10n/app_localizations.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

class _FakeUserInfo extends Fake implements UserInfo {
  _FakeUserInfo(this.providerId);

  @override
  final String providerId;
}

class _FakeUserMetadata extends Fake implements UserMetadata {
  @override
  DateTime? get creationTime => DateTime.utc(2026, 2, 1, 9);

  @override
  DateTime? get lastSignInTime => DateTime.utc(2026, 12, 8, 12);
}

class _FakeUser extends Fake implements User {
  _FakeUser({
    required this.uid,
    this.email,
    this.displayName,
  });

  @override
  final String uid;

  @override
  final String? email;

  @override
  final String? displayName;

  @override
  List<UserInfo> get providerData => [_FakeUserInfo('google.com')];

  @override
  UserMetadata get metadata => _FakeUserMetadata();

  Object? deleteError;
  bool deleted = false;

  @override
  Future<void> delete() async {
    if (deleteError != null) throw deleteError!;
    deleted = true;
  }
}

class _FakeAuthService extends Fake implements AuthService {
  _FakeAuthService({User? initialUser, User? googleSignInResult})
      : _currentUser = initialUser,
        _googleSignInResult = googleSignInResult;

  User? _currentUser;
  final User? _googleSignInResult;
  final _controller = StreamController<User?>.broadcast();
  int signOutCount = 0;

  @override
  User? get currentUser => _currentUser;

  @override
  bool get isReady => true;

  @override
  Stream<User?> get authStateChanges => _controller.stream;

  @override
  Future<User?> restoreSession() async => _currentUser;

  @override
  Future<User?> signInWithGoogle() async {
    _currentUser = _googleSignInResult;
    _controller.add(_currentUser);
    return _currentUser;
  }

  @override
  Future<void> signOut() async {
    signOutCount++;
    _currentUser = null;
    _controller.add(null);
  }

  void dispose() {
    _controller.close();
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
  _InMemoryLearnerRepository({super.secondaryGoalsStore})
      : _profile = LearnerProfile()
          ..layoutMode = 'beginner'
          ..density = 'comfortable'
          ..layoutModeOverride = 'auto'
          ..goalsJson = '["Dart"]'
          ..preferredFormatsJson = jsonEncode({'quiz': 1.0})
          ..goalMode = 'learning'
          ..goalContext = ''
          ..navOrderJson = jsonEncode(AppConstants.defaultNavOrder)
          ..navAffinityJson = '{}'
          ..skillLevel = 0.2
          ..helpImproveOptIn = false
          ..updatedAt = DateTime.utc(2026, 12, 1),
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

class _FakeGoalProgressRepository extends Fake
    implements GoalProgressRepository {
  int bootstrapSyllabusCalls = 0;
  int bootstrapCareerCalls = 0;
  int clearSyllabusCalls = 0;

  @override
  Future<void> clearCareerSkills() async {}

  @override
  Future<void> clearSyllabus() async {
    clearSyllabusCalls++;
  }

  @override
  Future<void> clearStudyPlan() async {}

  @override
  Future<Syllabus> bootstrapSyllabus({
    required String title,
    required List<String> topics,
    DateTime? examDate,
    String source = 'user',
  }) async {
    bootstrapSyllabusCalls++;
    return Syllabus()
      ..uuid = 'syl-1'
      ..title = title
      ..examDate = examDate
      ..source = source
      ..createdAt = DateTime.now()
      ..updatedAt = DateTime.now();
  }

  @override
  Future<void> regenerateStudyPlan({
    required DateTime examDate,
    required int dailyMinutes,
  }) async {}

  @override
  Future<List<CareerSkill>> bootstrapCareerSkills({
    required String roleTitle,
    required List<String> skills,
    String category = 'technical',
    double targetLevel = 0.8,
  }) async {
    bootstrapCareerCalls++;
    return const [];
  }
}

class _FakeVectorStore extends Fake implements KnowledgeVectorStore {
  final List<String> upsertedTopics = [];

  @override
  Future<void> upsertTopic(String topic) async {
    upsertedTopics.add(topic);
  }
}

class _FakeProviderRepository extends Fake implements ProviderRepository {
  @override
  Future<AiProviderConfig?> ensureBuiltInSeeded() async => null;
}

class _FakeTelemetryService extends Fake implements TelemetryService {
  @override
  Future<void> emit(String name, [Map<String, dynamic>? data]) async {}
}

class _InMemoryRemoteStore implements LightweightCloudRemoteStore {
  final Map<String, Map<String, dynamic>> userDocs = {};
  Object? nextWriteError;

  @override
  bool get isAvailable => true;

  @override
  Future<void> writeUserDoc(String uid, Map<String, dynamic> data) async {
    if (nextWriteError != null) throw nextWriteError!;
    userDocs[uid] = jsonDecode(jsonEncode(data)) as Map<String, dynamic>;
  }

  @override
  Future<Map<String, dynamic>?> readUserDoc(String uid) async {
    final doc = userDocs[uid];
    return doc == null ? null : Map<String, dynamic>.from(doc);
  }

  @override
  Future<void> deleteUserCloudData(String uid) async {
    userDocs.remove(uid);
  }
}

class _FakeGuidanceController extends GuidanceController {
  @override
  GuidancePreferences build() => GuidancePreferences();

  @override
  Future<void> acceptLegal(String version) async {
    state = state.copyWith(legalAcceptedVersion: version);
  }

  @override
  Future<void> markOnboardingDemoQuizCompleted() async {
    state = state.copyWith(onboardingDemoQuizCompletedAt: DateTime.now());
  }
}

class _FakeAiStudyPulseNotifier extends AiStudyPulseNotifier {
  @override
  Future<AiStudyPulseResult> build() async =>
      const AiStudyPulseResult(online: false);
}

class _FakeTodayStudyProgressNotifier extends TodayStudyProgressNotifier {
  @override
  TodayStudyProgress build() => const TodayStudyProgress(0);

  @override
  void refresh() {}
}

class _FakeThemePaletteNotifier extends ThemePaletteNotifier {
  @override
  RivoxPalette build() => RivoxPalette.indigo;
}

class _FakeAdService extends ChangeNotifier implements AdService {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Widget _wrapApp(Widget child, List<dynamic> overrides) {
  return ProviderScope(
    overrides: overrides.cast(),
    child: MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: SingleChildScrollView(child: child)),
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (call) async => Directory.systemTemp.path,
        );
  });

  group('AccountSyncSettingsCard', () {
    late _FakeSecondaryGoalsStore secondaryStore;
    late _InMemoryProfileRepository profileRepo;
    late _InMemoryLearnerRepository learnerRepo;
    late _FakeGoalProgressRepository goalProgressRepo;
    late _FakeVectorStore vectorStore;
    late LightweightSyncStateStore stateStore;
    late _InMemoryRemoteStore remoteStore;

    setUp(() {
      secondaryStore = _FakeSecondaryGoalsStore();
      profileRepo = _InMemoryProfileRepository(
        initialProfile: UserProfile()
          ..name = 'Asha'
          ..createdAt = DateTime.utc(2026, 12, 1),
      );
      learnerRepo = _InMemoryLearnerRepository(
        secondaryGoalsStore: secondaryStore,
      );
      goalProgressRepo = _FakeGoalProgressRepository();
      vectorStore = _FakeVectorStore();
      stateStore = LightweightSyncStateStore.inMemory();
      remoteStore = _InMemoryRemoteStore();
    });

    testWidgets(
      'signed-out user signs in via Google and restores remote profile & goals',
      (tester) async {
        final fakeUser = _FakeUser(
          uid: 'uid-99',
          email: 'asha@example.com',
          displayName: 'Asha',
        );
        final auth = _FakeAuthService(googleSignInResult: fakeUser);
        addTearDown(auth.dispose);

        remoteStore.userDocs['uid-99'] = {
          'account': {'uid': 'uid-99', 'email': 'asha@example.com'},
          'preferences': {'name': 'Asha Cloud', 'language': 'en'},
          'activeGoal': {
            'goalMode': 'exam_prep',
            'goalContext': 'IELTS Academic',
            'goals': ['Writing', 'Reading'],
            'dailyMinutesGoal': 25,
          },
          'secondaryGoals': const [],
        };

        final syncService = LightweightCloudSyncService(
          authService: auth,
          profileRepository: profileRepo,
          learnerRepository: learnerRepo,
          secondaryGoalsStore: secondaryStore,
          stateStore: stateStore,
          remoteStore: remoteStore,
        );

        await tester.pumpWidget(
          _wrapApp(
            const AccountSyncSettingsCard(),
            [
              authServiceProvider.overrideWithValue(auth),
              authStateProvider.overrideWith((_) => auth.authStateChanges),
              lightweightCloudSyncServiceProvider.overrideWith((_) => syncService),
              profileRepositoryProvider.overrideWithValue(profileRepo),
              learnerRepositoryProvider.overrideWithValue(learnerRepo),
              goalProgressRepositoryProvider.overrideWithValue(goalProgressRepo),
              vectorStoreProvider.overrideWithValue(vectorStore),
              todayStudyProgressProvider.overrideWith(
                _FakeTodayStudyProgressNotifier.new,
              ),
              providerRepositoryProvider.overrideWithValue(
                _FakeProviderRepository(),
              ),
            ],
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Continue with Google'), findsOneWidget);
        expect(find.text('Sign in with email'), findsOneWidget);

        await tester.tap(find.text('Continue with Google'));
        await tester.pumpAndSettle();

        expect(find.text('Saved cloud profile found'), findsOneWidget);
        await tester.tap(find.text('Restore from cloud'));
        await tester.pumpAndSettle();

        final restoredLearner = await learnerRepo.getOrCreateProfile();
        expect(restoredLearner.goalMode, 'exam_prep');
        expect(restoredLearner.goalContext, 'IELTS Academic');
        expect(goalProgressRepo.bootstrapSyllabusCalls, 1);
        expect(
          find.text('Signed in as asha@example.com'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'signed-in card triggers manual sync and confirms account deletion',
      (tester) async {
        final fakeUser = _FakeUser(
          uid: 'uid-42',
          email: 'dev@example.com',
          displayName: 'Dev',
        );
        final auth = _FakeAuthService(initialUser: fakeUser);
        addTearDown(auth.dispose);

        final syncService = LightweightCloudSyncService(
          authService: auth,
          profileRepository: profileRepo,
          learnerRepository: learnerRepo,
          secondaryGoalsStore: secondaryStore,
          stateStore: stateStore,
          remoteStore: remoteStore,
        );

        await tester.pumpWidget(
          _wrapApp(
            const AccountSyncSettingsCard(),
            [
              authServiceProvider.overrideWithValue(auth),
              authStateProvider.overrideWith((_) => auth.authStateChanges),
              lightweightCloudSyncServiceProvider.overrideWith((_) => syncService),
              profileRepositoryProvider.overrideWithValue(profileRepo),
              learnerRepositoryProvider.overrideWithValue(learnerRepo),
            ],
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Signed in as dev@example.com'), findsOneWidget);
        expect(find.text('Not synced yet'), findsOneWidget);

        await tester.tap(find.text('Sync now'));
        await tester.pumpAndSettle();

        expect(remoteStore.userDocs['uid-42'], isNotNull);
        expect(
          find.text('Profile and goals synced to your account.'),
          findsOneWidget,
        );

        await tester.tap(find.text('Delete account & cloud data'));
        await tester.pumpAndSettle();

        expect(find.text('Delete account & cloud data?'), findsOneWidget);
        await tester.tap(find.text('Delete account'));
        await tester.pumpAndSettle();

        expect(fakeUser.deleted, isTrue);
        expect(remoteStore.userDocs['uid-42'], isNull);
        expect(find.text('Account and cloud data deleted.'), findsOneWidget);
        expect(find.text('Continue with Google'), findsOneWidget);
      },
    );

    testWidgets(
      'shows recent sign-in dialog when account deletion requires re-auth',
      (tester) async {
        final fakeUser = _FakeUser(
          uid: 'uid-reauth',
          email: 'reauth@example.com',
        )..deleteError = FirebaseAuthException(code: 'requires-recent-login');
        final auth = _FakeAuthService(initialUser: fakeUser);
        addTearDown(auth.dispose);

        final syncService = LightweightCloudSyncService(
          authService: auth,
          profileRepository: profileRepo,
          learnerRepository: learnerRepo,
          secondaryGoalsStore: secondaryStore,
          stateStore: stateStore,
          remoteStore: remoteStore,
        );

        await tester.pumpWidget(
          _wrapApp(
            const AccountSyncSettingsCard(),
            [
              authServiceProvider.overrideWithValue(auth),
              authStateProvider.overrideWith((_) => auth.authStateChanges),
              lightweightCloudSyncServiceProvider.overrideWith((_) => syncService),
              profileRepositoryProvider.overrideWithValue(profileRepo),
              learnerRepositoryProvider.overrideWithValue(learnerRepo),
            ],
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Delete account & cloud data'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Delete account'));
        await tester.pumpAndSettle();

        expect(find.text('Recent sign-in required'), findsOneWidget);
        expect(find.text('Sign out to re-authenticate'), findsOneWidget);
      },
    );

    testWidgets(
      'SettingsScreen(hub: account) always renders Account & Goal Sync card',
      (tester) async {
        final auth = _FakeAuthService();
        addTearDown(auth.dispose);
        final syncService = LightweightCloudSyncService(
          authService: auth,
          profileRepository: profileRepo,
          learnerRepository: learnerRepo,
          secondaryGoalsStore: secondaryStore,
          stateStore: stateStore,
          remoteStore: remoteStore,
        );

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              authServiceProvider.overrideWithValue(auth),
              authStateProvider.overrideWith((_) => auth.authStateChanges),
              lightweightCloudSyncServiceProvider.overrideWith(
                (_) => syncService,
              ),
              profileRepositoryProvider.overrideWithValue(profileRepo),
              learnerRepositoryProvider.overrideWithValue(learnerRepo),
              profileProvider.overrideWith(
                (_) async => await profileRepo.getProfile(),
              ),
              settingsProvider.overrideWith(
                (_) async => await profileRepo.getSettings(),
              ),
              learnerProfileProvider.overrideWith(
                (_) async => await learnerRepo.getOrCreateProfile(),
              ),
              aiProvidersProvider.overrideWith((_) async => const []),
              firebaseConfiguredProvider.overrideWithValue(false),
              themePaletteProvider.overrideWith(_FakeThemePaletteNotifier.new),
              adServiceProvider.overrideWith((_) => _FakeAdService()),
            ],
            child: const MaterialApp(
              locale: Locale('en'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: SettingsScreen(hub: SettingsHub.account),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Account & Goal Sync'), findsOneWidget);
        expect(find.text('Continue with Google'), findsOneWidget);
      },
    );
  });

  group('WelcomeScreen remote restore prompt', () {
    testWidgets(
      'shows restore prompt on Google sign-in and restores into dashboard',
      (tester) async {
        final fakeUser = _FakeUser(
          uid: 'uid-onboard',
          email: 'returning@example.com',
          displayName: 'Riya',
        );
        final auth = _FakeAuthService(googleSignInResult: fakeUser);
        addTearDown(auth.dispose);

        final secondaryStore = _FakeSecondaryGoalsStore();
        final profileRepo = _InMemoryProfileRepository();
        final learnerRepo = _InMemoryLearnerRepository(
          secondaryGoalsStore: secondaryStore,
        );
        final goalProgressRepo = _FakeGoalProgressRepository();
        final vectorStore = _FakeVectorStore();
        final stateStore = LightweightSyncStateStore.inMemory();
        final remoteStore = _InMemoryRemoteStore();
        remoteStore.userDocs['uid-onboard'] = {
          'account': {'uid': 'uid-onboard', 'email': 'returning@example.com'},
          'preferences': {'name': 'Riya', 'language': 'en'},
          'activeGoal': {
            'goalMode': 'career',
            'goalContext': 'Flutter Developer',
            'goals': ['Dart', 'Widgets'],
            'dailyMinutesGoal': 20,
            'roleSeniority': 'mid',
          },
          'secondaryGoals': const [],
        };

        final syncService = LightweightCloudSyncService(
          authService: auth,
          profileRepository: profileRepo,
          learnerRepository: learnerRepo,
          secondaryGoalsStore: secondaryStore,
          stateStore: stateStore,
          remoteStore: remoteStore,
        );

        final router = GoRouter(
          initialLocation: '/welcome',
          routes: [
            GoRoute(
              path: '/welcome',
              builder: (_, _) => const WelcomeScreen(),
            ),
            GoRoute(
              path: '/dashboard',
              builder: (_, _) => const Scaffold(body: Text('DASHBOARD_HOME')),
            ),
          ],
        );
        addTearDown(router.dispose);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              authServiceProvider.overrideWithValue(auth),
              authStateProvider.overrideWith((_) => auth.authStateChanges),
              lightweightCloudSyncServiceProvider.overrideWith(
                (_) => syncService,
              ),
              profileRepositoryProvider.overrideWithValue(profileRepo),
              learnerRepositoryProvider.overrideWithValue(learnerRepo),
              goalProgressRepositoryProvider.overrideWithValue(
                goalProgressRepo,
              ),
              vectorStoreProvider.overrideWithValue(vectorStore),
              providerRepositoryProvider.overrideWithValue(
                _FakeProviderRepository(),
              ),
              telemetryServiceProvider.overrideWithValue(
                _FakeTelemetryService(),
              ),
              guidanceControllerProvider.overrideWith(
                _FakeGuidanceController.new,
              ),
              todayStudyProgressProvider.overrideWith(
                _FakeTodayStudyProgressNotifier.new,
              ),
              dashboardStatsProvider.overrideWith(
                (_) async => const DashboardStats(
                  quizzesAttempted: 0,
                  accuracy: 0,
                  averageScore: 0,
                  topicsCovered: 0,
                  totalQuestionsSolved: 0,
                  currentStreak: 0,
                  longestStreak: 0,
                  weeklyActivity: [],
                  activityTrend: [],
                  difficultyDistribution: {},
                  topicBreakdown: {},
                  recentQuizzes: [],
                ),
              ),
              sessionDirectorProvider.overrideWith(
                (_) async => const SessionDirectorView(
                  session: LearnerSessionAction(
                    kind: LearnerSessionKind.generateQuiz,
                    title: '',
                    reason: '',
                  ),
                ),
              ),
              aiStudyPulseProvider.overrideWith(_FakeAiStudyPulseNotifier.new),
              nextDecisionProvider.overrideWith(
                (_) async => const OrchestratorDecision(
                  action: LearningAction.generateQuiz,
                  reason: '',
                ),
              ),
            ],
            child: MaterialApp.router(
              locale: const Locale('en'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              routerConfig: router,
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          find.text(
            'Back up and sync your profile and learning goals across devices. You can skip this and sign in anytime from Settings.',
          ),
          findsOneWidget,
        );

        await tester.tap(find.text('Continue with Google'));
        await tester.pumpAndSettle();

        expect(find.text('Saved profile and goals found'), findsOneWidget);
        expect(find.text('Restore saved profile & goals'), findsOneWidget);

        await tester.tap(find.text('Restore saved profile & goals'));
        await tester.pumpAndSettle();

        expect(find.text('DASHBOARD_HOME'), findsOneWidget);
        expect(goalProgressRepo.bootstrapCareerCalls, 1);
        expect(vectorStore.upsertedTopics, ['Dart', 'Widgets']);
        final restored = await learnerRepo.getOrCreateProfile();
        expect(restored.goalMode, 'career');
        expect(restored.goalContext, 'Flutter Developer');
      },
    );
  });
}
