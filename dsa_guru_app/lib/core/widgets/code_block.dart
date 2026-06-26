import 'package:flutter/material.dart';

import '../../data/models/content.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

/// Dark olive-charcoal code island (DESIGN.md's signature surface). Renders a
/// [CodeSnippet] with lightweight JS/TS syntax tinting using muted accents.
class CodeBlock extends StatelessWidget {
  const CodeBlock({super.key, required this.snippet});

  final CodeSnippet snippet;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.surfaceDark,
        borderRadius: BorderRadius.circular(AppRadii.md),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, 0),
            child: Text(
              snippet.language,
              style: AppType.mono(size: 11, color: AppColors.stone),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, AppSpacing.lg),
            child: RichText(
              text: TextSpan(children: _highlight(snippet.content)),
            ),
          ),
        ],
      ),
    );
  }

  static const _keywords = {
    'const', 'let', 'var', 'function', 'return', 'if', 'else', 'while', 'for',
    'of', 'in', 'new', 'true', 'false', 'null', 'undefined', 'number', 'string',
    'boolean', 'void', 'import', 'export', 'class', 'this', 'Math',
  };

  List<TextSpan> _highlight(String code) {
    final base = AppType.mono(color: AppColors.onDark);
    final keyword = AppType.mono(color: const Color(0xFF8AB4F8)); // muted blue
    final str = AppType.mono(color: const Color(0xFF9BD5A6)); // muted green
    final number = AppType.mono(color: const Color(0xFFC9A8E9)); // muted purple
    final comment = AppType.mono(color: AppColors.ash);

    final spans = <TextSpan>[];
    // Tokenize: comments, strings, numbers, words, and everything else.
    final pattern = RegExp(
      r'''(//[^\n]*)|('[^']*'|"[^"]*"|`[^`]*`)|(\b\d+\b)|([A-Za-z_$][A-Za-z0-9_$]*)|([\s\S])''',
    );
    for (final m in pattern.allMatches(code)) {
      if (m.group(1) != null) {
        spans.add(TextSpan(text: m.group(1), style: comment));
      } else if (m.group(2) != null) {
        spans.add(TextSpan(text: m.group(2), style: str));
      } else if (m.group(3) != null) {
        spans.add(TextSpan(text: m.group(3), style: number));
      } else if (m.group(4) != null) {
        final w = m.group(4)!;
        spans.add(TextSpan(text: w, style: _keywords.contains(w) ? keyword : base));
      } else {
        spans.add(TextSpan(text: m.group(5), style: base));
      }
    }
    return spans;
  }
}
