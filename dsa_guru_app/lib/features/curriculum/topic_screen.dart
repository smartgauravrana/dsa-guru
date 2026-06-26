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
import '../../data/models/content.dart';

class TopicScreen extends ConsumerWidget {
  const TopicScreen({super.key, required this.topicId});

  final String topicId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final topicAsync = ref.watch(topicProvider(topicId));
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
          value: topicAsync,
          data: (topic) => ListView(
            padding: const EdgeInsets.fromLTRB(
                AppSpacing.xl, 0, AppSpacing.xl, AppSpacing.xl),
            children: [
              Text(topic.title, style: AppType.displayLg),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  DifficultyBadge(difficulty: topic.difficulty),
                  const SizedBox(width: AppSpacing.sm),
                  for (final p in topic.patterns) ...[
                    Chip2(label: p.replaceAll('-', ' ')),
                    const SizedBox(width: AppSpacing.xs),
                  ],
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Text(topic.blurb, style: AppType.bodyMd),
              const SizedBox(height: AppSpacing.xl),
              if (topic.lessons.isNotEmpty) ...[
                const SectionEyebrow('Lessons'),
                const SizedBox(height: AppSpacing.sm),
                for (final lesson in topic.lessons) ...[
                  _LessonRow(
                    topicId: topicId,
                    lesson: lesson,
                    done: progress.completedLessons
                        .contains('$topicId:${lesson.id}'),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                ],
                const SizedBox(height: AppSpacing.lg),
              ],
              const SectionEyebrow('Practice problems'),
              const SizedBox(height: AppSpacing.sm),
              for (final problem in topic.problems) ...[
                _ProblemRow(
                  topicId: topicId,
                  problem: problem,
                  done: progress.completedProblems.contains(problem.id),
                ),
                const SizedBox(height: AppSpacing.sm),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _LessonRow extends StatelessWidget {
  const _LessonRow({
    required this.topicId,
    required this.lesson,
    required this.done,
  });

  final String topicId;
  final Lesson lesson;
  final bool done;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      onTap: () => context.push('/topic/$topicId/lesson/${lesson.id}'),
      child: Row(
        children: [
          _LeadingIcon(
            done: done,
            icon: Icons.menu_book_outlined,
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(lesson.title, style: AppType.bodyStrong),
                Text('${lesson.estMinutes} min · ${lesson.cards.length} cards',
                    style: AppType.captionSm.copyWith(color: AppColors.mute)),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: AppColors.mute),
        ],
      ),
    );
  }
}

class _ProblemRow extends StatelessWidget {
  const _ProblemRow({
    required this.topicId,
    required this.problem,
    required this.done,
  });

  final String topicId;
  final Problem problem;
  final bool done;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      onTap: () => context.push('/topic/$topicId/problem/${problem.id}'),
      child: Row(
        children: [
          _LeadingIcon(done: done, icon: Icons.extension_outlined),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(problem.title, style: AppType.bodyStrong),
                const SizedBox(height: AppSpacing.xxs),
                DifficultyBadge(difficulty: problem.difficulty),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: AppColors.mute),
        ],
      ),
    );
  }
}

class _LeadingIcon extends StatelessWidget {
  const _LeadingIcon({required this.done, required this.icon});

  final bool done;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: done ? AppColors.accentGreenSoft : AppColors.surfaceSoft,
        borderRadius: BorderRadius.circular(AppSpacing.sm),
      ),
      child: Icon(
        done ? Icons.check : icon,
        size: 20,
        color: done ? AppColors.accentGreen : AppColors.charcoal,
      ),
    );
  }
}
