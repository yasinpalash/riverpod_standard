import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Window size classes (Material 3): compact/medium/expanded.
enum DeviceType { mobile, tablet, desktop }

class Breakpoints {
  Breakpoints._();

  static const double tablet = 600;
  static const double desktop = 1024;

  static DeviceType forWidth(double width) {
    if (width >= desktop) return DeviceType.desktop;
    if (width >= tablet) return DeviceType.tablet;
    return DeviceType.mobile;
  }
}

/// Reactive responsive helpers. They read `MediaQuery`, so widgets rebuild on
/// rotation, split-screen and window resize. No init step is needed.
extension ResponsiveContext on BuildContext {
  double get screenWidth => MediaQuery.sizeOf(this).width;
  DeviceType get deviceType => Breakpoints.forWidth(screenWidth);
  bool get isMobile => deviceType == DeviceType.mobile;
  bool get isTablet => deviceType == DeviceType.tablet;
  bool get isDesktop => deviceType == DeviceType.desktop;

  /// Short windows (phone in landscape, split-screen) cannot afford a
  /// permanent side panel even when they are wide.
  bool get isCompactHeight => MediaQuery.sizeOf(this).height < 480;

  /// Wide *and* tall enough for permanent side navigation.
  bool get hasRoomForSideNav => !isMobile && !isCompactHeight;

  bool get isLandscape =>
      MediaQuery.orientationOf(this) == Orientation.landscape;

  /// Picks a value per size class; larger classes fall back to the next
  /// smaller one, so only [mobile] is required.
  T responsive<T>({required T mobile, T? tablet, T? desktop}) =>
      switch (deviceType) {
        DeviceType.desktop => desktop ?? tablet ?? mobile,
        DeviceType.tablet => tablet ?? mobile,
        DeviceType.mobile => mobile,
      };

  /// Page padding that grows with the screen (16 / 24 / 32).
  double get gutter => responsive(mobile: 16.0, tablet: 24.0, desktop: 32.0);

  /// Grid column count suggestion (e.g. for `SliverGridDelegate`).
  int get gridColumns => responsive(mobile: 2, tablet: 3, desktop: 4);
}

/// Builds a different layout per size class.
class ResponsiveLayout extends StatelessWidget {
  const ResponsiveLayout({
    required this.mobile,
    this.tablet,
    this.desktop,
    super.key,
  });

  final WidgetBuilder mobile;
  final WidgetBuilder? tablet;
  final WidgetBuilder? desktop;

  @override
  Widget build(BuildContext context) => context.responsive<WidgetBuilder>(
    mobile: mobile,
    tablet: tablet,
    desktop: desktop,
  )(context);
}

/// Centers content and caps its width so forms and lists do not stretch
/// edge-to-edge on tablets.
class ContentConstraint extends StatelessWidget {
  const ContentConstraint({
    required this.child,
    this.maxWidth = 640,
    this.alignment = Alignment.topCenter,
    super.key,
  });

  final Widget child;
  final double maxWidth;
  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) => Align(
    alignment: alignment,
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: child,
    ),
  );
}

/// Scales text a little on larger screens, on top of the user's own
/// accessibility setting (the two multiply; neither replaces the other).
class ResponsiveTextScope extends StatelessWidget {
  const ResponsiveTextScope({required this.child, super.key});

  final Widget child;

  static double factorFor(DeviceType type) => switch (type) {
    DeviceType.mobile => 1.0,
    DeviceType.tablet => 1.1,
    DeviceType.desktop => 1.15,
  };

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final factor = factorFor(Breakpoints.forWidth(media.size.width));
    if (factor == 1.0) return child;
    return MediaQuery(
      data: media.copyWith(
        textScaler: _ComposedTextScaler(media.textScaler, factor),
      ),
      child: child,
    );
  }
}

class _ComposedTextScaler extends TextScaler {
  const _ComposedTextScaler(this._base, this._factor);

  final TextScaler _base;
  final double _factor;

  @override
  double scale(double fontSize) => _base.scale(fontSize * _factor);

  @override
  // ignore: deprecated_member_use
  double get textScaleFactor => scale(14) / 14;

  @override
  TextScaler clamp({
    double minScaleFactor = 0,
    double maxScaleFactor = double.infinity,
  }) {
    final c = _base.clamp(
      minScaleFactor: minScaleFactor,
      maxScaleFactor: math.max(minScaleFactor, maxScaleFactor),
    );
    return _ComposedTextScaler(c, _factor);
  }

  @override
  bool operator ==(Object other) =>
      other is _ComposedTextScaler &&
      other._base == _base &&
      other._factor == _factor;

  @override
  int get hashCode => Object.hash(_base, _factor);
}
