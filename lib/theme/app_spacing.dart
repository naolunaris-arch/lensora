/// Skala spasi dan radius eksak Lensora FIXX Minimalist System.
abstract final class AppSpacing {
  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 14;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double xxxl = 32;
  static const double huge = 48;

  /// Padding horizontal wajib Mobile Mitra (konten 342px pada viewport 390px).
  static const double screenHorizontal = 24;

  /// Tinggi Bottom Tab Bar persisten (4 tab).
  static const double bottomTabHeight = 76;

  /// Target sentuh minimum Android/WCAG (48x48dp).
  static const double minTouchTarget = 48;
}

abstract final class AppRadius {
  static const double indicator = 2;
  static const double skeleton = 6;
  static const double mini = 10;
  static const double cardAction = 11;
  static const double control = 12;
  static const double strip = 14;
  static const double card = 16;
  static const double pill = 22;
  static const double full = 999;
}
