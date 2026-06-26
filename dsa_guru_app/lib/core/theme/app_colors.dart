import 'package:flutter/material.dart';

/// Color tokens transcribed 1:1 from DESIGN.md (PostHog-style system).
///
/// Do NOT hardcode colors anywhere in the app — always reference these.
/// The brand rule: cream canvas everywhere, exactly one saturated yellow CTA
/// per fold, flat hairline-bordered cards (no shadows).
abstract final class AppColors {
  // Brand / primary (the only saturated color in the system).
  static const primary = Color(0xFFF7A501);
  static const primaryPressed = Color(0xFFDD9001);
  static const primaryActive = Color(0xFFB17816);
  static const onPrimary = Color(0xFF23251D);

  // Text.
  static const ink = Color(0xFF23251D);
  static const body = Color(0xFF4D4F46);
  static const charcoal = Color(0xFF33342D);
  static const mute = Color(0xFF6C6E63);
  static const ash = Color(0xFF9B9C92);
  static const stone = Color(0xFFB6B7AF);

  // Surfaces.
  static const canvas = Color(0xFFEEEFE9);
  static const surfaceSoft = Color(0xFFE5E7E0);
  static const surfaceCard = Color(0xFFFFFFFF);
  static const surfaceDoc = Color(0xFFFCFCFA);
  static const surfaceDark = Color(0xFF23251D);
  static const onDark = Color(0xFFFFFFFF);

  // Hairlines (borders / dividers — used instead of shadows).
  static const hairline = Color(0xFFBFC1B7);
  static const hairlineSoft = Color(0xFFDCDFD2);

  // Semantic / links.
  static const linkBlue = Color(0xFF1D4ED8);
  static const linkTeal = Color(0xFF1078A3);

  // Callout banner accents (doc-content only): tip/info, success, warning, note.
  static const accentBlue = Color(0xFF2C84E0);
  static const accentBlueSoft = Color(0xFFDCEAF6);
  static const accentRed = Color(0xFFCD4239);
  static const accentRedSoft = Color(0xFFF7D6D3);
  static const accentGreen = Color(0xFF2C8C66);
  static const accentGreenSoft = Color(0xFFD9EDDF);
  static const accentPurple = Color(0xFF7C44A6);
  static const accentPurpleSoft = Color(0xFFE7D8EE);

  static const focusRing = Color(0x803B82F6); // rgba(59,130,246,0.5)
}
