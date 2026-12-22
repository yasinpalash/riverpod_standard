import 'package:material_ui/material_ui.dart';
import 'package:neos_finance/core/theme/app_brand.dart';

/// Shape of the tile behind the [AppLogo] mark.
enum AppLogoTile {
  /// Rounded square (splash, iOS look).
  rounded,

  /// Circle (Android adaptive icon preview).
  circle,

  /// Full square: the iOS 1024 master (iOS rounds it itself) and the Android
  /// adaptive background.
  square,

  /// No tile: only the document and badge (Android adaptive foreground).
  none,
}

/// The app mark: a white document with a navy check badge on the blue →
/// navy tile. Drawn in code from the handoff's vector icon (page 13), so it
/// is sharp at any size and the launcher icons are generated from it
/// (`make icons`).
class AppLogo extends StatelessWidget {
  const AppLogo({
    this.size = 96,
    this.tile = AppLogoTile.rounded,
    this.semanticsLabel,
    super.key,
  });

  final double size;
  final AppLogoTile tile;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final logo = CustomPaint(
      size: Size.square(size),
      painter: AppLogoPainter(tile: tile),
    );
    if (semanticsLabel == null) return ExcludeSemantics(child: logo);
    return Semantics(image: true, label: semanticsLabel, child: logo);
  }
}

/// Paints [AppLogo]. Public so the icon generator can paint to a canvas.
///
/// Geometry, as fractions of the tile side (measured on the vector icon):
/// document 0.281–0.756 × 0.216–0.821, corner 0.065; two lines 0.04 thick
/// at y 0.388 / 0.455; badge circle centre (0.648, 0.670), radius 0.151;
/// check 0.032 thick.
class AppLogoPainter extends CustomPainter {
  const AppLogoPainter({
    this.tile = AppLogoTile.rounded,
    this.markScale = 1,
    this.showMark = true,
    this.monochrome = false,
  });

  final AppLogoTile tile;

  /// False paints the tile only (Android adaptive background).
  final bool showMark;

  /// One-color silhouette for the Android notification (status bar) icon:
  /// white document and badge, lines and check cut out, a clear ring
  /// between badge and document. Use with [AppLogoTile.none].
  final bool monochrome;

  /// Scales the mark around the centre; the adaptive foreground uses 2/3
  /// (the 72 of 108 dp that stays visible).
  final double markScale;

  /// Corner radius of the rounded tile, as a fraction of its side (A00: 24
  /// on 96).
  static const double tileRadius = 0.25;

  @override
  void paint(Canvas canvas, Size size) {
    final side = size.shortestSide;
    final rect = Offset.zero & Size.square(side);

    if (tile != AppLogoTile.none) {
      final paint =
          Paint()
            ..shader = const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [AppBrand.tileStart, AppBrand.tileEnd],
            ).createShader(rect);
      switch (tile) {
        case AppLogoTile.rounded:
          canvas.drawRRect(
            RRect.fromRectAndRadius(rect, Radius.circular(side * tileRadius)),
            paint,
          );
        case AppLogoTile.circle:
          canvas.drawCircle(rect.center, side / 2, paint);
        case AppLogoTile.square:
          canvas.drawRect(rect, paint);
        case AppLogoTile.none:
          break;
      }
    }

    if (!showMark) return;
    if (monochrome) {
      _paintMonochrome(canvas, side);
      return;
    }
    canvas
      ..save()
      ..translate(side / 2, side / 2)
      ..scale(markScale)
      ..translate(-side / 2, -side / 2);
    double u(double f) => f * side;

    // Document.
    canvas.drawRRect(
      RRect.fromLTRBR(
        u(0.281),
        u(0.216),
        u(0.756),
        u(0.821),
        Radius.circular(u(0.065)),
      ),
      Paint()..color = AppBrand.white,
    );

    // Two text lines (round caps), the second shorter.
    final line =
        Paint()
          ..color = AppBrand.docLines
          ..strokeWidth = u(0.0405)
          ..strokeCap = StrokeCap.round;
    canvas
      ..drawLine(Offset(u(0.409), u(0.388)), Offset(u(0.628), u(0.388)), line)
      ..drawLine(Offset(u(0.409), u(0.455)), Offset(u(0.567), u(0.455)), line);

    // Check badge.
    final centre = Offset(u(0.648), u(0.670));
    canvas.drawCircle(centre, u(0.151), Paint()..color = AppBrand.badge);
    final check =
        Path()
          ..moveTo(u(0.594), u(0.670))
          ..lineTo(u(0.628), u(0.702))
          ..lineTo(u(0.697), u(0.637));
    canvas
      ..drawPath(
        check,
        Paint()
          ..color = AppBrand.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = u(0.0324)
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      )
      ..restore();
  }

  @override
  bool shouldRepaint(AppLogoPainter old) =>
      old.tile != tile ||
      old.markScale != markScale ||
      old.showMark != showMark ||
      old.monochrome != monochrome;

  void _paintMonochrome(Canvas canvas, double side) {
    double u(double f) => f * side;
    final white = Paint()..color = AppBrand.white;
    final cut =
        Paint()
          ..blendMode = BlendMode.clear
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round;
    final centre = Offset(u(0.648), u(0.670));
    canvas
      ..saveLayer(Offset.zero & Size.square(side), Paint())
      ..translate(side / 2, side / 2)
      ..scale(markScale)
      ..translate(-side / 2, -side / 2)
      // The mark sits a little right/low on the tile; centre it alone.
      ..translate(u(-0.04), u(-0.018))
      ..drawRRect(
        RRect.fromLTRBR(
          u(0.281),
          u(0.216),
          u(0.756),
          u(0.821),
          Radius.circular(u(0.065)),
        ),
        white,
      )
      ..drawLine(
        Offset(u(0.409), u(0.388)),
        Offset(u(0.628), u(0.388)),
        cut..strokeWidth = u(0.0405),
      )
      ..drawLine(Offset(u(0.409), u(0.455)), Offset(u(0.567), u(0.455)), cut)
      ..drawCircle(
        centre,
        u(0.151 + 0.035),
        Paint()..blendMode = BlendMode.clear,
      )
      ..drawCircle(centre, u(0.151), white)
      ..drawPath(
        Path()
          ..moveTo(u(0.594), u(0.670))
          ..lineTo(u(0.628), u(0.702))
          ..lineTo(u(0.697), u(0.637)),
        Paint()
          ..blendMode = BlendMode.clear
          ..style = PaintingStyle.stroke
          ..strokeWidth = u(0.045)
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      )
      ..restore();
  }
}
