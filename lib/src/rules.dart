import 'package:xml/xml.dart';
import 'package:yaml/yaml.dart';

import 'findings.dart';
import 'project.dart';

final _podsInclude = RegExp(
  r'^\s*#include\??[ \t]+["<][^">]*(?:Pods[/\\]|Pods-[^">]+\.xcconfig)',
  multiLine: true,
);
final _package = RegExp(
  r'(?:path|relativePath|productName)\s*=\s*"?[^;\r\n]*FlutterGeneratedPluginSwiftPackage"?\s*;',
);
final _prepare = RegExp(
  r'''^[ \t]*(?:(?:/bin/)?(?:sh|bash|zsh)[ \t]+)?(?:"[^"]*xcode_backend\.sh"|'[^']*xcode_backend\.sh'|[^ \t;"']*xcode_backend\.sh)[ \t]+prepare(?=\s|;|$)''',
  multiLine: true,
);

List<Finding> inspect(Project project) {
  final result = <Finding>[];
  void add(String code, String path, String text) =>
      result.add(Finding(code, path, text));

  try {
    final pubspec = loadYaml(project.files['pubspec.yaml']!);
    if (pubspec is! YamlMap) {
      add('pubspec-invalid', 'pubspec.yaml', 'Expected a YAML mapping.');
    } else {
      final flutter = pubspec['flutter'];
      final config = flutter is YamlMap ? flutter['config'] : null;
      if (config is YamlMap &&
          config['enable-swift-package-manager'] == false) {
        add(
          'swiftpm-opt-out',
          'pubspec.yaml',
          'Flutter SwiftPM is disabled for this project.',
        );
      }
    }
  } on YamlException {
    add(
      'pubspec-invalid',
      'pubspec.yaml',
      'Could not parse YAML. Fix the pubspec to verify SwiftPM settings.',
    );
  }

  final pbx = project.files[projectFile]!.replaceAll(
    RegExp(r'/\*[\s\S]*?\*/|^\s*//[^\n]*', multiLine: true),
    '',
  );
  if (!_package.hasMatch(pbx)) {
    add(
      'package-reference-missing',
      projectFile,
      'No generated Flutter plugin package marker found. Check the Runner target if the app uses iOS plugins.',
    );
  }
  if (pbx.contains('[CP]')) {
    add(
      'pods-build-phases',
      projectFile,
      'CocoaPods build phase markers remain. Verify whether fallback is intentional.',
    );
  }
  for (final path in project.artifacts.toList()..sort()) {
    add(
      'pods-artifact',
      path,
      'CocoaPods is present. Check whether any dependency still requires fallback.',
    );
  }
  final files = project.files.keys.toList()..sort();
  for (final path in files.where((path) => path.endsWith('.xcconfig'))) {
    if (_podsInclude.hasMatch(
      project.files[path]!.replaceAll(RegExp(r'/\*[\s\S]*?\*/'), ''),
    )) {
      add(
        'pods-xcconfig-include',
        path,
        'This configuration still includes a CocoaPods file.',
      );
    }
  }

  final schemes = files.where((path) => path.startsWith('$schemesDir/'));
  if (schemes.isEmpty) {
    add(
      'shared-scheme-missing',
      schemesDir,
      'No shared project scheme found; build pre-actions were not checked.',
    );
  }
  for (final scheme in schemes) {
    try {
      final root = XmlDocument.parse(project.files[scheme]!).rootElement;
      if (root.name.local != 'Scheme') {
        add('scheme-xml-invalid', scheme, 'Expected an Xcode Scheme document.');
        continue;
      }
      final actions = root
          .findElements('BuildAction')
          .expand((action) => action.findElements('PreActions'))
          .expand((action) => action.findElements('ExecutionAction'))
          .expand((action) => action.findElements('ActionContent'));
      final found = actions.any(
        (action) => (action.getAttribute('scriptText') ?? '')
            .split('\n')
            .any(
              (line) =>
                  !line.trimLeft().startsWith('#') && _prepare.hasMatch(line),
            ),
      );
      if (!found) {
        add(
          'scheme-prepare-missing',
          scheme,
          'No Flutter prepare script detected as a build pre-action.',
        );
      }
    } on XmlException {
      add(
        'scheme-xml-invalid',
        scheme,
        'Could not parse the shared scheme as XML.',
      );
    }
  }
  return List.unmodifiable(result);
}
