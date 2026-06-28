import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';

/// Animated backtracking over the subset tree of {1, 2, 3}. A depth-first walk
/// shows the three-beat rhythm: CHOOSE an element (descend a branch), EXPLORE
/// deeper, then UN-CHOOSE (the path visibly shrinks) before trying the next
/// sibling. Every node is itself a recorded subset. Loops.
class BacktrackingVisualizer extends StatefulWidget {
  const BacktrackingVisualizer({super.key});

  @override
  State<BacktrackingVisualizer> createState() =>
      _BacktrackingVisualizerState();
}

// A node in the subset tree: the subset it represents at a fixed position.
class _Node {
  const _Node(this.subset, this.pos);
  final List<int> subset;
  final Offset pos; // normalized
}

class _Frame {
  const _Frame(this.active, this.label, {this.unchoose = false});
  final String active; // node id
  final String label;
  final bool unchoose; // backtrack step (un-choose) vs. choose/record
}

class _BacktrackingVisualizerState extends State<BacktrackingVisualizer> {
  static const _nodes = <String, _Node>{
    'root': _Node([], Offset(0.5, 0.10)),
    '1': _Node([1], Offset(0.22, 0.40)),
    '2': _Node([2], Offset(0.5, 0.40)),
    '3': _Node([3], Offset(0.78, 0.40)),
    '12': _Node([1, 2], Offset(0.13, 0.70)),
    '13': _Node([1, 3], Offset(0.31, 0.70)),
    '23': _Node([2, 3], Offset(0.5, 0.70)),
    '123': _Node([1, 2, 3], Offset(0.13, 0.95)),
  };
  // Parent → ordered children (the choices explored from each node).
  static const _children = <String, List<String>>{
    'root': ['1', '2', '3'],
    '1': ['12', '13'],
    '2': ['23'],
    '12': ['123'],
  };

  late final List<_Frame> _frames = _buildFrames();
  int _step = 0;
  Timer? _timer;

  // A pre-order DFS, emitting a "choose/record" frame on entry and an
  // "un-choose" frame when a branch is exhausted.
  static List<_Frame> _buildFrames() {
    final frames = <_Frame>[];
    void visit(String id) {
      final subset = _nodes[id]!.subset;
      frames.add(_Frame(
        id,
        id == 'root'
            ? 'start: path = { }'
            : 'choose ${subset.last} → record {${subset.join(', ')}}',
      ));
      for (final child in _children[id] ?? const <String>[]) {
        visit(child);
      }
      if (id != 'root') {
        frames.add(_Frame(id, 'un-choose ${subset.last} → backtrack',
            unchoose: true));
      }
    }

    visit('root');
    return frames;
  }

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 950), (_) {
      if (!mounted) return;
      setState(() => _step = (_step + 1) % _frames.length);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  // The root→active branch — the live recursion path ("the stack").
  List<String> _pathTo(String id) {
    final path = [id];
    var cur = id;
    while (cur != 'root') {
      final parent = _children.entries
          .firstWhere((e) => e.value.contains(cur))
          .key;
      path.insert(0, parent);
      cur = parent;
    }
    return path;
  }

  @override
  Widget build(BuildContext context) {
    final frame = _frames[_step];
    final path = _pathTo(frame.active);
    final subset = _nodes[frame.active]!.subset;
    return Column(
      children: [
        SizedBox(
          height: 210,
          width: double.infinity,
          child: CustomPaint(
            painter: _BacktrackPainter(
              nodes: _nodes,
              children: _children,
              path: path.toSet(),
              active: frame.active,
              unchoose: frame.unchoose,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        _StatusChip(
          label: frame.unchoose
              ? frame.label
              : 'path = [${subset.join(', ')}]',
        ),
      ],
    );
  }
}

class _BacktrackPainter extends CustomPainter {
  _BacktrackPainter({
    required this.nodes,
    required this.children,
    required this.path,
    required this.active,
    required this.unchoose,
  });

  final Map<String, _Node> nodes;
  final Map<String, List<String>> children;
  final Set<String> path;
  final String active;
  final bool unchoose;

  @override
  void paint(Canvas canvas, Size size) {
    Offset p(String id) =>
        Offset(nodes[id]!.pos.dx * size.width, nodes[id]!.pos.dy * size.height);

    for (final entry in children.entries) {
      for (final child in entry.value) {
        final lit = path.contains(entry.key) && path.contains(child);
        canvas.drawLine(
          p(entry.key),
          p(child),
          Paint()
            ..color = lit ? AppColors.primaryActive : AppColors.hairline
            ..strokeWidth = lit ? 3 : 2,
        );
      }
    }

    for (final entry in nodes.entries) {
      final id = entry.key;
      final node = entry.value;
      final isActive = id == active;
      final onPath = path.contains(id);

      // Active node is yellow while choosing, red-tinted while un-choosing.
      final fill = isActive
          ? (unchoose ? AppColors.accentRedSoft : AppColors.primary)
          : onPath
              ? AppColors.primary.withValues(alpha: 0.18)
              : AppColors.surfaceCard;
      final stroke = isActive
          ? (unchoose ? AppColors.accentRed : AppColors.primaryActive)
          : onPath
              ? AppColors.primaryActive
              : AppColors.hairline;

      final label = node.subset.isEmpty ? '{ }' : '{${node.subset.join(',')}}';
      final tp = TextPainter(
        text: TextSpan(
          text: label,
          style: AppType.mono(
            size: 11,
            color: isActive && !unchoose ? AppColors.onPrimary : AppColors.ink,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      final rect = RRect.fromRectAndRadius(
        Rect.fromCenter(
            center: p(id), width: tp.width + 18, height: tp.height + 12),
        const Radius.circular(AppRadii.md),
      );
      canvas.drawRRect(rect, Paint()..color = fill);
      canvas.drawRRect(
        rect,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = isActive ? 2.5 : 1.5
          ..color = stroke,
      );
      tp.paint(canvas, p(id) - Offset(tp.width / 2, tp.height / 2));
    }
  }

  @override
  bool shouldRepaint(_BacktrackPainter old) =>
      old.active != active || old.unchoose != unchoose;
}

/// Dark mono status pill shared across the topic visualizers.
class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 200),
      child: Container(
        key: ValueKey(label),
        padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md, vertical: AppSpacing.sm),
        decoration: BoxDecoration(
          color: AppColors.surfaceDark,
          borderRadius: BorderRadius.circular(AppSpacing.xs + 2),
        ),
        child:
            Text(label, style: AppType.mono(size: 12, color: AppColors.onDark)),
      ),
    );
  }
}
