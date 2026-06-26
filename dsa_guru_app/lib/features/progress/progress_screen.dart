import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/progress_ring.dart';
import '../../core/widgets/section_eyebrow.dart';
import '../../data/models/progress.dart';

class ProgressScreen extends ConsumerWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = ref.watch(progressProvider);
    final reviews = ref.watch(reviewProvider);

    final lessons = progress.completedLessons.length;
    final problems = progress.completedProblems.length;
    final patterns = reviews.map((r) => r.pattern).toSet().length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.xl, AppSpacing.lg, AppSpacing.xl, AppSpacing.xl),
      children: [
        Text('Your progress', style: AppType.displayLg),
        const SizedBox(height: AppSpacing.lg),
        AppCard(
          child: Row(
            children: [
              ProgressRing(
                value: progress.xpIntoLevel / progress.xpForLevel,
                size: 84,
                stroke: 8,
                center: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Lv ${progress.level}', style: AppType.bodyStrong),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.lg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${progress.xp} XP', style: AppType.headingMd),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      '${progress.xpForLevel - progress.xpIntoLevel} XP to level ${progress.level + 1}',
                      style: AppType.bodySm,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      children: [
                        const Text('🔥', style: TextStyle(fontSize: 16)),
                        const SizedBox(width: AppSpacing.xs),
                        Text('${progress.streak} day streak',
                            style: AppType.bodySmStrong.copyWith(color: AppColors.ink)),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Row(
          children: [
            Expanded(child: _StatTile(value: '$lessons', label: 'Lessons')),
            const SizedBox(width: AppSpacing.md),
            Expanded(child: _StatTile(value: '$problems', label: 'Problems')),
            const SizedBox(width: AppSpacing.md),
            Expanded(child: _StatTile(value: '$patterns', label: 'Patterns')),
          ],
        ),
        const SizedBox(height: AppSpacing.xl),
        const SectionEyebrow('Achievements'),
        const SizedBox(height: AppSpacing.sm),
        _Achievements(progress: progress, problems: problems, lessons: lessons),
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
      child: Column(
        children: [
          Text(value, style: AppType.displayLg),
          Text(label, style: AppType.captionSm.copyWith(color: AppColors.mute)),
        ],
      ),
    );
  }
}

class _Achievements extends StatelessWidget {
  const _Achievements({
    required this.progress,
    required this.problems,
    required this.lessons,
  });

  final UserProgress progress;
  final int problems;
  final int lessons;

  @override
  Widget build(BuildContext context) {
    final badges = <(_AchState, String, String, IconData)>[
      (
        lessons >= 1 ? _AchState.earned : _AchState.locked,
        'First steps',
        'Finish your first lesson',
        Icons.school,
      ),
      (
        problems >= 1 ? _AchState.earned : _AchState.locked,
        'Problem solver',
        'Solve your first problem',
        Icons.extension,
      ),
      (
        progress.streak >= 3 ? _AchState.earned : _AchState.locked,
        'On a roll',
        'Reach a 3-day streak',
        Icons.local_fire_department,
      ),
      (
        progress.xp >= 250 ? _AchState.earned : _AchState.locked,
        'Level up',
        'Earn 250 XP',
        Icons.military_tech,
      ),
    ];

    return Column(
      children: [
        for (final b in badges)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: AppCard(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Opacity(
                opacity: b.$1 == _AchState.earned ? 1 : 0.5,
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: b.$1 == _AchState.earned
                            ? AppColors.primary
                            : AppColors.surfaceSoft,
                        borderRadius: BorderRadius.circular(AppSpacing.sm),
                      ),
                      child: Icon(b.$4,
                          size: 20,
                          color: b.$1 == _AchState.earned
                              ? AppColors.onPrimary
                              : AppColors.ash),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(b.$2, style: AppType.bodyStrong),
                          Text(b.$3,
                              style: AppType.captionSm
                                  .copyWith(color: AppColors.mute)),
                        ],
                      ),
                    ),
                    if (b.$1 == _AchState.earned)
                      const Icon(Icons.check_circle,
                          color: AppColors.accentGreen, size: 20),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

enum _AchState { earned, locked }
