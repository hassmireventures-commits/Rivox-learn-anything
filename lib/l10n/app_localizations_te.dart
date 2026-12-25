// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Telugu (`te`).
class AppLocalizationsTe extends AppLocalizations {
  AppLocalizationsTe([String locale = 'te']) : super(locale);

  @override
  String get appName => 'Rivox';

  @override
  String get organizationName => 'Hassmire Ventures';

  @override
  String get organizationTagline => 'The AI App for Learning Anything';

  @override
  String splashByOrganization(String organizationName) {
    return 'by $organizationName';
  }

  @override
  String get navHome => 'Home';

  @override
  String get navAsk => 'Ask';

  @override
  String get navLearn => 'Learn';

  @override
  String get navPlay => 'Play';

  @override
  String get navYou => 'You';

  @override
  String get navHistory => 'History';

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
  String get settingsTooltip => 'Settings';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonSave => 'Save';

  @override
  String get commonClear => 'Clear';

  @override
  String get commonReset => 'Reset';

  @override
  String get commonDismiss => 'Dismiss';

  @override
  String get commonEdit => 'Edit';

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonRequired => 'Required';

  @override
  String get commonNone => 'none';

  @override
  String get commonOff => 'Off';

  @override
  String get commonGoHome => 'Go Home';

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
  String get authOnboardSubtitle => 'మీ ప్రొఫైల్ మరియు అభ్యాస లక్ష్యాలను బ్యాకప్ చేసి పరికరాలలో సింక్ చేయండి. మీరు దీన్ని దాటవేసి ఎప్పుడైనా సెట్టింగ్స్ నుండి సైన్ ఇన్ చేయవచ్చు.';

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
  String get welcomeTitle => 'Welcome to Rivox';

  @override
  String get welcomeSubtitle => 'Tell us a little so we can personalize your journey.';

  @override
  String get welcomeNameLabel => 'Your name';

  @override
  String get welcomeNameValidation => 'Please enter your name';

  @override
  String get welcomeGoalsLabel => 'Goals (comma separated)';

  @override
  String get welcomeGoalsHint => 'Flutter, Biology, AWS';

  @override
  String welcomeDailyMinutes(int minutes) {
    return 'Daily minutes: $minutes';
  }

  @override
  String welcomeMinutesShort(int minutes) {
    return '$minutes min';
  }

  @override
  String get welcomePreferredLanguage => 'Preferred language';

  @override
  String get welcomeStartButton => 'Start learning';

  @override
  String get greetingMorning => 'Good morning';

  @override
  String get greetingAfternoon => 'Good afternoon';

  @override
  String get greetingEvening => 'Good evening';

  @override
  String dashboardGreeting(String greeting, String name) {
    return '$greeting, $name';
  }

  @override
  String get dashboardLearnerFallback => 'learner';

  @override
  String get dashboardAddProviderPrompt => 'Add an AI provider to unlock generation';

  @override
  String get dashboardChatIntroTitle => 'Meet your AI study chat';

  @override
  String get dashboardChatIntroBody => 'Ask questions about your library, quizzes, or progress. Find it on Home, Learn, and History.';

  @override
  String get dashboardChatIntroAction => 'Try it';

  @override
  String dashboardApiLimitBanner(int minutes, int seconds) {
    return 'API limit active Â· retry in ${minutes}m ${seconds}s';
  }

  @override
  String get dashboardLearningPulse => 'Learning pulse';

  @override
  String dashboardSuggestedTopic(String topic) {
    return 'Suggested: $topic';
  }

  @override
  String get dashboardContinueLearn => 'Continue on Learn';

  @override
  String get dashboardFocusAreaReason => 'Focus area from your recent quizzes';

  @override
  String get dashboardAiUsageToday => 'AI usage today';

  @override
  String get dashboardUsageEmpty => 'Usage appears after your first AI generation.';

  @override
  String dashboardProviderUsage(int count, int latency) {
    return '$count calls Â· last ${latency}ms';
  }

  @override
  String dashboardSystemHealth(String errorRate, String latency) {
    return 'System health Â· errors $errorRate% Â· latency ${latency}ms';
  }

  @override
  String get dashboardRecentQuizActivity => 'Recent quiz activity';

  @override
  String get dashboardNoQuizzesYet => 'No quizzes yet';

  @override
  String dashboardRecentQuizRow(String difficulty, String score, String date) {
    return '$difficulty | $score | $date';
  }

  @override
  String get dashboardSeeAllHistory => 'See all history';

  @override
  String get dashboardWeeklyActivity => 'Weekly activity';

  @override
  String get dashboardActivityTrend => 'Activity trend';

  @override
  String get dashboardRefreshInsights => 'Refresh insights';

  @override
  String get dashboardNewQuiz => 'New quiz';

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
  String get statQuizzes => 'Quizzes';

  @override
  String get statAccuracy => 'Accuracy';

  @override
  String get statStreak => 'Streak';

  @override
  String statStreakDays(int days) {
    return '${days}d';
  }

  @override
  String get statTopics => 'Topics';

  @override
  String get learnFinishCurrentPathFirst => 'Finish your current path before starting a new one';

  @override
  String get learnYourLearningPath => 'Your learning path';

  @override
  String get learnJourneyTitle => 'Your learning journey';

  @override
  String get learnContinuePath => 'Continue your path';

  @override
  String learnPathProgress(String title, int current, int total) {
    return '$title Â· $current/$total modules';
  }

  @override
  String get learnGeneratePath => 'Generate my learning path';

  @override
  String learnTopicLabel(String topic) {
    return 'Topic: $topic';
  }

  @override
  String get learnContinueLearning => 'Continue learning';

  @override
  String get learnPriorityTopics => 'Priority topics';

  @override
  String get learnNoPriorityTopics => 'No priority topics yet';

  @override
  String get learnGenerateFirstPath => 'Generate your first path';

  @override
  String get learnNeedsAttentionReason => 'Needs attention based on mastery';

  @override
  String get learnLearningPaths => 'Learning paths';

  @override
  String get learnPathsEmpty => 'Generate a path to see modules with videos and docs.';

  @override
  String learnModulesProgress(int current, int total) {
    return '$current/$total modules';
  }

  @override
  String get learnPracticeFallback => 'Practice';

  @override
  String get studyPathGenerateFirst => 'Generate a learning path first';

  @override
  String get pathNotFound => 'Path not found';

  @override
  String pathProgressHeader(int current, int total, String source) {
    return 'Progress $current/$total';
  }

  @override
  String pathModuleSubtitle(String difficulty, int minutes, String status) {
    return '$difficulty Â· $minutes min Â· $status';
  }

  @override
  String get pathStatusCompleted => 'Completed';

  @override
  String get pathStatusUpNext => 'Up next';

  @override
  String get pathStatusUpcoming => 'Upcoming';

  @override
  String get pathPracticeModuleQuiz => 'Practice module quiz';

  @override
  String get pathVideoUnavailable => 'Video unavailable in app';

  @override
  String get pathVideoSearchSubtitle => 'Watch a tutorial video for this module';

  @override
  String get pathVideoSearchButton => 'Search on YouTube';

  @override
  String get pathWatchOnYouTube => 'Watch on YouTube';

  @override
  String get multiplayerTitle => 'Multiplayer';

  @override
  String get multiplayerHostTitle => 'Host a Quiz';

  @override
  String get multiplayerHostSubtitle => 'Generate with your API key and invite friends';

  @override
  String get multiplayerJoinTitle => 'Join a Room';

  @override
  String get multiplayerJoinSubtitle => 'Enter a room ID or scan a QR code';

  @override
  String get multiplayerHostDefaultName => 'Host';

  @override
  String get multiplayerCreateRoomFailed => 'Failed to create room. Check Firebase configuration.';

  @override
  String get multiplayerStartQuizFailed => 'Could not start quiz.';

  @override
  String get multiplayerHostRoomTitle => 'Host Room';

  @override
  String get multiplayerUnableToCreateRoom => 'Unable to create room';

  @override
  String multiplayerShareRoomText(String roomId) {
    return 'Join my AI Quiz room!\nRoom ID: $roomId\nOpen the app and join with this code.\nDeep link: aiquiz://join/$roomId';
  }

  @override
  String get multiplayerRoomReadyTitle => 'Room Ready';

  @override
  String get multiplayerRoomIdCopied => 'Room ID copied';

  @override
  String get multiplayerCopyRoomId => 'Copy Room ID';

  @override
  String multiplayerPlayersCount(int count) {
    return 'Players ($count)';
  }

  @override
  String get multiplayerHostBadge => 'Host';

  @override
  String get multiplayerStartQuiz => 'Start Quiz';

  @override
  String get multiplayerShareRoom => 'Share Room';

  @override
  String get multiplayerEnterRoomId => 'Enter a room ID';

  @override
  String get multiplayerPlayerDefaultName => 'Player';

  @override
  String get multiplayerJoinFailed => 'Could not join room. Check the ID and Firebase setup.';

  @override
  String get multiplayerJoinRoomTitle => 'Join Room';

  @override
  String get multiplayerRoomIdLabel => 'Room ID';

  @override
  String get multiplayerRoomIdHint => 'ABC123';

  @override
  String get multiplayerJoinButton => 'Join';

  @override
  String get multiplayerHideScanner => 'Hide scanner';

  @override
  String get multiplayerScanQrCode => 'Scan QR code';

  @override
  String multiplayerQuestionProgress(String topic, int current, int total) {
    return '$topic Â· $current/$total';
  }

  @override
  String multiplayerTimerSeconds(int seconds) {
    return '$seconds s';
  }

  @override
  String get multiplayerSubmitAnswer => 'Submit Answer';

  @override
  String multiplayerPlayerScore(String name, int score) {
    return '$name: $score';
  }

  @override
  String multiplayerRoomTitle(String roomId) {
    return 'Room $roomId';
  }

  @override
  String get multiplayerWaitingForHost => 'Waiting for host to start...';

  @override
  String get multiplayerLeaderboardTitle => 'Leaderboard';

  @override
  String get multiplayerFinalScores => 'Final Scores';

  @override
  String get multiplayerRankPrefix => '#';

  @override
  String multiplayerShareResultsText(String topic, String results) {
    return 'AI Quiz results for $topic\n$results';
  }

  @override
  String get multiplayerShareResults => 'Share Results';

  @override
  String get historyClearTitle => 'Clear history?';

  @override
  String get historyClearMessage => 'This permanently deletes all quiz history.';

  @override
  String get historyClearAllTooltip => 'Clear all';

  @override
  String get historySearchHint => 'Search topics';

  @override
  String get historyEmpty => 'No quizzes found';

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
    return '$difficulty Â· $correct/$total Â· $date';
  }

  @override
  String get difficultyAll => 'All';

  @override
  String get difficultyEasy => 'Easy';

  @override
  String get difficultyMedium => 'Medium';

  @override
  String get difficultyHard => 'Hard';

  @override
  String get difficultyExpert => 'Expert';

  @override
  String get quizNotFound => 'Quiz not found';

  @override
  String quizQuestionProgress(int current, int total) {
    return 'Question $current/$total';
  }

  @override
  String quizOptionSemanticLabel(int index, String text) {
    return 'Option $index: $text';
  }

  @override
  String get quizOpenAnswerLabel => 'Your written answer';

  @override
  String get quizSubmit => 'Submit';

  @override
  String get quizPrevious => 'Previous';

  @override
  String get quizFinish => 'Finish';

  @override
  String get quizSubmitFailed => 'Could not submit quiz. Please try again.';

  @override
  String get quizModuleNotAdvanced => 'Score at least 60% to unlock the next module.';

  @override
  String get quizNext => 'Next';

  @override
  String get createQuizTopicRequired => 'Enter a topic to generate a quiz.';

  @override
  String get createQuizNoProvider => 'Add an AI provider in Settings first.';

  @override
  String get createQuizMissingApiKey => 'API key missing for the default provider.';

  @override
  String get createQuizGenerateFailed => 'Failed to generate quiz. Please try again.';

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
  String get createQuizHostTitle => 'Host Multiplayer Quiz';

  @override
  String get createQuizTitle => 'Create Quiz';

  @override
  String get createQuizTopicLabel => 'Topic';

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
    return 'Questions: $count';
  }

  @override
  String get createQuizDifficulty => 'Difficulty';

  @override
  String get createQuizQuestionType => 'Question Type';

  @override
  String get questionTypeMcq => 'MCQ';

  @override
  String get questionTypeTrueFalse => 'True / False';

  @override
  String get questionTypeFillBlank => 'Fill in Blank';

  @override
  String get questionTypeMixed => 'Mixed';

  @override
  String get createQuizTimer => 'Timer';

  @override
  String createQuizTimerOn(int seconds, int count, int total) {
    return '${total}s for the whole quiz (${seconds}s × $count questions)';
  }

  @override
  String createQuizTimerOption(int value) {
    return '$value sec';
  }

  @override
  String get createQuizRandomizeQuestions => 'Randomize Questions';

  @override
  String get createQuizRandomizeOptions => 'Randomize Options';

  @override
  String get createQuizGenerateExplanations => 'Generate Explanations';

  @override
  String get createQuizLanguage => 'Language';

  @override
  String get createQuizLivePreview => 'Live Preview';

  @override
  String createQuizPreviewEmpty(int count, String difficulty) {
    return 'Topic Â· $count questions Â· $difficulty';
  }

  @override
  String createQuizPreviewFilled(String topic, int count, String difficulty) {
    return '$topic Â· $count questions Â· $difficulty';
  }

  @override
  String createQuizPreviewDetails(String type, String timer, String language) {
    return '$type Â· $timer Â· $language';
  }

  @override
  String get createQuizNoTimer => 'No timer';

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
  String get createQuizGenerateButton => 'Generate Quiz';

  @override
  String resultsShareText(int correct, int total, String accuracy, String topic) {
    return 'I scored $correct/$total ($accuracy%) on \"$topic\" in Rivox!';
  }

  @override
  String get resultsShareChallengeCta => 'Try this quiz and beat me! Open the link below to start a Quick Quiz with the same topic.';

  @override
  String get resultsShareGetApp => 'Get Rivox:';

  @override
  String get resultsNotFound => 'Results not found';

  @override
  String get resultsTitle => 'Results';

  @override
  String resultsAccuracyDisplay(String accuracy) {
    return '$accuracy%';
  }

  @override
  String resultsMeta(String difficulty, int count) {
    return '$difficulty Â· $count questions';
  }

  @override
  String get resultsCorrect => 'Correct';

  @override
  String get resultsWrong => 'Wrong';

  @override
  String get resultsTime => 'Time';

  @override
  String resultsTimeFormat(int minutes, int seconds) {
    return '${minutes}m ${seconds}s';
  }

  @override
  String get resultsExplanations => 'Explanations';

  @override
  String resultsQuestionTitle(int number, String question) {
    return 'Q$number. $question';
  }

  @override
  String resultsYourAnswer(String answer) {
    return 'Your answer: $answer';
  }

  @override
  String get resultsNoAnswer => 'Not answered';

  @override
  String resultsCorrectAnswer(String answer) {
    return 'Correct: $answer';
  }

  @override
  String get resultsGenerateNewQuiz => 'Generate New Quiz';

  @override
  String get resultsShareScore => 'Share Score';

  @override
  String get settingsLearnerFallback => 'Learner';

  @override
  String get settingsTapToRename => 'Tap to rename';

  @override
  String get settingsAiProviders => 'AI Providers';

  @override
  String get settingsNoProviders => 'No providers configured';

  @override
  String settingsProvidersSummary(int count, String name) {
    return '$count saved Â· default: $name';
  }

  @override
  String get settingsSupportTitle => 'Support Rivox';

  @override
  String get settingsSupportSubtitle => 'Watch an ad, donate, or send feedback';

  @override
  String get settingsThanksForSupport => 'Rivoxకు మద్దతు ఇచ్చినందుకు ధన్యవాదాలు!';

  @override
  String get settingsLoadingAd => 'ప్రకటన లోడ్ అవుతోంది...';

  @override
  String get settingsWatchAdToSupport => 'మద్దతు కోసం ప్రకటన చూడండి';

  @override
  String get settingsHelpImproveTitle => 'Help improve Rivox';

  @override
  String get settingsHelpImproveSubtitle => 'Share anonymized learning signals only';

  @override
  String get settingsAppearance => 'Appearance';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsLanguageSubtitle => 'App interface and AI content language';

  @override
  String get languageChangeConfirmTitle => 'Change language?';

  @override
  String languageChangeConfirmBody(String language) {
    return 'Switch the app interface to $language?';
  }

  @override
  String get languageChangeConfirmAction => 'Change';

  @override
  String get languageFontDownloadTitle => 'ఫాంట్‌లు డౌన్‌లోడ్ చేయాలా?';

  @override
  String get languageFontDownloadBody => 'ఈ భాషకు టెక్స్ట్ స్పష్టంగా కనిపించడానికి అదనపు ఫాంట్‌లు కావాలి (కొన్ని MB). ఇప్పుడు డౌన్‌లోడ్ చేయాలా?';

  @override
  String get languageFontDownloadAction => 'డౌన్‌లోడ్';

  @override
  String get languageFontDownloadFailed => 'ఫాంట్‌లు డౌన్‌లోడ్ కాలేదు. కనెక్షన్ తనిఖీ చేసి మళ్లీ ప్రయత్నించండి.';

  @override
  String get languageFontDownloadSuccess => 'ఈ భాషకు ఫాంట్‌లు సిద్ధం.';

  @override
  String get languageFontDownloadProgress => 'ఫాంట్‌లు డౌన్‌లోడ్ అవుతున్నాయి...';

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
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get settingsExportData => 'Export Data';

  @override
  String get settingsExportSubtitle => 'Backup quizzes and stats (no API keys)';

  @override
  String get settingsImportData => 'Import Data';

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
  String get settingsResetApplication => 'Reset Application';

  @override
  String get settingsAbout => 'About';

  @override
  String settingsAboutVersion(String appName, String version) {
    return '$appName v$version';
  }

  @override
  String get settingsPrivacyPolicy => 'Privacy Policy';

  @override
  String get settingsTerms => 'Terms';

  @override
  String get settingsRenameTitle => 'Rename';

  @override
  String get settingsNameLabel => 'Name';

  @override
  String get settingsBackupShareText => 'AI Quiz backup';

  @override
  String settingsExportFailed(String error) {
    return 'Export failed: $error';
  }

  @override
  String get settingsImportComplete => 'Import complete. Re-add API keys in AI Providers.';

  @override
  String settingsImportFailed(String error) {
    return 'Import failed: $error';
  }

  @override
  String get settingsResetTitle => 'Reset Application?';

  @override
  String get settingsResetMessage => 'This deletes all local data and API keys. This cannot be undone.';

  @override
  String get providersTitle => 'AI Providers';

  @override
  String get providersAddButton => 'Add Provider';

  @override
  String get providersEmptyState => 'Add your first AI provider.\nYour API key stays on this device.';

  @override
  String get providersDefaultBadge => 'Default';

  @override
  String get providersSetDefault => 'Set Default';

  @override
  String get providersAddTitle => 'Add Provider';

  @override
  String get providersEditTitle => 'Edit Provider';

  @override
  String get providersProviderLabel => 'Provider';

  @override
  String get providersDisplayName => 'Display name';

  @override
  String get providersApiKey => 'API Key';

  @override
  String get providersApiKeyOptional => 'API Key (leave blank to keep)';

  @override
  String get providersApiKeyRequired => 'API key is required';

  @override
  String get providersBaseUrl => 'Base URL';

  @override
  String get providersBaseUrlHint => 'Optional override';

  @override
  String get providersBaseUrlRequired => 'Base URL required for custom providers';

  @override
  String get providersDefaultModel => 'Default model';

  @override
  String get providersSaveButton => 'Save Provider';

  @override
  String get providersSavedSnackbar => 'Provider saved on this device';

  @override
  String providersSaveFailed(String error) {
    return 'Could not save provider: $error';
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
  String get supportAdNotReady => 'Ad not ready yet. Try again in a moment.';

  @override
  String supportThanksReward(int amount, String type) {
    return 'Thanks for your support! (+$amount $type)';
  }

  @override
  String get supportTitle => 'Support';

  @override
  String get supportHeadline => 'Help keep Rivox free';

  @override
  String get supportSubheadline => 'No forced ads. Support only if you want to.';

  @override
  String get supportWatchVideoTitle => 'స్పాన్సర్డ్ వీడియో చూడండి';

  @override
  String get supportLoadingAd => 'ప్రకటన లోడ్ అవుతోంది...';

  @override
  String get supportAdReady => 'వీడియో ప్రకటన సిద్ధం - చూడటానికి నొక్కండి';

  @override
  String get supportAdUnavailable => 'ప్రకటన లోడ్ అవుతోంది... కొద్దిసేపటి తర్వాత మళ్లీ ప్రయత్నించండి';

  @override
  String get supportDonateTitle => 'Donate';

  @override
  String get supportDonateSubtitle => 'Buy me a coffee';

  @override
  String get supportRateTitle => 'Rate App';

  @override
  String get supportRateSubtitle => 'Share your feedback on the Play Store';

  @override
  String get supportPlayStoreUnavailable => 'Play Store listing will be available after release.';

  @override
  String get supportShareTitle => 'Share App';

  @override
  String get supportShareSubtitle => 'Tell a friend';

  @override
  String get supportShareText => 'Check out Rivox - adaptive learning with your own AI keys!';

  @override
  String get supportReportBugTitle => 'Report Bug';

  @override
  String get supportReportBugSubtitle => 'Help us improve';

  @override
  String get supportBugEmailSubject => 'AI Quiz Bug Report';

  @override
  String get supportBugEmailBody => 'Describe the bug:\n\n';

  @override
  String get supportFeatureRequestTitle => 'Request Feature';

  @override
  String get supportFeatureRequestSubtitle => 'We read every idea';

  @override
  String get supportFeatureEmailSubject => 'AI Quiz Feature Request';

  @override
  String get supportFeatureEmailBody => 'Feature idea:\n\n';

  @override
  String get supportFaqTitle => 'FAQ';

  @override
  String get supportFaqApiKeyQuestion => 'Where is my API key stored?';

  @override
  String get supportFaqApiKeyAnswer => 'Only on your device using encrypted secure storage. Keys are never uploaded.';

  @override
  String get supportFaqAccountQuestion => 'Do I need an account?';

  @override
  String get supportFaqAccountAnswer => 'No. Solo quizzes work fully offline after generation. Multiplayer only needs a room ID.';

  @override
  String get supportFaqAdsQuestion => 'Are there forced ads?';

  @override
  String get supportFaqAdsAnswer => 'నిర్బంధ ఫుల్-స్క్రీన్ ప్రకటనలు లేవు. క్విజ్ ఫలితాలపై చిన్న బ్యానర్ కనిపించవచ్చు. సెట్టింగ్‌లు లేదా సపోర్ట్ నుండి మీరు ఐచ్ఛికంగా ప్రకటన చూడవచ్చు.';

  @override
  String get supportFaqProvidersQuestion => 'Which AI providers work?';

  @override
  String get supportFaqProvidersAnswer => 'OpenAI, Gemini, Claude, Grok, DeepSeek, OpenRouter, and any OpenAI-compatible endpoint.';

  @override
  String get apiLimitBarrierLabel => 'API limit';

  @override
  String get apiLimitTitle => 'API limit reached';

  @override
  String apiLimitTryAgainIn(String duration) {
    return 'Try again in $duration';
  }

  @override
  String get apiLimitTryAgainNow => 'You can try again now';

  @override
  String durationMinutesSeconds(int minutes, int seconds) {
    return '${minutes}m ${seconds}s';
  }

  @override
  String durationSecondsOnly(int seconds) {
    return '${seconds}s';
  }

  @override
  String get apiLimitAddProvider => 'Add another provider';

  @override
  String get apiLimitUseFallback => 'Use fallback provider';

  @override
  String get generationQuizConnecting => 'Connecting to your AI tutor...';

  @override
  String get generationQuizReadingPattern => 'Reading your learning pattern...';

  @override
  String get generationQuizCrafting => 'Crafting questions just for you...';

  @override
  String get generationQuizPolishing => 'Polishing explanations...';

  @override
  String get generationQuizChecking => 'Double-checking facts...';

  @override
  String get generationQuizAlmostReady => 'Almost ready - hang tight!';

  @override
  String get generationPathMapping => 'Mapping your learning journey...';

  @override
  String get generationPathScanningDocs => 'Scanning official documentation...';

  @override
  String get generationPathCurating => 'Curating trusted resources...';

  @override
  String get generationPathFindingVideos => 'Finding the best video lessons...';

  @override
  String get generationPathSequencing => 'Sequencing modules for you...';

  @override
  String get generationPathBuilding => 'Building your personalized path...';

  @override
  String routerPageNotFound(String uri) {
    return 'Page not found: $uri';
  }

  @override
  String get quizKindQuick => 'Quick Quiz';

  @override
  String get quizKindModule => 'Module Quiz';

  @override
  String get quizKindMultiplayer => 'Multiplayer';

  @override
  String get quizKindMock => 'Mock exam';

  @override
  String get quizKindInterview => 'Interview drill';

  @override
  String get quizKindDaily => 'Quiz of the day';

  @override
  String get historyFilterAll => 'All';

  @override
  String historyEmptyFiltered(String kind) {
    return 'No $kind quizzes yet';
  }

  @override
  String get historyEmptyCta => 'Start a quiz';

  @override
  String get createQuizQuickSubtitle => 'Ad-hoc practice on any topic - not tied to your learning path.';

  @override
  String get pathModuleQuiz => 'Module quiz';

  @override
  String get pathModuleLocked => 'Complete the previous module first';

  @override
  String get resultsNewQuickQuiz => 'New Quick Quiz';

  @override
  String get resultsNextModule => 'Next module';

  @override
  String get resultsRetryModuleQuiz => 'Retry module quiz';

  @override
  String get resultsReviewPath => 'Review path';

  @override
  String get resultsBackToModuleStudy => 'Back to module study';

  @override
  String get learnYourPathSection => 'Your path';

  @override
  String get learnQuickPracticeSection => 'Quick practice';

  @override
  String get resourceOpenInBrowser => 'Open in browser';

  @override
  String get resourceBlocked => 'This resource cannot be opened in the app.';

  @override
  String dashboardProviderUsageDetailed(int count, int tokens, int latency) {
    return '$count calls | $tokens tokens | last ${latency}ms';
  }

  @override
  String get dashboardChartsTitle => 'Learning insights';

  @override
  String get dashboardTopicBreakdown => 'Topics';

  @override
  String get dashboardDifficultyMix => 'Difficulty mix';

  @override
  String get dashboardDailyStudyGoal => 'Today\'s study goal';

  @override
  String dashboardDailyStudyProgress(int today, int goal) {
    return 'Today: $today / $goal min';
  }

  @override
  String get dashboardNoChartData => 'Complete a quiz to see charts';

  @override
  String get settingsResetChoose => 'Choose what to reset. Both options cannot be undone.';

  @override
  String get settingsResetLearningOnly => 'Clear learning data';

  @override
  String get settingsResetFull => 'Full reset';

  @override
  String get settingsResetting => 'Resetting your data...';

  @override
  String get settingsDailyGoalTitle => 'Daily study goal';

  @override
  String settingsDailyGoalMinutes(int minutes) {
    return 'Goal: $minutes minutes per day';
  }

  @override
  String get settingsDailyReminder => 'Daily reminder';

  @override
  String settingsDailyReminderTime(int hour, int minute) {
    return 'Reminder at $hour:$minute';
  }

  @override
  String get settingsChangeReminderTime => 'Change reminder time';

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
  String get settingsPaletteTitle => 'రంగుల పాలెట్';

  @override
  String get settingsPaletteHint => 'లైట్ మరియు డార్క్ మోడ్‌లలో యాప్ రంగులను మారుస్తుంది.';

  @override
  String get paletteIndigo => 'ఇండిగో';

  @override
  String get paletteBlue => 'నీలం';

  @override
  String get paletteSky => 'ఆకాశ నీలం';

  @override
  String get paletteViolet => 'వయోలెట్';

  @override
  String get paletteFuchsia => 'ఫుషియా';

  @override
  String get paletteTeal => 'టీల్';

  @override
  String get paletteGraphite => 'గ్రాఫైట్';

  @override
  String get homeNotifications => 'నోటిఫికేషన్లు';

  @override
  String get homeOpenPath => 'మీ లెర్నింగ్ పాత్ తెరవండి';

  @override
  String get homeViewAll => 'అన్నీ చూడండి';

  @override
  String get commonUndo => 'రద్దు చేయి';

  @override
  String get errorShowDetails => 'వివరాలు చూపు';

  @override
  String get errorHideDetails => 'వివరాలు దాచు';

  @override
  String get errorNoInternet => 'ఇంటర్నెట్ కనెక్షన్ లేదు. మీ నెట్‌వర్క్‌ను తనిఖీ చేసి మళ్లీ ప్రయత్నించండి.';

  @override
  String get errorRateLimit => 'అభ్యర్థన పరిమితికి చేరుకుంది. కాసేపు ఆగి మళ్లీ ప్రయత్నించండి.';

  @override
  String get errorTimeout => 'ఈ అభ్యర్థన గడువు ముగిసింది. దయచేసి మళ్లీ ప్రయత్నించండి.';

  @override
  String get errorStorage => 'స్థానిక డేటాను చదవడం లేదా సేవ్ చేయడం సాధ్యం కాలేదు. మళ్లీ ప్రయత్నించండి.';

  @override
  String get offlineBannerMessage => 'మీరు ఆఫ్‌లైన్‌లో ఉన్నట్లు కనిపిస్తోంది. కొన్ని ఫీచర్లకు ఇంటర్నెట్ అవసరం.';

  @override
  String get quizPlayExitTooltip => 'క్విజ్ నుండి నిష్క్రమించు';

  @override
  String get quizPlayExitConfirmTitle => 'క్విజ్ వదిలి వెళ్లాలా?';

  @override
  String get quizPlayExitConfirmBody => 'ఈ సెషన్‌లోని మీ సమాధానాలు పోతాయి.';

  @override
  String get quizPlayExitLeave => 'వదిలి వెళ్లు';

  @override
  String get quizPlaySubmitConfirmTitle => 'క్విజ్ సమర్పించాలా?';

  @override
  String quizPlaySubmitUnanswered(int count) {
    return 'మీకు ఇంకా $count సమాధానం లేని ప్రశ్నలు ఉన్నాయి. అయినా సమర్పించాలా?';
  }

  @override
  String get quizPlayTimerUrgent => 'సమయం తక్కువగా ఉంది';

  @override
  String get onboardingSaveFailedTitle => 'సెటప్ పూర్తి చేయలేకపోయాము';

  @override
  String get onboardingSaveFailedBody => 'మీ ప్రాధాన్యతలను ఇప్పుడు సేవ్ చేయలేకపోయాము. దయచేసి మళ్లీ ప్రయత్నించండి.';

  @override
  String get settingsGoalSwitchFailed => 'లక్ష్యాన్ని మార్చలేకపోయాము. మీ ప్రస్తుత లక్ష్యం అలాగే ఉంచబడింది.';

  @override
  String get settingsResetFailed => 'యాప్ డేటాను రీసెట్ చేయలేకపోయాము. దయచేసి మళ్లీ ప్రయత్నించండి.';

  @override
  String get examMockUnitsHelper => 'మాక్ పరీక్షను ప్రారంభించడానికి పైన కనీసం ఒక యూనిట్‌ను ఎంచుకోండి.';

  @override
  String get historyDeleteSuccess => 'క్విజ్ తొలగించబడింది';

  @override
  String get librarySourceDeleteTitle => 'మూలాన్ని తీసివేయాలా?';

  @override
  String librarySourceDeleteBody(String title) {
    return '\"$title\" మరియు దాని ఇండెక్స్ చేసిన నోట్లను మీ లైబ్రరీ నుండి తీసివేయాలా?';
  }

  @override
  String get librarySourceDeleted => 'మూలం తీసివేయబడింది';

  @override
  String get skillDeleteConfirmTitle => 'నైపుణ్యాన్ని తీసివేయాలా?';

  @override
  String get skillDeleteSuccess => 'నైపుణ్యం తీసివేయబడింది';

  @override
  String get providerDeleteConfirmTitle => 'AI ప్రొవైడర్‌ను తొలగించాలా?';

  @override
  String providerDeleteConfirmBody(String name) {
    return '\"$name\" మరియు దాని సేవ్ చేసిన API కీని ఈ పరికరం నుండి తీసివేయాలా?';
  }

  @override
  String get settingsImportConfirmTitle => 'బ్యాకప్ డేటాను దిగుమతి చేయాలా?';

  @override
  String get settingsImportConfirmBody => 'ఇది మీ ప్రొఫైల్, సెట్టింగ్‌లు మరియు సంబంధిత క్విజ్ లేదా గణాంక డేటాను భర్తీ చేస్తుంది.';

  @override
  String get settingsImportConfirmButton => 'దిగుమతి చేయి';

  @override
  String get legalDocNotFound => 'పత్రం కనుగొనబడలేదు';

  @override
  String get flashcardsSessionCompleteTitle => 'సెషన్ పూర్తయింది';

  @override
  String flashcardsSessionCompleteBody(int count) {
    return 'మీరు ఈ సెషన్‌లో $count కార్డులను సమీక్షించారు.';
  }

  @override
  String get flashcardsBackToLearn => 'పాత్‌కు తిరిగి వెళ్లు';

  @override
  String get examPlanPrevWeek => 'మునుపటి వారం';

  @override
  String get examPlanNextWeek => 'తదుపరి వారం';

  @override
  String get commonShow => 'చూపు';

  @override
  String get commonHide => 'దాచు';

  @override
  String get pathModuleExpand => 'మాడ్యూల్ విస్తరించు';

  @override
  String get pathModuleCollapse => 'మాడ్యూల్ కుదించు';

  @override
  String get chatNewConversation => 'కొత్త సంభాషణ';

  @override
  String get chatNewConversationTitle => 'కొత్త సంభాషణ ప్రారంభించాలా?';

  @override
  String get chatNewConversationBody => 'ఇది ఈ స్క్రీన్ నుండి ప్రస్తుత చాట్ సందేశాలను క్లియర్ చేస్తుంది. మీ సేవ్ చేసిన క్విజ్‌లు మరియు లైబ్రరీ సురక్షితంగా ఉంటాయి.';

  @override
  String get chatMicUnavailableTitle => 'వాయిస్ ఇన్‌పుట్‌కు Whisper కీ అవసరం';

  @override
  String get chatMicUnavailableBody => 'వాయిస్ ఇన్‌పుట్ ఉపయోగించడానికి AI సెట్టింగ్‌లలో స్పీచ్-టు-టెక్స్ట్‌ను కాన్ఫిగర్ చేయండి.';

  @override
  String get chatMicPermissionTitle => 'మైక్రోఫోన్ అనుమతి అవసరం';

  @override
  String get chatMicPermissionBody => 'వాయిస్ సందేశాలను రికార్డ్ చేయడానికి మీ పరికర సెట్టింగ్‌లలో మైక్రోఫోన్ యాక్సెస్‌ను అనుమతించండి.';

  @override
  String get chatOpenSettings => 'సెట్టింగ్‌లు తెరువు';

  @override
  String get chatOpenAiSettings => 'AI సెట్టింగ్‌లు';

  @override
  String supportEmailCopied(String email) {
    return '$email క్లిప్‌బోర్డ్‌కు కాపీ చేయబడింది';
  }

  @override
  String get spokenPracticeOpen => 'మౌఖిక మరియు లిఖిత సాధన';

  @override
  String get splashLoadFailedTitle => 'మీ ప్రొఫైల్ లోడ్ కాలేదు';

  @override
  String get splashLoadFailedBody => 'మీ స్థానిక డేటాను తెరిచేటప్పుడు ఏదో తప్పు జరిగింది. దయచేసి మళ్లీ ప్రయత్నించండి.';

  @override
  String get resumeScreenerTitle => 'రెజ్యూమ్ స్క్రీనర్';

  @override
  String get resumeScreenerIntroTitle => 'కొత్త పాత్ర కోసం సిద్ధం కండి';

  @override
  String get resumeScreenerIntroBody => 'ఉచితం. మీ రెజ్యూమ్‌కు 10కి రేటింగ్ పొందండి, ATS తనిఖీ చేయించుకోండి మరియు మెరుగైన వెర్షన్‌ను పొందండి.';

  @override
  String get resumeScreenerRoleLabel => 'మీరు లక్ష్యంగా పెట్టుకున్న పాత్ర (ఐచ్ఛికం)';

  @override
  String get resumeScreenerRoleHint => 'ఉదాహరణకు: క్రెడిట్ అనలిస్ట్';

  @override
  String get resumeScreenerResumeLabel => 'మీ రెజ్యూమ్ (టెక్స్ట్ పేస్ట్ చేయండి)';

  @override
  String get resumeScreenerImportFile => 'ఫైల్ దిగుమతి చేయి';

  @override
  String get resumeScreenerClear => 'క్లియర్';

  @override
  String get resumeScreenerHideJd => 'ఉద్యోగ వివరణ దాచు';

  @override
  String get resumeScreenerAddJd => 'ఉద్యోగ వివరణ జోడించు (ఐచ్ఛికం)';

  @override
  String get resumeScreenerJdLabel => 'ఉద్యోగ వివరణ';

  @override
  String get resumeScreenerJdHelper => 'మీ రెజ్యూమ్‌తో పదాలను సరిపోల్చడానికి జాబ్ పోస్టింగ్‌ను పేస్ట్ చేయండి.';

  @override
  String get resumeScreenerReviewing => 'సమీక్షిస్తోంది...';

  @override
  String get resumeScreenerReviewButton => 'నా రెజ్యూమ్ సమీక్షించు';

  @override
  String get resumeScreenerReading => 'మీ రెజ్యూమ్ చదువుతోంది...';

  @override
  String resumeScreenerMinCharsHint(int count) {
    return 'మీ రెజ్యూమ్‌లో మరికొంత భాగాన్ని పేస్ట్ చేయండి: కనీసం $count అక్షరాలు అవసరం.';
  }

  @override
  String get resumeScreenerOfflineTitle => 'ఆఫ్‌లైన్ తనిఖీ';

  @override
  String get resumeScreenerOfflineBody => 'AI సమీక్ష అందుబాటులో లేదు, కాబట్టి ఈ స్కోరు కొలిచిన తనిఖీల నుండి మాత్రమే వచ్చింది. కంటెంట్ సమీక్ష కోసం ఆన్‌లైన్‌లో మళ్లీ అమలు చేయండి.';

  @override
  String get resumeScreenerHowItScores => 'స్కోరు వివరాలు';

  @override
  String get resumeScreenerWhatWorks => 'బాగున్నవి';

  @override
  String get resumeScreenerWhatToFix => 'సరిదిద్దాల్సినవి';

  @override
  String get resumeScreenerNothingToFix => 'సరిదిద్దడానికి ఏమీ లేదు.';

  @override
  String get resumeScreenerPriorityHigh => 'అధికం';

  @override
  String get resumeScreenerPriorityMedium => 'మధ్యస్థం';

  @override
  String get resumeScreenerPriorityLow => 'తక్కువ';

  @override
  String get resumeScreenerAtsCheck => 'ATS తనిఖీ';

  @override
  String get resumeScreenerAtsSubtitle => 'ప్రతిసారీ ఒకే విధంగా మీ టెక్స్ట్ నుండి కొలవబడింది.';

  @override
  String get resumeScreenerKeywords => 'పాత్ర నుండి కీలక పదాలు';

  @override
  String get resumeScreenerConclusion => 'ముగింపు';

  @override
  String get resumeScreenerDoTheseFirst => 'ముందుగా ఇవి చేయండి';

  @override
  String get resumeScreenerWriting => 'మీ రెజ్యూమ్ వ్రాస్తోంది...';

  @override
  String get resumeScreenerImproveButton => 'మెరుగైన రెజ్యూమ్ రూపొందించు';

  @override
  String get resumeScreenerImproveFailed => 'ఇప్పుడు మెరుగైన రెజ్యూమ్ వ్రాయలేకపోయాము. మళ్లీ ప్రయత్నించండి లేదా క్రింది టెంప్లేట్ ఉపయోగించండి.';

  @override
  String get resumeScreenerImprovedTitle => 'మీ మెరుగైన రెజ్యూమ్';

  @override
  String resumeScreenerAtsSingle(String score) {
    return 'ఈ వెర్షన్ ATS తనిఖీ: $score / 10.';
  }

  @override
  String resumeScreenerAtsCompare(String before, String after) {
    return 'ATS తనిఖీ: ముందు $before, ఇప్పుడు $after (10కి).';
  }

  @override
  String get resumeScreenerVerifyTitle => 'పంపే ముందు ప్రతి లైన్ తనిఖీ చేయండి';

  @override
  String get resumeScreenerVerifyBody => '[add number] ఉన్న చోట మీ అసలు సంఖ్యను చేర్చండి. నిజం కానిది ఏదీ ఉంచవద్దు. ఆపై కొత్త రేటింగ్ చూడటానికి మళ్లీ సమీక్షించండి.';

  @override
  String get resumeScreenerWhatChanged => 'ఏమి మారింది';

  @override
  String get resumeScreenerCopy => 'కాపీ';

  @override
  String get resumeScreenerShare => 'షేర్';

  @override
  String get resumeScreenerReviewVersion => 'ఈ వెర్షన్ సమీక్షించు';

  @override
  String get resumeScreenerTemplateTitle => 'సాధారణ ATS టెంప్లేట్';

  @override
  String get resumeScreenerShowTemplate => 'టెంప్లేట్ చూపు';

  @override
  String get resumeScreenerHideTemplate => 'టెంప్లేట్ దాచు';

  @override
  String get resumeScreenerTemplateSubtitle => 'ప్రతి ATS సరిగ్గా చదివే సింగిల్-కాలమ్ లేఅవుట్.';

  @override
  String get resumeScreenerCopyTemplate => 'టెంప్లేట్ కాపీ చేయి';

  @override
  String resumeScreenerCopied(String what) {
    return '$what కాపీ చేయబడింది';
  }

  @override
  String get resumeScreenerResumeLabelShort => 'రెజ్యూమ్';

  @override
  String get resumeScreenerTemplateLabelShort => 'టెంప్లేట్';

  @override
  String resumeScreenerScanPdfHint(String error) {
    return '$error. స్కాన్ చేసిన PDFలో చదవగల టెక్స్ట్ ఉండదు: బదులుగా టెక్స్ట్ పేస్ట్ చేయండి.';
  }

  @override
  String get authRestorePromptTitle => 'సేవ్ చేసిన ప్రొఫైల్ మరియు లక్ష్యాలు దొరికాయి';

  @override
  String authRestorePromptBody(String summary) {
    return 'మీ ఖాతాలో సేవ్ చేసిన ప్రొఫైల్ కనిపించింది ($summary). ఆపిన చోటు నుండి కొనసాగించడానికి ఇప్పుడే పునరుద్ధరించాలా?';
  }

  @override
  String authRestoreGoalSummary(String goal) {
    return 'లక్ష్యం: $goal';
  }

  @override
  String authRestoreNameSummary(String name) {
    return 'పేరు: $name';
  }

  @override
  String get authRestoreButton => 'ప్రొఫైల్ & లక్ష్యాలను పునరుద్ధరించు';

  @override
  String get authStartFreshButton => 'కొత్తగా ప్రారంభించు';

  @override
  String get authRestoringProgress => 'మీ ప్రొఫైల్ మరియు లక్ష్యాలు పునరుద్ధరించబడుతున్నాయి...';

  @override
  String get authRestoreFailed => 'సేవ్ చేసిన ప్రొఫైల్‌ను ఇప్పుడు పునరుద్ధరించలేకపోయాము. మీరు సెటప్ కొనసాగించవచ్చు లేదా సెట్టింగ్స్ నుండి మళ్లీ ప్రయత్నించవచ్చు.';

  @override
  String get settingsSectionAccountSync => 'ఖాతా & లక్ష్య సింక్';

  @override
  String get accountSyncSignedOutSubtitle => 'మీ ప్రొఫైల్, ప్రాధాన్యతలు మరియు అభ్యాస లక్ష్యాలను పరికరాలలో బ్యాకప్ చేసి సింక్ చేయడానికి సైన్ ఇన్ చేయండి. పాస్‌వర్డ్‌లు మరియు AI కీలు ఎప్పుడూ అప్‌లోడ్ చేయబడవు.';

  @override
  String get accountSyncSignInWithEmail => 'ఇమెయిల్‌తో సైన్ ఇన్ చేయండి';

  @override
  String accountSyncSignedInAs(String email) {
    return '$email గా సైన్ ఇన్ అయింది';
  }

  @override
  String get accountSyncSyncing => 'మీ ప్రొఫైల్ మరియు లక్ష్యాలు సింక్ అవుతున్నాయి...';

  @override
  String get accountSyncPending => 'సింక్ కోసం మార్పులు వేచి ఉన్నాయి';

  @override
  String accountSyncLastSynced(String time) {
    return 'చివరి సింక్: $time';
  }

  @override
  String get accountSyncNotSyncedYet => 'ఇంకా సింక్ కాలేదు';

  @override
  String get accountSyncNowButton => 'ఇప్పుడే సింక్ చేయి';

  @override
  String get accountSyncSuccess => 'ప్రొఫైల్ మరియు లక్ష్యాలు మీ ఖాతాకు సింక్ అయ్యాయి.';

  @override
  String get accountSyncFailedQueued => 'ప్రస్తుతం ఆఫ్‌లైన్‌లో లేదా అందుబాటులో లేదు. మార్పులు స్థానికంగా సేవ్ చేయబడి ఆటోమేటిక్ సింక్ కోసం క్యూలో ఉంచబడ్డాయి.';

  @override
  String get accountSyncRemoteFoundTitle => 'సేవ్ చేసిన క్లౌడ్ ప్రొఫైల్ దొరికింది';

  @override
  String accountSyncRemoteFoundBody(String summary) {
    return 'ఈ ఖాతాలో సేవ్ చేసిన ప్రొఫైల్ మరియు లక్ష్య డేటా కనిపించింది ($summary). ఈ పరికరంలో పునరుద్ధరించాలా లేదా ప్రస్తుత స్థానిక లక్ష్యాలను ఉంచాలా?';
  }

  @override
  String get accountSyncRestoreButton => 'క్లౌడ్ నుండి పునరుద్ధరించు';

  @override
  String get accountSyncKeepLocalButton => 'ఈ పరికరాన్ని ఉంచు';

  @override
  String get accountSyncRestoredSuccess => 'మీ ఖాతా నుండి ప్రొఫైల్ మరియు లక్ష్యాలు పునరుద్ధరించబడ్డాయి.';

  @override
  String get accountDeleteButton => 'ఖాతా & క్లౌడ్ డేటాను తొలగించు';

  @override
  String get accountDeleteConfirmTitle => 'ఖాతా & క్లౌడ్ డేటాను తొలగించాలా?';

  @override
  String get accountDeleteConfirmBody => 'ఇది మీ క్లౌడ్ ప్రొఫైల్, సింక్ చేసిన లక్ష్యాలు, బ్యాకప్ మెటాడేటా మరియు సైన్-ఇన్ ఖాతాను శాశ్వతంగా తొలగిస్తుంది. యాప్ రీసెట్ చేసే వరకు స్థానిక అధ్యయన డేటా ఈ పరికరంలో ఉంటుంది.';

  @override
  String get accountDeleteConfirmButton => 'ఖాతాను తొలగించు';

  @override
  String get accountDeleteSuccess => 'ఖాతా మరియు క్లౌడ్ డేటా తొలగించబడ్డాయి.';

  @override
  String accountDeleteFailed(String error) {
    return 'ఖాతాను తొలగించలేకపోయాము: $error';
  }

  @override
  String get accountDeleteRecentLoginTitle => 'ఇటీవలి సైన్-ఇన్ అవసరం';

  @override
  String get accountDeleteRecentLoginBody => 'భద్రత కోసం, మీ ఖాతాను తొలగించే ముందు దయచేసి సైన్ అవుట్ చేసి మళ్లీ సైన్ ఇన్ చేయండి.';

  @override
  String get accountDeleteSignOutRetry => 'మళ్లీ ధృవీకరించడానికి సైన్ అవుట్ చేయండి';

  @override
  String get youConceptMapTitle => 'Concept Mastery Map';

  @override
  String get youConceptMapSubtitle => 'Explore mastered, developing, and weak topics locally';
}
