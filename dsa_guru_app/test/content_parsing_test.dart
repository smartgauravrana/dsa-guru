import 'dart:convert';
import 'dart:io';

import 'package:dsa_guru_app/data/models/content.dart';
import 'package:dsa_guru_app/data/models/curriculum.dart';
import 'package:dsa_guru_app/data/models/question.dart';
import 'package:flutter_test/flutter_test.dart';

/// Parses the bundled JSON straight from disk (the same files shipped as
/// assets) to guarantee the models stay in sync with the content schema.
void main() {
  test('curriculum.json parses into tracks and topics', () {
    final json = jsonDecode(
            File('assets/data/curriculum.json').readAsStringSync())
        as Map<String, dynamic>;
    final curriculum = Curriculum.fromJson(json);

    expect(curriculum.tracks, isNotEmpty);
    final first = curriculum.allTopics.first;
    expect(first.id, 'arrays-two-pointers');
    expect(first.available, isTrue);
  });

  test('arrays-two-pointers topic parses lessons, problems and questions', () {
    final json = jsonDecode(
            File('assets/data/topics/arrays-two-pointers.json')
                .readAsStringSync())
        as Map<String, dynamic>;
    final topic = Topic.fromJson(json);

    expect(topic.lessons.length, 4);
    expect(topic.problems.length, 2);

    // Every question type used in content must round-trip.
    final allQuestions = [
      for (final l in topic.lessons) ...l.quiz,
      for (final p in topic.problems) ...p.questions,
    ];
    expect(allQuestions, isNotEmpty);
    expect(allQuestions.any((q) => q.type == QuestionType.fillBlank), isTrue);
    expect(allQuestions.any((q) => q.type == QuestionType.patternMatch), isTrue);

    // Choice questions must have a valid correct index.
    for (final q in allQuestions.where((q) => q.isChoice)) {
      expect(q.correctIndex, isNotNull);
      expect(q.correctIndex! < q.options.length, isTrue);
    }

    // Each problem must carry a solution.
    for (final p in topic.problems) {
      expect(p.solution.code.content, isNotEmpty);
    }
  });

  // Safety net: parse EVERY topic and bank collection referenced by the two
  // indexes and validate the hand-authored content end to end. Catches typos
  // (bad correctIndex, missing solution, empty answers) across all JSON.
  test('every curriculum + bank collection parses and is well-formed', () {
    Curriculum indexFrom(String path) => Curriculum.fromJson(
        jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>);

    final curriculum = indexFrom('assets/data/curriculum.json');
    final bank = indexFrom('assets/data/bank.json');

    final ids = [
      for (final t in curriculum.allTopics)
        if (t.available) t.id,
      for (final t in bank.allTopics)
        if (t.available) t.id,
    ];
    expect(ids.length, greaterThanOrEqualTo(15));

    final seenProblemIds = <String>{};
    var totalProblems = 0;

    for (final id in ids) {
      final topic = Topic.fromJson(
          jsonDecode(File('assets/data/topics/$id.json').readAsStringSync())
              as Map<String, dynamic>);

      final questions = [
        for (final l in topic.lessons) ...l.quiz,
        for (final p in topic.problems) ...p.questions,
      ];

      for (final q in questions) {
        expect(q.prompt, isNotEmpty, reason: '$id has a question with no prompt');
        if (q.isChoice) {
          expect(q.correctIndex, isNotNull, reason: '$id choice missing correctIndex');
          expect(q.correctIndex! >= 0 && q.correctIndex! < q.options.length, isTrue,
              reason: '$id correctIndex out of range');
        } else {
          expect(q.blanks, isNotEmpty, reason: '$id fillBlank has no blanks');
          expect(q.blanks.first.answer, isNotEmpty);
        }
      }

      for (final p in topic.problems) {
        expect(p.solution.code.content, isNotEmpty, reason: '$id/${p.id} has no solution');
        expect(p.pattern, isNotEmpty);
        // Problem ids must be globally unique (progress/reviews key on them).
        expect(seenProblemIds.add(p.id), isTrue, reason: 'duplicate problem id ${p.id}');
        totalProblems++;
      }
    }

    expect(totalProblems, greaterThanOrEqualTo(40));
  });
}
