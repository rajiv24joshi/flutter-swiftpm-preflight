import 'dart:io';

import 'package:flutter_swiftpm_preflight/src/findings.dart';
import 'package:flutter_swiftpm_preflight/src/project.dart';
import 'package:flutter_swiftpm_preflight/src/rules.dart';

const _usage =
    'Usage: dart run flutter_swiftpm_preflight [--json] [--strict] [project-directory]\n'
    'With no directory, checks the current Flutter project.';

void main(List<String> args) {
  if (args.contains('--help') || args.contains('-h')) {
    stdout.writeln(_usage);
    return;
  }
  var json = false;
  var strict = false;
  var literal = false;
  String? directory;
  for (final token in args) {
    if (!literal && token == '--') {
      literal = true;
    } else if (!literal && token == '--json') {
      json = true;
    } else if (!literal && token == '--strict') {
      strict = true;
    } else if ((!literal && token.startsWith('-')) || directory != null) {
      stderr.writeln(_usage);
      exitCode = 2;
      return;
    } else {
      directory = token;
    }
  }

  try {
    final findings = inspect(readProject(Directory(directory ?? '.')));
    stdout.writeln(renderFindings(findings, json: json));
    exitCode = strict && findings.isNotEmpty ? 1 : 0;
  } on FormatException catch (error) {
    stderr.writeln('Preflight could not run: ${error.message}');
    exitCode = 2;
  } on FileSystemException {
    stderr.writeln(
      'Preflight could not read the project. Check the directory, permissions and file encoding.',
    );
    exitCode = 2;
  }
}
