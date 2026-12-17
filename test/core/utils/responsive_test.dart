import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:riverpod_standard/core/utils/responsive/responsive.dart';

Future<void> _pump(
  WidgetTester tester,
  Size size,
  Widget Function(BuildContext) build, {
  TextScaler textScaler = TextScaler.noScaling,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MediaQuery(
      data: MediaQueryData(size: size, textScaler: textScaler),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Builder(builder: build),
      ),
    ),
  );
}

double _scaledTen(BuildContext c) => MediaQuery.textScalerOf(c).scale(10);

void main() {
  test('breakpoints', () {
    expect(Breakpoints.forWidth(375), DeviceType.mobile);
    expect(Breakpoints.forWidth(600), DeviceType.tablet);
    expect(Breakpoints.forWidth(1024), DeviceType.desktop);
  });

  for (final (size, expected) in [
    (const Size(375, 800), 'm'),
    (const Size(800, 1200), 't'),
    (const Size(1280, 800), 'd'),
  ]) {
    testWidgets('responsive() picks $expected at ${size.width}', (t) async {
      late String v;
      await _pump(t, size, (c) {
        v = c.responsive(mobile: 'm', tablet: 't', desktop: 'd');
        return const SizedBox();
      });
      expect(v, expected);
    });
  }

  testWidgets('missing tablet value falls back to mobile', (t) async {
    late int v;
    await _pump(t, const Size(800, 1200), (c) {
      v = c.responsive(mobile: 1);
      return const SizedBox();
    });
    expect(v, 1);
  });

  testWidgets('text scope multiplies with the user text scale', (t) async {
    late double scaled;
    await _pump(
      t,
      const Size(800, 1200),
      (c) => ResponsiveTextScope(
        child: Builder(
          builder: (c) {
            scaled = _scaledTen(c);
            return const SizedBox();
          },
        ),
      ),
      textScaler: const TextScaler.linear(1.5),
    );
    expect(scaled, closeTo(10 * 1.5 * 1.1, 1e-9));
  });

  testWidgets('phone text is untouched', (t) async {
    late double scaled;
    await _pump(
      t,
      const Size(375, 800),
      (c) => ResponsiveTextScope(
        child: Builder(
          builder: (c) {
            scaled = _scaledTen(c);
            return const SizedBox();
          },
        ),
      ),
    );
    expect(scaled, 10);
  });
}
