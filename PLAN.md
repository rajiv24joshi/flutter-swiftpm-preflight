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
custom or add-to-app Xcode targets, macOS apps, and publishing to pub.dev or
PyPI. Add those only if real users need them.

## Where

Personal repository: rajiv24joshi/flutter-swiftpm-preflight (proposed).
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

Keep rules independent of the CLI and use standard-library parsing where
possible. Parse Xcode scheme XML as XML. Treat Xcode project markers and
block-style pubspec settings as scoped checks, not full parsers. Keep global
Flutter settings, dependency resolution and signing outside the checker.

## What we will use

- Python 3.10+ with the standard library, no runtime dependencies. It makes
  the first standalone tool easy to run in CI without Flutter or Xcode.
  Dart is a good alternative if we prioritize pub.dev and a Flutter-native
  install experience; defer that packaging decision until the checks prove useful.
- Git with small, focused commits: plan, working checker with tests, then CI
  and release documentation. Keep main releasable; use focused branches/PRs
  for later changes. No credentials and no mixing work from other repos.
- GitHub Actions for tests on each PR and push; pin actions, set read-only
  permissions, and exercise supported Python versions on Linux and macOS.
  Use the Mac for the real Xcode/Flutter smoke test before tagging.
- README for installation, example output, supported scope, and exit codes;
  CONTRIBUTING for tests and PR expectations; CHANGELOG for releases; LICENSE
  after Rajiv approves the license (recommend MIT for a small utility).
- Reference: [Flutter's official iOS SwiftPM migration guide](https://docs.flutter.dev/packages-and-plugins/swift-package-manager/for-app-developers).

## Milestones and acceptance

1. **Agree on the plan.** Confirm name, language, and license before publishing.
   An empty private remote can be reserved now.
2. **Build the rules and CLI.** Test known-good, mixed CocoaPods/SwiftPM,
   opted-out, missing prepare step, malformed scheme, and unsupported layout.
   Verify no writes to the inspected app. Keep the human output useful and
   JSON parseable. Exit 0 for a completed report, 1 for findings in strict
   mode, and 2 when the checker cannot run.
3. **Set up maintenance.** Add CI and contribution docs. Run the checker
   against a freshly generated Flutter iOS app with a SwiftPM-capable plugin
   on the Mac and verify the warnings agree with the native project.
4. **Prepare v0.1.0.** Review sources, attribution, tests and docs. Publish
   only after approval. Share with developers who are actually migrating and
   use their feedback to choose the next rules.

The OpenAI maintainer program is a possible future opportunity, not a
release goal or a guarantee. The project should be useful on its own.
