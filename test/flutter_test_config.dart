import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

/// Picked up automatically by `flutter test` for every file under `test/`.
///
/// Goldens are rendered with the test font, so they lock layout only, but
/// anti-aliasing can still differ by a few pixels between macOS and the Linux
/// CI runner. This comparator accepts up to [tolerance] of differing pixels
/// and still fails on any real layout change (a moved or missing widget
/// changes far more than 0.5% of the image).
const double _tolerance = 0.005;

class _TolerantComparator extends LocalFileComparator {
  _TolerantComparator(super.testFile);

  @override
  Future<bool> compare(Uint8List imageBytes, Uri golden) async {
    final file = File.fromUri(basedir.resolveUri(golden));
    if (!file.existsSync()) {
      throw TestFailure(
        'Missing golden $golden. Run: make golden-update, then commit it.',
      );
    }
    final result = await GoldenFileComparator.compareLists(
      imageBytes,
      await file.readAsBytes(),
    );
    if (result.passed || result.diffPercent <= _tolerance) {
      if (!result.passed) {
        debugPrint(
          'Golden $golden differs by '
          '${(result.diffPercent * 100).toStringAsFixed(3)}% (within tolerance)',
        );
      }
      return true;
    }
    throw FlutterError(await generateFailureOutput(result, golden, basedir));
  }
}

Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  final current = goldenFileComparator;
  if (current is LocalFileComparator) {
    goldenFileComparator = _TolerantComparator(
      current.basedir.resolve('t.dart'),
    );
  }
  await testMain();
}
