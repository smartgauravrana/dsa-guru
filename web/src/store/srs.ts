/**
 * SM-2-lite scheduler, ported verbatim from spaced_repetition.dart. A correct
 * recall lengthens the interval (1 → 3 → interval × ease); a miss resets the
 * card to be seen again the next day. Pure function — unit-testable.
 */

export interface SrsResult {
  intervalDays: number;
  ease: number;
  repetitions: number;
}

export function scheduleNext(params: {
  correct: boolean;
  repetitions: number;
  ease: number;
  intervalDays: number;
}): SrsResult {
  const { correct, repetitions, ease, intervalDays } = params;

  // Map the binary outcome onto SM-2's 0–5 quality scale.
  const quality = correct ? 5 : 2;

  if (quality < 3) {
    // Lapse: relearn from the start, but keep a slightly reduced ease.
    const newEase = Math.max(1.3, ease - 0.2);
    return { intervalDays: 1, ease: newEase, repetitions: 0 };
  }

  let newInterval: number;
  if (repetitions === 0) {
    newInterval = 1;
  } else if (repetitions === 1) {
    newInterval = 3;
  } else {
    newInterval = Math.round(intervalDays * ease);
  }

  const newEase = Math.max(
    1.3,
    ease + (0.1 - (5 - quality) * (0.08 + (5 - quality) * 0.02)),
  );

  return { intervalDays: newInterval, ease: newEase, repetitions: repetitions + 1 };
}
