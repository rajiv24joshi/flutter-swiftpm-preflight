# Dependency policy

- `yaml ^3.1.3` reads Flutter pubspecs correctly, including nested and
  inline mappings. A line-based parser would miss valid YAML. The range
  allows earlier compatible 3.1.x releases for consuming Flutter projects.
- `xml ^7.2.0` parses Xcode schemes structurally and decodes escaped shell
  script attributes. Text matching alone cannot distinguish actions.
- `test ^1.34.0` is dev-only and runs unit and CLI integration tests.
- `lints ^6.0.0` is dev-only and supplies Dart's recommended analyzer rules.
- Argument parsing stays in the standard library for the small flag surface.

The lower SDK bound follows the first tested toolchain. The lockfile pins
the maintainer and CI graph; consuming projects resolve from the supported
ranges. Check consumer compatibility on dependency changes.
