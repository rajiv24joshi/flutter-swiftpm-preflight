# Interpreting findings

| Finding | Next check |
| --- | --- |
| `pubspec-invalid` | Fix the YAML and scan again. The tool could not read the project setting. |
| `swiftpm-opt-out` | Confirm whether the app intentionally disables Flutter's SwiftPM integration. |
| `package-reference-missing` | For an app with native plugins, verify the generated Flutter plugin package in Xcode. A plugin-free app may not need it. |
| `shared-scheme-missing` | Check that the app's build schemes are shared under Runner.xcodeproj. |
| `scheme-xml-invalid` | Open or regenerate the shared scheme in Xcode. |
| `scheme-prepare-missing` | Check the Flutter prepare pre-action for app schemes. An extension-only scheme may not need it. |
| `pods-artifact` | Check whether the Podfile, lockfile, or Pods folder reflects an intentional fallback or old local state. |
| `pods-build-phases` | Review the CocoaPods integration in Xcode. |
| `pods-xcconfig-include` | Check whether that configuration still uses a CocoaPods-generated file. |

An inspection error (exit code 2) is not a finding. Verify that the path
points at the app folder and that the conventional iOS Runner files can be
read. Symlinked project files are not followed.
