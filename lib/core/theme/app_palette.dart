import 'package:material_ui/material_ui.dart';

/// Raw "Ledger" palette from the UI handoff (docs/Mobile-Handoff-ui.pdf,
/// page "Design system"). Do NOT use directly in widgets: read colors from the
/// theme instead (`context.colors` / `context.appColors`) so light/dark work.
/// Only `lib/core/theme/` may touch this file.
class AppColors {
  AppColors._();

  // ── Brand (light) ────────────────────────────────────────────────────────
  static const Color primary = Color(0xFF2563EB);
  static const Color primaryPressed = Color(0xFF1D4ED8);
  static const Color accent = Color(0xFF3B82F6); // "sky light", gradient end
  static const Color tint = Color(0xFFEFF6FF);
  static const Color tintSoft = Color(0xFFF5F9FF);
  static const Color heroStart = Color(0xFF0F2744);
  static const Color heroEnd = Color(0xFF1E40AF);

  // ── Neutrals (light) ─────────────────────────────────────────────────────
  static const Color ink = Color(0xFF2B3648); // text, never pure black
  static const Color text2 = Color(0xFF526073);
  static const Color muted = Color(0xFF64748B);
  static const Color placeholder = Color(0xFF94A3B8);
  static const Color border = Color(0xFFE2E8F0);
  static const Color divider = Color(0xFFEDF1F6);
  static const Color ground = Color(0xFFF5F7FA); // page background
  static const Color surface = Color(0xFFFFFFFF); // cards, app bar, sheets
  static const Color shadow = Color(0xFF1E293B);

  // ── Document status (light): color, background, text ─────────────────────
  static const Color success = Color(0xFF16A34A);
  static const Color successBg = Color(0xFFDCFCE7);
  static const Color successText = Color(0xFF15803D);
  static const Color warning = Color(0xFFD97706);
  static const Color warningBg = Color(0xFFFEF5E1);
  static const Color warningText = Color(0xFFB45309);
  static const Color danger = Color(0xFFE11D48);
  static const Color dangerBg = Color(0xFFFFECEF);
  static const Color dangerText = Color(0xFFBE123C);
  static const Color returned = Color(0xFF7C3AED);
  static const Color returnedBg = Color(0xFFF1EBFE);
  static const Color returnedText = Color(0xFF6D28D9);

  // ── Measured from the handoff screens / component board (not in its JSON) ─
  /// Field, secondary-button and unselected-chip border (board: #CBD5E1).
  static const Color borderStrong = Color(0xFFCBD5E1);

  /// Segmented-control track, pressed secondary button, DRAFT badge.
  static const Color surfaceMuted = Color(0xFFEEF2F7);

  /// Text on grey (DRAFT / CANCELLED / CLOSED / REVERSED) badges.
  static const Color neutralText = Color(0xFF3A4558);

  /// Border of the destructive (Reject) button at rest.
  static const Color dangerOutline = Color(0xFFFECDD5);

  /// Offline / caution surfaces (board "Offline" state card).
  static const Color warningSurface = Color(0xFFFFFBEB);
  static const Color warningOutline = Color(0xFFFDE3A7);

  // ── Dark mode ────────────────────────────────────────────────────────────
  // NOT in the handoff (it only defines light). Derived from the same hues and
  // checked for 4.5:1 contrast; ask the designer to confirm before release.
  static const Color darkPrimary = Color(0xFF60A5FA);
  static const Color darkOnPrimary = Color(0xFF0B1B3A);
  static const Color darkPrimaryPressed = Color(0xFF3B82F6);
  static const Color darkTint = Color(0xFF16284A);
  static const Color darkInk = Color(0xFFE2E8F0);
  static const Color darkText2 = Color(0xFFB6C2D2);
  static const Color darkMuted = Color(0xFF94A3B8);
  static const Color darkPlaceholder = Color(0xFF64748B);
  static const Color darkBorder = Color(0xFF263449);
  static const Color darkDivider = Color(0xFF1B2940);
  static const Color darkGround = Color(0xFF0B1220);
  static const Color darkSurface = Color(0xFF111B2E);
  static const Color darkSurfaceHigh = Color(0xFF18253B);
  static const Color darkHeroStart = Color(0xFF0B1B33);
  static const Color darkHeroEnd = Color(0xFF1E3A8A);
  static const Color darkSuccess = Color(0xFF4ADE80);
  static const Color darkSuccessBg = Color(0xFF12351F);
  static const Color darkSuccessText = Color(0xFF86EFAC);
  static const Color darkWarning = Color(0xFFFBBF24);
  static const Color darkWarningBg = Color(0xFF3A2A0B);
  static const Color darkWarningText = Color(0xFFFCD34D);
  static const Color darkDanger = Color(0xFFFB7185);
  static const Color darkDangerBg = Color(0xFF4A1521);
  static const Color darkDangerText = Color(0xFFFDA4AF);
  static const Color darkReturned = Color(0xFFA78BFA);
  static const Color darkReturnedBg = Color(0xFF2E1F5E);
  static const Color darkReturnedText = Color(0xFFC4B5FD);
  static const Color darkBorderStrong = Color(0xFF334460);
  static const Color darkSurfaceMuted = Color(0xFF1B2940);
  static const Color darkNeutralText = Color(0xFFCBD5E1);
  static const Color darkDangerOutline = Color(0xFF7F1D35);
  static const Color darkWarningSurface = Color(0xFF2A2214);
  static const Color darkWarningOutline = Color(0xFF6B4A12);
}
