# Flutter SwiftPM Preflight: implementation plan

## What we are building

A read-only command-line checker for developers migrating an existing Flutter
iOS app from CocoaPods to Swift Package Manager (SwiftPM). Start with the
standard Flutter Runner layout. The tool explains what it found and where to
look; it never edits the app, runs a build, contacts GitHub, or removes Pods.

The first release checks the project-level Flutter opt-out, the generated
Flutter plugin package reference, the Flutter prepare pre-action in shared
Xcode build schemes, and CocoaPods traces in the project and xcconfig files.
A Podfile is evidence to review, not proof of a broken migration: Flutter can
legitimately fall back to CocoaPods. Missing signals mean “check this”, not
“your build failed”. A clean report never replaces a native build.

Out of scope for v0.1: automatic fixes, dependency compatibility promises,
custom or add-to-app Xcode targets, and macOS app inspection. Add those
only if real users need them.

## Where

Personal repository: rajiv24joshi/flutter-swiftpm-preflight.
Proposed pub.dev name: `flutter_swiftpm_preflight`. The GitHub name does not
reserve the pub.dev package name.
Private while developing, with no publishing or visibility changes until
Rajiv approves. Separate from SiteKhata, Cronlink, and any employer code.
All examples, native project fixtures, and test data must be newly generated
or synthetic. No customer code, credentials, signing data, or real paths
belong in fixtures or reports.

## How it fits together

| Layer | Responsibility |
| --- | --- |
| CLI | Accept the project directory, choose text or JSON output, return exit status. |
| Project reader | Read only expected project files. Report missing or unsupported layouts clearly. |
| Rules | Small independent checks for pubspec, Xcode project, shared schemes, and CocoaPods. |
| Findings | Stable rule code, repository-relative path, and actionable message; version the JSON schema. |
| Tests | Synthetic fixtures exercise the rules; CLI tests exercise the actual command. |

Keep the runner entry point in `bin/flutter_swiftpm_preflight.dart`. Keep
project reading, rule logic, findings, and formatters in `lib/src/` with
tests under `test/`; do not commit to a public library API for v0.1.
Rules accept parsed inputs so unit tests do not need disk or Xcode. Parse
pubspec YAML and scheme XML, and treat Xcode project markers as explicitly
scoped checks, not a full project parser. Keep global Flutter settings,
dependency resolution and signing outside the checker.

## What we will use

- **Pure Dart**, with no Flutter SDK dependency for users or CI. Use
  `dart:io` and `dart:convert`; evaluate `args`, `yaml` and `xml` for
  parsing and `test` and `lints` for development. Record exact versions,
  reasons and tested SDK compatibility before introducing them. Declare
  the oldest Dart SDK we actually verify and test it alongside current stable.
- Dart pubspec metadata, including the repository, issue tracker, SDK
  range, and executable mapping. Intended install command:
  `dart pub global activate flutter_swiftpm_preflight`. Also support the
  [per-project dev dependency workflow](docs/PROJECT_INSTALL.md) for teams
  that want to pin the checker in CI.
- Git and GitHub Actions as described in the
  [quality and maintenance plan](docs/QUALITY.md). Local smoke testing
  uses a fresh Flutter app on the Mac, not any employer or client repo.
- README for installation, example output, supported scope, and exit codes;
  CONTRIBUTING for tests and PR expectations; CHANGELOG for releases; LICENSE
  after Rajiv approves the license (recommend MIT for a small utility).
- Reference: [Flutter's official iOS SwiftPM migration guide](https://docs.flutter.dev/packages-and-plugins/swift-package-manager/for-app-developers).

## Milestones and acceptance

1. **Agree on the plan.** Dart is selected; confirm package name availability
   and approve the license before publishing. The GitHub repository exists.
2. **Build the rules and CLI.** Test known-good, mixed CocoaPods/SwiftPM,
   opted-out, missing prepare step, malformed scheme, and unsupported layout.
   Verify no writes to the inspected app. Keep the human output useful and
   JSON parseable. Exit 0 for a completed report, 1 for findings in strict
   mode, and 2 when the checker cannot run.
3. **Set up maintenance.** Add CI and contribution docs. Run the checker
   against a freshly generated Flutter iOS app with a SwiftPM-capable plugin
   on the Mac and verify the warnings agree with the native project.
4. **Prepare v0.1.0.** Verify installation and run
   `dart pub publish --dry-run`, then review the file list, license and
   package metadata. Follow the [Dart publishing guide](https://dart.dev/tools/pub/publishing);
   publish publicly only after a separate approval. Use real feedback to
   choose the next rules.

The OpenAI maintainer program is a possible future opportunity, not a
release goal or a guarantee. The project should be useful on its own.
