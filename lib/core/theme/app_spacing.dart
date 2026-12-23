/// Layout tokens. Use these instead of literals like `EdgeInsets.all(16)`.
/// Scale from the handoff: 4 · 8 · 12 · 16 · 20 · 24 · 32 (4-pt grid).
class AppSpacing {
  AppSpacing._();

  static const double xs = 4;
  static const double sm = 8;
  static const double compact = 12;
  static const double md = 16;
  static const double relaxed = 20;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;

  /// Side padding inside document cards (measured on P01: 14 + 1 px border).
  static const double cardInset = 14;
}

/// Corner radii. The handoff JSON gives sm 10, md 14, card 20, sheet 32,
/// pill 999; the screens were measured to settle where they disagree:
/// fields and buttons 14, cards 20, bottom sheets 20 (not 32), badges 6.
class AppRadius {
  AppRadius._();

  /// Status badges (board "r6 chip").
  static const double badge = 6;

  /// Toasts, banners, small tiles.
  static const double sm = 10;

  /// Text fields, buttons, hero summary card, segmented control.
  static const double md = 14;

  /// Count and lookup tiles on Home (H01, measured).
  static const double tile = 16;

  /// Document cards, list cards, dialogs.
  static const double card = 20;

  /// Top corners of bottom sheets. The JSON says 32; every sheet in the
  /// screens (P02, P04, P05) is drawn at 20.
  static const double sheet = 20;

  /// Chips, filter pills.
  static const double pill = 999;
}

/// Minimum interactive size (handoff: 44 px touch targets).
class AppTouch {
  AppTouch._();

  static const double min = 44;
  static const double button = 48;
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
