# Contributing

Use current stable Dart for contributions and the committed lockfile. The
CLI also supports Dart 3.5.0, with a separate dependency-resolution CI job.
From the repository root:

```sh
dart pub get --enforce-lockfile
dart format --output=none --set-exit-if-changed .
dart analyze --fatal-infos
dart test
```

Start from a small branch. Keep bug fixes and their regression cases in the
same commit; include docs if users see different behavior. Use an imperative
commit subject. Do not include private app projects, SDK configs, signing
files or actual secrets in test cases. Report a false finding with an isolated
synthetic example and the Flutter/Xcode versions, not a customer repository.
See the [test matrix](doc/QUALITY.md) and [dependency policy](doc/DEPENDENCIES.md).
