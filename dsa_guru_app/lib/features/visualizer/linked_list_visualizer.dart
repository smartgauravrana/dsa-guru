import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';

/// Animated singly linked list. A `current` pointer hops node → node following
/// each `next` reference, then wraps — showing that traversal is sequential
/// (unlike an array, you can't jump to an index).
class LinkedListVisualizer extends StatefulWidget {
  const LinkedListVisualizer({super.key, this.values = const [7, 1, 4, 9, 2]});

  final List<int> values;

  @override
  State<LinkedListVisualizer> createState() => _LinkedListVisualizerState();
}

class _LinkedListVisualizerState extends State<LinkedListVisualizer> {
  int _current = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 1100), (_) {
      if (!mounted) return;
      setState(() => _current = (_current + 1) % (widget.values.length + 1));
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final atNull = _current == widget.values.length;
    return Column(
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (var i = 0; i < widget.values.length; i++) ...[
                _Node(value: '${widget.values[i]}', active: i == _current),
                const _Arrow(),
              ],
              _NullNode(active: atNull),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Container(
          padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md, vertical: AppSpacing.sm),
          decoration: BoxDecoration(
            color: AppColors.surfaceDark,
            borderRadius: BorderRadius.circular(AppSpacing.xs + 2),
          ),
          child: Text(
            atNull
                ? 'current = null   // reached the end'
                : 'current → ${widget.values[_current]}   // current = current.next',
            style: AppType.mono(size: 13, color: AppColors.onDark),
          ),
        ),
      ],
    );
  }
}

class _Node extends StatelessWidget {
  const _Node({required this.value, required this.active});
  final String value;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: 14,
          child: active
              ? Text('current', style: AppType.captionXs(AppColors.primaryActive))
              : null,
        ),
        AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          decoration: BoxDecoration(
            color: active ? AppColors.primary : AppColors.surfaceCard,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(
              color: active ? AppColors.primaryActive : AppColors.hairline,
              width: active ? 2 : 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 34,
                height: 38,
                alignment: Alignment.center,
                child: Text(value,
                    style: AppType.bodyStrong.copyWith(
                        color: active ? AppColors.onPrimary : AppColors.ink)),
              ),
              Container(
                width: 18,
                height: 38,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  border: Border(
                    left: BorderSide(
                      color: active ? AppColors.primaryActive : AppColors.hairline,
                    ),
                  ),
                ),
                child: Icon(Icons.circle,
                    size: 6,
                    color: active ? AppColors.onPrimary : AppColors.mute),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Arrow extends StatelessWidget {
  const _Arrow();
  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.only(top: 14),
      child: Icon(Icons.arrow_forward, size: 16, color: AppColors.mute),
    );
  }
}

class _NullNode extends StatelessWidget {
  const _NullNode({required this.active});
  final bool active;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Text('null',
          style: AppType.mono(
              size: 13,
              color: active ? AppColors.accentRed : AppColors.ash)),
    );
  }
}
