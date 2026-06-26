import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';

/// Role of a cell in a visualization, which drives its tint.
enum CellRole { normal, left, right, found, active, discarded }

/// A horizontal row of labelled array boxes (value on top, index below).
/// Shared by the array-index and two-pointer visualizers.
class ArrayCells extends StatelessWidget {
  const ArrayCells({
    super.key,
    required this.values,
    required this.roles,
    this.showIndices = true,
  });

  final List<int> values;
  final List<CellRole> roles;
  final bool showIndices;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < values.length; i++)
          Expanded(child: _Cell(value: values[i], index: i, role: roles[i], showIndex: showIndices)),
      ],
    );
  }
}

class _Cell extends StatelessWidget {
  const _Cell({
    required this.value,
    required this.index,
    required this.role,
    required this.showIndex,
  });

  final int value;
  final int index;
  final CellRole role;
  final bool showIndex;

  @override
  Widget build(BuildContext context) {
    final (bg, border, fg) = switch (role) {
      CellRole.normal => (AppColors.surfaceCard, AppColors.hairline, AppColors.ink),
      CellRole.left => (AppColors.accentBlueSoft, AppColors.accentBlue, AppColors.ink),
      CellRole.right => (AppColors.accentPurpleSoft, AppColors.accentPurple, AppColors.ink),
      CellRole.found => (AppColors.accentGreenSoft, AppColors.accentGreen, AppColors.ink),
      CellRole.active => (AppColors.primary, AppColors.primaryActive, AppColors.onPrimary),
      CellRole.discarded => (AppColors.surfaceSoft, AppColors.hairlineSoft, AppColors.ash),
    };
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 3),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 280),
            height: 46,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: border, width: role == CellRole.normal ? 1 : 2),
            ),
            child: Text('$value',
                style: AppType.bodyStrong.copyWith(color: fg)),
          ),
          if (showIndex) ...[
            const SizedBox(height: 4),
            Text('$index', style: AppType.captionXs(AppColors.ash)),
          ],
        ],
      ),
    );
  }
}
