import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';

/// Animated breadth-first search over a small undirected graph. Each step
/// dequeues the front node (yellow), marks it visited (green), and enqueues its
/// undiscovered neighbours (blue) — making the expanding frontier and the
/// visited set explicit. Loops.
class GraphVisualizer extends StatefulWidget {
  const GraphVisualizer({super.key});

  @override
  State<GraphVisualizer> createState() => _GraphVisualizerState();
}

class _Frame {
  const _Frame(this.active, this.visited, this.queue, this.added, this.label);
  final int active; // node just dequeued (-1 = none yet)
  final Set<int> visited;
  final List<int> queue; // frontier after this step
  final Set<int> added; // neighbours enqueued this step (flash blue)
  final String label;
}

class _GraphVisualizerState extends State<GraphVisualizer> {
  static const _pos = [
    Offset(0.13, 0.5), // 0
    Offset(0.40, 0.22), // 1
    Offset(0.40, 0.78), // 2
    Offset(0.65, 0.12), // 3
    Offset(0.65, 0.5), // 4
    Offset(0.65, 0.88), // 5
    Offset(0.90, 0.5), // 6
  ];
  static const _edges = [
    [0, 1], [0, 2], [1, 3], [1, 4], [2, 4], [2, 5], [3, 6], [4, 6], [5, 6],
  ];
  static const _adj = {
    0: [1, 2],
    1: [0, 3, 4],
    2: [0, 4, 5],
    3: [1, 6],
    4: [1, 2, 6],
    5: [2, 6],
    6: [3, 4, 5],
  };

  late final List<_Frame> _frames = _buildFrames();
  int _step = 0;
  Timer? _timer;

  // Simulates BFS from node 0, snapshotting the queue/visited at each dequeue.
  static List<_Frame> _buildFrames() {
    final frames = <_Frame>[];
    final visited = <int>{};
    final discovered = <int>{0};
    final queue = <int>[0];
    frames.add(_Frame(-1, {}, List.of(queue), {0}, 'start BFS from 0'));
    while (queue.isNotEmpty) {
      final u = queue.removeAt(0);
      visited.add(u);
      final added = <int>{};
      for (final v in _adj[u]!) {
        if (!discovered.contains(v)) {
          discovered.add(v);
          queue.add(v);
          added.add(v);
        }
      }
      final tail = added.isEmpty
          ? 'no new neighbours'
          : 'enqueue ${added.join(', ')}';
      frames.add(_Frame(
        u,
        Set.of(visited),
        List.of(queue),
        added,
        'visit $u · $tail',
      ));
    }
    frames.add(_Frame(-1, Set.of(visited), const [], {}, 'queue empty → done'));
    return frames;
  }

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 1100), (_) {
      if (!mounted) return;
      setState(() => _step = (_step + 1) % _frames.length);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final frame = _frames[_step];
    return Column(
      children: [
        SizedBox(
          height: 180,
          width: double.infinity,
          child: CustomPaint(
            painter: _GraphPainter(pos: _pos, edges: _edges, frame: frame),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        _QueueRow(queue: frame.queue, added: frame.added),
        const SizedBox(height: AppSpacing.sm),
        _StatusChip(label: frame.label),
      ],
    );
  }
}

/// The live frontier, drawn front-to-back so FIFO order reads left-to-right.
class _QueueRow extends StatelessWidget {
  const _QueueRow({required this.queue, required this.added});
  final List<int> queue;
  final Set<int> added;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text('queue ', style: AppType.captionXs(AppColors.mute)),
        if (queue.isEmpty)
          Text('empty', style: AppType.captionXs(AppColors.ash))
        else
          for (var i = 0; i < queue.length; i++)
            AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              width: 26,
              height: 26,
              alignment: Alignment.center,
              margin: const EdgeInsets.symmetric(horizontal: 2),
              decoration: BoxDecoration(
                color: added.contains(queue[i])
                    ? AppColors.accentBlueSoft
                    : AppColors.surfaceCard,
                borderRadius: BorderRadius.circular(AppRadii.sm),
                border: Border.all(
                  color: i == 0 ? AppColors.primaryActive : AppColors.hairline,
                  width: i == 0 ? 2 : 1,
                ),
              ),
              child: Text(
                '${queue[i]}',
                style: AppType.mono(size: 12, color: AppColors.ink),
              ),
            ),
      ],
    );
  }
}

class _GraphPainter extends CustomPainter {
  _GraphPainter({required this.pos, required this.edges, required this.frame});

  final List<Offset> pos;
  final List<List<int>> edges;
  final _Frame frame;

  @override
  void paint(Canvas canvas, Size size) {
    Offset p(int i) => Offset(pos[i].dx * size.width, pos[i].dy * size.height);

    for (final e in edges) {
      // Light the edges along which the active node just discovered neighbours.
      final lit = (e[0] == frame.active && frame.added.contains(e[1])) ||
          (e[1] == frame.active && frame.added.contains(e[0]));
      canvas.drawLine(
        p(e[0]),
        p(e[1]),
        Paint()
          ..color = lit ? AppColors.accentBlue : AppColors.hairline
          ..strokeWidth = lit ? 3 : 2,
      );
    }

    final front = frame.queue.isNotEmpty ? frame.queue.first : -1;
    const r = 16.0;
    for (var i = 0; i < pos.length; i++) {
      final isActive = i == frame.active;
      final isVisited = frame.visited.contains(i);
      final inQueue = frame.queue.contains(i);

      final fill = isActive
          ? AppColors.primary
          : isVisited
              ? AppColors.accentGreenSoft
              : inQueue
                  ? AppColors.accentBlueSoft
                  : AppColors.surfaceCard;
      final stroke = isActive
          ? AppColors.primaryActive
          : isVisited
              ? AppColors.accentGreen
              : inQueue
                  ? AppColors.accentBlue
                  : AppColors.hairline;

      canvas.drawCircle(p(i), r, Paint()..color = fill);
      canvas.drawCircle(
        p(i),
        r,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = (isActive || i == front) ? 3 : 1.5
          ..color = stroke,
      );

      final tp = TextPainter(
        text: TextSpan(
          text: '$i',
          style: AppType.bodyStrong.copyWith(
            color: isActive ? AppColors.onPrimary : AppColors.ink,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, p(i) - Offset(tp.width / 2, tp.height / 2));
    }
  }

  @override
  bool shouldRepaint(_GraphPainter old) => old.frame != frame;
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
