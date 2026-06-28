import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';

/// Animated min-heap insertion. A new value lands in the last slot and
/// "sifts up", swapping with its parent while it is smaller, until the heap
/// property is restored. The array-backed tree and the sift path make the
/// parent/child index math (`(i-1)/2`) tangible. Loops.
class HeapVisualizer extends StatefulWidget {
  const HeapVisualizer({super.key});

  @override
  State<HeapVisualizer> createState() => _HeapVisualizerState();
}

class _Frame {
  const _Frame(this.heap, this.active, this.compare, this.label);

  final List<int> heap;
  final int active; // index of the value bubbling up (-1 = none)
  final int compare; // parent index being compared against (-1 = none)
  final String label;
}

class _HeapVisualizerState extends State<HeapVisualizer> {
  late final List<_Frame> _frames = _buildFrames();
  int _step = 0;
  Timer? _timer;

  // Simulates inserting 1 into a valid 7-node min-heap, recording each
  // compare/swap as a frame.
  static List<_Frame> _buildFrames() {
    final heap = [2, 4, 3, 8, 9, 6, 5];
    final frames = <_Frame>[
      _Frame(List.of(heap), -1, -1, 'valid min-heap'),
    ];
    heap.add(1);
    var i = heap.length - 1;
    frames.add(_Frame(List.of(heap), i, -1, 'insert 1 in the last slot'));
    while (i > 0) {
      final p = (i - 1) ~/ 2;
      frames.add(_Frame(List.of(heap), i, p, 'compare ${heap[i]} < ${heap[p]} ?'));
      if (heap[i] < heap[p]) {
        final t = heap[i];
        heap[i] = heap[p];
        heap[p] = t;
        i = p;
        frames.add(_Frame(List.of(heap), i, -1, 'smaller → swap up'));
      } else {
        break;
      }
    }
    frames.add(_Frame(List.of(heap), 0, -1, '1 is the new minimum'));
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
          height: 190,
          width: double.infinity,
          child: CustomPaint(painter: _HeapPainter(frame)),
        ),
        const SizedBox(height: AppSpacing.sm),
        _ArrayRow(frame: frame),
        const SizedBox(height: AppSpacing.sm),
        _StatusChip(label: frame.label),
      ],
    );
  }
}

/// The flat array the heap actually lives in, with the bubbling slot lit.
class _ArrayRow extends StatelessWidget {
  const _ArrayRow({required this.frame});
  final _Frame frame;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < frame.heap.length; i++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            width: 30,
            height: 30,
            alignment: Alignment.center,
            margin: const EdgeInsets.symmetric(horizontal: 2),
            decoration: BoxDecoration(
              color: i == frame.active
                  ? AppColors.primary
                  : i == frame.compare
                      ? AppColors.accentBlueSoft
                      : AppColors.surfaceCard,
              borderRadius: BorderRadius.circular(AppRadii.sm),
              border: Border.all(
                color: i == frame.active
                    ? AppColors.primaryActive
                    : i == frame.compare
                        ? AppColors.accentBlue
                        : AppColors.hairline,
                width: i == frame.active ? 2 : 1,
              ),
            ),
            child: Text(
              '${frame.heap[i]}',
              style: AppType.mono(size: 13, color: AppColors.ink),
            ),
          ),
      ],
    );
  }
}

class _HeapPainter extends CustomPainter {
  _HeapPainter(this.frame);

  final _Frame frame;

  // Normalized positions for a complete tree, indexed array-style.
  static const _pos = [
    Offset(0.5, 0.13),
    Offset(0.27, 0.42),
    Offset(0.73, 0.42),
    Offset(0.15, 0.71),
    Offset(0.39, 0.71),
    Offset(0.61, 0.71),
    Offset(0.85, 0.71),
    Offset(0.15, 0.95),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final heap = frame.heap;
    Offset p(int i) => Offset(_pos[i].dx * size.width, _pos[i].dy * size.height);

    // Edges connect each node to its parent (i-1)/2.
    for (var i = 1; i < heap.length; i++) {
      final parent = (i - 1) ~/ 2;
      final lit = (i == frame.active && parent == frame.compare) ||
          (parent == frame.active && i == frame.compare);
      canvas.drawLine(
        p(i),
        p(parent),
        Paint()
          ..color = lit ? AppColors.primaryActive : AppColors.hairline
          ..strokeWidth = lit ? 3 : 2,
      );
    }

    const r = 17.0;
    for (var i = 0; i < heap.length; i++) {
      final isActive = i == frame.active;
      final isCompare = i == frame.compare;
      canvas.drawCircle(
        p(i),
        r,
        Paint()
          ..color = isActive
              ? AppColors.primary
              : isCompare
                  ? AppColors.accentBlueSoft
                  : AppColors.surfaceCard,
      );
      canvas.drawCircle(
        p(i),
        r,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = isActive ? 3 : 1.5
          ..color = isActive
              ? AppColors.primaryActive
              : isCompare
                  ? AppColors.accentBlue
                  : AppColors.hairline,
      );

      final tp = TextPainter(
        text: TextSpan(
          text: '${heap[i]}',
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
  bool shouldRepaint(_HeapPainter old) => old.frame != frame;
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
