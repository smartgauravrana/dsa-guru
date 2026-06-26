import 'content.dart';

/// An entry in the pattern library (Two Pointers, Sliding Window, ...). Used by
/// the lesson content and the spaced-repetition review deck.
class Pattern {
  const Pattern({
    required this.id,
    required this.name,
    required this.whenToUse,
    required this.telltaleSigns,
    required this.template,
    this.complexity,
  });

  final String id;
  final String name;
  final String whenToUse;
  final List<String> telltaleSigns;
  final String template;
  final Complexity? complexity;

  factory Pattern.fromJson(Map<String, dynamic> json) {
    return Pattern(
      id: json['id'] as String,
      name: json['name'] as String,
      whenToUse: json['whenToUse'] as String? ?? '',
      telltaleSigns: (json['telltaleSigns'] as List<dynamic>? ?? [])
          .map((e) => e as String)
          .toList(),
      template: json['template'] as String? ?? '',
      complexity: json['complexity'] == null
          ? null
          : Complexity.fromJson(json['complexity'] as Map<String, dynamic>),
    );
  }
}
