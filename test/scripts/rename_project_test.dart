import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Runs `scripts/rename_project.dart` against a throw-away fixture project, so
/// the real project is never touched.
void main() {
  final script = File('scripts/rename_project.dart').absolute.path;
  late Directory dir;

  setUp(() {
    dir = Directory.systemTemp.createTempSync('rename_fixture_');
    void write(String path, String content) {
      final f = File('${dir.path}/$path')..createSync(recursive: true);
      f.writeAsStringSync(content);
    }

    write('pubspec.yaml', 'name: my_app\ndescription: demo\n');
    write(
      'lib/main.dart',
      "import 'package:my_app/core/a.dart';\nconst title = 'My App';\n",
    );
    write('lib/core/a.dart', "// package:my_app/core/a.dart\n");
    write('test/a_test.dart', "import 'package:my_app/core/a.dart';\n");
    write(
      'android/app/build.gradle.kts',
      'namespace = "com.example.my_app"\n'
          'applicationId = "com.example.my_app"\n'
          'resValue("string", "app_name", "My App Dev")\n',
    );
    write(
      'android/app/src/main/kotlin/com/example/my_app/MainActivity.kt',
      'package com.example.my_app\n',
    );
    write(
      'ios/Runner.xcodeproj/project.pbxproj',
      'PRODUCT_BUNDLE_IDENTIFIER = com.example.myApp;\n'
          'PRODUCT_BUNDLE_IDENTIFIER = com.example.myApp.RunnerTests;\n',
    );
    write('README.md', '# my_app\n');
    write('build/ignored.dart', "import 'package:my_app/x.dart';\n");
  });

  tearDown(() => dir.deleteSync(recursive: true));

  ProcessResult run(List<String> args) =>
      Process.runSync('dart', [script, ...args], workingDirectory: dir.path);

  String read(String path) => File('${dir.path}/$path').readAsStringSync();
  bool exists(String path) =>
      File('${dir.path}/$path').existsSync() ||
      Directory('${dir.path}/$path').existsSync();

  const rename = [
    '--name',
    'shop_app',
    '--title',
    'Shop App',
    '--org',
    'com.acme',
  ];

  test('--dry-run reports changes but writes nothing', () {
    final r = run([...rename, '--dry-run']);
    expect(r.exitCode, 0, reason: '${r.stdout}${r.stderr}');
    expect(r.stdout, contains('Would change'));
    expect(read('pubspec.yaml'), contains('name: my_app'));
    expect(exists('android/app/src/main/kotlin/com/example/my_app'), isTrue);
  });

  test('renames package, imports, Android and iOS ids, titles and folder', () {
    final r = run(rename);
    expect(r.exitCode, 0, reason: '${r.stdout}${r.stderr}');

    expect(read('pubspec.yaml'), contains('name: shop_app'));
    expect(read('lib/main.dart'), contains("package:shop_app/core/a.dart"));
    expect(read('lib/main.dart'), contains("'Shop App'"));
    expect(read('test/a_test.dart'), contains('package:shop_app/'));
    expect(read('README.md'), contains('# shop_app'));

    final gradle = read('android/app/build.gradle.kts');
    expect(gradle, contains('namespace = "com.acme.shop_app"'));
    expect(gradle, contains('applicationId = "com.acme.shop_app"'));
    expect(gradle, contains('"Shop App Dev"'));

    final pbx = read('ios/Runner.xcodeproj/project.pbxproj');
    expect(pbx, contains('com.acme.shopApp;'));
    expect(pbx, contains('com.acme.shopApp.RunnerTests;'));

    const kotlin = 'android/app/src/main/kotlin';
    expect(exists('$kotlin/com/acme/shop_app/MainActivity.kt'), isTrue);
    expect(exists('$kotlin/com/example'), isFalse, reason: 'old dirs pruned');
    expect(
      read('$kotlin/com/acme/shop_app/MainActivity.kt'),
      contains('package com.acme.shop_app'),
    );
  });

  test('skips build output directories', () {
    run(rename);
    expect(read('build/ignored.dart'), contains('package:my_app/'));
  });

  test('running again is a no-op', () {
    run(rename);
    final r = run(rename);
    expect(r.exitCode, 0);
    expect(r.stdout, contains('Nothing to do'));
  });

  group('rejects bad input (exit 64, nothing changed)', () {
    for (final bad
        in <String, List<String>>{
          'not snake_case': [
            '--name',
            'Bad-Name',
            '--title',
            'X',
            '--org',
            'com.a',
          ],
          'reserved word': [
            '--name',
            'class',
            '--title',
            'X',
            '--org',
            'com.a',
          ],
          'bad org': ['--name', 'shop_app', '--title', 'X', '--org', 'acme'],
          'unsafe title': [
            '--name',
            'shop_app',
            '--title',
            'A"B',
            '--org',
            'com.a',
          ],
          'missing title': ['--name', 'shop_app', '--org', 'com.a'],
        }.entries) {
      test(bad.key, () {
        final r = run(bad.value);
        expect(r.exitCode, 64, reason: '${r.stdout}${r.stderr}');
        expect(read('pubspec.yaml'), contains('name: my_app'));
      });
    }
  });

  test('refuses a dirty git tree unless --force', () {
    final git = Process.runSync('git', [
      'init',
      '-q',
    ], workingDirectory: dir.path);
    if (git.exitCode != 0) {
      markTestSkipped('git not available');
      return;
    }
    // Untracked fixture files make the tree dirty.
    final blocked = run(rename);
    expect(blocked.exitCode, 64);
    expect(blocked.stderr, contains('uncommitted'));
    expect(read('pubspec.yaml'), contains('name: my_app'));

    final forced = run([...rename, '--force']);
    expect(forced.exitCode, 0, reason: '${forced.stdout}${forced.stderr}');
    expect(read('pubspec.yaml'), contains('name: shop_app'));
  });
}
