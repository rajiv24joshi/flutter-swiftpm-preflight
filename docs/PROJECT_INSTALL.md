# Run the checker inside a Flutter project

The following is the intended workflow **after v0.1.0 is published**. Install
the checker as a development dependency so each project controls the version.
It does not need to be imported into the Flutter app.

Add this under the existing `dev_dependencies` key in the consuming project's
`pubspec.yaml`:

```yaml
dev_dependencies:
  flutter_swiftpm_preflight: 0.1.0
```

From the Flutter project root:

```sh
flutter pub get
dart run flutter_swiftpm_preflight
```

With no path argument, the checker inspects the current directory (the
directory containing the app's `pubspec.yaml`), not the installed package in
the pub cache. For a CI migration gate use:

```sh
dart run flutter_swiftpm_preflight --strict --json
```

Strict mode returns 1 for findings; a usage or inspection failure returns 2.
Start without strict mode if the app intentionally still uses CocoaPods for
some dependencies. A global installation remains an option for one-off checks.

## Before release

Create a disposable Flutter iOS consumer outside the checker repository.
Add a local path dev dependency pointing at this package, run Flutter pub get
using the same SDK that will run Dart, and invoke the commands above from the
consumer root without activating a global executable. Verify that output
and exit status match that consumer's files, not files in the checker
repository. Repeat from a different working directory with an explicit
consumer path; run the same tests on a path containing spaces. Confirm that
the checker itself doesn't modify the project and that a missing iOS layout
fails helpfully. After an approved release, repeat with the pinned hosted
version and an isolated pub cache to catch packaging differences.

See [Dart's documentation for running executables in dependencies](https://dart.dev/tools/dart-run).
