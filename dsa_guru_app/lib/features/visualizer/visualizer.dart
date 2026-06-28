import 'package:flutter/material.dart';

import 'array_index_visualizer.dart';
import 'backtracking_visualizer.dart';
import 'binary_tree_visualizer.dart';
import 'graph_visualizer.dart';
import 'hashmap_visualizer.dart';
import 'heap_visualizer.dart';
import 'linked_list_visualizer.dart';
import 'sorting_visualizer.dart';
import 'stack_queue_visualizer.dart';
import 'trie_visualizer.dart';
import 'two_pointer_visualizer.dart';

/// Maps a content-defined visualizer key (e.g. "two-pointer") to its animated
/// widget. Unknown keys render nothing.
class Visualizer extends StatelessWidget {
  const Visualizer({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context) {
    return switch (id) {
      'array-index' => const ArrayIndexVisualizer(),
      'two-pointer' => const TwoPointerVisualizer(),
      'stack' => const StackVisualizer(),
      'queue' => const QueueVisualizer(),
      'linked-list' => const LinkedListVisualizer(),
      'binary-tree' => const BinaryTreeVisualizer(),
      'sorting' => const SortingVisualizer(),
      'hashmap' => const HashMapVisualizer(),
      'heap' => const HeapVisualizer(),
      'trie' => const TrieVisualizer(),
      'backtracking' => const BacktrackingVisualizer(),
      'graph' => const GraphVisualizer(),
      _ => const SizedBox.shrink(),
    };
  }
}
