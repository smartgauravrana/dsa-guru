/**
 * react-query hooks over the content API. These replace the Flutter
 * FutureProviders (curriculum/bank/topic/patterns) and give the same
 * cached/loading/error semantics. Content is immutable per session, so it is
 * cached aggressively.
 */
import { useQuery } from '@tanstack/react-query';

import { getJson } from './client';
import type { Curriculum, Pattern, PatternsResponse, Topic } from './types';

const CONTENT_OPTS = {
  staleTime: Infinity,
  gcTime: Infinity,
  retry: 1,
} as const;

export function useCurriculum() {
  return useQuery({
    queryKey: ['curriculum'],
    queryFn: () => getJson<Curriculum>('/curriculum'),
    ...CONTENT_OPTS,
  });
}

export function useBank() {
  return useQuery({
    queryKey: ['bank'],
    queryFn: () => getJson<Curriculum>('/bank'),
    ...CONTENT_OPTS,
  });
}

export function useTopic(id: string) {
  return useQuery({
    queryKey: ['topic', id],
    queryFn: () => getJson<Topic>(`/topics/${id}`),
    enabled: !!id,
    ...CONTENT_OPTS,
  });
}

export function usePatterns() {
  return useQuery({
    queryKey: ['patterns'],
    queryFn: async (): Promise<Pattern[]> => {
      const res = await getJson<PatternsResponse>('/patterns');
      return res.patterns ?? [];
    },
    ...CONTENT_OPTS,
  });
}
