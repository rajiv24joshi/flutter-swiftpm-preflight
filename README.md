# Flutter SwiftPM Preflight

A read-only Dart CLI for reviewing the Swift Package Manager migration of a
Flutter iOS app with the standard Runner layout. It checks project-level
SwiftPM settings, generated package markers, shared Xcode scheme pre-actions,
and signs of CocoaPods integration. It needs Dart 3.5.0 or newer, not Flutter or Xcode, to scan.

**Unreleased.** The package is not on pub.dev yet. To try the feature branch
from its checkout:

```sh
dart pub get
dart run flutter_swiftpm_preflight /path/to/your/flutter_app
dart run flutter_swiftpm_preflight --strict --json /path/to/your/flutter_app
```

With no path argument it scans the current directory. Once published you can
[pin it as a dev dependency and run it inside the consuming app](doc/PROJECT_INSTALL.md).
You can also [install it globally](https://dart.dev/tools/pub/cmd/pub-global)
for one-off scans. It doesn't import anything into your app.

### Reports and exit codes

- **0:** Scan completed. Advisory findings don't fail the default command.
- **1:** Scan completed with findings and `--strict` was set.
- **2:** Invalid arguments or an unreadable/unsupported project layout.

Text reports include a stable finding code, a relative path and a next check.
JSON reports use `schema_version: 1` and a `findings` array. Execution
failures go to stderr.

A Podfile can be an intentional Flutter fallback, not a failed migration.
Only conventional Runner layouts and recognizable prepare commands are
checked. The tool doesn't resolve packages, verify target linkage, check
signing, or infer the global Flutter configuration. Verify with an iOS
build before removing CocoaPods. See [Flutter's migration guide](https://docs.flutter.dev/packages-and-plugins/swift-package-manager/for-app-developers).

See [CONTRIBUTING.md](CONTRIBUTING.md) for tests and [the release checklist](doc/RELEASE.md).

Licensed under the [MIT License](LICENSE).
