import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/mascot.dart';
import '../../core/widgets/section_eyebrow.dart';
import '../../data/models/pattern.dart';
import '../../data/models/review_item.dart';

class ReviewScreen extends ConsumerStatefulWidget {
  const ReviewScreen({super.key});

  @override
  ConsumerState<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends ConsumerState<ReviewScreen> {
  List<ReviewItem>? _session; // snapshot captured at session start
  int _index = 0;
  int _correct = 0;
  int? _picked;
  bool _revealed = false;

  void _startSession() {
    setState(() {
      _session = [...ref.read(reviewProvider.notifier).dueItems];
      _index = 0;
      _correct = 0;
      _picked = null;
      _revealed = false;
    });
  }

  void _pick(int i, ReviewItem item, List<String> options) {
    if (_revealed) return;
    final correct = options[i] == item.pattern;
    ref.read(reviewProvider.notifier).grade(item.problemId, correct);
    setState(() {
      _picked = i;
      _revealed = true;
      if (correct) _correct++;
    });
  }

  void _next() {
    setState(() {
      _index++;
      _picked = null;
      _revealed = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(reviewProvider);
    final patternsAsync = ref.watch(patternsProvider);
    final patterns = patternsAsync.valueOrNull ?? const <Pattern>[];

    // Not in a session yet: show start / empty state.
    if (_session == null) {
      final due = ref.read(reviewProvider.notifier).dueItems.length;
      return _Intro(dueCount: due, onStart: due > 0 ? _startSession : null);
    }

    final session = _session!;
    if (_index >= session.length) {
      return _SessionSummary(
        correct: _correct,
        total: session.length,
        onDone: () => setState(() => _session = null),
      );
    }

    final item = session[_index];
    final options = _optionsFor(item, patterns);
    final patternName = _nameFor(item.pattern, patterns);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Card ${_index + 1} of ${session.length}',
                style: AppType.captionSm.copyWith(color: AppColors.mute)),
            const SizedBox(height: AppSpacing.lg),
            const SectionEyebrow('Recall the pattern'),
            const SizedBox(height: AppSpacing.sm),
            Text('Which pattern solves “${item.title}”?',
                style: AppType.headingLg),
            const SizedBox(height: AppSpacing.xl),
            Expanded(
              child: ListView(
                children: [
                  for (var i = 0; i < options.length; i++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: _OptionTile(
                        label: _nameFor(options[i], patterns),
                        state: _stateFor(i, options, item),
                        onTap: () => _pick(i, item, options),
                      ),
                    ),
                  if (_revealed) ...[
                    const SizedBox(height: AppSpacing.sm),
                    AppCard(
                      color: AppColors.accentBlueSoft,
                      borderColor: AppColors.accentBlueSoft,
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: Text(
                        _picked != null && options[_picked!] == item.pattern
                            ? 'Correct — this is a $patternName problem. We\'ll show it again later.'
                            : 'It\'s a $patternName problem. No worries — you\'ll see this again tomorrow.',
                        style: AppType.bodySm.copyWith(color: AppColors.ink),
                      ),
                    ).animate().fadeIn(duration: 180.ms),
                  ],
                ],
              ),
            ),
            if (_revealed)
              PrimaryButton(
                label: _index + 1 >= session.length ? 'Finish' : 'Next card',
                expand: true,
                onPressed: _next,
              ),
          ],
        ),
      ),
    );
  }

  // Build up to 4 options: the correct pattern plus distractors.
  List<String> _optionsFor(ReviewItem item, List<Pattern> patterns) {
    final ids = <String>{item.pattern};
    for (final p in patterns) {
      if (ids.length >= 4) break;
      ids.add(p.id);
    }
    // Pad with well-known patterns if the catalog is small.
    for (final fallback in const ['sliding-window', 'hashing', 'dfs', 'bfs']) {
      if (ids.length >= 4) break;
      ids.add(fallback);
    }
    final list = ids.toList();
    // Deterministic shuffle by problem id so the layout is stable per card.
    list.sort((a, b) =>
        (a.hashCode ^ item.problemId.hashCode).compareTo(b.hashCode ^ item.problemId.hashCode));
    return list;
  }

  String _nameFor(String id, List<Pattern> patterns) {
    for (final p in patterns) {
      if (p.id == id) return p.name;
    }
    return id
        .split('-')
        .map((w) => w.isEmpty ? w : '${w[0].toUpperCase()}${w.substring(1)}')
        .join(' ');
  }

  _OptState _stateFor(int i, List<String> options, ReviewItem item) {
    if (!_revealed) return _OptState.idle;
    if (options[i] == item.pattern) return _OptState.correct;
    if (i == _picked) return _OptState.wrong;
    return _OptState.muted;
  }
}

enum _OptState { idle, correct, wrong, muted }

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.label,
    required this.state,
    required this.onTap,
  });

  final String label;
  final _OptState state;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (bg, border, fg) = switch (state) {
      _OptState.idle => (AppColors.surfaceCard, AppColors.hairline, AppColors.ink),
      _OptState.correct => (AppColors.accentGreenSoft, AppColors.accentGreen, AppColors.ink),
      _OptState.wrong => (AppColors.accentRedSoft, AppColors.accentRed, AppColors.ink),
      _OptState.muted => (AppColors.surfaceCard, AppColors.hairlineSoft, AppColors.mute),
    };
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg, vertical: AppSpacing.md),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(AppSpacing.md / 2),
          border: Border.all(
              color: border,
              width: state == _OptState.idle || state == _OptState.muted ? 1 : 2),
        ),
        child: Text(label, style: AppType.bodyStrong.copyWith(color: fg)),
      ),
    );
  }
}

class _Intro extends StatelessWidget {
  const _Intro({required this.dueCount, required this.onStart});

  final int dueCount;
  final VoidCallback? onStart;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Mascot(size: 110),
              const SizedBox(height: AppSpacing.lg),
              Text(dueCount > 0 ? 'Time to review' : 'Nothing due',
                  style: AppType.displayLg),
              const SizedBox(height: AppSpacing.sm),
              Text(
                dueCount > 0
                    ? "$dueCount pattern${dueCount == 1 ? '' : 's'} are due. A quick recall keeps them interview-ready."
                    : 'Solve practice problems to add patterns to your spaced-repetition deck.',
                style: AppType.bodyMd,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.xl),
              if (onStart != null)
                PrimaryButton(
                    label: 'Start review', expand: true, onPressed: onStart),
            ],
          ),
        ),
      ),
    );
  }
}

class _SessionSummary extends StatelessWidget {
  const _SessionSummary({
    required this.correct,
    required this.total,
    required this.onDone,
  });

  final int correct;
  final int total;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Mascot(size: 110)
                  .animate()
                  .scale(duration: 400.ms, curve: Curves.elasticOut),
              const SizedBox(height: AppSpacing.lg),
              Text('Review done!', style: AppType.displayLg),
              const SizedBox(height: AppSpacing.sm),
              Text('You recalled $correct of $total patterns correctly.',
                  style: AppType.bodyMd, textAlign: TextAlign.center),
              const SizedBox(height: AppSpacing.xl),
              PrimaryButton(label: 'Done', expand: true, onPressed: onDone),
            ],
          ),
        ),
      ),
    );
  }
}
