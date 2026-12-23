import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Icon set of the handoff: Lucide outline icons (2 px stroke). Screens use
/// these names, never `Icons.*` or `LucideIcons.*` directly, so the set can be
/// swapped in one place.
class AppIcons {
  AppIcons._();

  // Bottom navigation
  static const IconData home = LucideIcons.house;
  static const IconData inbox = LucideIcons.squareCheck;
  static const IconData myDocs = LucideIcons.fileText;
  static const IconData lookup = LucideIcons.search;
  static const IconData more = LucideIcons.ellipsis;

  // Common
  static const IconData back = LucideIcons.chevronLeft;
  static const IconData chevronRight = LucideIcons.chevronRight;
  static const IconData chevronDown = LucideIcons.chevronDown;
  static const IconData notifications = LucideIcons.bell;
  static const IconData filter = LucideIcons.listFilter;
  static const IconData check = LucideIcons.check;
  static const IconData close = LucideIcons.x;
  static const IconData offline = LucideIcons.wifiOff;
  static const IconData logout = LucideIcons.logOut;
  static const IconData darkMode = LucideIcons.moon;
  static const IconData user = LucideIcons.user;
  static const IconData add = LucideIcons.plus;
  static const IconData edit = LucideIcons.pencil;

  // Approval timeline
  static const IconData resubmitted = LucideIcons.rotateCw;
  static const IconData returned = LucideIcons.undo2;

  // Quick lookups (H01).
  static const IconData accountBalance = LucideIcons.chartColumn;
  static const IconData stockOnHand = LucideIcons.box;
  static const IconData supplierDue = LucideIcons.userPlus;
}
