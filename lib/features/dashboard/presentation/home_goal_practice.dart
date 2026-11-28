/// Goal-specific practice entry on Today (alongside Quick Quiz).
enum HomeGoalPracticeKind {
  none,
  voiceInterview,
  mockExam,
}

HomeGoalPracticeKind homeGoalPracticeKindFor(String goalMode) {
  return switch (goalMode) {
    'career' => HomeGoalPracticeKind.voiceInterview,
    'exam_prep' => HomeGoalPracticeKind.mockExam,
    _ => HomeGoalPracticeKind.none,
  };
}

String homeGoalPracticeRoute(HomeGoalPracticeKind kind) {
  return switch (kind) {
    HomeGoalPracticeKind.voiceInterview => '/career/voice-interview',
    HomeGoalPracticeKind.mockExam => '/exam/mock/create',
    HomeGoalPracticeKind.none => '',
  };
}
