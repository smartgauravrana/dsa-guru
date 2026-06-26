import 'package:flutter/material.dart';

import '../../data/models/curriculum.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

/// Compact filter pill. Active = fully inverted (ink fill, white text).
class PillTab extends StatelessWidget {
  const PillTab({
    super.key,
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
        decoration: BoxDecoration(
          color: active ? AppColors.ink : Colors.transparent,
          borderRadius: BorderRadius.circular(AppRadii.full),
          border: Border.all(
            color: active ? AppColors.ink : AppColors.hairline,
          ),
        ),
        child: Text(
          label,
          style: AppType.buttonSm.copyWith(
            color: active ? AppColors.onDark : AppColors.body,
          ),
        ),
      ),
    );
  }
}

/// A small soft chip used to tag patterns, difficulty, etc.
class Chip2 extends StatelessWidget {
  const Chip2({
    super.key,
    required this.label,
    this.background = AppColors.surfaceSoft,
    this.foreground = AppColors.charcoal,
    this.icon,
  });

  final String label;
  final Color background;
  final Color foreground;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm, vertical: AppSpacing.xxs),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppRadii.full),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: foreground),
            const SizedBox(width: AppSpacing.xs),
          ],
          Text(
            label,
            style: AppType.captionSm.copyWith(
              color: foreground,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

/// Difficulty chip with a tint that maps to the level.
class DifficultyBadge extends StatelessWidget {
  const DifficultyBadge({super.key, required this.difficulty});

  final Difficulty difficulty;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = switch (difficulty) {
      Difficulty.beginner ||
      Difficulty.easy =>
        (AppColors.accentGreenSoft, AppColors.accentGreen),
      Difficulty.intermediate ||
      Difficulty.medium =>
        (AppColors.accentBlueSoft, AppColors.linkBlue),
      Difficulty.advanced ||
      Difficulty.hard =>
        (AppColors.accentRedSoft, AppColors.accentRed),
    };
    return Chip2(label: difficulty.label, background: bg, foreground: fg);
  }
}
