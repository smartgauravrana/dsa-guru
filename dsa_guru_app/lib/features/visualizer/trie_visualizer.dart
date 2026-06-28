import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';

/// Animated prefix tree (trie). Walks a sequence of words letter by letter,
/// lighting the path from the root and reusing the shared prefix each time —
/// 'car', 'cart', and 'cat' all travel c → a together before branching. The
/// node where a word ends is flagged green. Loops.
class TrieVisualizer extends StatefulWidget {
  const TrieVisualizer({super.key});

  @override
  State<TrieVisualizer> createState() => _TrieVisualizerState();
}

// One trie node: a letter at a fixed position, optionally a word boundary.
class _Node {
  const _Node(this.char, this.pos, {this.isEnd = false});
  final String char;
  final Offset pos; // normalized
  final bool isEnd;
}

class _Frame {
  const _Frame(this.path, this.label, {this.complete = false});
  final List<String> path; // node ids walked so far (includes 'root')
  final String label;
  final bool complete; // last node is a word boundary just reached
}

class _TrieVisualizerState extends State<TrieVisualizer> {
  // Fixed trie for: car, cart, cat, do, dog.
  static const _nodes = <String, _Node>{
    'root': _Node('•', Offset(0.5, 0.08)),
    'c': _Node('c', Offset(0.30, 0.30)),
    'd': _Node('d', Offset(0.74, 0.30)),
    'ca': _Node('a', Offset(0.22, 0.53)),
    'do': _Node('o', Offset(0.74, 0.53), isEnd: true),
    'car': _Node('r', Offset(0.12, 0.76), isEnd: true),
    'cat': _Node('t', Offset(0.34, 0.76), isEnd: true),
    'dog': _Node('g', Offset(0.74, 0.76), isEnd: true),
    'cart': _Node('t', Offset(0.12, 0.97), isEnd: true),
  };
  static const _edges = [
    ['root', 'c'],
    ['root', 'd'],
    ['c', 'ca'],
    ['d', 'do'],
    ['ca', 'car'],
    ['ca', 'cat'],
    ['car', 'cart'],
    ['do', 'dog'],
  ];

  // Each word as its root→leaf id path.
  static const _words = [
    ['root', 'c', 'ca', 'car'],
    ['root', 'c', 'ca', 'car', 'cart'],
    ['root', 'c', 'ca', 'cat'],
    ['root', 'd', 'do'],
    ['root', 'd', 'do', 'dog'],
  ];

  late final List<_Frame> _frames = _buildFrames();
  int _step = 0;
  Timer? _timer;

  static List<_Frame> _buildFrames() {
    final frames = <_Frame>[];
    for (final path in _words) {
      final word = path.skip(1).map((id) => _nodes[id]!.char).join();
      for (var k = 2; k <= path.length; k++) {
        final prefix = path.sublist(0, k);
        final walked = prefix.skip(1).map((id) => _nodes[id]!.char).join();
        final atEnd = k == path.length;
        frames.add(_Frame(
          prefix,
          atEnd ? 'insert "$word" → ends here' : 'insert "$word": $walked',
          complete: atEnd,
        ));
      }
    }
    return frames;
  }

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 850), (_) {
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
          height: 210,
          width: double.infinity,
          child: CustomPaint(
            painter: _TriePainter(nodes: _nodes, edges: _edges, frame: frame),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        _StatusChip(label: frame.label),
      ],
    );
  }
}

class _TriePainter extends CustomPainter {
  _TriePainter({required this.nodes, required this.edges, required this.frame});

  final Map<String, _Node> nodes;
  final List<List<String>> edges;
  final _Frame frame;

  @override
  void paint(Canvas canvas, Size size) {
    Offset p(String id) =>
        Offset(nodes[id]!.pos.dx * size.width, nodes[id]!.pos.dy * size.height);

    // An edge is on the walked path if both endpoints are consecutive in it.
    bool onPath(String a, String b) {
      final i = frame.path.indexOf(a);
      return i >= 0 && i + 1 < frame.path.length && frame.path[i + 1] == b;
    }

    for (final e in edges) {
      final lit = onPath(e[0], e[1]);
      canvas.drawLine(
        p(e[0]),
        p(e[1]),
        Paint()
          ..color = lit ? AppColors.primaryActive : AppColors.hairline
          ..strokeWidth = lit ? 3 : 2,
      );
    }

    final active = frame.path.last;
    const r = 16.0;
    for (final entry in nodes.entries) {
      final id = entry.key;
      final node = entry.value;
      final isActive = id == active;
      final onWalk = frame.path.contains(id);
      // The active node turns green the moment it completes a word.
      final endHere = isActive && frame.complete && node.isEnd;

      final fill = endHere
          ? AppColors.accentGreenSoft
          : isActive
              ? AppColors.primary
              : onWalk
                  ? AppColors.primary.withValues(alpha: 0.18)
                  : AppColors.surfaceCard;
      final stroke = endHere
          ? AppColors.accentGreen
          : isActive
              ? AppColors.primaryActive
              : onWalk
                  ? AppColors.primaryActive
                  : AppColors.hairline;

      canvas.drawCircle(p(id), r, Paint()..color = fill);
      canvas.drawCircle(
        p(id),
        r,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = isActive ? 3 : 1.5
          ..color = stroke,
      );

      final tp = TextPainter(
        text: TextSpan(
          text: node.char,
          style: AppType.bodyStrong.copyWith(
            color: isActive && !endHere ? AppColors.onPrimary : AppColors.ink,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, p(id) - Offset(tp.width / 2, tp.height / 2));

      // A small tick marks nodes that finish a word.
      if (node.isEnd && !isActive) {
        final dot = Paint()..color = AppColors.accentGreen;
        canvas.drawCircle(p(id) + const Offset(12, -12), 3, dot);
      }
    }
  }

  @override
  bool shouldRepaint(_TriePainter old) => old.frame != frame;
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
