import 'package:material_ui/material_ui.dart';
import 'package:riverpod_standard/core/utils/responsive/responsive.dart';
import 'package:riverpod_standard/core/theme/app_spacing.dart';

/// One destination of the app's primary navigation.
class AdaptiveDestination {
  const AdaptiveDestination({
    required this.icon,
    required this.label,
    this.selectedIcon,
  });

  final Widget icon;
  final Widget? selectedIcon;
  final String label;
}

/// A scaffold that adapts its navigation chrome to the window size class:
///
/// Phone class = narrow (<600) or short (<480 high, e.g. landscape phone).
///
/// | | phone | tablet | desktop |
/// |---|---|---|---|
/// | [destinations] | bottom `NavigationBar` | `NavigationRail` | extended rail |
/// | [drawer] only | modal drawer + hamburger | permanent side panel | permanent side panel |
///
/// Pass [destinations] for tabbed apps, or [drawer] for a drawer-style app.
/// Body content is capped at [maxBodyWidth] so lists and forms do not
/// stretch edge-to-edge on large screens (null = no cap).
class AdaptiveScaffold extends StatelessWidget {
  const AdaptiveScaffold({
    required this.body,
    this.appBar,
    this.drawer,
    this.destinations = const [],
    this.selectedIndex = 0,
    this.onDestinationSelected,
    this.floatingActionButton,
    this.maxBodyWidth,
    this.railLeading,
    super.key,
  });

  final PreferredSizeWidget? appBar;
  final Widget body;

  /// Drawer content for drawer-style apps (a `Drawer` widget).
  final Widget? drawer;

  final List<AdaptiveDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int>? onDestinationSelected;
  final Widget? floatingActionButton;
  final double? maxBodyWidth;
  final Widget? railLeading;

  @override
  Widget build(BuildContext context) {
    assert(
      destinations.isEmpty || destinations.length >= 2,
      'Provide at least two destinations, or none.',
    );
    final content =
        maxBodyWidth == null
            ? body
            : ContentConstraint(maxWidth: maxBodyWidth!, child: body);
    final hasTabs = destinations.isNotEmpty;

    if (!context.hasRoomForSideNav) {
      return Scaffold(
        appBar: appBar,
        drawer: hasTabs ? null : drawer,
        body: content,
        floatingActionButton: floatingActionButton,
        bottomNavigationBar:
            hasTabs
                ? NavigationBar(
                  selectedIndex: selectedIndex,
                  onDestinationSelected: onDestinationSelected,
                  destinations: [
                    for (final d in destinations)
                      NavigationDestination(
                        icon: d.icon,
                        selectedIcon: d.selectedIcon,
                        label: d.label,
                      ),
                  ],
                )
                : null,
      );
    }

    final Widget? side;
    if (hasTabs) {
      side = NavigationRail(
        extended: context.isDesktop,
        leading: railLeading,
        selectedIndex: selectedIndex,
        onDestinationSelected: onDestinationSelected,
        labelType:
            context.isDesktop
                ? NavigationRailLabelType.none
                : NavigationRailLabelType.all,
        destinations: [
          for (final d in destinations)
            NavigationRailDestination(
              icon: d.icon,
              selectedIcon: d.selectedIcon,
              label: Text(d.label),
            ),
        ],
      );
    } else if (drawer != null) {
      side = SizedBox(width: AppLayout.sidePanelWidth, child: drawer);
    } else {
      side = null;
    }

    return Scaffold(
      body: Row(
        children: [
          if (side != null) ...[
            side,
            const VerticalDivider(width: 1, thickness: 1),
          ],
          Expanded(
            child: Scaffold(
              appBar: appBar,
              body: content,
              floatingActionButton: floatingActionButton,
            ),
          ),
        ],
      ),
    );
  }
}
