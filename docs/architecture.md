# Architecture

Cornucopia is a single Flutter app (Material 3) with no backend. All state is in an on-device SQLite
database accessed through [Drift](https://drift.simonbinder.eu).

## Layout

```text
lib/
  main.dart            app entry, ProviderScope, router
  core/
    database/          Drift tables, generated code, database class, migrations
    theme/             "Fresh Market" Material 3 theme
    widgets/           shared widgets and the logo
    utils/             formatting, quantity parsing
    providers.dart     Riverpod providers wiring repositories and services
    router.dart        go_router configuration
  features/
    pantry/            items, FIFO batches, item detail, price comparison
    recipes/           matcher, detail ("Cooked This"), editor
    shopping/          list, store comparison, checkout
    scanner/           dual scanner, Open Food Facts, receipt reading, review
    ledger/            monthly donut, receipts, finance export
    settings/          backups, price packs, sample data
    splash/            animated splash screen
```

Each feature is split three ways:

* `data/` – repositories and services. They own all database access and business rules.
* `domain/` – plain model classes shared between the layers.
* `presentation/` – screens and widgets. They read state from providers and never touch the database directly.

## State and wiring

[`flutter_riverpod`](https://riverpod.dev) 3 provides everything. `core/providers.dart` creates one
`AppDatabase`, then a repository or service per feature on top of it. Screens `watch` stream or future
providers so the UI updates when the database changes.

## Routing

`go_router` with a `StatefulShellRoute` hosts the four tabs, each with its own navigation stack:

| Path | Screen |
| --- | --- |
| `/splash` | splash, then redirects to `/pantry` |
| `/pantry`, `/pantry/item/:id` | pantry list, item detail |
| `/recipes`, `/recipes/new`, `/recipes/:id` | recipe list, editor, detail |
| `/shop` | shopping list |
| `/ledger` | spending ledger |
| `/scan`, `/scan/review` | scanner, receipt review |
| `/settings` | settings |

## Database

Drift generates `lib/core/database/app_database.g.dart`; run `dart run build_runner build` after changing
`tables.dart`. The schema is versioned in `AppDatabase.migration`, and the supermarket seed rows are
inserted in `onCreate`. See [Data model](data-model.md).

## Business logic you can unit test

Rules are kept free of Flutter so they can be tested directly:

* `ReceiptParser` – pure Dart receipt text → lines, with fuzzy matching and learned aliases.
* `QuantityParser` – finds pack sizes such as `500g` or `0.75L` and converts them to base units.
* `ReceiptCheck` – verifies that read lines add up to the printed total.
* `ModelPlanner` – chooses which on-device model a device can hold.
* Repositories – FIFO consumption, recipe matching, basket comparison, finance splits.

## External services

| Service | Use | Network |
| --- | --- | --- |
| Open Food Facts | barcode product lookup, cached in `product_cache` | optional |
| Tiny Plates | online recipe search and import, cached in `tiny_plates_cache`; needs the user's API key ([Online recipes](online-recipes.md)) | optional, off by default |
| Google ML Kit | on-device text recognition and barcode scanning | none |
| LiteRT-LM (Gemma) | optional on-device vision receipt reader | one-time model download |

## Dart & Flutter MCP server

`.mcp.json` registers the official `dart mcp-server` for Claude Code (analysis, tests, pub, hot reload,
widget tree).
