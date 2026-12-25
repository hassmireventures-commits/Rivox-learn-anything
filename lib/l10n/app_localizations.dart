import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_bn.dart';
import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_hi.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_ml.dart';
import 'app_localizations_mr.dart';
import 'app_localizations_pt.dart';
import 'app_localizations_ta.dart';
import 'app_localizations_te.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('bn'),
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('hi'),
    Locale('ja'),
    Locale('ml'),
    Locale('mr'),
    Locale('pt'),
    Locale('ta'),
    Locale('te'),
    Locale('zh')
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Rivox'**
  String get appName;

  /// No description provided for @organizationName.
  ///
  /// In en, this message translates to:
  /// **'Hassmire Ventures'**
  String get organizationName;

  /// No description provided for @organizationTagline.
  ///
  /// In en, this message translates to:
  /// **'The AI App for Learning Anything'**
  String get organizationTagline;

  /// No description provided for @splashByOrganization.
  ///
  /// In en, this message translates to:
  /// **'by {organizationName}'**
  String splashByOrganization(String organizationName);

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get navHome;

  /// No description provided for @navAsk.
  ///
  /// In en, this message translates to:
  /// **'Ask'**
  String get navAsk;

  /// No description provided for @navLearn.
  ///
  /// In en, this message translates to:
  /// **'Path'**
  String get navLearn;

  /// No description provided for @navPlay.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get navPlay;

  /// No description provided for @navYou.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get navYou;

  /// No description provided for @navHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get navHistory;

  /// No description provided for @youScreenSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Settings, progress, and support'**
  String get youScreenSubtitle;

  /// No description provided for @youSettingsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'AI, privacy, reminders, and data'**
  String get youSettingsSubtitle;

  /// No description provided for @youHistorySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Quizzes, paths, and activity'**
  String get youHistorySubtitle;

  /// No description provided for @youSupportSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Rate the app or get help'**
  String get youSupportSubtitle;

  /// No description provided for @settingsSupportNoInterstitialHint.
  ///
  /// In en, this message translates to:
  /// **'Support us from the Support screen — no ads while you change trust settings here.'**
  String get settingsSupportNoInterstitialHint;

  /// No description provided for @tourAskTitle.
  ///
  /// In en, this message translates to:
  /// **'Ask Rivox'**
  String get tourAskTitle;

  /// No description provided for @tourAskBody.
  ///
  /// In en, this message translates to:
  /// **'Chat is a full tab now. Attach notes, get quizzes, and edit your plan without hunting for a button.'**
  String get tourAskBody;

  /// No description provided for @tourYouTitle.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get tourYouTitle;

  /// No description provided for @tourYouBody.
  ///
  /// In en, this message translates to:
  /// **'Open settings, full history, and support from one place.'**
  String get tourYouBody;

  /// No description provided for @settingsTooltip.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTooltip;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @commonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// No description provided for @commonSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get commonSave;

  /// No description provided for @commonClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get commonClear;

  /// No description provided for @commonReset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get commonReset;

  /// No description provided for @commonDismiss.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get commonDismiss;

  /// No description provided for @commonEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get commonEdit;

  /// No description provided for @commonDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get commonDelete;

  /// No description provided for @commonRequired.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get commonRequired;

  /// No description provided for @commonNone.
  ///
  /// In en, this message translates to:
  /// **'none'**
  String get commonNone;

  /// No description provided for @commonOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get commonOff;

  /// No description provided for @commonGoHome.
  ///
  /// In en, this message translates to:
  /// **'Go Home'**
  String get commonGoHome;

  /// No description provided for @interviewTtsMute.
  ///
  /// In en, this message translates to:
  /// **'Mute question readout'**
  String get interviewTtsMute;

  /// No description provided for @interviewTtsUnmute.
  ///
  /// In en, this message translates to:
  /// **'Read questions aloud'**
  String get interviewTtsUnmute;

  /// No description provided for @pathMapViewButton.
  ///
  /// In en, this message translates to:
  /// **'Map view'**
  String get pathMapViewButton;

  /// No description provided for @pathListViewButton.
  ///
  /// In en, this message translates to:
  /// **'List view'**
  String get pathListViewButton;

  /// No description provided for @voiceInterviewToneLabel.
  ///
  /// In en, this message translates to:
  /// **'Feedback tone'**
  String get voiceInterviewToneLabel;

  /// No description provided for @voiceInterviewToneStrict.
  ///
  /// In en, this message translates to:
  /// **'Strict'**
  String get voiceInterviewToneStrict;

  /// No description provided for @voiceInterviewToneFriendly.
  ///
  /// In en, this message translates to:
  /// **'Friendly'**
  String get voiceInterviewToneFriendly;

  /// No description provided for @resultsSpeechDeliveryTitle.
  ///
  /// In en, this message translates to:
  /// **'Speech delivery'**
  String get resultsSpeechDeliveryTitle;

  /// No description provided for @resultsSpeechPace.
  ///
  /// In en, this message translates to:
  /// **'{wpm} words/min'**
  String resultsSpeechPace(int wpm);

  /// No description provided for @resultsSpeechFillerWords.
  ///
  /// In en, this message translates to:
  /// **'{count} filler words'**
  String resultsSpeechFillerWords(int count);

  /// No description provided for @cameraScanTitle.
  ///
  /// In en, this message translates to:
  /// **'Scan pages'**
  String get cameraScanTitle;

  /// No description provided for @cameraScanCaptureButton.
  ///
  /// In en, this message translates to:
  /// **'Capture'**
  String get cameraScanCaptureButton;

  /// No description provided for @cameraScanDoneButton.
  ///
  /// In en, this message translates to:
  /// **'Done ({count})'**
  String cameraScanDoneButton(int count);

  /// No description provided for @cameraScanReviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Review scanned text'**
  String get cameraScanReviewTitle;

  /// No description provided for @cameraScanReviewHint.
  ///
  /// In en, this message translates to:
  /// **'Edit anything OCR got wrong before adding it to your library.'**
  String get cameraScanReviewHint;

  /// No description provided for @cameraScanConfirmButton.
  ///
  /// In en, this message translates to:
  /// **'Add to Library'**
  String get cameraScanConfirmButton;

  /// No description provided for @cameraScanPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Camera permission is needed to scan pages.'**
  String get cameraScanPermissionDenied;

  /// No description provided for @cameraScanNoCamera.
  ///
  /// In en, this message translates to:
  /// **'No camera was found on this device.'**
  String get cameraScanNoCamera;

  /// No description provided for @cameraScanInitFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t start the camera. Try again.'**
  String get cameraScanInitFailed;

  /// No description provided for @cameraScanOcrFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t read text from the scanned pages. Try again.'**
  String get cameraScanOcrFailed;

  /// No description provided for @cameraScanEmptyText.
  ///
  /// In en, this message translates to:
  /// **'No text was found. You can still edit this box manually, or go back and retake the photos.'**
  String get cameraScanEmptyText;

  /// No description provided for @rivoxShareModuleButton.
  ///
  /// In en, this message translates to:
  /// **'Share module'**
  String get rivoxShareModuleButton;

  /// No description provided for @rivoxSharePinTitle.
  ///
  /// In en, this message translates to:
  /// **'Your share PIN'**
  String get rivoxSharePinTitle;

  /// No description provided for @rivoxSharePinBody.
  ///
  /// In en, this message translates to:
  /// **'Give this PIN to whoever you\'re sending the file to, separately from the file itself: {pin}. They\'ll need it to open the pack in Rivox.'**
  String rivoxSharePinBody(String pin);

  /// No description provided for @rivoxShareFileButton.
  ///
  /// In en, this message translates to:
  /// **'Share file'**
  String get rivoxShareFileButton;

  /// No description provided for @rivoxImportButton.
  ///
  /// In en, this message translates to:
  /// **'Import shared module'**
  String get rivoxImportButton;

  /// No description provided for @rivoxImportPinPrompt.
  ///
  /// In en, this message translates to:
  /// **'Enter the PIN whoever shared this pack gave you.'**
  String get rivoxImportPinPrompt;

  /// No description provided for @rivoxImportPinLabel.
  ///
  /// In en, this message translates to:
  /// **'6-digit PIN'**
  String get rivoxImportPinLabel;

  /// No description provided for @rivoxImportConfirmButton.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get rivoxImportConfirmButton;

  /// No description provided for @rivoxImportTitleFor.
  ///
  /// In en, this message translates to:
  /// **'\"{title}\" was shared with you'**
  String rivoxImportTitleFor(String title);

  /// No description provided for @rivoxImportReplaceWarning.
  ///
  /// In en, this message translates to:
  /// **'You already have an active learning path. Importing this pack will replace it.'**
  String get rivoxImportReplaceWarning;

  /// No description provided for @rivoxImportReplaceConfirmButton.
  ///
  /// In en, this message translates to:
  /// **'Replace and import'**
  String get rivoxImportReplaceConfirmButton;

  /// No description provided for @rivoxImportSuccess.
  ///
  /// In en, this message translates to:
  /// **'Imported \"{title}\".'**
  String rivoxImportSuccess(String title);

  /// No description provided for @rivoxImportInvalidFile.
  ///
  /// In en, this message translates to:
  /// **'This doesn\'t look like a valid Rivox pack file.'**
  String get rivoxImportInvalidFile;

  /// No description provided for @rivoxImportWrongPin.
  ///
  /// In en, this message translates to:
  /// **'Incorrect PIN, or the file is corrupted.'**
  String get rivoxImportWrongPin;

  /// No description provided for @quizBreakNudge.
  ///
  /// In en, this message translates to:
  /// **'Halfway there. Feel free to take a short break before continuing.'**
  String get quizBreakNudge;

  /// No description provided for @settingsPacingTitle.
  ///
  /// In en, this message translates to:
  /// **'Prefer shorter sessions'**
  String get settingsPacingTitle;

  /// No description provided for @settingsPacingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Get a gentle halfway nudge to take a break during longer quizzes.'**
  String get settingsPacingSubtitle;

  /// No description provided for @shareCardQuizEyebrow.
  ///
  /// In en, this message translates to:
  /// **'QUIZ RESULT'**
  String get shareCardQuizEyebrow;

  /// No description provided for @shareCardPathEyebrow.
  ///
  /// In en, this message translates to:
  /// **'LEARNING PATH'**
  String get shareCardPathEyebrow;

  /// No description provided for @shareCardCorrectLabel.
  ///
  /// In en, this message translates to:
  /// **'correct'**
  String get shareCardCorrectLabel;

  /// No description provided for @shareCardCompleteLabel.
  ///
  /// In en, this message translates to:
  /// **'complete'**
  String get shareCardCompleteLabel;

  /// No description provided for @shareAsImageButton.
  ///
  /// In en, this message translates to:
  /// **'Share as image'**
  String get shareAsImageButton;

  /// No description provided for @authOnboardTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to Rivox'**
  String get authOnboardTitle;

  /// No description provided for @authOnboardSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Back up and sync your profile and learning goals across devices. You can skip this and sign in anytime from Settings.'**
  String get authOnboardSubtitle;

  /// No description provided for @authContinueWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get authContinueWithGoogle;

  /// No description provided for @authOrDivider.
  ///
  /// In en, this message translates to:
  /// **'or'**
  String get authOrDivider;

  /// No description provided for @authEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get authEmailLabel;

  /// No description provided for @authPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get authPasswordLabel;

  /// No description provided for @authShowPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get authShowPassword;

  /// No description provided for @authHidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get authHidePassword;

  /// No description provided for @authSignInButton.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get authSignInButton;

  /// No description provided for @authCreateAccountButton.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get authCreateAccountButton;

  /// No description provided for @authNewHerePrompt.
  ///
  /// In en, this message translates to:
  /// **'New here? Create an account'**
  String get authNewHerePrompt;

  /// No description provided for @authHaveAccountPrompt.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? Sign in'**
  String get authHaveAccountPrompt;

  /// No description provided for @authSkipButton.
  ///
  /// In en, this message translates to:
  /// **'Skip for now'**
  String get authSkipButton;

  /// No description provided for @authSignOutButton.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get authSignOutButton;

  /// No description provided for @authForgotPasswordLink.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get authForgotPasswordLink;

  /// No description provided for @authResetEmailSent.
  ///
  /// In en, this message translates to:
  /// **'Password reset email sent. Check your inbox.'**
  String get authResetEmailSent;

  /// No description provided for @authInvalidEmailError.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get authInvalidEmailError;

  /// No description provided for @authWeakPasswordError.
  ///
  /// In en, this message translates to:
  /// **'Password should be at least 6 characters.'**
  String get authWeakPasswordError;

  /// No description provided for @authSignInError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t sign in. Check your email and password and try again.'**
  String get authSignInError;

  /// No description provided for @authEmailInUseError.
  ///
  /// In en, this message translates to:
  /// **'An account already exists with this email. Try signing in instead.'**
  String get authEmailInUseError;

  /// No description provided for @welcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Rivox'**
  String get welcomeTitle;

  /// No description provided for @welcomeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tell us a little so we can personalize your journey.'**
  String get welcomeSubtitle;

  /// No description provided for @welcomeNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get welcomeNameLabel;

  /// No description provided for @welcomeNameValidation.
  ///
  /// In en, this message translates to:
  /// **'Please enter your name'**
  String get welcomeNameValidation;

  /// No description provided for @welcomeGoalsLabel.
  ///
  /// In en, this message translates to:
  /// **'Goals (comma separated)'**
  String get welcomeGoalsLabel;

  /// No description provided for @welcomeGoalsHint.
  ///
  /// In en, this message translates to:
  /// **'Flutter, Biology, AWS'**
  String get welcomeGoalsHint;

  /// No description provided for @welcomeDailyMinutes.
  ///
  /// In en, this message translates to:
  /// **'Daily minutes: {minutes}'**
  String welcomeDailyMinutes(int minutes);

  /// No description provided for @welcomeMinutesShort.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String welcomeMinutesShort(int minutes);

  /// No description provided for @welcomePreferredLanguage.
  ///
  /// In en, this message translates to:
  /// **'Preferred language'**
  String get welcomePreferredLanguage;

  /// No description provided for @welcomeStartButton.
  ///
  /// In en, this message translates to:
  /// **'Start learning'**
  String get welcomeStartButton;

  /// No description provided for @greetingMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning'**
  String get greetingMorning;

  /// No description provided for @greetingAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon'**
  String get greetingAfternoon;

  /// No description provided for @greetingEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening'**
  String get greetingEvening;

  /// No description provided for @dashboardGreeting.
  ///
  /// In en, this message translates to:
  /// **'{greeting}, {name}'**
  String dashboardGreeting(String greeting, String name);

  /// No description provided for @dashboardLearnerFallback.
  ///
  /// In en, this message translates to:
  /// **'learner'**
  String get dashboardLearnerFallback;

  /// No description provided for @dashboardAddProviderPrompt.
  ///
  /// In en, this message translates to:
  /// **'Add an AI provider to unlock generation'**
  String get dashboardAddProviderPrompt;

  /// No description provided for @dashboardChatIntroTitle.
  ///
  /// In en, this message translates to:
  /// **'Meet your AI study chat'**
  String get dashboardChatIntroTitle;

  /// No description provided for @dashboardChatIntroBody.
  ///
  /// In en, this message translates to:
  /// **'Ask questions about your library, quizzes, or progress. Find it on Home, Learn, and History.'**
  String get dashboardChatIntroBody;

  /// No description provided for @dashboardChatIntroAction.
  ///
  /// In en, this message translates to:
  /// **'Try it'**
  String get dashboardChatIntroAction;

  /// No description provided for @dashboardApiLimitBanner.
  ///
  /// In en, this message translates to:
  /// **'API limit active | retry in {minutes}m {seconds}s'**
  String dashboardApiLimitBanner(int minutes, int seconds);

  /// No description provided for @dashboardLearningPulse.
  ///
  /// In en, this message translates to:
  /// **'Learning pulse'**
  String get dashboardLearningPulse;

  /// No description provided for @dashboardSuggestedTopic.
  ///
  /// In en, this message translates to:
  /// **'Suggested: {topic}'**
  String dashboardSuggestedTopic(String topic);

  /// No description provided for @dashboardContinueLearn.
  ///
  /// In en, this message translates to:
  /// **'Continue on Learn'**
  String get dashboardContinueLearn;

  /// No description provided for @dashboardFocusAreaReason.
  ///
  /// In en, this message translates to:
  /// **'Focus area from your recent quizzes'**
  String get dashboardFocusAreaReason;

  /// No description provided for @dashboardAiUsageToday.
  ///
  /// In en, this message translates to:
  /// **'AI usage today'**
  String get dashboardAiUsageToday;

  /// No description provided for @dashboardUsageEmpty.
  ///
  /// In en, this message translates to:
  /// **'Usage appears after your first AI generation.'**
  String get dashboardUsageEmpty;

  /// No description provided for @dashboardProviderUsage.
  ///
  /// In en, this message translates to:
  /// **'{count} calls | last {latency}ms'**
  String dashboardProviderUsage(int count, int latency);

  /// No description provided for @dashboardSystemHealth.
  ///
  /// In en, this message translates to:
  /// **'System health | errors {errorRate}% | latency {latency}ms'**
  String dashboardSystemHealth(String errorRate, String latency);

  /// No description provided for @dashboardRecentQuizActivity.
  ///
  /// In en, this message translates to:
  /// **'Recent quiz activity'**
  String get dashboardRecentQuizActivity;

  /// No description provided for @dashboardNoQuizzesYet.
  ///
  /// In en, this message translates to:
  /// **'No quizzes yet'**
  String get dashboardNoQuizzesYet;

  /// No description provided for @dashboardRecentQuizRow.
  ///
  /// In en, this message translates to:
  /// **'{difficulty} | {score} | {date}'**
  String dashboardRecentQuizRow(String difficulty, String score, String date);

  /// No description provided for @dashboardSeeAllHistory.
  ///
  /// In en, this message translates to:
  /// **'See all history'**
  String get dashboardSeeAllHistory;

  /// No description provided for @dashboardWeeklyActivity.
  ///
  /// In en, this message translates to:
  /// **'Weekly activity'**
  String get dashboardWeeklyActivity;

  /// No description provided for @dashboardActivityTrend.
  ///
  /// In en, this message translates to:
  /// **'Activity trend'**
  String get dashboardActivityTrend;

  /// No description provided for @dashboardRefreshInsights.
  ///
  /// In en, this message translates to:
  /// **'Refresh insights'**
  String get dashboardRefreshInsights;

  /// No description provided for @dashboardNewQuiz.
  ///
  /// In en, this message translates to:
  /// **'New quiz'**
  String get dashboardNewQuiz;

  /// No description provided for @dashboardAchievementsTitle.
  ///
  /// In en, this message translates to:
  /// **'Achievements'**
  String get dashboardAchievementsTitle;

  /// No description provided for @dashboardProgressHubTitle.
  ///
  /// In en, this message translates to:
  /// **'Progress & achievements'**
  String get dashboardProgressHubTitle;

  /// No description provided for @dashboardProgressHubNoStreak.
  ///
  /// In en, this message translates to:
  /// **'Start a streak today'**
  String get dashboardProgressHubNoStreak;

  /// No description provided for @dashboardProgressHubSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{streak}-day streak · {xp} XP'**
  String dashboardProgressHubSubtitle(int streak, int xp);

  /// No description provided for @dashboardAskShortcutsTitle.
  ///
  /// In en, this message translates to:
  /// **'Or ask Rivox'**
  String get dashboardAskShortcutsTitle;

  /// No description provided for @dashboardAskShortcutsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Quizzes, paths, and what to do next — in chat'**
  String get dashboardAskShortcutsSubtitle;

  /// No description provided for @dashboardAskShortcutToday.
  ///
  /// In en, this message translates to:
  /// **'Plan my day'**
  String get dashboardAskShortcutToday;

  /// No description provided for @dashboardAskShortcutQuiz.
  ///
  /// In en, this message translates to:
  /// **'Quick quiz'**
  String get dashboardAskShortcutQuiz;

  /// No description provided for @dashboardAskShortcutPath.
  ///
  /// In en, this message translates to:
  /// **'Next on my path'**
  String get dashboardAskShortcutPath;

  /// No description provided for @settingsHubStudyTitle.
  ///
  /// In en, this message translates to:
  /// **'Study settings'**
  String get settingsHubStudyTitle;

  /// No description provided for @settingsHubStudySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Goals, daily minutes, reminders, support'**
  String get settingsHubStudySubtitle;

  /// No description provided for @settingsHubAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Account & app'**
  String get settingsHubAccountTitle;

  /// No description provided for @settingsHubAccountSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Profile, theme, language, privacy'**
  String get settingsHubAccountSubtitle;

  /// No description provided for @settingsHubAiTitle.
  ///
  /// In en, this message translates to:
  /// **'AI & library'**
  String get settingsHubAiTitle;

  /// No description provided for @settingsHubAiSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Providers, pacing, library sources'**
  String get settingsHubAiSubtitle;

  /// No description provided for @settingsHubAllSettings.
  ///
  /// In en, this message translates to:
  /// **'All settings'**
  String get settingsHubAllSettings;

  /// No description provided for @nextSessionAskInstead.
  ///
  /// In en, this message translates to:
  /// **'Ask Rivox instead'**
  String get nextSessionAskInstead;

  /// No description provided for @statQuizzes.
  ///
  /// In en, this message translates to:
  /// **'Quizzes'**
  String get statQuizzes;

  /// No description provided for @statAccuracy.
  ///
  /// In en, this message translates to:
  /// **'Accuracy'**
  String get statAccuracy;

  /// No description provided for @statStreak.
  ///
  /// In en, this message translates to:
  /// **'Streak'**
  String get statStreak;

  /// No description provided for @statStreakDays.
  ///
  /// In en, this message translates to:
  /// **'{days}d'**
  String statStreakDays(int days);

  /// No description provided for @statTopics.
  ///
  /// In en, this message translates to:
  /// **'Topics'**
  String get statTopics;

  /// No description provided for @learnFinishCurrentPathFirst.
  ///
  /// In en, this message translates to:
  /// **'Finish your current path before starting a new one'**
  String get learnFinishCurrentPathFirst;

  /// No description provided for @learnYourLearningPath.
  ///
  /// In en, this message translates to:
  /// **'Your learning path'**
  String get learnYourLearningPath;

  /// No description provided for @learnJourneyTitle.
  ///
  /// In en, this message translates to:
  /// **'Your learning journey'**
  String get learnJourneyTitle;

  /// No description provided for @learnContinuePath.
  ///
  /// In en, this message translates to:
  /// **'Continue your path'**
  String get learnContinuePath;

  /// No description provided for @learnPathProgress.
  ///
  /// In en, this message translates to:
  /// **'{title} | {current}/{total} modules'**
  String learnPathProgress(String title, int current, int total);

  /// No description provided for @learnGeneratePath.
  ///
  /// In en, this message translates to:
  /// **'Generate my learning path'**
  String get learnGeneratePath;

  /// No description provided for @learnTopicLabel.
  ///
  /// In en, this message translates to:
  /// **'Topic: {topic}'**
  String learnTopicLabel(String topic);

  /// No description provided for @learnContinueLearning.
  ///
  /// In en, this message translates to:
  /// **'Continue learning'**
  String get learnContinueLearning;

  /// No description provided for @learnPriorityTopics.
  ///
  /// In en, this message translates to:
  /// **'Priority topics'**
  String get learnPriorityTopics;

  /// No description provided for @learnNoPriorityTopics.
  ///
  /// In en, this message translates to:
  /// **'No priority topics yet'**
  String get learnNoPriorityTopics;

  /// No description provided for @learnGenerateFirstPath.
  ///
  /// In en, this message translates to:
  /// **'Generate your first path'**
  String get learnGenerateFirstPath;

  /// No description provided for @learnNeedsAttentionReason.
  ///
  /// In en, this message translates to:
  /// **'Needs attention based on mastery'**
  String get learnNeedsAttentionReason;

  /// No description provided for @learnLearningPaths.
  ///
  /// In en, this message translates to:
  /// **'Learning paths'**
  String get learnLearningPaths;

  /// No description provided for @learnPathsEmpty.
  ///
  /// In en, this message translates to:
  /// **'Generate a path to see modules with videos and docs.'**
  String get learnPathsEmpty;

  /// No description provided for @learnModulesProgress.
  ///
  /// In en, this message translates to:
  /// **'{current}/{total} modules'**
  String learnModulesProgress(int current, int total);

  /// No description provided for @learnPracticeFallback.
  ///
  /// In en, this message translates to:
  /// **'Practice'**
  String get learnPracticeFallback;

  /// No description provided for @studyPathGenerateFirst.
  ///
  /// In en, this message translates to:
  /// **'Generate a learning path first'**
  String get studyPathGenerateFirst;

  /// No description provided for @pathNotFound.
  ///
  /// In en, this message translates to:
  /// **'Path not found'**
  String get pathNotFound;

  /// No description provided for @pathProgressHeader.
  ///
  /// In en, this message translates to:
  /// **'Progress {current}/{total}'**
  String pathProgressHeader(int current, int total, String source);

  /// No description provided for @pathModuleSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{difficulty} | {minutes} min | {status}'**
  String pathModuleSubtitle(String difficulty, int minutes, String status);

  /// No description provided for @pathStatusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get pathStatusCompleted;

  /// No description provided for @pathStatusUpNext.
  ///
  /// In en, this message translates to:
  /// **'Up next'**
  String get pathStatusUpNext;

  /// No description provided for @pathStatusUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get pathStatusUpcoming;

  /// No description provided for @pathPracticeModuleQuiz.
  ///
  /// In en, this message translates to:
  /// **'Practice module quiz'**
  String get pathPracticeModuleQuiz;

  /// No description provided for @pathVideoUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Video unavailable in app'**
  String get pathVideoUnavailable;

  /// No description provided for @pathVideoSearchSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Watch a tutorial video for this module'**
  String get pathVideoSearchSubtitle;

  /// No description provided for @pathVideoSearchButton.
  ///
  /// In en, this message translates to:
  /// **'Search on YouTube'**
  String get pathVideoSearchButton;

  /// No description provided for @pathWatchOnYouTube.
  ///
  /// In en, this message translates to:
  /// **'Watch on YouTube'**
  String get pathWatchOnYouTube;

  /// No description provided for @multiplayerTitle.
  ///
  /// In en, this message translates to:
  /// **'Multiplayer'**
  String get multiplayerTitle;

  /// No description provided for @multiplayerHostTitle.
  ///
  /// In en, this message translates to:
  /// **'Host a Quiz'**
  String get multiplayerHostTitle;

  /// No description provided for @multiplayerHostSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Generate with your API key and invite friends'**
  String get multiplayerHostSubtitle;

  /// No description provided for @multiplayerJoinTitle.
  ///
  /// In en, this message translates to:
  /// **'Join a Room'**
  String get multiplayerJoinTitle;

  /// No description provided for @multiplayerJoinSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter a room ID or scan a QR code'**
  String get multiplayerJoinSubtitle;

  /// No description provided for @multiplayerHostDefaultName.
  ///
  /// In en, this message translates to:
  /// **'Host'**
  String get multiplayerHostDefaultName;

  /// No description provided for @multiplayerCreateRoomFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to create room. Check Firebase configuration.'**
  String get multiplayerCreateRoomFailed;

  /// No description provided for @multiplayerStartQuizFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not start quiz.'**
  String get multiplayerStartQuizFailed;

  /// No description provided for @multiplayerHostRoomTitle.
  ///
  /// In en, this message translates to:
  /// **'Host Room'**
  String get multiplayerHostRoomTitle;

  /// No description provided for @multiplayerUnableToCreateRoom.
  ///
  /// In en, this message translates to:
  /// **'Unable to create room'**
  String get multiplayerUnableToCreateRoom;

  /// No description provided for @multiplayerShareRoomText.
  ///
  /// In en, this message translates to:
  /// **'Join my AI Quiz room!\nRoom ID: {roomId}\nOpen the app and join with this code.\nDeep link: aiquiz://join/{roomId}'**
  String multiplayerShareRoomText(String roomId);

  /// No description provided for @multiplayerRoomReadyTitle.
  ///
  /// In en, this message translates to:
  /// **'Room Ready'**
  String get multiplayerRoomReadyTitle;

  /// No description provided for @multiplayerRoomIdCopied.
  ///
  /// In en, this message translates to:
  /// **'Room ID copied'**
  String get multiplayerRoomIdCopied;

  /// No description provided for @multiplayerCopyRoomId.
  ///
  /// In en, this message translates to:
  /// **'Copy Room ID'**
  String get multiplayerCopyRoomId;

  /// No description provided for @multiplayerPlayersCount.
  ///
  /// In en, this message translates to:
  /// **'Players ({count})'**
  String multiplayerPlayersCount(int count);

  /// No description provided for @multiplayerHostBadge.
  ///
  /// In en, this message translates to:
  /// **'Host'**
  String get multiplayerHostBadge;

  /// No description provided for @multiplayerStartQuiz.
  ///
  /// In en, this message translates to:
  /// **'Start Quiz'**
  String get multiplayerStartQuiz;

  /// No description provided for @multiplayerShareRoom.
  ///
  /// In en, this message translates to:
  /// **'Share Room'**
  String get multiplayerShareRoom;

  /// No description provided for @multiplayerEnterRoomId.
  ///
  /// In en, this message translates to:
  /// **'Enter a room ID'**
  String get multiplayerEnterRoomId;

  /// No description provided for @multiplayerPlayerDefaultName.
  ///
  /// In en, this message translates to:
  /// **'Player'**
  String get multiplayerPlayerDefaultName;

  /// No description provided for @multiplayerJoinFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not join room. Check the ID and Firebase setup.'**
  String get multiplayerJoinFailed;

  /// No description provided for @multiplayerJoinRoomTitle.
  ///
  /// In en, this message translates to:
  /// **'Join Room'**
  String get multiplayerJoinRoomTitle;

  /// No description provided for @multiplayerRoomIdLabel.
  ///
  /// In en, this message translates to:
  /// **'Room ID'**
  String get multiplayerRoomIdLabel;

  /// No description provided for @multiplayerRoomIdHint.
  ///
  /// In en, this message translates to:
  /// **'ABC123'**
  String get multiplayerRoomIdHint;

  /// No description provided for @multiplayerJoinButton.
  ///
  /// In en, this message translates to:
  /// **'Join'**
  String get multiplayerJoinButton;

  /// No description provided for @multiplayerHideScanner.
  ///
  /// In en, this message translates to:
  /// **'Hide scanner'**
  String get multiplayerHideScanner;

  /// No description provided for @multiplayerScanQrCode.
  ///
  /// In en, this message translates to:
  /// **'Scan QR code'**
  String get multiplayerScanQrCode;

  /// No description provided for @multiplayerQuestionProgress.
  ///
  /// In en, this message translates to:
  /// **'{topic} | {current}/{total}'**
  String multiplayerQuestionProgress(String topic, int current, int total);

  /// No description provided for @multiplayerTimerSeconds.
  ///
  /// In en, this message translates to:
  /// **'{seconds} s'**
  String multiplayerTimerSeconds(int seconds);

  /// No description provided for @multiplayerSubmitAnswer.
  ///
  /// In en, this message translates to:
  /// **'Submit Answer'**
  String get multiplayerSubmitAnswer;

  /// No description provided for @multiplayerPlayerScore.
  ///
  /// In en, this message translates to:
  /// **'{name}: {score}'**
  String multiplayerPlayerScore(String name, int score);

  /// No description provided for @multiplayerRoomTitle.
  ///
  /// In en, this message translates to:
  /// **'Room {roomId}'**
  String multiplayerRoomTitle(String roomId);

  /// No description provided for @multiplayerWaitingForHost.
  ///
  /// In en, this message translates to:
  /// **'Waiting for host to start...'**
  String get multiplayerWaitingForHost;

  /// No description provided for @multiplayerLeaderboardTitle.
  ///
  /// In en, this message translates to:
  /// **'Leaderboard'**
  String get multiplayerLeaderboardTitle;

  /// No description provided for @multiplayerFinalScores.
  ///
  /// In en, this message translates to:
  /// **'Final Scores'**
  String get multiplayerFinalScores;

  /// No description provided for @multiplayerRankPrefix.
  ///
  /// In en, this message translates to:
  /// **'#'**
  String get multiplayerRankPrefix;

  /// No description provided for @multiplayerShareResultsText.
  ///
  /// In en, this message translates to:
  /// **'AI Quiz results for {topic}\n{results}'**
  String multiplayerShareResultsText(String topic, String results);

  /// No description provided for @multiplayerShareResults.
  ///
  /// In en, this message translates to:
  /// **'Share Results'**
  String get multiplayerShareResults;

  /// No description provided for @historyClearTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear history?'**
  String get historyClearTitle;

  /// No description provided for @historyClearMessage.
  ///
  /// In en, this message translates to:
  /// **'This permanently deletes all quiz history.'**
  String get historyClearMessage;

  /// No description provided for @historyClearAllTooltip.
  ///
  /// In en, this message translates to:
  /// **'Clear all'**
  String get historyClearAllTooltip;

  /// No description provided for @historySearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search topics'**
  String get historySearchHint;

  /// No description provided for @historyEmpty.
  ///
  /// In en, this message translates to:
  /// **'No quizzes found'**
  String get historyEmpty;

  /// No description provided for @historyShowingCount.
  ///
  /// In en, this message translates to:
  /// **'Showing {loaded} of {total}'**
  String historyShowingCount(int loaded, int total);

  /// No description provided for @historySessionCount.
  ///
  /// In en, this message translates to:
  /// **'{count} sessions'**
  String historySessionCount(int count);

  /// No description provided for @historyAccuracyBadge.
  ///
  /// In en, this message translates to:
  /// **'{accuracy}%'**
  String historyAccuracyBadge(String accuracy);

  /// No description provided for @historyItemSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{difficulty} | {correct}/{total} | {date}'**
  String historyItemSubtitle(String difficulty, int correct, int total, String date);

  /// No description provided for @difficultyAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get difficultyAll;

  /// No description provided for @difficultyEasy.
  ///
  /// In en, this message translates to:
  /// **'Easy'**
  String get difficultyEasy;

  /// No description provided for @difficultyMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get difficultyMedium;

  /// No description provided for @difficultyHard.
  ///
  /// In en, this message translates to:
  /// **'Hard'**
  String get difficultyHard;

  /// No description provided for @difficultyExpert.
  ///
  /// In en, this message translates to:
  /// **'Expert'**
  String get difficultyExpert;

  /// No description provided for @quizNotFound.
  ///
  /// In en, this message translates to:
  /// **'Quiz not found'**
  String get quizNotFound;

  /// No description provided for @quizQuestionProgress.
  ///
  /// In en, this message translates to:
  /// **'Question {current}/{total}'**
  String quizQuestionProgress(int current, int total);

  /// No description provided for @quizOptionSemanticLabel.
  ///
  /// In en, this message translates to:
  /// **'Option {index}: {text}'**
  String quizOptionSemanticLabel(int index, String text);

  /// No description provided for @quizOpenAnswerLabel.
  ///
  /// In en, this message translates to:
  /// **'Your written answer'**
  String get quizOpenAnswerLabel;

  /// No description provided for @quizSubmit.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get quizSubmit;

  /// No description provided for @quizPrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get quizPrevious;

  /// No description provided for @quizFinish.
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get quizFinish;

  /// No description provided for @quizSubmitFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not submit quiz. Please try again.'**
  String get quizSubmitFailed;

  /// No description provided for @quizModuleNotAdvanced.
  ///
  /// In en, this message translates to:
  /// **'Score at least 60% to unlock the next module.'**
  String get quizModuleNotAdvanced;

  /// No description provided for @quizNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get quizNext;

  /// No description provided for @createQuizTopicRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a topic to generate a quiz.'**
  String get createQuizTopicRequired;

  /// No description provided for @createQuizNoProvider.
  ///
  /// In en, this message translates to:
  /// **'Add an AI provider in Settings first.'**
  String get createQuizNoProvider;

  /// No description provided for @createQuizMissingApiKey.
  ///
  /// In en, this message translates to:
  /// **'API key missing for the default provider.'**
  String get createQuizMissingApiKey;

  /// No description provided for @createQuizGenerateFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to generate quiz. Please try again.'**
  String get createQuizGenerateFailed;

  /// No description provided for @createQuizTimeout.
  ///
  /// In en, this message translates to:
  /// **'Quiz generation timed out. Check your connection and try again.'**
  String get createQuizTimeout;

  /// No description provided for @generationCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get generationCancel;

  /// No description provided for @generationCancelled.
  ///
  /// In en, this message translates to:
  /// **'Generation cancelled.'**
  String get generationCancelled;

  /// No description provided for @generationContinueBackground.
  ///
  /// In en, this message translates to:
  /// **'Continue in background'**
  String get generationContinueBackground;

  /// No description provided for @generationBuiltinQuizClamped.
  ///
  /// In en, this message translates to:
  /// **'Using Built-in AI without explanations for faster generation.'**
  String get generationBuiltinQuizClamped;

  /// No description provided for @shellTapAgainToExit.
  ///
  /// In en, this message translates to:
  /// **'Tap again to exit'**
  String get shellTapAgainToExit;

  /// No description provided for @topicOffGoalTitle.
  ///
  /// In en, this message translates to:
  /// **'Topic doesn\'t match your goal'**
  String get topicOffGoalTitle;

  /// No description provided for @topicOffGoalBody.
  ///
  /// In en, this message translates to:
  /// **'Your current goal is {goal}. \"{topic}\" looks unrelated, so generation was blocked.'**
  String topicOffGoalBody(String goal, String topic);

  /// No description provided for @topicBorderlineTitle.
  ///
  /// In en, this message translates to:
  /// **'Is this on-goal?'**
  String get topicBorderlineTitle;

  /// No description provided for @topicBorderlineBody.
  ///
  /// In en, this message translates to:
  /// **'Your goal is {goal}. \"{topic}\" may be only loosely related. Generate anyway?'**
  String topicBorderlineBody(String goal, String topic);

  /// No description provided for @topicBorderlineConfirm.
  ///
  /// In en, this message translates to:
  /// **'Generate anyway'**
  String get topicBorderlineConfirm;

  /// No description provided for @moduleSummarize.
  ///
  /// In en, this message translates to:
  /// **'Summarize module'**
  String get moduleSummarize;

  /// No description provided for @moduleSummaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Module notes'**
  String get moduleSummaryTitle;

  /// No description provided for @moduleSummaryLoading.
  ///
  /// In en, this message translates to:
  /// **'Writing structured notes...'**
  String get moduleSummaryLoading;

  /// No description provided for @moduleSummaryFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not summarize this module. Try again.'**
  String get moduleSummaryFailed;

  /// No description provided for @moduleNotesNoTranscriptFooter.
  ///
  /// In en, this message translates to:
  /// **'Notes are based on the module summary and resources; video captions were unavailable.'**
  String get moduleNotesNoTranscriptFooter;

  /// No description provided for @moduleNotesFromTranscriptFooter.
  ///
  /// In en, this message translates to:
  /// **'Notes are based on the video captions (transcript).'**
  String get moduleNotesFromTranscriptFooter;

  /// No description provided for @moduleNotesRegenerate.
  ///
  /// In en, this message translates to:
  /// **'Regenerate'**
  String get moduleNotesRegenerate;

  /// No description provided for @generationBuiltinPathClamped.
  ///
  /// In en, this message translates to:
  /// **'Using 4 modules for faster Built-in AI.'**
  String get generationBuiltinPathClamped;

  /// No description provided for @generationInProgressStrip.
  ///
  /// In en, this message translates to:
  /// **'Generating in the background...'**
  String get generationInProgressStrip;

  /// No description provided for @generationOpenWhenReady.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get generationOpenWhenReady;

  /// No description provided for @createQuizHostTitle.
  ///
  /// In en, this message translates to:
  /// **'Host Multiplayer Quiz'**
  String get createQuizHostTitle;

  /// No description provided for @createQuizTitle.
  ///
  /// In en, this message translates to:
  /// **'Create Quiz'**
  String get createQuizTitle;

  /// No description provided for @createQuizTopicLabel.
  ///
  /// In en, this message translates to:
  /// **'Topic'**
  String get createQuizTopicLabel;

  /// No description provided for @createQuizTopicHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. a subtopic of your goals'**
  String get createQuizTopicHint;

  /// No description provided for @createQuizTopicHintFromGoals.
  ///
  /// In en, this message translates to:
  /// **'e.g. {examples}'**
  String createQuizTopicHintFromGoals(String examples);

  /// No description provided for @goalTopicsRequired.
  ///
  /// In en, this message translates to:
  /// **'Add at least one topic (comma-separated).'**
  String get goalTopicsRequired;

  /// No description provided for @goalTooVague.
  ///
  /// In en, this message translates to:
  /// **'Tell us a specific subject (for example Python, UPSC History, or product design) — not just “learning”.'**
  String get goalTooVague;

  /// No description provided for @learnPastPathsTitle.
  ///
  /// In en, this message translates to:
  /// **'Completed paths'**
  String get learnPastPathsTitle;

  /// No description provided for @settingsDailyQuizFrequency.
  ///
  /// In en, this message translates to:
  /// **'Daily quizzes per day (max 3)'**
  String get settingsDailyQuizFrequency;

  /// No description provided for @settingsAlarmSound.
  ///
  /// In en, this message translates to:
  /// **'Alarm sound'**
  String get settingsAlarmSound;

  /// No description provided for @settingsAlarmSoundPreviewHint.
  ///
  /// In en, this message translates to:
  /// **'Tap play to preview a sound, then set it below.'**
  String get settingsAlarmSoundPreviewHint;

  /// No description provided for @settingsAlarmSoundPreviewPlay.
  ///
  /// In en, this message translates to:
  /// **'Preview sound'**
  String get settingsAlarmSoundPreviewPlay;

  /// No description provided for @settingsAlarmSoundSet.
  ///
  /// In en, this message translates to:
  /// **'Set sound'**
  String get settingsAlarmSoundSet;

  /// No description provided for @interviewVoiceComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Voice interview (Coming soon)'**
  String get interviewVoiceComingSoon;

  /// No description provided for @interviewVoiceStart.
  ///
  /// In en, this message translates to:
  /// **'Voice interview'**
  String get interviewVoiceStart;

  /// No description provided for @interviewVoiceMicHint.
  ///
  /// In en, this message translates to:
  /// **'Tap the mic and speak your answer'**
  String get interviewVoiceMicHint;

  /// No description provided for @interviewVoiceTapMic.
  ///
  /// In en, this message translates to:
  /// **'Record answer'**
  String get interviewVoiceTapMic;

  /// No description provided for @interviewVoiceStop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get interviewVoiceStop;

  /// No description provided for @interviewVoiceRecording.
  ///
  /// In en, this message translates to:
  /// **'Recording… tap Stop when finished'**
  String get interviewVoiceRecording;

  /// No description provided for @interviewVoiceTranscribing.
  ///
  /// In en, this message translates to:
  /// **'Transcribing your answer…'**
  String get interviewVoiceTranscribing;

  /// No description provided for @interviewVoiceNoKey.
  ///
  /// In en, this message translates to:
  /// **'Voice interview is not available on this build.'**
  String get interviewVoiceNoKey;

  /// No description provided for @interviewVoiceMicDenied.
  ///
  /// In en, this message translates to:
  /// **'Microphone permission is required for voice answers.'**
  String get interviewVoiceMicDenied;

  /// No description provided for @voiceInterviewApiKeyMenuTooltip.
  ///
  /// In en, this message translates to:
  /// **'Speech-to-text API key'**
  String get voiceInterviewApiKeyMenuTooltip;

  /// No description provided for @voiceInterviewApiKeyTitle.
  ///
  /// In en, this message translates to:
  /// **'Your speech-to-text API key'**
  String get voiceInterviewApiKeyTitle;

  /// No description provided for @voiceInterviewApiKeyDescription.
  ///
  /// In en, this message translates to:
  /// **'Uses the same Whisper Large v3 model and endpoint as Built-in — only the key changes. Leave blank to use the built-in key when available.'**
  String get voiceInterviewApiKeyDescription;

  /// No description provided for @voiceInterviewApiKeyHint.
  ///
  /// In en, this message translates to:
  /// **'Paste your NVIDIA API key (nvapi-…)'**
  String get voiceInterviewApiKeyHint;

  /// No description provided for @voiceInterviewApiKeySave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get voiceInterviewApiKeySave;

  /// No description provided for @voiceInterviewApiKeyClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get voiceInterviewApiKeyClear;

  /// No description provided for @voiceInterviewApiKeySaved.
  ///
  /// In en, this message translates to:
  /// **'API key saved.'**
  String get voiceInterviewApiKeySaved;

  /// No description provided for @voiceInterviewApiKeyCleared.
  ///
  /// In en, this message translates to:
  /// **'API key cleared — using built-in key.'**
  String get voiceInterviewApiKeyCleared;

  /// No description provided for @interviewVoiceTranscribeFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not transcribe your answer. Tap Record to try again.'**
  String get interviewVoiceTranscribeFailed;

  /// No description provided for @interviewVoiceAnswerRequired.
  ///
  /// In en, this message translates to:
  /// **'Record your spoken answer before continuing.'**
  String get interviewVoiceAnswerRequired;

  /// No description provided for @voiceInterviewHubTitle.
  ///
  /// In en, this message translates to:
  /// **'Voice interview'**
  String get voiceInterviewHubTitle;

  /// No description provided for @voiceInterviewHubSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Practice with a live mic, live captions, and AI rubric scoring. Pick your interviewer and speak your answers.'**
  String get voiceInterviewHubSubtitle;

  /// No description provided for @voiceInterviewFreeOnce.
  ///
  /// In en, this message translates to:
  /// **'Includes 1 free voice session per install'**
  String get voiceInterviewFreeOnce;

  /// No description provided for @voiceInterviewUsedTitle.
  ///
  /// In en, this message translates to:
  /// **'Free voice session used'**
  String get voiceInterviewUsedTitle;

  /// No description provided for @voiceInterviewUsedBody.
  ///
  /// In en, this message translates to:
  /// **'You have already used your complimentary voice interview on this device. Share feedback below or continue with text-based interview drills.'**
  String get voiceInterviewUsedBody;

  /// No description provided for @voiceInterviewPickInterviewer.
  ///
  /// In en, this message translates to:
  /// **'Choose your interviewer'**
  String get voiceInterviewPickInterviewer;

  /// No description provided for @voiceInterviewPersonaHr.
  ///
  /// In en, this message translates to:
  /// **'HR interviewer'**
  String get voiceInterviewPersonaHr;

  /// No description provided for @voiceInterviewPersonaHrDesc.
  ///
  /// In en, this message translates to:
  /// **'Behavioral STAR questions, culture fit, and leadership scenarios.'**
  String get voiceInterviewPersonaHrDesc;

  /// No description provided for @voiceInterviewPersonaTech.
  ///
  /// In en, this message translates to:
  /// **'Technical interviewer'**
  String get voiceInterviewPersonaTech;

  /// No description provided for @voiceInterviewPersonaTechDesc.
  ///
  /// In en, this message translates to:
  /// **'Open technical questions on systems, architecture, and problem-solving.'**
  String get voiceInterviewPersonaTechDesc;

  /// No description provided for @voiceInterviewBegin.
  ///
  /// In en, this message translates to:
  /// **'Begin voice interview'**
  String get voiceInterviewBegin;

  /// No description provided for @voiceInterviewLiveCaptions.
  ///
  /// In en, this message translates to:
  /// **'Live captions'**
  String get voiceInterviewLiveCaptions;

  /// No description provided for @voiceInterviewListening.
  ///
  /// In en, this message translates to:
  /// **'Listening… speak clearly, then tap Stop'**
  String get voiceInterviewListening;

  /// No description provided for @voiceInterviewLiveCaptionsHint.
  ///
  /// In en, this message translates to:
  /// **'Your speech will appear here as captions after you stop recording.'**
  String get voiceInterviewLiveCaptionsHint;

  /// No description provided for @voiceInterviewCaptionReady.
  ///
  /// In en, this message translates to:
  /// **'Caption ready — tap Next when you are finished.'**
  String get voiceInterviewCaptionReady;

  /// No description provided for @voiceInterviewResultsHrTitle.
  ///
  /// In en, this message translates to:
  /// **'HR interview results'**
  String get voiceInterviewResultsHrTitle;

  /// No description provided for @voiceInterviewResultsTechTitle.
  ///
  /// In en, this message translates to:
  /// **'Technical interview results'**
  String get voiceInterviewResultsTechTitle;

  /// No description provided for @voiceInterviewResultsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Overall rubric score {accuracy}%. Review feedback per question below.'**
  String voiceInterviewResultsSubtitle(int accuracy);

  /// No description provided for @voiceInterviewFeedbackTitle.
  ///
  /// In en, this message translates to:
  /// **'Help us improve voice interview'**
  String get voiceInterviewFeedbackTitle;

  /// No description provided for @voiceInterviewWriteFeedback.
  ///
  /// In en, this message translates to:
  /// **'Write feedback'**
  String get voiceInterviewWriteFeedback;

  /// No description provided for @voiceInterviewReportIssue.
  ///
  /// In en, this message translates to:
  /// **'Report an issue'**
  String get voiceInterviewReportIssue;

  /// No description provided for @voiceInterviewFeedbackSubject.
  ///
  /// In en, this message translates to:
  /// **'Rivox — Voice interview feedback'**
  String get voiceInterviewFeedbackSubject;

  /// No description provided for @voiceInterviewFeedbackBodyPrompt.
  ///
  /// In en, this message translates to:
  /// **'Tell us what worked or what we should improve in voice interview:'**
  String get voiceInterviewFeedbackBodyPrompt;

  /// No description provided for @voiceInterviewReportSubject.
  ///
  /// In en, this message translates to:
  /// **'Rivox — Voice interview issue'**
  String get voiceInterviewReportSubject;

  /// No description provided for @voiceInterviewReportBodyPrompt.
  ///
  /// In en, this message translates to:
  /// **'Describe the issue you hit during voice interview:'**
  String get voiceInterviewReportBodyPrompt;

  /// No description provided for @goalSyllabusRequired.
  ///
  /// In en, this message translates to:
  /// **'Add at least one syllabus topic (comma-separated).'**
  String get goalSyllabusRequired;

  /// No description provided for @goalSkillsRequired.
  ///
  /// In en, this message translates to:
  /// **'Add at least one skill to build (comma-separated).'**
  String get goalSkillsRequired;

  /// No description provided for @topicLanguageNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'Please remove inappropriate language and try again.'**
  String get topicLanguageNotAllowed;

  /// No description provided for @goalRequiredTitle.
  ///
  /// In en, this message translates to:
  /// **'Set your learning goal'**
  String get goalRequiredTitle;

  /// No description provided for @goalRequiredBody.
  ///
  /// In en, this message translates to:
  /// **'Add your topics, syllabus, or skills in Settings so quizzes stay on-goal.'**
  String get goalRequiredBody;

  /// No description provided for @goalRequiredOpenSettings.
  ///
  /// In en, this message translates to:
  /// **'Open goal settings'**
  String get goalRequiredOpenSettings;

  /// No description provided for @createQuizQuestionsCount.
  ///
  /// In en, this message translates to:
  /// **'Questions: {count}'**
  String createQuizQuestionsCount(int count);

  /// No description provided for @createQuizDifficulty.
  ///
  /// In en, this message translates to:
  /// **'Difficulty'**
  String get createQuizDifficulty;

  /// No description provided for @createQuizQuestionType.
  ///
  /// In en, this message translates to:
  /// **'Question Type'**
  String get createQuizQuestionType;

  /// No description provided for @questionTypeMcq.
  ///
  /// In en, this message translates to:
  /// **'MCQ'**
  String get questionTypeMcq;

  /// No description provided for @questionTypeTrueFalse.
  ///
  /// In en, this message translates to:
  /// **'True / False'**
  String get questionTypeTrueFalse;

  /// No description provided for @questionTypeFillBlank.
  ///
  /// In en, this message translates to:
  /// **'Fill in Blank'**
  String get questionTypeFillBlank;

  /// No description provided for @questionTypeMixed.
  ///
  /// In en, this message translates to:
  /// **'Mixed'**
  String get questionTypeMixed;

  /// No description provided for @createQuizTimer.
  ///
  /// In en, this message translates to:
  /// **'Timer'**
  String get createQuizTimer;

  /// No description provided for @createQuizTimerOn.
  ///
  /// In en, this message translates to:
  /// **'{total}s for the whole quiz ({seconds}s × {count} questions)'**
  String createQuizTimerOn(int seconds, int count, int total);

  /// No description provided for @createQuizTimerOption.
  ///
  /// In en, this message translates to:
  /// **'{value}s per question'**
  String createQuizTimerOption(int value);

  /// No description provided for @createQuizRandomizeQuestions.
  ///
  /// In en, this message translates to:
  /// **'Randomize Questions'**
  String get createQuizRandomizeQuestions;

  /// No description provided for @createQuizRandomizeOptions.
  ///
  /// In en, this message translates to:
  /// **'Randomize Options'**
  String get createQuizRandomizeOptions;

  /// No description provided for @createQuizGenerateExplanations.
  ///
  /// In en, this message translates to:
  /// **'Generate Explanations'**
  String get createQuizGenerateExplanations;

  /// No description provided for @createQuizLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get createQuizLanguage;

  /// No description provided for @createQuizLivePreview.
  ///
  /// In en, this message translates to:
  /// **'Live Preview'**
  String get createQuizLivePreview;

  /// No description provided for @createQuizPreviewEmpty.
  ///
  /// In en, this message translates to:
  /// **'Topic | {count} questions | {difficulty}'**
  String createQuizPreviewEmpty(int count, String difficulty);

  /// No description provided for @createQuizPreviewFilled.
  ///
  /// In en, this message translates to:
  /// **'{topic} | {count} questions | {difficulty}'**
  String createQuizPreviewFilled(String topic, int count, String difficulty);

  /// No description provided for @createQuizPreviewDetails.
  ///
  /// In en, this message translates to:
  /// **'{type} | {timer} | {language}'**
  String createQuizPreviewDetails(String type, String timer, String language);

  /// No description provided for @createQuizNoTimer.
  ///
  /// In en, this message translates to:
  /// **'No timer'**
  String get createQuizNoTimer;

  /// No description provided for @createQuizTimerPreview.
  ///
  /// In en, this message translates to:
  /// **'{seconds}s total for the whole quiz'**
  String createQuizTimerPreview(int seconds);

  /// No description provided for @pathGenerationTimeout.
  ///
  /// In en, this message translates to:
  /// **'Learning path generation timed out. Check your connection and try again.'**
  String get pathGenerationTimeout;

  /// No description provided for @generationJobInProgress.
  ///
  /// In en, this message translates to:
  /// **'Another generation is already in progress.'**
  String get generationJobInProgress;

  /// No description provided for @generationRunningInBackground.
  ///
  /// In en, this message translates to:
  /// **'Generation continues in the background. We\'ll notify you when it\'s ready.'**
  String get generationRunningInBackground;

  /// No description provided for @createQuizGenerateButton.
  ///
  /// In en, this message translates to:
  /// **'Generate Quiz'**
  String get createQuizGenerateButton;

  /// No description provided for @resultsShareText.
  ///
  /// In en, this message translates to:
  /// **'I scored {correct}/{total} ({accuracy}%) on \"{topic}\" in Rivox!'**
  String resultsShareText(int correct, int total, String accuracy, String topic);

  /// No description provided for @resultsShareChallengeCta.
  ///
  /// In en, this message translates to:
  /// **'Try this quiz and beat me! Open the link below to start a Quick Quiz with the same topic.'**
  String get resultsShareChallengeCta;

  /// No description provided for @resultsShareGetApp.
  ///
  /// In en, this message translates to:
  /// **'Get Rivox:'**
  String get resultsShareGetApp;

  /// No description provided for @resultsNotFound.
  ///
  /// In en, this message translates to:
  /// **'Results not found'**
  String get resultsNotFound;

  /// No description provided for @resultsTitle.
  ///
  /// In en, this message translates to:
  /// **'Results'**
  String get resultsTitle;

  /// No description provided for @resultsAccuracyDisplay.
  ///
  /// In en, this message translates to:
  /// **'{accuracy}%'**
  String resultsAccuracyDisplay(String accuracy);

  /// No description provided for @resultsMeta.
  ///
  /// In en, this message translates to:
  /// **'{difficulty} | {count} questions'**
  String resultsMeta(String difficulty, int count);

  /// No description provided for @resultsCorrect.
  ///
  /// In en, this message translates to:
  /// **'Correct'**
  String get resultsCorrect;

  /// No description provided for @resultsWrong.
  ///
  /// In en, this message translates to:
  /// **'Wrong'**
  String get resultsWrong;

  /// No description provided for @resultsTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get resultsTime;

  /// No description provided for @resultsTimeFormat.
  ///
  /// In en, this message translates to:
  /// **'{minutes}m {seconds}s'**
  String resultsTimeFormat(int minutes, int seconds);

  /// No description provided for @resultsExplanations.
  ///
  /// In en, this message translates to:
  /// **'Explanations'**
  String get resultsExplanations;

  /// No description provided for @resultsQuestionTitle.
  ///
  /// In en, this message translates to:
  /// **'Q{number}. {question}'**
  String resultsQuestionTitle(int number, String question);

  /// No description provided for @resultsYourAnswer.
  ///
  /// In en, this message translates to:
  /// **'Your answer: {answer}'**
  String resultsYourAnswer(String answer);

  /// No description provided for @resultsNoAnswer.
  ///
  /// In en, this message translates to:
  /// **'Not answered'**
  String get resultsNoAnswer;

  /// No description provided for @resultsCorrectAnswer.
  ///
  /// In en, this message translates to:
  /// **'Correct: {answer}'**
  String resultsCorrectAnswer(String answer);

  /// No description provided for @resultsGenerateNewQuiz.
  ///
  /// In en, this message translates to:
  /// **'Generate New Quiz'**
  String get resultsGenerateNewQuiz;

  /// No description provided for @resultsShareScore.
  ///
  /// In en, this message translates to:
  /// **'Share Score'**
  String get resultsShareScore;

  /// No description provided for @settingsLearnerFallback.
  ///
  /// In en, this message translates to:
  /// **'Learner'**
  String get settingsLearnerFallback;

  /// No description provided for @settingsTapToRename.
  ///
  /// In en, this message translates to:
  /// **'Tap to rename'**
  String get settingsTapToRename;

  /// No description provided for @settingsAiProviders.
  ///
  /// In en, this message translates to:
  /// **'AI Providers'**
  String get settingsAiProviders;

  /// No description provided for @settingsNoProviders.
  ///
  /// In en, this message translates to:
  /// **'No providers configured'**
  String get settingsNoProviders;

  /// No description provided for @settingsProvidersSummary.
  ///
  /// In en, this message translates to:
  /// **'{count} saved | default: {name}'**
  String settingsProvidersSummary(int count, String name);

  /// No description provided for @settingsSupportTitle.
  ///
  /// In en, this message translates to:
  /// **'Support Rivox'**
  String get settingsSupportTitle;

  /// No description provided for @settingsSupportSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Watch an ad, donate, or send feedback'**
  String get settingsSupportSubtitle;

  /// No description provided for @settingsThanksForSupport.
  ///
  /// In en, this message translates to:
  /// **'Thanks for supporting Rivox!'**
  String get settingsThanksForSupport;

  /// No description provided for @settingsLoadingAd.
  ///
  /// In en, this message translates to:
  /// **'Loading ad...'**
  String get settingsLoadingAd;

  /// No description provided for @settingsWatchAdToSupport.
  ///
  /// In en, this message translates to:
  /// **'Watch ad to support'**
  String get settingsWatchAdToSupport;

  /// No description provided for @settingsHelpImproveTitle.
  ///
  /// In en, this message translates to:
  /// **'Help improve Rivox'**
  String get settingsHelpImproveTitle;

  /// No description provided for @settingsHelpImproveSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Share anonymized learning signals and app usage analytics'**
  String get settingsHelpImproveSubtitle;

  /// No description provided for @settingsAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsAppearance;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @settingsLanguageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'App interface and AI content language'**
  String get settingsLanguageSubtitle;

  /// No description provided for @languageChangeConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Change language?'**
  String get languageChangeConfirmTitle;

  /// No description provided for @languageChangeConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Switch the app interface to {language}?'**
  String languageChangeConfirmBody(String language);

  /// No description provided for @languageChangeConfirmAction.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get languageChangeConfirmAction;

  /// No description provided for @languageFontDownloadTitle.
  ///
  /// In en, this message translates to:
  /// **'Download fonts?'**
  String get languageFontDownloadTitle;

  /// No description provided for @languageFontDownloadBody.
  ///
  /// In en, this message translates to:
  /// **'This language needs extra fonts so text displays clearly (a few MB). Download now?'**
  String get languageFontDownloadBody;

  /// No description provided for @languageFontDownloadAction.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get languageFontDownloadAction;

  /// No description provided for @languageFontDownloadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not download fonts. Check your connection and try again.'**
  String get languageFontDownloadFailed;

  /// No description provided for @languageFontDownloadSuccess.
  ///
  /// In en, this message translates to:
  /// **'Fonts ready for this language.'**
  String get languageFontDownloadSuccess;

  /// No description provided for @languageFontDownloadProgress.
  ///
  /// In en, this message translates to:
  /// **'Downloading fonts...'**
  String get languageFontDownloadProgress;

  /// No description provided for @settingsReminderPermissionTitle.
  ///
  /// In en, this message translates to:
  /// **'Allow notifications'**
  String get settingsReminderPermissionTitle;

  /// No description provided for @settingsReminderPermissionRationale.
  ///
  /// In en, this message translates to:
  /// **'Reminders need notification permission so we can alert you at the times you choose.'**
  String get settingsReminderPermissionRationale;

  /// No description provided for @settingsReminderPermissionContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get settingsReminderPermissionContinue;

  /// No description provided for @settingsReminderPermissionOpenSettings.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get settingsReminderPermissionOpenSettings;

  /// No description provided for @settingsReminderPermissionPermanentlyDenied.
  ///
  /// In en, this message translates to:
  /// **'Notifications are blocked. Enable them in system settings to use reminders.'**
  String get settingsReminderPermissionPermanentlyDenied;

  /// No description provided for @settingsHelpImproveLearnMoreTitle.
  ///
  /// In en, this message translates to:
  /// **'About anonymized signals'**
  String get settingsHelpImproveLearnMoreTitle;

  /// No description provided for @settingsHelpImproveLearnMoreBody.
  ///
  /// In en, this message translates to:
  /// **'When enabled, Rivox may share anonymous usage signals (such as feature usage counts and crash-free metrics) to improve the app. This does not include your quizzes, API keys, personal library files, or identifiable account data.'**
  String get settingsHelpImproveLearnMoreBody;

  /// No description provided for @settingsAiTokensTodayLabel.
  ///
  /// In en, this message translates to:
  /// **'{count} tokens today'**
  String settingsAiTokensTodayLabel(int count);

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @settingsExportData.
  ///
  /// In en, this message translates to:
  /// **'Export Data'**
  String get settingsExportData;

  /// No description provided for @settingsExportSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Backup quizzes and stats (no API keys)'**
  String get settingsExportSubtitle;

  /// No description provided for @settingsImportData.
  ///
  /// In en, this message translates to:
  /// **'Import Data'**
  String get settingsImportData;

  /// No description provided for @settingsImportChallenge.
  ///
  /// In en, this message translates to:
  /// **'Import challenge'**
  String get settingsImportChallenge;

  /// No description provided for @settingsImportChallengeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Play a friend\'s shared quiz questions'**
  String get settingsImportChallengeSubtitle;

  /// No description provided for @settingsImportChallengeReady.
  ///
  /// In en, this message translates to:
  /// **'Challenge loaded - good luck!'**
  String get settingsImportChallengeReady;

  /// No description provided for @settingsImportChallengeFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not import challenge: {error}'**
  String settingsImportChallengeFailed(String error);

  /// No description provided for @settingsResetApplication.
  ///
  /// In en, this message translates to:
  /// **'Reset Application'**
  String get settingsResetApplication;

  /// No description provided for @settingsAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settingsAbout;

  /// No description provided for @settingsAboutVersion.
  ///
  /// In en, this message translates to:
  /// **'{appName} v{version}'**
  String settingsAboutVersion(String appName, String version);

  /// No description provided for @settingsPrivacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get settingsPrivacyPolicy;

  /// No description provided for @settingsTerms.
  ///
  /// In en, this message translates to:
  /// **'Terms'**
  String get settingsTerms;

  /// No description provided for @settingsRenameTitle.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get settingsRenameTitle;

  /// No description provided for @settingsNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get settingsNameLabel;

  /// No description provided for @settingsBackupShareText.
  ///
  /// In en, this message translates to:
  /// **'Rivox backup'**
  String get settingsBackupShareText;

  /// No description provided for @settingsExportFailed.
  ///
  /// In en, this message translates to:
  /// **'Export failed: {error}'**
  String settingsExportFailed(String error);

  /// No description provided for @settingsImportComplete.
  ///
  /// In en, this message translates to:
  /// **'Import complete. Re-add API keys in AI Providers.'**
  String get settingsImportComplete;

  /// No description provided for @settingsImportFailed.
  ///
  /// In en, this message translates to:
  /// **'Import failed: {error}'**
  String settingsImportFailed(String error);

  /// No description provided for @settingsResetTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset Application?'**
  String get settingsResetTitle;

  /// No description provided for @settingsResetMessage.
  ///
  /// In en, this message translates to:
  /// **'This deletes all local data and API keys. This cannot be undone.'**
  String get settingsResetMessage;

  /// No description provided for @providersTitle.
  ///
  /// In en, this message translates to:
  /// **'AI Providers'**
  String get providersTitle;

  /// No description provided for @providersAddButton.
  ///
  /// In en, this message translates to:
  /// **'Add Provider'**
  String get providersAddButton;

  /// No description provided for @providersEmptyState.
  ///
  /// In en, this message translates to:
  /// **'Add your first AI provider.\nYour API key stays on this device.'**
  String get providersEmptyState;

  /// No description provided for @providersDefaultBadge.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get providersDefaultBadge;

  /// No description provided for @providersSetDefault.
  ///
  /// In en, this message translates to:
  /// **'Set Default'**
  String get providersSetDefault;

  /// No description provided for @providersAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add Provider'**
  String get providersAddTitle;

  /// No description provided for @providersEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Provider'**
  String get providersEditTitle;

  /// No description provided for @providersProviderLabel.
  ///
  /// In en, this message translates to:
  /// **'Provider'**
  String get providersProviderLabel;

  /// No description provided for @providersDisplayName.
  ///
  /// In en, this message translates to:
  /// **'Display name'**
  String get providersDisplayName;

  /// No description provided for @providersApiKey.
  ///
  /// In en, this message translates to:
  /// **'API Key'**
  String get providersApiKey;

  /// No description provided for @providersApiKeyOptional.
  ///
  /// In en, this message translates to:
  /// **'API Key (leave blank to keep)'**
  String get providersApiKeyOptional;

  /// No description provided for @providersApiKeyRequired.
  ///
  /// In en, this message translates to:
  /// **'API key is required'**
  String get providersApiKeyRequired;

  /// No description provided for @providersBaseUrl.
  ///
  /// In en, this message translates to:
  /// **'Base URL'**
  String get providersBaseUrl;

  /// No description provided for @providersBaseUrlHint.
  ///
  /// In en, this message translates to:
  /// **'Optional override'**
  String get providersBaseUrlHint;

  /// No description provided for @providersBaseUrlRequired.
  ///
  /// In en, this message translates to:
  /// **'Base URL required for custom providers'**
  String get providersBaseUrlRequired;

  /// No description provided for @providersDefaultModel.
  ///
  /// In en, this message translates to:
  /// **'Default model'**
  String get providersDefaultModel;

  /// No description provided for @providersSaveButton.
  ///
  /// In en, this message translates to:
  /// **'Save Provider'**
  String get providersSaveButton;

  /// No description provided for @providersSavedSnackbar.
  ///
  /// In en, this message translates to:
  /// **'Provider saved on this device'**
  String get providersSavedSnackbar;

  /// No description provided for @providersSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save provider: {error}'**
  String providersSaveFailed(String error);

  /// No description provided for @providersTestConnection.
  ///
  /// In en, this message translates to:
  /// **'Test connection'**
  String get providersTestConnection;

  /// No description provided for @providersConnectionOk.
  ///
  /// In en, this message translates to:
  /// **'Connection successful'**
  String get providersConnectionOk;

  /// No description provided for @providersTesting.
  ///
  /// In en, this message translates to:
  /// **'Testing connection...'**
  String get providersTesting;

  /// No description provided for @providersTestGreetingTitle.
  ///
  /// In en, this message translates to:
  /// **'AI connection test'**
  String get providersTestGreetingTitle;

  /// No description provided for @providersTestGreetingSent.
  ///
  /// In en, this message translates to:
  /// **'You sent: Hi'**
  String get providersTestGreetingSent;

  /// No description provided for @providersTestGreetingReply.
  ///
  /// In en, this message translates to:
  /// **'AI replied:'**
  String get providersTestGreetingReply;

  /// No description provided for @supportAdNotReady.
  ///
  /// In en, this message translates to:
  /// **'Ad not ready yet. Try again in a moment.'**
  String get supportAdNotReady;

  /// No description provided for @supportThanksReward.
  ///
  /// In en, this message translates to:
  /// **'Thanks for your support! (+{amount} {type})'**
  String supportThanksReward(int amount, String type);

  /// No description provided for @supportTitle.
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get supportTitle;

  /// No description provided for @supportHeadline.
  ///
  /// In en, this message translates to:
  /// **'Help keep Rivox free'**
  String get supportHeadline;

  /// No description provided for @supportSubheadline.
  ///
  /// In en, this message translates to:
  /// **'No forced ads. Support only if you want to.'**
  String get supportSubheadline;

  /// No description provided for @supportWatchVideoTitle.
  ///
  /// In en, this message translates to:
  /// **'Watch Sponsored Video'**
  String get supportWatchVideoTitle;

  /// No description provided for @supportLoadingAd.
  ///
  /// In en, this message translates to:
  /// **'Loading ad...'**
  String get supportLoadingAd;

  /// No description provided for @supportAdReady.
  ///
  /// In en, this message translates to:
  /// **'Video ad ready - tap to watch'**
  String get supportAdReady;

  /// No description provided for @supportAdUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Ad loading... tap again shortly'**
  String get supportAdUnavailable;

  /// No description provided for @supportDonateTitle.
  ///
  /// In en, this message translates to:
  /// **'Donate'**
  String get supportDonateTitle;

  /// No description provided for @supportDonateSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Buy me a coffee'**
  String get supportDonateSubtitle;

  /// No description provided for @supportRateTitle.
  ///
  /// In en, this message translates to:
  /// **'Rate App'**
  String get supportRateTitle;

  /// No description provided for @supportRateSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Share your feedback on the Play Store'**
  String get supportRateSubtitle;

  /// No description provided for @supportPlayStoreUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Play Store listing will be available after release.'**
  String get supportPlayStoreUnavailable;

  /// No description provided for @supportShareTitle.
  ///
  /// In en, this message translates to:
  /// **'Share App'**
  String get supportShareTitle;

  /// No description provided for @supportShareSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tell a friend'**
  String get supportShareSubtitle;

  /// No description provided for @supportShareText.
  ///
  /// In en, this message translates to:
  /// **'Check out Rivox - adaptive learning with your own AI keys!'**
  String get supportShareText;

  /// No description provided for @supportReportBugTitle.
  ///
  /// In en, this message translates to:
  /// **'Report Bug'**
  String get supportReportBugTitle;

  /// No description provided for @supportReportBugSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Help us improve'**
  String get supportReportBugSubtitle;

  /// No description provided for @supportBugEmailSubject.
  ///
  /// In en, this message translates to:
  /// **'Rivox Bug Report'**
  String get supportBugEmailSubject;

  /// No description provided for @supportBugEmailBody.
  ///
  /// In en, this message translates to:
  /// **'Describe the bug:\n\n'**
  String get supportBugEmailBody;

  /// No description provided for @supportFeatureRequestTitle.
  ///
  /// In en, this message translates to:
  /// **'Request Feature'**
  String get supportFeatureRequestTitle;

  /// No description provided for @supportFeatureRequestSubtitle.
  ///
  /// In en, this message translates to:
  /// **'We read every idea'**
  String get supportFeatureRequestSubtitle;

  /// No description provided for @supportFeatureEmailSubject.
  ///
  /// In en, this message translates to:
  /// **'Rivox Feature Request'**
  String get supportFeatureEmailSubject;

  /// No description provided for @supportFeatureEmailBody.
  ///
  /// In en, this message translates to:
  /// **'Feature idea:\n\n'**
  String get supportFeatureEmailBody;

  /// No description provided for @supportFaqTitle.
  ///
  /// In en, this message translates to:
  /// **'FAQ'**
  String get supportFaqTitle;

  /// No description provided for @supportFaqApiKeyQuestion.
  ///
  /// In en, this message translates to:
  /// **'Where is my API key stored?'**
  String get supportFaqApiKeyQuestion;

  /// No description provided for @supportFaqApiKeyAnswer.
  ///
  /// In en, this message translates to:
  /// **'Only on your device using encrypted secure storage. Keys are never uploaded.'**
  String get supportFaqApiKeyAnswer;

  /// No description provided for @supportFaqAccountQuestion.
  ///
  /// In en, this message translates to:
  /// **'Do I need an account?'**
  String get supportFaqAccountQuestion;

  /// No description provided for @supportFaqAccountAnswer.
  ///
  /// In en, this message translates to:
  /// **'No. Quizzes and learning paths work on this device. Add an AI provider when you want personalized generation.'**
  String get supportFaqAccountAnswer;

  /// No description provided for @supportFaqAdsQuestion.
  ///
  /// In en, this message translates to:
  /// **'Are there forced ads?'**
  String get supportFaqAdsQuestion;

  /// No description provided for @supportFaqAdsAnswer.
  ///
  /// In en, this message translates to:
  /// **'No forced full-screen ads. A small banner may appear on quiz results. You can optionally watch an ad from Settings or Support.'**
  String get supportFaqAdsAnswer;

  /// No description provided for @supportFaqProvidersQuestion.
  ///
  /// In en, this message translates to:
  /// **'Which AI providers work?'**
  String get supportFaqProvidersQuestion;

  /// No description provided for @supportFaqProvidersAnswer.
  ///
  /// In en, this message translates to:
  /// **'OpenAI, Gemini, Claude, Grok, DeepSeek, OpenRouter, and any OpenAI-compatible endpoint.'**
  String get supportFaqProvidersAnswer;

  /// No description provided for @apiLimitBarrierLabel.
  ///
  /// In en, this message translates to:
  /// **'API limit'**
  String get apiLimitBarrierLabel;

  /// No description provided for @apiLimitTitle.
  ///
  /// In en, this message translates to:
  /// **'API limit reached'**
  String get apiLimitTitle;

  /// No description provided for @apiLimitTryAgainIn.
  ///
  /// In en, this message translates to:
  /// **'Try again in {duration}'**
  String apiLimitTryAgainIn(String duration);

  /// No description provided for @apiLimitTryAgainNow.
  ///
  /// In en, this message translates to:
  /// **'You can try again now'**
  String get apiLimitTryAgainNow;

  /// No description provided for @durationMinutesSeconds.
  ///
  /// In en, this message translates to:
  /// **'{minutes}m {seconds}s'**
  String durationMinutesSeconds(int minutes, int seconds);

  /// No description provided for @durationSecondsOnly.
  ///
  /// In en, this message translates to:
  /// **'{seconds}s'**
  String durationSecondsOnly(int seconds);

  /// No description provided for @apiLimitAddProvider.
  ///
  /// In en, this message translates to:
  /// **'Add another provider'**
  String get apiLimitAddProvider;

  /// No description provided for @apiLimitUseFallback.
  ///
  /// In en, this message translates to:
  /// **'Use fallback provider'**
  String get apiLimitUseFallback;

  /// No description provided for @generationQuizConnecting.
  ///
  /// In en, this message translates to:
  /// **'Connecting to your AI tutor...'**
  String get generationQuizConnecting;

  /// No description provided for @generationQuizReadingPattern.
  ///
  /// In en, this message translates to:
  /// **'Reading your learning pattern...'**
  String get generationQuizReadingPattern;

  /// No description provided for @generationQuizCrafting.
  ///
  /// In en, this message translates to:
  /// **'Crafting questions just for you...'**
  String get generationQuizCrafting;

  /// No description provided for @generationQuizPolishing.
  ///
  /// In en, this message translates to:
  /// **'Polishing explanations...'**
  String get generationQuizPolishing;

  /// No description provided for @generationQuizChecking.
  ///
  /// In en, this message translates to:
  /// **'Double-checking facts...'**
  String get generationQuizChecking;

  /// No description provided for @generationQuizAlmostReady.
  ///
  /// In en, this message translates to:
  /// **'Almost ready - hang tight!'**
  String get generationQuizAlmostReady;

  /// No description provided for @generationPathMapping.
  ///
  /// In en, this message translates to:
  /// **'Mapping your learning journey...'**
  String get generationPathMapping;

  /// No description provided for @generationPathScanningDocs.
  ///
  /// In en, this message translates to:
  /// **'Scanning official documentation...'**
  String get generationPathScanningDocs;

  /// No description provided for @generationPathCurating.
  ///
  /// In en, this message translates to:
  /// **'Curating trusted resources...'**
  String get generationPathCurating;

  /// No description provided for @generationPathFindingVideos.
  ///
  /// In en, this message translates to:
  /// **'Finding the best video lessons...'**
  String get generationPathFindingVideos;

  /// No description provided for @generationPathSequencing.
  ///
  /// In en, this message translates to:
  /// **'Sequencing modules for you...'**
  String get generationPathSequencing;

  /// No description provided for @generationPathBuilding.
  ///
  /// In en, this message translates to:
  /// **'Building your personalized path...'**
  String get generationPathBuilding;

  /// No description provided for @routerPageNotFound.
  ///
  /// In en, this message translates to:
  /// **'Page not found: {uri}'**
  String routerPageNotFound(String uri);

  /// No description provided for @quizKindQuick.
  ///
  /// In en, this message translates to:
  /// **'Quick Quiz'**
  String get quizKindQuick;

  /// No description provided for @quizKindModule.
  ///
  /// In en, this message translates to:
  /// **'Module Quiz'**
  String get quizKindModule;

  /// No description provided for @quizKindMultiplayer.
  ///
  /// In en, this message translates to:
  /// **'Multiplayer'**
  String get quizKindMultiplayer;

  /// No description provided for @quizKindMock.
  ///
  /// In en, this message translates to:
  /// **'Mock exam'**
  String get quizKindMock;

  /// No description provided for @quizKindInterview.
  ///
  /// In en, this message translates to:
  /// **'Interview drill'**
  String get quizKindInterview;

  /// No description provided for @quizKindDaily.
  ///
  /// In en, this message translates to:
  /// **'Quiz of the day'**
  String get quizKindDaily;

  /// No description provided for @historyFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get historyFilterAll;

  /// No description provided for @historyEmptyFiltered.
  ///
  /// In en, this message translates to:
  /// **'No {kind} quizzes yet'**
  String historyEmptyFiltered(String kind);

  /// No description provided for @historyEmptyCta.
  ///
  /// In en, this message translates to:
  /// **'Start a quiz'**
  String get historyEmptyCta;

  /// No description provided for @createQuizQuickSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Ad-hoc practice on any topic - not tied to your learning path.'**
  String get createQuizQuickSubtitle;

  /// No description provided for @pathModuleQuiz.
  ///
  /// In en, this message translates to:
  /// **'Module quiz'**
  String get pathModuleQuiz;

  /// No description provided for @pathModuleLocked.
  ///
  /// In en, this message translates to:
  /// **'Complete the previous module first'**
  String get pathModuleLocked;

  /// No description provided for @resultsNewQuickQuiz.
  ///
  /// In en, this message translates to:
  /// **'New Quick Quiz'**
  String get resultsNewQuickQuiz;

  /// No description provided for @resultsNextModule.
  ///
  /// In en, this message translates to:
  /// **'Next module'**
  String get resultsNextModule;

  /// No description provided for @resultsRetryModuleQuiz.
  ///
  /// In en, this message translates to:
  /// **'Retry module quiz'**
  String get resultsRetryModuleQuiz;

  /// No description provided for @resultsReviewPath.
  ///
  /// In en, this message translates to:
  /// **'Review path'**
  String get resultsReviewPath;

  /// No description provided for @resultsBackToModuleStudy.
  ///
  /// In en, this message translates to:
  /// **'Back to module study'**
  String get resultsBackToModuleStudy;

  /// No description provided for @learnYourPathSection.
  ///
  /// In en, this message translates to:
  /// **'Your path'**
  String get learnYourPathSection;

  /// No description provided for @learnQuickPracticeSection.
  ///
  /// In en, this message translates to:
  /// **'Quick practice'**
  String get learnQuickPracticeSection;

  /// No description provided for @resourceOpenInBrowser.
  ///
  /// In en, this message translates to:
  /// **'Open in browser'**
  String get resourceOpenInBrowser;

  /// No description provided for @resourceBlocked.
  ///
  /// In en, this message translates to:
  /// **'This resource cannot be opened in the app.'**
  String get resourceBlocked;

  /// No description provided for @dashboardProviderUsageDetailed.
  ///
  /// In en, this message translates to:
  /// **'{count} calls | {tokens} tokens | last {latency}ms'**
  String dashboardProviderUsageDetailed(int count, int tokens, int latency);

  /// No description provided for @dashboardChartsTitle.
  ///
  /// In en, this message translates to:
  /// **'Learning insights'**
  String get dashboardChartsTitle;

  /// No description provided for @dashboardTopicBreakdown.
  ///
  /// In en, this message translates to:
  /// **'Topics'**
  String get dashboardTopicBreakdown;

  /// No description provided for @dashboardDifficultyMix.
  ///
  /// In en, this message translates to:
  /// **'Difficulty mix'**
  String get dashboardDifficultyMix;

  /// No description provided for @dashboardDailyStudyGoal.
  ///
  /// In en, this message translates to:
  /// **'Today\'s study goal'**
  String get dashboardDailyStudyGoal;

  /// No description provided for @dashboardDailyStudyProgress.
  ///
  /// In en, this message translates to:
  /// **'Today: {today} / {goal} min'**
  String dashboardDailyStudyProgress(int today, int goal);

  /// No description provided for @dashboardNoChartData.
  ///
  /// In en, this message translates to:
  /// **'Complete a quiz to see charts'**
  String get dashboardNoChartData;

  /// No description provided for @settingsResetChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose what to reset. Both options cannot be undone.'**
  String get settingsResetChoose;

  /// No description provided for @settingsResetLearningOnly.
  ///
  /// In en, this message translates to:
  /// **'Clear learning data'**
  String get settingsResetLearningOnly;

  /// No description provided for @settingsResetFull.
  ///
  /// In en, this message translates to:
  /// **'Full reset'**
  String get settingsResetFull;

  /// No description provided for @settingsResetting.
  ///
  /// In en, this message translates to:
  /// **'Resetting your data...'**
  String get settingsResetting;

  /// No description provided for @settingsDailyGoalTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily study goal'**
  String get settingsDailyGoalTitle;

  /// No description provided for @settingsDailyGoalMinutes.
  ///
  /// In en, this message translates to:
  /// **'Goal: {minutes} minutes per day'**
  String settingsDailyGoalMinutes(int minutes);

  /// No description provided for @settingsDailyReminder.
  ///
  /// In en, this message translates to:
  /// **'Daily reminder'**
  String get settingsDailyReminder;

  /// No description provided for @settingsDailyReminderTime.
  ///
  /// In en, this message translates to:
  /// **'Reminder at {hour}:{minute}'**
  String settingsDailyReminderTime(int hour, int minute);

  /// No description provided for @settingsChangeReminderTime.
  ///
  /// In en, this message translates to:
  /// **'Change reminder time'**
  String get settingsChangeReminderTime;

  /// No description provided for @settingsSmartReminderTitle.
  ///
  /// In en, this message translates to:
  /// **'Study reminders'**
  String get settingsSmartReminderTitle;

  /// No description provided for @settingsReminderActiveDays.
  ///
  /// In en, this message translates to:
  /// **'Active days'**
  String get settingsReminderActiveDays;

  /// No description provided for @settingsReminderDefaultTime.
  ///
  /// In en, this message translates to:
  /// **'Default time: {time}'**
  String settingsReminderDefaultTime(String time);

  /// No description provided for @settingsReminderSuggest.
  ///
  /// In en, this message translates to:
  /// **'Suggest best times'**
  String get settingsReminderSuggest;

  /// No description provided for @settingsReminderSuggestHint.
  ///
  /// In en, this message translates to:
  /// **'Based on when you usually study'**
  String get settingsReminderSuggestHint;

  /// No description provided for @settingsReminderSuggestNone.
  ///
  /// In en, this message translates to:
  /// **'Not enough session history yet'**
  String get settingsReminderSuggestNone;

  /// No description provided for @settingsReminderPerDayHint.
  ///
  /// In en, this message translates to:
  /// **'Long-press a day to set a custom time'**
  String get settingsReminderPerDayHint;

  /// No description provided for @settingsReminderNoActiveDays.
  ///
  /// In en, this message translates to:
  /// **'Select at least one day'**
  String get settingsReminderNoActiveDays;

  /// No description provided for @settingsReminderDayMon.
  ///
  /// In en, this message translates to:
  /// **'Mon'**
  String get settingsReminderDayMon;

  /// No description provided for @settingsReminderDayTue.
  ///
  /// In en, this message translates to:
  /// **'Tue'**
  String get settingsReminderDayTue;

  /// No description provided for @settingsReminderDayWed.
  ///
  /// In en, this message translates to:
  /// **'Wed'**
  String get settingsReminderDayWed;

  /// No description provided for @settingsReminderDayThu.
  ///
  /// In en, this message translates to:
  /// **'Thu'**
  String get settingsReminderDayThu;

  /// No description provided for @settingsReminderDayFri.
  ///
  /// In en, this message translates to:
  /// **'Fri'**
  String get settingsReminderDayFri;

  /// No description provided for @settingsReminderDaySat.
  ///
  /// In en, this message translates to:
  /// **'Sat'**
  String get settingsReminderDaySat;

  /// No description provided for @settingsReminderDaySun.
  ///
  /// In en, this message translates to:
  /// **'Sun'**
  String get settingsReminderDaySun;

  /// No description provided for @settingsReminderSheetSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Pick days and times for study reminders. Enable alarm mode for exact-time notifications.'**
  String get settingsReminderSheetSubtitle;

  /// No description provided for @settingsReminderEnabled.
  ///
  /// In en, this message translates to:
  /// **'Daily study reminders'**
  String get settingsReminderEnabled;

  /// No description provided for @settingsReminderEnabledSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Get nudges on your chosen days'**
  String get settingsReminderEnabledSubtitle;

  /// No description provided for @settingsReminderAlarmMode.
  ///
  /// In en, this message translates to:
  /// **'Alarm mode'**
  String get settingsReminderAlarmMode;

  /// No description provided for @settingsReminderAlarmModeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Exact-time notification with sound and snooze'**
  String get settingsReminderAlarmModeSubtitle;

  /// No description provided for @settingsReminderAlarmExactDenied.
  ///
  /// In en, this message translates to:
  /// **'Exact alarms are blocked. Reminders will still fire, but timing may be approximate.'**
  String get settingsReminderAlarmExactDenied;

  /// No description provided for @settingsReminderNotifTitleAlarm.
  ///
  /// In en, this message translates to:
  /// **'Study alarm'**
  String get settingsReminderNotifTitleAlarm;

  /// No description provided for @settingsReminderNotifTitleDaily.
  ///
  /// In en, this message translates to:
  /// **'Time to learn'**
  String get settingsReminderNotifTitleDaily;

  /// No description provided for @settingsReminderNotifBodyWeak.
  ///
  /// In en, this message translates to:
  /// **'Focus on: {topics}'**
  String settingsReminderNotifBodyWeak(String topics);

  /// No description provided for @settingsReminderNotifBodyDefault.
  ///
  /// In en, this message translates to:
  /// **'A short study session keeps your streak alive.'**
  String get settingsReminderNotifBodyDefault;

  /// No description provided for @settingsReminderNotifActionSnooze.
  ///
  /// In en, this message translates to:
  /// **'Snooze 10 min'**
  String get settingsReminderNotifActionSnooze;

  /// No description provided for @dashboardTopicOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get dashboardTopicOther;

  /// No description provided for @settingsSetReminderButton.
  ///
  /// In en, this message translates to:
  /// **'Set reminder'**
  String get settingsSetReminderButton;

  /// No description provided for @settingsReminderSummaryOn.
  ///
  /// In en, this message translates to:
  /// **'{days} days | {time}'**
  String settingsReminderSummaryOn(int days, String time);

  /// No description provided for @settingsReminderSummaryOff.
  ///
  /// In en, this message translates to:
  /// **'Reminders off'**
  String get settingsReminderSummaryOff;

  /// No description provided for @settingsReminderPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Notification permission is required for reminders.'**
  String get settingsReminderPermissionDenied;

  /// No description provided for @dashboardMoreInsights.
  ///
  /// In en, this message translates to:
  /// **'More insights'**
  String get dashboardMoreInsights;

  /// No description provided for @dashboardMoreInsightsProviderHint.
  ///
  /// In en, this message translates to:
  /// **'Open Settings for detailed AI provider usage.'**
  String get dashboardMoreInsightsProviderHint;

  /// No description provided for @dashboardSeeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get dashboardSeeAll;

  /// No description provided for @dashboardRecommendationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Recommended for you'**
  String get dashboardRecommendationsTitle;

  /// No description provided for @dashboardNoRecommendations.
  ///
  /// In en, this message translates to:
  /// **'No recommendations right now. Complete a quiz to get personalised suggestions.'**
  String get dashboardNoRecommendations;

  /// No description provided for @dashboardFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get dashboardFilterAll;

  /// No description provided for @dashboardFilterPractice.
  ///
  /// In en, this message translates to:
  /// **'Practice'**
  String get dashboardFilterPractice;

  /// No description provided for @dashboardFilterRemedial.
  ///
  /// In en, this message translates to:
  /// **'Remedial'**
  String get dashboardFilterRemedial;

  /// No description provided for @dashboardFilterNudge.
  ///
  /// In en, this message translates to:
  /// **'Nudge'**
  String get dashboardFilterNudge;

  /// No description provided for @dashboardFilterBreak.
  ///
  /// In en, this message translates to:
  /// **'Break'**
  String get dashboardFilterBreak;

  /// No description provided for @dashboardFilterMock.
  ///
  /// In en, this message translates to:
  /// **'Mock exam'**
  String get dashboardFilterMock;

  /// No description provided for @dashboardFilterInterview.
  ///
  /// In en, this message translates to:
  /// **'Interview'**
  String get dashboardFilterInterview;

  /// No description provided for @dashboardFilterPath.
  ///
  /// In en, this message translates to:
  /// **'Path'**
  String get dashboardFilterPath;

  /// No description provided for @dashboardFilterLayout.
  ///
  /// In en, this message translates to:
  /// **'Layout'**
  String get dashboardFilterLayout;

  /// No description provided for @goalSwitchTitle.
  ///
  /// In en, this message translates to:
  /// **'Switch goal'**
  String get goalSwitchTitle;

  /// No description provided for @goalAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add goal'**
  String get goalAddTitle;

  /// No description provided for @goalAddContextLabel.
  ///
  /// In en, this message translates to:
  /// **'Goal name or context'**
  String get goalAddContextLabel;

  /// No description provided for @goalAddSaved.
  ///
  /// In en, this message translates to:
  /// **'Goal saved'**
  String get goalAddSaved;

  /// No description provided for @goalSecondaryCount.
  ///
  /// In en, this message translates to:
  /// **'{count} additional goals saved'**
  String goalSecondaryCount(int count);

  /// No description provided for @onboardingHabitsTitle.
  ///
  /// In en, this message translates to:
  /// **'Build your habit'**
  String get onboardingHabitsTitle;

  /// No description provided for @onboardingHabitsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Set a daily target and optional study reminders.'**
  String get onboardingHabitsSubtitle;

  /// No description provided for @onboardingStepProgress.
  ///
  /// In en, this message translates to:
  /// **'Step {current} of {total}'**
  String onboardingStepProgress(int current, int total);

  /// No description provided for @settingsReminderTimeOverrideSet.
  ///
  /// In en, this message translates to:
  /// **'Custom time set'**
  String get settingsReminderTimeOverrideSet;

  /// No description provided for @settingsReminderTimeOverrideClear.
  ///
  /// In en, this message translates to:
  /// **'Reset to default'**
  String get settingsReminderTimeOverrideClear;

  /// No description provided for @welcomeContinueButton.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get welcomeContinueButton;

  /// No description provided for @onboardingConnectAiTitle.
  ///
  /// In en, this message translates to:
  /// **'How should AI run?'**
  String get onboardingConnectAiTitle;

  /// No description provided for @onboardingConnectAiSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Use Built-in AI by default, or add your own cloud provider with an API key. You can change this anytime in Settings.'**
  String get onboardingConnectAiSubtitle;

  /// No description provided for @onboardingLegalTitle.
  ///
  /// In en, this message translates to:
  /// **'Almost done'**
  String get onboardingLegalTitle;

  /// No description provided for @onboardingLegalSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Please confirm you agree to the Terms and Privacy Policy. Built-in AI is ready when you continue.'**
  String get onboardingLegalSubtitle;

  /// No description provided for @onboardingConnectAiContinue.
  ///
  /// In en, this message translates to:
  /// **'Save & continue'**
  String get onboardingConnectAiContinue;

  /// No description provided for @onboardingSkipProvider.
  ///
  /// In en, this message translates to:
  /// **'Skip for now'**
  String get onboardingSkipProvider;

  /// No description provided for @onboardingEngineLocalTitle.
  ///
  /// In en, this message translates to:
  /// **'Use on-device LLM'**
  String get onboardingEngineLocalTitle;

  /// No description provided for @onboardingEngineLocalSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Runs locally on this phone. May download a model. Needs about 6 GB RAM. Works offline once ready.'**
  String get onboardingEngineLocalSubtitle;

  /// No description provided for @onboardingEngineCloudTitle.
  ///
  /// In en, this message translates to:
  /// **'Add a cloud provider'**
  String get onboardingEngineCloudTitle;

  /// No description provided for @onboardingEngineCloudSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Use OpenAI, Claude, Gemini, or another API with your own key. Key stays on this device.'**
  String get onboardingEngineCloudSubtitle;

  /// No description provided for @onboardingEngineLocalContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue with on-device LLM'**
  String get onboardingEngineLocalContinue;

  /// No description provided for @onboardingEngineBackToChoice.
  ///
  /// In en, this message translates to:
  /// **'Back to choices'**
  String get onboardingEngineBackToChoice;

  /// No description provided for @onboardingEngineLocalDownloading.
  ///
  /// In en, this message translates to:
  /// **'Preparing on-device model...'**
  String get onboardingEngineLocalDownloading;

  /// No description provided for @onboardingEngineLocalRamError.
  ///
  /// In en, this message translates to:
  /// **'This device does not have enough RAM for the on-device LLM (needs about 6 GB). Please add a cloud provider instead.'**
  String get onboardingEngineLocalRamError;

  /// No description provided for @onboardingEngineLocalComingSoonSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Coming soon - use a cloud provider for now.'**
  String get onboardingEngineLocalComingSoonSubtitle;

  /// No description provided for @localLlmComingSoonSnackbar.
  ///
  /// In en, this message translates to:
  /// **'On-device LLM is coming soon. Use a cloud provider for now.'**
  String get localLlmComingSoonSnackbar;

  /// No description provided for @providersEngineSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'AI engine'**
  String get providersEngineSectionTitle;

  /// No description provided for @providersEngineLocal.
  ///
  /// In en, this message translates to:
  /// **'On-device LLM'**
  String get providersEngineLocal;

  /// No description provided for @providersEngineLocalComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get providersEngineLocalComingSoon;

  /// No description provided for @providersEngineCloud.
  ///
  /// In en, this message translates to:
  /// **'Cloud provider'**
  String get providersEngineCloud;

  /// No description provided for @providersEngineHint.
  ///
  /// In en, this message translates to:
  /// **'The app asks which path to use - it will not switch just because an API key exists.'**
  String get providersEngineHint;

  /// No description provided for @providersBuiltinEngineHint.
  ///
  /// In en, this message translates to:
  /// **'Built-in AI is used by default. You can optionally add your own cloud provider for faster models.'**
  String get providersBuiltinEngineHint;

  /// No description provided for @providersBuiltinName.
  ///
  /// In en, this message translates to:
  /// **'Built-in AI'**
  String get providersBuiltinName;

  /// No description provided for @providersBuiltinSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Default AI for this app'**
  String get providersBuiltinSubtitle;

  /// No description provided for @providersBuiltinQuotaRemaining.
  ///
  /// In en, this message translates to:
  /// **'{count} Built-in AI generations left today'**
  String providersBuiltinQuotaRemaining(int count);

  /// No description provided for @providersAddOwnButton.
  ///
  /// In en, this message translates to:
  /// **'Add your provider'**
  String get providersAddOwnButton;

  /// No description provided for @builtinQuotaTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily AI limit reached'**
  String get builtinQuotaTitle;

  /// No description provided for @builtinQuotaBody.
  ///
  /// In en, this message translates to:
  /// **'You\'ve used today\'s Built-in AI generations. Watch a rewarded ad for +1 more — watch as many as you like — or add your own provider in Settings.'**
  String get builtinQuotaBody;

  /// No description provided for @builtinQuotaWatchAd.
  ///
  /// In en, this message translates to:
  /// **'Watch ad for more'**
  String get builtinQuotaWatchAd;

  /// No description provided for @builtinQuotaUseOwnProvider.
  ///
  /// In en, this message translates to:
  /// **'Use your own provider'**
  String get builtinQuotaUseOwnProvider;

  /// No description provided for @builtinQuotaAdFailed.
  ///
  /// In en, this message translates to:
  /// **'Ad could not be shown. Try again in a moment.'**
  String get builtinQuotaAdFailed;

  /// No description provided for @builtinQuotaAdNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'Rewarded ads are not configured for this build. Add a provider key, or rebuild with PROD_REWARDED_AD_UNIT_ID.'**
  String get builtinQuotaAdNotConfigured;

  /// No description provided for @builtinQuotaAdTimeout.
  ///
  /// In en, this message translates to:
  /// **'Ad took too long to load. Check your connection and try again.'**
  String get builtinQuotaAdTimeout;

  /// No description provided for @builtinQuotaAdDismissed.
  ///
  /// In en, this message translates to:
  /// **'Watch the full ad to unlock bonus generations.'**
  String get builtinQuotaAdDismissed;

  /// No description provided for @builtinQuotaAdsExhausted.
  ///
  /// In en, this message translates to:
  /// **'No more ad unlocks left today. Try again tomorrow or add your own provider.'**
  String get builtinQuotaAdsExhausted;

  /// No description provided for @onboardingConnectAiSubtitleComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Add a cloud provider with your own key, or skip for now and use Built-in AI.'**
  String get onboardingConnectAiSubtitleComingSoon;

  /// No description provided for @providersLocalStatusReady.
  ///
  /// In en, this message translates to:
  /// **'On-device model ready'**
  String get providersLocalStatusReady;

  /// No description provided for @providersLocalStatusMissing.
  ///
  /// In en, this message translates to:
  /// **'Model not downloaded'**
  String get providersLocalStatusMissing;

  /// No description provided for @providersLocalDownload.
  ///
  /// In en, this message translates to:
  /// **'Download model'**
  String get providersLocalDownload;

  /// No description provided for @providersLocalDownloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading...'**
  String get providersLocalDownloading;

  /// No description provided for @providersLocalDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete model'**
  String get providersLocalDelete;

  /// No description provided for @providersLocalDeleteConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete on-device model?'**
  String get providersLocalDeleteConfirmTitle;

  /// No description provided for @providersLocalDeleteConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'This removes downloaded weights from this device. You can download them again later.'**
  String get providersLocalDeleteConfirmBody;

  /// No description provided for @providersLocalDeleted.
  ///
  /// In en, this message translates to:
  /// **'On-device model deleted'**
  String get providersLocalDeleted;

  /// No description provided for @providersLocalPathLabel.
  ///
  /// In en, this message translates to:
  /// **'Stored at'**
  String get providersLocalPathLabel;

  /// No description provided for @providersLocalRuntimeMissing.
  ///
  /// In en, this message translates to:
  /// **'Model files incomplete or present, but native MLC runtime is not packaged in this build. Use cloud, or install an MLC-enabled APK.'**
  String get providersLocalRuntimeMissing;

  /// No description provided for @providersLocalIncompleteWeights.
  ///
  /// In en, this message translates to:
  /// **'Download finished but weights are incomplete (need a full MLC zip with mlc-chat-config.json). See docs/MLC_ANDROID_SETUP.md.'**
  String get providersLocalIncompleteWeights;

  /// No description provided for @providersLocalStatusOnline.
  ///
  /// In en, this message translates to:
  /// **'Online - on-device ready'**
  String get providersLocalStatusOnline;

  /// No description provided for @providersLocalStatusOffline.
  ///
  /// In en, this message translates to:
  /// **'Offline - on-device not ready'**
  String get providersLocalStatusOffline;

  /// No description provided for @providersLocalStatusLowRam.
  ///
  /// In en, this message translates to:
  /// **'Device RAM below 6 GB for on-device LLM'**
  String get providersLocalStatusLowRam;

  /// No description provided for @multiplayerUnavailableTitle.
  ///
  /// In en, this message translates to:
  /// **'Multiplayer unavailable'**
  String get multiplayerUnavailableTitle;

  /// No description provided for @multiplayerUnavailableMessage.
  ///
  /// In en, this message translates to:
  /// **'Live multiplayer requires Firebase to be configured for this build.'**
  String get multiplayerUnavailableMessage;

  /// No description provided for @multiplayerUnavailableHint.
  ///
  /// In en, this message translates to:
  /// **'Solo quizzes and learning paths still work with your own API keys.'**
  String get multiplayerUnavailableHint;

  /// No description provided for @dashboardQuizOfTheDay.
  ///
  /// In en, this message translates to:
  /// **'Quiz of the day'**
  String get dashboardQuizOfTheDay;

  /// No description provided for @dashboardTryDemoQuiz.
  ///
  /// In en, this message translates to:
  /// **'Try demo quiz'**
  String get dashboardTryDemoQuiz;

  /// No description provided for @dashboardQuizOfTheDayStart.
  ///
  /// In en, this message translates to:
  /// **'Continue quiz'**
  String get dashboardQuizOfTheDayStart;

  /// No description provided for @dashboardQuizOfTheDayCompleted.
  ///
  /// In en, this message translates to:
  /// **'You completed today\'s quiz!'**
  String get dashboardQuizOfTheDayCompleted;

  /// No description provided for @dashboardQuizOfTheDayEmpty.
  ///
  /// In en, this message translates to:
  /// **'Generate a short daily challenge from your topics.'**
  String get dashboardQuizOfTheDayEmpty;

  /// No description provided for @dashboardQuizOfTheDayGenerate.
  ///
  /// In en, this message translates to:
  /// **'Generate today\'s quiz'**
  String get dashboardQuizOfTheDayGenerate;

  /// No description provided for @dashboardQuizOfTheDayGenerating.
  ///
  /// In en, this message translates to:
  /// **'Generating today\'s quiz...'**
  String get dashboardQuizOfTheDayGenerating;

  /// No description provided for @dashboardQuizOfTheDayWaiting.
  ///
  /// In en, this message translates to:
  /// **'Your daily quiz will appear when AI is ready.'**
  String get dashboardQuizOfTheDayWaiting;

  /// No description provided for @dashboardDailyQuizSlot.
  ///
  /// In en, this message translates to:
  /// **'Daily quiz {current} of {total}'**
  String dashboardDailyQuizSlot(int current, int total);

  /// No description provided for @dashboardDailyQuizGenerateSlot.
  ///
  /// In en, this message translates to:
  /// **'Generate daily quiz {current} of {total}'**
  String dashboardDailyQuizGenerateSlot(int current, int total);

  /// No description provided for @dashboardDailyQuizCompletedSlot.
  ///
  /// In en, this message translates to:
  /// **'You completed {completed} of {total} daily quizzes'**
  String dashboardDailyQuizCompletedSlot(int completed, int total);

  /// No description provided for @settingsHelpImproveUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Requires Firebase analytics configuration'**
  String get settingsHelpImproveUnavailable;

  /// No description provided for @settingsGoalModeTitle.
  ///
  /// In en, this message translates to:
  /// **'Your goal'**
  String get settingsGoalModeTitle;

  /// No description provided for @settingsGoalModeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Shapes your recommendations, UI, and reminders'**
  String get settingsGoalModeSubtitle;

  /// No description provided for @goalModeLearning.
  ///
  /// In en, this message translates to:
  /// **'Learn something new'**
  String get goalModeLearning;

  /// No description provided for @goalModeExamPrep.
  ///
  /// In en, this message translates to:
  /// **'Crack an exam'**
  String get goalModeExamPrep;

  /// No description provided for @goalModeCareer.
  ///
  /// In en, this message translates to:
  /// **'Prepare for a new role'**
  String get goalModeCareer;

  /// No description provided for @goalExamDate.
  ///
  /// In en, this message translates to:
  /// **'Exam date'**
  String get goalExamDate;

  /// No description provided for @goalExamDateNone.
  ///
  /// In en, this message translates to:
  /// **'Set exam date'**
  String get goalExamDateNone;

  /// No description provided for @goalRoleLabel.
  ///
  /// In en, this message translates to:
  /// **'Target role'**
  String get goalRoleLabel;

  /// No description provided for @goalRolePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'e.g. Flutter Developer, AWS Architect'**
  String get goalRolePlaceholder;

  /// No description provided for @goalExamNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Exam name'**
  String get goalExamNameLabel;

  /// No description provided for @goalExamNamePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'e.g. AWS SAA, JEE Main, NEET'**
  String get goalExamNamePlaceholder;

  /// No description provided for @goalExamNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Add your exam name to continue'**
  String get goalExamNameRequired;

  /// No description provided for @goalExamDateRequired.
  ///
  /// In en, this message translates to:
  /// **'Set your exam date to continue'**
  String get goalExamDateRequired;

  /// No description provided for @goalRoleRequired.
  ///
  /// In en, this message translates to:
  /// **'Add your target role to continue'**
  String get goalRoleRequired;

  /// No description provided for @goalModeSkipConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Set this later?'**
  String get goalModeSkipConfirmTitle;

  /// No description provided for @goalModeSkipConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'You can add exam or role details anytime in Settings. Continue without them?'**
  String get goalModeSkipConfirmBody;

  /// No description provided for @goalModeSkipConfirmContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue anyway'**
  String get goalModeSkipConfirmContinue;

  /// No description provided for @goalExamTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Exam type'**
  String get goalExamTypeLabel;

  /// No description provided for @goalExamTypeCert.
  ///
  /// In en, this message translates to:
  /// **'Certification'**
  String get goalExamTypeCert;

  /// No description provided for @goalExamTypeCompetitive.
  ///
  /// In en, this message translates to:
  /// **'Competitive'**
  String get goalExamTypeCompetitive;

  /// No description provided for @goalExamTypeAcademic.
  ///
  /// In en, this message translates to:
  /// **'Academic'**
  String get goalExamTypeAcademic;

  /// No description provided for @goalExamTypeOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get goalExamTypeOther;

  /// No description provided for @goalRoleSeniorityLabel.
  ///
  /// In en, this message translates to:
  /// **'Experience level'**
  String get goalRoleSeniorityLabel;

  /// No description provided for @goalRoleSeniorityJunior.
  ///
  /// In en, this message translates to:
  /// **'Junior'**
  String get goalRoleSeniorityJunior;

  /// No description provided for @goalRoleSeniorityMid.
  ///
  /// In en, this message translates to:
  /// **'Mid'**
  String get goalRoleSeniorityMid;

  /// No description provided for @goalRoleSenioritySenior.
  ///
  /// In en, this message translates to:
  /// **'Senior'**
  String get goalRoleSenioritySenior;

  /// No description provided for @onboardingGoalTitle.
  ///
  /// In en, this message translates to:
  /// **'What brings you here?'**
  String get onboardingGoalTitle;

  /// No description provided for @onboardingGoalSubtitle.
  ///
  /// In en, this message translates to:
  /// **'We\'ll shape your experience around your goal.'**
  String get onboardingGoalSubtitle;

  /// No description provided for @onboardingExamPlanTitle.
  ///
  /// In en, this message translates to:
  /// **'Set up your exam plan'**
  String get onboardingExamPlanTitle;

  /// No description provided for @onboardingExamPlanSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tell us what you\'re preparing for so we can pace your study.'**
  String get onboardingExamPlanSubtitle;

  /// No description provided for @onboardingCareerPlanTitle.
  ///
  /// In en, this message translates to:
  /// **'Map your target role'**
  String get onboardingCareerPlanTitle;

  /// No description provided for @onboardingCareerPlanSubtitle.
  ///
  /// In en, this message translates to:
  /// **'We\'ll focus practice on the skills this role needs.'**
  String get onboardingCareerPlanSubtitle;

  /// No description provided for @onboardingSyllabusLabel.
  ///
  /// In en, this message translates to:
  /// **'Syllabus topics'**
  String get onboardingSyllabusLabel;

  /// No description provided for @onboardingSyllabusHint.
  ///
  /// In en, this message translates to:
  /// **'Subjects or units - e.g. Algorithms, OS, Networks'**
  String get onboardingSyllabusHint;

  /// No description provided for @onboardingSkillsLabel.
  ///
  /// In en, this message translates to:
  /// **'Skills to build'**
  String get onboardingSkillsLabel;

  /// No description provided for @onboardingSkillsHint.
  ///
  /// In en, this message translates to:
  /// **'Skills and gaps - e.g. System design, SQL, Communication'**
  String get onboardingSkillsHint;

  /// No description provided for @onboardingDailyMinutesExam.
  ///
  /// In en, this message translates to:
  /// **'Study budget: {minutes} min / day'**
  String onboardingDailyMinutesExam(int minutes);

  /// No description provided for @onboardingDailyMinutesCareer.
  ///
  /// In en, this message translates to:
  /// **'Prep time: {minutes} min / day'**
  String onboardingDailyMinutesCareer(int minutes);

  /// No description provided for @goalModeSaved.
  ///
  /// In en, this message translates to:
  /// **'Goal updated'**
  String get goalModeSaved;

  /// No description provided for @goalModeSaveButton.
  ///
  /// In en, this message translates to:
  /// **'Save goal'**
  String get goalModeSaveButton;

  /// No description provided for @examStartMock.
  ///
  /// In en, this message translates to:
  /// **'Timed mock exam'**
  String get examStartMock;

  /// No description provided for @examMockComingSoonTitle.
  ///
  /// In en, this message translates to:
  /// **'Mock exams coming next'**
  String get examMockComingSoonTitle;

  /// No description provided for @examMockComingSoonBody.
  ///
  /// In en, this message translates to:
  /// **'Full timed mocks with pass marks land in the next update. Run a practice quiz for now, scored against your syllabus topics.'**
  String get examMockComingSoonBody;

  /// No description provided for @examMockConfigTitle.
  ///
  /// In en, this message translates to:
  /// **'Configure mock exam'**
  String get examMockConfigTitle;

  /// No description provided for @examMockDurationLabel.
  ///
  /// In en, this message translates to:
  /// **'Exam duration'**
  String get examMockDurationLabel;

  /// No description provided for @examMockDurationMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String examMockDurationMinutes(int minutes);

  /// No description provided for @examMockPassMarkLabel.
  ///
  /// In en, this message translates to:
  /// **'Pass mark'**
  String get examMockPassMarkLabel;

  /// No description provided for @examMockPassMarkValue.
  ///
  /// In en, this message translates to:
  /// **'{pct}%'**
  String examMockPassMarkValue(int pct);

  /// No description provided for @examMockUnitsLabel.
  ///
  /// In en, this message translates to:
  /// **'Syllabus units'**
  String get examMockUnitsLabel;

  /// No description provided for @examMockUnitsHint.
  ///
  /// In en, this message translates to:
  /// **'Select at least one unit to include'**
  String get examMockUnitsHint;

  /// No description provided for @examMockUnitsRequired.
  ///
  /// In en, this message translates to:
  /// **'Select at least one syllabus unit'**
  String get examMockUnitsRequired;

  /// No description provided for @examMockQuestionCount.
  ///
  /// In en, this message translates to:
  /// **'Questions'**
  String get examMockQuestionCount;

  /// No description provided for @examMockDifficulty.
  ///
  /// In en, this message translates to:
  /// **'Difficulty'**
  String get examMockDifficulty;

  /// No description provided for @examMockGenerate.
  ///
  /// In en, this message translates to:
  /// **'Start timed mock'**
  String get examMockGenerate;

  /// No description provided for @examMockGenerating.
  ///
  /// In en, this message translates to:
  /// **'Building your mock paper...'**
  String get examMockGenerating;

  /// No description provided for @examMockNoUnits.
  ///
  /// In en, this message translates to:
  /// **'Add syllabus topics in Settings or onboarding first.'**
  String get examMockNoUnits;

  /// No description provided for @examMockNoProvider.
  ///
  /// In en, this message translates to:
  /// **'Add an AI provider in Settings to generate a mock.'**
  String get examMockNoProvider;

  /// No description provided for @examMockGlobalTimeLeft.
  ///
  /// In en, this message translates to:
  /// **'{minutes}:{seconds}'**
  String examMockGlobalTimeLeft(int minutes, String seconds);

  /// No description provided for @examMockTimeUp.
  ///
  /// In en, this message translates to:
  /// **'Time’s up - submitting your mock'**
  String get examMockTimeUp;

  /// No description provided for @examMockPassed.
  ///
  /// In en, this message translates to:
  /// **'Passed - {pct}% (need {pass}%)'**
  String examMockPassed(int pct, int pass);

  /// No description provided for @examMockFailed.
  ///
  /// In en, this message translates to:
  /// **'Below pass mark - {pct}% (need {pass}%)'**
  String examMockFailed(int pct, int pass);

  /// No description provided for @examMockTrendTitle.
  ///
  /// In en, this message translates to:
  /// **'Recent mock scores'**
  String get examMockTrendTitle;

  /// No description provided for @examMockAttemptLabel.
  ///
  /// In en, this message translates to:
  /// **'Attempt {n}'**
  String examMockAttemptLabel(int n);

  /// No description provided for @examMockRetake.
  ///
  /// In en, this message translates to:
  /// **'Retake mock'**
  String get examMockRetake;

  /// No description provided for @examWeeklyFocusTitle.
  ///
  /// In en, this message translates to:
  /// **'This week’s focus'**
  String get examWeeklyFocusTitle;

  /// No description provided for @recMockTitle.
  ///
  /// In en, this message translates to:
  /// **'Sit a timed mock'**
  String get recMockTitle;

  /// No description provided for @recMockReason.
  ///
  /// In en, this message translates to:
  /// **'Exam mode - full-length practice builds stamina and surfaces syllabus gaps.'**
  String get recMockReason;

  /// No description provided for @careerMatrixTitle.
  ///
  /// In en, this message translates to:
  /// **'Skill matrix'**
  String get careerMatrixTitle;

  /// No description provided for @careerSkillsSection.
  ///
  /// In en, this message translates to:
  /// **'Skills for this role'**
  String get careerSkillsSection;

  /// No description provided for @careerMatrixEmpty.
  ///
  /// In en, this message translates to:
  /// **'Add skills during onboarding or in Settings so we can track readiness.'**
  String get careerMatrixEmpty;

  /// No description provided for @careerGapLabel.
  ///
  /// In en, this message translates to:
  /// **'Gap: {skill}'**
  String careerGapLabel(String skill);

  /// No description provided for @careerSkillOnTrack.
  ///
  /// In en, this message translates to:
  /// **'On track for your target'**
  String get careerSkillOnTrack;

  /// No description provided for @careerReadinessPct.
  ///
  /// In en, this message translates to:
  /// **'{pct}% role ready'**
  String careerReadinessPct(int pct);

  /// No description provided for @careerOpenMatrix.
  ///
  /// In en, this message translates to:
  /// **'Open skill matrix'**
  String get careerOpenMatrix;

  /// No description provided for @careerAddSkill.
  ///
  /// In en, this message translates to:
  /// **'Add skill'**
  String get careerAddSkill;

  /// No description provided for @careerEditSkill.
  ///
  /// In en, this message translates to:
  /// **'Edit skill'**
  String get careerEditSkill;

  /// No description provided for @careerSkillTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Skill name'**
  String get careerSkillTitleLabel;

  /// No description provided for @careerEvidenceTopicLabel.
  ///
  /// In en, this message translates to:
  /// **'Practice topic'**
  String get careerEvidenceTopicLabel;

  /// No description provided for @careerEvidenceTopicHint.
  ///
  /// In en, this message translates to:
  /// **'Topic used for quizzes (defaults to skill name)'**
  String get careerEvidenceTopicHint;

  /// No description provided for @careerCategoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get careerCategoryLabel;

  /// No description provided for @careerTargetLevelLabel.
  ///
  /// In en, this message translates to:
  /// **'Target level: {pct}%'**
  String careerTargetLevelLabel(int pct);

  /// No description provided for @careerCurrentLevelLabel.
  ///
  /// In en, this message translates to:
  /// **'Current level: {pct}%'**
  String careerCurrentLevelLabel(int pct);

  /// No description provided for @careerPracticeGap.
  ///
  /// In en, this message translates to:
  /// **'Practice this gap'**
  String get careerPracticeGap;

  /// No description provided for @careerStartDrill.
  ///
  /// In en, this message translates to:
  /// **'Interview drill'**
  String get careerStartDrill;

  /// No description provided for @careerDrillTitle.
  ///
  /// In en, this message translates to:
  /// **'Interview drill'**
  String get careerDrillTitle;

  /// No description provided for @careerDrillSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Mixed MCQ + open answers scored with an AI rubric - practice for your target role.'**
  String get careerDrillSubtitle;

  /// No description provided for @careerDrillThemeLabel.
  ///
  /// In en, this message translates to:
  /// **'Drill theme'**
  String get careerDrillThemeLabel;

  /// No description provided for @careerDrillThemeHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. System design, Behavioral leadership'**
  String get careerDrillThemeHint;

  /// No description provided for @careerDrillThemeRequired.
  ///
  /// In en, this message translates to:
  /// **'Choose or enter a drill theme'**
  String get careerDrillThemeRequired;

  /// No description provided for @careerDrillGenerate.
  ///
  /// In en, this message translates to:
  /// **'Start interview drill'**
  String get careerDrillGenerate;

  /// No description provided for @careerDrillRetake.
  ///
  /// In en, this message translates to:
  /// **'New interview drill'**
  String get careerDrillRetake;

  /// No description provided for @careerShortAnswerHint.
  ///
  /// In en, this message translates to:
  /// **'Type your interview answer...'**
  String get careerShortAnswerHint;

  /// No description provided for @careerAiScoreLabel.
  ///
  /// In en, this message translates to:
  /// **'AI rubric score: {pct}%'**
  String careerAiScoreLabel(int pct);

  /// No description provided for @dashboardExamDaysLeft.
  ///
  /// In en, this message translates to:
  /// **'{days} days to exam'**
  String dashboardExamDaysLeft(int days);

  /// No description provided for @dashboardExamSyllabusCoverage.
  ///
  /// In en, this message translates to:
  /// **'{pct}% syllabus covered'**
  String dashboardExamSyllabusCoverage(int pct);

  /// No description provided for @dashboardExamRunPractice.
  ///
  /// In en, this message translates to:
  /// **'Run practice test'**
  String get dashboardExamRunPractice;

  /// No description provided for @dashboardCareerReadiness.
  ///
  /// In en, this message translates to:
  /// **'Role readiness'**
  String get dashboardCareerReadiness;

  /// No description provided for @dashboardCareerRole.
  ///
  /// In en, this message translates to:
  /// **'Target: {role}'**
  String dashboardCareerRole(String role);

  /// No description provided for @dashboardSkillGapCta.
  ///
  /// In en, this message translates to:
  /// **'Find skill gaps'**
  String get dashboardSkillGapCta;

  /// No description provided for @dashboardUrgencyExam.
  ///
  /// In en, this message translates to:
  /// **'Exam in {days} days - stay focused!'**
  String dashboardUrgencyExam(int days);

  /// No description provided for @goalAgentSeededSnackbar.
  ///
  /// In en, this message translates to:
  /// **'Your AI tutor has personalised your plan'**
  String get goalAgentSeededSnackbar;

  /// No description provided for @goalAgentSeeding.
  ///
  /// In en, this message translates to:
  /// **'Setting up your personalised plan...'**
  String get goalAgentSeeding;

  /// No description provided for @settingsSectionYourGoals.
  ///
  /// In en, this message translates to:
  /// **'Your goals'**
  String get settingsSectionYourGoals;

  /// No description provided for @settingsSectionStudyHabits.
  ///
  /// In en, this message translates to:
  /// **'Study habits'**
  String get settingsSectionStudyHabits;

  /// No description provided for @settingsSectionAiLibrary.
  ///
  /// In en, this message translates to:
  /// **'AI & library'**
  String get settingsSectionAiLibrary;

  /// No description provided for @settingsSectionApp.
  ///
  /// In en, this message translates to:
  /// **'App'**
  String get settingsSectionApp;

  /// No description provided for @settingsSectionDataPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Data & privacy'**
  String get settingsSectionDataPrivacy;

  /// No description provided for @settingsSectionAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settingsSectionAbout;

  /// No description provided for @settingsLayoutBeginner.
  ///
  /// In en, this message translates to:
  /// **'Simple'**
  String get settingsLayoutBeginner;

  /// No description provided for @settingsLayoutIntermediate.
  ///
  /// In en, this message translates to:
  /// **'Balanced'**
  String get settingsLayoutIntermediate;

  /// No description provided for @settingsLayoutAdvanced.
  ///
  /// In en, this message translates to:
  /// **'Full'**
  String get settingsLayoutAdvanced;

  /// No description provided for @createQuizTryDemo.
  ///
  /// In en, this message translates to:
  /// **'Try demo quiz (no API key)'**
  String get createQuizTryDemo;

  /// No description provided for @aiStatusChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking...'**
  String get aiStatusChecking;

  /// No description provided for @aiStatusConnecting.
  ///
  /// In en, this message translates to:
  /// **'Connecting...'**
  String get aiStatusConnecting;

  /// No description provided for @aiStatusOnline.
  ///
  /// In en, this message translates to:
  /// **'AI Online'**
  String get aiStatusOnline;

  /// No description provided for @aiStatusOffline.
  ///
  /// In en, this message translates to:
  /// **'AI Offline'**
  String get aiStatusOffline;

  /// No description provided for @aiStatusUnavailable.
  ///
  /// In en, this message translates to:
  /// **'AI Unavailable'**
  String get aiStatusUnavailable;

  /// No description provided for @aiStatusNoConnection.
  ///
  /// In en, this message translates to:
  /// **'No connection'**
  String get aiStatusNoConnection;

  /// No description provided for @aiStudyPulseTitle.
  ///
  /// In en, this message translates to:
  /// **'Today\'s AI brief'**
  String get aiStudyPulseTitle;

  /// No description provided for @aiStudyPulseLoading.
  ///
  /// In en, this message translates to:
  /// **'Checking your AI connection...'**
  String get aiStudyPulseLoading;

  /// No description provided for @aiStudyPulseTapRetry.
  ///
  /// In en, this message translates to:
  /// **'Tap to refresh'**
  String get aiStudyPulseTapRetry;

  /// No description provided for @aiStatusCheckedAt.
  ///
  /// In en, this message translates to:
  /// **'Checked: {time}'**
  String aiStatusCheckedAt(String time);

  /// No description provided for @aiStatusNoProvider.
  ///
  /// In en, this message translates to:
  /// **'No provider configured'**
  String get aiStatusNoProvider;

  /// No description provided for @aiStatusApiKeyMissing.
  ///
  /// In en, this message translates to:
  /// **'API key missing'**
  String get aiStatusApiKeyMissing;

  /// No description provided for @aiStatusReachable.
  ///
  /// In en, this message translates to:
  /// **'Reachable'**
  String get aiStatusReachable;

  /// No description provided for @examPlanTitle.
  ///
  /// In en, this message translates to:
  /// **'Study plan'**
  String get examPlanTitle;

  /// No description provided for @examPlanSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Daily focus until your exam'**
  String get examPlanSubtitle;

  /// No description provided for @examPlanEmpty.
  ///
  /// In en, this message translates to:
  /// **'Set an exam date in Settings to generate your plan.'**
  String get examPlanEmpty;

  /// No description provided for @examPlanOpen.
  ///
  /// In en, this message translates to:
  /// **'Study plan'**
  String get examPlanOpen;

  /// No description provided for @examPlanWeekRange.
  ///
  /// In en, this message translates to:
  /// **'{start} - {end}'**
  String examPlanWeekRange(String start, String end);

  /// No description provided for @examPlanToday.
  ///
  /// In en, this message translates to:
  /// **'Today | {day}'**
  String examPlanToday(String day);

  /// No description provided for @examPlanRestDay.
  ///
  /// In en, this message translates to:
  /// **'No scheduled block - light review or rest.'**
  String get examPlanRestDay;

  /// No description provided for @examPlanDayMinutes.
  ///
  /// In en, this message translates to:
  /// **'{done} / {planned} min'**
  String examPlanDayMinutes(int done, int planned);

  /// No description provided for @examPlanKindMock.
  ///
  /// In en, this message translates to:
  /// **'Timed mock exam'**
  String get examPlanKindMock;

  /// No description provided for @examPlanKindReview.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get examPlanKindReview;

  /// No description provided for @examPlanKindReviewUnit.
  ///
  /// In en, this message translates to:
  /// **'Review: {unit}'**
  String examPlanKindReviewUnit(String unit);

  /// No description provided for @examPlanKindStudyUnit.
  ///
  /// In en, this message translates to:
  /// **'Study: {unit}'**
  String examPlanKindStudyUnit(String unit);

  /// No description provided for @reminderExamEnabled.
  ///
  /// In en, this message translates to:
  /// **'Exam countdown reminders'**
  String get reminderExamEnabled;

  /// No description provided for @reminderExamEnabledHint.
  ///
  /// In en, this message translates to:
  /// **'Notify at 30, 14, 7, and 1 day before your exam'**
  String get reminderExamEnabledHint;

  /// No description provided for @reminderExamInDays.
  ///
  /// In en, this message translates to:
  /// **'{days} days until {exam}'**
  String reminderExamInDays(int days, String exam);

  /// No description provided for @providerGuideTitle.
  ///
  /// In en, this message translates to:
  /// **'Get an API key for {provider}'**
  String providerGuideTitle(String provider);

  /// No description provided for @providerGuideGetKey.
  ///
  /// In en, this message translates to:
  /// **'Get API key'**
  String get providerGuideGetKey;

  /// No description provided for @providerGuideAlreadyHaveKey.
  ///
  /// In en, this message translates to:
  /// **'I already have a key'**
  String get providerGuideAlreadyHaveKey;

  /// No description provided for @providerGuideHowTo.
  ///
  /// In en, this message translates to:
  /// **'How to get a key'**
  String get providerGuideHowTo;

  /// No description provided for @providerGuideOpenAiSummary.
  ///
  /// In en, this message translates to:
  /// **'Create an API key on the OpenAI platform. Your key stays on this device and is sent only to OpenAI when you generate content.'**
  String get providerGuideOpenAiSummary;

  /// No description provided for @providerGuideGeminiSummary.
  ///
  /// In en, this message translates to:
  /// **'Create an API key in Google AI Studio. Your key stays on this device and is sent only to Google when you generate content.'**
  String get providerGuideGeminiSummary;

  /// No description provided for @providerGuideClaudeSummary.
  ///
  /// In en, this message translates to:
  /// **'Create an API key in the Anthropic Console. Your key stays on this device and is sent only to Anthropic when you generate content.'**
  String get providerGuideClaudeSummary;

  /// No description provided for @providerGuideGrokSummary.
  ///
  /// In en, this message translates to:
  /// **'Create an API key on the xAI console. Your key stays on this device and is sent only to xAI when you generate content.'**
  String get providerGuideGrokSummary;

  /// No description provided for @providerGuideDeepSeekSummary.
  ///
  /// In en, this message translates to:
  /// **'Create an API key on the DeepSeek platform. Your key stays on this device and is sent only to DeepSeek when you generate content.'**
  String get providerGuideDeepSeekSummary;

  /// No description provided for @providerGuideOpenRouterSummary.
  ///
  /// In en, this message translates to:
  /// **'Create an API key on OpenRouter to access multiple models through one key.'**
  String get providerGuideOpenRouterSummary;

  /// No description provided for @providerGuideCustomSummary.
  ///
  /// In en, this message translates to:
  /// **'Use an API key from your OpenAI-compatible endpoint provider.'**
  String get providerGuideCustomSummary;

  /// No description provided for @providerGuideStepSignUp.
  ///
  /// In en, this message translates to:
  /// **'Sign up or log in to the provider\'s website.'**
  String get providerGuideStepSignUp;

  /// No description provided for @providerGuideStepBilling.
  ///
  /// In en, this message translates to:
  /// **'Add billing or credits if the provider requires it.'**
  String get providerGuideStepBilling;

  /// No description provided for @providerGuideStepGoogleAccount.
  ///
  /// In en, this message translates to:
  /// **'Sign in with your Google account.'**
  String get providerGuideStepGoogleAccount;

  /// No description provided for @providerGuideStepCreateKey.
  ///
  /// In en, this message translates to:
  /// **'Create a new API key and copy it.'**
  String get providerGuideStepCreateKey;

  /// No description provided for @providerGuideStepPaste.
  ///
  /// In en, this message translates to:
  /// **'Paste the key in Rivox - we never upload it to our servers.'**
  String get providerGuideStepPaste;

  /// No description provided for @providerGuideStepCustomEndpoint.
  ///
  /// In en, this message translates to:
  /// **'Obtain an API key from your endpoint provider\'s dashboard.'**
  String get providerGuideStepCustomEndpoint;

  /// No description provided for @externalLinkTitle.
  ///
  /// In en, this message translates to:
  /// **'Opening your browser'**
  String get externalLinkTitle;

  /// No description provided for @externalLinkBody.
  ///
  /// In en, this message translates to:
  /// **'You\'ll visit {provider}\'s website to create an API key. Rivox does not collect your key until you paste it here.'**
  String externalLinkBody(String provider);

  /// No description provided for @externalLinkContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get externalLinkContinue;

  /// No description provided for @externalLinkFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open the link.'**
  String get externalLinkFailed;

  /// No description provided for @legalPrivacyTitle.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get legalPrivacyTitle;

  /// No description provided for @legalTermsTitle.
  ///
  /// In en, this message translates to:
  /// **'Terms of Use'**
  String get legalTermsTitle;

  /// No description provided for @legalLastUpdated.
  ///
  /// In en, this message translates to:
  /// **'Last updated: {date}'**
  String legalLastUpdated(String date);

  /// No description provided for @legalAgreeCheckbox.
  ///
  /// In en, this message translates to:
  /// **'I agree to the Terms of Use and Privacy Policy'**
  String get legalAgreeCheckbox;

  /// No description provided for @legalViewTerms.
  ///
  /// In en, this message translates to:
  /// **'Terms'**
  String get legalViewTerms;

  /// No description provided for @legalViewPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get legalViewPrivacy;

  /// No description provided for @settingsHelpGuidance.
  ///
  /// In en, this message translates to:
  /// **'Help & guidance'**
  String get settingsHelpGuidance;

  /// No description provided for @settingsReplayTour.
  ///
  /// In en, this message translates to:
  /// **'Replay app tour'**
  String get settingsReplayTour;

  /// No description provided for @settingsWhatsNew.
  ///
  /// In en, this message translates to:
  /// **'What\'s new'**
  String get settingsWhatsNew;

  /// No description provided for @settingsOpenSourceLicenses.
  ///
  /// In en, this message translates to:
  /// **'Open-source licenses'**
  String get settingsOpenSourceLicenses;

  /// No description provided for @tourHomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Your adaptive home'**
  String get tourHomeTitle;

  /// No description provided for @tourHomeBody.
  ///
  /// In en, this message translates to:
  /// **'Home adapts to your goal - daily quizzes, learning pulse, and recommendations.'**
  String get tourHomeBody;

  /// No description provided for @tourLearnTitle.
  ///
  /// In en, this message translates to:
  /// **'Structured learning'**
  String get tourLearnTitle;

  /// No description provided for @tourLearnBody.
  ///
  /// In en, this message translates to:
  /// **'Follow AI-built paths with videos, docs, and module quizzes.'**
  String get tourLearnBody;

  /// No description provided for @tourPlayTitle.
  ///
  /// In en, this message translates to:
  /// **'Play with friends'**
  String get tourPlayTitle;

  /// No description provided for @tourPlayBody.
  ///
  /// In en, this message translates to:
  /// **'Join multiplayer quizzes when available.'**
  String get tourPlayBody;

  /// No description provided for @tourHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Track progress'**
  String get tourHistoryTitle;

  /// No description provided for @tourHistoryBody.
  ///
  /// In en, this message translates to:
  /// **'Review past quizzes and see how you improve.'**
  String get tourHistoryBody;

  /// No description provided for @tourSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings & help'**
  String get tourSettingsTitle;

  /// No description provided for @tourSettingsBody.
  ///
  /// In en, this message translates to:
  /// **'Manage goals, providers, reminders, and replay this tour anytime.'**
  String get tourSettingsBody;

  /// No description provided for @dynamicAppTitle.
  ///
  /// In en, this message translates to:
  /// **'Your app adapts to you'**
  String get dynamicAppTitle;

  /// No description provided for @dynamicAppBody.
  ///
  /// In en, this message translates to:
  /// **'Rivox rearranges your home, suggestions, and study focus based on your goal - learning, exam prep, or career growth.'**
  String get dynamicAppBody;

  /// No description provided for @dynamicAppLearning.
  ///
  /// In en, this message translates to:
  /// **'Learning mode prioritises daily quizzes and new topics.'**
  String get dynamicAppLearning;

  /// No description provided for @dynamicAppExam.
  ///
  /// In en, this message translates to:
  /// **'Exam mode surfaces countdown, syllabus coverage, and mocks.'**
  String get dynamicAppExam;

  /// No description provided for @dynamicAppCareer.
  ///
  /// In en, this message translates to:
  /// **'Career mode highlights skill gaps and interview practice.'**
  String get dynamicAppCareer;

  /// No description provided for @dynamicAppSeeHow.
  ///
  /// In en, this message translates to:
  /// **'See how it works'**
  String get dynamicAppSeeHow;

  /// No description provided for @whatsNewTitle.
  ///
  /// In en, this message translates to:
  /// **'What\'s new'**
  String get whatsNewTitle;

  /// No description provided for @whatsNewDashboard.
  ///
  /// In en, this message translates to:
  /// **'Refreshed dashboard with personalised cards and recommendations.'**
  String get whatsNewDashboard;

  /// No description provided for @whatsNewGuidance.
  ///
  /// In en, this message translates to:
  /// **'In-app help for API keys, legal docs, and a guided tour.'**
  String get whatsNewGuidance;

  /// No description provided for @helpCenterTitle.
  ///
  /// In en, this message translates to:
  /// **'Help center'**
  String get helpCenterTitle;

  /// No description provided for @helpCenterProviders.
  ///
  /// In en, this message translates to:
  /// **'Setting up AI providers'**
  String get helpCenterProviders;

  /// No description provided for @helpCenterPaths.
  ///
  /// In en, this message translates to:
  /// **'Learning paths'**
  String get helpCenterPaths;

  /// No description provided for @helpCenterGoals.
  ///
  /// In en, this message translates to:
  /// **'Goals and personalization'**
  String get helpCenterGoals;

  /// No description provided for @pathDepthTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose path depth'**
  String get pathDepthTitle;

  /// No description provided for @pathDepthLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get pathDepthLight;

  /// No description provided for @pathDepthStandard.
  ///
  /// In en, this message translates to:
  /// **'Standard'**
  String get pathDepthStandard;

  /// No description provided for @pathDepthDeep.
  ///
  /// In en, this message translates to:
  /// **'Deep'**
  String get pathDepthDeep;

  /// No description provided for @pathDepthLessons.
  ///
  /// In en, this message translates to:
  /// **'{count} lessons'**
  String pathDepthLessons(int count);

  /// No description provided for @goalModeShortLearning.
  ///
  /// In en, this message translates to:
  /// **'Learning'**
  String get goalModeShortLearning;

  /// No description provided for @goalModeShortExam.
  ///
  /// In en, this message translates to:
  /// **'Exam'**
  String get goalModeShortExam;

  /// No description provided for @goalModeShortCareer.
  ///
  /// In en, this message translates to:
  /// **'Career'**
  String get goalModeShortCareer;

  /// No description provided for @learnAdaptiveBanner.
  ///
  /// In en, this message translates to:
  /// **'Your Learn tab complements your {goal} goal on Home.'**
  String learnAdaptiveBanner(String goal);

  /// No description provided for @gettingStartedTitle.
  ///
  /// In en, this message translates to:
  /// **'Getting started'**
  String get gettingStartedTitle;

  /// No description provided for @gettingStartedProvider.
  ///
  /// In en, this message translates to:
  /// **'Connect an AI provider'**
  String get gettingStartedProvider;

  /// No description provided for @gettingStartedQuiz.
  ///
  /// In en, this message translates to:
  /// **'Complete your first quiz'**
  String get gettingStartedQuiz;

  /// No description provided for @gettingStartedPath.
  ///
  /// In en, this message translates to:
  /// **'Start a learning path'**
  String get gettingStartedPath;

  /// No description provided for @libraryTitle.
  ///
  /// In en, this message translates to:
  /// **'My library'**
  String get libraryTitle;

  /// No description provided for @librarySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Upload study materials to ground quizzes and paths in your own content.'**
  String get librarySubtitle;

  /// No description provided for @libraryRightsConsent.
  ///
  /// In en, this message translates to:
  /// **'I confirm I have the right to use this material for personal study.'**
  String get libraryRightsConsent;

  /// No description provided for @libraryConsentRequired.
  ///
  /// In en, this message translates to:
  /// **'Please confirm you have rights to use uploaded material.'**
  String get libraryConsentRequired;

  /// No description provided for @libraryUploadResume.
  ///
  /// In en, this message translates to:
  /// **'Upload resume'**
  String get libraryUploadResume;

  /// No description provided for @resumeUploadConsentTitle.
  ///
  /// In en, this message translates to:
  /// **'Upload resume for AI processing?'**
  String get resumeUploadConsentTitle;

  /// No description provided for @resumeUploadConsentBody.
  ///
  /// In en, this message translates to:
  /// **'Your resume will be uploaded and processed by AI to personalize career learning. It may contain personal information such as your name, contact details, and work history.'**
  String get resumeUploadConsentBody;

  /// No description provided for @resumeUploadConsentAccept.
  ///
  /// In en, this message translates to:
  /// **'I agree, upload'**
  String get resumeUploadConsentAccept;

  /// No description provided for @resumeUploadConsentDecline.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get resumeUploadConsentDecline;

  /// No description provided for @libraryUploadJd.
  ///
  /// In en, this message translates to:
  /// **'Upload job description'**
  String get libraryUploadJd;

  /// No description provided for @libraryUploadNotes.
  ///
  /// In en, this message translates to:
  /// **'Upload notes'**
  String get libraryUploadNotes;

  /// No description provided for @libraryUploadBook.
  ///
  /// In en, this message translates to:
  /// **'Upload book or chapter'**
  String get libraryUploadBook;

  /// No description provided for @libraryAddWebsite.
  ///
  /// In en, this message translates to:
  /// **'Add website'**
  String get libraryAddWebsite;

  /// No description provided for @libraryWebsiteUrl.
  ///
  /// In en, this message translates to:
  /// **'HTTPS URL'**
  String get libraryWebsiteUrl;

  /// No description provided for @librarySourceTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get librarySourceTitle;

  /// No description provided for @libraryYourSources.
  ///
  /// In en, this message translates to:
  /// **'Your sources'**
  String get libraryYourSources;

  /// No description provided for @libraryEmpty.
  ///
  /// In en, this message translates to:
  /// **'No sources yet. Upload files or add a website to get started.'**
  String get libraryEmpty;

  /// No description provided for @libraryReindex.
  ///
  /// In en, this message translates to:
  /// **'Re-index'**
  String get libraryReindex;

  /// No description provided for @libraryEnable.
  ///
  /// In en, this message translates to:
  /// **'Enable'**
  String get libraryEnable;

  /// No description provided for @libraryDisable.
  ///
  /// In en, this message translates to:
  /// **'Disable'**
  String get libraryDisable;

  /// No description provided for @libraryIndexed.
  ///
  /// In en, this message translates to:
  /// **'Indexed {title}'**
  String libraryIndexed(String title);

  /// No description provided for @libraryUserSiteBadge.
  ///
  /// In en, this message translates to:
  /// **'Your site'**
  String get libraryUserSiteBadge;

  /// No description provided for @libraryOpenHub.
  ///
  /// In en, this message translates to:
  /// **'My library'**
  String get libraryOpenHub;

  /// No description provided for @libraryImportMaterial.
  ///
  /// In en, this message translates to:
  /// **'Import study material'**
  String get libraryImportMaterial;

  /// No description provided for @libraryUploadCareerDocs.
  ///
  /// In en, this message translates to:
  /// **'Upload resume & job description'**
  String get libraryUploadCareerDocs;

  /// No description provided for @settingsAiLibrary.
  ///
  /// In en, this message translates to:
  /// **'AI & library'**
  String get settingsAiLibrary;

  /// No description provided for @settingsAiTokensToday.
  ///
  /// In en, this message translates to:
  /// **'Tokens used today'**
  String get settingsAiTokensToday;

  /// No description provided for @settingsAiEconomyMode.
  ///
  /// In en, this message translates to:
  /// **'Economy mode'**
  String get settingsAiEconomyMode;

  /// No description provided for @settingsAiEconomyHint.
  ///
  /// In en, this message translates to:
  /// **'Prefer shorter prompts and fewer modules'**
  String get settingsAiEconomyHint;

  /// No description provided for @settingsAiSendChunks.
  ///
  /// In en, this message translates to:
  /// **'Send library excerpts to AI provider'**
  String get settingsAiSendChunks;

  /// No description provided for @settingsAiGenerationMode.
  ///
  /// In en, this message translates to:
  /// **'Default generation mode'**
  String get settingsAiGenerationMode;

  /// No description provided for @settingsAiModeBlended.
  ///
  /// In en, this message translates to:
  /// **'Blended'**
  String get settingsAiModeBlended;

  /// No description provided for @settingsAiModeGrounded.
  ///
  /// In en, this message translates to:
  /// **'Grounded'**
  String get settingsAiModeGrounded;

  /// No description provided for @settingsAiModeExploratory.
  ///
  /// In en, this message translates to:
  /// **'Exploratory'**
  String get settingsAiModeExploratory;

  /// No description provided for @commonAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get commonAdd;

  /// No description provided for @resultsGroundedInLibrary.
  ///
  /// In en, this message translates to:
  /// **'Grounded in your library'**
  String get resultsGroundedInLibrary;

  /// No description provided for @resultsSourceCitation.
  ///
  /// In en, this message translates to:
  /// **'From: {label}'**
  String resultsSourceCitation(String label);

  /// No description provided for @supportRequestSponsoredTitle.
  ///
  /// In en, this message translates to:
  /// **'Request sponsored ads'**
  String get supportRequestSponsoredTitle;

  /// No description provided for @supportRequestSponsoredSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Email us if you want to advertise with Rivox'**
  String get supportRequestSponsoredSubtitle;

  /// No description provided for @supportRequestSponsoredEmailSubject.
  ///
  /// In en, this message translates to:
  /// **'Sponsored ads request - Rivox'**
  String get supportRequestSponsoredEmailSubject;

  /// No description provided for @supportRequestSponsoredEmailBody.
  ///
  /// In en, this message translates to:
  /// **'Hi, I would like to discuss sponsored ads / partnerships for Rivox.\n\nCompany:\nWebsite:\nMessage:\n'**
  String get supportRequestSponsoredEmailBody;

  /// No description provided for @settingsReminderPlaySound.
  ///
  /// In en, this message translates to:
  /// **'Play sound'**
  String get settingsReminderPlaySound;

  /// No description provided for @settingsReminderVibrate.
  ///
  /// In en, this message translates to:
  /// **'Vibrate'**
  String get settingsReminderVibrate;

  /// No description provided for @historySegmentQuizzes.
  ///
  /// In en, this message translates to:
  /// **'Quizzes'**
  String get historySegmentQuizzes;

  /// No description provided for @historySegmentNotifications.
  ///
  /// In en, this message translates to:
  /// **'Daily study'**
  String get historySegmentNotifications;

  /// No description provided for @historyNotificationsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No daily study picks yet. Validated articles and videos will appear here.'**
  String get historyNotificationsEmpty;

  /// No description provided for @dailyContentReadyTitle.
  ///
  /// In en, this message translates to:
  /// **'Today\'s learning pick'**
  String get dailyContentReadyTitle;

  /// No description provided for @dailyContentReadyBody.
  ///
  /// In en, this message translates to:
  /// **'A free article and video for your goals are ready.'**
  String get dailyContentReadyBody;

  /// No description provided for @dailyContentDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Today\'s learning pick'**
  String get dailyContentDetailTitle;

  /// No description provided for @dailyContentCardSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Open today\'s validated article and video'**
  String get dailyContentCardSubtitle;

  /// No description provided for @dailyContentTypeArticle.
  ///
  /// In en, this message translates to:
  /// **'Article'**
  String get dailyContentTypeArticle;

  /// No description provided for @dailyContentTypeVideo.
  ///
  /// In en, this message translates to:
  /// **'Video'**
  String get dailyContentTypeVideo;

  /// No description provided for @dailyContentOpenArticle.
  ///
  /// In en, this message translates to:
  /// **'Read in app'**
  String get dailyContentOpenArticle;

  /// No description provided for @dailyContentOpenExternally.
  ///
  /// In en, this message translates to:
  /// **'Open externally'**
  String get dailyContentOpenExternally;

  /// No description provided for @dailyContentEmpty.
  ///
  /// In en, this message translates to:
  /// **'No learning pick yet. Generate one when AI is online.'**
  String get dailyContentEmpty;

  /// No description provided for @dailyContentGenerating.
  ///
  /// In en, this message translates to:
  /// **'Finding free article and video...'**
  String get dailyContentGenerating;

  /// No description provided for @dailyContentGenerate.
  ///
  /// In en, this message translates to:
  /// **'Generate today\'s pick'**
  String get dailyContentGenerate;

  /// No description provided for @dailyContentVideoSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Watch a relevant video for {topic}'**
  String dailyContentVideoSubtitle(String topic);

  /// No description provided for @dailyContentVideoSubtitleForGoal.
  ///
  /// In en, this message translates to:
  /// **'Watch a relevant video for your goal'**
  String get dailyContentVideoSubtitleForGoal;

  /// No description provided for @resultsAnswerReferences.
  ///
  /// In en, this message translates to:
  /// **'References'**
  String get resultsAnswerReferences;

  /// No description provided for @libraryErrorInvalidUrl.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid URL (include https://).'**
  String get libraryErrorInvalidUrl;

  /// No description provided for @libraryErrorHttpsOnly.
  ///
  /// In en, this message translates to:
  /// **'Only https links are supported.'**
  String get libraryErrorHttpsOnly;

  /// No description provided for @libraryErrorEmptyPage.
  ///
  /// In en, this message translates to:
  /// **'That page has no readable text.'**
  String get libraryErrorEmptyPage;

  /// No description provided for @libraryErrorNotEnoughText.
  ///
  /// In en, this message translates to:
  /// **'Not enough text to index this source.'**
  String get libraryErrorNotEnoughText;

  /// No description provided for @libraryErrorNoContent.
  ///
  /// In en, this message translates to:
  /// **'No content found to index.'**
  String get libraryErrorNoContent;

  /// No description provided for @libraryErrorInvalidUpload.
  ///
  /// In en, this message translates to:
  /// **'Could not read that file. Try PDF or plain text.'**
  String get libraryErrorInvalidUpload;

  /// No description provided for @libraryErrorNotResume.
  ///
  /// In en, this message translates to:
  /// **'This file does not look like a resume.'**
  String get libraryErrorNotResume;

  /// No description provided for @libraryErrorNotJd.
  ///
  /// In en, this message translates to:
  /// **'This file does not look like a job description.'**
  String get libraryErrorNotJd;

  /// No description provided for @libraryErrorIndexFailed.
  ///
  /// In en, this message translates to:
  /// **'Indexing failed. Try again or use a different file.'**
  String get libraryErrorIndexFailed;

  /// No description provided for @learnFromMyContentTitle.
  ///
  /// In en, this message translates to:
  /// **'From my content'**
  String get learnFromMyContentTitle;

  /// No description provided for @learnFromMyContentSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Build a path grounded in your indexed library sources.'**
  String get learnFromMyContentSubtitle;

  /// No description provided for @learnFromMyContentNeedLibrary.
  ///
  /// In en, this message translates to:
  /// **'Add and index sources in My library first.'**
  String get learnFromMyContentNeedLibrary;

  /// No description provided for @pathCompletedGenerateAnotherTitle.
  ///
  /// In en, this message translates to:
  /// **'Path complete'**
  String get pathCompletedGenerateAnotherTitle;

  /// No description provided for @pathCompletedGenerateAnotherBody.
  ///
  /// In en, this message translates to:
  /// **'Start a new learning path when you are ready.'**
  String get pathCompletedGenerateAnotherBody;

  /// No description provided for @pathCompletedGenerateAnotherCta.
  ///
  /// In en, this message translates to:
  /// **'Generate another path'**
  String get pathCompletedGenerateAnotherCta;

  /// No description provided for @pathCompletedDismiss.
  ///
  /// In en, this message translates to:
  /// **'Back to Learn'**
  String get pathCompletedDismiss;

  /// No description provided for @careerDrillSelfIntroTheme.
  ///
  /// In en, this message translates to:
  /// **'Self introduction'**
  String get careerDrillSelfIntroTheme;

  /// No description provided for @providersInsecureEndpointTitle.
  ///
  /// In en, this message translates to:
  /// **'Insecure endpoint'**
  String get providersInsecureEndpointTitle;

  /// No description provided for @providersInsecureEndpointBody.
  ///
  /// In en, this message translates to:
  /// **'This custom URL uses http:// instead of https://. Your API key could be exposed on the network. Continue only if you trust this endpoint.'**
  String get providersInsecureEndpointBody;

  /// No description provided for @providersInsecureUseAnyway.
  ///
  /// In en, this message translates to:
  /// **'Use anyway'**
  String get providersInsecureUseAnyway;

  /// No description provided for @providersBaseUrlMustHttps.
  ///
  /// In en, this message translates to:
  /// **'Base URL must start with https://'**
  String get providersBaseUrlMustHttps;

  /// No description provided for @errorSomethingWentWrong.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get errorSomethingWentWrong;

  /// No description provided for @errorTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get errorTryAgain;

  /// No description provided for @librarySourceMeta.
  ///
  /// In en, this message translates to:
  /// **'{type} · {status}'**
  String librarySourceMeta(String type, String status);

  /// No description provided for @savedArticlesTitle.
  ///
  /// In en, this message translates to:
  /// **'Saved articles'**
  String get savedArticlesTitle;

  /// No description provided for @savedArticlesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Articles you bookmarked from daily picks and learning paths'**
  String get savedArticlesSubtitle;

  /// No description provided for @savedArticlesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No saved articles yet. Tap the bookmark icon while reading an article.'**
  String get savedArticlesEmpty;

  /// No description provided for @articleBookmarkSave.
  ///
  /// In en, this message translates to:
  /// **'Save article'**
  String get articleBookmarkSave;

  /// No description provided for @articleBookmarkSaved.
  ///
  /// In en, this message translates to:
  /// **'Article saved'**
  String get articleBookmarkSaved;

  /// No description provided for @articleBookmarkRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove bookmark'**
  String get articleBookmarkRemove;

  /// No description provided for @articleBookmarkRemoved.
  ///
  /// In en, this message translates to:
  /// **'Bookmark removed'**
  String get articleBookmarkRemoved;

  /// No description provided for @flashcardsTitle.
  ///
  /// In en, this message translates to:
  /// **'Flashcards'**
  String get flashcardsTitle;

  /// No description provided for @flashcardsDueCount.
  ///
  /// In en, this message translates to:
  /// **'{count} due for review'**
  String flashcardsDueCount(int count);

  /// No description provided for @flashcardsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No cards due right now. Great job staying on top of your reviews!'**
  String get flashcardsEmpty;

  /// No description provided for @flashcardShowAnswer.
  ///
  /// In en, this message translates to:
  /// **'Show answer'**
  String get flashcardShowAnswer;

  /// No description provided for @flashcardExplanationLabel.
  ///
  /// In en, this message translates to:
  /// **'Why'**
  String get flashcardExplanationLabel;

  /// No description provided for @flashcardAgain.
  ///
  /// In en, this message translates to:
  /// **'Again'**
  String get flashcardAgain;

  /// No description provided for @flashcardHard.
  ///
  /// In en, this message translates to:
  /// **'Hard'**
  String get flashcardHard;

  /// No description provided for @flashcardGood.
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get flashcardGood;

  /// No description provided for @flashcardEasy.
  ///
  /// In en, this message translates to:
  /// **'Easy'**
  String get flashcardEasy;

  /// No description provided for @resultsReviewMistakesAsFlashcards.
  ///
  /// In en, this message translates to:
  /// **'Review {count} mistakes as flashcards'**
  String resultsReviewMistakesAsFlashcards(int count);

  /// No description provided for @flashcardsCreatedSnackbar.
  ///
  /// In en, this message translates to:
  /// **'{count} flashcards created'**
  String flashcardsCreatedSnackbar(int count);

  /// No description provided for @libraryGenerateFlashcards.
  ///
  /// In en, this message translates to:
  /// **'Generate flashcards from my library'**
  String get libraryGenerateFlashcards;

  /// No description provided for @settingsPaletteTitle.
  ///
  /// In en, this message translates to:
  /// **'Colour palette'**
  String get settingsPaletteTitle;

  /// No description provided for @settingsPaletteHint.
  ///
  /// In en, this message translates to:
  /// **'Changes the app colours, in light and dark.'**
  String get settingsPaletteHint;

  /// No description provided for @paletteIndigo.
  ///
  /// In en, this message translates to:
  /// **'Indigo'**
  String get paletteIndigo;

  /// No description provided for @paletteBlue.
  ///
  /// In en, this message translates to:
  /// **'Blue'**
  String get paletteBlue;

  /// No description provided for @paletteSky.
  ///
  /// In en, this message translates to:
  /// **'Sky'**
  String get paletteSky;

  /// No description provided for @paletteViolet.
  ///
  /// In en, this message translates to:
  /// **'Violet'**
  String get paletteViolet;

  /// No description provided for @paletteFuchsia.
  ///
  /// In en, this message translates to:
  /// **'Fuchsia'**
  String get paletteFuchsia;

  /// No description provided for @paletteTeal.
  ///
  /// In en, this message translates to:
  /// **'Teal'**
  String get paletteTeal;

  /// No description provided for @paletteGraphite.
  ///
  /// In en, this message translates to:
  /// **'Graphite'**
  String get paletteGraphite;

  /// No description provided for @homeNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get homeNotifications;

  /// No description provided for @homeOpenPath.
  ///
  /// In en, this message translates to:
  /// **'Open your learning path'**
  String get homeOpenPath;

  /// No description provided for @homeViewAll.
  ///
  /// In en, this message translates to:
  /// **'View all'**
  String get homeViewAll;

  /// No description provided for @commonUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get commonUndo;

  /// No description provided for @errorShowDetails.
  ///
  /// In en, this message translates to:
  /// **'Show details'**
  String get errorShowDetails;

  /// No description provided for @errorHideDetails.
  ///
  /// In en, this message translates to:
  /// **'Hide details'**
  String get errorHideDetails;

  /// No description provided for @errorNoInternet.
  ///
  /// In en, this message translates to:
  /// **'No internet connection. Check your network and try again.'**
  String get errorNoInternet;

  /// No description provided for @errorRateLimit.
  ///
  /// In en, this message translates to:
  /// **'Rate limit reached. Please wait a moment and try again.'**
  String get errorRateLimit;

  /// No description provided for @errorTimeout.
  ///
  /// In en, this message translates to:
  /// **'This request timed out. Please try again.'**
  String get errorTimeout;

  /// No description provided for @errorStorage.
  ///
  /// In en, this message translates to:
  /// **'Could not read or save local data. Please try again.'**
  String get errorStorage;

  /// No description provided for @offlineBannerMessage.
  ///
  /// In en, this message translates to:
  /// **'You appear to be offline. Some features need an internet connection.'**
  String get offlineBannerMessage;

  /// No description provided for @quizPlayExitTooltip.
  ///
  /// In en, this message translates to:
  /// **'Exit quiz'**
  String get quizPlayExitTooltip;

  /// No description provided for @quizPlayExitConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave quiz?'**
  String get quizPlayExitConfirmTitle;

  /// No description provided for @quizPlayExitConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Your answers in this session will be lost.'**
  String get quizPlayExitConfirmBody;

  /// No description provided for @quizPlayExitLeave.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get quizPlayExitLeave;

  /// No description provided for @quizPlaySubmitConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Submit quiz?'**
  String get quizPlaySubmitConfirmTitle;

  /// No description provided for @quizPlaySubmitUnanswered.
  ///
  /// In en, this message translates to:
  /// **'You still have {count} unanswered questions. Submit anyway?'**
  String quizPlaySubmitUnanswered(int count);

  /// No description provided for @quizPlayTimerUrgent.
  ///
  /// In en, this message translates to:
  /// **'Low time'**
  String get quizPlayTimerUrgent;

  /// No description provided for @onboardingSaveFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Could not finish setup'**
  String get onboardingSaveFailedTitle;

  /// No description provided for @onboardingSaveFailedBody.
  ///
  /// In en, this message translates to:
  /// **'Your preferences could not be saved right now. Please try again.'**
  String get onboardingSaveFailedBody;

  /// No description provided for @settingsGoalSwitchFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not switch goal. Your current goal was kept.'**
  String get settingsGoalSwitchFailed;

  /// No description provided for @settingsResetFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not reset app data. Please try again.'**
  String get settingsResetFailed;

  /// No description provided for @examMockUnitsHelper.
  ///
  /// In en, this message translates to:
  /// **'Select at least one unit above to start a mock exam.'**
  String get examMockUnitsHelper;

  /// No description provided for @historyDeleteSuccess.
  ///
  /// In en, this message translates to:
  /// **'Quiz deleted'**
  String get historyDeleteSuccess;

  /// No description provided for @librarySourceDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove source?'**
  String get librarySourceDeleteTitle;

  /// No description provided for @librarySourceDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'Remove \"{title}\" and its indexed notes from your library?'**
  String librarySourceDeleteBody(String title);

  /// No description provided for @librarySourceDeleted.
  ///
  /// In en, this message translates to:
  /// **'Source removed'**
  String get librarySourceDeleted;

  /// No description provided for @skillDeleteConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove skill?'**
  String get skillDeleteConfirmTitle;

  /// No description provided for @skillDeleteSuccess.
  ///
  /// In en, this message translates to:
  /// **'Skill removed'**
  String get skillDeleteSuccess;

  /// No description provided for @providerDeleteConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete AI provider?'**
  String get providerDeleteConfirmTitle;

  /// No description provided for @providerDeleteConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Remove \"{name}\" and its stored API key from this device?'**
  String providerDeleteConfirmBody(String name);

  /// No description provided for @settingsImportConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Import backup data?'**
  String get settingsImportConfirmTitle;

  /// No description provided for @settingsImportConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'This will overwrite your profile, settings, and matching quiz or stats data.'**
  String get settingsImportConfirmBody;

  /// No description provided for @settingsImportConfirmButton.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get settingsImportConfirmButton;

  /// No description provided for @legalDocNotFound.
  ///
  /// In en, this message translates to:
  /// **'Document not found'**
  String get legalDocNotFound;

  /// No description provided for @flashcardsSessionCompleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Session complete'**
  String get flashcardsSessionCompleteTitle;

  /// No description provided for @flashcardsSessionCompleteBody.
  ///
  /// In en, this message translates to:
  /// **'You reviewed {count} cards in this session.'**
  String flashcardsSessionCompleteBody(int count);

  /// No description provided for @flashcardsBackToLearn.
  ///
  /// In en, this message translates to:
  /// **'Back to Path'**
  String get flashcardsBackToLearn;

  /// No description provided for @examPlanPrevWeek.
  ///
  /// In en, this message translates to:
  /// **'Previous week'**
  String get examPlanPrevWeek;

  /// No description provided for @examPlanNextWeek.
  ///
  /// In en, this message translates to:
  /// **'Next week'**
  String get examPlanNextWeek;

  /// No description provided for @commonShow.
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get commonShow;

  /// No description provided for @commonHide.
  ///
  /// In en, this message translates to:
  /// **'Hide'**
  String get commonHide;

  /// No description provided for @pathModuleExpand.
  ///
  /// In en, this message translates to:
  /// **'Expand module'**
  String get pathModuleExpand;

  /// No description provided for @pathModuleCollapse.
  ///
  /// In en, this message translates to:
  /// **'Collapse module'**
  String get pathModuleCollapse;

  /// No description provided for @chatNewConversation.
  ///
  /// In en, this message translates to:
  /// **'New conversation'**
  String get chatNewConversation;

  /// No description provided for @chatNewConversationTitle.
  ///
  /// In en, this message translates to:
  /// **'Start a new conversation?'**
  String get chatNewConversationTitle;

  /// No description provided for @chatNewConversationBody.
  ///
  /// In en, this message translates to:
  /// **'This clears the current chat messages from this screen. Your saved quizzes and library stay safe.'**
  String get chatNewConversationBody;

  /// No description provided for @chatMicUnavailableTitle.
  ///
  /// In en, this message translates to:
  /// **'Voice input needs a Whisper key'**
  String get chatMicUnavailableTitle;

  /// No description provided for @chatMicUnavailableBody.
  ///
  /// In en, this message translates to:
  /// **'Configure speech-to-text in AI Settings to use voice input.'**
  String get chatMicUnavailableBody;

  /// No description provided for @chatMicPermissionTitle.
  ///
  /// In en, this message translates to:
  /// **'Microphone permission required'**
  String get chatMicPermissionTitle;

  /// No description provided for @chatMicPermissionBody.
  ///
  /// In en, this message translates to:
  /// **'Allow microphone access in your device settings to record voice messages.'**
  String get chatMicPermissionBody;

  /// No description provided for @chatOpenSettings.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get chatOpenSettings;

  /// No description provided for @chatOpenAiSettings.
  ///
  /// In en, this message translates to:
  /// **'AI settings'**
  String get chatOpenAiSettings;

  /// No description provided for @supportEmailCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied {email} to clipboard'**
  String supportEmailCopied(String email);

  /// No description provided for @spokenPracticeOpen.
  ///
  /// In en, this message translates to:
  /// **'Spoken & written practice'**
  String get spokenPracticeOpen;

  /// No description provided for @splashLoadFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Could not load your profile'**
  String get splashLoadFailedTitle;

  /// No description provided for @splashLoadFailedBody.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong while opening your local data. Please try again.'**
  String get splashLoadFailedBody;

  /// No description provided for @resumeScreenerTitle.
  ///
  /// In en, this message translates to:
  /// **'Resume screener'**
  String get resumeScreenerTitle;

  /// No description provided for @resumeScreenerIntroTitle.
  ///
  /// In en, this message translates to:
  /// **'Prepare for a new role'**
  String get resumeScreenerIntroTitle;

  /// No description provided for @resumeScreenerIntroBody.
  ///
  /// In en, this message translates to:
  /// **'Free. Get your resume rated out of 10, checked the way an ATS reads it, and rewritten from the review.'**
  String get resumeScreenerIntroBody;

  /// No description provided for @resumeScreenerRoleLabel.
  ///
  /// In en, this message translates to:
  /// **'Role you are aiming for (optional)'**
  String get resumeScreenerRoleLabel;

  /// No description provided for @resumeScreenerRoleHint.
  ///
  /// In en, this message translates to:
  /// **'For example: Credit Analyst'**
  String get resumeScreenerRoleHint;

  /// No description provided for @resumeScreenerResumeLabel.
  ///
  /// In en, this message translates to:
  /// **'Your resume (paste the text)'**
  String get resumeScreenerResumeLabel;

  /// No description provided for @resumeScreenerImportFile.
  ///
  /// In en, this message translates to:
  /// **'Import a file'**
  String get resumeScreenerImportFile;

  /// No description provided for @resumeScreenerClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get resumeScreenerClear;

  /// No description provided for @resumeScreenerHideJd.
  ///
  /// In en, this message translates to:
  /// **'Hide the job description'**
  String get resumeScreenerHideJd;

  /// No description provided for @resumeScreenerAddJd.
  ///
  /// In en, this message translates to:
  /// **'Add a job description (optional)'**
  String get resumeScreenerAddJd;

  /// No description provided for @resumeScreenerJdLabel.
  ///
  /// In en, this message translates to:
  /// **'Job description'**
  String get resumeScreenerJdLabel;

  /// No description provided for @resumeScreenerJdHelper.
  ///
  /// In en, this message translates to:
  /// **'Paste the posting to check your resume against its words.'**
  String get resumeScreenerJdHelper;

  /// No description provided for @resumeScreenerReviewing.
  ///
  /// In en, this message translates to:
  /// **'Reviewing...'**
  String get resumeScreenerReviewing;

  /// No description provided for @resumeScreenerReviewButton.
  ///
  /// In en, this message translates to:
  /// **'Review my resume'**
  String get resumeScreenerReviewButton;

  /// No description provided for @resumeScreenerReading.
  ///
  /// In en, this message translates to:
  /// **'Reading your resume...'**
  String get resumeScreenerReading;

  /// No description provided for @resumeScreenerMinCharsHint.
  ///
  /// In en, this message translates to:
  /// **'Paste more of your resume: at least {count} characters are needed.'**
  String resumeScreenerMinCharsHint(int count);

  /// No description provided for @resumeScreenerOfflineTitle.
  ///
  /// In en, this message translates to:
  /// **'Offline check'**
  String get resumeScreenerOfflineTitle;

  /// No description provided for @resumeScreenerOfflineBody.
  ///
  /// In en, this message translates to:
  /// **'The AI review was not available, so this score comes from the measured checks only. Run it again when you are online for a read of the content itself.'**
  String get resumeScreenerOfflineBody;

  /// No description provided for @resumeScreenerHowItScores.
  ///
  /// In en, this message translates to:
  /// **'How it scores'**
  String get resumeScreenerHowItScores;

  /// No description provided for @resumeScreenerWhatWorks.
  ///
  /// In en, this message translates to:
  /// **'What works'**
  String get resumeScreenerWhatWorks;

  /// No description provided for @resumeScreenerWhatToFix.
  ///
  /// In en, this message translates to:
  /// **'What to fix'**
  String get resumeScreenerWhatToFix;

  /// No description provided for @resumeScreenerNothingToFix.
  ///
  /// In en, this message translates to:
  /// **'Nothing left to fix.'**
  String get resumeScreenerNothingToFix;

  /// No description provided for @resumeScreenerPriorityHigh.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get resumeScreenerPriorityHigh;

  /// No description provided for @resumeScreenerPriorityMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get resumeScreenerPriorityMedium;

  /// No description provided for @resumeScreenerPriorityLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get resumeScreenerPriorityLow;

  /// No description provided for @resumeScreenerAtsCheck.
  ///
  /// In en, this message translates to:
  /// **'ATS check'**
  String get resumeScreenerAtsCheck;

  /// No description provided for @resumeScreenerAtsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Measured from your text, the same way every time.'**
  String get resumeScreenerAtsSubtitle;

  /// No description provided for @resumeScreenerKeywords.
  ///
  /// In en, this message translates to:
  /// **'Keywords from the role'**
  String get resumeScreenerKeywords;

  /// No description provided for @resumeScreenerConclusion.
  ///
  /// In en, this message translates to:
  /// **'Conclusion'**
  String get resumeScreenerConclusion;

  /// No description provided for @resumeScreenerDoTheseFirst.
  ///
  /// In en, this message translates to:
  /// **'Do these first'**
  String get resumeScreenerDoTheseFirst;

  /// No description provided for @resumeScreenerWriting.
  ///
  /// In en, this message translates to:
  /// **'Writing your resume...'**
  String get resumeScreenerWriting;

  /// No description provided for @resumeScreenerImproveButton.
  ///
  /// In en, this message translates to:
  /// **'Create an improved resume'**
  String get resumeScreenerImproveButton;

  /// No description provided for @resumeScreenerImproveFailed.
  ///
  /// In en, this message translates to:
  /// **'The improved resume could not be written right now. Try again, or use the template below.'**
  String get resumeScreenerImproveFailed;

  /// No description provided for @resumeScreenerImprovedTitle.
  ///
  /// In en, this message translates to:
  /// **'Your improved resume'**
  String get resumeScreenerImprovedTitle;

  /// No description provided for @resumeScreenerAtsSingle.
  ///
  /// In en, this message translates to:
  /// **'ATS check of this version: {score} / 10.'**
  String resumeScreenerAtsSingle(String score);

  /// No description provided for @resumeScreenerAtsCompare.
  ///
  /// In en, this message translates to:
  /// **'ATS check: {before} before, {after} now (out of 10).'**
  String resumeScreenerAtsCompare(String before, String after);

  /// No description provided for @resumeScreenerVerifyTitle.
  ///
  /// In en, this message translates to:
  /// **'Check every line before you send it'**
  String get resumeScreenerVerifyTitle;

  /// No description provided for @resumeScreenerVerifyBody.
  ///
  /// In en, this message translates to:
  /// **'Where you see [add number], add your real figure. Keep nothing that is not true. Then run the review again to see the new rating.'**
  String get resumeScreenerVerifyBody;

  /// No description provided for @resumeScreenerWhatChanged.
  ///
  /// In en, this message translates to:
  /// **'What changed'**
  String get resumeScreenerWhatChanged;

  /// No description provided for @resumeScreenerCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get resumeScreenerCopy;

  /// No description provided for @resumeScreenerShare.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get resumeScreenerShare;

  /// No description provided for @resumeScreenerReviewVersion.
  ///
  /// In en, this message translates to:
  /// **'Review this version'**
  String get resumeScreenerReviewVersion;

  /// No description provided for @resumeScreenerTemplateTitle.
  ///
  /// In en, this message translates to:
  /// **'Common ATS template'**
  String get resumeScreenerTemplateTitle;

  /// No description provided for @resumeScreenerShowTemplate.
  ///
  /// In en, this message translates to:
  /// **'Show the template'**
  String get resumeScreenerShowTemplate;

  /// No description provided for @resumeScreenerHideTemplate.
  ///
  /// In en, this message translates to:
  /// **'Hide the template'**
  String get resumeScreenerHideTemplate;

  /// No description provided for @resumeScreenerTemplateSubtitle.
  ///
  /// In en, this message translates to:
  /// **'The one-column layout that every applicant tracking system reads correctly.'**
  String get resumeScreenerTemplateSubtitle;

  /// No description provided for @resumeScreenerCopyTemplate.
  ///
  /// In en, this message translates to:
  /// **'Copy the template'**
  String get resumeScreenerCopyTemplate;

  /// No description provided for @resumeScreenerCopied.
  ///
  /// In en, this message translates to:
  /// **'{what} copied'**
  String resumeScreenerCopied(String what);

  /// No description provided for @resumeScreenerResumeLabelShort.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get resumeScreenerResumeLabelShort;

  /// No description provided for @resumeScreenerTemplateLabelShort.
  ///
  /// In en, this message translates to:
  /// **'Template'**
  String get resumeScreenerTemplateLabelShort;

  /// No description provided for @resumeScreenerScanPdfHint.
  ///
  /// In en, this message translates to:
  /// **'{error}. A PDF made from a scan has no text to read: paste the text instead.'**
  String resumeScreenerScanPdfHint(String error);

  /// No description provided for @authRestorePromptTitle.
  ///
  /// In en, this message translates to:
  /// **'Saved profile and goals found'**
  String get authRestorePromptTitle;

  /// No description provided for @authRestorePromptBody.
  ///
  /// In en, this message translates to:
  /// **'We found a saved profile on your account ({summary}). Restore it now to pick up where you left off?'**
  String authRestorePromptBody(String summary);

  /// No description provided for @authRestoreGoalSummary.
  ///
  /// In en, this message translates to:
  /// **'Goal: {goal}'**
  String authRestoreGoalSummary(String goal);

  /// No description provided for @authRestoreNameSummary.
  ///
  /// In en, this message translates to:
  /// **'Name: {name}'**
  String authRestoreNameSummary(String name);

  /// No description provided for @authRestoreButton.
  ///
  /// In en, this message translates to:
  /// **'Restore saved profile & goals'**
  String get authRestoreButton;

  /// No description provided for @authStartFreshButton.
  ///
  /// In en, this message translates to:
  /// **'Start fresh instead'**
  String get authStartFreshButton;

  /// No description provided for @authRestoringProgress.
  ///
  /// In en, this message translates to:
  /// **'Restoring your profile and goals...'**
  String get authRestoringProgress;

  /// No description provided for @authRestoreFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not restore your saved profile right now. You can continue with setup or try again from Settings.'**
  String get authRestoreFailed;

  /// No description provided for @settingsSectionAccountSync.
  ///
  /// In en, this message translates to:
  /// **'Account & Goal Sync'**
  String get settingsSectionAccountSync;

  /// No description provided for @accountSyncSignedOutSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to back up and sync your profile, preferences, and learning goals across devices. Passwords and AI keys are never uploaded.'**
  String get accountSyncSignedOutSubtitle;

  /// No description provided for @accountSyncSignInWithEmail.
  ///
  /// In en, this message translates to:
  /// **'Sign in with email'**
  String get accountSyncSignInWithEmail;

  /// No description provided for @accountSyncSignedInAs.
  ///
  /// In en, this message translates to:
  /// **'Signed in as {email}'**
  String accountSyncSignedInAs(String email);

  /// No description provided for @accountSyncSyncing.
  ///
  /// In en, this message translates to:
  /// **'Syncing your profile and goals...'**
  String get accountSyncSyncing;

  /// No description provided for @accountSyncPending.
  ///
  /// In en, this message translates to:
  /// **'Changes waiting to sync'**
  String get accountSyncPending;

  /// No description provided for @accountSyncLastSynced.
  ///
  /// In en, this message translates to:
  /// **'Last synced: {time}'**
  String accountSyncLastSynced(String time);

  /// No description provided for @accountSyncNotSyncedYet.
  ///
  /// In en, this message translates to:
  /// **'Not synced yet'**
  String get accountSyncNotSyncedYet;

  /// No description provided for @accountSyncNowButton.
  ///
  /// In en, this message translates to:
  /// **'Sync now'**
  String get accountSyncNowButton;

  /// No description provided for @accountSyncSuccess.
  ///
  /// In en, this message translates to:
  /// **'Profile and goals synced to your account.'**
  String get accountSyncSuccess;

  /// No description provided for @accountSyncFailedQueued.
  ///
  /// In en, this message translates to:
  /// **'Offline or unavailable right now. Changes are saved locally and queued to sync automatically.'**
  String get accountSyncFailedQueued;

  /// No description provided for @accountSyncRemoteFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'Saved cloud profile found'**
  String get accountSyncRemoteFoundTitle;

  /// No description provided for @accountSyncRemoteFoundBody.
  ///
  /// In en, this message translates to:
  /// **'We found saved profile and goal data on this account ({summary}). Restore it onto this device or keep your current local goals?'**
  String accountSyncRemoteFoundBody(String summary);

  /// No description provided for @accountSyncRestoreButton.
  ///
  /// In en, this message translates to:
  /// **'Restore from cloud'**
  String get accountSyncRestoreButton;

  /// No description provided for @accountSyncKeepLocalButton.
  ///
  /// In en, this message translates to:
  /// **'Keep this device'**
  String get accountSyncKeepLocalButton;

  /// No description provided for @accountSyncRestoredSuccess.
  ///
  /// In en, this message translates to:
  /// **'Profile and goals restored from your account.'**
  String get accountSyncRestoredSuccess;

  /// No description provided for @accountDeleteButton.
  ///
  /// In en, this message translates to:
  /// **'Delete account & cloud data'**
  String get accountDeleteButton;

  /// No description provided for @accountDeleteConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete account & cloud data?'**
  String get accountDeleteConfirmTitle;

  /// No description provided for @accountDeleteConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'This permanently deletes your cloud profile, synced goals, any cloud backup metadata, and your sign-in account. Local study data on this device stays until you reset the app.'**
  String get accountDeleteConfirmBody;

  /// No description provided for @accountDeleteConfirmButton.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get accountDeleteConfirmButton;

  /// No description provided for @accountDeleteSuccess.
  ///
  /// In en, this message translates to:
  /// **'Account and cloud data deleted.'**
  String get accountDeleteSuccess;

  /// No description provided for @accountDeleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not delete account: {error}'**
  String accountDeleteFailed(String error);

  /// No description provided for @accountDeleteRecentLoginTitle.
  ///
  /// In en, this message translates to:
  /// **'Recent sign-in required'**
  String get accountDeleteRecentLoginTitle;

  /// No description provided for @accountDeleteRecentLoginBody.
  ///
  /// In en, this message translates to:
  /// **'For security, please sign out and sign in again before deleting your account.'**
  String get accountDeleteRecentLoginBody;

  /// No description provided for @accountDeleteSignOutRetry.
  ///
  /// In en, this message translates to:
  /// **'Sign out to re-authenticate'**
  String get accountDeleteSignOutRetry;

  /// No description provided for @youConceptMapTitle.
  ///
  /// In en, this message translates to:
  /// **'Concept Mastery Map'**
  String get youConceptMapTitle;

  /// No description provided for @youConceptMapSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Explore mastered, developing, and weak topics locally'**
  String get youConceptMapSubtitle;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['ar', 'bn', 'de', 'en', 'es', 'fr', 'hi', 'ja', 'ml', 'mr', 'pt', 'ta', 'te', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {


  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar': return AppLocalizationsAr();
    case 'bn': return AppLocalizationsBn();
    case 'de': return AppLocalizationsDe();
    case 'en': return AppLocalizationsEn();
    case 'es': return AppLocalizationsEs();
    case 'fr': return AppLocalizationsFr();
    case 'hi': return AppLocalizationsHi();
    case 'ja': return AppLocalizationsJa();
    case 'ml': return AppLocalizationsMl();
    case 'mr': return AppLocalizationsMr();
    case 'pt': return AppLocalizationsPt();
    case 'ta': return AppLocalizationsTa();
    case 'te': return AppLocalizationsTe();
    case 'zh': return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.'
  );
}
