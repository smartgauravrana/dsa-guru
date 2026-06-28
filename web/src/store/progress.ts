/**
 * Progress + gamification store (XP, level, streak, daily goal, completed sets).
 * Ports UserProgress + ProgressNotifier from the Flutter app and persists to
 * localStorage under the SAME key/shape ("user_progress_v1") used there.
 */
import { create } from 'zustand';

import { daysBetween, today } from './day';

const KEY = 'user_progress_v1';

export interface UserProgress {
  xp: number;
  streak: number;
  lastActiveDay: string | null;
  dailyGoal: number;
  goalProgressDay: string | null;
  goalProgressCount: number;
  completedLessons: string[];
  completedProblems: string[];
}

const initial: UserProgress = {
  xp: 0,
  streak: 0,
  lastActiveDay: null,
  dailyGoal: 3,
  goalProgressDay: null,
  goalProgressCount: 0,
  completedLessons: [],
  completedProblems: [],
};

function load(): UserProgress {
  try {
    const raw = localStorage.getItem(KEY);
    if (!raw) return initial;
    return { ...initial, ...JSON.parse(raw) };
  } catch {
    return initial;
  }
}

function persist(p: UserProgress) {
  localStorage.setItem(KEY, JSON.stringify(p));
}

// Derived helpers (mirror UserProgress getters).
export const level = (p: UserProgress) => 1 + Math.floor(p.xp / 250);
export const xpIntoLevel = (p: UserProgress) => p.xp % 250;
export const xpForLevel = 250;

interface ProgressStore {
  progress: UserProgress;
  /** Records an activity today: advances/resets streak, bumps goal, awards XP. */
  registerActivity: (xp?: number) => void;
  completeLesson: (lessonId: string, xp?: number) => void;
  completeProblem: (problemId: string, xp?: number) => void;
  goalMetToday: () => boolean;
}

export const useProgress = create<ProgressStore>((set, get) => ({
  progress: load(),

  registerActivity: (xp = 0) => {
    const t = today();
    const cur = get().progress;
    let streak = cur.streak;

    const last = cur.lastActiveDay;
    if (last == null) {
      streak = 1;
    } else if (last !== t) {
      const gap = daysBetween(last, t);
      streak = gap === 1 ? cur.streak + 1 : 1;
    }

    const goalCount = cur.goalProgressDay === t ? cur.goalProgressCount + 1 : 1;

    const next: UserProgress = {
      ...cur,
      xp: cur.xp + xp,
      streak,
      lastActiveDay: t,
      goalProgressDay: t,
      goalProgressCount: goalCount,
    };
    persist(next);
    set({ progress: next });
  },

  completeLesson: (lessonId, xp = 20) => {
    const cur = get().progress;
    const already = cur.completedLessons.includes(lessonId);
    const next: UserProgress = {
      ...cur,
      completedLessons: already
        ? cur.completedLessons
        : [...cur.completedLessons, lessonId],
    };
    set({ progress: next });
    get().registerActivity(already ? 0 : xp);
  },

  completeProblem: (problemId, xp = 40) => {
    const cur = get().progress;
    const already = cur.completedProblems.includes(problemId);
    const next: UserProgress = {
      ...cur,
      completedProblems: already
        ? cur.completedProblems
        : [...cur.completedProblems, problemId],
    };
    set({ progress: next });
    get().registerActivity(already ? 0 : xp);
  },

  goalMetToday: () => {
    const p = get().progress;
    return p.goalProgressDay === today() && p.goalProgressCount >= p.dailyGoal;
  },
}));
