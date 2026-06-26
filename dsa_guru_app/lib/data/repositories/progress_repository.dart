import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../../core/util/day.dart';
import '../models/progress.dart';

const _kProgressKey = 'user_progress_v1';

/// Owns [UserProgress] and the gamification rules: streaks, daily goal, and XP.
/// Every learning activity flows through [registerActivity] so streak and goal
/// bookkeeping stays in one place.
class ProgressNotifier extends Notifier<UserProgress> {
  @override
  UserProgress build() {
    final raw = ref.read(localStoreProvider).getString(_kProgressKey);
    if (raw == null) return const UserProgress();
    return UserProgress.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  String get _today => dayStamp(ref.read(nowProvider)());

  void _persist() {
    ref.read(localStoreProvider).setString(_kProgressKey, jsonEncode(state.toJson()));
  }

  /// Records that the user did something today: advances the streak (or resets
  /// it after a gap), bumps daily-goal progress, and awards [xp].
  void registerActivity({int xp = 0}) {
    final today = _today;
    var next = state;

    // Streak.
    final last = next.lastActiveDay;
    if (last == null) {
      next = next.copyWith(streak: 1);
    } else if (last != today) {
      final gap = daysBetween(last, today);
      next = next.copyWith(streak: gap == 1 ? next.streak + 1 : 1);
    }

    // Daily goal progress (reset when the day rolls over).
    final goalCount =
        next.goalProgressDay == today ? next.goalProgressCount + 1 : 1;

    state = next.copyWith(
      xp: next.xp + xp,
      lastActiveDay: today,
      goalProgressDay: today,
      goalProgressCount: goalCount,
    );
    _persist();
  }

  void completeLesson(String lessonId, {int xp = 20}) {
    final already = state.completedLessons.contains(lessonId);
    state = state.copyWith(
      completedLessons: {...state.completedLessons, lessonId},
    );
    registerActivity(xp: already ? 0 : xp);
  }

  void completeProblem(String problemId, {int xp = 40}) {
    final already = state.completedProblems.contains(problemId);
    state = state.copyWith(
      completedProblems: {...state.completedProblems, problemId},
    );
    registerActivity(xp: already ? 0 : xp);
  }

  bool get goalMetToday =>
      state.goalProgressDay == _today &&
      state.goalProgressCount >= state.dailyGoal;
}
