# Game Atlas 2.0

Game Atlas is an unofficial, English-language offline Android guide. It contains two collections, Monster Hunter Rise with Sunbreak and Pokémon on Nintendo Switch. No server, account, analytics or runtime download is needed. Games, online services, subscriptions and DLC are separate from this guide.

## Installation and updates

Use Android 8 or later with an up-to-date Android System WebView. Open GameAtlas.apk, then select Install or Update. Release 2 uses the same package ID, certificate, local WebView origin and hunter storage format as Rise Field Guide 1.0. Install over the previous version to retain its progress. Clearing storage or uninstalling deletes local records. There is no cloud backup or connection to console saves.

Use the library search for a game, Pokémon, chapter title, Rise quest, item or monster. In Pokémon, select a game to see its walkthrough. From the Pokédex, choose an edition and then a region for encounter leads. Search by species name, national number or area. Each game and the independent national list track catches separately. A bookmark saves a reference without completing it. The phone's Back button returns to the previous screen.

## Pokémon coverage

- 12 adventure guides and 246 chapter entries across paired editions. Paired games share story sections with version-specific changes and independent progress.
- Sword and Shield, Brilliant Diamond and Shining Pearl, Let's Go Pikachu and Eevee, FireRed and LeafGreen, Scarlet and Violet, Legends Arceus and Legends Z-A. Includes selected postgame and DLC routes.
- 122 Arceus requests and 203 Z-A side mission records. These are checklists with available unlock, place or reward details. Only selected entries have extra solution tips.
- 10 quick guides for spin-offs and companion apps, and 6 Nintendo Classics guides. These are starting strategies. The collection focuses on original Switch titles and does not claim to cover every release, optional activity, event or downloadable feature.
- 1,025 national species with regional indices, stats, types, evolution families, encounter leads, and level and machine moves where indexed. National numbers are used throughout. Selection of a form changes its profile, while location leads and catch tracking apply to the species. Forms, stats, abilities and evolution branches can span multiple games. Location information may include the other edition, a trade, transfer, limited event or evolution. Check game-specific requirements before planning a transfer.
- Type matchups exclude battle modifiers and abilities. Opponents may vary with starter and version. The route is one suggested order. The guide is a personal reference snapshot and has not been validated through individual playthroughs of every game.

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

- AndroidManifest.xml and src/MainActivity.java implement the Android host. The allowlisted assets load from a local WebView origin. The manifest requests no permissions.
- assets/index.html loads both collections. assets/atlas.js and atlas.css implement the library, Pokémon reader, Pokédex and progress. Storage uses atlas2 for the new library and hunter for Rise.
- assets/journeys.js defines game IDs, title metadata, chapter routes and version substitutions. Use a stable ID and preserve the order of existing chapters and side entries to keep saved references valid. Add entries at the end or migrate stored indices when reordering.
- assets/dex.js, places.js and side.js are the bundled factual tables. assets/data.js and guide.js hold the Rise index and articles. assets/app.js and style.css implement Rise reading and search.
- res/drawable/compass.xml is the launcher icon. The two illustrated shelf banners are packaged locally.

## Build locally

Use a Linux shell with JDK 17 or newer, Android SDK platform 35, build tools 35 and zip. Use your own signing key. Set BT to the absolute build tools directory, ANDROID_JAR to the platform android.jar, SIGN_KEY to the absolute path of your keystore and KEY_PASS to its password via the environment. Run bash build.sh. ECJ is an optional path to the Eclipse compiler jar in place of javac.

The distributed APK signing key is private and excluded. A build signed with your own key cannot replace an installed copy signed with a different key. To test a separately signed build alongside the original, change the manifest package and give the activity its full original Java class name. Preserve the same package ID and signing key for your own future updates.

## Rise references

- [MHRice quest index](https://mhrise.mhrice.info/quest.html) and [requests](https://mhrise.mhrice.info/villager_request.html)
- [MHRice monsters](https://mhrise.mhrice.info/monster.html), [items](https://mhrise.mhrice.info/item.html), [maps](https://mhrise.mhrice.info/map.html) and [crafting](https://mhrise.mhrice.info/misc/mix.html)
- [Capcom quest types](https://game.capcom.com/manual/MHRISE/en/steam/page/6/3) and [Palicoes](https://game.capcom.com/manual/Multi-Platform/en/windows/page/12/2)
- [High Ground Gaming Palico move reference](https://www.highgroundgaming.com/mhr-palico-guide/)

Use the in-game counter and Hunter’s Notes for your platform and save. The archive includes a complete buildable snapshot and requires no data download.

## UI checks

Run python3 verify.py with the Python Playwright package and its Chromium browser installed. Set CHROME if you prefer another Chromium binary. The script disables network access, walks every entry, tests a quest and a gathering plot, checks a Palico unlock and a recipe, and checks local persistence after a reload.

The offline verification also checks Pokémon pages, narrow layouts, filters, type effectiveness, switching games, separate caught lists, and saved chapters and objectives. Rendering tests cover program behavior and data integrity. They do not establish in-game accuracy.
