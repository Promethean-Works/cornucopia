# Data formats

All exports are plain files shared through the system share sheet. Nothing is uploaded by the app.

## Finance export (`v1`)

Settings → **Export JSON for Finance App** shares every purchase not yet exported, then marks those purchases
as exported (unless you dismiss the share sheet).

```json
{
  "schema_version": "1.0",
  "source_app": "cornucopia",
  "exported_at": "2026-12-02T09:30:00.000Z",
  "transactions": [
    {
      "external_id": "cornucopia_42",
      "merchant_name": "Lidl",
      "occurred_at": "2026-12-01T17:45:00.000Z",
      "currency": "EUR",
      "total_amount": 38.1,
      "category_splits": [
        { "finance_category": "groceries_food", "amount": 30.6 },
        { "finance_category": "snacks_treats", "amount": 7.5 }
      ]
    }
  ]
}
```

* `external_id` is stable (`cornucopia_<purchase id>`), so a consumer can de-duplicate re-imports.
* Timestamps are UTC ISO-8601.
* `category_splits` always sum exactly to `total_amount`; see [Data model](data-model.md#rules).
* `finance_category` values are listed in [Data model](data-model.md#finance-categories).

## Price pack

A shareable list of normalised prices. Export from Settings → **Export price pack**; import with
**Import price pack**.

```json
{
  "schema_version": "1.0",
  "type": "cornucopia_price_pack",
  "exported_at": "2026-12-02T09:30:00.000Z",
  "observations": [
    {
      "barcode": "5601234567890",
      "item_name": "Olive Oil",
      "supermarket": "lidl",
      "pack_qty": 750,
      "base_unit": "ml",
      "price_paid": 5.49,
      "unit_price": 0.00732,
      "is_promo": false,
      "observed_at": "2026-11-28T10:00:00.000Z"
    }
  ]
}
```

* `supermarket` is a store slug: `continente`, `pingo_doce`, `lidl`, `mercadona` or `auchan`.
* `base_unit` is `g`, `ml` or `pcs`; `unit_price` is per base unit.
* On import an observation is matched to an item by barcode, then by name; an unknown item with a name is
  created. A row missing the store, a positive `pack_qty`, a price or a valid date is skipped.
* Imports are **idempotent**: an observation with the same item, store, date and price is not added twice.
  The result reports how many rows were imported and skipped.
* A file whose `type` is not `cornucopia_price_pack` is rejected.

## Database backup

Settings → **Export database backup** writes `cornucopia_backup_<yyyyMMdd_HHmm>.sqlite` using `VACUUM INTO`,
which produces a consistent copy without write-ahead-log files. **Restore from backup** validates the chosen
file, then **replaces all current data**. A valid backup is an SQLite file with Cornucopia's tables and a
schema version. Backups from older app versions are upgraded when opened; a backup from a newer version is
refused (there is no downgrade path), with a message asking the user to update the app first. Backups are
ordinary SQLite files, so you can open them with any SQLite tool. Recipe photos are files beside the
database and are **not** part of a backup.
