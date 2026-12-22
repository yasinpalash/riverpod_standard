import 'package:material_ui/material_ui.dart';

/// One destination of the app's primary navigation (bottom bar or rail).
class AdaptiveDestination {
  const AdaptiveDestination({
    required this.icon,
    required this.label,
    this.selectedIcon,
    this.badgeCount = 0,
  });

  final Widget icon;
  final Widget? selectedIcon;
  final String label;

  /// Pending items shown as a small red count; 0 hides it.
  final int badgeCount;
}
