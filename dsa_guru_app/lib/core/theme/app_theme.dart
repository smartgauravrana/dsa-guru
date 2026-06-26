import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_typography.dart';

/// Assembles the global [ThemeData] from DESIGN.md tokens. The cream canvas is
/// the scaffold background everywhere; there are no drop shadows in the system.
abstract final class AppTheme {
  static ThemeData get light {
    final base = ThemeData.light(useMaterial3: true);
    return base.copyWith(
      scaffoldBackgroundColor: AppColors.canvas,
      canvasColor: AppColors.canvas,
      colorScheme: const ColorScheme.light(
        primary: AppColors.primary,
        onPrimary: AppColors.onPrimary,
        surface: AppColors.surfaceCard,
        onSurface: AppColors.ink,
        secondary: AppColors.surfaceSoft,
        onSecondary: AppColors.ink,
        error: AppColors.accentRed,
      ),
      textTheme: TextTheme(
        displayLarge: AppType.displayXl,
        displayMedium: AppType.displayLg,
        headlineMedium: AppType.headingLg,
        titleLarge: AppType.headingMd,
        titleMedium: AppType.headingSmMixed,
        bodyLarge: AppType.bodyMd,
        bodyMedium: AppType.bodySm,
        labelLarge: AppType.buttonMd,
        labelSmall: AppType.utilityXs,
      ),
      dividerColor: AppColors.hairline,
      splashFactory: InkSparkle.splashFactory,
    );
  }
}
