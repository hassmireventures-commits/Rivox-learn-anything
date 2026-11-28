import 'package:ai_quiz_app/data/remote/ai/fill_blank_stem.dart';
import 'package:ai_quiz_app/data/remote/ai/models/generated_quiz.dart';
import 'package:ai_quiz_app/data/remote/ai/models/question_stimulus.dart';
import 'package:ai_quiz_app/data/remote/ai/models/quiz_generation_request.dart';
import 'package:ai_quiz_app/data/remote/ai/prompt_builder.dart';
import 'package:flutter_test/flutter_test.dart';

QuizGenerationRequest _req(String type) => QuizGenerationRequest(
      topic: 'IELTS Reading',
      difficulty: 'medium',
      questionCount: 5,
      language: 'English',
      questionType: type,
      randomizeQuestions: true,
      randomizeOptions: true,
      generateExplanations: true,
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('fill in the blank: the blank belongs where the missing word is', () {
    for (final type in ['fill_blank', 'mixed', 'mcq']) {
      test('prompt for "$type" no longer says the stem ends with the blank', () async {
        final prompt = await PromptBuilder.build(_req(type));
        expect(prompt, isNot(contains('stem ends with the blank')));
        // The sample question must not teach a trailing blank.
        expect(prompt, isNot(contains('2+2 equals _____.')));
      });
    }

    test('a blank stuck on the last line moves onto the answer word', () {
      expect(
        FillBlankStem.place(
          'Paris is the capital of France.\n_____',
          answer: 'France',
        ),
        'Paris is the capital of _____.',
      );
      expect(
        FillBlankStem.place('Water boils at _____ degrees Celsius.'),
        'Water boils at _____ degrees Celsius.',
      );
      expect(
        FillBlankStem.place('What is the capital of France?\n_____', answer: 'Paris'),
        'What is the capital of France?',
      );
      expect(
        FillBlankStem.place(
          'A bank cut manual review and raised efficiency by percent.',
          answer: '30',
        ),
        'A bank cut manual review and raised efficiency by percent _____.',
      );
    });

    test('a typed blank matches the correct option ignoring case', () {
      expect(FillBlankStem.matches(' 30 ', '30'), isTrue);
      expect(FillBlankStem.matches('Thirty', 'thirty'), isTrue);
      expect(FillBlankStem.matches('', '30'), isFalse);
      expect(FillBlankStem.matches('20', '30'), isFalse);
    });

    test('fill_blank prompt asks for a mid-sentence blank', () async {
      final prompt = await PromptBuilder.build(_req('fill_blank'));
      expect(prompt, contains('where the missing word belongs'));
      expect(prompt, contains('At sea level, water boils at _____ degrees Celsius.'));
    });
  });

  group('material the question depends on must be in the stimulus box', () {
    test('prompt requires stimulus whenever text says read / listen / code below', () async {
      final prompt = await PromptBuilder.build(_req('mcq'));
      expect(prompt, contains('MUST be present in "stimulus"'));
      expect(prompt, contains('code'));
    });

    test('a bare-string stimulus becomes a passage instead of vanishing', () {
      final q = GeneratedQuestion.fromJson({
        'text': 'What is the main idea?',
        'options': ['A', 'B', 'C', 'D'],
        'correctIndex': 1,
        'stimulus': 'Honey never spoils because its low water content stops bacteria growing.',
      });
      final s = QuestionStimulus.tryParse(q.stimulusJson)!;
      expect(s.isPassage, isTrue);
      expect(s.body, contains('Honey never spoils'));
    });

    test('very short strings are not treated as material', () {
      final q = GeneratedQuestion.fromJson({
        'text': 'Q?',
        'options': ['A', 'B'],
        'correctIndex': 0,
        'stimulus': 'see above',
      });
      expect(q.stimulusJson, isNull);
    });

    test('common aliases map to real kinds: code, reading, dialogue, graph', () {
      QuestionStimulus? parse(String kind, Map<String, dynamic> extra) =>
          QuestionStimulus.fromMap({'kind': kind, ...extra});
      expect(parse('code', {'body': 'print(2 + 2)'})!.isPassage, isTrue);
      expect(parse('Reading', {'body': 'A short text.'})!.isPassage, isTrue);
      expect(parse('code_snippet', {'body': 'x = 1'})!.isPassage, isTrue);
      expect(parse('Dialogue', {'body': 'A: Hi. B: Hello.'})!.isTranscript, isTrue);
      expect(parse('cue card', {'body': 'Describe a trip.'})!.isCue, isTrue);
      expect(
        parse('graph', {
          'points': [
            {'label': 'A', 'value': 1},
            {'label': 'B', 'value': 2},
          ],
        })!.isChart,
        isTrue,
      );
      expect(parse('mystery', {'body': 'x'}), isNull);
      expect(
        parse('passage', {'body': 'A short reading passage about honey.'})!.isPassage,
        isTrue,
      );
      expect(
        parse('transcript', {'body': 'Anna: Hello there today.'})!.isTranscript,
        isTrue,
      );
      expect(
        parse('code', {'content': 'print(2 + 2)'})!.body,
        contains('print'),
      );
    });
  });
}
