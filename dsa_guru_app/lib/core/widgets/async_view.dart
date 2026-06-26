import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

/// Renders an [AsyncValue] with consistent loading/error states on the cream
/// canvas.
class AsyncView<T> extends StatelessWidget {
  const AsyncView({super.key, required this.value, required this.data});

  final AsyncValue<T> value;
  final Widget Function(T data) data;

  @override
  Widget build(BuildContext context) {
    return value.when(
      data: data,
      loading: () => const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      ),
      error: (e, _) => Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.cloud_off, color: AppColors.ash, size: 40),
              const SizedBox(height: AppSpacing.md),
              Text("Couldn't load content",
                  style: AppType.headingSm, textAlign: TextAlign.center),
              const SizedBox(height: AppSpacing.xs),
              Text('$e',
                  style: AppType.bodySm, textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    );
  }
}
