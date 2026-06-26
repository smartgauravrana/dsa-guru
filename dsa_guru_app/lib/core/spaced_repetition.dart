import 'dart:math' as math;

/// Result of scheduling the next spaced-repetition review.
class SrsResult {
  const SrsResult({
    required this.intervalDays,
    required this.ease,
    required this.repetitions,
  });

  final int intervalDays;
  final double ease;
  final int repetitions;
}

/// SM-2-lite scheduler. A correct recall lengthens the interval (1 → 3 →
/// interval × ease); a miss resets the card to be seen again the next day.
/// Pure function so it can be unit-tested without a clock or storage.
SrsResult scheduleNext({
  required bool correct,
  required int repetitions,
  required double ease,
  required int intervalDays,
}) {
  // Map the binary outcome onto SM-2's 0–5 quality scale.
  final quality = correct ? 5 : 2;

  if (quality < 3) {
    // Lapse: relearn from the start, but keep a slightly reduced ease.
    final newEase = math.max(1.3, ease - 0.2);
    return SrsResult(intervalDays: 1, ease: newEase, repetitions: 0);
  }

  final int newInterval;
  if (repetitions == 0) {
    newInterval = 1;
  } else if (repetitions == 1) {
    newInterval = 3;
  } else {
    newInterval = (intervalDays * ease).round();
  }

  final newEase = math.max(
    1.3,
    ease + (0.1 - (5 - quality) * (0.08 + (5 - quality) * 0.02)),
  );

  return SrsResult(
    intervalDays: newInterval,
    ease: newEase,
    repetitions: repetitions + 1,
  );
}
