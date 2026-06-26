import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/async_view.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/mascot.dart';
import '../../data/models/content.dart';
import '../practice/widgets/drill_runner.dart';
import 'widgets/concept_card_view.dart';

class LessonScreen extends ConsumerWidget {
  const LessonScreen({super.key, required this.topicId, required this.lessonId});

  final String topicId;
  final String lessonId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final topicAsync = ref.watch(topicProvider(topicId));
    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: SafeArea(
        child: AsyncView(
          value: topicAsync,
          data: (topic) {
            final lesson = topic.lessons.firstWhere((l) => l.id == lessonId);
            return _LessonFlow(topicId: topicId, lesson: lesson);
          },
        ),
      ),
    );
  }
}

class _LessonFlow extends ConsumerStatefulWidget {
  const _LessonFlow({required this.topicId, required this.lesson});

  final String topicId;
  final Lesson lesson;

  @override
  ConsumerState<_LessonFlow> createState() => _LessonFlowState();
}

class _LessonFlowState extends ConsumerState<_LessonFlow> {
  final _pageController = PageController();
  int _page = 0;
  bool _inQuiz = false;
  bool _done = false;
  int _score = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Lesson get _lesson => widget.lesson;
  bool get _hasQuiz => _lesson.quiz.isNotEmpty;

  void _next() {
    if (_page < _lesson.cards.length - 1) {
      _pageController.nextPage(
          duration: const Duration(milliseconds: 280), curve: Curves.easeOut);
    } else if (_hasQuiz) {
      setState(() => _inQuiz = true);
    } else {
      _complete(0, 0);
    }
  }

  void _back() {
    if (_page > 0) {
      _pageController.previousPage(
          duration: const Duration(milliseconds: 280), curve: Curves.easeOut);
    }
  }

  void _complete(int correct, int total) {
    ref
        .read(progressProvider.notifier)
        .completeLesson('${widget.topicId}:${_lesson.id}');
    setState(() {
      _done = true;
      _score = correct;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_done) return _CompletionView(lesson: _lesson, score: _score, hasQuiz: _hasQuiz);

    final total = _lesson.cards.length + (_hasQuiz ? 1 : 0);
    final current = _inQuiz ? _lesson.cards.length : _page;

    return Column(
      children: [
        _LessonHeader(
          title: _lesson.title,
          progress: (current + 1) / total,
          onClose: () => context.pop(),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
            child: _inQuiz
                ? Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.lg, bottom: AppSpacing.lg),
                    child: DrillRunner(
                      questions: _lesson.quiz,
                      finishLabel: 'Complete lesson',
                      onFinished: _complete,
                    ),
                  )
                : PageView.builder(
                    controller: _pageController,
                    onPageChanged: (i) => setState(() => _page = i),
                    itemCount: _lesson.cards.length,
                    itemBuilder: (_, i) => ConceptCardView(card: _lesson.cards[i]),
                  ),
          ),
        ),
        if (!_inQuiz)
          Padding(
            padding: const EdgeInsets.fromLTRB(
                AppSpacing.xl, 0, AppSpacing.xl, AppSpacing.lg),
            child: Row(
              children: [
                if (_page > 0)
                  Expanded(
                    child: SecondaryButton(
                        label: 'Back', onPressed: _back, expand: true),
                  ),
                if (_page > 0) const SizedBox(width: AppSpacing.md),
                Expanded(
                  flex: 2,
                  child: PrimaryButton(
                    label: _page < _lesson.cards.length - 1
                        ? 'Next'
                        : _hasQuiz
                            ? 'Start checkpoint'
                            : 'Finish',
                    onPressed: _next,
                    expand: true,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _LessonHeader extends StatelessWidget {
  const _LessonHeader({
    required this.title,
    required this.progress,
    required this.onClose,
  });

  final String title;
  final double progress;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.sm),
      child: Row(
        children: [
          IconButton(
            onPressed: onClose,
            icon: const Icon(Icons.close, color: AppColors.ink),
          ),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(99),
              child: LinearProgressIndicator(
                value: progress.clamp(0, 1),
                minHeight: 8,
                backgroundColor: AppColors.surfaceSoft,
                valueColor: const AlwaysStoppedAnimation(AppColors.primary),
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.lg),
        ],
      ),
    );
  }
}

class _CompletionView extends StatelessWidget {
  const _CompletionView({
    required this.lesson,
    required this.score,
    required this.hasQuiz,
  });

  final Lesson lesson;
  final int score;
  final bool hasQuiz;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Mascot(size: 120)
                .animate()
                .scale(duration: 400.ms, curve: Curves.elasticOut),
            const SizedBox(height: AppSpacing.lg),
            Text('Lesson complete!', style: AppType.displayLg),
            const SizedBox(height: AppSpacing.sm),
            Text(
              hasQuiz
                  ? 'You scored $score / ${lesson.quiz.length} on the checkpoint and earned +20 XP.'
                  : 'Nice work — you earned +20 XP.',
              style: AppType.bodyMd,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.xl),
            PrimaryButton(
              label: 'Back to topic',
              expand: true,
              onPressed: () => context.pop(),
            ),
          ],
        ),
      ),
    );
  }
}
