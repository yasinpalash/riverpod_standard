@Tags(['tool'])
library;

import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:neos_finance/core/widgets/app_logo.dart';

/// Paints the app icon and splash images from [AppLogoPainter] into
/// `assets/branding/`. Not a real test: it only runs through `make icons`
/// (GENERATE_BRAND=1), which then feeds the files to flutter_launcher_icons
/// and flutter_native_splash (configs in `tool/branding/`).
void main() {
  final enabled = Platform.environment['GENERATE_BRAND'] == '1';

  test('generate brand assets', () async {
    // iOS master: full square, no transparency (iOS rounds it). Also the
    // legacy (pre-adaptive) Android icon.
    await _write(
      'assets/branding/app_icon.png',
      1024,
      const AppLogoPainter(tile: AppLogoTile.square),
      opaque: true,
    );
    // Android adaptive: 108 dp canvas, 72 dp visible, 66 dp safe circle.
    await _write(
      'assets/branding/app_icon_foreground.png',
      1024,
      const AppLogoPainter(tile: AppLogoTile.none, markScale: 2 / 3),
    );
    await _write(
      'assets/branding/app_icon_background.png',
      1024,
      const AppLogoPainter(tile: AppLogoTile.square, showMark: false),
      opaque: true,
    );
    // Native splash: the 96 dp rounded tile at 4x (A00).
    await _write(
      'assets/branding/splash_logo.png',
      384,
      const AppLogoPainter(),
    );
    // Android 12+ splash: 960 px canvas, icon inside a 640 px circle; the
    // same 96 dp tile (384 px) sits safely in the middle.
    await _write(
      'assets/branding/splash_android12.png',
      960,
      const AppLogoPainter(),
      paintSize: 384,
    );
    // Android notification (status bar) icon: white silhouette, 24 dp
    // (content 20 dp), written straight into the density folders.
    const densities = {
      'mdpi': 24,
      'hdpi': 36,
      'xhdpi': 48,
      'xxhdpi': 72,
      'xxxhdpi': 96,
    };
    for (final MapEntry(key: dpi, value: px) in densities.entries) {
      await _write(
        'android/app/src/main/res/drawable-$dpi/ic_stat_notification.png',
        px,
        const AppLogoPainter(
          tile: AppLogoTile.none,
          monochrome: true,
          markScale: 1.37,
        ),
      );
    }
  }, skip: enabled ? false : 'run with `make icons`');
}

Future<void> _write(
  String path,
  int canvasSize,
  AppLogoPainter painter, {
  int? paintSize,
  bool opaque = false, // documents intent; the tile fills every pixel
}) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  final s = (paintSize ?? canvasSize).toDouble();
  canvas.translate((canvasSize - s) / 2, (canvasSize - s) / 2);
  painter.paint(canvas, Size.square(s));
  final image = await recorder.endRecording().toImage(canvasSize, canvasSize);
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  File(path)
    ..parent.createSync(recursive: true)
    ..writeAsBytesSync(bytes!.buffer.asUint8List());
}
