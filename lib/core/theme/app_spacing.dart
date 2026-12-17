/// Layout tokens. Use these instead of literals like `EdgeInsets.all(16)`.
class AppSpacing {
  AppSpacing._();

  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;
}

class AppRadius {
  AppRadius._();

  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
}

/// Layout size tokens shared by adaptive screens and widgets.
class AppLayout {
  AppLayout._();

  /// Narrowest a grid tile may get before the column count drops.
  static const double minTileWidth = 320;

  /// Base height of a list/grid tile at text scale 1.0.
  static const double tileHeight = 88;

  /// Width of the permanent side panel (drawer/rail) on large windows.
  static const double sidePanelWidth = 304;

  /// Max width of a centered form (login, sign-up).
  static const double formMaxWidth = 480;

  /// Max width of main page content on very wide windows.
  static const double contentMaxWidth = 1100;
}
