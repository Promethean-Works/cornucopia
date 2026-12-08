# Cornucopia documentation

Cornucopia is an offline-first smart pantry for Android and iOS. These pages describe how to use it, how it
is built and how its data is stored and shared. The same content is published on the
[project website](https://promethean-works.github.io/cornucopia/docs.html).

| Page | Read it to… |
| --- | --- |
| [User guide](user-guide.md) | learn the four tabs, scanning, shopping, the ledger and backups |
| [Architecture](architecture.md) | understand the layers, state management, routing and where code lives |
| [Data model](data-model.md) | see the SQLite tables, units, categories and FIFO rules |
| [Receipt scanning](receipt-scanning.md) | follow a receipt from photo to stock, including the optional on-device model |
| [Online recipes](online-recipes.md) | set up the optional Tiny Plates search and see what it sends |
| [Data formats](data-formats.md) | read or produce the finance export, price pack and backup files |
| [Development](development.md) | build, test, run CI and publish the site |

## Principles

* **Offline-first.** Everything works without a connection. Network use is limited to the optional
  [Open Food Facts](https://world.openfoodfacts.org) barcode lookup, the model download if you enable
  the optional vision model described in [Receipt scanning](receipt-scanning.md), and
  [online recipes](online-recipes.md) if you add a Tiny Plates key.
* **No accounts or keys needed, no subscriptions.** Data lives in an SQLite database on the device. Online
  recipes are the one opt-in feature that needs your own (free) key.
* **Private.** Receipt photos are deleted after a scan; exports and backups leave the phone only when you
  share them.
* **Base units everywhere.** Quantities are stored in `g`, `ml` or `pcs` and compared per kg or per litre.

Cornucopia is licensed under the [Apache License 2.0](../LICENSE).
