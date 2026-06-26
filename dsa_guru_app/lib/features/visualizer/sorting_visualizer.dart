import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';

/// Animated bubble sort over a row of bars. Highlights the two bars being
/// compared, locks the sorted tail in green, and loops. Makes the O(n²)
/// "bubble the largest to the end each pass" idea visible.
class SortingVisualizer extends StatefulWidget {
  const SortingVisualizer({super.key, this.values = const [5, 2, 8, 1, 6, 3, 7]});

  final List<int> values;

  @override
  State<SortingVisualizer> createState() => _SortingVisualizerState();
}

class _Frame {
  const _Frame(this.arr, this.a, this.b, this.sortedFrom);
  final List<int> arr;
  final int a;
  final int b;
  final int sortedFrom;
}

class _SortingVisualizerState extends State<SortingVisualizer> {
  late final List<_Frame> _frames = _build();
  int _i = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 650), (_) {
      if (!mounted) return;
      setState(() => _i = (_i + 1) % _frames.length);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  List<_Frame> _build() {
    final arr = [...widget.values];
    final n = arr.length;
    final frames = <_Frame>[];
    for (var i = 0; i < n - 1; i++) {
      for (var j = 0; j < n - 1 - i; j++) {
        frames.add(_Frame([...arr], j, j + 1, n - i));
        if (arr[j] > arr[j + 1]) {
          final t = arr[j];
          arr[j] = arr[j + 1];
          arr[j + 1] = t;
        }
      }
    }
    frames.add(_Frame([...arr], -1, -1, 0)); // fully sorted
    return frames;
  }

  @override
  Widget build(BuildContext context) {
    final f = _frames[_i];
    final maxVal = widget.values.reduce((a, b) => a > b ? a : b);
    return Column(
      children: [
        SizedBox(
          height: 120,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (var k = 0; k < f.arr.length; k++)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: _bar(f, k, maxVal),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          f.a < 0 ? 'sorted ✓' : 'compare ${f.arr[f.a]} and ${f.arr[f.b]}',
          style: AppType.mono(size: 12, color: AppColors.charcoal),
        ),
      ],
    );
  }

  Widget _bar(_Frame f, int k, int maxVal) {
    final comparing = k == f.a || k == f.b;
    final sorted = f.sortedFrom != 0 ? k >= f.sortedFrom : f.a < 0;
    final color = comparing
        ? AppColors.primary
        : sorted
            ? AppColors.accentGreen
            : AppColors.stone;
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          height: 20 + (f.arr[k] / maxVal) * 80,
          decoration: BoxDecoration(
            color: color,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
          ),
        ),
        const SizedBox(height: 4),
        Text('${f.arr[k]}', style: AppType.captionXs(AppColors.mute)),
      ],
    );
  }
}
