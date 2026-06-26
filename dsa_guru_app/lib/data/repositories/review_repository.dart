import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../../core/spaced_repetition.dart';
import '../../core/util/day.dart';
import '../models/content.dart';
import '../models/review_item.dart';

const _kReviewKey = 'review_items_v1';

/// Owns the spaced-repetition deck. Solving a problem schedules a recall card;
/// grading a card reschedules it via the SM-2-lite [scheduleNext] rule.
class ReviewNotifier extends Notifier<List<ReviewItem>> {
  @override
  List<ReviewItem> build() {
    final raw = ref.read(localStoreProvider).getString(_kReviewKey);
    if (raw == null) return const [];
    return (jsonDecode(raw) as List<dynamic>)
        .map((e) => ReviewItem.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  String get _today => dayStamp(ref.read(nowProvider)());

  void _persist() {
    final encoded = jsonEncode(state.map((e) => e.toJson()).toList());
    ref.read(localStoreProvider).setString(_kReviewKey, encoded);
  }

  /// Adds a recall card for [problem] (due today so it surfaces immediately).
  /// No-op if the problem is already in the deck.
  void schedule(Problem problem, String topicId) {
    if (state.any((r) => r.problemId == problem.id)) return;
    state = [
      ...state,
      ReviewItem(
        problemId: problem.id,
        topicId: topicId,
        title: problem.title,
        pattern: problem.pattern,
        dueDate: _today,
      ),
    ];
    _persist();
  }

  /// Reschedules a card after the user recalls (or fails to recall) its pattern.
  void grade(String problemId, bool correct) {
    state = [
      for (final item in state)
        if (item.problemId == problemId)
          _reschedule(item, correct)
        else
          item,
    ];
    _persist();
  }

  ReviewItem _reschedule(ReviewItem item, bool correct) {
    final result = scheduleNext(
      correct: correct,
      repetitions: item.repetitions,
      ease: item.ease,
      intervalDays: item.intervalDays,
    );
    return item.copyWith(
      intervalDays: result.intervalDays,
      ease: result.ease,
      repetitions: result.repetitions,
      dueDate: addDays(_today, result.intervalDays),
    );
  }

  /// Cards due on or before today.
  List<ReviewItem> get dueItems {
    final today = _today;
    return [
      for (final item in state)
        if (daysBetween(item.dueDate, today) >= 0) item,
    ];
  }
}
