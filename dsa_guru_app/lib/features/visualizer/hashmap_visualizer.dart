import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';

/// Animated hash map: inserts a sequence of keys one at a time, each landing in
/// bucket `key % buckets` (chaining on collision). Shows why lookups are O(1)
/// average — you jump straight to the bucket.
class HashMapVisualizer extends StatefulWidget {
  const HashMapVisualizer({
    super.key,
    this.keys = const [12, 7, 23, 5, 18, 9, 14],
    this.buckets = 5,
  });

  final List<int> keys;
  final int buckets;

  @override
  State<HashMapVisualizer> createState() => _HashMapVisualizerState();
}

class _HashMapVisualizerState extends State<HashMapVisualizer> {
  late List<List<int>> _table = List.generate(widget.buckets, (_) => []);
  int _i = 0;
  int? _activeBucket;
  int? _activeKey;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 1200), (_) => _step());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _step() {
    if (!mounted) return;
    setState(() {
      if (_i >= widget.keys.length) {
        _table = List.generate(widget.buckets, (_) => []);
        _i = 0;
        _activeBucket = null;
        _activeKey = null;
        return;
      }
      final key = widget.keys[_i++];
      final b = key % widget.buckets;
      _table[b].add(key);
      _activeBucket = b;
      _activeKey = key;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md, vertical: AppSpacing.sm),
          decoration: BoxDecoration(
            color: AppColors.surfaceDark,
            borderRadius: BorderRadius.circular(AppSpacing.xs + 2),
          ),
          child: Text(
            _activeKey == null
                ? 'hash(key) = key % ${widget.buckets}'
                : 'insert($_activeKey) → $_activeKey % ${widget.buckets} = $_activeBucket',
            style: AppType.mono(size: 13, color: AppColors.onDark),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        for (var b = 0; b < widget.buckets; b++)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: _BucketRow(
              index: b,
              items: _table[b],
              active: b == _activeBucket,
              activeKey: _activeKey,
            ),
          ),
      ],
    );
  }
}

class _BucketRow extends StatelessWidget {
  const _BucketRow({
    required this.index,
    required this.items,
    required this.active,
    required this.activeKey,
  });

  final int index;
  final List<int> items;
  final bool active;
  final int? activeKey;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          width: 30,
          height: 34,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: active ? AppColors.primary : AppColors.surfaceSoft,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(
                color: active ? AppColors.primaryActive : AppColors.hairline),
          ),
          child: Text('$index',
              style: AppType.bodyStrong.copyWith(
                  color: active ? AppColors.onPrimary : AppColors.mute)),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 4),
          child: Icon(Icons.arrow_forward, size: 14, color: AppColors.mute),
        ),
        Expanded(
          child: Wrap(
            spacing: 6,
            runSpacing: 4,
            children: [
              for (final k in items)
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
                  decoration: BoxDecoration(
                    color: (active && k == activeKey)
                        ? AppColors.accentGreenSoft
                        : AppColors.surfaceCard,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: (active && k == activeKey)
                          ? AppColors.accentGreen
                          : AppColors.hairline,
                    ),
                  ),
                  child: Text('$k', style: AppType.bodyXs),
                ),
              if (items.isEmpty)
                Text('·', style: AppType.bodySm.copyWith(color: AppColors.stone)),
            ],
          ),
        ),
      ],
    );
  }
}
