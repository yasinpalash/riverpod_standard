// Renames this starter template to a new project.
//
//   dart scripts/rename_project.dart \
//       --name shop_app --title "Shop App" --org com.acme [--dry-run] [--force]
//
// What changes (the old values are read from the project, not hardcoded):
//   * Dart package name (pubspec.yaml and every `package:<name>/` import)
//   * Android application id / namespace and the MainActivity package folder
//   * iOS bundle identifiers
//   * Display names (title-cased, e.g. "My App", incl. Dev/Staging) and the bare name in
//     web/, README, Makefile, docs, tests, ...
//
// It is safe to preview with --dry-run, refuses to run on a dirty git tree
// (override with --force) and is a no-op when the project already has the
// requested name. Pure Dart (dart:io only), so it behaves the same on macOS,
// Linux and Windows.
import 'dart:io';

const _skipDirs = {
  '.git',
  '.dart_tool',
  '.idea',
  '.gradle',
  'build',
  'coverage',
  'Pods',
  'node_modules',
};

const _textExtensions = {
  '.dart',
  '.yaml',
  '.yml',
  '.kts',
  '.kt',
  '.java',
  '.gradle',
  '.xml',
  '.plist',
  '.pbxproj',
  '.xcscheme',
  '.xcconfig',
  '.entitlements',
  '.json',
  '.html',
  '.md',
  '.sh',
  '.txt',
  '.properties',
  '.swift',
  '.storyboard',
};

const _reservedWords = {
  'abstract',
  'as',
  'assert',
  'async',
  'await',
  'break',
  'case',
  'catch',
  'class',
  'const',
  'continue',
  'default',
  'do',
  'else',
  'enum',
  'export',
  'extends',
  'extension',
  'external',
  'factory',
  'false',
  'final',
  'finally',
  'for',
  'get',
  'if',
  'implements',
  'import',
  'in',
  'interface',
  'is',
  'library',
  'mixin',
  'new',
  'null',
  'on',
  'operator',
  'part',
  'required',
  'rethrow',
  'return',
  'set',
  'static',
  'super',
  'switch',
  'this',
  'throw',
  'true',
  'try',
  'typedef',
  'var',
  'void',
  'while',
  'with',
  'yield',
  'test',
  'flutter',
};

void main(List<String> argv) {
  final args = _parseArgs(argv);
  if (args.help) {
    stdout.writeln(_usage);
    return;
  }

  final root = Directory.current;
  final pubspec = File('pubspec.yaml');
  if (!pubspec.existsSync() || !Directory('lib').existsSync()) {
    _fail('Run this from the project root (pubspec.yaml / lib/ not found).');
  }

  final newName = args.name ?? _fail('Missing --name.\n$_usage');
  final newTitle = args.title ?? _fail('Missing --title.\n$_usage');
  final newOrg = args.org ?? _fail('Missing --org.\n$_usage');
  _validate(newName, newTitle, newOrg);

  // --- Read the current identity from the project itself. -----------------
  final oldName = _read(pubspec, RegExp(r'^name:\s*(\S+)', multiLine: true));
  final gradle = File('android/app/build.gradle.kts');
  final appId =
      gradle.existsSync()
          ? _read(gradle, RegExp(r'applicationId\s*=\s*"([^"]+)"'))
          : null;
  final String oldOrg;
  if (appId == null) {
    oldOrg = 'com.example';
  } else if (appId.endsWith('.$oldName')) {
    oldOrg = appId.substring(0, appId.length - oldName.length - 1);
  } else {
    _fail(
      'Unexpected Android applicationId "$appId" (expected "<org>.$oldName"). '
      'Rename by hand or adjust the script.',
    );
  }
  final oldTitle = _titleCase(oldName);
  final oldCamel = _camelCase(oldName);
  final newTitleSafe = newTitle;
  final newCamel = _camelCase(newName);

  if (oldName == newName && oldOrg == newOrg && oldTitle == newTitleSafe) {
    stdout.writeln('Nothing to do: project is already "$newName".');
    return;
  }

  if (!args.force && !args.dryRun && _gitIsDirty()) {
    _fail(
      'The git working tree has uncommitted changes. Commit or stash them '
      '(so the rename is easy to review/undo), or pass --force.',
    );
  }

  // Order matters: longest / most specific patterns first.
  final replacements = <(String, String)>[
    ('$oldOrg.$oldName', '$newOrg.$newName'), // Android id / namespace
    ('$oldOrg.$oldCamel', '$newOrg.$newCamel'), // iOS bundle id
    (oldTitle, newTitleSafe), // display names
    (oldName, newName), // package name, web, docs, ...
  ];

  stdout.writeln(
    '${args.dryRun ? '[dry run] ' : ''}'
    'Renaming "$oldName" -> "$newName"  '
    '(title "$oldTitle" -> "$newTitleSafe", org $oldOrg -> $newOrg)\n',
  );

  // --- 1. Text replacements. ----------------------------------------------
  var changedFiles = 0;
  var totalHits = 0;
  final self = File(Platform.script.toFilePath()).absolute.path;
  for (final file in _textFiles(root)) {
    if (file.absolute.path == self) continue;
    final String original;
    try {
      original = file.readAsStringSync();
    } on FileSystemException {
      continue;
    } on FormatException {
      continue; // not UTF-8: leave binary-ish files alone
    }
    var updated = original;
    var hits = 0;
    for (final (from, to) in replacements) {
      final n = from.allMatches(updated).length;
      if (n == 0) continue;
      hits += n;
      updated = updated.replaceAll(from, to);
    }
    if (hits == 0) continue;
    changedFiles++;
    totalHits += hits;
    stdout.writeln('  edit  ${_rel(root, file)}  ($hits)');
    if (!args.dryRun) file.writeAsStringSync(updated);
  }

  // --- 2. Move the Android package folder. --------------------------------
  final oldPath = '${oldOrg.replaceAll('.', '/')}/$oldName';
  final newPath = '${newOrg.replaceAll('.', '/')}/$newName';
  var moved = 0;
  final srcDir = Directory('android/app/src');
  if (srcDir.existsSync() && oldPath != newPath) {
    for (final variant in srcDir.listSync().whereType<Directory>()) {
      for (final lang in const ['kotlin', 'java']) {
        final from = Directory('${variant.path}/$lang/$oldPath');
        if (!from.existsSync()) continue;
        final to = Directory('${variant.path}/$lang/$newPath');
        stdout.writeln('  move  ${from.path} -> ${to.path}');
        moved++;
        if (args.dryRun) continue;
        to.parent.createSync(recursive: true);
        from.renameSync(to.path);
        _pruneEmptyParents(from.parent, stopAt: '${variant.path}/$lang');
      }
    }
  }

  stdout.writeln(
    '\n${args.dryRun ? 'Would change' : 'Changed'} $changedFiles file(s), '
    '$totalHits replacement(s), $moved folder move(s).',
  );

  // --- 3. Report anything that still mentions the old identity. -----------
  if (!args.dryRun) {
    final leftovers = <String>[];
    for (final file in _textFiles(root)) {
      if (file.absolute.path == self) continue;
      final String text;
      try {
        text = file.readAsStringSync();
      } catch (_) {
        continue;
      }
      for (final (i, line) in text.split('\n').indexed) {
        if (line.contains(oldName) ||
            line.contains(oldCamel) ||
            line.contains(oldTitle)) {
          leftovers.add('${_rel(root, file)}:${i + 1}: ${line.trim()}');
        }
      }
    }
    if (leftovers.isNotEmpty) {
      stdout.writeln('\nStill mentions the old name (review by hand):');
      leftovers.take(20).forEach((l) => stdout.writeln('  $l'));
      if (leftovers.length > 20) {
        stdout.writeln('  ... and ${leftovers.length - 20} more');
      }
    }
  }

  stdout.writeln(
    args.dryRun
        ? '\nRe-run without --dry-run to apply.'
        : '\nNext:\n'
            '  flutter pub get\n'
            '  dart run build_runner build --delete-conflicting-outputs\n'
            '  flutter analyze && flutter test\n'
            'Then review `git diff`, and set real signing/ids before release.',
  );
}

// ─── helpers ────────────────────────────────────────────────────────────────

Iterable<File> _textFiles(Directory dir) sync* {
  for (final entity in dir.listSync(followLinks: false)) {
    final name = entity.uri.pathSegments.where((s) => s.isNotEmpty).last;
    if (entity is Directory) {
      if (_skipDirs.contains(name)) continue;
      yield* _textFiles(entity);
    } else if (entity is File) {
      final dot = name.lastIndexOf('.');
      final ext = dot == -1 ? '' : name.substring(dot);
      if (_textExtensions.contains(ext) || name == 'Makefile') yield entity;
    }
  }
}

String _rel(Directory root, File f) {
  final p = f.absolute.path;
  final r = root.absolute.path;
  return p.startsWith(r) ? p.substring(r.length + 1) : p;
}

String _read(File file, RegExp pattern) {
  final m = pattern.firstMatch(file.readAsStringSync());
  if (m == null) _fail('Could not read ${pattern.pattern} from ${file.path}.');
  return m.group(1)!;
}

String _titleCase(String snake) => snake
    .split('_')
    .where((p) => p.isNotEmpty)
    .map((p) => p[0].toUpperCase() + p.substring(1))
    .join(' ');

String _camelCase(String snake) {
  final parts = snake.split('_').where((p) => p.isNotEmpty).toList();
  return parts.first +
      parts.skip(1).map((p) => p[0].toUpperCase() + p.substring(1)).join();
}

bool _gitIsDirty() {
  try {
    final r = Process.runSync('git', ['status', '--porcelain']);
    return r.exitCode == 0 && (r.stdout as String).trim().isNotEmpty;
  } on ProcessException {
    return false; // git not installed: cannot check
  }
}

void _pruneEmptyParents(Directory dir, {required String stopAt}) {
  final stop = Directory(stopAt).absolute.path;
  var current = dir.absolute;
  while (current.path != stop &&
      current.path.startsWith(stop) &&
      current.existsSync() &&
      current.listSync().isEmpty) {
    current.deleteSync();
    current = current.parent;
  }
}

void _validate(String name, String title, String org) {
  if (!RegExp(r'^[a-z][a-z0-9_]*$').hasMatch(name) ||
      name.endsWith('_') ||
      name.contains('__')) {
    _fail('--name must be lower_snake_case (letters, digits, underscores).');
  }
  if (_reservedWords.contains(name)) {
    _fail('--name "$name" is a reserved word and cannot be a package name.');
  }
  if (title.trim().isEmpty) _fail('--title must not be empty.');
  if (RegExp(r'''["'\\$<>&]''').hasMatch(title)) {
    _fail('--title must not contain quotes, \\, \$, <, > or &.');
  }
  if (!RegExp(r'^[a-z][a-z0-9]*(\.[a-z][a-z0-9]*)+$').hasMatch(org)) {
    _fail('--org must look like com.acme (lowercase letters/digits, dots).');
  }
}

Never _fail(String message) {
  stderr.writeln('error: $message');
  exit(64);
}

class _Args {
  String? name;
  String? title;
  String? org;
  bool dryRun = false;
  bool force = false;
  bool help = false;
}

_Args _parseArgs(List<String> argv) {
  final a = _Args();
  for (var i = 0; i < argv.length; i++) {
    var arg = argv[i];
    String? inline;
    final eq = arg.indexOf('=');
    if (arg.startsWith('--') && eq != -1) {
      inline = arg.substring(eq + 1);
      arg = arg.substring(0, eq);
    }
    String value() {
      if (inline != null) return inline;
      if (i + 1 >= argv.length) _fail('$arg needs a value.');
      return argv[++i];
    }

    switch (arg) {
      case '--name':
        a.name = value();
      case '--title':
        a.title = value();
      case '--org':
        a.org = value();
      case '--dry-run':
        a.dryRun = true;
      case '--force':
        a.force = true;
      case '-h' || '--help':
        a.help = true;
      default:
        _fail('Unknown argument "$arg".\n$_usage');
    }
  }
  return a;
}

const _usage = '''
Usage: dart scripts/rename_project.dart --name <snake_case> --title "<Display Name>" --org <com.company> [--dry-run] [--force]

  --name     new Dart package name, e.g. shop_app
  --title    new app display name, e.g. "Shop App"
  --org      reverse-domain organisation, e.g. com.acme
  --dry-run  show what would change, write nothing
  --force    run even if the git working tree has uncommitted changes''';
