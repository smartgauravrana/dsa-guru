/// Spacing scale from DESIGN.md (8px base with fine 2/4/6 steps).
abstract final class AppSpacing {
  static const double xxs = 2;
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
  static const double section = 80;
}

/// Border-radius scale from DESIGN.md. Vocabulary clusters at 4–6px; the only
/// fully-rounded elements are pill chips and pill CTAs.
abstract final class AppRadii {
  static const double none = 0;
  static const double xs = 2;
  static const double sm = 4;
  static const double md = 6;
  static const double lg = 8;
  static const double full = 9999;
}
