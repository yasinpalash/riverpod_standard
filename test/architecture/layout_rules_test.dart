import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Enforces the responsive rule: screens use `AdaptiveScaffold` and the
/// `context.*` helpers from `responsive.dart`, never raw `Scaffold` or
/// `MediaQuery` size reads.
void main() {
  /// Files allowed a plain `Scaffold` and why.
  const scaffoldAllowlist = {
    'lib/core/widgets/adaptive_scaffold.dart': 'the adaptive wrapper itself',
    'lib/core/widgets/app_error_view.dart': 'centered full-page error state',
    'lib/shared/widgets/not_found_screen.dart': 'centered message page',
    'lib/core/widgets/app_loading.dart': 'centered loader',
    'lib/features/splash/presentation/screens/splash_screen.dart':
        'centered splash',
    'lib/features/authentication/presentation/screens/login_screen.dart':
        'single centered form, width-capped via ContentConstraint',
  };
  const mediaQueryAllowlist = {'lib/core/utils/responsive/responsive.dart'};

  final files = [
    for (final e in Directory('lib').listSync(recursive: true))
      if (e is File && e.path.endsWith('.dart')) e,
  ];

  List<String> scan(RegExp pattern, Iterable<String> allowed) => [
    for (final f in files)
      if (!allowed.contains(f.path))
        for (final (i, line) in f.readAsLinesSync().indexed)
          if (!line.trimLeft().startsWith('//') && pattern.hasMatch(line))
            '${f.path}:${i + 1}: ${line.trim()}',
  ];

  group('layout rules', () {
    test('no raw Scaffold( outside the allowlist (use AdaptiveScaffold)', () {
      final found = scan(
        RegExp(r'(?<!Adaptive)\bScaffold\('),
        scaffoldAllowlist.keys,
      );
      expect(found, isEmpty, reason: found.join('\n'));
    });

    test('no direct MediaQuery size reads (use context.screenWidth etc.)', () {
      final found = scan(
        RegExp(r'MediaQuery\.(sizeOf|of)\('),
        mediaQueryAllowlist,
      );
      expect(found, isEmpty, reason: found.join('\n'));
    });

    test('no hardcoded spacing, radius or font size (use AppSpacing/AppRadius/'
        'textTheme)', () {
      final themeFree = [
        for (final f in files)
          if (!f.path.startsWith('lib/core/theme/')) f,
      ];
      final pattern = RegExp(
        r'SizedBox\((height|width):\s*[1-9]'
        r'|EdgeInsets\.\w+\(\s*[1-9]'
        r'|EdgeInsets\.\w+\([^)]*:\s*[1-9]'
        r'|BorderRadius\.circular\(\s*[1-9]'
        r'|fontSize:\s*[1-9]',
      );
      final found = [
        for (final f in themeFree)
          for (final (i, line) in f.readAsLinesSync().indexed)
            if (!line.trimLeft().startsWith('//') && pattern.hasMatch(line))
              '${f.path}:${i + 1}: ${line.trim()}',
      ];
      expect(found, isEmpty, reason: found.join('\n'));
    });

    test('allowlisted files still exist (no stale entries)', () {
      final missing = [
        for (final p in [...scaffoldAllowlist.keys, ...mediaQueryAllowlist])
          if (!File(p).existsSync()) p,
      ];
      expect(missing, isEmpty);
    });
  });
}
