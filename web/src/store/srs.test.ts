import { describe, expect, it } from 'vitest';

import { daysBetween } from './day';
import { scheduleNext } from './srs';

describe('scheduleNext (SM-2-lite)', () => {
  it('first correct recall schedules 1 day out and increments reps', () => {
    const r = scheduleNext({ correct: true, repetitions: 0, ease: 2.5, intervalDays: 1 });
    expect(r.intervalDays).toBe(1);
    expect(r.repetitions).toBe(1);
    expect(r.ease).toBeCloseTo(2.6, 5);
  });

  it('second correct recall jumps to 3 days', () => {
    const r = scheduleNext({ correct: true, repetitions: 1, ease: 2.6, intervalDays: 1 });
    expect(r.intervalDays).toBe(3);
    expect(r.repetitions).toBe(2);
  });

  it('third correct recall multiplies interval by ease', () => {
    const r = scheduleNext({ correct: true, repetitions: 2, ease: 2.6, intervalDays: 3 });
    expect(r.intervalDays).toBe(Math.round(3 * 2.6)); // 8
    expect(r.repetitions).toBe(3);
  });

  it('a miss resets to 1 day / 0 reps and reduces ease (floor 1.3)', () => {
    const r = scheduleNext({ correct: false, repetitions: 5, ease: 1.4, intervalDays: 20 });
    expect(r.intervalDays).toBe(1);
    expect(r.repetitions).toBe(0);
    expect(r.ease).toBeCloseTo(1.3, 5); // 1.4 - 0.2 floored at 1.3
  });
});

describe('daysBetween', () => {
  it('counts whole days, signed', () => {
    expect(daysBetween('2026-06-28', '2026-06-29')).toBe(1);
    expect(daysBetween('2026-06-28', '2026-06-28')).toBe(0);
    expect(daysBetween('2026-06-29', '2026-06-28')).toBe(-1);
    expect(daysBetween('2026-06-01', '2026-07-01')).toBe(30);
  });
});
