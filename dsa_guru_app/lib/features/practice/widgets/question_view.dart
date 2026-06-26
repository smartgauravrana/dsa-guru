import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/code_block.dart';
import '../../../data/models/question.dart';

/// Renders one interactive drill of any [QuestionType] and reports the outcome
/// once via [onAnswered]. Shows instant correct/incorrect feedback plus the
/// explanation. The parent owns the "Next" affordance.
class QuestionView extends StatefulWidget {
  const QuestionView({
    super.key,
    required this.question,
    required this.onAnswered,
  });

  final Question question;
  final ValueChanged<bool> onAnswered;

  @override
  State<QuestionView> createState() => _QuestionViewState();
}

class _QuestionViewState extends State<QuestionView> {
  int? _selected;
  bool _answered = false;
  bool _wasCorrect = false;
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _resolve(bool correct) {
    setState(() {
      _answered = true;
      _wasCorrect = correct;
    });
    widget.onAnswered(correct);
  }

  void _chooseOption(int index) {
    if (_answered) return;
    setState(() => _selected = index);
    _resolve(index == widget.question.correctIndex);
  }

  void _checkBlank() {
    if (_answered || widget.question.blanks.isEmpty) return;
    final ok = widget.question.blanks.first.matches(_controller.text);
    _resolve(ok);
  }

  @override
  Widget build(BuildContext context) {
    final q = widget.question;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(_typeLabel(q.type), style: AppType.utilityXs.copyWith(color: AppColors.mute)),
        const SizedBox(height: AppSpacing.sm),
        Text(q.prompt, style: AppType.headingSm),
        if (q.code != null) ...[
          const SizedBox(height: AppSpacing.md),
          CodeBlock(snippet: q.code!),
        ],
        const SizedBox(height: AppSpacing.lg),
        if (q.isChoice) _buildOptions(q) else _buildFillBlank(q),
        if (_answered) ...[
          const SizedBox(height: AppSpacing.lg),
          _ExplanationBanner(correct: _wasCorrect, text: q.explanation),
        ],
      ],
    );
  }

  Widget _buildOptions(Question q) {
    return Column(
      children: [
        for (var i = 0; i < q.options.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: _OptionTile(
              label: q.options[i],
              state: _optionState(i, q.correctIndex),
              onTap: () => _chooseOption(i),
            ),
          ),
      ],
    );
  }

  _OptionState _optionState(int index, int? correctIndex) {
    if (!_answered) return _OptionState.idle;
    if (index == correctIndex) return _OptionState.correct;
    if (index == _selected) return _OptionState.wrong;
    return _OptionState.muted;
  }

  Widget _buildFillBlank(Question q) {
    final template = q.codeTemplate ?? '';
    final filled = _answered
        ? template.replaceFirst('___', _controller.text.trim())
        : template;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: AppColors.surfaceDark,
            borderRadius: BorderRadius.circular(AppSpacing.xs + 2),
          ),
          child: Text(filled, style: AppType.mono(color: AppColors.onDark)),
        ),
        const SizedBox(height: AppSpacing.md),
        TextField(
          controller: _controller,
          enabled: !_answered,
          autocorrect: false,
          enableSuggestions: false,
          style: AppType.mono(color: AppColors.ink),
          onSubmitted: (_) => _checkBlank(),
          decoration: InputDecoration(
            hintText: 'Type the missing code…',
            hintStyle: AppType.bodySm.copyWith(color: AppColors.ash),
            filled: true,
            fillColor: AppColors.surfaceCard,
            contentPadding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md, vertical: AppSpacing.sm),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppSpacing.xs + 2),
              borderSide: const BorderSide(color: AppColors.hairline),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppSpacing.xs + 2),
              borderSide: const BorderSide(color: AppColors.accentBlue, width: 2),
            ),
            disabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppSpacing.xs + 2),
              borderSide: BorderSide(
                color: _wasCorrect ? AppColors.accentGreen : AppColors.accentRed,
                width: 2,
              ),
            ),
          ),
        ),
        if (!_answered) ...[
          const SizedBox(height: AppSpacing.md),
          Align(
            alignment: Alignment.centerLeft,
            child: GestureDetector(
              onTap: _checkBlank,
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
                decoration: BoxDecoration(
                  color: AppColors.surfaceSoft,
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text('Check', style: AppType.buttonMd.copyWith(color: AppColors.ink)),
              ),
            ),
          ),
        ],
        if (_answered && !_wasCorrect) ...[
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Answer: ${q.blanks.isNotEmpty ? q.blanks.first.answer : ''}',
            style: AppType.bodySmStrong.copyWith(color: AppColors.accentGreen),
          ),
        ],
      ],
    );
  }

  String _typeLabel(QuestionType t) => switch (t) {
        QuestionType.mcq => 'Multiple choice',
        QuestionType.predictOutput => 'Predict the output',
        QuestionType.fillBlank => 'Fill in the blank',
        QuestionType.patternMatch => 'Spot the pattern',
      };
}

enum _OptionState { idle, correct, wrong, muted }

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.label,
    required this.state,
    required this.onTap,
  });

  final String label;
  final _OptionState state;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (bg, border, fg, icon) = switch (state) {
      _OptionState.idle => (
          AppColors.surfaceCard,
          AppColors.hairline,
          AppColors.ink,
          null,
        ),
      _OptionState.correct => (
          AppColors.accentGreenSoft,
          AppColors.accentGreen,
          AppColors.ink,
          Icons.check_circle,
        ),
      _OptionState.wrong => (
          AppColors.accentRedSoft,
          AppColors.accentRed,
          AppColors.ink,
          Icons.cancel,
        ),
      _OptionState.muted => (
          AppColors.surfaceCard,
          AppColors.hairlineSoft,
          AppColors.mute,
          null,
        ),
    };

    final tile = GestureDetector(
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
            width: state == _OptionState.idle || state == _OptionState.muted
                ? 1
                : 2,
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(label, style: AppType.bodyStrong.copyWith(color: fg)),
            ),
            if (icon != null)
              Icon(icon, size: 20, color: border),
          ],
        ),
      ),
    );

    if (state == _OptionState.wrong) {
      return tile.animate().shakeX(amount: 3, hz: 4, duration: 320.ms);
    }
    return tile;
  }
}

class _ExplanationBanner extends StatelessWidget {
  const _ExplanationBanner({required this.correct, required this.text});

  final bool correct;
  final String text;

  @override
  Widget build(BuildContext context) {
    final bg = correct ? AppColors.accentGreenSoft : AppColors.accentBlueSoft;
    final label = correct ? '✅ Correct!' : '💡 Here\'s why';
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppSpacing.md / 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppType.bodySmStrong.copyWith(color: AppColors.ink)),
          const SizedBox(height: AppSpacing.xs),
          Text(text, style: AppType.bodySm.copyWith(color: AppColors.ink)),
        ],
      ),
    ).animate().fadeIn(duration: 200.ms).slideY(begin: 0.1, end: 0);
  }
}
