# Quality and maintenance

## Test matrix

| Layer | Required cases |
| --- | --- |
| Unit: pubspec | Valid SwiftPM config; explicit opt-out; missing flag; same key under an unrelated section; malformed YAML. |
| Unit: project and xcconfig | Generated package reference present/absent; Pods build phases and includes; harmless text or commented-out includes; intentional fallback does not imply a failed build. |
| Unit: scheme XML | Prepare script in BuildAction PreActions; wrong action; absent script; invalid XML; multiple shared schemes. |
| Integration: fixture tree | Clean migrated app, mixed Pods/SwiftPM, missing iOS project, and paths with spaces. Verify the scan doesn't create, delete or change any project files. |
| CLI process | Run the Dart executable as a subprocess. Check help, stable finding codes and order, versioned JSON, relative paths, stderr separation, and exit codes 0/1/2. |
| Native smoke | Generate a disposable Flutter app, select a documented SwiftPM-capable plugin, and compare the findings with its Xcode scheme and an actual iOS simulator build. Record the Flutter, Dart and Xcode versions. |
| Flutter consumer | A disposable app uses a path dev dependency before release and a hosted dev dependency after release. Test current-directory discovery, explicit path, JSON, and strict exit status without global activation. See [project install](PROJECT_INSTALL.md). |
| Package rehearsal | Install the local package into an isolated PUB_CACHE, run its declared executable, then run dart pub publish --dry-run and review the exact included files. |

Use synthetic fixtures and keep policy in unit tests rather than mocking
Xcode itself. A bug fix starts with a regression test that fails before
the fix. Document unsupported layouts rather than report a false clean
result. The native smoke is a release gate, not a replacement for tests.

## CI and review gates

- Required PR checks: `dart format --output=none --set-exit-if-changed .`,
  `dart analyze --fatal-infos`, and `dart test`. Test the minimum supported
  Dart SDK and stable on Linux, plus a macOS job. Use read-only workflow
  permissions and pin third-party actions to reviewed commit SHAs.
- Keep main releasable and work on small review branches. Each commit is
  one coherent change: use an imperative subject, keep code and its tests
  together, and include docs when the supported behavior changes.
- Suggested sequence: plan and quality docs, Dart package and CLI skeleton,
  rule families with tests, then CI and release paperwork. No force pushes,
  secrets, employer code, unreviewed generated output, or mixed-project diffs.
- Review checklist: rule accuracy and false positives, failure behavior,
  stable CLI/JSON contract, test coverage of the changed behavior,
  dependency version and purpose, and a changelog entry where users notice
  a change. The release checklist records what was run and what wasn't.
- Keep README, CONTRIBUTING, CHANGELOG, LICENSE and support guidance current.
  Use semantic versions; changes to exit codes or JSON contracts need an
  explicit compatibility note. Tag the reviewed commit, and do not enable
  automatic public publishing for v0.1.
