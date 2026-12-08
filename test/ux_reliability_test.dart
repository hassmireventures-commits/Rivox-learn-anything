import 'package:ai_quiz_app/core/constants/app_constants.dart';
import 'package:ai_quiz_app/core/personalization/ui_personalization_controller.dart';
import 'package:ai_quiz_app/core/providers/app_providers.dart';
import 'package:ai_quiz_app/core/services/ad_service.dart';
import 'package:ai_quiz_app/core/theme/app_theme.dart';
import 'package:ai_quiz_app/data/local/models/syllabus.dart';
import 'package:ai_quiz_app/data/local/models/user_profile.dart';
import 'package:ai_quiz_app/data/local/repositories/goal_progress_repository.dart';
import 'package:ai_quiz_app/data/local/repositories/profile_repository.dart';
import 'package:ai_quiz_app/features/exam/presentation/mock_create_screen.dart';
import 'package:ai_quiz_app/features/onboarding/presentation/splash_screen.dart';
import 'package:ai_quiz_app/features/support/presentation/support_screen.dart';
import 'package:ai_quiz_app/l10n/app_localizations.dart';
import 'package:ai_quiz_app/shared/widgets/bottom_native_ad_slot.dart';
import 'package:ai_quiz_app/shared/widgets/primary_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeGoalProgressRepo extends Fake implements GoalProgressRepository {
  @override
  Future<Syllabus?> activeSyllabus() async => null;
}

class _FailingProfileRepo extends Fake implements ProfileRepository {
  @override
  Future<UserProfile?> getProfile() async => throw StateError('db read failed');
}

class _FakeAdService extends ChangeNotifier implements AdService {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Widget _wrap(Widget child, {List<dynamic> overrides = const []}) {
  return ProviderScope(
    overrides: overrides.cast(),
    child: MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: child,
    ),
  );
}

void main() {
  testWidgets('MockCreateScreen disables Generate when there are no units (B72)',
      (tester) async {
    await tester.pumpWidget(
      _wrap(
        const MockCreateScreen(),
        overrides: [
          goalProgressRepositoryProvider.overrideWithValue(_FakeGoalProgressRepo()),
          personalizationProvider.overrideWith(
            (ref) => UiPersonalizationState(
              density: ContentDensity.comfortable,
              navOrder: const [],
              recommendations: const [],
              weakTopics: const [],
              degradeCharts: false,
              goalMode: 'exam_prep',
              goalContextLabel: '',
              syllabusCoveragePercent: 0,
              careerReadinessPercent: 0,
              focusTitles: const [],
            ),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.byType(PrimaryButton),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    final button = tester.widget<PrimaryButton>(
      find.byType(PrimaryButton).first,
    );
    expect(button.onPressed, isNull);
    expect(
      find.text('Add syllabus topics in Settings or onboarding first.'),
      findsWidgets,
    );
  });

  testWidgets('SupportScreen copies support email when mailto fails (B89)',
      (tester) async {
    String? copiedText;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copiedText = (call.arguments as Map)['text'] as String?;
        }
        return null;
      },
    );
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/url_launcher'),
      (call) async => false,
    );
    addTearDown(() {
      tester.binding.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, null);
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('plugins.flutter.io/url_launcher'),
        null,
      );
    });

    await tester.pumpWidget(
      _wrap(
        const SupportScreen(),
        overrides: [
          adServiceProvider.overrideWith((ref) => _FakeAdService()),
          adSlotBuilderProvider.overrideWithValue(
            (context, slotId, epoch) => const SizedBox.shrink(),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Report Bug'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Report Bug'));
    await tester.pumpAndSettle();

    expect(copiedText, AppConstants.supportEmail);
    expect(
      find.text('Copied ${AppConstants.supportEmail} to clipboard'),
      findsOneWidget,
    );
  });

  testWidgets('SplashScreen shows error and Retry when profile read fails (B77)',
      (tester) async {
    await tester.pumpWidget(
      _wrap(
        const SplashScreen(),
        overrides: [
          profileRepositoryProvider.overrideWithValue(_FailingProfileRepo()),
        ],
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();

    expect(find.text('Could not load your profile'), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);
  });
}
