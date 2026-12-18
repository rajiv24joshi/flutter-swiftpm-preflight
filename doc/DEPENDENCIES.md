# Dependency policy

- `yaml ^3.1.3` reads Flutter pubspecs correctly, including nested and
  inline mappings. A line-based parser would miss valid YAML. The range
  allows earlier compatible 3.1.x releases for consuming Flutter projects.
- `xml >=6.5.0 <8.0.0` parses Xcode schemes structurally and decodes escaped shell
  script attributes. Both XML 6.5+ and 7.x are supported so a consuming
  Flutter app can keep packages that depend on either major version.
- `test ^1.25.8` is dev-only and runs unit and CLI integration tests.
- `lints >=5.0.0 <7.0.0` is dev-only and supplies Dart's recommended analyzer rules.
- Argument parsing stays in the standard library for the small flag surface.

Dart 3.5.0 is the oldest verified SDK. The stable lockfile pins the
maintainer graph; the minimum SDK resolves a separate compatible graph
in CI. Consuming projects resolve only runtime dependencies from the
supported ranges. Check both SDKs on dependency changes.
