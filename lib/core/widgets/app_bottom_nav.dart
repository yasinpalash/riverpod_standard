import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:neos_finance/core/theme/app_motion.dart';
import 'package:neos_finance/core/theme/app_spacing.dart';
import 'package:neos_finance/core/theme/custom_themes/app_text_styles.dart';
import 'package:neos_finance/core/utils/extensions/build_context_extensions.dart';
import 'package:neos_finance/core/widgets/adaptive_destination.dart';

/// Bottom navigation with a "liquid crest".
///
/// * flat surface bar with a hairline; under the active tab the surface swells
///   into a smooth crest that carries a glowing brand-gradient orb
/// * active: white 22 px icon lifted into the orb + bold primary label;
///   inactive: muted icon and label
/// * pending count: red pill with a ring on the icon's top-right
/// * tab change (handoff "Motion & interaction", 250 ms): orb and crest stretch
///   and flow to the new tab like a wave, icons rise as it reaches them, the
///   new one bounces 1 → 1.15 → 1, with a selection haptic. Reduced motion: the
///   orb cross-fades, nothing slides or scales.
///
/// Kept cheap for low-end devices: one [AnimationController] drives everything;
/// movement only repaints, and only icons the orb touches are re-tinted; shaders
/// are created once per tab change; repaint boundaries keep the page and the
/// bar's shadow out of it; no blur, clipping or see-through; no frames while
/// idle.
///
/// The crest paints [crestHeight] above the bar, over the page, so it takes no
/// layout space. Each tab fills its share of the width and is at least 44 high;
/// the bar grows with the user's text size instead of clipping.
class AppBottomNav extends StatefulWidget {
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

  /// Height of the row the icons sit in (before the active one is lifted).
  static const double iconSlot = 32;
  static const double orbSize = 44;

  /// How far the active icon and the orb rise above the icon row.
  static const double lift = 10;

  /// How far the crest rises above the bar's top edge.
  static const double crestHeight = 13;

  @override
  State<AppBottomNav> createState() => _AppBottomNavState();
}

class _AppBottomNavState extends State<AppBottomNav>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppMotion.tabChange,
    value: 1,
  );

  late final Animation<double> _bounce = TweenSequence<double>([
    TweenSequenceItem(tween: Tween(begin: 1, end: 1.15), weight: 40),
    TweenSequenceItem(tween: Tween(begin: 1.15, end: 1), weight: 60),
  ]).chain(CurveTween(curve: AppMotion.easeStandard)).animate(_controller);

  late _OrbSpan _from = _OrbSpan.at(widget.selectedIndex);

  @override
  void didUpdateWidget(AppBottomNav old) {
    super.didUpdateWidget(old);
    if (widget.selectedIndex == old.selectedIndex) return;
    final reduce = AppMotion.reduceMotion(context);
    // Start from where the orb is now, so quick taps never make it jump.
    _from =
        reduce
            ? _OrbSpan.at(old.selectedIndex)
            : _OrbSpan.lerp(_from, old.selectedIndex, _controller.value);
    _controller
      ..duration = AppMotion.of(context, AppMotion.tabChange)
      ..forward(from: 0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _select(int index) {
    if (index == widget.selectedIndex) return;
    HapticFeedback.selectionClick();
    widget.onSelected(index);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final reduce = AppMotion.reduceMotion(context);
    final surface = Theme.of(context).colorScheme.surfaceContainerLowest;
    return DecoratedBox(
      decoration: BoxDecoration(color: surface, boxShadow: colors.cardShadow),
      child: SafeArea(
        top: false,
        child: RepaintBoundary(
          child: Stack(
            children: [
              Positioned.fill(
                child: RepaintBoundary(
                  child: CustomPaint(
                    painter: _CrestPainter(
                      progress: _controller,
                      from: _from,
                      to: widget.selectedIndex,
                      count: widget.destinations.length,
                      surface: surface,
                      hairline: colors.divider,
                      gradient: colors.primaryGradient,
                      glow: colors.primaryGlow.firstOrNull?.color,
                      fade: reduce,
                      textDirection: Directionality.of(context),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final (i, d) in widget.destinations.indexed)
                      Expanded(
                        child: _NavItem(
                          destination: d,
                          selected: i == widget.selectedIndex,
                          near: _controller.drive(
                            _NearTween(
                              index: i,
                              from: _from,
                              to: widget.selectedIndex,
                              fade: reduce,
                            ),
                          ),
                          still: reduce,
                          bounce:
                              i == widget.selectedIndex && !reduce
                                  ? _bounce
                                  : kAlwaysCompleteAnimation,
                          onTap: () => _select(i),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Where the orb's two ends sit, in tab units (1.0 = centred on tab 1).
/// The ends differ only while it stretches between tabs.
@immutable
class _OrbSpan {
  const _OrbSpan(this.start, this.end);

  _OrbSpan.at(int index) : this(index.toDouble(), index.toDouble());

  /// The end facing the target leads and the other one catches up.
  factory _OrbSpan.lerp(_OrbSpan from, int to, double t) {
    final lead = AppMotion.easeStandard.transform(t);
    final trail = Curves.easeOut.transform(t);
    final forward = to >= from.end;
    return _OrbSpan(
      lerpDouble(from.start, to, forward ? trail : lead)!,
      lerpDouble(from.end, to, forward ? lead : trail)!,
    );
  }

  final double start;
  final double end;

  double get center => (start + end) / 2;
}

/// How close the orb is to tab [index]: 0 = a tab or more away, 1 = on it.
/// Follows the orb's position, not time, so icons rise and turn white exactly
/// as it passes and interrupted changes never make one jump. With [fade]
/// (reduced motion) the old and new tab simply cross over.
class _NearTween extends Animatable<double> {
  const _NearTween({
    required this.index,
    required this.from,
    required this.to,
    required this.fade,
  });

  final int index;
  final _OrbSpan from;
  final int to;
  final bool fade;

  @override
  double transform(double t) {
    if (fade) {
      if (index == to) return t;
      return index == from.center ? 1 - t : 0;
    }
    final distance = (_OrbSpan.lerp(from, to, t).center - index).abs();
    return (1 - distance).clamp(0.0, 1.0);
  }
}

/// Lifts the active icon into the orb (offset in fractions of the icon slot).
final _lift = Tween<Offset>(
  begin: Offset.zero,
  end: const Offset(0, -AppBottomNav.lift / AppBottomNav.iconSlot),
);

/// The icon turns to its on-orb color only once the orb is under it.
const _tint = Interval(0.35, 0.8);

class _CrestPainter extends CustomPainter {
  _CrestPainter({
    required this.progress,
    required this.from,
    required this.to,
    required this.count,
    required this.surface,
    required this.hairline,
    required this.gradient,
    required this.glow,
    required this.fade,
    required this.textDirection,
  }) : super(repaint: progress);

  final Animation<double> progress;
  final _OrbSpan from;
  final int to;
  final int count;
  final Color surface;
  final Color hairline;
  final Gradient gradient;

  /// Soft light under the orb; null for none (dark theme).
  final Color? glow;
  final bool fade;
  final TextDirection textDirection;

  static const double _crestHalfWidth = 42;

  /// The orb stretches at most this much, however far it travels.
  static const double _maxStretch = 36;
  static const double _glowRadius = 28;
  static const double _glowDrop = 7;

  /// Orb centre, measured from the bar's top edge.
  static const double _orbY =
      AppSpacing.sm + AppBottomNav.iconSlot / 2 - AppBottomNav.lift;

  // Drawn around the origin and moved with the canvas, so the shaders are
  // reused by every frame.
  late final Paint _orbPaint =
      Paint()
        ..shader = gradient.createShader(
          Rect.fromCircle(
            center: Offset.zero,
            radius: AppBottomNav.orbSize / 2,
          ),
          textDirection: textDirection,
        );
  late final Paint? _glowPaint =
      glow == null
          ? null
          : (Paint()
            ..shader = RadialGradient(
              colors: [glow!, glow!.withValues(alpha: 0)],
              stops: const [0.6, 1],
            ).createShader(
              Rect.fromCircle(center: Offset.zero, radius: _glowRadius),
            ));
  late final Paint _fillPaint = Paint();
  late final Paint _linePaint =
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1;

  @override
  void paint(Canvas canvas, Size size) {
    _linePaint.color = hairline;
    canvas.drawLine(const Offset(0, 0.5), Offset(size.width, 0.5), _linePaint);

    final t = progress.value;
    if (!fade) {
      _paintCrest(canvas, size, _OrbSpan.lerp(from, to, t), 1);
      return;
    }
    if (t < 1) _paintCrest(canvas, size, from, 1 - t);
    _paintCrest(canvas, size, _OrbSpan.at(to), t);
  }

  void _paintCrest(Canvas canvas, Size size, _OrbSpan span, double opacity) {
    if (opacity == 0) return;
    final tab = size.width / count;
    final stretch = math.min((span.end - span.start).abs() * tab, _maxStretch);
    final squash = stretch / _maxStretch;
    var x = (span.center + 0.5) * tab;
    if (textDirection == TextDirection.rtl) x = size.width - x;

    canvas
      ..save()
      ..translate(x, 0);

    // The wave gets wider and lower while it travels.
    final w = _crestHalfWidth + stretch / 2;
    final top = 0.5 - AppBottomNav.crestHeight * (1 - 0.45 * squash);
    final crest =
        Path()
          ..moveTo(-w, 0.5)
          ..cubicTo(-w * 0.57, 0.5, -w * 0.52, top, 0, top)
          ..cubicTo(w * 0.52, top, w * 0.57, 0.5, w, 0.5);
    _fillPaint.color = surface.withValues(alpha: surface.a * opacity);
    _linePaint.color = hairline.withValues(alpha: hairline.a * opacity);
    canvas
      ..drawPath(
        Path.from(crest)
          ..lineTo(w, 1)
          ..lineTo(-w, 1)
          ..close(),
        _fillPaint,
      )
      ..drawPath(crest, _linePaint)
      ..translate(0, _orbY);

    // With a shader only the paint's alpha is used.
    final alpha = Color.from(alpha: opacity, red: 0, green: 0, blue: 0);
    if (_glowPaint case final glowPaint?) {
      // Dimmed while the crest is low, so light never spills onto the page.
      glowPaint.color = alpha.withValues(alpha: opacity * (1 - squash));
      canvas
        ..save()
        ..translate(0, _glowDrop)
        ..drawCircle(Offset.zero, _glowRadius, glowPaint)
        ..restore();
    }
    _orbPaint.color = alpha;
    final height = AppBottomNav.orbSize - 8 * squash;
    canvas
      ..drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset.zero,
            width: AppBottomNav.orbSize + stretch,
            height: height,
          ),
          Radius.circular(height / 2),
        ),
        _orbPaint,
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_CrestPainter old) =>
      from != old.from ||
      to != old.to ||
      count != old.count ||
      surface != old.surface ||
      hairline != old.hairline ||
      gradient != old.gradient ||
      glow != old.glow ||
      fade != old.fade ||
      textDirection != old.textDirection;
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.destination,
    required this.selected,
    required this.near,
    required this.still,
    required this.bounce,
    required this.onTap,
  });

  final AdaptiveDestination destination;
  final bool selected;

  /// Closeness of the orb, 0..1 (see [_NearTween]).
  final Animation<double> near;

  /// Reduced motion: the icon takes its place at once.
  final bool still;
  final Animation<double> bounce;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    final muted = context.appColors.muted;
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
            mainAxisSize: MainAxisSize.min,
            children: [
              SlideTransition(
                position:
                    still
                        ? AlwaysStoppedAnimation(
                          _lift.transform(selected ? 1 : 0),
                        )
                        : near.drive(_lift),
                child: SizedBox(
                  height: AppBottomNav.iconSlot,
                  child: Center(
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        ScaleTransition(
                          scale: bounce,
                          child: AnimatedBuilder(
                            animation: near,
                            builder:
                                (_, child) => IconTheme(
                                  data: IconThemeData(
                                    color: Color.lerp(
                                      muted,
                                      c.onPrimary,
                                      _tint.transform(near.value),
                                    ),
                                    size: AppBottomNav.iconSize,
                                  ),
                                  child: child!,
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
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              DefaultTextStyle(
                style: AppTextStyles.navLabel
                    .withWeight(selected ? FontWeight.w700 : FontWeight.w600)
                    .copyWith(color: selected ? c.primary : muted),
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
