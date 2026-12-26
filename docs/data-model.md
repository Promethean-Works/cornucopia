# Data model

Defined in [`lib/core/database/tables.dart`](../lib/core/database/tables.dart).

## Units

Quantities are stored in one of three **base units** (`BaseUnit`): `g`, `ml`, `pcs`. A 1 kg pack is stored as
`1000 g`. Prices per unit are stored per base unit and displayed per kg, per L or per piece.

## Finance categories

Each item has a `FinanceCategory`. Categories marked *treat* are non-essential and form the "treats" side of
the ledger's needs-vs-treats summary.

| Value | Label | Kind |
| --- | --- | --- |
| `groceries_food` | Groceries Food | need |
| `groceries_beverages` | Beverages | need |
| `household_cleaning` | Household | need |
| `personal_care` | Personal Care | need |
| `pet_supplies` | Pet Supplies | need |
| `health_pharmacy` | Health & Pharmacy | need |
| `snacks_treats` | Snacks & Treats | treat |
| `alcohol` | Alcohol | treat |
| `other` | Other | treat |

A product found by barcode gets a suggested category and pantry section from its Open Food Facts
`categories_tags`, which list every ancestor category. Anything with a non-alcoholic tag (sodas, juices and
alcohol-free beers all carry `en:non-alcoholic-beverages`) is never classed as `alcohol`, even if it also has
an alcoholic tag; you can change the category when adding the item.

## Tables

| Table | Purpose | Key columns |
| --- | --- | --- |
| `supermarkets` | Known stores (seeded) | `slug`, `display_name`, `logo_color` |
| `items` | What you track | `name` (unique), `barcode`, `pantry_section`, `finance_category`, `base_unit`, `min_stock_qty`, `auto_restock`, `default_restock_qty`, `product_type_id` |
| `product_types` | Groups items that are the same product (brands of rice, say) so the pantry can sum them | `name` (unique), `pantry_section`, `base_unit` |
| `purchase_logs` | One row per purchase | `store_name`, `total_amount`, `currency` (default `EUR`), `purchased_at`, `finance_exported` |
| `stock_batches` | FIFO stock | `item_id`, `purchase_log_id`, `initial_qty`, `remaining_qty`, `price_paid`, `expires_at` |
| `price_observations` | Prices seen per store | `item_id`, `supermarket_id`, `pack_qty`, `base_unit`, `price_paid`, `unit_price`, `is_promo`, `observed_at` |
| `recipes` | Your recipes | `title`, `prep_minutes`, `servings`, `instructions_json`, `image_path` |
| `recipe_ingredients` | Recipe lines | `recipe_id`, `item_id`, `required_qty` |
| `shopping_list_items` | Active and archived list rows | `item_id`, `needed_qty`, `estimated_price`, `preferred_supermarket_id`, `source`, `recipe_id`, `is_checked`, `archived_at` |
| `product_cache` | Open Food Facts responses | `barcode`, `json`, `fetched_at` |
| `receipt_aliases` | Learned receipt text → item | `alias` (unique), `item_id` |
| `tiny_plates_cache` | Tiny Plates responses as returned ([Online recipes](online-recipes.md)) | `key` (`search:<query>`, kept a day; `recipe:<id>`, plus `?servings=…&units=…` when asked for, kept 14 days), `json`, `fetched_at`, `expires_at` (unix seconds) |

`shopping_list_items.source` is one of `manual`, `low_stock_auto` or `recipe_missing`.

## Rules

**FIFO.** Consuming `qty` of an item walks its batches ordered by expiry date (oldest first), reducing
`remaining_qty` until the quantity is met. It returns the amount actually consumed, which is less than `qty`
if the pantry runs out. After consuming, after adding a new item, and when an item's restock rules change, an
item below its minimum with *auto-restock* on gets a shopping entry.

**Recipe match.** A recipe's match percentage is the share of its ingredients for which the available
quantity covers the required quantity, rounded to a whole percent. Recipes sort by match descending, then
recipes using an ingredient whose soonest batch expires within three days first, then by prep time ascending.
Cost per serving uses the weighted-average unit cost of your batches, falling back to the cheapest known price.

**Basket comparison.** For each store, each list line is priced from that store's latest observation. Stores
that priced every line rank first. Missing lines are estimated from other stores' unit prices and flagged.

**Finance splits.** A purchase total is split across finance categories using the categories of its stock
batches. Splits are scaled so they sum exactly to `total_amount` (a receipt total can differ from the sum of
its lines), rounded to cents, with the rounding residue absorbed by the largest split.

**Receipt aliases.** Confirming a receipt line stores its normalised text in `receipt_aliases`, so later
receipts match that item first.

## Migrations

The schema version is declared in `AppDatabase`. Version 3 added `shopping_list_items.archived_at`; version 4 added `product_types`
and `items.product_type_id`; version 5
added `tiny_plates_cache`. Version 2
briefly shipped multiple shopping lists; that was dropped and its leftovers are harmless.

`drift_schemas/` holds a JSON snapshot of each released schema (v1, v3, v4 and v5; v2 never reached `main`), and
`test/migration_test.dart` upgrades every older snapshot to the current version, checks the result matches the
generated schema and that data survives. When you bump `schemaVersion`:

```sh
dart run drift_dev schema dump lib/core/database/app_database.dart drift_schemas/
dart run drift_dev schema generate drift_schemas/ test/generated_migrations/
```

then update `current` in `test/migration_test.dart` and add a data test for the new step. Commit the snapshot
and the generated helpers.
