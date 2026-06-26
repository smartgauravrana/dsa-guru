import 'content.dart';

enum QuestionType {
  mcq,
  predictOutput,
  fillBlank,
  patternMatch;

  static QuestionType parse(String? raw) => QuestionType.values
      .firstWhere((t) => t.name == raw, orElse: () => QuestionType.mcq);
}

/// A single fill-in-the-blank slot with the canonical answer plus accepted
/// variants (compared case-insensitively, whitespace-trimmed).
class Blank {
  const Blank({required this.answer, required this.accept});

  final String answer;
  final List<String> accept;

  factory Blank.fromJson(Map<String, dynamic> json) {
    return Blank(
      answer: json['answer'] as String? ?? '',
      accept: (json['accept'] as List<dynamic>? ?? [])
          .map((e) => (e as String))
          .toList(),
    );
  }

  bool matches(String input) {
    final normalized = input.trim().toLowerCase();
    return accept.any((a) => a.trim().toLowerCase() == normalized) ||
        answer.trim().toLowerCase() == normalized;
  }
}

/// One interactive drill. A single shape spans all four [QuestionType]s; the
/// optional fields that apply depend on [type]:
///   - mcq / predictOutput / patternMatch: [options] + [correctIndex] (+ [code])
///   - fillBlank: [codeTemplate] + [blanks]
class Question {
  const Question({
    required this.type,
    required this.prompt,
    required this.explanation,
    this.code,
    this.options = const [],
    this.correctIndex,
    this.codeTemplate,
    this.blanks = const [],
  });

  final QuestionType type;
  final String prompt;
  final String explanation;

  // Optional code shown above the choices (predictOutput, sometimes mcq).
  final CodeSnippet? code;

  // Choice-based types.
  final List<String> options;
  final int? correctIndex;

  // fillBlank.
  final String? codeTemplate;
  final List<Blank> blanks;

  bool get isChoice =>
      type == QuestionType.mcq ||
      type == QuestionType.predictOutput ||
      type == QuestionType.patternMatch;

  factory Question.fromJson(Map<String, dynamic> json) {
    return Question(
      type: QuestionType.parse(json['type'] as String?),
      prompt: json['prompt'] as String? ?? '',
      explanation: json['explanation'] as String? ?? '',
      code: json['code'] == null
          ? null
          : CodeSnippet.fromJson(json['code'] as Map<String, dynamic>),
      options:
          (json['options'] as List<dynamic>? ?? []).map((e) => e as String).toList(),
      correctIndex: json['correctIndex'] as int?,
      codeTemplate: json['codeTemplate'] as String?,
      blanks: (json['blanks'] as List<dynamic>? ?? [])
          .map((e) => Blank.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}
