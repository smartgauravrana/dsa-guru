/// A spaced-repetition card (SM-2-lite). Each solved problem becomes a
/// [ReviewItem] that schedules a future "which pattern applies?" recall, which
/// is the mechanism that makes patterns stick for interviews.
class ReviewItem {
  const ReviewItem({
    required this.problemId,
    required this.topicId,
    required this.title,
    required this.pattern,
    required this.dueDate,
    this.intervalDays = 1,
    this.ease = 2.5,
    this.repetitions = 0,
  });

  final String problemId;
  final String topicId;
  final String title;

  /// The pattern id this card drills (e.g. "two-pointers").
  final String pattern;

  /// Day-stamp ("yyyy-mm-dd") this card is next due.
  final String dueDate;

  final int intervalDays;
  final double ease;
  final int repetitions;

  ReviewItem copyWith({
    String? dueDate,
    int? intervalDays,
    double? ease,
    int? repetitions,
  }) {
    return ReviewItem(
      problemId: problemId,
      topicId: topicId,
      title: title,
      pattern: pattern,
      dueDate: dueDate ?? this.dueDate,
      intervalDays: intervalDays ?? this.intervalDays,
      ease: ease ?? this.ease,
      repetitions: repetitions ?? this.repetitions,
    );
  }

  Map<String, dynamic> toJson() => {
        'problemId': problemId,
        'topicId': topicId,
        'title': title,
        'pattern': pattern,
        'dueDate': dueDate,
        'intervalDays': intervalDays,
        'ease': ease,
        'repetitions': repetitions,
      };

  factory ReviewItem.fromJson(Map<String, dynamic> json) {
    return ReviewItem(
      problemId: json['problemId'] as String,
      topicId: json['topicId'] as String? ?? '',
      title: json['title'] as String? ?? '',
      pattern: json['pattern'] as String? ?? '',
      dueDate: json['dueDate'] as String,
      intervalDays: json['intervalDays'] as int? ?? 1,
      ease: (json['ease'] as num?)?.toDouble() ?? 2.5,
      repetitions: json['repetitions'] as int? ?? 0,
    );
  }
}
