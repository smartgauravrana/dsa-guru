/// Difficulty shown on topic cards.
enum Difficulty {
  beginner,
  intermediate,
  advanced,
  easy,
  medium,
  hard;

  static Difficulty parse(String? raw) {
    return Difficulty.values.firstWhere(
      (d) => d.name == raw,
      orElse: () => Difficulty.beginner,
    );
  }

  String get label => switch (this) {
        Difficulty.beginner => 'Beginner',
        Difficulty.intermediate => 'Intermediate',
        Difficulty.advanced => 'Advanced',
        Difficulty.easy => 'Easy',
        Difficulty.medium => 'Medium',
        Difficulty.hard => 'Hard',
      };
}

/// Top-level grouping of topics (e.g. "Foundations").
class Track {
  const Track({
    required this.id,
    required this.title,
    required this.blurb,
    required this.order,
    required this.topics,
  });

  final String id;
  final String title;
  final String blurb;
  final int order;
  final List<TopicSummary> topics;

  factory Track.fromJson(Map<String, dynamic> json) {
    return Track(
      id: json['id'] as String,
      title: json['title'] as String,
      blurb: json['blurb'] as String? ?? '',
      order: json['order'] as int? ?? 0,
      topics: (json['topics'] as List<dynamic>? ?? [])
          .map((e) => TopicSummary.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

/// Lightweight topic entry inside the curriculum roadmap. Full content is
/// fetched separately via [Topic].
class TopicSummary {
  const TopicSummary({
    required this.id,
    required this.title,
    required this.blurb,
    required this.difficulty,
    required this.order,
    required this.patterns,
    required this.lessonCount,
    required this.problemCount,
    required this.available,
  });

  final String id;
  final String title;
  final String blurb;
  final Difficulty difficulty;
  final int order;
  final List<String> patterns;
  final int lessonCount;
  final int problemCount;
  final bool available;

  factory TopicSummary.fromJson(Map<String, dynamic> json) {
    return TopicSummary(
      id: json['id'] as String,
      title: json['title'] as String,
      blurb: json['blurb'] as String? ?? '',
      difficulty: Difficulty.parse(json['difficulty'] as String?),
      order: json['order'] as int? ?? 0,
      patterns: (json['patterns'] as List<dynamic>? ?? [])
          .map((e) => e as String)
          .toList(),
      lessonCount: json['lessonCount'] as int? ?? 0,
      problemCount: json['problemCount'] as int? ?? 0,
      available: json['available'] as bool? ?? false,
    );
  }
}

class Curriculum {
  const Curriculum({required this.tracks});

  final List<Track> tracks;

  factory Curriculum.fromJson(Map<String, dynamic> json) {
    return Curriculum(
      tracks: (json['tracks'] as List<dynamic>? ?? [])
          .map((e) => Track.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  /// Flat list of every topic across all tracks, in display order.
  List<TopicSummary> get allTopics =>
      [for (final t in tracks) ...t.topics];
}
