// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Tamil (`ta`).
class AppLocalizationsTa extends AppLocalizations {
  AppLocalizationsTa([String locale = 'ta']) : super(locale);

  @override
  String get appName => 'Rivox';

  @override
  String get organizationName => 'Hassmire Ventures';

  @override
  String get organizationTagline => 'The AI App for Learning Anything';

  @override
  String splashByOrganization(String organizationName) {
    return '$organizationName மூலம்';
  }

  @override
  String get navHome => 'முகப்பு';

  @override
  String get navAsk => 'Ask';

  @override
  String get navLearn => 'கற்றல்';

  @override
  String get navPlay => 'விளையாடு';

  @override
  String get navYou => 'You';

  @override
  String get navHistory => 'வரலாறு';

  @override
  String get youScreenSubtitle => 'Settings, progress, and support';

  @override
  String get youSettingsSubtitle => 'AI, privacy, reminders, and data';

  @override
  String get youHistorySubtitle => 'Quizzes, paths, and activity';

  @override
  String get youSupportSubtitle => 'Rate the app or get help';

  @override
  String get settingsSupportNoInterstitialHint => 'Support us from the Support screen — no ads while you change trust settings here.';

  @override
  String get tourAskTitle => 'Ask Rivox';

  @override
  String get tourAskBody => 'Chat is a full tab now. Attach notes, get quizzes, and edit your plan without hunting for a button.';

  @override
  String get tourYouTitle => 'You';

  @override
  String get tourYouBody => 'Open settings, full history, and support from one place.';

  @override
  String get settingsTooltip => 'அமைப்புகள்';

  @override
  String get settingsTitle => 'அமைப்புகள்';

  @override
  String get commonCancel => 'ரத்து செய்';

  @override
  String get commonSave => 'சேமி';

  @override
  String get commonClear => 'அழி';

  @override
  String get commonReset => 'மீட்டமை';

  @override
  String get commonDismiss => 'நிராகரி';

  @override
  String get commonEdit => 'திருத்து';

  @override
  String get commonDelete => 'நீக்கு';

  @override
  String get commonRequired => 'தேவை';

  @override
  String get commonNone => 'இல்லை';

  @override
  String get commonOff => 'அணை';

  @override
  String get commonGoHome => 'முகப்புக்கு செல்';

  @override
  String get interviewTtsMute => 'Mute question readout';

  @override
  String get interviewTtsUnmute => 'Read questions aloud';

  @override
  String get pathMapViewButton => 'Map view';

  @override
  String get pathListViewButton => 'List view';

  @override
  String get voiceInterviewToneLabel => 'Feedback tone';

  @override
  String get voiceInterviewToneStrict => 'Strict';

  @override
  String get voiceInterviewToneFriendly => 'Friendly';

  @override
  String get resultsSpeechDeliveryTitle => 'Speech delivery';

  @override
  String resultsSpeechPace(int wpm) {
    return '$wpm words/min';
  }

  @override
  String resultsSpeechFillerWords(int count) {
    return '$count filler words';
  }

  @override
  String get cameraScanTitle => 'Scan pages';

  @override
  String get cameraScanCaptureButton => 'Capture';

  @override
  String cameraScanDoneButton(int count) {
    return 'Done ($count)';
  }

  @override
  String get cameraScanReviewTitle => 'Review scanned text';

  @override
  String get cameraScanReviewHint => 'Edit anything OCR got wrong before adding it to your library.';

  @override
  String get cameraScanConfirmButton => 'Add to Library';

  @override
  String get cameraScanPermissionDenied => 'Camera permission is needed to scan pages.';

  @override
  String get cameraScanNoCamera => 'No camera was found on this device.';

  @override
  String get cameraScanInitFailed => 'Couldn\'t start the camera. Try again.';

  @override
  String get cameraScanOcrFailed => 'Couldn\'t read text from the scanned pages. Try again.';

  @override
  String get cameraScanEmptyText => 'No text was found. You can still edit this box manually, or go back and retake the photos.';

  @override
  String get rivoxShareModuleButton => 'Share module';

  @override
  String get rivoxSharePinTitle => 'Your share PIN';

  @override
  String rivoxSharePinBody(String pin) {
    return 'Give this PIN to whoever you\'re sending the file to, separately from the file itself: $pin. They\'ll need it to open the pack in Rivox.';
  }

  @override
  String get rivoxShareFileButton => 'Share file';

  @override
  String get rivoxImportButton => 'Import shared module';

  @override
  String get rivoxImportPinPrompt => 'Enter the PIN whoever shared this pack gave you.';

  @override
  String get rivoxImportPinLabel => '6-digit PIN';

  @override
  String get rivoxImportConfirmButton => 'Import';

  @override
  String rivoxImportTitleFor(String title) {
    return '\"$title\" was shared with you';
  }

  @override
  String get rivoxImportReplaceWarning => 'You already have an active learning path. Importing this pack will replace it.';

  @override
  String get rivoxImportReplaceConfirmButton => 'Replace and import';

  @override
  String rivoxImportSuccess(String title) {
    return 'Imported \"$title\".';
  }

  @override
  String get rivoxImportInvalidFile => 'This doesn\'t look like a valid Rivox pack file.';

  @override
  String get rivoxImportWrongPin => 'Incorrect PIN, or the file is corrupted.';

  @override
  String get quizBreakNudge => 'Halfway there. Feel free to take a short break before continuing.';

  @override
  String get settingsPacingTitle => 'Prefer shorter sessions';

  @override
  String get settingsPacingSubtitle => 'Get a gentle halfway nudge to take a break during longer quizzes.';

  @override
  String get shareCardQuizEyebrow => 'QUIZ RESULT';

  @override
  String get shareCardPathEyebrow => 'LEARNING PATH';

  @override
  String get shareCardCorrectLabel => 'correct';

  @override
  String get shareCardCompleteLabel => 'complete';

  @override
  String get shareAsImageButton => 'Share as image';

  @override
  String get authOnboardTitle => 'Sign in to Rivox';

  @override
  String get authOnboardSubtitle => 'உங்கள் சுயவிவரம் மற்றும் கற்றல் இலக்குகளை காப்புப்பிரதி எடுத்து சாதனங்களில் ஒத்திசைக்கவும். இதைத் தவிர்த்து எப்போது வேண்டுமானாலும் அமைப்புகளில் உள்நுழையலாம்.';

  @override
  String get authContinueWithGoogle => 'Continue with Google';

  @override
  String get authOrDivider => 'or';

  @override
  String get authEmailLabel => 'Email';

  @override
  String get authPasswordLabel => 'Password';

  @override
  String get authShowPassword => 'Show password';

  @override
  String get authHidePassword => 'Hide password';

  @override
  String get authSignInButton => 'Sign in';

  @override
  String get authCreateAccountButton => 'Create account';

  @override
  String get authNewHerePrompt => 'New here? Create an account';

  @override
  String get authHaveAccountPrompt => 'Already have an account? Sign in';

  @override
  String get authSkipButton => 'Skip for now';

  @override
  String get authSignOutButton => 'Sign out';

  @override
  String get authForgotPasswordLink => 'Forgot password?';

  @override
  String get authResetEmailSent => 'Password reset email sent. Check your inbox.';

  @override
  String get authInvalidEmailError => 'Enter a valid email address.';

  @override
  String get authWeakPasswordError => 'Password should be at least 6 characters.';

  @override
  String get authSignInError => 'Couldn\'t sign in. Check your email and password and try again.';

  @override
  String get authEmailInUseError => 'An account already exists with this email. Try signing in instead.';

  @override
  String get welcomeTitle => 'Rivox-க்கு வரவேற்கிறோம்';

  @override
  String get welcomeSubtitle => 'உங்கள் பயணத்தை தனிப்பயனாக்க உங்களைப் பற்றி சிறிது சொல்லுங்கள்.';

  @override
  String get welcomeNameLabel => 'உங்கள் பெயர்';

  @override
  String get welcomeNameValidation => 'உங்கள் பெயரை உள்ளிடவும்';

  @override
  String get welcomeGoalsLabel => 'இலக்குகள் (கமாவால் பிரிக்கப்பட்ட)';

  @override
  String get welcomeGoalsHint => 'Flutter, Biology, AWS';

  @override
  String welcomeDailyMinutes(int minutes) {
    return 'தினசரி நிமிடங்கள்: $minutes';
  }

  @override
  String welcomeMinutesShort(int minutes) {
    return '$minutes நிமி';
  }

  @override
  String get welcomePreferredLanguage => 'விருப்பமான மொழி';

  @override
  String get welcomeStartButton => 'கற்றலைத் தொடங்கு';

  @override
  String get greetingMorning => 'காலை வணக்கம்';

  @override
  String get greetingAfternoon => 'மதிய வணக்கம்';

  @override
  String get greetingEvening => 'மாலை வணக்கம்';

  @override
  String dashboardGreeting(String greeting, String name) {
    return '$greeting, $name';
  }

  @override
  String get dashboardLearnerFallback => 'கற்றலாளர்';

  @override
  String get dashboardAddProviderPrompt => 'உருவாக்கத்தை திற AI வழங்குநரைச் சேர்க்கவும்';

  @override
  String get dashboardChatIntroTitle => 'Meet your AI study chat';

  @override
  String get dashboardChatIntroBody => 'Ask questions about your library, quizzes, or progress. Find it on Home, Learn, and History.';

  @override
  String get dashboardChatIntroAction => 'Try it';

  @override
  String dashboardApiLimitBanner(int minutes, int seconds) {
    return 'API வரம்பு செயலில் · $minutesநி $secondsவி-க்குள் மீண்டும் முயற்சி';
  }

  @override
  String get dashboardLearningPulse => 'கற்றல் துடிப்பு';

  @override
  String dashboardSuggestedTopic(String topic) {
    return 'பரிந்துரை: $topic';
  }

  @override
  String get dashboardContinueLearn => 'கற்றலில் தொடரவும்';

  @override
  String get dashboardFocusAreaReason => 'உங்கள் சமீபத்திய வினாடித்தொடர் தேர்வுகளிலிருந்து கவனம் தேவைப்படும் பகுதி';

  @override
  String get dashboardAiUsageToday => 'இன்றைய AI பயன்பாடு';

  @override
  String get dashboardUsageEmpty => 'உங்கள் முதல் AI உருவாக்கத்துக்குப் பிறகு பயன்பாடு தோன்றும்.';

  @override
  String dashboardProviderUsage(int count, int latency) {
    return '$count அழைப்புகள் · கடைசி ${latency}ms';
  }

  @override
  String dashboardSystemHealth(String errorRate, String latency) {
    return 'அமைப்பு நிலை · பிழைகள் $errorRate% · தாமதம் ${latency}ms';
  }

  @override
  String get dashboardRecentQuizActivity => 'சமீபத்திய வினாடித்தொடர் செயல்பாடு';

  @override
  String get dashboardNoQuizzesYet => 'இன்னும் வினாடித்தொடர்கள் இல்லை';

  @override
  String dashboardRecentQuizRow(String difficulty, String score, String date) {
    return '$difficulty | $score | $date';
  }

  @override
  String get dashboardSeeAllHistory => 'See all history';

  @override
  String get dashboardWeeklyActivity => 'வாராந்திர செயல்பாடு';

  @override
  String get dashboardActivityTrend => 'Activity trend';

  @override
  String get dashboardRefreshInsights => 'Refresh insights';

  @override
  String get dashboardNewQuiz => 'புதிய வினாடித்தொடர்';

  @override
  String get dashboardAchievementsTitle => 'Achievements';

  @override
  String get dashboardProgressHubTitle => 'Progress & achievements';

  @override
  String get dashboardProgressHubNoStreak => 'Start a streak today';

  @override
  String dashboardProgressHubSubtitle(int streak, int xp) {
    return '$streak-day streak · $xp XP';
  }

  @override
  String get dashboardAskShortcutsTitle => 'Or ask Rivox';

  @override
  String get dashboardAskShortcutsSubtitle => 'Quizzes, paths, and what to do next — in chat';

  @override
  String get dashboardAskShortcutToday => 'Plan my day';

  @override
  String get dashboardAskShortcutQuiz => 'Quick quiz';

  @override
  String get dashboardAskShortcutPath => 'Next on my path';

  @override
  String get settingsHubStudyTitle => 'Study settings';

  @override
  String get settingsHubStudySubtitle => 'Goals, daily minutes, reminders, support';

  @override
  String get settingsHubAccountTitle => 'Account & app';

  @override
  String get settingsHubAccountSubtitle => 'Profile, theme, language, privacy';

  @override
  String get settingsHubAiTitle => 'AI & library';

  @override
  String get settingsHubAiSubtitle => 'Providers, pacing, library sources';

  @override
  String get settingsHubAllSettings => 'All settings';

  @override
  String get nextSessionAskInstead => 'Ask Rivox instead';

  @override
  String get statQuizzes => 'வினாடித்தொடர்கள்';

  @override
  String get statAccuracy => 'துல்லியம்';

  @override
  String get statStreak => 'தொடர்';

  @override
  String statStreakDays(int days) {
    return '$days நா';
  }

  @override
  String get statTopics => 'தலைப்புகள்';

  @override
  String get learnFinishCurrentPathFirst => 'புதிய பாதையைத் தொடங்குவதற்கு முன் உங்கள் தற்போதைய பாதையை முடிக்கவும்';

  @override
  String get learnYourLearningPath => 'உங்கள் கற்றல் பாதை';

  @override
  String get learnJourneyTitle => 'உங்கள் கற்றல் பயணம்';

  @override
  String get learnContinuePath => 'உங்கள் பாதையில் தொடரவும்';

  @override
  String learnPathProgress(String title, int current, int total) {
    return '$title · $current/$total தொகுதிகள்';
  }

  @override
  String get learnGeneratePath => 'எனது கற்றல் பாதையை உருவாக்கு';

  @override
  String learnTopicLabel(String topic) {
    return 'தலைப்பு: $topic';
  }

  @override
  String get learnContinueLearning => 'கற்றலைத் தொடரவும்';

  @override
  String get learnPriorityTopics => 'முன்னுரிமை தலைப்புகள்';

  @override
  String get learnNoPriorityTopics => 'இன்னும் முன்னுரிமை தலைப்புகள் இல்லை';

  @override
  String get learnGenerateFirstPath => 'உங்கள் முதல் பாதையை உருவாக்கவும்';

  @override
  String get learnNeedsAttentionReason => 'திறமையின் அடிப்படையில் கவனம் தேவை';

  @override
  String get learnLearningPaths => 'கற்றல் பாதைகள்';

  @override
  String get learnPathsEmpty => 'வீடியோக்கள் மற்றும் ஆவணங்களுடன் தொகுதிகளைப் பார்க்க பாதையை உருவாக்கவும்.';

  @override
  String learnModulesProgress(int current, int total) {
    return '$current/$total தொகுதிகள்';
  }

  @override
  String get learnPracticeFallback => 'பயிற்சி';

  @override
  String get studyPathGenerateFirst => 'முதலில் கற்றல் பாதையை உருவாக்கவும்';

  @override
  String get pathNotFound => 'பாதை கிடைக்கவில்லை';

  @override
  String pathProgressHeader(int current, int total, String source) {
    return 'முன்னேற்றம் $current/$total';
  }

  @override
  String pathModuleSubtitle(String difficulty, int minutes, String status) {
    return '$difficulty · $minutes நிமி · $status';
  }

  @override
  String get pathStatusCompleted => 'முடிந்தது';

  @override
  String get pathStatusUpNext => 'அடுத்து';

  @override
  String get pathStatusUpcoming => 'வரவிருக்கும்';

  @override
  String get pathPracticeModuleQuiz => 'தொகுதி வினாடித்தொடரை பயிற்சி செய்';

  @override
  String get pathVideoUnavailable => 'பயன்பாட்டில் வீடியோ கிடைக்கவில்லை';

  @override
  String get pathVideoSearchSubtitle => 'Watch a tutorial video for this module';

  @override
  String get pathVideoSearchButton => 'Search on YouTube';

  @override
  String get pathWatchOnYouTube => 'YouTube-இல் பார்க்கவும்';

  @override
  String get multiplayerTitle => 'பல பயனர்';

  @override
  String get multiplayerHostTitle => 'வினாடித்தொடரை நடத்து';

  @override
  String get multiplayerHostSubtitle => 'உங்கள் API விசையுடன் உருவாக்கி நண்பர்களை அழைக்கவும்';

  @override
  String get multiplayerJoinTitle => 'அறையில் சேரவும்';

  @override
  String get multiplayerJoinSubtitle => 'அறை ID-ஐ உள்ளிடவும் அல்லது QR குறியீட்டை ஸ்கேன் செய்யவும்';

  @override
  String get multiplayerHostDefaultName => 'நடத்துநர்';

  @override
  String get multiplayerCreateRoomFailed => 'அறையை உருவாக்க முடியவில்லை. Firebase அமைப்பைச் சரிபார்க்கவும்.';

  @override
  String get multiplayerStartQuizFailed => 'வினாடித்தொடரைத் தொடங்க முடியவில்லை.';

  @override
  String get multiplayerHostRoomTitle => 'நடத்துநர் அறை';

  @override
  String get multiplayerUnableToCreateRoom => 'அறையை உருவாக்க முடியவில்லை';

  @override
  String multiplayerShareRoomText(String roomId) {
    return 'எனது AI Quiz அறையில் சேருங்கள்!\nஅறை ID: $roomId\nபயன்பாட்டைத் திறந்து இந்த குறியீட்டுடன் சேருங்கள்.\nஆழ இணைப்பு: aiquiz://join/$roomId';
  }

  @override
  String get multiplayerRoomReadyTitle => 'அறை தயார்';

  @override
  String get multiplayerRoomIdCopied => 'அறை ID நகலெடுக்கப்பட்டது';

  @override
  String get multiplayerCopyRoomId => 'அறை ID நகலெடு';

  @override
  String multiplayerPlayersCount(int count) {
    return 'வீரர்கள் ($count)';
  }

  @override
  String get multiplayerHostBadge => 'நடத்துநர்';

  @override
  String get multiplayerStartQuiz => 'வினாடித்தொடரைத் தொடங்கு';

  @override
  String get multiplayerShareRoom => 'அறையைப் பகிர்';

  @override
  String get multiplayerEnterRoomId => 'அறை ID-ஐ உள்ளிடவும்';

  @override
  String get multiplayerPlayerDefaultName => 'வீரர்';

  @override
  String get multiplayerJoinFailed => 'அறையில் சேர முடியவில்லை. ID மற்றும் Firebase அமைப்பைச் சரிபார்க்கவும்.';

  @override
  String get multiplayerJoinRoomTitle => 'அறையில் சேர்';

  @override
  String get multiplayerRoomIdLabel => 'அறை ID';

  @override
  String get multiplayerRoomIdHint => 'ABC123';

  @override
  String get multiplayerJoinButton => 'சேர்';

  @override
  String get multiplayerHideScanner => 'ஸ்கேனரை மறை';

  @override
  String get multiplayerScanQrCode => 'QR குறியீட்டை ஸ்கேன் செய்';

  @override
  String multiplayerQuestionProgress(String topic, int current, int total) {
    return '$topic · $current/$total';
  }

  @override
  String multiplayerTimerSeconds(int seconds) {
    return '$seconds வி';
  }

  @override
  String get multiplayerSubmitAnswer => 'பதிலை சமர்ப்பி';

  @override
  String multiplayerPlayerScore(String name, int score) {
    return '$name: $score';
  }

  @override
  String multiplayerRoomTitle(String roomId) {
    return 'அறை $roomId';
  }

  @override
  String get multiplayerWaitingForHost => 'நடத்துநர் தொடங்குவதற்காக காத்திருக்கிறது...';

  @override
  String get multiplayerLeaderboardTitle => 'தலைசிறந்தோர் பட்டியல்';

  @override
  String get multiplayerFinalScores => 'இறுதி மதிப்பெண்கள்';

  @override
  String get multiplayerRankPrefix => '#';

  @override
  String multiplayerShareResultsText(String topic, String results) {
    return '$topic க்கான AI Quiz முடிவுகள்\n$results';
  }

  @override
  String get multiplayerShareResults => 'முடிவுகளைப் பகிர்';

  @override
  String get historyClearTitle => 'வரலாற்றை அழிக்கவா?';

  @override
  String get historyClearMessage => 'இது அனைத்து வினாடித்தொடர் வரலாற்றையும் நிரந்தரமாக நீக்கும்.';

  @override
  String get historyClearAllTooltip => 'அனைத்தையும் அழி';

  @override
  String get historySearchHint => 'தலைப்புகளைத் தேடு';

  @override
  String get historyEmpty => 'வினாடித்தொடர்கள் எதுவும் கிடைக்கவில்லை';

  @override
  String historyShowingCount(int loaded, int total) {
    return 'Showing $loaded of $total';
  }

  @override
  String historySessionCount(int count) {
    return '$count sessions';
  }

  @override
  String historyAccuracyBadge(String accuracy) {
    return '$accuracy%';
  }

  @override
  String historyItemSubtitle(String difficulty, int correct, int total, String date) {
    return '$difficulty · $correct/$total · $date';
  }

  @override
  String get difficultyAll => 'அனைத்தும்';

  @override
  String get difficultyEasy => 'எளிது';

  @override
  String get difficultyMedium => 'நடுத்தரம்';

  @override
  String get difficultyHard => 'கடினம்';

  @override
  String get difficultyExpert => 'நிபுணர்';

  @override
  String get quizNotFound => 'வினாடித்தொடர் கிடைக்கவில்லை';

  @override
  String quizQuestionProgress(int current, int total) {
    return 'கேள்வி $current/$total';
  }

  @override
  String quizOptionSemanticLabel(int index, String text) {
    return 'Option $index: $text';
  }

  @override
  String get quizOpenAnswerLabel => 'Your written answer';

  @override
  String get quizSubmit => 'சமர்ப்பி';

  @override
  String get quizPrevious => 'முந்தைய';

  @override
  String get quizFinish => 'முடி';

  @override
  String get quizSubmitFailed => 'Could not submit quiz. Please try again.';

  @override
  String get quizModuleNotAdvanced => 'Score at least 60% to unlock the next module.';

  @override
  String get quizNext => 'அடுத்து';

  @override
  String get createQuizTopicRequired => 'வினாடித்தொடரை உருவாக்க ஒரு தலைப்பை உள்ளிடவும்.';

  @override
  String get createQuizNoProvider => 'முதலில் அமைப்புகளில் AI வழங்குநரைச் சேர்க்கவும்.';

  @override
  String get createQuizMissingApiKey => 'இயல்புநிலை வழங்குநருக்கு API விசை இல்லை.';

  @override
  String get createQuizGenerateFailed => 'வினாடித்தொடரை உருவாக்க முடியவில்லை. மீண்டும் முயற்சிக்கவும்.';

  @override
  String get createQuizTimeout => 'Quiz generation timed out. Check your connection and try again.';

  @override
  String get generationCancel => 'Cancel';

  @override
  String get generationCancelled => 'Generation cancelled.';

  @override
  String get generationContinueBackground => 'Continue in background';

  @override
  String get generationBuiltinQuizClamped => 'Using Built-in AI without explanations for faster generation.';

  @override
  String get shellTapAgainToExit => 'Tap again to exit';

  @override
  String get topicOffGoalTitle => 'Topic doesn\'t match your goal';

  @override
  String topicOffGoalBody(String goal, String topic) {
    return 'Your current goal is $goal. \"$topic\" looks unrelated, so generation was blocked.';
  }

  @override
  String get topicBorderlineTitle => 'Is this on-goal?';

  @override
  String topicBorderlineBody(String goal, String topic) {
    return 'Your goal is $goal. \"$topic\" may be only loosely related. Generate anyway?';
  }

  @override
  String get topicBorderlineConfirm => 'Generate anyway';

  @override
  String get moduleSummarize => 'Summarize module';

  @override
  String get moduleSummaryTitle => 'Module notes';

  @override
  String get moduleSummaryLoading => 'Writing structured notes...';

  @override
  String get moduleSummaryFailed => 'Could not summarize this module. Try again.';

  @override
  String get moduleNotesNoTranscriptFooter => 'Notes are based on the module summary and resources; video captions were unavailable.';

  @override
  String get moduleNotesFromTranscriptFooter => 'Notes are based on the video captions (transcript).';

  @override
  String get moduleNotesRegenerate => 'Regenerate';

  @override
  String get generationBuiltinPathClamped => 'Using 4 modules for faster Built-in AI.';

  @override
  String get generationInProgressStrip => 'Generating in the background...';

  @override
  String get generationOpenWhenReady => 'Open';

  @override
  String get createQuizHostTitle => 'பல பயனர் வினாடித்தொடரை நடத்து';

  @override
  String get createQuizTitle => 'வினாடித்தொடரை உருவாக்கு';

  @override
  String get createQuizTopicLabel => 'தலைப்பு';

  @override
  String get createQuizTopicHint => 'Flutter, AWS Bedrock, Cricket, Biology...';

  @override
  String createQuizTopicHintFromGoals(String examples) {
    return 'e.g. $examples';
  }

  @override
  String get goalTopicsRequired => 'Add at least one topic (comma-separated).';

  @override
  String get goalTooVague => 'Tell us a specific subject (for example Python, UPSC History, or product design) — not just “learning”.';

  @override
  String get learnPastPathsTitle => 'Completed paths';

  @override
  String get settingsDailyQuizFrequency => 'Daily quizzes per day (max 3)';

  @override
  String get settingsAlarmSound => 'Alarm sound';

  @override
  String get settingsAlarmSoundPreviewHint => 'Tap play to preview a sound, then set it below.';

  @override
  String get settingsAlarmSoundPreviewPlay => 'Preview sound';

  @override
  String get settingsAlarmSoundSet => 'Set sound';

  @override
  String get interviewVoiceComingSoon => 'Voice interview (Coming soon)';

  @override
  String get interviewVoiceStart => 'Voice interview';

  @override
  String get interviewVoiceMicHint => 'Tap the mic and speak your answer';

  @override
  String get interviewVoiceTapMic => 'Record answer';

  @override
  String get interviewVoiceStop => 'Stop';

  @override
  String get interviewVoiceRecording => 'Recording… tap Stop when finished';

  @override
  String get interviewVoiceTranscribing => 'Transcribing your answer…';

  @override
  String get interviewVoiceNoKey => 'Voice interview is not available on this build.';

  @override
  String get interviewVoiceMicDenied => 'Microphone permission is required for voice answers.';

  @override
  String get voiceInterviewApiKeyMenuTooltip => 'Speech-to-text API key';

  @override
  String get voiceInterviewApiKeyTitle => 'Your speech-to-text API key';

  @override
  String get voiceInterviewApiKeyDescription => 'Uses the same Whisper Large v3 model and endpoint as Built-in — only the key changes. Leave blank to use the built-in key when available.';

  @override
  String get voiceInterviewApiKeyHint => 'Paste your NVIDIA API key (nvapi-…)';

  @override
  String get voiceInterviewApiKeySave => 'Save';

  @override
  String get voiceInterviewApiKeyClear => 'Clear';

  @override
  String get voiceInterviewApiKeySaved => 'API key saved.';

  @override
  String get voiceInterviewApiKeyCleared => 'API key cleared — using built-in key.';

  @override
  String get interviewVoiceTranscribeFailed => 'Could not transcribe your answer. Tap Record to try again.';

  @override
  String get interviewVoiceAnswerRequired => 'Record your spoken answer before continuing.';

  @override
  String get voiceInterviewHubTitle => 'Voice interview';

  @override
  String get voiceInterviewHubSubtitle => 'Practice with a live mic, live captions, and AI rubric scoring. Pick your interviewer and speak your answers.';

  @override
  String get voiceInterviewFreeOnce => 'Includes 1 free voice session per install';

  @override
  String get voiceInterviewUsedTitle => 'Free voice session used';

  @override
  String get voiceInterviewUsedBody => 'You have already used your complimentary voice interview on this device. Share feedback below or continue with text-based interview drills.';

  @override
  String get voiceInterviewPickInterviewer => 'Choose your interviewer';

  @override
  String get voiceInterviewPersonaHr => 'HR interviewer';

  @override
  String get voiceInterviewPersonaHrDesc => 'Behavioral STAR questions, culture fit, and leadership scenarios.';

  @override
  String get voiceInterviewPersonaTech => 'Technical interviewer';

  @override
  String get voiceInterviewPersonaTechDesc => 'Open technical questions on systems, architecture, and problem-solving.';

  @override
  String get voiceInterviewBegin => 'Begin voice interview';

  @override
  String get voiceInterviewLiveCaptions => 'Live captions';

  @override
  String get voiceInterviewListening => 'Listening… speak clearly, then tap Stop';

  @override
  String get voiceInterviewLiveCaptionsHint => 'Your speech will appear here as captions after you stop recording.';

  @override
  String get voiceInterviewCaptionReady => 'Caption ready — tap Next when you are finished.';

  @override
  String get voiceInterviewResultsHrTitle => 'HR interview results';

  @override
  String get voiceInterviewResultsTechTitle => 'Technical interview results';

  @override
  String voiceInterviewResultsSubtitle(int accuracy) {
    return 'Overall rubric score $accuracy%. Review feedback per question below.';
  }

  @override
  String get voiceInterviewFeedbackTitle => 'Help us improve voice interview';

  @override
  String get voiceInterviewWriteFeedback => 'Write feedback';

  @override
  String get voiceInterviewReportIssue => 'Report an issue';

  @override
  String get voiceInterviewFeedbackSubject => 'Rivox — Voice interview feedback';

  @override
  String get voiceInterviewFeedbackBodyPrompt => 'Tell us what worked or what we should improve in voice interview:';

  @override
  String get voiceInterviewReportSubject => 'Rivox — Voice interview issue';

  @override
  String get voiceInterviewReportBodyPrompt => 'Describe the issue you hit during voice interview:';

  @override
  String get goalSyllabusRequired => 'Add at least one syllabus topic (comma-separated).';

  @override
  String get goalSkillsRequired => 'Add at least one skill to build (comma-separated).';

  @override
  String get topicLanguageNotAllowed => 'Please remove inappropriate language and try again.';

  @override
  String get goalRequiredTitle => 'Set your learning goal';

  @override
  String get goalRequiredBody => 'Add your topics, syllabus, or skills in Settings so quizzes stay on-goal.';

  @override
  String get goalRequiredOpenSettings => 'Open goal settings';

  @override
  String createQuizQuestionsCount(int count) {
    return 'கேள்விகள்: $count';
  }

  @override
  String get createQuizDifficulty => 'சிரமம்';

  @override
  String get createQuizQuestionType => 'கேள்வி வகை';

  @override
  String get questionTypeMcq => 'MCQ';

  @override
  String get questionTypeTrueFalse => 'உண்மை / பொய்';

  @override
  String get questionTypeFillBlank => 'வெற்றிடம் நிரப்பு';

  @override
  String get questionTypeMixed => 'கலப்பு';

  @override
  String get createQuizTimer => 'டைமர்';

  @override
  String createQuizTimerOn(int seconds, int count, int total) {
    return '${total}s for the whole quiz (${seconds}s × $count questions)';
  }

  @override
  String createQuizTimerOption(int value) {
    return '$value வி';
  }

  @override
  String get createQuizRandomizeQuestions => 'கேள்விகளை குழப்பு';

  @override
  String get createQuizRandomizeOptions => 'விருப்பங்களை குழப்பு';

  @override
  String get createQuizGenerateExplanations => 'விளக்கங்களை உருவாக்கு';

  @override
  String get createQuizLanguage => 'மொழி';

  @override
  String get createQuizLivePreview => 'நேரடி முன்னோட்டம்';

  @override
  String createQuizPreviewEmpty(int count, String difficulty) {
    return 'தலைப்பு · $count கேள்விகள் · $difficulty';
  }

  @override
  String createQuizPreviewFilled(String topic, int count, String difficulty) {
    return '$topic · $count கேள்விகள் · $difficulty';
  }

  @override
  String createQuizPreviewDetails(String type, String timer, String language) {
    return '$type · $timer · $language';
  }

  @override
  String get createQuizNoTimer => 'டைமர் இல்லை';

  @override
  String createQuizTimerPreview(int seconds) {
    return '${seconds}s total quiz timer';
  }

  @override
  String get pathGenerationTimeout => 'Learning path generation timed out. Check your connection and try again.';

  @override
  String get generationJobInProgress => 'Another generation is already in progress.';

  @override
  String get generationRunningInBackground => 'Generation continues in the background. We\'ll notify you when it\'s ready.';

  @override
  String get createQuizGenerateButton => 'வினாடித்தொடரை உருவாக்கு';

  @override
  String resultsShareText(int correct, int total, String accuracy, String topic) {
    return '\"$topic\"-இல் Rivox-இல் $correct/$total ($accuracy%) பெற்றேன்!';
  }

  @override
  String get resultsShareChallengeCta => 'Try this quiz and beat me! Open the link below to start a Quick Quiz with the same topic.';

  @override
  String get resultsShareGetApp => 'Get Rivox:';

  @override
  String get resultsNotFound => 'முடிவுகள் கிடைக்கவில்லை';

  @override
  String get resultsTitle => 'முடிவுகள்';

  @override
  String resultsAccuracyDisplay(String accuracy) {
    return '$accuracy%';
  }

  @override
  String resultsMeta(String difficulty, int count) {
    return '$difficulty · $count கேள்விகள்';
  }

  @override
  String get resultsCorrect => 'சரி';

  @override
  String get resultsWrong => 'தவறு';

  @override
  String get resultsTime => 'நேரம்';

  @override
  String resultsTimeFormat(int minutes, int seconds) {
    return '$minutesநி $secondsவி';
  }

  @override
  String get resultsExplanations => 'விளக்கங்கள்';

  @override
  String resultsQuestionTitle(int number, String question) {
    return 'கே$number. $question';
  }

  @override
  String resultsYourAnswer(String answer) {
    return 'உங்கள் பதில்: $answer';
  }

  @override
  String get resultsNoAnswer => 'Not answered';

  @override
  String resultsCorrectAnswer(String answer) {
    return 'சரியான பதில்: $answer';
  }

  @override
  String get resultsGenerateNewQuiz => 'புதிய வினாடித்தொடரை உருவாக்கு';

  @override
  String get resultsShareScore => 'மதிப்பெண்ணைப் பகிர்';

  @override
  String get settingsLearnerFallback => 'கற்றலாளர்';

  @override
  String get settingsTapToRename => 'மறுபெயரிட தட்டவும்';

  @override
  String get settingsAiProviders => 'AI வழங்குநர்கள்';

  @override
  String get settingsNoProviders => 'வழங்குநர்கள் அமைக்கப்படவில்லை';

  @override
  String settingsProvidersSummary(int count, String name) {
    return '$count சேமிக்கப்பட்டது · இயல்புநிலை: $name';
  }

  @override
  String get settingsSupportTitle => 'Rivox-ஐ ஆதரிக்கவும்';

  @override
  String get settingsSupportSubtitle => 'விளம்பரம் பாருங்கள், நன்கொடை அளியுங்கள் அல்லது கருத்து அனுப்புங்கள்';

  @override
  String get settingsThanksForSupport => 'Rivox-ஐ ஆதரித்ததற்கு நன்றி!';

  @override
  String get settingsLoadingAd => 'விளம்பரம் ஏற்றுகிறது...';

  @override
  String get settingsWatchAdToSupport => 'ஆதரிக்க விளம்பரம் பார்';

  @override
  String get settingsHelpImproveTitle => 'Rivox-ஐ மேம்படுத்த உதவுங்கள்';

  @override
  String get settingsHelpImproveSubtitle => 'அடையாளமற்ற கற்றல் சமிக்கண்களை மட்டும் பகிரவும்';

  @override
  String get settingsAppearance => 'தோற்றம்';

  @override
  String get settingsLanguage => 'மொழி';

  @override
  String get settingsLanguageSubtitle => 'பயன்பாட்டு இடைமுகம் மற்றும் AI உள்ளடக்க மொழி';

  @override
  String get languageChangeConfirmTitle => 'Change language?';

  @override
  String languageChangeConfirmBody(String language) {
    return 'Switch the app interface to $language?';
  }

  @override
  String get languageChangeConfirmAction => 'Change';

  @override
  String get languageFontDownloadTitle => 'எழுத்துருக்களைப் பதிவிறக்கவா?';

  @override
  String get languageFontDownloadBody => 'உரை தெளிவாகத் தோன்ற இந்த மொழிக்கு கூடுதல் எழுத்துருக்கள் தேவை (சில MB). இப்போது பதிவிறக்கவா?';

  @override
  String get languageFontDownloadAction => 'பதிவிறக்கு';

  @override
  String get languageFontDownloadFailed => 'எழுத்துருக்களைப் பதிவிறக்க முடியவில்லை. இணைப்பைச் சரிபார்த்து மீண்டும் முயலவும்.';

  @override
  String get languageFontDownloadSuccess => 'இந்த மொழிக்கான எழுத்துருக்கள் தயார்.';

  @override
  String get languageFontDownloadProgress => 'எழுத்துருக்கள் பதிவிறங்குகின்றன...';

  @override
  String get settingsReminderPermissionTitle => 'Allow notifications';

  @override
  String get settingsReminderPermissionRationale => 'Reminders need notification permission so we can alert you at the times you choose.';

  @override
  String get settingsReminderPermissionContinue => 'Continue';

  @override
  String get settingsReminderPermissionOpenSettings => 'Open settings';

  @override
  String get settingsReminderPermissionPermanentlyDenied => 'Notifications are blocked. Enable them in system settings to use reminders.';

  @override
  String get settingsHelpImproveLearnMoreTitle => 'About anonymized signals';

  @override
  String get settingsHelpImproveLearnMoreBody => 'When enabled, Rivox may share anonymous usage signals (such as feature usage counts and crash-free metrics) to improve the app. This does not include your quizzes, API keys, personal library files, or identifiable account data.';

  @override
  String settingsAiTokensTodayLabel(int count) {
    return '$count tokens today';
  }

  @override
  String get themeSystem => 'அமைப்பு';

  @override
  String get themeLight => 'வெளிச்சம்';

  @override
  String get themeDark => 'இருள்';

  @override
  String get settingsExportData => 'தரவை ஏற்றுமதி செய்';

  @override
  String get settingsExportSubtitle => 'வினாடித்தொடர்கள் மற்றும் புள்ளிவிவரங்களை காப்புப்பிரதி (API விசைகள் இல்லை)';

  @override
  String get settingsImportData => 'தரவை இறக்குமதி செய்';

  @override
  String get settingsImportChallenge => 'Import challenge';

  @override
  String get settingsImportChallengeSubtitle => 'Play a friend\'s shared quiz questions';

  @override
  String get settingsImportChallengeReady => 'Challenge loaded - good luck!';

  @override
  String settingsImportChallengeFailed(String error) {
    return 'Could not import challenge: $error';
  }

  @override
  String get settingsResetApplication => 'பயன்பாட்டை மீட்டமை';

  @override
  String get settingsAbout => 'பற்றி';

  @override
  String settingsAboutVersion(String appName, String version) {
    return '$appName v$version';
  }

  @override
  String get settingsPrivacyPolicy => 'தனியுரிமைக் கொள்கை';

  @override
  String get settingsTerms => 'விதிமுறைகள்';

  @override
  String get settingsRenameTitle => 'மறுபெயரிடு';

  @override
  String get settingsNameLabel => 'பெயர்';

  @override
  String get settingsBackupShareText => 'AI Quiz காப்புப்பிரதி';

  @override
  String settingsExportFailed(String error) {
    return 'ஏற்றுமதி தோல்வி: $error';
  }

  @override
  String get settingsImportComplete => 'இறக்குமதி முடிந்தது. AI வழங்குநர்களில் API விசைகளை மீண்டும் சேர்க்கவும்.';

  @override
  String settingsImportFailed(String error) {
    return 'இறக்குமதி தோல்வி: $error';
  }

  @override
  String get settingsResetTitle => 'பயன்பாட்டை மீட்டமைக்கவா?';

  @override
  String get settingsResetMessage => 'இது அனைத்து உள்ளூர் தரவையும் API விசைகளையும் நீக்கும். இதை மீள முடியாது.';

  @override
  String get providersTitle => 'AI வழங்குநர்கள்';

  @override
  String get providersAddButton => 'வழங்குநரைச் சேர்';

  @override
  String get providersEmptyState => 'உங்கள் முதல் AI வழங்குநரைச் சேர்க்கவும்.\nஉங்கள் API விசை இந்த சாதனத்திலேயே இருக்கும்.';

  @override
  String get providersDefaultBadge => 'இயல்புநிலை';

  @override
  String get providersSetDefault => 'இயல்புநிலையாக அமை';

  @override
  String get providersAddTitle => 'வழங்குநரைச் சேர்';

  @override
  String get providersEditTitle => 'வழங்குநரைத் திருத்து';

  @override
  String get providersProviderLabel => 'வழங்குநர்';

  @override
  String get providersDisplayName => 'காட்சி பெயர்';

  @override
  String get providersApiKey => 'API விசை';

  @override
  String get providersApiKeyOptional => 'API விசை (வைத்திருக்க வெற்றாக விடவும்)';

  @override
  String get providersApiKeyRequired => 'API விசை தேவை';

  @override
  String get providersBaseUrl => 'அடிப்படை URL';

  @override
  String get providersBaseUrlHint => 'விருப்ப மேலெழுத்து';

  @override
  String get providersBaseUrlRequired => 'தனிப்பயன் வழங்குநர்களுக்கு அடிப்படை URL தேவை';

  @override
  String get providersDefaultModel => 'இயல்புநிலை மாதிரி';

  @override
  String get providersSaveButton => 'வழங்குநரைச் சேமி';

  @override
  String get providersSavedSnackbar => 'வழங்குநர் இந்த சாதனத்தில் சேமிக்கப்பட்டது';

  @override
  String providersSaveFailed(String error) {
    return 'வழங்குநரைச் சேமிக்க முடியவில்லை: $error';
  }

  @override
  String get providersTestConnection => 'Test connection';

  @override
  String get providersConnectionOk => 'Connection successful';

  @override
  String get providersTesting => 'Testing connection...';

  @override
  String get providersTestGreetingTitle => 'AI connection test';

  @override
  String get providersTestGreetingSent => 'You sent: Hi';

  @override
  String get providersTestGreetingReply => 'AI replied:';

  @override
  String get supportAdNotReady => 'விளம்பரம் இன்னும் தயாராகவில்லை. சிறிது நேரம் கழித்து முயற்சிக்கவும்.';

  @override
  String supportThanksReward(int amount, String type) {
    return 'உங்கள் ஆதரவுக்கு நன்றி! (+$amount $type)';
  }

  @override
  String get supportTitle => 'ஆதரவு';

  @override
  String get supportHeadline => 'Rivox இலவசமாக இருக்க உதவுங்கள்';

  @override
  String get supportSubheadline => 'கட்டாய விளம்பரங்கள் இல்லை. நீங்கள் விரும்பினால் மட்டும் ஆதரிக்கவும்.';

  @override
  String get supportWatchVideoTitle => 'ஸ்பான்சர் வீடியோவைப் பார்';

  @override
  String get supportLoadingAd => 'விளம்பரம் ஏற்றுகிறது...';

  @override
  String get supportAdReady => 'வீடியோ விளம்பரம் தயார் - பார்க்க தட்டவும்';

  @override
  String get supportAdUnavailable => 'விளம்பரம் ஏற்றுகிறது... சிறிது நேரம் கழித்து மீண்டும் முயலவும்';

  @override
  String get supportDonateTitle => 'நன்கொடை';

  @override
  String get supportDonateSubtitle => 'எனக்கு ஒரு காபி வாங்குங்கள்';

  @override
  String get supportRateTitle => 'பயன்பாட்டை மதிப்பிடு';

  @override
  String get supportRateSubtitle => 'Play Store-இல் உங்கள் கருத்தைப் பகிருங்கள்';

  @override
  String get supportPlayStoreUnavailable => 'வெளியீட்டுக்குப் பிறகு Play Store பட்டியல் கிடைக்கும்.';

  @override
  String get supportShareTitle => 'பயன்பாட்டைப் பகிர்';

  @override
  String get supportShareSubtitle => 'நண்பருக்குச் சொல்லுங்கள்';

  @override
  String get supportShareText => 'Rivox-ஐ பாருங்கள் - உங்கள் சொந்த AI விசைகளுடன் தகவமைக்கப்பட்ட கற்றல்!';

  @override
  String get supportReportBugTitle => 'பிழையை அறிவி';

  @override
  String get supportReportBugSubtitle => 'மேம்படுத்த உதவுங்கள்';

  @override
  String get supportBugEmailSubject => 'AI Quiz பிழை அறிக்கை';

  @override
  String get supportBugEmailBody => 'பிழையை விவரிக்கவும்:\n\n';

  @override
  String get supportFeatureRequestTitle => 'அம்சம் கோரிக்கை';

  @override
  String get supportFeatureRequestSubtitle => 'ஒவ்வொரு யோசனையையும் படிக்கிறோம்';

  @override
  String get supportFeatureEmailSubject => 'AI Quiz அம்சம் கோரிக்கை';

  @override
  String get supportFeatureEmailBody => 'அம்ச யோசனை:\n\n';

  @override
  String get supportFaqTitle => 'அடிக்கடி கேட்கப்படும் கேள்விகள்';

  @override
  String get supportFaqApiKeyQuestion => 'எனது API விசை எங்கே சேமிக்கப்படுகிறது?';

  @override
  String get supportFaqApiKeyAnswer => 'இந்த சாதனத்தில் மட்டும் குறியாக்கப்பட்ட பாதுகாப்பான சேமிப்பில். விசைகள் ஒருபோதும் பதிவேற்றப்படாது.';

  @override
  String get supportFaqAccountQuestion => 'எனக்கு கணக்கு தேவையா?';

  @override
  String get supportFaqAccountAnswer => 'இல்லை. தனி வினாடித்தொடர்கள் உருவாக்கத்துக்குப் பிறகு முழுமையாக ஆஃப்லைனில் வேலை செய்கின்றன. பல பயனர் முறைக்கு அறை ID மட்டும் தேவை.';

  @override
  String get supportFaqAdsQuestion => 'கட்டாய விளம்பரங்கள் உள்ளனவா?';

  @override
  String get supportFaqAdsAnswer => 'கட்டாய முழுத்திரை விளம்பரங்கள் இல்லை. வினாடி வினா முடிவுகளில் சிறிய பேனர் தோன்றலாம். அமைப்புகள் அல்லது ஆதரவிலிருந்து விருப்பமாக விளம்பரம் பார்க்கலாம்.';

  @override
  String get supportFaqProvidersQuestion => 'எந்த AI வழங்குநர்கள் வேலை செய்கின்றன?';

  @override
  String get supportFaqProvidersAnswer => 'OpenAI, Gemini, Claude, Grok, DeepSeek, OpenRouter மற்றும் எந்த OpenAI-இணக்க முனையமும்.';

  @override
  String get apiLimitBarrierLabel => 'API வரம்பு';

  @override
  String get apiLimitTitle => 'API வரம்பை அடைந்தது';

  @override
  String apiLimitTryAgainIn(String duration) {
    return '$duration-க்குள் மீண்டும் முயற்சிக்கவும்';
  }

  @override
  String get apiLimitTryAgainNow => 'இப்போது மீண்டும் முயற்சிக்கலாம்';

  @override
  String durationMinutesSeconds(int minutes, int seconds) {
    return '$minutesநி $secondsவி';
  }

  @override
  String durationSecondsOnly(int seconds) {
    return '$secondsவி';
  }

  @override
  String get apiLimitAddProvider => 'மற்றொரு வழங்குநரைச் சேர்';

  @override
  String get apiLimitUseFallback => 'மாற்று வழங்குநரைப் பயன்படுத்து';

  @override
  String get generationQuizConnecting => 'உங்கள் AI ஆசிரியருடன் இணைக்கிறது...';

  @override
  String get generationQuizReadingPattern => 'உங்கள் கற்றல் முறையைப் படிக்கிறது...';

  @override
  String get generationQuizCrafting => 'உங்களுக்காக கேள்விகளை உருவாக்குகிறது...';

  @override
  String get generationQuizPolishing => 'விளக்கங்களை மெருகேற்றுகிறது...';

  @override
  String get generationQuizChecking => 'உண்மைகளை இருமுறை சரிபார்க்கிறது...';

  @override
  String get generationQuizAlmostReady => 'ஏறக்குறைய தயார் - காத்திருங்கள்!';

  @override
  String get generationPathMapping => 'உங்கள் கற்றல் பயணத்தை வரைபடமாக்குகிறது...';

  @override
  String get generationPathScanningDocs => 'அதிகாரப்பூர்வ ஆவணங்களை ஸ்கேன் செய்கிறது...';

  @override
  String get generationPathCurating => 'நம்பகமான ஆதாரங்களைத் தேர்ந்தெடுக்கிறது...';

  @override
  String get generationPathFindingVideos => 'சிறந்த வீடியோ பாடங்களைத் தேடுகிறது...';

  @override
  String get generationPathSequencing => 'உங்களுக்காக தொகுதிகளை வரிசைப்படுத்துகிறது...';

  @override
  String get generationPathBuilding => 'உங்கள் தனிப்பயன் பாதையை உருவாக்குகிறது...';

  @override
  String routerPageNotFound(String uri) {
    return 'பக்கம் கிடைக்கவில்லை: $uri';
  }

  @override
  String get quizKindQuick => 'விரைவு வினாடித்தொடர்';

  @override
  String get quizKindModule => 'தொகுதி வினாடித்தொடர்';

  @override
  String get quizKindMultiplayer => 'பல-player';

  @override
  String get quizKindMock => 'Mock exam';

  @override
  String get quizKindInterview => 'Interview drill';

  @override
  String get quizKindDaily => 'Quiz of the day';

  @override
  String get historyFilterAll => 'அனைத்தும்';

  @override
  String historyEmptyFiltered(String kind) {
    return 'No $kind quizzes yet';
  }

  @override
  String get historyEmptyCta => 'Start a quiz';

  @override
  String get createQuizQuickSubtitle => 'எந்த தலைப்பிலும் தனி பயிற்சி - கற்றல் பாதையுடன் தொடர்பில்லை.';

  @override
  String get pathModuleQuiz => 'தொகுதி வினாடித்தொடர்';

  @override
  String get pathModuleLocked => 'முதலில் முந்தைய தொகுதியை முடிக்கவும்';

  @override
  String get resultsNewQuickQuiz => 'புதிய விரைவு வினாடித்தொடர்';

  @override
  String get resultsNextModule => 'அடுத்த தொகுதி';

  @override
  String get resultsRetryModuleQuiz => 'தொகுதி வினாடித்தொடரை மீண்டும் முயற்சி';

  @override
  String get resultsReviewPath => 'பாதையை மதிப்பாய்வு';

  @override
  String get resultsBackToModuleStudy => 'தொகுதி படிப்புக்குத் திரும்பு';

  @override
  String get learnYourPathSection => 'உங்கள் பாதை';

  @override
  String get learnQuickPracticeSection => 'விரைவு பயிற்சி';

  @override
  String get resourceOpenInBrowser => 'உலாவியில் திற';

  @override
  String get resourceBlocked => 'இந்த ஆதாரத்தை பயன்பாட்டில் திறக்க முடியாது.';

  @override
  String dashboardProviderUsageDetailed(int count, int tokens, int latency) {
    return '$count அழைப்புகள் · $tokens டோக்கன்கள் · கடைசி ${latency}ms';
  }

  @override
  String get dashboardChartsTitle => 'கற்றல் நுண்ணறிவு';

  @override
  String get dashboardTopicBreakdown => 'தலைப்புகள்';

  @override
  String get dashboardDifficultyMix => 'சிரமை கலவை';

  @override
  String get dashboardDailyStudyGoal => 'இன்றைய படிப்பு இலக்கு';

  @override
  String dashboardDailyStudyProgress(int today, int goal) {
    return 'இன்று: $today / $goal நிமி';
  }

  @override
  String get dashboardNoChartData => 'வரைபடங்களைக் காண வினாடித்தொடர் முடிக்கவும்';

  @override
  String get settingsResetChoose => 'எதை மீட்டமைப்பது என்பதைத் தேர்ந்தெடுக்கவும். இரண்டும் மீளமுடியா.';

  @override
  String get settingsResetLearningOnly => 'கற்றல் தரவை அழி';

  @override
  String get settingsResetFull => 'முழு மீட்டமை';

  @override
  String get settingsResetting => 'Resetting your data...';

  @override
  String get settingsDailyGoalTitle => 'தினசரி படிப்பு இலக்கு';

  @override
  String settingsDailyGoalMinutes(int minutes) {
    return 'இலக்கு: நாளொன்றுக்கு $minutes நிமிடங்கள்';
  }

  @override
  String get settingsDailyReminder => 'தினசரி நினைவூட்டல்';

  @override
  String settingsDailyReminderTime(int hour, int minute) {
    return 'நினைவூட்டல் $hour:$minute';
  }

  @override
  String get settingsChangeReminderTime => 'நினைவூட்டல் நேரத்தை மாற்று';

  @override
  String get settingsSmartReminderTitle => 'Study reminders';

  @override
  String get settingsReminderActiveDays => 'Active days';

  @override
  String settingsReminderDefaultTime(String time) {
    return 'Default time: $time';
  }

  @override
  String get settingsReminderSuggest => 'Suggest best times';

  @override
  String get settingsReminderSuggestHint => 'Based on when you usually study';

  @override
  String get settingsReminderSuggestNone => 'Not enough session history yet';

  @override
  String get settingsReminderPerDayHint => 'Long-press a day to set a custom time';

  @override
  String get settingsReminderNoActiveDays => 'Select at least one day';

  @override
  String get settingsReminderDayMon => 'Mon';

  @override
  String get settingsReminderDayTue => 'Tue';

  @override
  String get settingsReminderDayWed => 'Wed';

  @override
  String get settingsReminderDayThu => 'Thu';

  @override
  String get settingsReminderDayFri => 'Fri';

  @override
  String get settingsReminderDaySat => 'Sat';

  @override
  String get settingsReminderDaySun => 'Sun';

  @override
  String get settingsReminderSheetSubtitle => 'Pick days and times for study reminders. Enable alarm mode for exact-time notifications.';

  @override
  String get settingsReminderEnabled => 'Daily study reminders';

  @override
  String get settingsReminderEnabledSubtitle => 'Get nudges on your chosen days';

  @override
  String get settingsReminderAlarmMode => 'Alarm mode';

  @override
  String get settingsReminderAlarmModeSubtitle => 'Exact-time notification with sound and snooze';

  @override
  String get settingsReminderAlarmExactDenied => 'Exact alarms are blocked. Reminders will still fire, but timing may be approximate.';

  @override
  String get settingsReminderNotifTitleAlarm => 'Study alarm';

  @override
  String get settingsReminderNotifTitleDaily => 'Time to learn';

  @override
  String settingsReminderNotifBodyWeak(String topics) {
    return 'Focus on: $topics';
  }

  @override
  String get settingsReminderNotifBodyDefault => 'A short study session keeps your streak alive.';

  @override
  String get settingsReminderNotifActionSnooze => 'Snooze 10 min';

  @override
  String get dashboardTopicOther => 'Other';

  @override
  String get settingsSetReminderButton => 'Set reminder';

  @override
  String settingsReminderSummaryOn(int days, String time) {
    return '$days days | $time';
  }

  @override
  String get settingsReminderSummaryOff => 'Reminders off';

  @override
  String get settingsReminderPermissionDenied => 'Notification permission is required for reminders.';

  @override
  String get dashboardMoreInsights => 'More insights';

  @override
  String get dashboardMoreInsightsProviderHint => 'Open Settings for detailed AI provider usage.';

  @override
  String get dashboardSeeAll => 'See all';

  @override
  String get dashboardRecommendationsTitle => 'Recommended for you';

  @override
  String get dashboardNoRecommendations => 'No recommendations right now. Complete a quiz to get personalised suggestions.';

  @override
  String get dashboardFilterAll => 'All';

  @override
  String get dashboardFilterPractice => 'Practice';

  @override
  String get dashboardFilterRemedial => 'Remedial';

  @override
  String get dashboardFilterNudge => 'Nudge';

  @override
  String get dashboardFilterBreak => 'Break';

  @override
  String get dashboardFilterMock => 'Mock exam';

  @override
  String get dashboardFilterInterview => 'Interview';

  @override
  String get dashboardFilterPath => 'Path';

  @override
  String get dashboardFilterLayout => 'Layout';

  @override
  String get goalSwitchTitle => 'Switch goal';

  @override
  String get goalAddTitle => 'Add goal';

  @override
  String get goalAddContextLabel => 'Goal name or context';

  @override
  String get goalAddSaved => 'Goal saved';

  @override
  String goalSecondaryCount(int count) {
    return '$count additional goals saved';
  }

  @override
  String get onboardingHabitsTitle => 'Build your habit';

  @override
  String get onboardingHabitsSubtitle => 'Set a daily target and optional study reminders.';

  @override
  String onboardingStepProgress(int current, int total) {
    return 'Step $current of $total';
  }

  @override
  String get settingsReminderTimeOverrideSet => 'Custom time set';

  @override
  String get settingsReminderTimeOverrideClear => 'Reset to default';

  @override
  String get welcomeContinueButton => 'Continue';

  @override
  String get onboardingConnectAiTitle => 'How should AI run?';

  @override
  String get onboardingConnectAiSubtitle => 'Use Built-in AI by default, or add your own cloud provider with an API key. You can change this anytime in Settings.';

  @override
  String get onboardingLegalTitle => 'Almost done';

  @override
  String get onboardingLegalSubtitle => 'Please confirm you agree to the Terms and Privacy Policy. Built-in AI is ready when you continue.';

  @override
  String get onboardingConnectAiContinue => 'Save & continue';

  @override
  String get onboardingSkipProvider => 'Skip for now';

  @override
  String get onboardingEngineLocalTitle => 'Use on-device LLM';

  @override
  String get onboardingEngineLocalSubtitle => 'Runs locally on this phone. May download a model. Needs about 6 GB RAM. Works offline once ready.';

  @override
  String get onboardingEngineCloudTitle => 'Add a cloud provider';

  @override
  String get onboardingEngineCloudSubtitle => 'Use OpenAI, Claude, Gemini, or another API with your own key. Key stays on this device.';

  @override
  String get onboardingEngineLocalContinue => 'Continue with on-device LLM';

  @override
  String get onboardingEngineBackToChoice => 'Back to choices';

  @override
  String get onboardingEngineLocalDownloading => 'Preparing on-device model...';

  @override
  String get onboardingEngineLocalRamError => 'This device does not have enough RAM for the on-device LLM (needs about 6 GB). Please add a cloud provider instead.';

  @override
  String get onboardingEngineLocalComingSoonSubtitle => 'Coming soon - use a cloud provider for now.';

  @override
  String get localLlmComingSoonSnackbar => 'On-device LLM is coming soon. Use a cloud provider for now.';

  @override
  String get providersEngineSectionTitle => 'AI engine';

  @override
  String get providersEngineLocal => 'On-device LLM';

  @override
  String get providersEngineLocalComingSoon => 'Coming soon';

  @override
  String get providersEngineCloud => 'Cloud provider';

  @override
  String get providersEngineHint => 'The app asks which path to use - it will not switch just because an API key exists.';

  @override
  String get providersBuiltinEngineHint => 'Built-in AI is used by default. You can optionally add your own cloud provider for faster models.';

  @override
  String get providersBuiltinName => 'Built-in AI';

  @override
  String get providersBuiltinSubtitle => 'Default AI for this app';

  @override
  String providersBuiltinQuotaRemaining(int count) {
    return '$count Built-in AI generations left today';
  }

  @override
  String get providersAddOwnButton => 'Add your provider';

  @override
  String get builtinQuotaTitle => 'Daily AI limit reached';

  @override
  String get builtinQuotaBody => 'You\'ve used today\'s Built-in AI generations. Watch a rewarded ad for +1 more — watch as many as you like — or add your own provider in Settings.';

  @override
  String get builtinQuotaWatchAd => 'Watch ad for more';

  @override
  String get builtinQuotaUseOwnProvider => 'Use your own provider';

  @override
  String get builtinQuotaAdFailed => 'Ad could not be shown. Try again in a moment.';

  @override
  String get builtinQuotaAdNotConfigured => 'Rewarded ads are not configured for this build. Add a provider key, or rebuild with PROD_REWARDED_AD_UNIT_ID.';

  @override
  String get builtinQuotaAdTimeout => 'Ad took too long to load. Check your connection and try again.';

  @override
  String get builtinQuotaAdDismissed => 'Watch the full ad to unlock bonus generations.';

  @override
  String get builtinQuotaAdsExhausted => 'No more ad unlocks left today. Try again tomorrow or add your own provider.';

  @override
  String get onboardingConnectAiSubtitleComingSoon => 'Add a cloud provider with your own key, or skip for now and use Built-in AI.';

  @override
  String get providersLocalStatusReady => 'On-device model ready';

  @override
  String get providersLocalStatusMissing => 'Model not downloaded';

  @override
  String get providersLocalDownload => 'Download model';

  @override
  String get providersLocalDownloading => 'Downloading...';

  @override
  String get providersLocalDelete => 'Delete model';

  @override
  String get providersLocalDeleteConfirmTitle => 'Delete on-device model?';

  @override
  String get providersLocalDeleteConfirmBody => 'This removes downloaded weights from this device. You can download them again later.';

  @override
  String get providersLocalDeleted => 'On-device model deleted';

  @override
  String get providersLocalPathLabel => 'Stored at';

  @override
  String get providersLocalRuntimeMissing => 'Model files incomplete or present, but native MLC runtime is not packaged in this build. Use cloud, or install an MLC-enabled APK.';

  @override
  String get providersLocalIncompleteWeights => 'Download finished but weights are incomplete (need a full MLC zip with mlc-chat-config.json). See docs/MLC_ANDROID_SETUP.md.';

  @override
  String get providersLocalStatusOnline => 'Online - on-device ready';

  @override
  String get providersLocalStatusOffline => 'Offline - on-device not ready';

  @override
  String get providersLocalStatusLowRam => 'Device RAM below 6 GB for on-device LLM';

  @override
  String get multiplayerUnavailableTitle => 'Multiplayer unavailable';

  @override
  String get multiplayerUnavailableMessage => 'Live multiplayer requires Firebase to be configured for this build.';

  @override
  String get multiplayerUnavailableHint => 'Solo quizzes and learning paths still work with your own API keys.';

  @override
  String get dashboardQuizOfTheDay => 'Quiz of the day';

  @override
  String get dashboardTryDemoQuiz => 'Try demo quiz';

  @override
  String get dashboardQuizOfTheDayStart => 'Continue quiz';

  @override
  String get dashboardQuizOfTheDayCompleted => 'You completed today\'s quiz!';

  @override
  String get dashboardQuizOfTheDayEmpty => 'Generate a short daily challenge from your topics.';

  @override
  String get dashboardQuizOfTheDayGenerate => 'Generate today\'s quiz';

  @override
  String get dashboardQuizOfTheDayGenerating => 'Generating today\'s quiz...';

  @override
  String get dashboardQuizOfTheDayWaiting => 'Your daily quiz will appear when AI is ready.';

  @override
  String dashboardDailyQuizSlot(int current, int total) {
    return 'Daily quiz $current of $total';
  }

  @override
  String dashboardDailyQuizGenerateSlot(int current, int total) {
    return 'Generate daily quiz $current of $total';
  }

  @override
  String dashboardDailyQuizCompletedSlot(int completed, int total) {
    return 'You completed $completed of $total daily quizzes';
  }

  @override
  String get settingsHelpImproveUnavailable => 'Requires Firebase analytics configuration';

  @override
  String get settingsGoalModeTitle => 'Your goal';

  @override
  String get settingsGoalModeSubtitle => 'Shapes your recommendations, UI, and reminders';

  @override
  String get goalModeLearning => 'Learn something new';

  @override
  String get goalModeExamPrep => 'Crack an exam';

  @override
  String get goalModeCareer => 'Prepare for a new role';

  @override
  String get goalExamDate => 'Exam date';

  @override
  String get goalExamDateNone => 'Set exam date';

  @override
  String get goalRoleLabel => 'Target role';

  @override
  String get goalRolePlaceholder => 'e.g. Flutter Developer, AWS Architect';

  @override
  String get goalExamNameLabel => 'Exam name';

  @override
  String get goalExamNamePlaceholder => 'e.g. AWS SAA, JEE Main, NEET';

  @override
  String get goalExamNameRequired => 'Add your exam name to continue';

  @override
  String get goalExamDateRequired => 'Set your exam date to continue';

  @override
  String get goalRoleRequired => 'Add your target role to continue';

  @override
  String get goalModeSkipConfirmTitle => 'Set this later?';

  @override
  String get goalModeSkipConfirmBody => 'You can add exam or role details anytime in Settings. Continue without them?';

  @override
  String get goalModeSkipConfirmContinue => 'Continue anyway';

  @override
  String get goalExamTypeLabel => 'Exam type';

  @override
  String get goalExamTypeCert => 'Certification';

  @override
  String get goalExamTypeCompetitive => 'Competitive';

  @override
  String get goalExamTypeAcademic => 'Academic';

  @override
  String get goalExamTypeOther => 'Other';

  @override
  String get goalRoleSeniorityLabel => 'Experience level';

  @override
  String get goalRoleSeniorityJunior => 'Junior';

  @override
  String get goalRoleSeniorityMid => 'Mid';

  @override
  String get goalRoleSenioritySenior => 'Senior';

  @override
  String get onboardingGoalTitle => 'What brings you here?';

  @override
  String get onboardingGoalSubtitle => 'We\'ll shape your experience around your goal.';

  @override
  String get onboardingExamPlanTitle => 'Set up your exam plan';

  @override
  String get onboardingExamPlanSubtitle => 'Tell us what you\'re preparing for so we can pace your study.';

  @override
  String get onboardingCareerPlanTitle => 'Map your target role';

  @override
  String get onboardingCareerPlanSubtitle => 'We\'ll focus practice on the skills this role needs.';

  @override
  String get onboardingSyllabusLabel => 'Syllabus topics';

  @override
  String get onboardingSyllabusHint => 'Subjects or units - e.g. Algorithms, OS, Networks';

  @override
  String get onboardingSkillsLabel => 'Skills to build';

  @override
  String get onboardingSkillsHint => 'Skills and gaps - e.g. System design, SQL, Communication';

  @override
  String onboardingDailyMinutesExam(int minutes) {
    return 'Study budget: $minutes min / day';
  }

  @override
  String onboardingDailyMinutesCareer(int minutes) {
    return 'Prep time: $minutes min / day';
  }

  @override
  String get goalModeSaved => 'Goal updated';

  @override
  String get goalModeSaveButton => 'Save goal';

  @override
  String get examStartMock => 'Timed mock exam';

  @override
  String get examMockComingSoonTitle => 'Mock exams coming next';

  @override
  String get examMockComingSoonBody => 'Full timed mocks with pass marks land in the next update. Run a practice quiz for now, scored against your syllabus topics.';

  @override
  String get examMockConfigTitle => 'Configure mock exam';

  @override
  String get examMockDurationLabel => 'Exam duration';

  @override
  String examMockDurationMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get examMockPassMarkLabel => 'Pass mark';

  @override
  String examMockPassMarkValue(int pct) {
    return '$pct%';
  }

  @override
  String get examMockUnitsLabel => 'Syllabus units';

  @override
  String get examMockUnitsHint => 'Select at least one unit to include';

  @override
  String get examMockUnitsRequired => 'Select at least one syllabus unit';

  @override
  String get examMockQuestionCount => 'Questions';

  @override
  String get examMockDifficulty => 'Difficulty';

  @override
  String get examMockGenerate => 'Start timed mock';

  @override
  String get examMockGenerating => 'Building your mock paper...';

  @override
  String get examMockNoUnits => 'Add syllabus topics in Settings or onboarding first.';

  @override
  String get examMockNoProvider => 'Add an AI provider in Settings to generate a mock.';

  @override
  String examMockGlobalTimeLeft(int minutes, String seconds) {
    return '$minutes:$seconds';
  }

  @override
  String get examMockTimeUp => 'Time’s up - submitting your mock';

  @override
  String examMockPassed(int pct, int pass) {
    return 'Passed - $pct% (need $pass%)';
  }

  @override
  String examMockFailed(int pct, int pass) {
    return 'Below pass mark - $pct% (need $pass%)';
  }

  @override
  String get examMockTrendTitle => 'Recent mock scores';

  @override
  String examMockAttemptLabel(int n) {
    return 'Attempt $n';
  }

  @override
  String get examMockRetake => 'Retake mock';

  @override
  String get examWeeklyFocusTitle => 'This week’s focus';

  @override
  String get recMockTitle => 'Sit a timed mock';

  @override
  String get recMockReason => 'Exam mode - full-length practice builds stamina and surfaces syllabus gaps.';

  @override
  String get careerMatrixTitle => 'Skill matrix';

  @override
  String get careerSkillsSection => 'Skills for this role';

  @override
  String get careerMatrixEmpty => 'Add skills during onboarding or in Settings so we can track readiness.';

  @override
  String careerGapLabel(String skill) {
    return 'Gap: $skill';
  }

  @override
  String get careerSkillOnTrack => 'On track for your target';

  @override
  String careerReadinessPct(int pct) {
    return '$pct% role ready';
  }

  @override
  String get careerOpenMatrix => 'Open skill matrix';

  @override
  String get careerAddSkill => 'Add skill';

  @override
  String get careerEditSkill => 'Edit skill';

  @override
  String get careerSkillTitleLabel => 'Skill name';

  @override
  String get careerEvidenceTopicLabel => 'Practice topic';

  @override
  String get careerEvidenceTopicHint => 'Topic used for quizzes (defaults to skill name)';

  @override
  String get careerCategoryLabel => 'Category';

  @override
  String careerTargetLevelLabel(int pct) {
    return 'Target level: $pct%';
  }

  @override
  String careerCurrentLevelLabel(int pct) {
    return 'Current level: $pct%';
  }

  @override
  String get careerPracticeGap => 'Practice this gap';

  @override
  String get careerStartDrill => 'Interview drill';

  @override
  String get careerDrillTitle => 'Interview drill';

  @override
  String get careerDrillSubtitle => 'Mixed MCQ + open answers scored with an AI rubric - practice for your target role.';

  @override
  String get careerDrillThemeLabel => 'Drill theme';

  @override
  String get careerDrillThemeHint => 'e.g. System design, Behavioral leadership';

  @override
  String get careerDrillThemeRequired => 'Choose or enter a drill theme';

  @override
  String get careerDrillGenerate => 'Start interview drill';

  @override
  String get careerDrillRetake => 'New interview drill';

  @override
  String get careerShortAnswerHint => 'Type your interview answer...';

  @override
  String careerAiScoreLabel(int pct) {
    return 'AI rubric score: $pct%';
  }

  @override
  String dashboardExamDaysLeft(int days) {
    return '$days days to exam';
  }

  @override
  String dashboardExamSyllabusCoverage(int pct) {
    return '$pct% syllabus covered';
  }

  @override
  String get dashboardExamRunPractice => 'Run practice test';

  @override
  String get dashboardCareerReadiness => 'Role readiness';

  @override
  String dashboardCareerRole(String role) {
    return 'Target: $role';
  }

  @override
  String get dashboardSkillGapCta => 'Find skill gaps';

  @override
  String dashboardUrgencyExam(int days) {
    return 'Exam in $days days - stay focused!';
  }

  @override
  String get goalAgentSeededSnackbar => 'Your AI tutor has personalised your plan';

  @override
  String get goalAgentSeeding => 'Setting up your personalised plan...';

  @override
  String get settingsSectionYourGoals => 'Your goals';

  @override
  String get settingsSectionStudyHabits => 'Study habits';

  @override
  String get settingsSectionAiLibrary => 'AI & library';

  @override
  String get settingsSectionApp => 'App';

  @override
  String get settingsSectionDataPrivacy => 'Data & privacy';

  @override
  String get settingsSectionAbout => 'About';

  @override
  String get settingsLayoutBeginner => 'Simple';

  @override
  String get settingsLayoutIntermediate => 'Balanced';

  @override
  String get settingsLayoutAdvanced => 'Full';

  @override
  String get createQuizTryDemo => 'Try demo quiz (no API key)';

  @override
  String get aiStatusChecking => 'Checking...';

  @override
  String get aiStatusConnecting => 'Connecting...';

  @override
  String get aiStatusOnline => 'AI Online';

  @override
  String get aiStatusOffline => 'AI Offline';

  @override
  String get aiStatusUnavailable => 'AI Unavailable';

  @override
  String get aiStatusNoConnection => 'No connection';

  @override
  String get aiStudyPulseTitle => 'Today\'s AI brief';

  @override
  String get aiStudyPulseLoading => 'Checking your AI connection...';

  @override
  String get aiStudyPulseTapRetry => 'Tap to refresh';

  @override
  String aiStatusCheckedAt(String time) {
    return 'Checked: $time';
  }

  @override
  String get aiStatusNoProvider => 'No provider configured';

  @override
  String get aiStatusApiKeyMissing => 'API key missing';

  @override
  String get aiStatusReachable => 'Reachable';

  @override
  String get examPlanTitle => 'Study plan';

  @override
  String get examPlanSubtitle => 'Daily focus until your exam';

  @override
  String get examPlanEmpty => 'Set an exam date in Settings to generate your plan.';

  @override
  String get examPlanOpen => 'Study plan';

  @override
  String examPlanWeekRange(String start, String end) {
    return '$start - $end';
  }

  @override
  String examPlanToday(String day) {
    return 'Today | $day';
  }

  @override
  String get examPlanRestDay => 'No scheduled block - light review or rest.';

  @override
  String examPlanDayMinutes(int done, int planned) {
    return '$done / $planned min';
  }

  @override
  String get examPlanKindMock => 'Timed mock exam';

  @override
  String get examPlanKindReview => 'Review';

  @override
  String examPlanKindReviewUnit(String unit) {
    return 'Review: $unit';
  }

  @override
  String examPlanKindStudyUnit(String unit) {
    return 'Study: $unit';
  }

  @override
  String get reminderExamEnabled => 'Exam countdown reminders';

  @override
  String get reminderExamEnabledHint => 'Notify at 30, 14, 7, and 1 day before your exam';

  @override
  String reminderExamInDays(int days, String exam) {
    return '$days days until $exam';
  }

  @override
  String providerGuideTitle(String provider) {
    return 'Get an API key for $provider';
  }

  @override
  String get providerGuideGetKey => 'Get API key';

  @override
  String get providerGuideAlreadyHaveKey => 'I already have a key';

  @override
  String get providerGuideHowTo => 'How to get a key';

  @override
  String get providerGuideOpenAiSummary => 'Create an API key on the OpenAI platform. Your key stays on this device and is sent only to OpenAI when you generate content.';

  @override
  String get providerGuideGeminiSummary => 'Create an API key in Google AI Studio. Your key stays on this device and is sent only to Google when you generate content.';

  @override
  String get providerGuideClaudeSummary => 'Create an API key in the Anthropic Console. Your key stays on this device and is sent only to Anthropic when you generate content.';

  @override
  String get providerGuideGrokSummary => 'Create an API key on the xAI console. Your key stays on this device and is sent only to xAI when you generate content.';

  @override
  String get providerGuideDeepSeekSummary => 'Create an API key on the DeepSeek platform. Your key stays on this device and is sent only to DeepSeek when you generate content.';

  @override
  String get providerGuideOpenRouterSummary => 'Create an API key on OpenRouter to access multiple models through one key.';

  @override
  String get providerGuideCustomSummary => 'Use an API key from your OpenAI-compatible endpoint provider.';

  @override
  String get providerGuideStepSignUp => 'Sign up or log in to the provider\'s website.';

  @override
  String get providerGuideStepBilling => 'Add billing or credits if the provider requires it.';

  @override
  String get providerGuideStepGoogleAccount => 'Sign in with your Google account.';

  @override
  String get providerGuideStepCreateKey => 'Create a new API key and copy it.';

  @override
  String get providerGuideStepPaste => 'Paste the key in Rivox - we never upload it to our servers.';

  @override
  String get providerGuideStepCustomEndpoint => 'Obtain an API key from your endpoint provider\'s dashboard.';

  @override
  String get externalLinkTitle => 'Opening your browser';

  @override
  String externalLinkBody(String provider) {
    return 'You\'ll visit $provider\'s website to create an API key. Rivox does not collect your key until you paste it here.';
  }

  @override
  String get externalLinkContinue => 'Continue';

  @override
  String get externalLinkFailed => 'Could not open the link.';

  @override
  String get legalPrivacyTitle => 'Privacy Policy';

  @override
  String get legalTermsTitle => 'Terms of Use';

  @override
  String legalLastUpdated(String date) {
    return 'Last updated: $date';
  }

  @override
  String get legalAgreeCheckbox => 'I agree to the Terms of Use and Privacy Policy';

  @override
  String get legalViewTerms => 'Terms';

  @override
  String get legalViewPrivacy => 'Privacy';

  @override
  String get settingsHelpGuidance => 'Help & guidance';

  @override
  String get settingsReplayTour => 'Replay app tour';

  @override
  String get settingsWhatsNew => 'What\'s new';

  @override
  String get settingsOpenSourceLicenses => 'Open-source licenses';

  @override
  String get tourHomeTitle => 'Your adaptive home';

  @override
  String get tourHomeBody => 'Home adapts to your goal - daily quizzes, learning pulse, and recommendations.';

  @override
  String get tourLearnTitle => 'Structured learning';

  @override
  String get tourLearnBody => 'Follow AI-built paths with videos, docs, and module quizzes.';

  @override
  String get tourPlayTitle => 'Play with friends';

  @override
  String get tourPlayBody => 'Join multiplayer quizzes when available.';

  @override
  String get tourHistoryTitle => 'Track progress';

  @override
  String get tourHistoryBody => 'Review past quizzes and see how you improve.';

  @override
  String get tourSettingsTitle => 'Settings & help';

  @override
  String get tourSettingsBody => 'Manage goals, providers, reminders, and replay this tour anytime.';

  @override
  String get dynamicAppTitle => 'Your app adapts to you';

  @override
  String get dynamicAppBody => 'Rivox rearranges your home, suggestions, and study focus based on your goal - learning, exam prep, or career growth.';

  @override
  String get dynamicAppLearning => 'Learning mode prioritises daily quizzes and new topics.';

  @override
  String get dynamicAppExam => 'Exam mode surfaces countdown, syllabus coverage, and mocks.';

  @override
  String get dynamicAppCareer => 'Career mode highlights skill gaps and interview practice.';

  @override
  String get dynamicAppSeeHow => 'See how it works';

  @override
  String get whatsNewTitle => 'What\'s new';

  @override
  String get whatsNewDashboard => 'Refreshed dashboard with personalised cards and recommendations.';

  @override
  String get whatsNewGuidance => 'In-app help for API keys, legal docs, and a guided tour.';

  @override
  String get helpCenterTitle => 'Help center';

  @override
  String get helpCenterProviders => 'Setting up AI providers';

  @override
  String get helpCenterPaths => 'Learning paths';

  @override
  String get helpCenterGoals => 'Goals and personalization';

  @override
  String get pathDepthTitle => 'Choose path depth';

  @override
  String get pathDepthLight => 'Light';

  @override
  String get pathDepthStandard => 'Standard';

  @override
  String get pathDepthDeep => 'Deep';

  @override
  String pathDepthLessons(int count) {
    return '$count lessons';
  }

  @override
  String get goalModeShortLearning => 'Learning';

  @override
  String get goalModeShortExam => 'Exam';

  @override
  String get goalModeShortCareer => 'Career';

  @override
  String learnAdaptiveBanner(String goal) {
    return 'Your Learn tab complements your $goal goal on Home.';
  }

  @override
  String get gettingStartedTitle => 'Getting started';

  @override
  String get gettingStartedProvider => 'Connect an AI provider';

  @override
  String get gettingStartedQuiz => 'Complete your first quiz';

  @override
  String get gettingStartedPath => 'Start a learning path';

  @override
  String get libraryTitle => 'My library';

  @override
  String get librarySubtitle => 'Upload study materials to ground quizzes and paths in your own content.';

  @override
  String get libraryRightsConsent => 'I confirm I have the right to use this material for personal study.';

  @override
  String get libraryConsentRequired => 'Please confirm you have rights to use uploaded material.';

  @override
  String get libraryUploadResume => 'Upload resume';

  @override
  String get resumeUploadConsentTitle => 'Upload resume for AI processing?';

  @override
  String get resumeUploadConsentBody => 'Your resume will be uploaded and processed by AI to personalize career learning. It may contain personal information such as your name, contact details, and work history.';

  @override
  String get resumeUploadConsentAccept => 'I agree, upload';

  @override
  String get resumeUploadConsentDecline => 'Cancel';

  @override
  String get libraryUploadJd => 'Upload job description';

  @override
  String get libraryUploadNotes => 'Upload notes';

  @override
  String get libraryUploadBook => 'Upload book or chapter';

  @override
  String get libraryAddWebsite => 'Add website';

  @override
  String get libraryWebsiteUrl => 'HTTPS URL';

  @override
  String get librarySourceTitle => 'Title';

  @override
  String get libraryYourSources => 'Your sources';

  @override
  String get libraryEmpty => 'No sources yet. Upload files or add a website to get started.';

  @override
  String get libraryReindex => 'Re-index';

  @override
  String get libraryEnable => 'Enable';

  @override
  String get libraryDisable => 'Disable';

  @override
  String libraryIndexed(String title) {
    return 'Indexed $title';
  }

  @override
  String get libraryUserSiteBadge => 'Your site';

  @override
  String get libraryOpenHub => 'My library';

  @override
  String get libraryImportMaterial => 'Import study material';

  @override
  String get libraryUploadCareerDocs => 'Upload resume & job description';

  @override
  String get settingsAiLibrary => 'AI & library';

  @override
  String get settingsAiTokensToday => 'Tokens used today';

  @override
  String get settingsAiEconomyMode => 'Economy mode';

  @override
  String get settingsAiEconomyHint => 'Prefer shorter prompts and fewer modules';

  @override
  String get settingsAiSendChunks => 'Send library excerpts to AI provider';

  @override
  String get settingsAiGenerationMode => 'Default generation mode';

  @override
  String get settingsAiModeBlended => 'Blended';

  @override
  String get settingsAiModeGrounded => 'Grounded';

  @override
  String get settingsAiModeExploratory => 'Exploratory';

  @override
  String get commonAdd => 'Add';

  @override
  String get resultsGroundedInLibrary => 'Grounded in your library';

  @override
  String resultsSourceCitation(String label) {
    return 'From: $label';
  }

  @override
  String get supportRequestSponsoredTitle => 'Request sponsored ads';

  @override
  String get supportRequestSponsoredSubtitle => 'Email us if you want to advertise with Rivox';

  @override
  String get supportRequestSponsoredEmailSubject => 'Sponsored ads request - Rivox';

  @override
  String get supportRequestSponsoredEmailBody => 'Hi, I would like to discuss sponsored ads / partnerships for Rivox.\n\nCompany:\nWebsite:\nMessage:\n';

  @override
  String get settingsReminderPlaySound => 'Play sound';

  @override
  String get settingsReminderVibrate => 'Vibrate';

  @override
  String get historySegmentQuizzes => 'Quizzes';

  @override
  String get historySegmentNotifications => 'Daily study';

  @override
  String get historyNotificationsEmpty => 'No daily study picks yet. Validated articles and videos will appear here.';

  @override
  String get dailyContentReadyTitle => 'Today\'s learning pick';

  @override
  String get dailyContentReadyBody => 'A free article and video for your goals are ready.';

  @override
  String get dailyContentDetailTitle => 'Today\'s learning pick';

  @override
  String get dailyContentCardSubtitle => 'Open today\'s validated article and video';

  @override
  String get dailyContentTypeArticle => 'Article';

  @override
  String get dailyContentTypeVideo => 'Video';

  @override
  String get dailyContentOpenArticle => 'Read in app';

  @override
  String get dailyContentOpenExternally => 'Open externally';

  @override
  String get dailyContentEmpty => 'No learning pick yet. Generate one when AI is online.';

  @override
  String get dailyContentGenerating => 'Finding free article and video...';

  @override
  String get dailyContentGenerate => 'Generate today\'s pick';

  @override
  String dailyContentVideoSubtitle(String topic) {
    return 'Watch a relevant video for $topic';
  }

  @override
  String get dailyContentVideoSubtitleForGoal => 'Watch a relevant video for your goal';

  @override
  String get resultsAnswerReferences => 'References';

  @override
  String get libraryErrorInvalidUrl => 'Enter a valid URL (include https://).';

  @override
  String get libraryErrorHttpsOnly => 'Only https links are supported.';

  @override
  String get libraryErrorEmptyPage => 'That page has no readable text.';

  @override
  String get libraryErrorNotEnoughText => 'Not enough text to index this source.';

  @override
  String get libraryErrorNoContent => 'No content found to index.';

  @override
  String get libraryErrorInvalidUpload => 'Could not read that file. Try PDF or plain text.';

  @override
  String get libraryErrorNotResume => 'This file does not look like a resume.';

  @override
  String get libraryErrorNotJd => 'This file does not look like a job description.';

  @override
  String get libraryErrorIndexFailed => 'Indexing failed. Try again or use a different file.';

  @override
  String get learnFromMyContentTitle => 'From my content';

  @override
  String get learnFromMyContentSubtitle => 'Build a path grounded in your indexed library sources.';

  @override
  String get learnFromMyContentNeedLibrary => 'Add and index sources in My library first.';

  @override
  String get pathCompletedGenerateAnotherTitle => 'Path complete';

  @override
  String get pathCompletedGenerateAnotherBody => 'Start a new learning path when you are ready.';

  @override
  String get pathCompletedGenerateAnotherCta => 'Generate another path';

  @override
  String get pathCompletedDismiss => 'Back to Learn';

  @override
  String get careerDrillSelfIntroTheme => 'Self introduction';

  @override
  String get providersInsecureEndpointTitle => 'Insecure endpoint';

  @override
  String get providersInsecureEndpointBody => 'This custom URL uses http:// instead of https://. Your API key could be exposed on the network. Continue only if you trust this endpoint.';

  @override
  String get providersInsecureUseAnyway => 'Use anyway';

  @override
  String get providersBaseUrlMustHttps => 'Base URL must start with https://';

  @override
  String get errorSomethingWentWrong => 'Something went wrong';

  @override
  String get errorTryAgain => 'Try again';

  @override
  String librarySourceMeta(String type, String status) {
    return '$type · $status';
  }

  @override
  String get savedArticlesTitle => 'Saved articles';

  @override
  String get savedArticlesSubtitle => 'Articles you bookmarked from daily picks and learning paths';

  @override
  String get savedArticlesEmpty => 'No saved articles yet. Tap the bookmark icon while reading an article.';

  @override
  String get articleBookmarkSave => 'Save article';

  @override
  String get articleBookmarkSaved => 'Article saved';

  @override
  String get articleBookmarkRemove => 'Remove bookmark';

  @override
  String get articleBookmarkRemoved => 'Bookmark removed';

  @override
  String get flashcardsTitle => 'Flashcards';

  @override
  String flashcardsDueCount(int count) {
    return '$count due for review';
  }

  @override
  String get flashcardsEmpty => 'No cards due right now. Great job staying on top of your reviews!';

  @override
  String get flashcardShowAnswer => 'Show answer';

  @override
  String get flashcardExplanationLabel => 'Why';

  @override
  String get flashcardAgain => 'Again';

  @override
  String get flashcardHard => 'Hard';

  @override
  String get flashcardGood => 'Good';

  @override
  String get flashcardEasy => 'Easy';

  @override
  String resultsReviewMistakesAsFlashcards(int count) {
    return 'Review $count mistakes as flashcards';
  }

  @override
  String flashcardsCreatedSnackbar(int count) {
    return '$count flashcards created';
  }

  @override
  String get libraryGenerateFlashcards => 'Generate flashcards from my library';

  @override
  String get settingsPaletteTitle => 'வண்ணத் தட்டு';

  @override
  String get settingsPaletteHint => 'ஒளி மற்றும் இருண்ட பயன்முறைகளில் பயன்பாட்டின் வண்ணங்களை மாற்றும்.';

  @override
  String get paletteIndigo => 'இண்டிகோ';

  @override
  String get paletteBlue => 'நீலம்';

  @override
  String get paletteSky => 'வான்நீலம்';

  @override
  String get paletteViolet => 'ஊதா';

  @override
  String get paletteFuchsia => 'ஃபியூஷியா';

  @override
  String get paletteTeal => 'டீல்';

  @override
  String get paletteGraphite => 'கிராஃபைட்';

  @override
  String get homeNotifications => 'அறிவிப்புகள்';

  @override
  String get homeOpenPath => 'உங்கள் கற்றல் பாதையைத் திறக்கவும்';

  @override
  String get homeViewAll => 'அனைத்தையும் காண்க';

  @override
  String get commonUndo => 'செயல்தவிர்';

  @override
  String get errorShowDetails => 'விவரங்களைக் காட்டு';

  @override
  String get errorHideDetails => 'விவரங்களை மறை';

  @override
  String get errorNoInternet => 'இணைய இணைப்பு இல்லை. உங்கள் பிணையத்தைச் சரிபார்த்து மீண்டும் முயற்சிக்கவும்.';

  @override
  String get errorRateLimit => 'கோரிக்கை வரம்பை எட்டிவிட்டீர்கள். சற்று காத்திருந்து மீண்டும் முயற்சிக்கவும்.';

  @override
  String get errorTimeout => 'இந்தக் கோரிக்கை காலாவதியானது. மீண்டும் முயற்சிக்கவும்.';

  @override
  String get errorStorage => 'உள்ளூர் தரவைப் படிக்கவோ சேமிக்கவோ முடியவில்லை. மீண்டும் முயற்சிக்கவும்.';

  @override
  String get offlineBannerMessage => 'நீங்கள் ஆஃப்லைனில் உள்ளீர்கள் போலும். சில அம்சங்களுக்கு இணையம் தேவை.';

  @override
  String get quizPlayExitTooltip => 'வினாடி-வினாவிலிருந்து வெளியேறு';

  @override
  String get quizPlayExitConfirmTitle => 'வினாடி-வினாவை விட்டு வெளியேறவா?';

  @override
  String get quizPlayExitConfirmBody => 'இந்த அமர்வில் உள்ள உங்கள் பதில்கள் இழக்கப்படும்.';

  @override
  String get quizPlayExitLeave => 'வெளியேறு';

  @override
  String get quizPlaySubmitConfirmTitle => 'வினாடி-வினாவைச் சமர்ப்பிக்கவா?';

  @override
  String quizPlaySubmitUnanswered(int count) {
    return 'உங்களிடம் இன்னும் $count பதிலளிக்காத கேள்விகள் உள்ளன. எப்படியும் சமர்ப்பிக்கவா?';
  }

  @override
  String get quizPlayTimerUrgent => 'நேரம் குறைவு';

  @override
  String get onboardingSaveFailedTitle => 'அமைப்பை முடிக்க முடியவில்லை';

  @override
  String get onboardingSaveFailedBody => 'உங்கள் விருப்பங்களை இப்போது சேமிக்க முடியவில்லை. மீண்டும் முயற்சிக்கவும்.';

  @override
  String get settingsGoalSwitchFailed => 'இலக்கை மாற்ற முடியவில்லை. உங்கள் தற்போதைய இலக்கு தக்கவைக்கப்பட்டது.';

  @override
  String get settingsResetFailed => 'பயன்பாட்டுத் தரவை மீட்டமைக்க முடியவில்லை. மீண்டும் முயற்சிக்கவும்.';

  @override
  String get examMockUnitsHelper => 'மாதிரித் தேர்வைத் தொடங்க மேலே குறைந்தது ஒரு அலகையாவது தேர்ந்தெடுக்கவும்.';

  @override
  String get historyDeleteSuccess => 'வினாடி-வினா நீக்கப்பட்டது';

  @override
  String get librarySourceDeleteTitle => 'மூலத்தை அகற்றவா?';

  @override
  String librarySourceDeleteBody(String title) {
    return '\"$title\" மற்றும் அதன் அட்டவணைப்படுத்தப்பட்ட குறிப்புகளை நூலகத்திலிருந்து அகற்றவா?';
  }

  @override
  String get librarySourceDeleted => 'மூலம் அகற்றப்பட்டது';

  @override
  String get skillDeleteConfirmTitle => 'திறனை அகற்றவா?';

  @override
  String get skillDeleteSuccess => 'திறன் அகற்றப்பட்டது';

  @override
  String get providerDeleteConfirmTitle => 'AI வழங்குநரை நீக்கவா?';

  @override
  String providerDeleteConfirmBody(String name) {
    return '\"$name\" மற்றும் அதன் சேமிக்கப்பட்ட API விசையை இந்தச் சாதனத்திலிருந்து அகற்றவா?';
  }

  @override
  String get settingsImportConfirmTitle => 'காப்புப்பிரதி தரவை இறக்குமதி செய்யவா?';

  @override
  String get settingsImportConfirmBody => 'இது உங்கள் சுயவிவரம், அமைப்புகள் மற்றும் தொடர்புடைய வினாடி-வினா அல்லது புள்ளிவிவரங்களை மேலெழுதும்.';

  @override
  String get settingsImportConfirmButton => 'இறக்குமதி செய்';

  @override
  String get legalDocNotFound => 'ஆவணம் கிடைக்கவில்லை';

  @override
  String get flashcardsSessionCompleteTitle => 'அமர்வு முடிந்தது';

  @override
  String flashcardsSessionCompleteBody(int count) {
    return 'இந்த அமர்வில் $count அட்டைகளை மதிப்பாய்வு செய்தீர்கள்.';
  }

  @override
  String get flashcardsBackToLearn => 'பாதைக்குத் திரும்பு';

  @override
  String get examPlanPrevWeek => 'முந்தைய வாரம்';

  @override
  String get examPlanNextWeek => 'அடுத்த வாரம்';

  @override
  String get commonShow => 'காட்டு';

  @override
  String get commonHide => 'மறை';

  @override
  String get pathModuleExpand => 'தொகுதியை விரிவாக்கு';

  @override
  String get pathModuleCollapse => 'தொகுதியைச் சுருக்கு';

  @override
  String get chatNewConversation => 'புதிய உரையாடல்';

  @override
  String get chatNewConversationTitle => 'புதிய உரையாடலைத் தொடங்கவா?';

  @override
  String get chatNewConversationBody => 'இது இந்தத் திரையில் உள்ள தற்போதைய உரையாடல் செய்திகளை அழிக்கும். உங்கள் சேமிக்கப்பட்ட வினாடி-வினாக்கள் மற்றும் நூலகம் பாதுகாப்பாக இருக்கும்.';

  @override
  String get chatMicUnavailableTitle => 'குரல் உள்ளீட்டிற்கு Whisper விசை தேவை';

  @override
  String get chatMicUnavailableBody => 'குரல் உள்ளீட்டைப் பயன்படுத்த AI அமைப்புகளில் பேச்சு-முதல்-உரையை உள்ளமைக்கவும்.';

  @override
  String get chatMicPermissionTitle => 'மைக்ரோஃபோன் அனுமதி தேவை';

  @override
  String get chatMicPermissionBody => 'குரல் செய்திகளைப் பதிவு செய்ய உங்கள் சாதன அமைப்புகளில் மைக்ரோஃபோன் அணுகலை அனுமதிக்கவும்.';

  @override
  String get chatOpenSettings => 'அமைப்புகளைத் திற';

  @override
  String get chatOpenAiSettings => 'AI அமைப்புகள்';

  @override
  String supportEmailCopied(String email) {
    return '$email கிளிப்போர்டுக்கு நகலெடுக்கப்பட்டது';
  }

  @override
  String get spokenPracticeOpen => 'பேச்சு மற்றும் எழுத்துப் பயிற்சி';

  @override
  String get splashLoadFailedTitle => 'உங்கள் சுயவிவரத்தை ஏற்ற முடியவில்லை';

  @override
  String get splashLoadFailedBody => 'உங்கள் உள்ளூர் தரவைத் திறக்கும்போது ஏதோ தவறு ஏற்பட்டது. மீண்டும் முயற்சிக்கவும்.';

  @override
  String get resumeScreenerTitle => 'சுயவிவர (Resume) ஆய்வாளர்';

  @override
  String get resumeScreenerIntroTitle => 'புதிய பணிக்குத் தயாராகுங்கள்';

  @override
  String get resumeScreenerIntroBody => 'இலவசம். உங்கள் சுயவிவரத்திற்கு 10-க்கு மதிப்பெண் பெறுங்கள், ATS சோதனை செய்யுங்கள் மற்றும் மேம்படுத்தப்பட்ட பதிப்பைப் பெறுங்கள்.';

  @override
  String get resumeScreenerRoleLabel => 'நீங்கள் இலக்காகக் கொண்ட பணி (விருப்பத்தேர்வு)';

  @override
  String get resumeScreenerRoleHint => 'எடுத்துக்காட்டாக: கிரெடிட் அனலிஸ்ட்';

  @override
  String get resumeScreenerResumeLabel => 'உங்கள் சுயவிவரம் (உரையை ஒட்டவும்)';

  @override
  String get resumeScreenerImportFile => 'கோப்பை இறக்குமதி செய்';

  @override
  String get resumeScreenerClear => 'அழி';

  @override
  String get resumeScreenerHideJd => 'பணி விவரத்தை மறை';

  @override
  String get resumeScreenerAddJd => 'பணி விவரத்தைச் சேர் (விருப்பத்தேர்வு)';

  @override
  String get resumeScreenerJdLabel => 'பணி விவரம்';

  @override
  String get resumeScreenerJdHelper => 'உங்கள் சுயவிவரத்துடன் சொற்களைப் பொருத்த வேலை அறிவிப்பை ஒட்டவும்.';

  @override
  String get resumeScreenerReviewing => 'ஆய்வு செய்யப்படுகிறது...';

  @override
  String get resumeScreenerReviewButton => 'என் சுயவிவரத்தை ஆய்வு செய்';

  @override
  String get resumeScreenerReading => 'உங்கள் சுயவிவரத்தைப் படிக்கிறது...';

  @override
  String resumeScreenerMinCharsHint(int count) {
    return 'மேலும் சுயவிவர உரையை ஒட்டவும்: குறைந்தது $count எழுத்துக்கள் தேவை.';
  }

  @override
  String get resumeScreenerOfflineTitle => 'ஆஃப்லைன் சோதனை';

  @override
  String get resumeScreenerOfflineBody => 'AI ஆய்வு கிடைக்கவில்லை, எனவே இந்த மதிப்பெண் அளவிடப்பட்ட சோதனைகளிலிருந்து மட்டுமே வந்தது. உள்ளடக்க ஆய்வுக்கு ஆன்லைனில் மீண்டும் இயக்கவும்.';

  @override
  String get resumeScreenerHowItScores => 'மதிப்பெண் விவரம்';

  @override
  String get resumeScreenerWhatWorks => 'சிறப்பாக உள்ளவை';

  @override
  String get resumeScreenerWhatToFix => 'சரிசெய்ய வேண்டியவை';

  @override
  String get resumeScreenerNothingToFix => 'சரிசெய்ய எதுவும் இல்லை.';

  @override
  String get resumeScreenerPriorityHigh => 'உயர்';

  @override
  String get resumeScreenerPriorityMedium => 'நடுத்தர';

  @override
  String get resumeScreenerPriorityLow => 'குறைந்த';

  @override
  String get resumeScreenerAtsCheck => 'ATS சோதனை';

  @override
  String get resumeScreenerAtsSubtitle => 'ஒவ்வொரு முறையும் உங்கள் உரையிலிருந்து ஒரே மாதிரியாக அளவிடப்படுகிறது.';

  @override
  String get resumeScreenerKeywords => 'பணியின் முக்கியச் சொற்கள்';

  @override
  String get resumeScreenerConclusion => 'முடிவுரை';

  @override
  String get resumeScreenerDoTheseFirst => 'முதலில் இவற்றைச் செய்யுங்கள்';

  @override
  String get resumeScreenerWriting => 'உங்கள் சுயவிவரம் எழுதப்படுகிறது...';

  @override
  String get resumeScreenerImproveButton => 'மேம்படுத்தப்பட்ட சுயவிவரத்தை உருவாக்கு';

  @override
  String get resumeScreenerImproveFailed => 'மேம்படுத்தப்பட்ட சுயவிவரத்தை இப்போது உருவாக்க முடியவில்லை. மீண்டும் முயற்சிக்கவும் அல்லது கீழே உள்ள மாதிரியைப் பயன்படுத்தவும்.';

  @override
  String get resumeScreenerImprovedTitle => 'உங்கள் மேம்படுத்தப்பட்ட சுயவிவரம்';

  @override
  String resumeScreenerAtsSingle(String score) {
    return 'இந்தப் பதிப்பின் ATS சோதனை: $score / 10.';
  }

  @override
  String resumeScreenerAtsCompare(String before, String after) {
    return 'ATS சோதனை: முன்பு $before, இப்போது $after (10-க்கு).';
  }

  @override
  String get resumeScreenerVerifyTitle => 'அனுப்பும் முன் ஒவ்வொரு வரியையும் சரிபார்க்கவும்';

  @override
  String get resumeScreenerVerifyBody => '[add number] உள்ள இடத்தில் உங்கள் உண்மையான எண்ணைச் சேர்க்கவும். உண்மையற்ற எதையும் வைத்திருக்காதீர்கள். பின்னர் புதிய மதிப்பெண்ணைக் காண மீண்டும் ஆய்வு செய்யவும்.';

  @override
  String get resumeScreenerWhatChanged => 'மாற்றப்பட்டவை';

  @override
  String get resumeScreenerCopy => 'நகலெடு';

  @override
  String get resumeScreenerShare => 'பகிர்';

  @override
  String get resumeScreenerReviewVersion => 'இந்தப் பதிப்பை ஆய்வு செய்';

  @override
  String get resumeScreenerTemplateTitle => 'பொதுவான ATS மாதிரி';

  @override
  String get resumeScreenerShowTemplate => 'மாதிரியைக் காட்டு';

  @override
  String get resumeScreenerHideTemplate => 'மாதிரியை மறை';

  @override
  String get resumeScreenerTemplateSubtitle => 'ஒவ்வொரு ATS அமைப்பும் சரியாகப் படிக்கும் ஒற்றை-நெடுவரிசை அமைப்பு.';

  @override
  String get resumeScreenerCopyTemplate => 'மாதிரியை நகலெடு';

  @override
  String resumeScreenerCopied(String what) {
    return '$what நகலெடுக்கப்பட்டது';
  }

  @override
  String get resumeScreenerResumeLabelShort => 'சுயவிவரம்';

  @override
  String get resumeScreenerTemplateLabelShort => 'மாதிரி';

  @override
  String resumeScreenerScanPdfHint(String error) {
    return '$error. ஸ்கேன் செய்யப்பட்ட PDF-இல் படிக்கக்கூடிய உரை இல்லை: அதற்குப் பதிலாக உரையை ஒட்டவும்.';
  }

  @override
  String get authRestorePromptTitle => 'சேமித்த சுயவிவரம் மற்றும் இலக்குகள் கிடைத்தன';

  @override
  String authRestorePromptBody(String summary) {
    return 'உங்கள் கணக்கில் சேமிக்கப்பட்ட சுயவிவரம் கிடைத்தது ($summary). விட்ட இடத்திலிருந்து தொடர இப்போது மீட்டமைக்கவா?';
  }

  @override
  String authRestoreGoalSummary(String goal) {
    return 'இலக்கு: $goal';
  }

  @override
  String authRestoreNameSummary(String name) {
    return 'பெயர்: $name';
  }

  @override
  String get authRestoreButton => 'சுயவிவரம் & இலக்குகளை மீட்டமை';

  @override
  String get authStartFreshButton => 'புதிதாகத் தொடங்கு';

  @override
  String get authRestoringProgress => 'உங்கள் சுயவிவரம் மற்றும் இலக்குகள் மீட்டமைக்கப்படுகின்றன...';

  @override
  String get authRestoreFailed => 'சேமித்த சுயவிவரத்தை இப்போது மீட்டமைக்க முடியவில்லை. அமைப்பைத் தொடரலாம் அல்லது அமைப்புகளில் மீண்டும் முயலலாம்.';

  @override
  String get settingsSectionAccountSync => 'கணக்கு & இலக்கு ஒத்திசைவு';

  @override
  String get accountSyncSignedOutSubtitle => 'உங்கள் சுயவிவரம், விருப்பங்கள் மற்றும் கற்றல் இலக்குகளை சாதனங்களில் ஒத்திசைக்க உள்நுழையவும். கடவுச்சொற்கள் மற்றும் AI விசைகள் ஒருபோதும் பதிவேற்றப்படாது.';

  @override
  String get accountSyncSignInWithEmail => 'மின்னஞ்சல் மூலம் உள்நுழைக';

  @override
  String accountSyncSignedInAs(String email) {
    return '$email ஆக உள்நுழைந்துள்ளது';
  }

  @override
  String get accountSyncSyncing => 'சுயவிவரம் மற்றும் இலக்குகள் ஒத்திசைக்கப்படுகின்றன...';

  @override
  String get accountSyncPending => 'ஒத்திசைக்க காத்திருக்கும் மாற்றங்கள்';

  @override
  String accountSyncLastSynced(String time) {
    return 'கடைசி ஒத்திசைவு: $time';
  }

  @override
  String get accountSyncNotSyncedYet => 'இன்னும் ஒத்திசைக்கப்படவில்லை';

  @override
  String get accountSyncNowButton => 'இப்போது ஒத்திசை';

  @override
  String get accountSyncSuccess => 'சுயவிவரம் மற்றும் இலக்குகள் உங்கள் கணக்குடன் ஒத்திசைக்கப்பட்டன.';

  @override
  String get accountSyncFailedQueued => 'இப்போது ஆஃப்லைன் அல்லது கிடைக்கவில்லை. மாற்றங்கள் உள்ளூரில் சேமிக்கப்பட்டு தானாக ஒத்திசைக்க வரிசைப்படுத்தப்பட்டுள்ளன.';

  @override
  String get accountSyncRemoteFoundTitle => 'கிளவுட் சுயவிவரம் கிடைத்தது';

  @override
  String accountSyncRemoteFoundBody(String summary) {
    return 'இந்தக் கணக்கில் சேமித்த சுயவிவரம் மற்றும் இலக்குகள் கிடைத்தன ($summary). இந்தச் சாதனத்தில் மீட்டமைக்கவா அல்லது உள்ளூர் இலக்குகளை வைத்திருக்கவா?';
  }

  @override
  String get accountSyncRestoreButton => 'கிளவுடில் இருந்து மீட்டமை';

  @override
  String get accountSyncKeepLocalButton => 'இந்தச் சாதனத்தை வைத்திரு';

  @override
  String get accountSyncRestoredSuccess => 'உங்கள் கணக்கிலிருந்து சுயவிவரம் மற்றும் இலக்குகள் மீட்டமைக்கப்பட்டன.';

  @override
  String get accountDeleteButton => 'கணக்கு & கிளவுட் தரவை நீக்கு';

  @override
  String get accountDeleteConfirmTitle => 'கணக்கு & கிளவுட் தரவை நீக்கவா?';

  @override
  String get accountDeleteConfirmBody => 'இது உங்கள் கிளவுட் சுயவிவரம், ஒத்திசைக்கப்பட்ட இலக்குகள், காப்புப்பிரதி மெட்டாடேட்டா மற்றும் உள்நுழைவு கணக்கை நிரந்தரமாக நீக்கும். செயலியை மீட்டமைக்கும் வரை உள்ளூர் கற்றல் தரவு இந்தச் சாதனத்தில் இருக்கும்.';

  @override
  String get accountDeleteConfirmButton => 'கணக்கை நீக்கு';

  @override
  String get accountDeleteSuccess => 'கணக்கு மற்றும் கிளவுட் தரவு நீக்கப்பட்டன.';

  @override
  String accountDeleteFailed(String error) {
    return 'கணக்கை நீக்க முடியவில்லை: $error';
  }

  @override
  String get accountDeleteRecentLoginTitle => 'சமீபத்திய உள்நுழைவு தேவை';

  @override
  String get accountDeleteRecentLoginBody => 'பாதுகாப்பிற்காக, கணக்கை நீக்கும் முன் வெளியேறி மீண்டும் உள்நுழையவும்.';

  @override
  String get accountDeleteSignOutRetry => 'மீண்டும் அங்கீகரிக்க வெளியேறு';

  @override
  String get youConceptMapTitle => 'Concept Mastery Map';

  @override
  String get youConceptMapSubtitle => 'Explore mastered, developing, and weak topics locally';
}
