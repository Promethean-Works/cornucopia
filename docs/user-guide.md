# User guide

Cornucopia has four tabs along the bottom (**Pantry**, **Recipes**, **Shop**, **Ledger**) plus a scanner and a
settings screen. To explore with demo content, open **Ledger → Settings → Load sample data**.

## Pantry

The Pantry tab lists every item you track, grouped by pantry section, with its remaining quantity, latest
price and an expiry badge.

* **Add an item** by hand or by scanning its barcode. Each item has a name, a pantry section, a finance
  category, a base unit (`g`, `ml` or `pcs`) and optional stock rules (see below).
* **Open an item** to see its stock batches, price history and a price comparison across supermarkets.
* **Batches are FIFO.** Every purchase creates a batch with its own quantity, price and expiry date.
  Consuming stock, or cooking a recipe, always draws from the batch that expires first.
* **Stock rules.** Set a minimum stock quantity and turn on *auto-restock*; when stock falls below the
  minimum the item is added to the shopping list with its default restock quantity. This also happens as soon as
  you save an item or change its rules while it is already below the minimum.
* **Quantities** accept `,` or `.` as the decimal separator.

## Recipes

Recipes are ranked by how much of each you can already cook. The match percentage is the share of a
recipe's ingredients you have in sufficient quantity. Ties go to recipes that use an ingredient expiring
within three days, then to the shortest prep time. Each recipe also shows an estimated cost per serving.

* **Cooked This** deducts every ingredient from stock using FIFO. An ingredient you only partly have is
  consumed as far as stock allows.
* **Add missing to list** queues every ingredient you are short of, using the shortfall as the quantity.
* **Recipe editor** (the **+** button) creates your own recipes with ingredients, prep time, servings and steps.
* **Online** searches Tiny Plates for recipes, shows each one's pantry match and imports one as your own.
  It is off until you add a free API key in Settings; see [Online recipes](online-recipes.md).

## Shop

The shopping list collects manual entries, low-stock restocks and recipe shortfalls. Each row remembers
where it came from.

* **Compare stores.** The basket total is computed for each supermarket. Stores that priced every line
  rank ahead of partial ones; a line a store has no price for is estimated from other stores and flagged
  with an asterisk.
* **Tick items** as you shop. **Archive ticked items** moves them off the active list, and the archive icon
  opens the archived rows. Removing a row offers **Undo**.
* **Checkout** confirms quantity, price and expiry per line and records the purchase atomically: a ledger
  entry, new FIFO batches, price observations for the store and removal of the bought lines from the list.
* Free-text entries (items you have not tracked yet) are allowed.

The built-in stores are Continente, Pingo Doce, Lidl, Mercadona and Auchan. Prices are in euros.

## Scanner

Open the scanner with the scan button on the Pantry tab. It has two modes, **Barcode** and **Receipt**.

* **Barcode.** Scanning looks the product up on Open Food Facts (no key needed). For a known item, choose
  **Add** or **Remove**, set how many packs with the − and + buttons, and confirm: Add puts a new batch in stock at
  the last logged price for that barcode (else for the item) and logs that price again, at the same store and
  for the scanned barcode, so it shows as the latest price; with no price logged yet it adds at €0 and logs
  nothing. Remove takes from the
  oldest-expiring batches first. One pack is the size from that same logged price, else the item's newest batch,
  else 1. The scanner keeps your
  last choice, so a run of scans counts the same way, like a till. You can also
  **Log price** or **View item** (which closes the scanner and opens the item; Back returns to Pantry); for a new product, **Add to pantry**; for an unknown barcode, **Add manually**. Results are cached in SQLite, so repeat scans work offline.
* **Receipt.** Use **Start Capture** (camera, with a front/back switch) or **From Gallery**, and **Add Photo** for
  further overlapping photos of a long receipt, then **Done**. The app reads the lines,
  matches them to your items and opens a **review screen** where you correct names, quantities, prices and
  the store before anything is saved. Each line shows its quantity × price arithmetic so mistakes stand out.

Receipt abbreviations are learned: confirm `LEITE UHT MG 1L` once and it is matched to your *Milk* item
from then on. Portuguese receipts with English item names work this way. See
[Receipt scanning](receipt-scanning.md) for details and privacy.

## Ledger

The Ledger tab shows a monthly donut chart of spending by finance category, a **needs vs treats** summary
(snacks, alcohol and *other* count as treats) and a list of recent receipt logs.

## Settings

| Action | What it does |
| --- | --- |
| Export JSON for Finance App | Shares pending purchases as a versioned ledger file, then marks them exported |
| Export / Import price pack | Shares or merges normalised supermarket prices; imports are idempotent |
| Export database backup | Shares an SQLite copy of your data (recipe photos are not included) |
| Restore from backup | **Replaces all current data** with a backup file |
| Load sample data | Adds demo items, prices and recipes without touching existing items; only once |
| Online recipes | Adds or removes your Tiny Plates API key, tests it, and shows today's requests from this device |

File formats are described in [Data formats](data-formats.md).

## Moving to a new phone

1. On the old phone choose **Export database backup** and send the file to yourself.
2. On the new phone install Cornucopia, choose **Restore from backup** and pick the file.

## Frequently asked questions

**Does my data leave the phone?** Only when you share an export or backup. The barcode lookup sends the
barcode number to Open Food Facts and nothing else.

**Which currency does it use?** Euros. Comparison is in €/kg and €/L.

**Why is a price flagged as an estimate?** The store has no recorded price for that item, so it is
estimated from other stores to keep basket totals comparable.
