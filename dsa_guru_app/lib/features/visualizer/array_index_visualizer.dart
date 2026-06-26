import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import 'array_cells.dart';

/// Demonstrates that array access is O(1): a read head jumps DIRECTLY to a
/// random index (never walking the array) and shows the value it lands on.
class ArrayIndexVisualizer extends StatefulWidget {
  const ArrayIndexVisualizer({
    super.key,
    this.values = const [12, 7, 25, 9, 30, 4],
  });

  final List<int> values;

  @override
  State<ArrayIndexVisualizer> createState() => _ArrayIndexVisualizerState();
}

class _ArrayIndexVisualizerState extends State<ArrayIndexVisualizer> {
  final _rng = math.Random();
  int _active = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 1300), (_) {
      if (!mounted) return;
      setState(() {
        int next;
        do {
          next = _rng.nextInt(widget.values.length);
        } while (next == _active && widget.values.length > 1);
        _active = next;
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final roles = [
      for (var i = 0; i < widget.values.length; i++)
        i == _active ? CellRole.active : CellRole.normal,
    ];
    return Column(
      children: [
        ArrayCells(values: widget.values, roles: roles),
        const SizedBox(height: AppSpacing.md),
        Container(
          padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md, vertical: AppSpacing.sm),
          decoration: BoxDecoration(
            color: AppColors.surfaceDark,
            borderRadius: BorderRadius.circular(AppSpacing.xs + 2),
          ),
          child: Text(
            'arr[$_active] → ${widget.values[_active]}   // jumped here directly, O(1)',
            style: AppType.mono(size: 13, color: AppColors.onDark),
          ),
        ),
      ],
    );
  }
}
