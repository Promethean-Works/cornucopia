# Development

## Requirements

* Flutter (stable channel) with Dart `^3.14.0`, as set in `pubspec.yaml`.
* Xcode for iOS builds, Android Studio or the Android SDK for Android.

## Run

```sh
flutter pub get
dart run build_runner build   # generates lib/core/database/app_database.g.dart
flutter run
```

Use **Ledger → Settings → Load sample data** for demo content. The repository includes VS Code launch
configurations and tasks in `.vscode/`.

After editing `tables.dart` re-run `build_runner`; commit the regenerated `app_database.g.dart`.

## Test

```sh
flutter analyze --no-fatal-infos
flutter test
```

| File | Covers |
| --- | --- |
| `test/logic_test.dart` | FIFO, recipe matcher, cart comparison, finance contract, price packs, receipt parser |
| `test/local_model_test.dart` | model planner, on-device receipt reader and its safeguards, photo cleanup |
| `test/screens_test.dart` | widget tests for the main screens |
| `test/format_test.dart` | quantity, price and date helpers, including daylight-saving changes |
| `test/open_food_facts_service_test.dart` | barcode lookup parsing, categories, cache and network errors |
| `test/migration_test.dart` | schema upgrades from every snapshot in `drift_schemas/` (see [Data model](data-model.md#migrations)) |
| `test/backup_test.dart` | backup validation (including newer-version backups) and restore |
| `test/golden/` | logo golden image |

Golden images live in `test/golden/goldens/ci/` and are compared with
[alchemist](https://pub.dev/packages/alchemist) using its CI goldens only (fixed font, so they match on
every OS); `flutter_test_config.dart` allows a small amount of anti-aliasing drift between macOS and Linux. To regenerate goldens run
`flutter test --update-goldens test/golden`.

`integration_test/` holds on-device OCR probes used while tuning the receipt reader; they need a connected
device and are not part of CI.

## Continuous integration

`.github/workflows/ci.yml` runs on every pull request and on pushes to `main`: `flutter pub get`,
`flutter analyze --no-fatal-infos` and `flutter test`, then `test/format_test.dart` again with
`TZ=Europe/Lisbon`, because the runner's UTC clock hides daylight-saving bugs in date maths. Only warnings and
errors fail the build. Actions are
pinned to commit SHAs.

## iOS ML Kit resources

`google_mlkit_text_recognition` uses Swift Package Manager on iOS, which cannot bundle ML Kit's model files
itself. The repository already includes `ios/Runner/LatinOCRResources.bundle`, taken from the
[`d-date/google-mlkit-swiftpm` 9.0.3 release](https://github.com/d-date/google-mlkit-swiftpm/releases/tag/9.0.3)
(zip SHA-256 `c790283599f67708c06fd93de61d96823ce2ad984ad00bfda5922afda0861758`). It is copied in the Runner
target's Resources phase and the project sets the required `-ObjC -all_load` linker flags. If you upgrade the
plugin, replace the bundle with the matching release. Android needs nothing extra.

## Icons

`flutter_launcher_icons` generates app icons from `assets/icon/`. `tool/generate_icons_test.dart` renders the
logo to PNG.

## Website

The site in `site/` is plain HTML and CSS with no build step. Preview it:

```sh
cd site && python3 -m http.server 8423
```

`.github/workflows/pages.yml` publishes `site/` to GitHub Pages when `site/**` changes on `main`. When you
change a page in `docs/`, update the matching section of `site/docs.html`.

## Conventions

* Business rules live in `data/` classes, never in widgets.
* Quantities are always base units in the database; convert only at the UI edge.
* Keep parsers pure Dart so they stay unit-testable.
