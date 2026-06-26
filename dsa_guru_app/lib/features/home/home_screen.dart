import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/mascot.dart';
import '../../core/widgets/progress_ring.dart';
import '../../core/widgets/section_eyebrow.dart';
import '../../data/models/curriculum.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = ref.watch(progressProvider);
    final curriculumAsync = ref.watch(curriculumProvider);
    ref.watch(reviewProvider); // rebuild when the deck changes
    final dueCount = ref.read(reviewProvider.notifier).dueItems.length;

    final goalValue = progress.dailyGoal == 0
        ? 0.0
        : (progress.goalProgressCount / progress.dailyGoal).clamp(0, 1).toDouble();

    return ListView(
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.xl, AppSpacing.lg, AppSpacing.xl, AppSpacing.xl),
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Hello, learner', style: AppType.displayLg),
                  const SizedBox(height: AppSpacing.xxs),
                  Text('Level ${progress.level} · ${progress.xp} XP',
                      style: AppType.bodyMd),
                ],
              ),
            ),
            const Mascot(size: 72),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        _DailyCard(
          goalValue: goalValue,
          goalCount: progress.goalProgressCount,
          goalTarget: progress.dailyGoal,
          streak: progress.streak,
        ),
        const SizedBox(height: AppSpacing.md),
        _ReviewCard(dueCount: dueCount, onTap: () => context.go('/review')),
        const SizedBox(height: AppSpacing.xl),
        const SectionEyebrow('Continue learning'),
        const SizedBox(height: AppSpacing.sm),
        curriculumAsync.maybeWhen(
          data: (c) => _ContinueCard(topic: _nextTopic(c, progress)),
          orElse: () => const SizedBox(
            height: 80,
            child: Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            ),
          ),
        ),
      ],
    );
  }

  TopicSummary _nextTopic(Curriculum c, progress) {
    final available = c.allTopics.where((t) => t.available).toList();
    // First available topic that still has incomplete lessons, else the first.
    for (final t in available) {
      final done = progress.completedLessons
          .where((String id) => id.startsWith('${t.id}:'))
          .length;
      if (done < t.lessonCount) return t;
    }
    return available.isNotEmpty ? available.first : c.allTopics.first;
  }
}

class _DailyCard extends StatelessWidget {
  const _DailyCard({
    required this.goalValue,
    required this.goalCount,
    required this.goalTarget,
    required this.streak,
  });

  final double goalValue;
  final int goalCount;
  final int goalTarget;
  final int streak;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Row(
        children: [
          ProgressRing(
            value: goalValue,
            size: 72,
            center: Text(
              '$goalCount/$goalTarget',
              style: AppType.bodyStrong,
            ),
          ),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Today's goal", style: AppType.headingSm),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  goalValue >= 1
                      ? 'Done! Come back tomorrow to keep the streak.'
                      : 'Complete $goalTarget activities to hit your goal.',
                  style: AppType.bodySm,
                ),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: [
                    const Text('🔥', style: TextStyle(fontSize: 16)),
                    const SizedBox(width: AppSpacing.xs),
                    Text('$streak day streak',
                        style: AppType.bodySmStrong.copyWith(color: AppColors.ink)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ReviewCard extends StatelessWidget {
  const _ReviewCard({required this.dueCount, required this.onTap});

  final int dueCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: dueCount > 0 ? AppColors.primary : AppColors.surfaceSoft,
              borderRadius: BorderRadius.circular(AppSpacing.sm),
            ),
            child: Icon(Icons.bolt,
                color: dueCount > 0 ? AppColors.onPrimary : AppColors.ash),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Pattern reviews', style: AppType.bodyStrong),
                Text(
                  dueCount > 0
                      ? '$dueCount due — keep patterns fresh for interviews'
                      : 'All caught up. Solve a problem to add more.',
                  style: AppType.captionSm.copyWith(color: AppColors.mute),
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

class _ContinueCard extends StatelessWidget {
  const _ContinueCard({required this.topic});

  final TopicSummary topic;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: () => context.push('/topic/${topic.id}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(topic.title, style: AppType.headingSm),
          const SizedBox(height: AppSpacing.xxs),
          Text(topic.blurb, style: AppType.bodySm),
          const SizedBox(height: AppSpacing.md),
          PrimaryButton(
            label: 'Continue',
            icon: Icons.play_arrow_rounded,
            onPressed: () => context.push('/topic/${topic.id}'),
          ),
        ],
      ),
    );
  }
}
