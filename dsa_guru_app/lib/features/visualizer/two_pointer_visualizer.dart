import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import 'array_cells.dart';

/// Animated walkthrough of the converging two-pointer scan on a sorted array.
/// Auto-plays through the real algorithm steps and loops, so the learner can
/// watch the pointers move and the decision rule fire.
class TwoPointerVisualizer extends StatefulWidget {
  const TwoPointerVisualizer({
    super.key,
    this.values = const [1, 3, 4, 5, 7, 11],
    this.target = 9,
  });

  final List<int> values;
  final int target;

  @override
  State<TwoPointerVisualizer> createState() => _TwoPointerVisualizerState();
}

class _Step {
  const _Step({
    required this.left,
    required this.right,
    required this.sum,
    required this.label,
    required this.found,
  });
  final int left;
  final int right;
  final int sum;
  final String label;
  final bool found;
}

class _TwoPointerVisualizerState extends State<TwoPointerVisualizer> {
  late final List<_Step> _steps = _buildSteps();
  int _i = 0;
  Timer? _timer;
  bool _playing = true;

  @override
  void initState() {
    super.initState();
    _start();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _start() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(milliseconds: 1500), (_) {
      if (!mounted) return;
      setState(() => _i = (_i + 1) % _steps.length);
    });
  }

  void _toggle() {
    setState(() => _playing = !_playing);
    if (_playing) {
      _start();
    } else {
      _timer?.cancel();
    }
  }

  List<_Step> _buildSteps() {
    final v = widget.values;
    final steps = <_Step>[];
    var left = 0;
    var right = v.length - 1;
    while (left < right) {
      final sum = v[left] + v[right];
      if (sum == widget.target) {
        steps.add(_Step(
            left: left,
            right: right,
            sum: sum,
            label: '${v[left]} + ${v[right]} = $sum  ✓ found the pair!',
            found: true));
        break;
      }
      final tooSmall = sum < widget.target;
      steps.add(_Step(
        left: left,
        right: right,
        sum: sum,
        label: tooSmall
            ? '${v[left]} + ${v[right]} = $sum  <  ${widget.target}  →  move left ▶'
            : '${v[left]} + ${v[right]} = $sum  >  ${widget.target}  →  ◀ move right',
        found: false,
      ));
      if (tooSmall) {
        left++;
      } else {
        right--;
      }
    }
    return steps;
  }

  @override
  Widget build(BuildContext context) {
    final step = _steps[_i];
    final roles = [
      for (var i = 0; i < widget.values.length; i++)
        if (step.found && (i == step.left || i == step.right))
          CellRole.found
        else if (i == step.left)
          CellRole.left
        else if (i == step.right)
          CellRole.right
        else if (i < step.left || i > step.right)
          CellRole.discarded
        else
          CellRole.normal,
    ];

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('target = ${widget.target}',
                style: AppType.bodySmStrong.copyWith(color: AppColors.charcoal)),
            GestureDetector(
              onTap: _toggle,
              child: Icon(
                _playing ? Icons.pause_circle : Icons.play_circle,
                color: AppColors.primaryActive,
                size: 26,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        ArrayCells(values: widget.values, roles: roles),
        const SizedBox(height: AppSpacing.md),
        _PointerLegend(),
        const SizedBox(height: AppSpacing.md),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 220),
          child: Container(
            key: ValueKey(_i),
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md, vertical: AppSpacing.sm),
            decoration: BoxDecoration(
              color: step.found ? AppColors.accentGreenSoft : AppColors.surfaceSoft,
              borderRadius: BorderRadius.circular(AppSpacing.xs + 2),
            ),
            child: Text(
              step.label,
              textAlign: TextAlign.center,
              style: AppType.mono(
                size: 13,
                color: AppColors.ink,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _PointerLegend extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    Widget dot(Color c, String label) => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(3)),
            ),
            const SizedBox(width: 4),
            Text(label, style: AppType.captionSm.copyWith(color: AppColors.mute)),
          ],
        );
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        dot(AppColors.accentBlue, 'left'),
        const SizedBox(width: AppSpacing.lg),
        dot(AppColors.accentPurple, 'right'),
        const SizedBox(width: AppSpacing.lg),
        dot(AppColors.hairlineSoft, 'discarded'),
      ],
    );
  }
}
