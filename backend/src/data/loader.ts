// Static JSON imports — bundled into the worker at build time. Cloudflare
// Workers have no filesystem, so we import the data rather than reading it.
import curriculum from '../../data/curriculum.json';
import bank from '../../data/bank.json';
import patterns from '../../data/patterns.json';
import arraysTwoPointers from '../../data/topics/arrays-two-pointers.json';
import hashingFrequency from '../../data/topics/hashing-frequency.json';
import slidingWindow from '../../data/topics/sliding-window.json';
import stacksQueues from '../../data/topics/stacks-queues.json';
import linkedLists from '../../data/topics/linked-lists.json';
import binaryTrees from '../../data/topics/binary-trees.json';
import graphsBfs from '../../data/topics/graphs-bfs.json';
import dynamicProgramming from '../../data/topics/dynamic-programming.json';
import binarySearch from '../../data/topics/binary-search.json';
import heapsPriorityQueues from '../../data/topics/heaps-priority-queues.json';
import tries from '../../data/topics/tries.json';
import backtracking from '../../data/topics/backtracking.json';
import greedy from '../../data/topics/greedy.json';
import intervals from '../../data/topics/intervals.json';
import advancedGraphs from '../../data/topics/advanced-graphs.json';
import bitManipulation from '../../data/topics/bit-manipulation.json';
// Problem-bank collections (Topic-shaped: no lessons, many problems).
import bankTwoPointers from '../../data/topics/bank-two-pointers.json';
import bankHashing from '../../data/topics/bank-hashing.json';
import bankSlidingWindow from '../../data/topics/bank-sliding-window.json';
import bankBinarySearch from '../../data/topics/bank-binary-search.json';
import bankLinkedList from '../../data/topics/bank-linked-list.json';
import bankTrees from '../../data/topics/bank-trees.json';
import bankGraphs from '../../data/topics/bank-graphs.json';
import bankDp from '../../data/topics/bank-dp.json';
import bankGreedy from '../../data/topics/bank-greedy.json';
import bankIntervals from '../../data/topics/bank-intervals.json';
import bankHeap from '../../data/topics/bank-heap.json';
import bankStack from '../../data/topics/bank-stack.json';
import bankBacktracking from '../../data/topics/bank-backtracking.json';
import bankTries from '../../data/topics/bank-tries.json';
import bankBitManipulation from '../../data/topics/bank-bit-manipulation.json';
import bankAdvancedGraphs from '../../data/topics/bank-advanced-graphs.json';

// Topic content keyed by id (roadmap topics + bank collections, both Topic-shaped).
const topics: Record<string, unknown> = {
  'arrays-two-pointers': arraysTwoPointers,
  'hashing-frequency': hashingFrequency,
  'sliding-window': slidingWindow,
  'stacks-queues': stacksQueues,
  'linked-lists': linkedLists,
  'binary-trees': binaryTrees,
  'graphs-bfs': graphsBfs,
  'dynamic-programming': dynamicProgramming,
  'binary-search': binarySearch,
  'heaps-priority-queues': heapsPriorityQueues,
  'tries': tries,
  'backtracking': backtracking,
  'greedy': greedy,
  'intervals': intervals,
  'advanced-graphs': advancedGraphs,
  'bit-manipulation': bitManipulation,
  'bank-two-pointers': bankTwoPointers,
  'bank-hashing': bankHashing,
  'bank-sliding-window': bankSlidingWindow,
  'bank-binary-search': bankBinarySearch,
  'bank-linked-list': bankLinkedList,
  'bank-trees': bankTrees,
  'bank-graphs': bankGraphs,
  'bank-dp': bankDp,
  'bank-greedy': bankGreedy,
  'bank-intervals': bankIntervals,
  'bank-heap': bankHeap,
  'bank-stack': bankStack,
  'bank-backtracking': bankBacktracking,
  'bank-tries': bankTries,
  'bank-bit-manipulation': bankBitManipulation,
  'bank-advanced-graphs': bankAdvancedGraphs,
};

export function getCurriculum(): unknown {
  return curriculum;
}

export function getBank(): unknown {
  return bank;
}

export function getPatterns(): unknown {
  return patterns;
}

export function getTopic(id: string): unknown | null {
  return topics[id] ?? null;
}
