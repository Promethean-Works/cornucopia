# Online recipes (Tiny Plates)

Cornucopia can search [Tiny Plates](https://www.tinyplates.dev), a recipe API, show how much of each result
your pantry already covers, and import a recipe as one of your own. It is **off until you add your own
API key** in Settings; without a key the app sends nothing to Tiny Plates.

## What leaves the device

| Sent to `api.tinyplates.dev` | When |
| --- | --- |
| Your API key, as `Authorization: Bearer …` | every request |
| Your search words, and allergens you chose to leave out | when you search |
| A recipe id (plus servings or units, if asked for) | when a recipe is not already cached |
| Nothing but the key | **Test connection** (one request to `/vocabularies`) |

Nothing about your pantry, prices or ledger is sent. Matching recipes against the pantry happens on the
device.

## Setting it up

1. Create a free account and key at [tinyplates.dev](https://www.tinyplates.dev/sign-up). Keys start
   with `rd_`.
2. In **Settings → Online recipes**, tap **Add Tiny Plates API key** and paste it.
3. Tap **Test connection**.

The key is kept in the platform's secure storage (Android Keystore, iOS Keychain), not in the database,
so it is not in backups or exports. On Android, restoring the app from a Google backup can leave a key
that no longer decrypts; it is then cleared and you add it again. **Remove key** turns the feature off;
recipes you imported stay.

## Searching and importing

On **Recipes → Online**, type a search and press the search key. Searches run only on submit, because
each one can use a request. The allergen button leaves out recipes containing the allergens you pick.

Each result shows its **pantry match**: the share of its required (not optional) ingredients that match a
pantry item with stock. A Tiny Plates ingredient matches an item with the same name ignoring case, or
failing that the most similar name (string similarity above 0.75). Amounts are not compared, because
recipe units (cups, spoons) rarely match how items are stocked.

Allergens a recipe is known to contain are listed with it, together with the disclaimer Tiny Plates
returns. Allergen data can be incomplete: always check labels.

**Import to my recipes** creates a local recipe with the title, servings, total time and steps, and a last
step naming the source page. For each required ingredient it:

* uses the pantry item that matches it, or
* creates a new item with no stock, a product type of the same name, a base unit from the recipe's unit
  and a guessed pantry section (meat, fish and dairy in the fridge, anything else in the pantry).

Amounts are converted to the item's base unit: `kg`, `g`, `mg`, `oz` and `lb` to grams; `l`, `dl`, `cl`,
`ml`, `tsp` (5 ml), `tbsp` (15 ml), `cup` (240 ml), `fl oz`, `pint` and `quart` to millilitres. A value
with no unit, or a unit with no fixed size (clove, pinch, can), is a count of pieces. When an amount
cannot be converted to the matched item's unit (cups of flour for an item tracked in grams), the import
says so; check that ingredient in the recipe.

Recipe images are not shown or imported: Tiny Plates says showing them needs each publisher's permission.

## Quota, caching and limits

The free plan allows 50 requests a day and 300 a week, per account across all your keys and devices.
Tiny Plates has no API for remaining quota, so Settings shows the requests **this device** sent today
(days are UTC, as on Tiny Plates); your exact use is at
[tinyplates.dev/console/usage](https://www.tinyplates.dev/console/usage).

To save requests, responses are cached in the `tiny_plates_cache` table (see [Data model](data-model.md)):

* a search is one request, kept for a day;
* every search result is also cached as a recipe for 14 days, so opening or importing it is free.

When Tiny Plates answers `429` (`minute_limit_reached`, `daily_limit_reached` or
`weekly_limit_reached`), the app sends nothing more until its `Retry-After` time has passed, and Settings
shows which limit applies and until when. A refused key (`401`) is reported as such.

## Code

| Where | What |
| --- | --- |
| `lib/features/recipes/domain/tiny_plates_models.dart` | the recipe object, as documented at tinyplates.dev/docs/recipe-object |
| `lib/features/recipes/data/tiny_plates_service.dart` | HTTP client, cache, error codes |
| `lib/features/recipes/data/tiny_plates_usage.dart` | key storage, request count, limit block |
| `lib/features/recipes/data/tiny_plates_repository.dart` | pantry match, unit conversion, import |
| `lib/features/recipes/presentation/online_recipes_tab.dart` | the Online tab |
| `lib/features/settings/presentation/tiny_plates_settings.dart` | the Settings section |

Tests: `test/tiny_plates_service_test.dart`, `test/tiny_plates_repository_test.dart` and
`test/tiny_plates_screens_test.dart`. None of them uses the network.
