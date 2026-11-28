import 'learning_domain.dart';

/// One module of a path that is stored on the device and needs no model call.
class StarterModule {
  const StarterModule({
    required this.title,
    required this.summary,
    this.minutes = 20,
  });

  final String title;
  final String summary;
  final int minutes;

  Map<String, dynamic> toStep() => {
    'title': title,
    'summary': summary,
    'difficulty': 'medium',
    'estimatedMinutes': minutes,
  };
}

/// A short path a new learner can open before the first generation.
class StarterPath {
  const StarterPath({
    required this.id,
    required this.title,
    required this.blurb,
    required this.modules,
  });

  final String id;
  final String title;
  final String blurb;
  final List<StarterModule> modules;

  List<Map<String, dynamic>> get steps => [
    for (final module in modules) module.toStep(),
  ];

  List<String> get topics => [for (final module in modules) module.title];
}

/// Four ready paths. [match] returns the one that fits a goal, or null when
/// the goal is something else (NEET, cooking, a company name).
class StarterPaths {
  StarterPaths._();

  static const ielts = StarterPath(
    id: 'ielts',
    title: 'IELTS practice',
    blurb:
        'Reading, listening, a short paragraph, and a speaking cue. Four sessions.',
    modules: [
      StarterModule(
        title: 'Read a short passage',
        summary:
            'Practice finding the answer in the text, including when it is not given.',
      ),
      StarterModule(
        title: 'Listen for one detail',
        summary:
            'Practice catching a number, a name, or a reason in a short conversation.',
      ),
      StarterModule(
        title: 'Write one clear paragraph',
        summary: 'Practice a topic sentence, two reasons, and a short ending.',
      ),
      StarterModule(
        title: 'Speak from a cue card',
        summary:
            'Practice a one-minute answer with an example from your own life.',
      ),
    ],
  );

  static const codingInterview = StarterPath(
    id: 'coding-interview',
    title: 'Coding interview',
    blurb:
        'Talk through a problem, use a simple structure, and read a short function.',
    modules: [
      StarterModule(
        title: 'Talk through a problem',
        summary:
            'Practice restating the task, naming an example, and saying your first step.',
      ),
      StarterModule(
        title: 'Arrays and lookup',
        summary:
            'Practice finding a pair or a duplicate with a list and a set.',
      ),
      StarterModule(
        title: 'Read a short function',
        summary:
            'Practice saying what a function returns, and which input breaks it.',
      ),
      StarterModule(
        title: 'One practice question',
        summary:
            'Practice a small problem out loud, then check the result with an example.',
      ),
    ],
  );

  static const fitness = StarterPath(
    id: 'fitness',
    title: 'First fitness weeks',
    blurb: 'A safe start, one basic lift, how hard to work, and recovery.',
    modules: [
      StarterModule(
        title: 'A safe first session',
        summary:
            'Practice a warm-up, a pace you can talk through, and when to stop.',
      ),
      StarterModule(
        title: 'Squat and hinge form',
        summary:
            'Practice knees tracking over the toes, a flat back, and a depth you control.',
      ),
      StarterModule(
        title: 'How hard to work',
        summary:
            'Practice leaving one or two reps in reserve instead of training to failure.',
      ),
      StarterModule(
        title: 'Recovery between sessions',
        summary:
            'Practice sleep, a rest day, and a soreness check before the next session.',
      ),
    ],
  );

  static const drawing = StarterPath(
    id: 'drawing',
    title: 'Drawing practice',
    blurb:
        'Edges, simple shapes, light, and a short study from something in the room.',
    modules: [
      StarterModule(
        title: 'Draw the edges',
        summary:
            'Practice looking at the outline of one object and drawing only that.',
      ),
      StarterModule(
        title: 'Build with simple shapes',
        summary:
            'Practice turning a cup, a hand, or a face into circles, boxes, and cylinders.',
      ),
      StarterModule(
        title: 'Light and shadow',
        summary:
            'Practice one light source and three tones: light, middle, and dark.',
      ),
      StarterModule(
        title: 'A twenty-minute study',
        summary:
            'Practice drawing one object in the room, then noting one thing to redo.',
      ),
    ],
  );

  static const List<StarterPath> packs = [
    ielts,
    codingInterview,
    fitness,
    drawing,
  ];

  /// Packs to offer on Learn. An unmatched goal gets none, so a Scrum Master
  /// path does not sit next to IELTS, fitness, and drawing.
  static List<StarterPath> offer(String goal) {
    final pack = match(goal);
    return pack == null ? const [] : [pack];
  }

  /// The pack that fits [goal], or null when none of the four is the right start.
  static StarterPath? match(String goal) {
    final text = goal.trim();
    if (text.isEmpty) return null;
    final domain = LearningDomains.classify(text);
    final lower = text.toLowerCase();
    if (domain == LearningDomain.language &&
        (lower.contains('ielts') ||
            lower.contains('english') ||
            lower.contains('toefl'))) {
      return ielts;
    }
    if (domain == LearningDomain.coding || lower.contains('interview')) {
      return codingInterview;
    }
    if (domain == LearningDomain.fitness) return fitness;
    if (domain == LearningDomain.art) return drawing;
    return null;
  }
}
