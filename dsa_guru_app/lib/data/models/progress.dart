/// User progress + gamification state. Persisted as JSON in shared_preferences
/// (zero auth — everything lives on-device).
class UserProgress {
  const UserProgress({
    this.xp = 0,
    this.streak = 0,
    this.lastActiveDay,
    this.dailyGoal = 3,
    this.goalProgressDay,
    this.goalProgressCount = 0,
    this.completedLessons = const {},
    this.completedProblems = const {},
  });

  /// Total experience points earned.
  final int xp;

  /// Consecutive-day streak.
  final int streak;

  /// Day-stamp ("yyyy-mm-dd") of the last activity, for streak math.
  final String? lastActiveDay;

  /// Number of activities (lessons/problems/reviews) targeted per day.
  final int dailyGoal;

  /// Day-stamp the [goalProgressCount] applies to; reset when the day rolls.
  final String? goalProgressDay;
  final int goalProgressCount;

  final Set<String> completedLessons;
  final Set<String> completedProblems;

  int get level => 1 + (xp ~/ 250);
  int get xpIntoLevel => xp % 250;
  int get xpForLevel => 250;

  UserProgress copyWith({
    int? xp,
    int? streak,
    String? lastActiveDay,
    int? dailyGoal,
    String? goalProgressDay,
    int? goalProgressCount,
    Set<String>? completedLessons,
    Set<String>? completedProblems,
  }) {
    return UserProgress(
      xp: xp ?? this.xp,
      streak: streak ?? this.streak,
      lastActiveDay: lastActiveDay ?? this.lastActiveDay,
      dailyGoal: dailyGoal ?? this.dailyGoal,
      goalProgressDay: goalProgressDay ?? this.goalProgressDay,
      goalProgressCount: goalProgressCount ?? this.goalProgressCount,
      completedLessons: completedLessons ?? this.completedLessons,
      completedProblems: completedProblems ?? this.completedProblems,
    );
  }

  Map<String, dynamic> toJson() => {
        'xp': xp,
        'streak': streak,
        'lastActiveDay': lastActiveDay,
        'dailyGoal': dailyGoal,
        'goalProgressDay': goalProgressDay,
        'goalProgressCount': goalProgressCount,
        'completedLessons': completedLessons.toList(),
        'completedProblems': completedProblems.toList(),
      };

  factory UserProgress.fromJson(Map<String, dynamic> json) {
    return UserProgress(
      xp: json['xp'] as int? ?? 0,
      streak: json['streak'] as int? ?? 0,
      lastActiveDay: json['lastActiveDay'] as String?,
      dailyGoal: json['dailyGoal'] as int? ?? 3,
      goalProgressDay: json['goalProgressDay'] as String?,
      goalProgressCount: json['goalProgressCount'] as int? ?? 0,
      completedLessons: ((json['completedLessons'] as List<dynamic>?) ?? [])
          .map((e) => e as String)
          .toSet(),
      completedProblems: ((json['completedProblems'] as List<dynamic>?) ?? [])
          .map((e) => e as String)
          .toSet(),
    );
  }
}
