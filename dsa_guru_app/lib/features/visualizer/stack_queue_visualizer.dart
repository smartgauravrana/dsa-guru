import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';

enum _Mode { stack, queue }

/// Animated LIFO stack / FIFO queue. Cycles through a fixed script of
/// push/pop (or enqueue/dequeue) operations and loops, highlighting the active
/// end so the ordering rule is obvious.
class StackVisualizer extends StatelessWidget {
  const StackVisualizer({super.key});
  @override
  Widget build(BuildContext context) => const _SeqVisualizer(mode: _Mode.stack);
}

class QueueVisualizer extends StatelessWidget {
  const QueueVisualizer({super.key});
  @override
  Widget build(BuildContext context) => const _SeqVisualizer(mode: _Mode.queue);
}

class _Op {
  const _Op(this.push, this.value);
  final bool push; // true = push/enqueue, false = pop/dequeue
  final String value;
}

class _SeqVisualizer extends StatefulWidget {
  const _SeqVisualizer({required this.mode});
  final _Mode mode;

  @override
  State<_SeqVisualizer> createState() => _SeqVisualizerState();
}

class _SeqVisualizerState extends State<_SeqVisualizer> {
  static const _script = [
    _Op(true, 'A'),
    _Op(true, 'B'),
    _Op(true, 'C'),
    _Op(false, ''),
    _Op(true, 'D'),
    _Op(false, ''),
    _Op(false, ''),
  ];

  final List<String> _items = [];
  int _i = 0;
  String _label = '';
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 1300), (_) => _step());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _step() {
    if (!mounted) return;
    setState(() {
      if (_i >= _script.length) {
        _items.clear();
        _i = 0;
        _label = '';
        return;
      }
      final op = _script[_i++];
      final isStack = widget.mode == _Mode.stack;
      if (op.push) {
        _items.add(op.value);
        _label = isStack ? 'push(${op.value})' : 'enqueue(${op.value})';
      } else if (_items.isNotEmpty) {
        // Stack pops the last item; queue removes the first.
        final removed = isStack ? _items.removeLast() : _items.removeAt(0);
        _label = isStack ? 'pop() → $removed' : 'dequeue() → $removed';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isStack = widget.mode == _Mode.stack;
    return Column(
      children: [
        SizedBox(
          height: 150,
          child: isStack ? _buildStack() : _buildQueue(),
        ),
        const SizedBox(height: AppSpacing.md),
        _OpLabel(label: _label.isEmpty ? (isStack ? 'LIFO' : 'FIFO') : _label),
      ],
    );
  }

  Widget _buildStack() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        for (var i = _items.length - 1; i >= 0; i--)
          _Box(
            label: _items[i],
            highlight: i == _items.length - 1, // top
            tag: i == _items.length - 1 ? 'top' : null,
          ),
        Container(
          width: 120,
          height: 3,
          margin: const EdgeInsets.only(top: 2),
          color: AppColors.hairline,
        ),
      ],
    );
  }

  Widget _buildQueue() {
    return Center(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var i = 0; i < _items.length; i++)
            _Box(
              label: _items[i],
              highlight: i == 0, // front
              tag: i == 0 ? 'front' : (i == _items.length - 1 ? 'back' : null),
              horizontal: true,
            ),
          if (_items.isEmpty)
            Text('empty', style: AppType.bodySm.copyWith(color: AppColors.ash)),
        ],
      ),
    );
  }
}

class _Box extends StatelessWidget {
  const _Box({
    required this.label,
    required this.highlight,
    this.tag,
    this.horizontal = false,
  });

  final String label;
  final bool highlight;
  final String? tag;
  final bool horizontal;

  @override
  Widget build(BuildContext context) {
    final box = AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      width: 56,
      height: 38,
      alignment: Alignment.center,
      margin: EdgeInsets.all(horizontal ? 3 : 2),
      decoration: BoxDecoration(
        color: highlight ? AppColors.primary : AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: highlight ? AppColors.primaryActive : AppColors.hairline,
          width: highlight ? 2 : 1,
        ),
      ),
      child: Text(
        label,
        style: AppType.bodyStrong.copyWith(
          color: highlight ? AppColors.onPrimary : AppColors.ink,
        ),
      ),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (tag != null && !horizontal)
          Text(tag!, style: AppType.captionXs(AppColors.mute)),
        box,
        if (tag != null && horizontal)
          Text(tag!, style: AppType.captionXs(AppColors.mute)),
      ],
    );
  }
}

class _OpLabel extends StatelessWidget {
  const _OpLabel({required this.label});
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
        child: Text(label, style: AppType.mono(size: 13, color: AppColors.onDark)),
      ),
    );
  }
}
