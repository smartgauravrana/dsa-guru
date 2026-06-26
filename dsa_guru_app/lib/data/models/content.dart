import 'curriculum.dart';
import 'question.dart';

/// A snippet of code with its language tag (shown in the dark CodeBlock).
class CodeSnippet {
  const CodeSnippet({required this.language, required this.content});

  final String language;
  final String content;

  factory CodeSnippet.fromJson(Map<String, dynamic> json) {
    return CodeSnippet(
      language: json['language'] as String? ?? 'typescript',
      content: json['content'] as String? ?? '',
    );
  }
}

/// Kinds of pastel callout banner (DESIGN.md doc-content vocabulary).
enum CalloutKind {
  info,
  success,
  warning,
  note;

  static CalloutKind parse(String? raw) => CalloutKind.values
      .firstWhere((k) => k.name == raw, orElse: () => CalloutKind.info);
}

class Callout {
  const Callout({required this.kind, required this.text});

  final CalloutKind kind;
  final String text;

  factory Callout.fromJson(Map<String, dynamic> json) {
    return Callout(
      kind: CalloutKind.parse(json['kind'] as String?),
      text: json['text'] as String? ?? '',
    );
  }
}

/// One swipeable concept card inside a lesson.
class ConceptCard {
  const ConceptCard({
    required this.heading,
    required this.body,
    this.code,
    this.callout,
    this.visualizer,
  });

  final String heading;
  final String body;
  final CodeSnippet? code;
  final Callout? callout;

  /// Key identifying an animated visualizer to embed (e.g. "array-index",
  /// "two-pointer"). Null when the card is text-only.
  final String? visualizer;

  factory ConceptCard.fromJson(Map<String, dynamic> json) {
    return ConceptCard(
      heading: json['heading'] as String? ?? '',
      body: json['body'] as String? ?? '',
      code: json['code'] == null
          ? null
          : CodeSnippet.fromJson(json['code'] as Map<String, dynamic>),
      callout: json['callout'] == null
          ? null
          : Callout.fromJson(json['callout'] as Map<String, dynamic>),
      visualizer: json['visualizer'] as String?,
    );
  }
}

class Lesson {
  const Lesson({
    required this.id,
    required this.title,
    required this.estMinutes,
    required this.cards,
    required this.quiz,
  });

  final String id;
  final String title;
  final int estMinutes;
  final List<ConceptCard> cards;
  final List<Question> quiz;

  factory Lesson.fromJson(Map<String, dynamic> json) {
    return Lesson(
      id: json['id'] as String,
      title: json['title'] as String,
      estMinutes: json['estMinutes'] as int? ?? 5,
      cards: (json['cards'] as List<dynamic>? ?? [])
          .map((e) => ConceptCard.fromJson(e as Map<String, dynamic>))
          .toList(),
      quiz: (json['quiz'] as List<dynamic>? ?? [])
          .map((e) => Question.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

/// Complexity annotation shown with solutions/patterns.
class Complexity {
  const Complexity({required this.time, required this.space});

  final String time;
  final String space;

  factory Complexity.fromJson(Map<String, dynamic> json) {
    return Complexity(
      time: json['time'] as String? ?? '',
      space: json['space'] as String? ?? '',
    );
  }
}

class Solution {
  const Solution({
    required this.code,
    required this.walkthrough,
    this.complexity,
  });

  final CodeSnippet code;
  final String walkthrough;
  final Complexity? complexity;

  factory Solution.fromJson(Map<String, dynamic> json) {
    return Solution(
      code: CodeSnippet.fromJson({
        'language': json['language'],
        'content': json['content'],
      }),
      walkthrough: json['walkthrough'] as String? ?? '',
      complexity: json['complexity'] == null
          ? null
          : Complexity.fromJson(json['complexity'] as Map<String, dynamic>),
    );
  }
}

class Problem {
  const Problem({
    required this.id,
    required this.title,
    required this.difficulty,
    required this.pattern,
    required this.realWorld,
    required this.statement,
    required this.hints,
    required this.questions,
    required this.solution,
  });

  final String id;
  final String title;
  final Difficulty difficulty;
  final String pattern;
  final String realWorld;
  final String statement;
  final List<String> hints;
  final List<Question> questions;
  final Solution solution;

  factory Problem.fromJson(Map<String, dynamic> json) {
    return Problem(
      id: json['id'] as String,
      title: json['title'] as String,
      difficulty: Difficulty.parse(json['difficulty'] as String?),
      pattern: json['pattern'] as String? ?? '',
      realWorld: json['realWorld'] as String? ?? '',
      statement: json['statement'] as String? ?? '',
      hints:
          (json['hints'] as List<dynamic>? ?? []).map((e) => e as String).toList(),
      questions: (json['questions'] as List<dynamic>? ?? [])
          .map((e) => Question.fromJson(e as Map<String, dynamic>))
          .toList(),
      solution: Solution.fromJson(json['solution'] as Map<String, dynamic>),
    );
  }
}

/// Full topic payload: lessons + problems.
class Topic {
  const Topic({
    required this.id,
    required this.title,
    required this.blurb,
    required this.difficulty,
    required this.patterns,
    required this.lessons,
    required this.problems,
  });

  final String id;
  final String title;
  final String blurb;
  final Difficulty difficulty;
  final List<String> patterns;
  final List<Lesson> lessons;
  final List<Problem> problems;

  factory Topic.fromJson(Map<String, dynamic> json) {
    return Topic(
      id: json['id'] as String,
      title: json['title'] as String,
      blurb: json['blurb'] as String? ?? '',
      difficulty: Difficulty.parse(json['difficulty'] as String?),
      patterns: (json['patterns'] as List<dynamic>? ?? [])
          .map((e) => e as String)
          .toList(),
      lessons: (json['lessons'] as List<dynamic>? ?? [])
          .map((e) => Lesson.fromJson(e as Map<String, dynamic>))
          .toList(),
      problems: (json['problems'] as List<dynamic>? ?? [])
          .map((e) => Problem.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}
