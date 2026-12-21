import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Enforces the dependency rule: presentation -> domain <- data.
/// Fails the build if a layer imports something it must not know about.
void main() {
  final imports = <String, List<String>>{};
  for (final entity in Directory('lib').listSync(recursive: true)) {
    if (entity is! File || !entity.path.endsWith('.dart')) continue;
    if (RegExp(r'\.(g|freezed|gr)\.dart$').hasMatch(entity.path)) continue;
    // Whole-file scan so `export` and multi-line directives are not missed.
    imports[entity.path] =
        RegExp(r'''^\s*(?:import|export)\s+['"][^'"]+['"]''', multiLine: true)
            .allMatches(entity.readAsStringSync())
            .map((m) => m.group(0)!.trim())
            .toList();
  }

  List<String> violations({
    required bool Function(String path) appliesTo,
    required bool Function(String importLine) forbidden,
  }) => [
    for (final e in imports.entries)
      if (appliesTo(e.key))
        for (final line in e.value)
          if (forbidden(line)) '${e.key}: $line',
  ];

  bool inLayer(String path, String layer) =>
      RegExp('lib/features/[^/]+/$layer/').hasMatch(path);

  group('architecture', () {
    test('domain depends on neither data, presentation, di nor frameworks', () {
      final found = violations(
        appliesTo: (p) => inLayer(p, 'domain'),
        forbidden:
            (l) =>
                RegExp(r'/(data|presentation|di)/').hasMatch(l) ||
                l.contains('package:flutter/') ||
                l.contains('material_ui') ||
                l.contains('flutter_riverpod') ||
                l.contains('package:dio/') ||
                l.contains('shared_preferences') ||
                l.contains('flutter_secure_storage') ||
                l.contains('/core/network/') ||
                l.contains('/core/storage/'),
      );
      expect(found, isEmpty, reason: found.join('\n'));
    });

    test('presentation does not import the data layer', () {
      final found = violations(
        appliesTo: (p) => inLayer(p, 'presentation'),
        forbidden: (l) => RegExp(r'features/[^/]+/data/').hasMatch(l),
      );
      expect(found, isEmpty, reason: found.join('\n'));
    });

    test('data does not import presentation', () {
      final found = violations(
        appliesTo: (p) => inLayer(p, 'data'),
        forbidden: (l) => l.contains('/presentation/'),
      );
      expect(found, isEmpty, reason: found.join('\n'));
    });

    test('only a feature\'s own data layer and di import its data layer', () {
      final found = <String>[];
      for (final e in imports.entries) {
        final own = RegExp(
          r'lib/features/([^/]+)/',
        ).firstMatch(e.key)?.group(1);
        final inOwnDataOrDi =
            own != null &&
            RegExp('lib/features/$own/(data|di)/').hasMatch(e.key);
        if (inOwnDataOrDi) continue;
        for (final line in e.value) {
          if (RegExp(r'features/[^/]+/data/').hasMatch(line)) {
            found.add('${e.key}: $line');
          }
        }
      }
      expect(found, isEmpty, reason: found.join('\n'));
    });

    test('presentation does not use the HTTP client directly', () {
      final found = violations(
        appliesTo: (p) => inLayer(p, 'presentation'),
        forbidden:
            (l) => l.contains('package:dio/') || l.contains('/core/network/'),
      );
      expect(found, isEmpty, reason: found.join('\n'));
    });

    test(
      'shared/ knows no feature; app/ sees only presentation providers (router lists screens)',
      () {
        final shared = violations(
          appliesTo: (p) => p.startsWith('lib/shared/'),
          forbidden: (l) => l.contains('features/'),
        );
        final app = violations(
          appliesTo:
              (p) =>
                  p.startsWith('lib/app/') && !p.startsWith('lib/app/router/'),
          forbidden:
              (l) => RegExp(
                r'features/[^/]+/(data|domain|di)/|features/[^/]+/presentation/(?!providers/)',
              ).hasMatch(l),
        );
        expect(
          [...shared, ...app],
          isEmpty,
          reason: [...shared, ...app].join('\n'),
        );
      },
    );

    test('core does not use dart:io (keeps web builds working)', () {
      final found = violations(
        appliesTo: (p) => p.startsWith('lib/core/'),
        forbidden: (l) => l.contains('dart:io'),
      );
      expect(found, isEmpty, reason: found.join('\n'));
    });

    test('lib uses package imports only', () {
      final found = violations(
        appliesTo: (_) => true,
        forbidden: (l) => RegExp(r'''['"]\.{1,2}/''').hasMatch(l),
      );
      expect(found, isEmpty, reason: found.join('\n'));
    });

    test(
      'a feature uses another only via domain, di or presentation/providers',
      () {
        final found = <String>[];
        for (final e in imports.entries) {
          final own = RegExp(
            r'lib/features/([^/]+)/',
          ).firstMatch(e.key)?.group(1);
          if (own == null) continue;
          for (final line in e.value) {
            final m = RegExp(
              r'features/([^/]+)/(data/|presentation/(?!providers/))',
            ).firstMatch(line);
            if (m != null && m.group(1) != own) found.add('${e.key}: $line');
          }
        }
        expect(found, isEmpty, reason: found.join('\n'));
      },
    );

    test('core depends on no feature, shared or app code', () {
      final found = violations(
        appliesTo: (p) => p.startsWith('lib/core/'),
        forbidden:
            (l) =>
                l.contains('/features/') ||
                l.contains('/shared/') ||
                l.contains('/app/') ||
                l.contains('flutter_riverpod'),
      );
      expect(found, isEmpty, reason: found.join('\n'));
    });
  });
}
