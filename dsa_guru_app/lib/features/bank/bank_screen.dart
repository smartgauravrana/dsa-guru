import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/async_view.dart';
import '../../core/widgets/pills.dart';
import '../../core/widgets/section_eyebrow.dart';
import '../../data/models/curriculum.dart';
import '../../data/models/progress.dart';

/// Browse the problem bank by pattern. Each collection is a Topic with no
/// lessons, so tapping it reuses the existing topic → problem flow.
class BankScreen extends ConsumerWidget {
  const BankScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bankAsync = ref.watch(bankProvider);
    final progress = ref.watch(progressProvider);

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        backgroundColor: AppColors.canvas,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.ink),
          onPressed: () => context.pop(),
        ),
      ),
      body: SafeArea(
        top: false,
        child: AsyncView(
          value: bankAsync,
          data: (bank) => ListView(
            padding: const EdgeInsets.fromLTRB(
                AppSpacing.xl, 0, AppSpacing.xl, AppSpacing.xl),
            children: [
              Text('Practice by Pattern', style: AppType.displayLg),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Drill interview-grade problems grouped by the pattern that cracks them. Each solve feeds your review deck.',
                style: AppType.bodyMd,
              ),
              const SizedBox(height: AppSpacing.lg),
              for (final track in bank.tracks) ...[
                SectionEyebrow(track.title),
                const SizedBox(height: AppSpacing.sm),
                for (final collection in track.topics) ...[
                  _CollectionCard(collection: collection, progress: progress),
                  const SizedBox(height: AppSpacing.sm),
                ],
                const SizedBox(height: AppSpacing.md),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _CollectionCard extends StatelessWidget {
  const _CollectionCard({required this.collection, required this.progress});

  final TopicSummary collection;
  final UserProgress progress;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      onTap: () => context.push('/topic/${collection.id}'),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(collection.title, style: AppType.headingSm),
                const SizedBox(height: AppSpacing.xxs),
                Text(collection.blurb, style: AppType.bodySm),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: [
                    Chip2(label: '${collection.problemCount} problems'),
                    const SizedBox(width: AppSpacing.xs),
                    for (final p in collection.patterns.take(1))
                      Chip2(label: p.replaceAll('-', ' ')),
                  ],
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: AppColors.mute),
        ],
      ),
    );
  }
}
