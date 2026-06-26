import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

/// Uppercase utility eyebrow that labels a section (textbook-chapter feel).
class SectionEyebrow extends StatelessWidget {
  const SectionEyebrow(this.text, {super.key, this.color = AppColors.mute});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: AppType.utilityXs.copyWith(color: color),
    );
  }
}
