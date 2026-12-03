# Cornucopia

[![CI](https://github.com/Promethean-Works/cornucopia/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/Promethean-Works/cornucopia/actions/workflows/ci.yml) [![Pages](https://github.com/Promethean-Works/cornucopia/actions/workflows/pages.yml/badge.svg?branch=main)](https://github.com/Promethean-Works/cornucopia/actions/workflows/pages.yml) [![License: Apache-2.0](https://img.shields.io/github/license/Promethean-Works/cornucopia)](LICENSE) [![GitHub stars](https://img.shields.io/github/stars/Promethean-Works/cornucopia?style=social)](https://github.com/Promethean-Works/cornucopia/stargazers)

⭐ **Like it? [Star Cornucopia on GitHub](https://github.com/Promethean-Works/cornucopia).** It helps other people find the project.



Offline-first smart pantry for Flutter (Android & iOS): inventory with FIFO batches, recipe matcher,
barcode + receipt scanner, supermarket price comparison and auto-restocking shopping list.

**No cloud, no accounts, no API keys, no subscriptions.** All data lives in an on-device SQLite database.
Licensed under the [Apache License 2.0](LICENSE).

## Documentation

Full docs are in [`docs/`](docs/README.md) and on the [project website](https://promethean-works.github.io/cornucopia/docs.html):

* [User guide](docs/user-guide.md)
* [Architecture](docs/architecture.md)
* [Data model](docs/data-model.md)
* [Receipt scanning](docs/receipt-scanning.md)
* [Data formats](docs/data-formats.md) (finance export, price packs, backups)
* [Development](docs/development.md)

## Stack

| Concern | Package |
| --- | --- |
| UI | Flutter, Material 3 (`material_ui`) |
| State / routing | `flutter_riverpod` 3, `go_router` (4-tab `StatefulShellRoute`) |
| Database | `drift` + `drift_flutter` (SQLite) |
| Barcode | `mobile_scanner` + keyless [Open Food Facts](https://world.openfoodfacts.org) API (cached in SQLite) |
| Receipt OCR | `google_mlkit_text_recognition` (on-device) + `image_picker`; optional Gemma vision model via `flutter_edge_ai_litertlm` (off by default, see [Receipt scanning](docs/receipt-scanning.md)) |
| Charts | `fl_chart` |
| Fuzzy matching | `string_similarity` |
| Export / backup | `share_plus`, `file_picker`, `sqlite3` (backup validation) |

## Layout

```text
lib/
  core/        theme, logo, shared widgets, router, providers, Drift database
  features/
    pantry/    items, FIFO batches, item detail, price comparison
    recipes/   matcher, detail ("Cooked This"), editor
    shopping/  list, store comparison, checkout
    scanner/   dual scanner, Open Food Facts, receipt parser + OCR, optional vision model, review
    ledger/    monthly donut (fl_chart), receipts, finance JSON export
    settings/  backups, price packs, sample data
```

Each feature has `data/` (repositories & services), `domain/` (models) and `presentation/`.

## Run

```sh
flutter pub get
dart run build_runner build   # generates lib/core/database/app_database.g.dart
flutter run
```

Open **Ledger → Settings → Load sample data** to explore with demo content.

```sh
flutter analyze   # CI runs this with --no-fatal-infos
flutter test      # business logic (FIFO, matcher, cart, finance contract, OCR parser), screen and golden tests
```

## Dart & Flutter MCP server

`.mcp.json` registers the official `dart mcp-server` for Claude Code (analysis, tests, pub, hot reload,
widget tree). Requires a Dart SDK matching `pubspec.yaml` (`^3.14.0`).

## iOS note: ML Kit resources

`google_mlkit_text_recognition` uses Swift Package Manager on iOS, which cannot bundle ML Kit's model
files itself. This repo already includes `ios/Runner/LatinOCRResources.bundle` (from the
[`d-date/google-mlkit-swiftpm` 9.0.3 release](https://github.com/d-date/google-mlkit-swiftpm/releases/tag/9.0.3),
SHA-256 of the zip `c790283599f67708c06fd93de61d96823ce2ad984ad00bfda5922afda0861758`), copied in the
Runner target's Resources phase, plus the required `-ObjC -all_load` linker flags. If you upgrade the
plugin, replace the bundle with the matching release.

## Data portability

* **Finance export** – `v1` JSON (`source_app: "cornucopia"`) with per-category splits that always sum to the receipt total.
* **Price packs** – shareable JSON of normalised unit prices; imports are idempotent.
* **Backup** – full SQLite copy via the share sheet; restore replaces all data.

Formats are specified in [docs/data-formats.md](docs/data-formats.md).

## Design notes

* Quantities are normalised to base units (`g`, `ml`, `pcs`); price comparison uses `€/kg` / `€/L`.
* Cart comparison ranks stores that priced every line ahead of partial ones; lines a store has no price
  for are estimated from other stores' prices and flagged.
* Receipt text → item mappings are learned (`receipt_aliases`), so Portuguese receipt abbreviations
  match English item names after the first confirmation.
