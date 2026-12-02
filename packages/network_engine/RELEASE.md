# Publishing Network Engine

1. Complete the package CI matrix and verify the release version in
   `pubspec.yaml` and `CHANGELOG.md`.
2. From a clean checkout, run `flutter pub get`, `flutter analyze`,
   `flutter test`, and `flutter pub publish --dry-run` in this directory.
   Review the listed archive files, including native plugin components.
3. Before the first upload, recheck that the package name is available and
   confirm the designated Ensemble publisher. When authorized, publish from
   the package directory with `flutter pub publish` and transfer ownership to
   the verified publisher on pub.dev. Verify installation in a fresh app.
4. For later authorized automation, configure the pub.dev GitHub Actions
   publisher and add `network_engine` to the standalone publishing workflow.
   After publishing is configured, select `network_engine` in the **Release
   Standalone Package** workflow. It requires a warning-free publish dry run
   against the tagged package before pushing the release commit and tag. The
   release tag is `network_engine-vX.Y.Z` and must match the pubspec version.

The current CI gate runs the dry run only.
