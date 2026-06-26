import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/buttons.dart';
import '../../../data/models/question.dart';
import 'question_view.dart';

/// Steps through a list of [Question]s one at a time with a progress bar,
/// tracking how many were answered correctly on the FIRST try, then calls
/// [onFinished] with the correct count.
class DrillRunner extends StatefulWidget {
  const DrillRunner({
    super.key,
    required this.questions,
    required this.onFinished,
    this.finishLabel = 'Finish',
  });

  final List<Question> questions;
  final void Function(int correct, int total) onFinished;
  final String finishLabel;

  @override
  State<DrillRunner> createState() => _DrillRunnerState();
}

class _DrillRunnerState extends State<DrillRunner> {
  int _index = 0;
  int _correct = 0;
  bool _answeredCurrent = false;

  void _onAnswered(bool correct) {
    setState(() {
      _answeredCurrent = true;
      if (correct) _correct++;
    });
  }

  void _next() {
    if (_index + 1 >= widget.questions.length) {
      widget.onFinished(_correct, widget.questions.length);
      return;
    }
    setState(() {
      _index++;
      _answeredCurrent = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final total = widget.questions.length;
    final isLast = _index + 1 >= total;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _ProgressBar(value: (_index + (_answeredCurrent ? 1 : 0)) / total),
        const SizedBox(height: AppSpacing.xs),
        Text('Question ${_index + 1} of $total',
            style: AppType.captionSm.copyWith(color: AppColors.mute)),
        const SizedBox(height: AppSpacing.lg),
        Expanded(
          child: SingleChildScrollView(
            child: QuestionView(
              // Key ensures per-question state resets as we advance.
              key: ValueKey(_index),
              question: widget.questions[_index],
              onAnswered: _onAnswered,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        PrimaryButton(
          label: isLast ? widget.finishLabel : 'Next',
          expand: true,
          onPressed: _answeredCurrent ? _next : null,
        ),
      ],
    );
  }
}

class _ProgressBar extends StatelessWidget {
  const _ProgressBar({required this.value});
  final double value;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(99),
      child: LinearProgressIndicator(
        value: value.clamp(0, 1),
        minHeight: 8,
        backgroundColor: AppColors.surfaceSoft,
        valueColor: const AlwaysStoppedAnimation(AppColors.primary),
      ),
    );
  }
}
