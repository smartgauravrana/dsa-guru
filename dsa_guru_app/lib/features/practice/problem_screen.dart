import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/async_view.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/callout_banner.dart';
import '../../core/widgets/code_block.dart';
import '../../core/widgets/mascot.dart';
import '../../core/widgets/pills.dart';
import '../../core/widgets/section_eyebrow.dart';
import '../../data/models/content.dart';
import 'widgets/drill_runner.dart';

enum _Phase { intro, solving, solved }

class ProblemScreen extends ConsumerStatefulWidget {
  const ProblemScreen({
    super.key,
    required this.topicId,
    required this.problemId,
  });

  final String topicId;
  final String problemId;

  @override
  ConsumerState<ProblemScreen> createState() => _ProblemScreenState();
}

class _ProblemScreenState extends ConsumerState<ProblemScreen> {
  _Phase _phase = _Phase.intro;
  int _score = 0;
  int _revealedHints = 0;

  void _solved(Problem problem, int correct, int total) {
    ref.read(progressProvider.notifier).completeProblem(problem.id);
    ref.read(reviewProvider.notifier).schedule(problem, widget.topicId);
    setState(() {
      _phase = _Phase.solved;
      _score = correct;
    });
  }

  @override
  Widget build(BuildContext context) {
    final topicAsync = ref.watch(topicProvider(widget.topicId));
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
          data: (topic) {
            final problem =
                topic.problems.firstWhere((p) => p.id == widget.problemId);
            return switch (_phase) {
              _Phase.intro => _IntroView(
                  problem: problem,
                  revealedHints: _revealedHints,
                  onRevealHint: () => setState(() => _revealedHints++),
                  onStart: () => setState(() => _phase = _Phase.solving),
                ),
              _Phase.solving => Padding(
                  padding: const EdgeInsets.all(AppSpacing.xl),
                  child: DrillRunner(
                    questions: problem.questions,
                    finishLabel: 'See solution',
                    onFinished: (c, t) => _solved(problem, c, t),
                  ),
                ),
              _Phase.solved => _SolvedView(problem: problem, score: _score),
            };
          },
        ),
      ),
    );
  }
}

class _IntroView extends StatelessWidget {
  const _IntroView({
    required this.problem,
    required this.revealedHints,
    required this.onRevealHint,
    required this.onStart,
  });

  final Problem problem;
  final int revealedHints;
  final VoidCallback onRevealHint;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
                AppSpacing.xl, 0, AppSpacing.xl, AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    DifficultyBadge(difficulty: problem.difficulty),
                    const SizedBox(width: AppSpacing.sm),
                    Chip2(label: problem.pattern.replaceAll('-', ' ')),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                Text(problem.title, style: AppType.displayLg),
                const SizedBox(height: AppSpacing.lg),
                const SectionEyebrow('The scenario'),
                const SizedBox(height: AppSpacing.sm),
                CalloutBanner(
                  callout: Callout(kind: CalloutKind.note, text: problem.realWorld),
                ),
                const SizedBox(height: AppSpacing.lg),
                const SectionEyebrow('The task'),
                const SizedBox(height: AppSpacing.sm),
                Text(problem.statement, style: AppType.bodyMd),
                const SizedBox(height: AppSpacing.xl),
                _Hints(
                  hints: problem.hints,
                  revealed: revealedHints,
                  onReveal: onRevealHint,
                ),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
              AppSpacing.xl, 0, AppSpacing.xl, AppSpacing.lg),
          child: PrimaryButton(
            label: 'Start solving',
            expand: true,
            onPressed: onStart,
          ),
        ),
      ],
    );
  }
}

class _Hints extends StatelessWidget {
  const _Hints({
    required this.hints,
    required this.revealed,
    required this.onReveal,
  });

  final List<String> hints;
  final int revealed;
  final VoidCallback onReveal;

  @override
  Widget build(BuildContext context) {
    if (hints.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionEyebrow('Stuck? Reveal a hint'),
        const SizedBox(height: AppSpacing.sm),
        for (var i = 0; i < revealed && i < hints.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: AppCard(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${i + 1}. ',
                      style: AppType.bodySmStrong.copyWith(color: AppColors.primaryActive)),
                  Expanded(child: Text(hints[i], style: AppType.bodySm)),
                ],
              ),
            ),
          ),
        if (revealed < hints.length)
          GestureDetector(
            onTap: onReveal,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
              child: Row(
                children: [
                  const Icon(Icons.lightbulb_outline,
                      size: 18, color: AppColors.primaryActive),
                  const SizedBox(width: AppSpacing.xs),
                  Text(
                    revealed == 0 ? 'Reveal first hint' : 'Reveal next hint',
                    style: AppType.bodySmStrong.copyWith(color: AppColors.linkTeal),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _SolvedView extends StatelessWidget {
  const _SolvedView({required this.problem, required this.score});

  final Problem problem;
  final int score;

  @override
  Widget build(BuildContext context) {
    final sol = problem.solution;
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
                AppSpacing.xl, 0, AppSpacing.xl, AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Column(
                    children: [
                      const Mascot(size: 96)
                          .animate()
                          .scale(duration: 400.ms, curve: Curves.elasticOut),
                      const SizedBox(height: AppSpacing.sm),
                      Text('Solved!', style: AppType.displayLg),
                      Text(
                        'Scored $score / ${problem.questions.length} · +40 XP',
                        style: AppType.bodySm,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                CalloutBanner(
                  callout: const Callout(
                    kind: CalloutKind.success,
                    text:
                        'Added to your review deck. We\'ll resurface this pattern over the coming days so it sticks for interviews.',
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                const SectionEyebrow('Reference solution'),
                const SizedBox(height: AppSpacing.sm),
                CodeBlock(snippet: sol.code),
                const SizedBox(height: AppSpacing.lg),
                Text(sol.walkthrough, style: AppType.bodyMd),
                if (sol.complexity != null) ...[
                  const SizedBox(height: AppSpacing.lg),
                  Row(
                    children: [
                      Chip2(
                        icon: Icons.schedule,
                        label: 'Time ${sol.complexity!.time}',
                        background: AppColors.surfaceSoft,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Chip2(
                        icon: Icons.memory,
                        label: 'Space ${sol.complexity!.space}',
                        background: AppColors.surfaceSoft,
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
              AppSpacing.xl, 0, AppSpacing.xl, AppSpacing.lg),
          child: PrimaryButton(
            label: 'Done',
            expand: true,
            onPressed: () => context.pop(),
          ),
        ),
      ],
    );
  }
}
