import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:neos_finance/core/theme/app_motion.dart';
import 'package:neos_finance/core/theme/app_spacing.dart';
import 'package:neos_finance/core/theme/custom_themes/app_text_styles.dart';
import 'package:neos_finance/core/utils/extensions/build_context_extensions.dart';
import 'package:neos_finance/core/widgets/adaptive_destination.dart';

/// Bottom navigation, measured from the handoff screens (H01, P01):
///
/// * white bar, 1 px `divider` line on top, no shadow
/// * 22 px outline icon above an 11 px label; no indicator pill
/// * active: primary icon + bold primary label; inactive: muted
/// * pending count: red pill with a white ring on the icon's top-right
/// * tab change: the icon bounces 1 → 1.15 → 1 in 250 ms (plain fade when
///   the OS asks for reduced motion), with a selection haptic
///
/// Each tab fills its share of the width and is at least 44 high; the bar grows
/// with the user's text size instead of clipping.
class AppBottomNav extends StatelessWidget {
  const AppBottomNav({
    required this.destinations,
    required this.selectedIndex,
    required this.onSelected,
    super.key,
  });

  final List<AdaptiveDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  static const double iconSize = 22;

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.surfaceContainerLowest,
        border: Border(top: BorderSide(color: context.appColors.divider)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.only(
            top: AppSpacing.compact,
            bottom: AppSpacing.sm,
          ),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < destinations.length; i++)
                  Expanded(
                    child: _NavItem(
                      destination: destinations[i],
                      selected: i == selectedIndex,
                      onTap: () {
                        if (i == selectedIndex) return;
                        HapticFeedback.selectionClick();
                        onSelected(i);
                      },
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.destination,
    required this.selected,
    required this.onTap,
  });

  final AdaptiveDestination destination;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    final color = selected ? c.primary : context.appColors.muted;
    final duration = AppMotion.of(context, AppMotion.tabChange);
    final icon =
        selected
            ? destination.selectedIcon ?? destination.icon
            : destination.icon;
    final count = destination.badgeCount;

    return Semantics(
      button: true,
      selected: selected,
      label: count > 0 ? '${destination.label}, $count' : destination.label,
      excludeSemantics: true,
      child: InkResponse(
        onTap: onTap,
        containedInkWell: true,
        highlightShape: BoxShape.rectangle,
        splashFactory: NoSplash.splashFactory,
        highlightColor: Colors.transparent,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppTouch.min),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  _Bounce(
                    selected: selected,
                    duration: duration,
                    child: IconTheme(
                      data: IconThemeData(
                        color: color,
                        size: AppBottomNav.iconSize,
                      ),
                      child: icon,
                    ),
                  ),
                  if (count > 0)
                    PositionedDirectional(
                      start: AppBottomNav.iconSize - AppSpacing.sm,
                      top: -AppSpacing.sm,
                      child: _CountBadge(count: count),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              AnimatedDefaultTextStyle(
                duration: duration,
                curve: AppMotion.easeStandard,
                style: AppTextStyles.navLabel
                    .withWeight(selected ? FontWeight.w700 : FontWeight.w600)
                    .copyWith(color: color),
                child: Text(
                  destination.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Plays 1 → 1.15 → 1 when [selected] turns true (not on first build).
class _Bounce extends StatefulWidget {
  const _Bounce({
    required this.selected,
    required this.duration,
    required this.child,
  });

  final bool selected;
  final Duration duration;
  final Widget child;

  @override
  State<_Bounce> createState() => _BounceState();
}

class _BounceState extends State<_Bounce> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
    value: 1,
  );

  static final _scale = TweenSequence<double>([
    TweenSequenceItem(tween: Tween(begin: 1, end: 1.15), weight: 40),
    TweenSequenceItem(tween: Tween(begin: 1.15, end: 1), weight: 60),
  ]).chain(CurveTween(curve: AppMotion.easeStandard));

  @override
  void didUpdateWidget(_Bounce old) {
    super.didUpdateWidget(old);
    _controller.duration = widget.duration;
    if (widget.selected && !old.selected && !AppMotion.reduceMotion(context)) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      ScaleTransition(scale: _scale.animate(_controller), child: widget.child);
}

/// Red pill with a 2 px ring in the bar color; animates when the count
/// changes (the inbox count ticks down after an approval).
class _CountBadge extends StatelessWidget {
  const _CountBadge({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    final text = count > 99 ? '99+' : '$count';
    return AnimatedSwitcher(
      duration: AppMotion.of(context, AppMotion.press),
      transitionBuilder: (child, a) => ScaleTransition(scale: a, child: child),
      child: Container(
        key: ValueKey(text),
        constraints: const BoxConstraints(
          minWidth: AppSpacing.relaxed,
          minHeight: AppSpacing.relaxed,
        ),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: c.error,
          borderRadius: BorderRadius.circular(AppRadius.pill),
          border: Border.all(color: c.surfaceContainerLowest, width: 2),
        ),
        child: Text(
          text,
          style: AppTextStyles.navLabel
              .withWeight(FontWeight.w700)
              .copyWith(color: c.onError, height: 1),
        ),
      ),
    );
  }
}
