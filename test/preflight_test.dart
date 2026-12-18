import 'dart:convert';
import 'dart:io';

import 'package:flutter_swiftpm_preflight/src/project.dart';
import 'package:flutter_swiftpm_preflight/src/rules.dart';
import 'package:test/test.dart';

const scheme = '$schemesDir/Runner.xcscheme';
const pbx = 'productName = FlutterGeneratedPluginSwiftPackage;';
const xml = '<Scheme><BuildAction><PreActions><ExecutionAction>'
    '<ActionContent scriptText="&quot;\$FLUTTER_ROOT/xcode_backend.sh&quot; prepare"/>'
    '</ExecutionAction></PreActions></BuildAction></Scheme>';

List<String> codes({
  String yaml = 'name: sample',
  String project = pbx,
  String? script = xml,
  Map<String, String> extra = const {},
  Set<String> artifacts = const {},
}) =>
    inspect(
      Project({
        'pubspec.yaml': yaml,
        projectFile: project,
        if (script != null) scheme: script,
        ...extra,
      }, artifacts),
    ).map((finding) => finding.code).toList();

void main() {
  test('clean, absent setting and unrelated opt-out are not findings', () {
    expect(codes(), isEmpty);
    expect(
      codes(yaml: 'config: {enable-swift-package-manager: false}'),
      isEmpty,
    );
  });

  test('detects a real opt-out in both block and inline YAML', () {
    for (final yaml in [
      'flutter:\n  config:\n    enable-swift-package-manager: false',
      'flutter: {config: {enable-swift-package-manager: false}}',
    ]) {
      expect(codes(yaml: yaml), ['swiftpm-opt-out']);
    }
  });

  test('malformed or non-map pubspec is a finding', () {
    expect(codes(yaml: 'name: ['), ['pubspec-invalid']);
    expect(codes(yaml: '[a]'), ['pubspec-invalid']);
  });

  test('a commented package name does not count as integration', () {
    expect(codes(project: '/* $pbx */'), ['package-reference-missing']);
  });

  test('mixed dependency managers report review signals in a stable order', () {
    expect(
      codes(
        project: '$pbx\nname = "[CP] Check Pods Manifest.lock";',
        artifacts: {'ios/Pods', 'ios/Podfile'},
        extra: {
          'ios/Flutter/Debug.xcconfig':
              '#include? "Pods/Pods-Runner.debug.xcconfig"',
        },
      ),
      [
        'pods-build-phases',
        'pods-artifact',
        'pods-artifact',
        'pods-xcconfig-include',
      ],
    );
  });

  test('commented out includes and unrelated strings are ignored', () {
    expect(
      codes(
        extra: {
          'ios/Flutter/Debug.xcconfig':
              '// #include "Pods/Pods-Runner.debug.xcconfig"\n'
                  '/*\n#include "Pods/Pods-Runner.debug.xcconfig"\n*/\n'
                  'NAME = Pods-Runner.debug.xcconfig',
        },
      ),
      isEmpty,
    );
  });

  test('prepare step must be a build pre-action, not launch or comment', () {
    expect(codes(script: xml.replaceAll('BuildAction', 'LaunchAction')), [
      'scheme-prepare-missing',
    ]);
    expect(codes(script: xml.replaceFirst('scriptText="', 'scriptText="# ')), [
      'scheme-prepare-missing',
    ]);
    expect(
      codes(script: xml.replaceFirst('scriptText="', 'scriptText="echo ')),
      ['scheme-prepare-missing'],
    );
    expect(codes(script: xml.replaceFirst(' prepare', ' build')), [
      'scheme-prepare-missing',
    ]);
  });

  test('recognizes a Flutter-generated prepare step invoked via /bin/sh', () {
    expect(
      codes(script: xml.replaceFirst('scriptText="', 'scriptText="/bin/sh ')),
      isEmpty,
    );
  });

  test('missing, malformed and second shared schemes are checked', () {
    expect(codes(script: null), ['shared-scheme-missing']);
    expect(codes(script: '<broken'), ['scheme-xml-invalid']);
    expect(codes(extra: {'$schemesDir/uat.xcscheme': '<Scheme/>'}), [
      'scheme-prepare-missing',
    ]);
  });

  group('CLI process', () {
    late Directory root;
    final bin = File('bin/flutter_swiftpm_preflight.dart').absolute.path;
    final packages = File('.dart_tool/package_config.json').absolute.path;
    void write(String path, String content) {
      final file = File('${root.path}/$path');
      file.parent.createSync(recursive: true);
      file.writeAsStringSync(content);
    }

    Future<ProcessResult> run(List<String> args) => Process.run(
          Platform.resolvedExecutable,
          ['--packages=$packages', bin, ...args],
          workingDirectory: root.path,
        );

    setUp(() {
      root = Directory.systemTemp.createTempSync('SwiftPM fixture ');
      write('pubspec.yaml', 'name: sample');
      write(projectFile, pbx);
      write(scheme, xml);
    });
    tearDown(() => root.deleteSync(recursive: true));

    test(
      'default root, help, explicit path, clean strict exit and no writes',
      () async {
        Map<String, String> snapshot() => {
              for (final file
                  in root.listSync(recursive: true).whereType<File>())
                file.path: file.readAsStringSync(),
            };
        final before = snapshot();
        final result = await run(['--strict', '--json']);
        expect(result.exitCode, 0);
        expect(result.stderr, '');
        expect(jsonDecode(result.stdout as String), {
          'schema_version': 1,
          'findings': [],
        });
        expect((await run(['--help'])).stdout, contains('Usage:'));
        expect((await run([root.path])).exitCode, 0);
        expect(snapshot(), before);
      },
    );

    test(
      'findings are advisory by default, strict in CI, and relative',
      () async {
        write('ios/Podfile', '# synthetic fallback');
        expect((await run([])).exitCode, 0);
        final result = await run(['--strict', '--json']);
        expect(result.exitCode, 1);
        expect(result.stderr, '');
        final report = jsonDecode(result.stdout as String) as Map;
        expect(
          (report['findings'] as List).single,
          containsPair('path', 'ios/Podfile'),
        );
        expect(result.stdout, isNot(contains(root.path)));
      },
    );

    test('unsupported layout and invalid args use stderr and exit 2', () async {
      File('${root.path}/$projectFile').deleteSync();
      final result = await run(['--json']);
      expect(result.exitCode, 2);
      expect(result.stdout, '');
      expect(result.stderr, contains('Missing $projectFile'));
      expect((await run(['--unknown'])).exitCode, 2);
    });

    test('refuses a symlinked input', () async {
      if (Platform.isWindows) return;
      final file = File('${root.path}/$projectFile');
      file.deleteSync();
      Link(file.path).createSync('${root.path}/pubspec.yaml');
      final result = await run([]);
      expect(result.exitCode, 2);
      expect(result.stderr, contains('symbolic link'));
    });
  });
}
