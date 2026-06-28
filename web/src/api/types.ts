/**
 * TypeScript shapes for the content API, transcribed from the Flutter data
 * models (lib/data/models/) and the Hono backend payloads. The JSON is consumed
 * as-is; these are structural types, not classes.
 */

export type Difficulty =
  | 'beginner'
  | 'intermediate'
  | 'advanced'
  | 'easy'
  | 'medium'
  | 'hard';

export const difficultyLabel: Record<Difficulty, string> = {
  beginner: 'Beginner',
  intermediate: 'Intermediate',
  advanced: 'Advanced',
  easy: 'Easy',
  medium: 'Medium',
  hard: 'Hard',
};

export type CalloutKind = 'info' | 'success' | 'warning' | 'note';

export interface CodeSnippet {
  language: string;
  content: string;
}

export interface Callout {
  kind: CalloutKind;
  text: string;
}

export interface ConceptCard {
  heading: string;
  body: string;
  code?: CodeSnippet | null;
  callout?: Callout | null;
  /** Key identifying an animated visualizer to embed (e.g. "two-pointer"). */
  visualizer?: string | null;
}

export type QuestionType = 'mcq' | 'predictOutput' | 'fillBlank' | 'patternMatch';

export interface Blank {
  answer: string;
  accept: string[];
}

export interface Question {
  type: QuestionType;
  prompt: string;
  explanation: string;
  code?: CodeSnippet | null;
  // choice types
  options?: string[];
  correctIndex?: number | null;
  // fillBlank
  codeTemplate?: string | null;
  blanks?: Blank[];
}

export interface Lesson {
  id: string;
  title: string;
  estMinutes: number;
  cards: ConceptCard[];
  quiz: Question[];
}

export interface Complexity {
  time: string;
  space: string;
}

export interface Solution {
  language: string;
  content: string;
  walkthrough: string;
  complexity?: Complexity | null;
}

export interface Problem {
  id: string;
  title: string;
  difficulty: Difficulty;
  pattern: string;
  realWorld: string;
  statement: string;
  hints: string[];
  questions: Question[];
  solution: Solution;
}

export interface Topic {
  id: string;
  title: string;
  blurb: string;
  difficulty: Difficulty;
  patterns: string[];
  lessons: Lesson[];
  problems: Problem[];
}

export interface TopicSummary {
  id: string;
  title: string;
  blurb: string;
  difficulty: Difficulty;
  order: number;
  patterns: string[];
  lessonCount: number;
  problemCount: number;
  available: boolean;
}

export interface Track {
  id: string;
  title: string;
  blurb: string;
  order: number;
  topics: TopicSummary[];
}

export interface Curriculum {
  tracks: Track[];
}

export interface Pattern {
  id: string;
  name: string;
  whenToUse: string;
  telltaleSigns: string[];
  template: string;
  complexity?: Complexity | null;
}

/** /patterns returns { version, patterns: Pattern[] }. */
export interface PatternsResponse {
  version: number;
  patterns: Pattern[];
}

/** Flat list of every topic across all tracks, in display order. */
export function allTopics(c: Curriculum): TopicSummary[] {
  return c.tracks.flatMap((t) => t.topics);
}

/** Choice questions show options + correctIndex; fillBlank shows a template. */
export function isChoice(q: Question): boolean {
  return q.type === 'mcq' || q.type === 'predictOutput' || q.type === 'patternMatch';
}
