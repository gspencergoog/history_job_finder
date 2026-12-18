import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Structural PII guard for public repository files.
///
/// Uses generic structural regexes only (no hardcoded personal names or private
/// identifiers in source control). Optional private denylist terms are loaded
/// from a gitignored `.pii-denylist.local` file or the `PII_DENYLIST`
/// environment variable when present.
void main() {
  const allowlistedEduHosts = <String>{
    'si.edu',
    'solaa.si.edu',
    'internships.si.edu',
    'airandspace.si.edu',
  };
  const textExtensions = <String>{
    '.dart',
    '.html',
    '.json',
    '.js',
    '.css',
    '.md',
    '.yaml',
    '.yml',
    '.txt',
  };

  final emailRegex = RegExp(
    r'\b[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}\b',
  );
  final phoneRegex = RegExp(
    r'(?<!\d)(?:\+?1[-.\s]?)?\(?\d{3}\)?[-.\s]\d{3}[-.\s]\d{4}(?!\d)',
  );
  final eduRegex = RegExp(
    r'\b(?:[A-Za-z0-9-]+\.)*[A-Za-z0-9-]+\.edu\b',
    caseSensitive: false,
  );

  List<File> collectTargetFiles() {
    final files = <File>[];
    for (final root in const <String>['lib', 'web', 'test']) {
      final dir = Directory(root);
      if (!dir.existsSync()) continue;
      for (final entity in dir.listSync(recursive: true)) {
        if (entity is! File) continue;
        final normalized = entity.path.replaceAll('\\', '/');
        if (normalized == 'test/pii_scrubbing_test.dart') continue;
        if (textExtensions.any(normalized.endsWith)) {
          files.add(entity);
        }
      }
    }
    for (final single in const <String>['pubspec.yaml', 'README.md']) {
      final file = File(single);
      if (file.existsSync()) files.add(file);
    }
    return files;
  }

  List<String> loadOptionalPrivateDenylist() {
    final terms = <String>[];
    final localFile = File('.pii-denylist.local');
    if (localFile.existsSync()) {
      for (final line in localFile.readAsLinesSync()) {
        final trimmed = line.trim();
        if (trimmed.isNotEmpty && !trimmed.startsWith('#')) {
          terms.add(trimmed);
        }
      }
    }
    final envValue = Platform.environment['PII_DENYLIST'];
    if (envValue != null && envValue.trim().isNotEmpty) {
      for (final piece in envValue.split(RegExp(r'[\r\n,]+'))) {
        final trimmed = piece.trim();
        if (trimmed.isNotEmpty && !trimmed.startsWith('#')) {
          terms.add(trimmed);
        }
      }
    }
    return terms;
  }

  group('Public repository PII scrubbing guard', () {
    test('.pii-denylist.local is gitignored and never tracked in git', () {
      final gitignore = File('.gitignore').readAsStringSync();
      expect(gitignore, contains('.pii-denylist.local'));

      final result = Process.runSync('git', const <String>[
        'ls-files',
        '.pii-denylist.local',
      ]);
      if (result.exitCode == 0) {
        expect((result.stdout as String).trim(), isEmpty);
      }
    });

    test('tracked source, web, test, and manifest files contain no emails, phones, non-allowlisted .edu domains, or private denylist terms', () {
      final files = collectTargetFiles();
      expect(files, isNotEmpty);
      final privateTerms = loadOptionalPrivateDenylist();
      final violations = <String>[];

      for (final file in files) {
        final content = file.readAsStringSync();
        for (final match in emailRegex.allMatches(content)) {
          violations.add('${file.path}: email "${match.group(0)}"');
        }
        for (final match in phoneRegex.allMatches(content)) {
          violations.add('${file.path}: phone "${match.group(0)}"');
        }
        for (final match in eduRegex.allMatches(content)) {
          final host = match.group(0)!.toLowerCase();
          if (!allowlistedEduHosts.contains(host)) {
            violations.add('${file.path}: .edu domain "$host"');
          }
        }
        final lower = content.toLowerCase();
        for (final term in privateTerms) {
          if (lower.contains(term.toLowerCase())) {
            violations.add('${file.path}: matched private denylist term');
          }
        }
      }

      expect(violations, isEmpty, reason: violations.join('\n'));
    });
  });
}
