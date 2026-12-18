# Check a Flutter app before removing CocoaPods

With the checker installed as a [dev dependency](../doc/PROJECT_INSTALL.md),
run this from the app folder:

```sh
dart run flutter_swiftpm_preflight --json
```

A project with SwiftPM set up but a remaining Podfile might report:

```json
{
  "schema_version": 1,
  "findings": [
    {
      "code": "pods-artifact",
      "path": "ios/Podfile",
      "message": "CocoaPods is present. Check whether any dependency still requires fallback."
    }
  ]
}
```

This is a review item, not an instruction to delete the file. Check whether
an iOS plugin or native target still needs CocoaPods. Run an iOS build before
removing anything. In a CI job that intentionally requires SwiftPM-only,
use `--strict` to turn a finding into exit code 1.

If you have a separate checkout of the checker, you can also scan the app
without changing its dependencies:

```sh
dart pub get
dart run flutter_swiftpm_preflight --json /path/to/flutter_app
```
