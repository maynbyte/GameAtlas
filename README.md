# Rise Field Guide 1.0

Rise Field Guide is an unofficial, English-language offline Android guide for Monster Hunter Rise with Sunbreak. No server, account, analytics or runtime download is needed. Games, online services, subscriptions and DLC are separate from this guide.

## Installation

Use Android 8 or later with an up-to-date Android System WebView. Open RiseFieldGuide.apk, then select Install. Clearing storage or uninstalling deletes local records. There is no cloud backup or connection to console saves.

## Monster Hunter Rise

Open Quests and use Game to restrict the board to Rise or Sunbreak. Choose a quest family, tier or type. The Milestones filter shows selected progression fights. The Guides section covers the Village and Hub routes. The weapon introductions are in Guides under Weapons.

Select a target to see hitzones and drop tables. Use the rank tabs to compare materials. Selecting an item opens its sources, potential gathering points where available, recipes and equipment uses. Plots are relative diagrams, so use the in-game map for terrain and paths. A quest entry can have multiple starting areas and conditional later arrivals.

The bundled data includes 701 fixed quest entries with rank and locale variants, 85 requests, 1,764 named items, 112 monsters plus the Toadversary, 13 locales and 29 articles. Fixed quest instructions combine objective-specific routines, spawn data, attack priorities and monster tactics. The game determines exact unlock conditions, reward slots and event availability. Random investigations and rotating Rampages have strategy guides instead of an entry for every possible roll. Item coverage varies by source, particularly room decor and exceptional event materials. The weapon section is a starter guide for each weapon type.

## Source layout

- AndroidManifest.xml and src/MainActivity.java implement the Android host. The allowlisted assets load from a local WebView origin. The manifest requests no permissions.
- assets/index.html loads the guide. assets/data.js and guide.js hold the Rise index and articles. assets/app.js and style.css implement Rise reading, search and progress in hunter storage.
- res/drawable/emblem.png is the launcher icon. assets/sky.webp is the hero banner packaged locally.

## Build locally

Use a Linux shell with JDK 17 or newer, Android SDK platform 35, build tools 35 and zip. Use your own signing key. Set BT to the absolute build tools directory, ANDROID_JAR to the platform android.jar, SIGN_KEY to the absolute path of your keystore and KEY_PASS to its password via the environment. Run bash build.sh. ECJ is an optional path to the Eclipse compiler jar in place of javac.

The distributed APK signing key is private and excluded. A build signed with your own key cannot replace an installed copy signed with a different key. To test a separately signed build alongside the original, change the manifest package and give the activity its full original Java class name. Preserve the same package ID and signing key for your own future updates.

## Rise references

- [MHRice quest index](https://mhrise.mhrice.info/quest.html) and [requests](https://mhrise.mhrice.info/villager_request.html)
- [MHRice monsters](https://mhrise.mhrice.info/monster.html), [items](https://mhrise.mhrice.info/item.html), [maps](https://mhrise.mhrice.info/map.html) and [crafting](https://mhrise.mhrice.info/misc/mix.html)
- [Capcom quest types](https://game.capcom.com/manual/MHRISE/en/steam/page/6/3) and [Palicoes](https://game.capcom.com/manual/Multi-Platform/en/windows/page/12/2)
- [High Ground Gaming Palico move reference](https://www.highgroundgaming.com/mhr-palico-guide/)

Names and trademarks belong to their respective owners, including Capcom. This is an independent fan guide. Use the in-game counter and Hunter’s Notes for your platform and save. The archive includes a complete buildable snapshot and requires no data download.

## UI checks

Run python3 verify.py with the Python Playwright package and its Chromium browser installed. Set CHROME if you prefer another Chromium binary. The script disables network access, walks every entry, tests a quest and a gathering plot, checks a Palico unlock and a recipe, and checks local persistence after a reload.
