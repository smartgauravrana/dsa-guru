/**
 * Day-stamp helpers ("yyyy-mm-dd") used for streaks and spaced repetition.
 * Ported from util/day.dart. Working at day granularity keeps streak/review
 * math simple and timezone-local.
 */

export function dayStamp(d: Date): string {
  const m = `${d.getMonth() + 1}`.padStart(2, '0');
  const day = `${d.getDate()}`.padStart(2, '0');
  return `${d.getFullYear()}-${m}-${day}`;
}

export function today(): string {
  return dayStamp(new Date());
}

export function parseDay(stamp: string): Date {
  const [y, m, d] = stamp.split('-').map(Number);
  return new Date(y, m - 1, d);
}

/** Whole-day difference b - a (negative if b is before a). */
export function daysBetween(a: string, b: string): number {
  const MS = 24 * 60 * 60 * 1000;
  return Math.round((parseDay(b).getTime() - parseDay(a).getTime()) / MS);
}

export function addDays(stamp: string, days: number): string {
  const d = parseDay(stamp);
  d.setDate(d.getDate() + days);
  return dayStamp(d);
}
