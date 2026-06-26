import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

/// Typography tokens from DESIGN.md.
///
/// Primary face: IBM Plex Sans (weights 400/500/600/700/800).
/// Monospace: JetBrains Mono (DESIGN.md's named substitute for Source Code Pro).
/// Hierarchy is built from weight + size + occasional uppercase tracking.
abstract final class AppType {
  static TextStyle _sans({
    required double size,
    required FontWeight weight,
    required double height,
    double letterSpacing = 0,
    Color color = AppColors.body,
  }) {
    return GoogleFonts.ibmPlexSans(
      fontSize: size,
      fontWeight: weight,
      height: height,
      letterSpacing: letterSpacing,
      color: color,
    );
  }

  static TextStyle mono({
    double size = 14,
    FontWeight weight = FontWeight.w400,
    Color color = AppColors.onDark,
  }) {
    return GoogleFonts.jetBrainsMono(
      fontSize: size,
      fontWeight: weight,
      height: 1.43,
      color: color,
    );
  }

  // Display & headings.
  static TextStyle get displayXl =>
      _sans(size: 36, weight: FontWeight.w700, height: 1.5, color: AppColors.ink);
  static TextStyle get displayLg => _sans(
        size: 24,
        weight: FontWeight.w800,
        height: 1.33,
        letterSpacing: -0.6,
        color: AppColors.ink,
      );
  static TextStyle get headingLg => _sans(
        size: 21,
        weight: FontWeight.w700,
        height: 1.4,
        letterSpacing: -0.5,
        color: AppColors.ink,
      );
  static TextStyle get headingMd =>
      _sans(size: 20, weight: FontWeight.w700, height: 1.4, color: AppColors.ink);
  static TextStyle get headingSm =>
      _sans(size: 18, weight: FontWeight.w700, height: 1.5, color: AppColors.ink);
  static TextStyle get headingSmMixed =>
      _sans(size: 18, weight: FontWeight.w600, height: 1.56, color: AppColors.ink);

  // Body.
  static TextStyle get bodyMd =>
      _sans(size: 16, weight: FontWeight.w400, height: 1.5, color: AppColors.body);
  static TextStyle get bodyStrong =>
      _sans(size: 16, weight: FontWeight.w600, height: 1.5, color: AppColors.ink);
  static TextStyle get bodySm =>
      _sans(size: 15, weight: FontWeight.w400, height: 1.71, color: AppColors.body);
  static TextStyle get bodySmStrong =>
      _sans(size: 15, weight: FontWeight.w600, height: 1.71, color: AppColors.ink);
  static TextStyle get bodyXs =>
      _sans(size: 14, weight: FontWeight.w500, height: 1.43, color: AppColors.body);

  // Captions & utility (uppercase variants used for eyebrows).
  static TextStyle get captionMd =>
      _sans(size: 14, weight: FontWeight.w700, height: 1.71, color: AppColors.body);
  static TextStyle get captionSm =>
      _sans(size: 13, weight: FontWeight.w500, height: 1.5, color: AppColors.mute);
  static TextStyle get utilityXs => _sans(
        size: 12,
        weight: FontWeight.w700,
        height: 1.33,
        letterSpacing: 0.4,
        color: AppColors.body,
      );

  /// Small label (e.g. bottom-nav). Caller supplies the color.
  static TextStyle captionXs(Color color) =>
      _sans(size: 11, weight: FontWeight.w600, height: 1.2, color: color);

  // Buttons.
  static TextStyle get buttonMd =>
      _sans(size: 14, weight: FontWeight.w700, height: 1.5, color: AppColors.onPrimary);
  static TextStyle get buttonSm =>
      _sans(size: 13, weight: FontWeight.w500, height: 1, color: AppColors.body);
}
