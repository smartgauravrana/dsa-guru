/** Maps a content-defined visualizer key to its animated component. Unknown
 * keys render nothing. Mirrors visualizer.dart. */
import type { FC } from 'react';

import { ArrayIndexVisualizer, TwoPointerVisualizer } from './array';
import {
  HashMapVisualizer,
  LinkedListVisualizer,
  QueueVisualizer,
  SortingVisualizer,
  StackVisualizer,
} from './linear';
import {
  BacktrackingVisualizer,
  BinaryTreeVisualizer,
  GraphVisualizer,
  HeapVisualizer,
  TrieVisualizer,
} from './graphs';

const REGISTRY: Record<string, FC> = {
  'array-index': ArrayIndexVisualizer,
  'two-pointer': TwoPointerVisualizer,
  stack: StackVisualizer,
  queue: QueueVisualizer,
  'linked-list': LinkedListVisualizer,
  'binary-tree': BinaryTreeVisualizer,
  sorting: SortingVisualizer,
  hashmap: HashMapVisualizer,
  heap: HeapVisualizer,
  trie: TrieVisualizer,
  backtracking: BacktrackingVisualizer,
  graph: GraphVisualizer,
};

export function Visualizer({ id }: { id: string }) {
  const Component = REGISTRY[id];
  return Component ? <Component /> : null;
}
