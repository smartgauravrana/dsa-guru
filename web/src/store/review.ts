/**
 * Spaced-repetition deck. Solving a problem schedules a recall card; grading a
 * card reschedules it via the SM-2-lite rule. Ports ReviewItem + ReviewNotifier
 * and persists under the same key/shape ("review_items_v1").
 */
import { create } from 'zustand';

import type { Problem } from '../api/types';
import { addDays, daysBetween, today } from './day';
import { scheduleNext } from './srs';

const KEY = 'review_items_v1';

export interface ReviewItem {
  problemId: string;
  topicId: string;
  title: string;
  /** The pattern id this card drills (e.g. "two-pointers"). */
  pattern: string;
  /** Day-stamp ("yyyy-mm-dd") this card is next due. */
  dueDate: string;
  intervalDays: number;
  ease: number;
  repetitions: number;
}

function load(): ReviewItem[] {
  try {
    const raw = localStorage.getItem(KEY);
    if (!raw) return [];
    return JSON.parse(raw) as ReviewItem[];
  } catch {
    return [];
  }
}

function persist(items: ReviewItem[]) {
  localStorage.setItem(KEY, JSON.stringify(items));
}

interface ReviewStore {
  items: ReviewItem[];
  /** Adds a recall card for a problem (due today). No-op if already present. */
  schedule: (problem: Problem, topicId: string) => void;
  /** Reschedules a card after the user recalls (or fails to recall) it. */
  grade: (problemId: string, correct: boolean) => void;
  dueItems: () => ReviewItem[];
}

export const useReview = create<ReviewStore>((set, get) => ({
  items: load(),

  schedule: (problem, topicId) => {
    const cur = get().items;
    if (cur.some((r) => r.problemId === problem.id)) return;
    const next: ReviewItem[] = [
      ...cur,
      {
        problemId: problem.id,
        topicId,
        title: problem.title,
        pattern: problem.pattern,
        dueDate: today(),
        intervalDays: 1,
        ease: 2.5,
        repetitions: 0,
      },
    ];
    persist(next);
    set({ items: next });
  },

  grade: (problemId, correct) => {
    const t = today();
    const next = get().items.map((item) => {
      if (item.problemId !== problemId) return item;
      const r = scheduleNext({
        correct,
        repetitions: item.repetitions,
        ease: item.ease,
        intervalDays: item.intervalDays,
      });
      return {
        ...item,
        intervalDays: r.intervalDays,
        ease: r.ease,
        repetitions: r.repetitions,
        dueDate: addDays(t, r.intervalDays),
      };
    });
    persist(next);
    set({ items: next });
  },

  dueItems: () => {
    const t = today();
    return get().items.filter((item) => daysBetween(item.dueDate, t) >= 0);
  },
}));
