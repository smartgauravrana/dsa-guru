import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';

/// Animated binary tree with a depth-first (pre-order) traversal: highlights
/// nodes in visit order (root → left subtree → right subtree) and loops.
class BinaryTreeVisualizer extends StatefulWidget {
  const BinaryTreeVisualizer({super.key});

  @override
  State<BinaryTreeVisualizer> createState() => _BinaryTreeVisualizerState();
}

class _BinaryTreeVisualizerState extends State<BinaryTreeVisualizer> {
  // Pre-order visit sequence for the fixed 7-node tree.
  static const _order = [1, 2, 4, 5, 3, 6, 7];
  int _step = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 950), (_) {
      if (!mounted) return;
      setState(() => _step = (_step + 1) % _order.length);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final visited = _order.sublist(0, _step + 1).toSet();
    final active = _order[_step];
    return Column(
      children: [
        SizedBox(
          height: 180,
          width: double.infinity,
          child: CustomPaint(
            painter: _TreePainter(active: active, visited: visited),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Container(
          padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md, vertical: AppSpacing.sm),
          decoration: BoxDecoration(
            color: AppColors.surfaceDark,
            borderRadius: BorderRadius.circular(AppSpacing.xs + 2),
          ),
          child: Text(
            'visit order: ${_order.sublist(0, _step + 1).join(' → ')}',
            style: AppType.mono(size: 12, color: AppColors.onDark),
          ),
        ),
      ],
    );
  }
}

class _TreePainter extends CustomPainter {
  _TreePainter({required this.active, required this.visited});

  final int active;
  final Set<int> visited;

  // value -> normalized (x, y)
  static const _pos = {
    1: Offset(0.5, 0.15),
    2: Offset(0.27, 0.5),
    3: Offset(0.73, 0.5),
    4: Offset(0.13, 0.85),
    5: Offset(0.40, 0.85),
    6: Offset(0.60, 0.85),
    7: Offset(0.87, 0.85),
  };
  static const _edges = [
    [1, 2], [1, 3], [2, 4], [2, 5], [3, 6], [3, 7],
  ];

  @override
  void paint(Canvas canvas, Size size) {
    Offset p(int v) =>
        Offset(_pos[v]!.dx * size.width, _pos[v]!.dy * size.height);

    final edgePaint = Paint()
      ..color = AppColors.hairline
      ..strokeWidth = 2;
    for (final e in _edges) {
      canvas.drawLine(p(e[0]), p(e[1]), edgePaint);
    }

    const r = 18.0;
    for (final entry in _pos.entries) {
      final v = entry.key;
      final center = p(v);
      final isActive = v == active;
      final isVisited = visited.contains(v);
      final fill = Paint()
        ..color = isActive
            ? AppColors.primary
            : isVisited
                ? AppColors.accentGreenSoft
                : AppColors.surfaceCard;
      final border = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = isActive ? 3 : 1.5
        ..color = isActive
            ? AppColors.primaryActive
            : isVisited
                ? AppColors.accentGreen
                : AppColors.hairline;
      canvas.drawCircle(center, r, fill);
      canvas.drawCircle(center, r, border);

      final tp = TextPainter(
        text: TextSpan(
          text: '$v',
          style: AppType.bodyStrong.copyWith(
            color: isActive ? AppColors.onPrimary : AppColors.ink,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, center - Offset(tp.width / 2, tp.height / 2));
    }
  }

  @override
  bool shouldRepaint(_TreePainter old) =>
      old.active != active || old.visited.length != visited.length;
}
