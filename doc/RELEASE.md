# Release checklist

1. Merge only after branch tests, review and required CI checks pass.
2. Verify the consumer path dependency, isolated global activation, and
   one disposable Flutter iOS simulator build. Record the tested versions.
3. Confirm package name, ownership and license. The source repo is private
   during development and the package uses `publish_to: none`. Do not
   remove that guard in the distribution branch until release is approved.
4. In a temporary export, rehearse `dart pub publish --dry-run` without
   the guard and with the approved license. Review the files and metadata;
   include a README, CHANGELOG and LICENSE, and exclude private or unrelated
   files. Confirm any public repository URLs resolve.
5. After approval, tag the reviewed commit `v0.1.0` and publish from the
   intended Dart account. Reinstall the hosted package in a fresh cache
   and verify both global and per-project CLI use. No automated publication.

## Local verification

A disposable Flutter app, in a directory containing spaces, resolved the
checker as a local dev dependency. The default directory and explicit-path
invocations returned the same clean JSON. An injected Podfile produced a
strict-mode finding. A repeated scan did not change the iOS file contents.
The app with path_provider built for iOS Simulator on Flutter 3.50.2,
Dart 3.14.2, and Xcode 27.2. Global activation from a local path in a
separate Pub cache also worked. No package was published.
