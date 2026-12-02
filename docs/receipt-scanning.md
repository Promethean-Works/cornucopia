# Receipt scanning

A receipt goes through four stages: **capture → read → check → review**. Nothing is saved until you confirm
the review screen.

## 1. Capture

In **Receipt** mode you take one or more photos, from the camera (front/back switch) or the gallery. A long
receipt is easier to read as several overlapping photos; rows repeated across photos are dropped when the
photos are combined (the same product at the same price, allowing one character of OCR noise in the name).
Duplicates *within* one photo are kept, because a receipt can list a product twice.

## 2. Read

Two readers exist; both produce the same `ParsedReceipt` (store, date, total and lines).

### Basic reader (default)

Google ML Kit text recognition (Latin script) runs on the device. Before recognition each photo is
preprocessed (upright, scaled to a readable glyph height, contrast-boosted). The text is passed to
`ReceiptParser`, a pure-Dart heuristic parser that:

* ignores summary rows (totals, payment, tax, change),
* reads invoice-style receipts printed as article-code records,
* extracts quantities (`x2`, `2x`, a leading count) and pack sizes (`500g`, `0.75L`, `33cl`),
* finds the printed total by choosing the candidate the items add up to,
* matches descriptions to your items by fuzzy similarity (accent-insensitive, prefix-tolerant) and by
  learned aliases,
* recognises the built-in supermarkets by name.

On iOS the ML Kit model files are bundled in `ios/Runner/LatinOCRResources.bundle` (see
[Development](development.md#ios-ml-kit-resources)).

### Optional on-device vision model

`LocalReceiptReader` reads receipts with a Gemma vision model running through LiteRT-LM. Each photo is cut
into overlapping, roughly square sections (a whole long receipt is too small for a vision encoder), the
model returns structured JSON for each section, and the rows are merged and de-duplicated. It runs on the
CPU because the GPU path can miscopy digits.

`ModelPlanner` picks the best model the phone can hold:

| Model | Minimum RAM |
| --- | --- |
| Gemma 4 E4B | about 6.8 GB |
| Gemma 4 E2B | about 4.3 GB |

Smaller vision models are left out on purpose: they invent prices, which is worse than plain OCR. The
runtime needs Android 11 (API 30) with a 64-bit ARM CPU, or iOS. Devices below the thresholds, or whose RAM
cannot be determined, use the basic reader.

> **Status:** the model reader, installer and planner are implemented and tested, but the app does not
> enable them by default. `ReceiptOcrService` takes a `useLocalModel` flag that is `false` in the app's
> provider, and there is no settings screen to download a model yet. Reading takes minutes per receipt,
> which is why it is an explicit opt-in.

When enabled and installed, the model's result is checked (below); if it fails, the basic reader runs and the
receipt carries a notice saying so.

## 3. Check

`ReceiptCheck` compares the sum of the read lines with the printed total:

| Result | Meaning |
| --- | --- |
| verified | Lines add up to the total within the larger of 1.5 % or €0.50, and no line exceeds the total |
| unverified | No total was read, so the lines cannot be checked; review them carefully |
| mismatch | Lines contradict the total, or none were found |

When the vision model is used, a *verified* result is returned as is, an *unverified* one is kept with a
notice, and a *mismatch* falls back to the basic reader with a notice. The review screen shows each line's
quantity × unit price = total, so errors are visible.

## 4. Review

Edit any line, check the store and date, then confirm. Confirming:

1. records a purchase log,
2. creates FIFO stock batches for each line,
3. records price observations for the store,
4. saves `receipt_aliases` so the same abbreviation matches next time.

## Privacy

Receipt photos carry personal data (name, tax number, purchases). `PhotoCleanup` deletes the photos the app
or the image picker copied into temporary storage once a scan is done. A file anywhere else, such as the
original in your gallery, is never touched. Reading happens entirely on the device.
