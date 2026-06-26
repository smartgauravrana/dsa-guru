import 'package:flutter/material.dart';

import '../../data/models/content.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

/// Pastel tip/warning/note panel. Belongs to lesson/doc content only
/// (DESIGN.md). Each kind carries its emoji and soft tint.
class CalloutBanner extends StatelessWidget {
  const CalloutBanner({super.key, required this.callout});

  final Callout callout;

  @override
  Widget build(BuildContext context) {
    final (bg, emoji, label) = switch (callout.kind) {
      CalloutKind.info => (AppColors.accentBlueSoft, '💡', 'Tip'),
      CalloutKind.success => (AppColors.accentGreenSoft, '✅', 'Success'),
      CalloutKind.warning => (AppColors.accentRedSoft, '⚠️', 'Watch out'),
      CalloutKind.note => (AppColors.accentPurpleSoft, '📘', 'Note'),
    };

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadii.md),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 16)),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: RichText(
              text: TextSpan(
                style: AppType.bodySm.copyWith(color: AppColors.ink),
                children: [
                  TextSpan(
                    text: '$label  ',
                    style: AppType.bodySmStrong.copyWith(color: AppColors.ink),
                  ),
                  TextSpan(text: callout.text),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
