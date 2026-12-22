import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Enforces the color rule: widgets read colors from the theme
/// (`context.colors` / `context.appColors`), never from raw palette values.
/// Only `lib/core/theme/` and the palette itself may touch raw colors.
void main() {
  final files = [
    for (final e in Directory('lib').listSync(recursive: true))
      if (e is File &&
          e.path.endsWith('.dart') &&
          !e.path.startsWith('lib/core/theme/') &&
          e.path != 'lib/core/theme/app_palette.dart')
        e,
  ];

  List<String> scan(RegExp pattern) => [
    for (final f in files)
      for (final (i, line) in f.readAsLinesSync().indexed)
        if (!line.trimLeft().startsWith('//') && pattern.hasMatch(line))
          '${f.path}:${i + 1}: ${line.trim()}',
  ];

  group('theme rules', () {
    test('no hardcoded Colors.* outside the theme (transparent allowed)', () {
      final found = scan(RegExp(r'\bColors\.(?!transparent\b)\w+'));
      expect(found, isEmpty, reason: found.join('\n'));
    });

    test('no Color(0x...) literals outside the theme', () {
      final found = scan(RegExp(r'\bColor\(\s*0x'));
      expect(found, isEmpty, reason: found.join('\n'));
    });

    test('font weight is set with withWeight (variable font)', () {
      // `copyWith(fontWeight: ...)` does not move Nunito's wght axis.
      final found = scan(RegExp(r'\bfontWeight:'));
      expect(found, isEmpty, reason: found.join('\n'));
    });

    test('widgets do not use the raw AppColors palette', () {
      final found = scan(RegExp(r'\bAppColors\.'));
      expect(found, isEmpty, reason: found.join('\n'));
    });
  });
}
