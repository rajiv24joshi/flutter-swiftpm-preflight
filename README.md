# Flutter SwiftPM Preflight

Find Swift Package Manager migration gaps in a Flutter iOS project before
changing Xcode settings or removing CocoaPods. This read-only CLI needs
**Dart 3.5.0 or newer**. It does not need Flutter or Xcode to scan project files.

## Install and run

### In a Flutter project

Once version 0.1.0 is on pub.dev, add it to your existing `dev_dependencies`
in `pubspec.yaml`:

```yaml
dev_dependencies:
  flutter_swiftpm_preflight: 0.1.0
```

Run from the app directory that contains `pubspec.yaml`:

```sh
flutter pub get
dart run flutter_swiftpm_preflight
```

This pins the checker for the team. It does not add code to your shipped app.

### As a standalone command

After publication, use these commands for one-off scans:

```sh
dart pub global activate flutter_swiftpm_preflight 0.1.0
dart pub global run flutter_swiftpm_preflight /path/to/flutter_app
```

To try a source checkout before publication instead, run `dart pub get` from
the checker repository, then `dart run flutter_swiftpm_preflight /path/to/flutter_app`.

## Use it in CI

From a project with the dev dependency installed:

```sh
dart run flutter_swiftpm_preflight --strict --json
```

| Exit code | Meaning |
| --- | --- |
| `0` | Scan completed. Findings are advisory without `--strict`. |
| `1` | Scan completed with findings and `--strict` was set. |
| `2` | Invalid arguments or files could not be inspected; details go to stderr. |

JSON reports contain `schema_version: 1` and a `findings` array. Each finding
has a rule code, a project-relative path, and guidance. Use the rule code
rather than matching the human message. See the [worked example](example/example.md).

## What it checks

- Project-level SwiftPM settings in `pubspec.yaml`.
- Generated Flutter plugin package markers in `Runner.xcodeproj`.
- Recognizable Flutter prepare pre-actions in shared Xcode schemes.
- Signs of CocoaPods integration such as a Podfile, Pods directories,
  Xcode build phases, or configuration includes.

The checker supports the standard Flutter iOS Runner layout. It does not
resolve plugin compatibility, verify Xcode target linkage or signing, or
check the global Flutter setting. A native extension may legitimately lack
the Flutter prepare step, and CocoaPods can be an intentional fallback.
Review each finding in context and verify an iOS build before removing Pods.
See the [finding guide](doc/FINDINGS.md) and
[Flutter's migration guide](https://docs.flutter.dev/packages-and-plugins/swift-package-manager/for-app-developers).

## Support and license

Report false positives and other issues in the
[issue tracker](https://github.com/rajiv24joshi/flutter-swiftpm-preflight/issues).
Include the finding code, SDK and Xcode versions, and a small synthetic
example. Do not attach employer code, signing files, or private configuration.

[Contributing](CONTRIBUTING.md) · [Changelog](CHANGELOG.md) · [MIT License](LICENSE)
