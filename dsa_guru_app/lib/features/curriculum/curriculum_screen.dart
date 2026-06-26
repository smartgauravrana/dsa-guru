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

class CurriculumScreen extends ConsumerWidget {
  const CurriculumScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final curriculumAsync = ref.watch(curriculumProvider);
    final progress = ref.watch(progressProvider);

    return AsyncView(
      value: curriculumAsync,
      data: (curriculum) => CustomScrollView(
        slivers: [
          const SliverPadding(
            padding: EdgeInsets.fromLTRB(
                AppSpacing.xl, AppSpacing.lg, AppSpacing.xl, AppSpacing.sm),
            sliver: SliverToBoxAdapter(child: _Header()),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
                AppSpacing.xl, AppSpacing.sm, AppSpacing.xl, 0),
            sliver: SliverToBoxAdapter(
              child: AppCard(
                onTap: () => context.push('/bank'),
                color: AppColors.ink,
                borderColor: AppColors.ink,
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(AppSpacing.sm),
                      ),
                      child: const Icon(Icons.fitness_center,
                          color: AppColors.onPrimary),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Practice by Pattern',
                              style: AppType.headingSm
                                  .copyWith(color: AppColors.onDark)),
                          Text('Drill the problem bank, grouped by pattern',
                              style: AppType.captionSm
                                  .copyWith(color: AppColors.stone)),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right, color: AppColors.stone),
                  ],
                ),
              ),
            ),
          ),
          for (final track in curriculum.tracks)
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                  AppSpacing.xl, AppSpacing.lg, AppSpacing.xl, 0),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  SectionEyebrow(track.title),
                  const SizedBox(height: AppSpacing.xs),
                  Text(track.blurb, style: AppType.bodySm),
                  const SizedBox(height: AppSpacing.md),
                  for (final topic in track.topics) ...[
                    _TopicCard(topic: topic, progress: progress),
                    const SizedBox(height: AppSpacing.md),
                  ],
                ]),
              ),
            ),
          const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.xl)),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Learning roadmap', style: AppType.displayLg),
        const SizedBox(height: AppSpacing.xs),
        Text('Zero to advanced, one pattern at a time.', style: AppType.bodyMd),
      ],
    );
  }
}

class _TopicCard extends StatelessWidget {
  const _TopicCard({required this.topic, required this.progress});

  final TopicSummary topic;
  final UserProgress progress;

  int get _completedLessons => progress.completedLessons
      .where((id) => id.startsWith('${topic.id}:'))
      .length;

  @override
  Widget build(BuildContext context) {
    final locked = !topic.available;
    final done = topic.lessonCount > 0 && _completedLessons >= topic.lessonCount;

    return Opacity(
      opacity: locked ? 0.6 : 1,
      child: AppCard(
        onTap: locked ? null : () => context.push('/topic/${topic.id}'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(topic.title, style: AppType.headingSm),
                ),
                if (locked)
                  const Icon(Icons.lock_outline, size: 18, color: AppColors.ash)
                else if (done)
                  const Icon(Icons.check_circle, size: 20, color: AppColors.accentGreen)
                else
                  const Icon(Icons.chevron_right, color: AppColors.mute),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(topic.blurb, style: AppType.bodySm),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                DifficultyBadge(difficulty: topic.difficulty),
                const SizedBox(width: AppSpacing.sm),
                if (locked)
                  Text('Coming soon',
                      style: AppType.captionSm.copyWith(color: AppColors.ash))
                else
                  Text('$_completedLessons / ${topic.lessonCount} lessons',
                      style: AppType.captionSm.copyWith(color: AppColors.mute)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
