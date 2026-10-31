/// Short, specific copy for milestones — matches Home voice (“Keep it alive today”).
class AchievementCopy {
  AchievementCopy._();

  static String celebrationLead(String id) {
    return switch (id) {
      'streak_3' => 'Three days in a row',
      'streak_7' => 'A full week',
      'streak_30' => 'Thirty days — that sticks',
      'questions_50' => 'Fifty questions in',
      'questions_200' => 'Two hundred answered',
      'topics_5' => 'Five topics touched',
      'quizzes_10' => 'Ten quizzes done',
      'accuracy_80' => 'Mostly getting it right',
      'level_5' => 'Level 5',
      'xp_500' => '500 points banked',
      'week_leader' => 'Your best week in a while',
      _ => 'Nice work',
    };
  }

  static String celebrationBody(String id) {
    return switch (id) {
      'streak_3' => 'Small habit, real momentum.',
      'streak_7' => 'Most people drop off before this.',
      'streak_30' => 'Save this one — it took showing up.',
      'questions_50' => 'The reps add up faster than it feels.',
      'questions_200' => 'That is a serious stack of practice.',
      'topics_5' => 'You are not stuck on one corner of the syllabus.',
      'quizzes_10' => 'Ten finishes beats ten half-starts.',
      'accuracy_80' => 'Accuracy like that means the material is landing.',
      'level_5' => 'Levels are just XP — but five is a good groove.',
      'xp_500' => 'Points come from quizzes and those quick questions too.',
      'week_leader' => 'You out-studied your own last month.',
      _ => 'Keep going.',
    };
  }

  static String badgeSubtitle(String id, {required bool unlocked}) {
    if (!unlocked) return '';
    return switch (id) {
      'streak_3' => 'Earned — longest run',
      'streak_7' => 'Earned — longest run',
      'streak_30' => 'Earned — longest run',
      _ => 'Earned',
    };
  }
}
