# Game Atlas 3.8

Game Atlas is an unofficial, English-language offline Android guide. It covers Monster Hunter Rise with Sunbreak, Pokémon on Nintendo Switch and The Legend of Zelda. The included collections work offline. Optional packs use GitHub Releases. Games, online services, subscriptions and DLC are separate from this guide.

## Installation and updates

Game Atlas uses Flutter 3.35.7, Dart, Material 3 and an Android Java bridge to SQLite. It supports Android 8 or newer. The app reads bundled JSON and WebP files and requests network state and Internet access for optional downloads.

To keep existing records, install a higher build signed with the original key over Rise Field Guide 1.0 or Game Atlas 2.0. Keep Android System WebView enabled during that first launch. An upgrade with no SQLite snapshot reads the old localStorage keys at the original local origin, converts them and saves one SQLite record. The importer leaves the old keys intact. Once SQLite is populated the app reads only that snapshot. Clean installations skip the old origin. If reading or writing fails at startup, fix the reported issue and retry. Do not clear app storage or uninstall to resolve a signature mismatch. Both actions erase local progress.

Use the library search for a game, Pokémon, chapter title, Rise quest, item or monster. In Pokémon, select a game to see its walkthrough. From the Pokédex, choose an edition and then a region for encounter leads. Search by species name, national number or area. Each game and the independent national list track catches separately. A bookmark saves a reference without completing it. The phone's Back button returns to the previous screen.

## Pokémon coverage

- 12 adventure guides and 246 chapter entries across paired editions. Paired games share story sections with version-specific changes and independent progress.
- Sword and Shield, Brilliant Diamond and Shining Pearl, Let's Go Pikachu and Eevee, FireRed and LeafGreen, Scarlet and Violet, Legends Arceus and Legends Z-A. Includes selected postgame and DLC routes.
- 122 Arceus requests and 203 Z-A side mission records. These are checklists with available unlock, place or reward details. Only selected entries have extra solution tips.
- 10 quick guides for spin-offs and companion apps, and 6 Nintendo Classics guides. These are starting strategies. The collection focuses on original Switch titles and does not claim to cover every release, optional activity, event or downloadable feature.
- 1,025 national species with regional indices, stats, types, evolution families, encounter leads, and level and machine moves where indexed. National numbers are used throughout. Selection of a form changes its profile, while location leads and catch tracking apply to the species. Forms, stats, abilities and evolution branches can span multiple games. Location information may include the other edition, a trade, transfer, limited event or evolution. Check game-specific requirements before planning a transfer.
- Type matchups exclude battle modifiers and abilities. Opponents may vary with starter and version. The route is one suggested order. The guide is a personal reference snapshot and has not been validated through individual playthroughs of every game.

## Offline Pokédex artwork

Each species has a thumbnail and a larger profile illustration. The selected form changes the artwork. The standard illustration is labeled for Koraidon’s Limited and Swimming Builds and Miraidon’s Low Power and Aquatic Modes because the source has no matching pictures for these four forms. Catch progress stays linked to the species and edition.

The build uses [PokéAPI’s official artwork collection](https://github.com/PokeAPI/sprites/tree/98a4cf94388cbe17071e060640be8a217a1c7a93/sprites/pokemon/other/official-artwork), the same source used by the API’s `sprites.other["official-artwork"].front_default` field. A single checkout supplies illustrations for 1,025 species and 322 alternate forms. The app reuses one 224-pixel WebP across all editions and views. A local conversion measured 9.93 MB of images from 175.43 MB of PNGs. Exact sizes depend on the encoder. No requests, accounts or cache management are needed on the phone.

Pokémon artwork © The Pokémon Company. See the [upstream image notice](https://github.com/PokeAPI/sprites/blob/98a4cf94388cbe17071e060640be8a217a1c7a93/LICENCE.txt). Game Atlas is an independent guide.

## Pokémon references

- [PokéAPI factual tables](https://github.com/PokeAPI/pokeapi/tree/master/data/v2/csv) for species, regional indices, stats, moves, types and evolution data
- [Serebii](https://www.serebii.net/) for regional availability, battle teams, missions and encounter details
- [Pokémon Database](https://pokemondb.net/) for encounter locations
- [Nintendo Life](https://www.nintendolife.com/guides) for route references

Names and trademarks belong to their respective owners, including Nintendo, Game Freak, Creatures, The Pokémon Company and Capcom. This is an independent fan guide.

## Monster Hunter Rise

Open Quests and use Game to restrict the board to Rise or Sunbreak. Choose a quest family, tier or type. The Milestones filter shows selected progression fights. The Guides section covers the Village and Hub routes. The weapon introductions are in Guides under Weapons.

Select a target to see hitzones and drop tables. Use the rank tabs to compare materials. Selecting an item opens its sources, potential gathering points where available, recipes and equipment uses. Plots are relative diagrams, so use the in-game map for terrain and paths. A quest entry can have multiple starting areas and conditional later arrivals.

The bundled data includes 701 fixed quest entries with rank and locale variants, 85 requests, 1,764 named items, 112 monsters plus the Toadversary, 13 locales and 29 articles. Fixed quest instructions combine objective-specific routines, spawn data, attack priorities and monster tactics. The game determines exact unlock conditions, reward slots and event availability. Random investigations and rotating Rampages have strategy guides instead of an entry for every possible roll. Item coverage varies by source, particularly room decor and exceptional event materials. The weapon section is a starter guide for each weapon type.

## Source layout

- `lib/main.dart` opens the library, handles navigation and connects to Android. `lib/atlas.dart` builds search and reverse indexes, calculates type matchups and migrates saved records.
- `lib/library.dart`, `lib/pokemon.dart` and `lib/rise.dart` render the collections with Flutter widgets.
- `assets/games.json` contains edition-specific chapters, teams and tasks. `assets/dex.json` contains species, moves, regions and type tables. `assets/places.json` holds encounter leads. `assets/rise.json` includes the field guide and walkthrough steps. These are the editable source catalogs, converted from revision `751c3c1`. Preserve game and entry IDs. Append new chapters and tasks, or migrate saved indices when changing their order.
- `android/app/src/main/java/ph/kamurafield/guide/MainActivity.java` implements the local storage channel and one-time legacy import. No guides run in WebView.

## Build and test

Use Flutter 3.35.7, Java 21, Android SDK platform 35, build tools 35.0.0, NDK 27.0.12077973 and CMake 3.22.1. The first build also needs Bash, Git with sparse checkout, jq, ImageMagick with WebP support and a network connection. On Ubuntu or WSL install the tools with `sudo apt install git jq imagemagick`. Run the artwork step from the repository root once after cloning or when the catalog or conversion script changes. Generated WebPs are ignored by Git. GitHub Actions prepares and caches them automatically.

For offline regeneration, set `POKEAPI_SPRITES_DIR` to an absolute path to an existing clean PokéAPI sprites checkout with the pinned commit and the official artwork directory present. The test suite checks the asset manifest, decodes every illustration and enforces a 12 MiB artwork budget.

```sh
python3 tool/data.py
python3 tool/field.py
python3 tool/forge.py
bash tool/prepare_artwork.sh
python3 tool/packs.py
flutter pub get
dart analyze lib test
flutter test --no-pub
flutter build apk --release --no-pub
```

The output is `build/app/outputs/flutter-apk/app-release.apk`. A local build without production credentials uses a debug certificate. Test it on a separate device or emulator. The application ID remains `ph.kamurafield.guide`. An update requires the original signing key and a higher build number. Use `--build-number` if necessary.

GitHub Actions runs checks and uploads a preview GameAtlas.apk on pull requests, version branches and pushes to main. Release tags beginning with v require repository secrets `ATLAS_KEYSTORE_BASE64`, `ATLAS_STORE_PASSWORD`, `ATLAS_KEY_PASSWORD` and `ATLAS_ALIAS`. For a local signed build use the same password and alias environment variables and set `ATLAS_KEYSTORE` to the absolute keystore path. Keep signing credentials outside the repository.

## Rise references

- [MHRice quest index](https://mhrise.mhrice.info/quest.html) and [requests](https://mhrise.mhrice.info/villager_request.html)
- [MHRice monsters](https://mhrise.mhrice.info/monster.html), [items](https://mhrise.mhrice.info/item.html), [maps](https://mhrise.mhrice.info/map.html) and [crafting](https://mhrise.mhrice.info/misc/mix.html)
- [Capcom quest types](https://game.capcom.com/manual/MHRISE/en/steam/page/6/3) and [Palicoes](https://game.capcom.com/manual/Multi-Platform/en/windows/page/12/2)
- [High Ground Gaming Palico move reference](https://www.highgroundgaming.com/mhr-palico-guide/)

Use the in-game counter and Hunter’s Notes for your platform and save. The installed app includes the guides and artwork for offline use.

## Upgrade smoke test

On an emulator, sign both versions with the same test key. In 2.0 bookmark a Rise item, clear a quest, catch a species in Sword and complete an Arceus request. Install 3.0 over it without uninstalling. In airplane mode verify those entries and check that Shield and the national catch list remain independent. Undo a completion and restart. The undone entry should stay unchecked. Repeat on a fresh installation to check the empty state. Automated tests cover the data conversion and mocked channel, while the device test exercises Android WebView and SQLite together.

### Reproducible data preparation

Run `python3 tool/data.py` before building. It checks the four core datasets,
records content versions and caches the pinned PokéAPI input. Set
`ATLAS_REFRESH=1` to revalidate downloads. Invalid responses leave the last
validated cache intact. The offline artwork script deduplicates Pokémon IDs
before WebP conversion. User records remain in the separate SQLite database.
Run `python3 -m unittest discover -s tool` for cache failure tests.

Run `python3 tool/field.py` to build the national Pokémon reference. Re-run
the artwork script for shiny previews. The team builder compares up to six
standard species and stores the selection locally. Existing edition-specific
evolution and type charts are still available.

Run `python3 tool/forge.py` to extract the Rise and Sunbreak smithy from
[MHRice](https://mhrise.mhrice.info/about.html). Upgrade paths show direct
neighbors. A wishlist counts one selected recipe per piece. Inventory counts
are manual. The armor planner sums base values and raw skill points without
upgrades, decorations, charms, or in-game set restrictions.

Run `python3 tool/packs.py` after the data and artwork scripts and before
testing. Tag builds publish the catalog and versioned packs alongside the APK.
The wiki manager reads the latest GitHub release on request. Until the first
compatible release, the catalog will be unavailable. Standard Pokémon art
remains bundled. Shiny previews are an optional pack. Downloads are foreground
only. Interrupted downloads use HTTP ranges when supported. File length and
SHA-256 are checked before atomic replacement.

### Hyrule field guide

The [Hyrule Compendium V3 API](https://github.com/gadhagod/Hyrule-Compendium-API)
supplies searchable facts. [ZeldaMods](https://objmap.zeldamods.org/) supplies
map positions and shrine names. Map markers show approximate locations on a
coordinate grid, not terrain or travel routes. The story route, selected side
activities and Great Plateau puzzle hints are original notes. There is no
claim of a solution for every shrine. The offline compendium omits artwork and
verbatim game descriptions. View image online requests one image from the
Hyrule API on demand and respects the wiki manager’s Wi-Fi setting. Branch builds include the small data preview for
testing. Tagged builds offer it separately in the wiki manager. All keys are
scoped by title and survive pack removal.

Tears of the Kingdom uses the explicit `game=totk` query and the
[ZeldaMods TotK data](https://github.com/zeldamods/objmap-totk). The map links
surface shrines with Lightroots and indexes device dispensers. Korok markers
count puzzle sites, not the number of seeds awarded. The Fuse estimate is a
simple sum. Special effects are excluded.

### Profiles and backups

Use the profile icon on the library to switch players, check completion,
change theme or export the active profile to a JSON file. The Android document
picker controls where backups are stored. Exports include personal notes in
plain text. Import adds a separate player. Downloads and display preferences
are shared across players. The existing v1 save record remains readable.
Use the menu on a guide entry to favorite it or write a note. The Saved tab
includes both. Search now covers notes, equipment and Pokémon reference names.

The hunting plan totals zenny for the selected recipes, excluding earlier
upgrade steps. Calculations follow the MHRice weapon, armor, decoration and
buddy equipment tables. The national reference includes short supplemental
notes for the five [Torque moves](https://bulbapedia.bulbagarden.net/wiki/Move_variants),
[Honey](https://bulbapedia.bulbagarden.net/wiki/Honey_Tree) and
[Strange Ball](https://bulbapedia.bulbagarden.net/wiki/Strange_Ball).
