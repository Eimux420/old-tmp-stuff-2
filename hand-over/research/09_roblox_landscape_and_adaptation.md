# 09 — Similar games and how My Summer Car / My Winter Car fit Roblox (researcher #9)

**Last checked:** 20 December 2026. Every "current" number below was read on that date unless another date is given.

**How the data was gathered, and where it is weak**
- **Roblox games.** Live figures (visits, players online, favourites, created date, server size, votes, game passes, developer products) come from Roblox's public JSON APIs, read at about 13:35 UTC. Votes are converted to a like % (up ÷ (up + down)).
- **Roblox peaks.** Peak player counts mostly come from RoWatcher, which only shows the highest count it saw in the last 400 days and says its coverage may be incomplete. RoMonitor Stats could not be read: its pages need JavaScript.
- **PC games.** Figures come from Steam store pages (English-language review counts), Steamcharts (player counts) and SteamSpy (owner ranges, which are estimates). SteamDB, Gamalytic and VG Insights blocked automated access.
- **Engine facts.** These come from the Roblox Creator Hub docs (most pages last updated 18 Dec 2026) and Roblox DevForum announcements. The Roblox Studio MCP tools could not be used because no Studio instance was connected, so the docs were read directly.
- **YouTube.** Coverage is thin. The shared web-search quota ran out partway through, and video pages could not be read.
- **Labels.**
  - [community] marks a wiki, forum, Reddit, fan tracker or user review.
  - [snippet] marks a figure seen only in a search-result excerpt.
  - [derived] marks my own arithmetic on sourced numbers.
- **Related notes in this folder:** MSC/MWC mechanics are covered in detail in notes 01–08 (for example 02 on survival, 03 on the car build, 08 on MWC systems). Here they are only referenced where needed to judge fit.

---

## 1. Which Roblox games already occupy the MSC/MWC space, how are they doing, and why did they rise or fall?

### Takeaway
On Roblox, the My Summer Car fantasy only works at scale when it is turned into a **co-op road trip**: a crew of up to 4 in one vehicle, a destination, looting and selling, monsters, and repairs.
- **A Dusty Trip** (Feb 2024) proved this, with 2.69B visits. **Dead Rails** (Jan 2025) took it to 1M concurrent players. A new wave in Nov–Dec 2026 is reaching 30K–146K concurrent within weeks.
- **Faithful My Summer Car recreations on Roblox stay tiny.** They are single-player or outdated, with a 400-day peak of 288 players or fewer and 65–72% ratings.

### Cited Findings

#### 1a. A Dusty Trip: the reference hit
- **Identity.** The game is "a dusty trip [🎄XMAS]" (the title tag changes with each update). Place 16389395869, universe 5650396773. It was created **16 Feb 2024**, is in the Adventure genre, holds **25 players per server**, and was last updated 19 Dec 2026. — [Roblox API](https://games.roblox.com/v1/games?universeIds=5650396773)
- **Owner.** The verified group "Jandel's Road Trip" (7,659,564 members), owned by the user **jandel**. — [groups API](https://groups.roblox.com/v1/groups/33097934)
  - The group's name history lists a former name, "FearFrontier Studios", in a record dated 25 Mar 2024. That hints at a rebrand or ownership change about five weeks after launch, but the original developer is unconfirmed. — [name history](https://groups.roblox.com/v1/groups/33097934/name-history)
  - jandel later co-bought a share of Grow a Garden (April 2025). — [Gamepressure](https://www.gamepressure.com/newsroom/did-jandel-sell-grow-a-garden-heres-the-story-so-far/z186ab)
- **Totals as of 20 Dec 2026:**
  - **2,685,705,308 visits** and 2,434,512 favourites.
  - Votes: 2,048,346 up and 227,475 down, so **90.0% liked**. — [API](https://games.roblox.com/v1/games?universeIds=5650396773), [votes](https://games.roblox.com/v1/games/votes?universeIds=5650396773)
  - **17,090 playing** at about 13:34 UTC; a re-read later that day showed 16,866.
  - RoWatcher: a 7-day average of 12.9K, a 30-day average of 12.6K, and −5.0% over 30 days. — [RoWatcher](https://rowatcher.com/games/5650396773/a-dusty-trip/dying)
- **The all-time peak is disputed.**

  | Peak figure | Source |
  |---|---|
  | About 573K after the May 2024 "Plains" expansion, which overloaded servers | fan wiki timeline [community, snippet; page blocked] — [Fandom](https://adusty-trip.fandom.com/wiki/Timeline) |
  | Over 500K | Namu Wiki [community, snippet] — [Namu](https://en.namu.wiki/w/A%20Dusty%20Trip) |
  | 58K, July 2024 | RoWatcher "BIOME" page [snippet] — [RoWatcher](https://rowatcher.com/games/5650396773/a-dusty-trip-biome) |
  | 50.4K, Dec 2024, described as the highest in available records | RoWatcher — [RoWatcher](https://rowatcher.com/games/5650396773/a-dusty-trip-gamemode) |
  | 38K on 28 Dec 2025 (400-day window) | RoWatcher — [RoWatcher](https://rowatcher.com/games/5650396773/a-dusty-trip/dying) |

  Point-in-time readings:
  - About 22,000 playing and about 880M visits on 3 Aug 2024 [community]. — [Steam forum](https://steamcommunity.com/app/1017180/discussions/0/4513254889540767921/)
  - 1.4B+ visits in early 2025. — [GameAnalytics](https://www.gameanalytics.com/blog/dead-rails-and-the-hit-makers-formula)
- **Players in 2026, by month (average / monthly peak)** — [Bloxodes](https://bloxodes.com/stats/games/a-dusty-trip-5650396773):

  | Month | Average | Peak |
  |---|---|---|
  | Jan 2026 | 13.2K | — |
  | Apr 2026 | 7.2K | — |
  | Jun 2026 | 16.1K | 26.5K |
  | Aug 2026 | 15.0K | 29K |
  | Oct 2026 | 10.0K | 21.5K |
  | Nov 2026 | 13.2K | 28.8K |

  Summer holidays and seasonal updates lift the numbers.
- **How the update cycle works.** Each update renames the game with a bracketed tag, for example [BIKE], [QUEST], [CARS], [GAMEMODE], [HALLOWEEN], [ROCKET], [PLANE], [BIOME], [SHOP], [OIL], [FISHING], [BUNKER], [WOLF], [HARDCORE] and [XMAS]. — [RoWatcher variant pages](https://rowatcher.com/games/5650396773/a-dusty-trip-hardcore), [API](https://games.roblox.com/v1/games?universeIds=5650396773)
- **Plains update.** Update 1.9 moved play beyond the desert, with a "Plains/Grasslands" map and a helicopter [snippet]. — [Sportskeeda](https://www.sportskeeda.com/roblox-news/news-a-dusty-trip-update-1-9-helicopter-new-map)
- **Monetization** (read 20 Dec 2026):
  - **39 game passes**, 36 of them priced from **99 to 699 Robux**. — [passes API](https://apis.roblox.com/game-passes/v1/universes/5650396773/game-passes?passView=Full&pageSize=100)
    - Weapons: Minigun 599, Railgun 499, Nuke Launcher 599, Orbital Cannon 599, Gravity Gun 599.
    - Vehicles: Trailhawk 699, Flame Truck 699, Quad Bike 699, SUV 599, Classic Bus 450, Hoverboard 599.
    - Utility: Car Radio 129, 8-slot backpack 499, 10-slot backpack 679, sprint 99, extra health 150, and "big stomach" (slower hunger) 149.
  - **200 developer products** (196 on sale). — [dev products API](https://apis.roblox.com/developer-products/v2/universes/5650396773/developerproducts?limit=50)
    - Bottle Caps currency: 150 for 37 Robux, 1,200 for 225, 2,500 for 450.
    - Car, crate and seasonal "spins" at 25–749 Robux.
    - "Skips" in bundles of 1–29, costing 30–849 Robux.
    - Donations of 25–1,000 Robux.
- **Why it rose.** Press describe it as Roblox's version of the PC game *The Long Drive*. — [TheGamer](https://www.thegamer.com/roblox-a-dusty-trip-beginner-tips-tricks/)
  - Its formula of a moving base, a desert road trip and scavenging fuel and parts was later named as the template Dead Rails reskinned. — [GameAnalytics](https://www.gameanalytics.com/blog/dead-rails-and-the-hit-makers-formula)
- **What players complain about** [community]. Players of The Long Drive complained it copied their game without credit, that it is frustrating, and that it is pay-to-win. — [Steam forum, 3 Aug 2024](https://steamcommunity.com/app/1017180/discussions/0/4513254889540767921/)
  - A fan wiki says a March 2024 update brought pay-to-win accusations [snippet]. — [Fandom](https://adusty-trip.fandom.com/wiki/Timeline)
  - The competitor "A Long Road" markets itself as "less p2w" than A Dusty Trip. — [API](https://games.roblox.com/v1/games?universeIds=10776816185,10777975337,10778675848,10773889063,10770526777,9167377564,7398552394,6413074235,5807622548,5884411410,10035184511)
- **No official sequel.** The owner group has only one public game. — [group games](https://games.roblox.com/v2/groups/33097934/games?accessFilter=Public&limit=50)

#### 1b. Dead Rails and the "journey survival" wave (2025–2026)
- **Dead Rails.**
  - Owner: RCM Games (5,258,040 members), owned by RiccoMiller. The group's earlier hits include The Night Shift Experience. — [group](https://groups.roblox.com/v1/groups/11867394)
  - Created **1 Jan 2025**. **6,729,710,175 visits**, 6,244,399 favourites, **92.5% liked**, 16 players per server, 37,247 playing (38,510 later that day). — [API](https://games.roblox.com/v1/games?universeIds=7018190066), [votes](https://games.roblox.com/v1/games/votes?universeIds=7018190066)
- **Peak: 1 million concurrent in March 2025, according to Roblox.** That took all available CPU capacity. — [Roblox newsroom, 24 Jun 2025](https://about.roblox.com/newsroom/2025/06/roblox-infrastructure-supporting-record-breaking-games)
  - The 400-day peak is only 79.3K (28 Nov 2025). Currently: a 7-day average of 33.3K and a 30-day average of 25K, up 20.5% for the holidays. — [RoWatcher](https://rowatcher.com/games/7018190066/dead-rails/dying)
- **Why it rose** — [GameAnalytics](https://www.gameanalytics.com/blog/dead-rails-and-the-hit-makers-formula):
  - It takes a familiar format (moving-base road-trip survival) and gives it a new skin: an 1899 Wild West zombie setting with turrets on the train. GameAnalytics calls this the "MAYA" principle (Most Advanced Yet Acceptable).
  - Roblox's official TikTok, Instagram and X accounts pushed it in late February 2025. The TikTok post drew 499K+ likes.
  - YouTubers covered it: a Flamingo video passed 2M views, and KreekCraft, Thinknoodles and Sketch also played it.
  - It then entered Roblox's Top Trending and Up-and-Coming lists.
- **Monetization is light and social** — [passes](https://apis.roblox.com/game-passes/v1/universes/7018190066/game-passes?passView=Full&pageSize=100), [dev products](https://apis.roblox.com/developer-products/v2/universes/7018190066/developerproducts?limit=50):
  - Only 4 passes: Tommy Gun 175, +5 Storage 95, Mauser C96 148, Sawed-Off Shotgun 148.
  - 25 developer products:
    - Bonds currency: 5 for 65 Robux, up to 200 for 565.
    - Revives: Self Revive 45, Revive Teammate Grave 67, Revive Team 200, Revive the Train 29.
    - Starter Pack 149 and XP boost 100.
    - Christmas bundles at 275–499.
- **Clones mostly failed** (Roblox API, 20 Dec 2026). — [API](https://games.roblox.com/v1/games?universeIds=7373989866,9732080947,7400570888,7690412163,7329298703,7275433302,7450400063,7177757939,7277414074)
  - Army Roads: 195.6M visits, 697 playing.
  - Rusty Rafts: 93.3M visits, 728 playing.
  - Dead Sands: 90.65M visits, 131 playing.
  - Dead Sewers 89.1M, Frost Rails 52.8M, Dead Roads 41.0M, Dead Planets 26.9M, Snowy Rails 9.7M visits.
- **New road-trip hits in Oct–Dec 2026** (API and RoWatcher, 20 Dec 2026) — [API](https://games.roblox.com/v1/games?universeIds=10776816185,10777975337,10778675848,10773889063,10770526777,9167377564,7398552394,6413074235,5807622548,5884411410,10035184511):

  | Game | Creator | Created | Visits | Peak (date) | Playing | Like % | Hook |
  |---|---|---|---|---|---|---|---|
  | Road to Area 51 | Road to Area 51 group | 15 Nov 2026 | 123.4M | **145.7K** (19 Dec) | 125,155 | 94.4% | Flatbed truck, 51 miles, up to 4 per truck, loot and sell, aliens, classes; 50 per server; VIP 399, Pro Pack 199, Backpack 79 — [RoWatcher](https://rowatcher.com/games/10776816185/road-to-area-51/dying), [passes](https://apis.roblox.com/game-passes/v1/universes/10776816185/game-passes?passView=Full&pageSize=100) |
  | Cross Country [Road Trip] | Albie's Arcade | 20 Nov 2026 | 27.6M | 30.6K (19 Dec) | 24,899 | 82.5% | Station wagon with up to 3 friends; gas, food, parts, patching the car, zombies; class passes 119–299; gun skins up to 3,999 — [RoWatcher](https://rowatcher.com/games/10777975337/cross-country/dying), [dev products](https://apis.roblox.com/developer-products/v2/universes/10777975337/developerproducts?limit=50) |
  | The Last Train [Anomaly] | TRAINWRECK COWBOYS | 23 Nov 2026 | 7.11M | 31K (20 Dec) | 30,915 | 73.9% | Train journey plus checking passengers' tickets |
  | Dead Road: RV Escape | ShadY_4761 | 30 Oct 2026 | 3.0M | 12.1K (19 Dec) | 11,320 | 94.8% | Fix an RV, 6 zones, up to 4 per RV |
  | 100 Miles Down the River | goin with the flow | 12 Oct 2026 | 86.2M | 91.4K (21 Nov) | 14,250 | 95.3% | Already fading: 7-day average 16.8K against a 30-day average of 34.6K |
  | 100 Days at Sea | Stranded Devs | 14 Nov 2025 | 488.1M | 81.2K (16 Jul 2026) | 18,455 | 97.0% | Boat survival |

#### 1c. The closest "assemble the car" games on Roblox
- **A desrt [SANDBOX]** — [API](https://games.roblox.com/v1/games?universeIds=5613066784,4068630918,5650396773,7018190066,7398552394), [passes](https://apis.roblox.com/game-passes/v1/universes/7398552394/game-passes?passView=Full&pageSize=100):
  - Made by DarkCodes studio. Created 18 Mar 2025. **313.9M visits**, 468,695 favourites, peak 37.5K on 22 Aug 2026, 13,936 playing, −38% over 30 days, 89.7% liked, 100 per server.
  - The design: you start in an old garage with a **disassembled car to fix**. There is fuel to find, a procedurally generated desert and zombies, and you can play solo or co-op. It credits *The Long Drive* as inspiration.
  - Monetization is light: 7 passes at 30–150 Robux (Slow Hunger 50, Screwdriver Pro 50) and save/build slots at 50–80.
- **A Long Road – BETA** — [API](https://games.roblox.com/v1/games?universeIds=10776816185,10777975337,10778675848,10773889063,10770526777,9167377564,7398552394,6413074235,5807622548,5884411410,10035184511):
  - Made by Hoii :P. Created 13 Aug 2024. 172.65M visits, peak 4.8K on 23 Nov 2025, 1,218 playing, 88.6% liked, 200 per server.
  - Credits A Dusty Trip, *The Long Drive* and **My Summer Car**. No priced passes, only donations.
- **RV Cooked? [ALPHA]:** 342.9M visits, peak 19.1K (Nov 2025), now 644 playing, −62.8% over 30 days.
- **Snow or winter variants have not caught on** (same API):
  - **a snowy trip:** created 18 Apr 2024; describes itself as inspired by A Dusty Trip. 71.6M visits, 102 playing, 400-day peak 1.1K, 13 passes at 79–599.
  - **A Winter trip:** created 14 Apr 2026; 8.38M visits, 78 playing, peak 1.8K. Its description says it was built solo with AI assistance.
  - **Frozen Trip:** created 9 Oct 2026; 467,688 visits, 5 playing.
- **Older entries:** "The Long Drive" on Roblox (by korazinas, Oct 2023, before A Dusty Trip) has 104.85M visits but only 44 playing and a peak of 296. — [API](https://games.roblox.com/v1/games?universeIds=1794056685,9084112733,7939389895,5876253586,5221411178)

#### 1d. Direct My Summer Car / My Winter Car recreations on Roblox

| Game | Creator | Created | Visits | Like % | Max server | Playing (20 Dec) | 400-day peak | Notes |
|---|---|---|---|---|---|---|---|---|
| [fix] My Summer Car [v2.0.4] | Group "My Summer Car [ROBLOX]" (owner "Fleetarii", 15,330 members) | 6 Feb 2024 | 17,856,700 | 72.4% (13,900/5,307) | **1** | 65–76 | 288 (11 Oct 2026) | Calls itself an unofficial solo fan project. No paid gameplay, apart from one 9,999-Robux joke pass. Warns it may be unstable and lag. Roblox genre: Simulation > Vehicle Sim |
| [MULTIPLAYER] My Summer Car | same group | 24 Feb 2024 | 6,601,692 | 72.5% | 10 | 34 | 167 | No passes |
| My Summer Car 🚙🌲 | Ademi Office (formerly "Saul's Office") | 1 Nov 2022 | 10,292,510 | 65.5% | **1** | 2 | 33 | Version 3.2 added a Fleetari catalogue, GT parts and a lean system. Credits Amistech. "Mods!" pass 40 Robux |
| [MULTIPLAYER] My Summer Car 🚙🌲 | Ademi Office | 14 Dec 2022 | 8,654,567 | 69.4% | 6 | 17 | 69 | Its own description calls it badly outdated |

Sources: [group](https://groups.roblox.com/v1/groups/32762636), [RoWatcher](https://rowatcher.com/games/5613066784/my-summer-car/dying), [passes](https://apis.roblox.com/game-passes/v1/universes/5613066784/game-passes?passView=Full&pageSize=100), [API](https://games.roblox.com/v1/games?universeIds=5613066784,4068630918,5650396773,7018190066,7398552394), [API](https://games.roblox.com/v1/games?universeIds=4068630918)

- **No Roblox game titled "My Winter Car"** turned up in Roblox search on 20 Dec 2026. A research assistant ran this check through Roblox's omni-search API but did not record the exact URL, so treat it as unverified.
- **None of these was taken down.** All four still exist under the My Summer Car name, and no takedown evidence was found (see §5).
- **Finnish-themed neighbours** — [API](https://games.roblox.com/v1/games?universeIds=6812555261,7713879228,9964200380,7936431133):
  - Carlife: Finland: 2.09M visits, peak 421, 238 playing, 76.8% liked.
  - Life Of Amis ("Finnish winter drift"): 1.85M visits, 47 playing.
  - Landets Vinter Spel: 634,770 visits.
  - Retro Mechanics (a 1970s Argentina restoration game): 1.38M visits, 15 playing.

#### 1e. Mechanic, garage and driving games: what Roblox car audiences respond to
- **Mechanic and garage sims** (peaks are RoWatcher's 400-day figures) — [API](https://games.roblox.com/v1/games?universeIds=10779609311,9979684281,9872734936,7673659635,9837325548,8214054500,10765718479,8719555347,10261267004):

  | Game | Created | Visits | Peak (date) | Playing | Like % | Passes |
  |---|---|---|---|---|---|---|
  | Advanced Engine Simulator (puels) | 28 Nov 2026 | 12.5M | 20.5K (15 Dec) | 16,340 | 94.7% | 49–449; 5 per server |
  | Mechanic Legends [RACING] | 3 Apr 2026 | 32.2M | 13.6K (29 Nov) | 5,212 | 91.3% | Tools sold as passes: Handheld Tuner 125, Diagnostic Tool 99, Jackstand 195, tow truck 195 |
  | Junk Mechanics | 12 Mar 2026 | 80.6M | 18.4K (3 Aug) | 1,799 (−55.8% in 30 days) | 87.5% | VIP 399, Premium Garage 399, Big Inventory 179, Portable Jack 199 |
  | Fix It Up! | 10 May 2025 | 154.3M | 15.2K (6 Dec 2025) | 1,300 | 85.4% | Infinite Gas 299, Portable Jack 239 |
  | Car Flipper | 5 Mar 2026 | 66.6M | 23.1K (21 Jun) | 1,335 | — | — |
  | Build a Car | 20 Jul 2025 | 151.6M | 19.3K (2 Jan 2026) | — | 97.5% | — |
  | Southern Mudding (off-road) | 15 Sep 2025 | 540.7M | 39.4K (24 Jul 2026) | 14,882 | — | — |

- **Large driving and roleplay games** (RoWatcher 400-day peaks) — [API](https://games.roblox.com/v1/games?universeIds=371263894,1769712451,605887098,1202096104,274816972):
  - **Driving Empire** (Voldex, 2019): 3.553B visits, peak 89.6K (Aug 2026), 68,805 playing. Uses licensed car brands.
  - **Greenville RP** (2017): 1.507B visits, peak 74.7K (Jul 2026), 7,693 playing. Sells access to vehicle classes (Sports 500, Luxury 250, Classic 75). Running a licensed Volkswagen advent calendar.
  - **Car Dealership Tycoon:** 2.551B visits, peak 20.7K.
  - **Southwest Florida:** 789.7M visits. A "Revamp" update lifted it 616% in 30 days, to a peak of 16.3K on 1 Dec 2026.
  - **Car Crushers 2:** 1.382B visits. Update 93 added a "Barn Find".

#### 1f. Social survival and farm hits: references for co-op hooks
- **99 Nights in the Forest** — [API](https://games.roblox.com/v1/games?universeIds=7326934954), [dev products](https://apis.roblox.com/developer-products/v2/universes/7326934954/developerproducts?limit=50), [Wikipedia list](https://en.wikipedia.org/wiki/List_of_Roblox_games):
  - Made by Grandma's Favourite Games. Created 4 Mar 2025. **31.07B visits**, 246,572 playing, 90.5% liked, 25 per server.
  - Peak 14.2M concurrent (reported by PC Gamer, via Wikipedia and RoVitals). RoWatcher's 400-day peak is 7.8M.
  - Monetization: revives (self 70, everyone 290, friend 120), diamonds 99–2,500, class rerolls 99–400.
- **Grow a Garden** — [Roblox newsroom](https://about.roblox.com/newsroom/2025/06/roblox-infrastructure-supporting-record-breaking-games), [Wikipedia list](https://en.wikipedia.org/wiki/List_of_Roblox_games), [Gamepressure](https://www.gamepressure.com/newsroom/did-jandel-sell-grow-a-garden-heres-the-story-so-far/z186ab):
  - 36.07B visits and **4 players per server**.
  - Peak 21.6M (Roblox, June 2025) or 22.3M (23 Aug 2025, per Wikipedia and GamesBeat).
  - Monetization is almost entirely developer products: slot unlocks at 249–1,699 Robux.
- **Farming and Friends** (Dunn Games, 2019): 248.2M visits, 400-day peak 7.6K, 1,290 playing, 8 per server. — [API](https://games.roblox.com/v1/games?universeIds=1001911915)

### Inferences
- **The genre's proven loop on Roblox:** a crew of 1–4 shares one vehicle → drive toward a goal → stop to loot and sell → fight hazards → repair and upgrade the vehicle → reach the end, then start again with meta-progress.
  - My Summer Car's slow, solitary life sim has no proven Roblox equivalent. Every MSC-branded port is single-player or nearly empty.
- **Hits decay fast, and seasonal updates are the lifeline.**
  - Junk Mechanics fell 55.8%, RV Cooked? 62.8% and A desrt 38% over 30 days. 100 Miles Down the River halved within a month.
  - A Dusty Trip has lasted almost three years by renaming itself with a new content tag every few weeks.
- **Monetization norms:**
  - Weapon and vehicle passes at 99–699 Robux earn money but attract pay-to-win complaints (A Dusty Trip).
  - Cheap passes combined with revives and currency (Dead Rails, 99 Nights) are better tolerated.
  - Tool passes are a clean fit for a mechanic theme: jack, diagnostic tool, tuner (Mechanic Legends, Junk Mechanics, Fix It Up!).
- **Clone saturation is real.** Dead Rails clones mostly sit at a few hundred players. Roblox's Discovery system also deprioritizes look-alike games (see §3), so a new entry needs a hook it can own.
  - Example: the Finnish rural setting, real car assembly and winter driving could be that hook. **Winter is still unclaimed** in this genre: no snow variant has passed a 1.8K peak.

### Gaps
- A Dusty Trip's true all-time peak and its date (the community claim of 573K is unverified), its original developer, and the terms of jandel's takeover.
- Why Dead Rails fell from 1M to about 37K: no source found. Its 2025 update timeline is also missing.
- Developer products for the driving roleplay games and full pass lists for The Last Train, 100 Miles Down the River and RV Cooked? were not fetched. No revenue estimates exist for any Roblox game here.
- YouTube video titles, channels and view counts for these games were mostly not retrievable. The only figures found:
  - a Flamingo Dead Rails video with 2M+ views ([GameAnalytics](https://www.gameanalytics.com/blog/dead-rails-and-the-hit-makers-formula));
  - a desert-trip "Funny Moments #2" video by Folix with 2.11M views [snippet] ([Noxinfluencer](https://www.noxinfluencer.com/youtube/video-analytics/F28trTu-x00)).
- Why the Nov–Dec 2026 road-trip hits rose (press, algorithm or YouTube): not researched for lack of search budget.

---

## 2. PC genre peers ("MSC-likes", 2016–2026): numbers and how they differ from MSC

### Takeaway
On PC, the commercial winners in this space either **cut the frustration** (Mon Bazou, 97% positive), **add co-op** (Drive Beyond Horizons, Motor Town, and Car Mechanic Simulator 2027 announcing co-op), or **give the car a dramatic structure** (Pacific Drive, 1M+ sold).
- Pure garage sims sell in the millions: Car Mechanic Simulator.
- Ultra-deep bolt-level sims stay niche: Wrench peaked at 387 players, My Garage at 727.
- My Winter Car (peak 19,270) more than doubled My Summer Car's best month on Steamcharts (7,812), showing how strong the brand is.

### Cited Findings

#### 2a. Baseline (numbers only; see notes 01 and 07 for depth)
- **My Summer Car** — [Steam](https://store.steampowered.com/app/516750/), [Steamcharts](https://steamcharts.com/app/516750), [SteamSpy](https://steamspy.com/api.php?request=appdetails&appid=516750):
  - $14.99. 93% positive of 37,802 English reviews.
  - Steamcharts all-time peak 7,812 (Jan 2026). On 20 Dec 2026: 1,864 playing, 30-day average 943.
  - SteamSpy estimates 2M–5M owners.
- **My Summer Car's store page and PC requirements** — [Steam](https://store.steampowered.com/app/516750/My_Summer_Car/):
  - It promises a car and engine built from **over a hundred loose parts**, eating, drinking and sleeping, **permadeath**, random jobs, a vehicle inspection, a boat, **beer drinking**, and dozens of kilometres of roads with AI traffic.
  - Minimum specs: **6 GB RAM** and a GTX 960.
- **My Winter Car** — [Steam](https://store.steampowered.com/app/4164420/My_Winter_Car/), [Steamcharts](https://steamcharts.com/app/4164420):
  - Early Access from **29 Dec 2025**, $14.99. 93% positive of 7,396 English reviews (97% of 2,665 in the last 30 days).
  - Peak **19,270** (Jan 2026). 1,834 playing on 20 Dec 2026.
  - The store page promises:
    - **almost 200 unique parts**;
    - ice roads over a frozen lake;
    - simulated body temperature;
    - permadeath;
    - trucks and a tractor;
    - police;
    - builds that can be a daily driver, a rally car, a tuning project or a historical restoration.
  - Minimum specs: **8 GB RAM** and a GTX 1070. The page says it is aimed at players who have already mastered My Summer Car.

#### 2b. Comparison table (all read 20 Dec 2026; peaks are Steamcharts monthly all-time; owner ranges are SteamSpy estimates)

| Game | Developer / publisher | Early Access / 1.0 | Price | Steam reviews (English) | All-time peak | Sales / owners | Multiplayer | Main difference from MSC |
|---|---|---|---|---|---|---|---|---|
| Jalopy | MinskWorks / Excalibur | EA Apr 2016 / 1.0 28 Mar 2018; Xbox One Nov 2019 | $14.99 | 75% of 4,114 | 1,104 (May 2025) | 200k–500k owners | No | Procedural road trip through the former Eastern Bloc; simpler upkeep |
| The Long Drive | Genesz | EA 25 Sep 2019, still in EA | $15.99 | 88% of 26,255 (last 30 days: 75%) | 4,335 (Dec 2024) | 1M–2M owners | Multiplayer only on a beta branch, since Aug 2020 | Endless procedural desert road; minimal maintenance. The template A Dusty Trip copied |
| Mon Bazou | Santa Goat (looks solo) | EA Dec 2021 / 1.0 18 Dec 2025 | $15.99 | **97% of 11,264** | 2,687 (Dec 2024) | 200k–500k owners | No (players ask for it) | Closest to MSC: you bolt on upgrades yourself, strip scrapyard cars, Québec setting, many jobs. Reviews call it MSC without the punishment |
| Car Mechanic Simulator 2018 | Red Dot / PlayWay | 28 Jul 2017 (no EA) | $19.99 | 90% of 21,723 | 23,905 (May 2026, free giveaway) | "More than 1M players" (official) | No | Garage business sim; 40+ cars, 1,000+ parts; no open world or survival |
| Car Mechanic Simulator 2021 | Red Dot / PlayWay | 11 Aug 2021 | $24.99 | 95% of 17,444 | 22,530 (Aug 2021) | About 132k PC + 11k Xbox copies at launch; about 320k PC by 25 Sep 2021 (PlayWay) | No | 72 cars, 4,000+ parts, rusted bolts, fluids; 22 DLC packs |
| Car Mechanic Simulator 2027 (announced as "2026") | Red Dot / PlayWay | Planned Q1 2027 | — | — | — | — | **Online co-op** (multiplayer demo out 21 Oct 2026) | 150+ cars, 8,000+ parts, modular engines, free driving around the garage, day/night |
| Pacific Drive | Ironwood (under 20 staff) / Kepler | 22 Feb 2024; Xbox 23 Oct 2025 | $29.99 | 82% of 14,571 | 18,428 (Feb 2024) | 600k by Jul 2024; **1M+ by Feb 2025** (official) | No | Roguelite runs into a supernatural zone; the car is your base |
| Drive Beyond Horizons | Tacty Studio / Santor Games | EA 24 Mar 2025 | $24.99 | 76% of 7,418 | **14,797 (May 2025)** | 100k–200k owners (stale) | **4-player co-op from launch** | Scavenging road trip with aliens; being rebuilt in Unreal Engine 5.7 |
| Wrench | Missing Digit | EA 19 Dec 2018 | $29.99 | 84% of 1,938 (all languages) | 387 (Aug 2025) | 100k–200k owners | Co-op in beta (2024), VR | Fasteners modelled down to thread pitch and torque; race-car prep |
| My Garage | Viking Game Studio (solo) | EA Aug 2021 / 1.0 2 Jun 2026 | $24.99 | 89% of 2,011 | 727 (Jan 2025) | 100k–200k owners | No | Welding, panel replacement, wear; delivery and taxi jobs |
| Motor Town: Behind the Wheel | P3 Games | EA 17 Dec 2021 | $19.99 | 93% of 5,770 | 3,619 (Jan 2025) | 500k–1M owners | Co-op and PvP, up to 100 per server; proximity voice added Nov 2026 | Open-world job sim (cargo, taxi, towing, police) |
| Car For Sale Simulator (2023) | Red Axe Games | EA ~May 2023 / 1.0 1 Nov 2024 | $16.99 | 76% of 4,967 | 2,746 (Jul 2023) | 500k–1M owners | Multiplayer added Feb 2024 | Car-flipping economy |
| Gas Station Simulator | DRAGO entertainment | 15 Sep 2021 | $19.99 | 87% of 10,749 | 12,205 (Sep 2021) | 1M–2M owners | No | Business restoration sim |
| Road to Vostok | Antti Leinonen (solo, Finland) | EA 7 Apr 2026 | $19.99 | 84% of 6,652 | 8,221 (Apr 2026) | **250k+ copies by 25 Apr 2026** (developer) | No | Finnish-border permadeath survival shooter; no car building |
| Hobo: Tough Life | Perun Creative | EA 2017 / 1.0 13 Apr 2021 | $29.99 | 79% of 2,458 | 2,240 (Sep 2020) | 200k–500k owners | 4-player co-op | Surviving a Central European winter as a homeless person |
| Russian Village Simulator | VD Games | 25 Sep 2023 | $29.99 | 83% of 926 | 237 (Nov 2023) | 20k–50k owners | No | Village life: moonshine, sauna, gardening |
| BeamNG.drive | BeamNG | EA 29 May 2015 | $24.99 | 97% of 218,761 | 47,238 (Jul 2026) | 10M–20M owners | Through the BeamMP mod | Soft-body physics sandbox |

Sources for each row:
- Jalopy: [Steam](https://store.steampowered.com/app/446020/), [Steamcharts](https://steamcharts.com/app/446020), [dev posts](https://store.steampowered.com/news/app/446020)
- The Long Drive: [Steam](https://store.steampowered.com/app/1017180/), [Steamcharts](https://steamcharts.com/app/1017180), [dev posts](https://store.steampowered.com/news/app/1017180)
- Mon Bazou: [Steam](https://store.steampowered.com/app/1520370/), [Steamcharts](https://steamcharts.com/app/1520370), [reviews](https://steamcommunity.com/app/1520370/reviews/?browsefilter=toprated&filterLanguage=english)
- CMS 2018: [Steam](https://store.steampowered.com/app/645630/), [Steamcharts](https://steamcharts.com/app/645630), [dev posts](https://store.steampowered.com/news/app/645630)
- CMS 2021: [Steam](https://store.steampowered.com/app/1190000/), [Steamcharts](https://steamcharts.com/app/1190000), [PlayWay report](https://gameindustrylibrary.com/documents/raport-bie-cy-nr-19-2021-popremierowy-raport-sprzeda-owy-dotycz-cy-gry-car-mechanic-simulator-2021), [Wikipedia](https://en.wikipedia.org/wiki/Car_Mechanic_Simulator_2021)
- CMS 2027: [Steam](https://store.steampowered.com/app/2692660/), [dev posts](https://store.steampowered.com/news/app/2692660)
- Pacific Drive: [Steam](https://store.steampowered.com/app/1458140/), [Steamcharts](https://steamcharts.com/app/1458140), [Game Developer](https://gamedeveloper.com/business/pacific-drive-sales-drive-past-600k-copies-sold), [press release](https://www.gamespress.com/de/Pacific-Drive-Hits-Top-Gear-With-1-Million-Copies-Sold)
- Drive Beyond Horizons: [Steam](https://store.steampowered.com/app/2625420/), [Steamcharts](https://steamcharts.com/app/2625420), [dev post](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/1828441623105352)
- Wrench: [Steam](https://store.steampowered.com/app/936720/), [dev posts](https://store.steampowered.com/news/app/936720)
- My Garage: [Steam](https://store.steampowered.com/app/1578390/), [dev posts](https://store.steampowered.com/news/app/1578390)
- Motor Town: [Steam](https://store.steampowered.com/app/1369670/), [dev posts](https://store.steampowered.com/news/app/1369670)
- Car For Sale Simulator: [Steam](https://store.steampowered.com/app/2248760/), [dev posts](https://store.steampowered.com/news/app/2248760)
- Gas Station Simulator: [Steam](https://store.steampowered.com/app/1149620/)
- Road to Vostok: [Steam](https://store.steampowered.com/app/1963610/), [dev posts](https://store.steampowered.com/news/app/1963610)
- Hobo: Tough Life: [Steam](https://store.steampowered.com/app/632300/)
- Russian Village Simulator: [Steam](https://store.steampowered.com/app/2455370/)
- BeamNG.drive: [Steam](https://store.steampowered.com/app/284160/), [Steamcharts](https://steamcharts.com/app/284160)

#### 2c. Spikes and what drives them
- **Free-to-keep giveaway.** Car Mechanic Simulator 2018 hit its all-time peak of 23,905 during a free-to-keep giveaway (21–28 May 2026). — [dev posts](https://store.steampowered.com/news/app/645630)
- **Big content update.** Mon Bazou peaked with its Championship Update (19 Dec 2024) and its 1.0 launch (Dec 2025). — [dev posts](https://store.steampowered.com/news/app/1520370)
- **Streamers.**
  - Road to Vostok's launch week reached a Twitch peak of 31,891 viewers. — [dev posts](https://store.steampowered.com/news/app/1963610)
  - In 2016 the Jalopy developer thanked YouTubers Robbaz, Draegast, WhyBeAre and Weaselzone for early exposure. — [dev posts](https://store.steampowered.com/news/app/446020)
- **The My Winter Car launch.** My Summer Car (7,812) and Jalopy (851) both peaked in **January 2026**, the month after My Winter Car launched. This is a correlation only. — [Steamcharts MSC](https://steamcharts.com/app/516750), [Steamcharts Jalopy](https://steamcharts.com/app/446020)
- **Unexplained spikes** (no developer post in that month):
  - The Long Drive: Dec 2024 (4,335) and Jun 2024.
  - Drive Beyond Horizons: May 2025 (14,797, five times its launch month).
  - Motor Town: Jan 2025. — [Steamcharts](https://steamcharts.com/app/2625420)
- **What players say** [community, Steam top reviews]:
  - Mon Bazou and My Garage are both praised as "My Summer Car without the misery". — [Mon Bazou](https://steamcommunity.com/app/1520370/reviews/?browsefilter=toprated&filterLanguage=english), [My Garage](https://steamcommunity.com/app/1578390/reviews/?browsefilter=toprated&filterLanguage=english)
  - Jalopy reviews complain about abandonment and bugs. — [Jalopy](https://steamcommunity.com/app/446020/reviews/?browsefilter=toprated&filterLanguage=english)
  - The Long Drive's recent rating fell to 75% after a long silence. Its last developer post (3 Jul 2025) denied the game was abandoned. — [post](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/1803527891744263)

### Inferences
- **Frustration is the main lever.** The PC market rewards the MSC fantasy minus the frustration: Mon Bazou has 97% positive reviews, while Jalopy, with bugs and abandonment, has 75%.
  - Roblox's audience is younger and plays on mobile (§3), so it is likely to push even harder in that direction.
- **Co-op is where the PC genre is heading:**
  - Drive Beyond Horizons had co-op from launch.
  - Motor Town has 100-player servers.
  - Car For Sale Simulator added multiplayer after launch.
  - Car Mechanic Simulator 2027 will have co-op.
  - The Long Drive and Wrench have co-op in beta.

  On Roblox, multiplayer is the default, not an add-on.
- **Bolt-level depth is niche.** Wrench (387 peak) and My Garage (727) show it has a small, loyal audience. Accessible garage sims (Car Mechanic Simulator, 22–24K peaks, millions of owners) show that the satisfaction of disassembly and assembly sells well when it is readable.
  - For Roblox, this argues for readable part slots and simplified bolts, not thread pitch.
- **Scale comparison.** Even the biggest PC peaks in this genre (about 24K) are smaller than a mid-tier Roblox road-trip game today: Road to Area 51 peaked at 145.7K within 5 weeks.

### Gaps
- Gamalytic and VG Insights sales estimates could not be retrieved, and SteamSpy figures are stale for 2025–26 releases.
- SteamDB daily peaks were blocked. Launch prices were not checked.
- YouTube or streamer coverage behind the unexplained spikes is unknown.
- Survival and save rules for most peers were not verified individually.
- **The Long Drive's developer.** Steam and PCGamingWiki list "Genesz" as developer and publisher. The name "ToxicTotem" could not be confirmed. — [Steam](https://store.steampowered.com/app/1017180/), [PCGW](https://www.pcgamingwiki.com/wiki/The_Long_Drive)
- **Console dates.** Console release dates for Car Mechanic Simulator 2018 and 2021 and for Gas Station Simulator conflict between sources or were not captured. Whether Car For Sale Simulator's planned PlayStation version came out is unconfirmed.

---

## 3. Does the Roblox audience fit an MSC-style game? (age, devices, sessions, multiplayer, social hooks)

### Takeaway
Roblox's audience now skews older than it used to:
- **29% of age-checked users are 18+** worldwide, and 37% in the US.
- **37% are 13–17.**
- Roblox is paying creators more for spending by adults.

But the typical device is a **low-end Android phone with 2–4 GB of RAM**, while My Summer Car needs 6 GB and My Winter Car 8 GB on PC. Discovery rewards:
- low first-minute bounce;
- return visits;
- up to 60 minutes of play per user per day;
- **intentional co-play with friends**.

An MSC-like has to be co-op, mobile-scalable and fun within the first minute.

### Cited Findings

#### 3a. Scale and money (Q3 2026, quarter to 30 Sep 2026)
- **Users and hours.** 138M daily active users and nearly 34B hours of engagement. — [Q3 2026 shareholder letter](https://s27.q4cdn.com/984876518/files/content_files/Q3-2026-Earnings-Shareholder-Letter.pdf)
  - News reports put DAUs about 9% and hours about 15% below the 2025 peak. — [GamesBeat](https://gamesbeat.com/roblox-grows-revenues-in-q3-by-16-but-stock-falls-in-after-hours-trading/), [gaming.net](https://gaming.net/roblox-q3-revenue-rises-16-as-bookings-fall-12-to-1-7-billion)
- **Revenue and bookings.** Revenue $1,572M, up 16% year on year. Bookings $1.7B, down 12% year on year. — [10-Q](https://www.sec.gov/Archives/edgar/data/0001315098/000162828026068253/rblx-20260930.htm), [letter](https://s27.q4cdn.com/984876518/files/content_files/Q3-2026-Earnings-Shareholder-Letter.pdf)
- **Earlier comparison points.** 2025 averaged 127M DAUs. Around January 2026 there were 144M DAUs. — [FY2025 10-K](https://www.sec.gov/Archives/edgar/data/1315098/000131509826000024/rblx-20251231.htm), [newsroom](https://about.roblox.com/newsroom/2026/02/moving-beyond-self-reported-age)
- **Revenue by region, Q3 2026:** US and Canada 57%, Europe 21%, Asia-Pacific 12%, rest of world 10%. — [10-Q](https://www.sec.gov/Archives/edgar/data/0001315098/000162828026068253/rblx-20260930.htm)

#### 3b. Age
- **Age-checked share of daily users:**

  | Period (global, 7 days to the date shown) | Under 13 | 13–17 | 18+ | Source |
  |---|---|---|---|---|
  | 31 Jan 2026 | 35% | 38% | 27% | [newsroom](https://about.roblox.com/newsroom/2026/02/moving-beyond-self-reported-age) |
  | 30 Sep 2026 | 34% | 37% | 29% | [letter](https://s27.q4cdn.com/984876518/files/content_files/Q3-2026-Earnings-Shareholder-Letter.pdf) |

- **US adults.** In the US, 18+ users were 37% of age-checked DAUs. Daily users aged 18–34 grew 26% year on year, and US adults spend about 50% more than US under-18s. — [letter](https://s27.q4cdn.com/984876518/files/content_files/Q3-2026-Earnings-Shareholder-Letter.pdf)
- **Not comparable with old data.** These age-checked figures started in Q1 2026 and cannot be compared with earlier self-reported age data. — [10-Q](https://www.sec.gov/Archives/edgar/data/0001315098/000162828026068253/rblx-20260930.htm)

#### 3c. Devices and hardware
- **Device mix (latest public split, for 2024):** 80% mobile, 17% PC, 3% console. — [PocketGamer.biz, 23 Apr 2025, citing Roblox's annual report](https://www.pocketgamer.biz/80-of-roblox-users-are-on-mobile-contributing-46-of-robux-revenue/)
  - For 2025, Roblox attributes **29% of revenue to the Apple App Store and 15% to Google Play**. — [FY2025 10-K](https://www.sec.gov/Archives/edgar/data/1315098/000131509826000024/rblx-20251231.htm)
- **Roblox's own hardware guidance** — [Test on hardware](https://create.roblox.com/docs/en-us/performance-optimization/test-on-hardware.md):
  - Most players are on lower-spec mobile devices, and **Android is about 65%** of a typical game's players.
  - About **60% of Android players have 2–4 GB of RAM**, 35% have 4–8 GB and 5% have more than 8 GB.
  - Over 50% of players are on devices scoring 10,000–20,000 on Passmark.
  - Suggested test devices include the Infinix Smart 9, Moto G05, Oppo A18 and Fire HD 10 (2023).
  - Test for **10–15 minutes** to catch thermal throttling.
- **New platforms in 2026.** A dedicated PS5 version launched on 14 Apr 2026 and Android TV in May 2026. — [Wikipedia](https://en.wikipedia.org/wiki/Roblox)

#### 3d. Time spent, and what Discovery rewards
- **Time per user [derived].** About 34B hours ÷ 138M DAUs ÷ 92 days ≈ **2.7 hours per DAU per day** across the platform in Q3 2026. News cited 2.4 hours for 2024. — [letter](https://s27.q4cdn.com/984876518/files/content_files/Q3-2026-Earnings-Shareholder-Letter.pdf), [PocketGamer.biz](https://www.pocketgamer.biz/80-of-roblox-users-are-on-mobile-contributing-46-of-robux-revenue/)
- **Official ranking signals** (Creator Hub Discovery page, updated 18 Dec 2026) — [Discovery](https://create.roblox.com/docs/en-us/discovery.md):
  - Play-through rate from "Recommended for You".
  - **First-play bounce rate**, a negative signal measured at under 60 seconds and at 61–180 seconds.
  - Play days per user (day 1, days 2–7, days 8–28).
  - Playtime per user, **capped at 60 minutes per user, per game, per day**.
  - "Intentional co-play days": joins, invites, private servers.
  - Spending days and Robux spent per user.
- **Excluded engagement.** Play from users acquired through ads, curation, friends, search or social media is left out of ranking. — [Discovery](https://create.roblox.com/docs/en-us/discovery.md)
- **Look-alikes are penalised.** Games that closely resemble existing titles, visuals or place files are **deprioritized**. — [Discovery](https://create.roblox.com/docs/en-us/discovery.md)
- **2026 algorithm changes.** In Q2 2026 "Recommended for You" was re-tuned for long-term retention. In Q3 2026 Roblox added more personalization and co-play and social-graph signals. — [letter](https://s27.q4cdn.com/984876518/files/content_files/Q3-2026-Earnings-Shareholder-Letter.pdf)

#### 3e. Creator economics
- **DevEx (cashing out Robux).** Creator earnings were raised 8.5% on 5 Sep 2025. The standard rate is reported as **$0.0038 per Robux** [news, snippet]. — [DevForum](https://devforum.roblox.com/t/increasing-devex-%E2%80%94-creators-will-now-earn-85-more/3920159), [Tubefilter](https://www.tubefilter.com/2026/05/01/roblox-hikes-developer-earnings-by-42-but-only-if-they-make-games-aimed-at-adults/)
- **Adult-spend bonus.** From **8 Jun 2026**, Roblox pays a **42% higher DevEx rate** on spending by age-checked US players aged 18+. — [Roblox newsroom, 30 Apr 2026](https://about.roblox.com/newsroom/2026/04/roblox-fuels-high-fidelity-games-over-18-players-increases-qualifying-devex-rate-42)
  - It applies to eligible R15-avatar games that Roblox considers "novel".
  - Qualifying purchases are passes, subscriptions, select in-game items and private servers.
- **Creator Rewards** (from 24 Jul 2025, replacing Engagement-Based Payouts) — [Creator Rewards](https://create.roblox.com/docs/en-us/creator-rewards.md):
  - **5 Robux** for each "Active Spender" who plays 10+ minutes in a day, if your game is among the first three they launch that day.
  - **35%** of a new or returning user's first $100 of purchases over 60 days, for users who arrive via your share link, direct link or name search.
- **Ads.** Rewarded video and Sponsored Tiles are the main formats. — [letter](https://s27.q4cdn.com/984876518/files/content_files/Q3-2026-Earnings-Shareholder-Letter.pdf)
  - Ads may **not** reward random items. — [Paid random items](https://create.roblox.com/docs/en-us/production/monetization/paid-random-items.md)
- **Regional pricing.** On by default for passes. Prices are never discounted by more than 70%. — [Regional pricing](https://create.roblox.com/docs/en-us/production/monetization/regional-pricing.md)

#### 3f. Multiplayer and social hooks
- **Social activity is growing.** DAUs who chat or use voice grew 24% on the previous quarter, twice as fast as overall DAUs. Players send 1.6B chat messages a day. — [letter](https://s27.q4cdn.com/984876518/files/content_files/Q3-2026-Earnings-Shareholder-Letter.pdf)
- **Party API.** `Player.PartyId` (empty if the player is not in a party) works with `SocialService:GetPlayersByPartyId()` and `GetPartyAsync()`. It can be tested with Studio's Party Simulator. — [Player reference](https://create.roblox.com/docs/reference/engine/classes/Player.md)
- **Official modules.** Spawn With Friends, Friends Locator and Social Interactions. — [docs index](https://create.roblox.com/docs/llms.txt)
- **Crew sizes in the hits:** 4 per vehicle within 50-player servers (Road to Area 51); 4 per RV (Dead Road); 16-player servers (Dead Rails, Cross Country); 25 (A Dusty Trip, 99 Nights). — [API](https://games.roblox.com/v1/games?universeIds=10776816185,10777975337,10778675848,10773889063,10770526777,9167377564,7398552394,6413074235,5807622548,5884411410,10035184511), [API](https://games.roblox.com/v1/games?universeIds=7018190066)

#### 3g. Safety and age-check changes that shape who can play
- **Age check to chat.** Chat requires an age check (facial estimation or ID). This started in Australia, New Zealand and the Netherlands in Dec 2025 and went global in Jan 2026. Chat is limited to similar age bands. — [newsroom](https://about.roblox.com/newsroom/2026/02/moving-beyond-self-reported-age), [Wikipedia](https://en.wikipedia.org/wiki/Roblox)
- **Account tiers, global since June 2026** — [Kids & Select](https://create.roblox.com/docs/en-us/production/publishing/kids-and-select.md), [Content maturity](https://create.roblox.com/docs/production/promotion/content-maturity):

  | Tier | Ages | Content it can see |
  |---|---|---|
  | Roblox Kids | 5–8 | Minimal and Mild only |
  | Roblox Select | 9–15 | Up to Moderate |
  | Standard Roblox | age-checked 16+ | Everything except Restricted |
  | Restricted games | **age-verified 18+ only** | Servers restart to remove anyone who is not verified |

- **Coverage.** By the end of Q3 2026, 64% of global DAUs had completed an age check. — [letter](https://s27.q4cdn.com/984876518/files/content_files/Q3-2026-Earnings-Shareholder-Letter.pdf)
- **Getting into the Kids and Select catalogues.** A game needs an evaluation that includes 100 unique plays from highly engaged players within 60 days, plus a safety review. — [Kids & Select](https://create.roblox.com/docs/en-us/production/publishing/kids-and-select.md)
- **Move to IARC ratings.** Roblox is moving to IARC age ratings. Unrated Kids and Select games may be removed from those catalogues in Australia after 2 Feb 2027. — [Content maturity](https://create.roblox.com/docs/production/promotion/content-maturity)

#### 3h. Evidence on hardcore and realistic games
- **Survival horror co-op can reach mass scale:**
  - 99 Nights peaked at 14.2M concurrent and won Best Adventure and Best Horror at the 2025 Roblox Innovation Awards. — [Wikipedia list](https://en.wikipedia.org/wiki/List_of_Roblox_games)
  - Dead Rails reached 1M concurrent. — [Roblox newsroom](https://about.roblox.com/newsroom/2025/06/roblox-infrastructure-supporting-record-breaking-games)
- **Hardcore modes exist inside casual hits.** A Dusty Trip shipped a "[HARDCORE]" update tag. — [RoWatcher](https://rowatcher.com/games/5650396773/a-dusty-trip-hardcore)
- **Faithful MSC ports rate worst.** The punishing, solitary MSC ports have the lowest ratings in this research (65–72%). — §1d sources

### Inferences
- **Permadeath clashes with Discovery.** Discovery counts return days at day 1, days 2–7 and days 8–28, and Roblox monetises through revives and owned items. A default permadeath that wipes hours of solo progress would hurt both.
  - The pattern that works on Roblox is **death that ends a run**: the trip, the train or the night. Revives can be bought, and the meta-progress (garage, unlocks) survives.
- **The first minute has to be fun.** Bounce under 60 seconds is a negative signal, so a long, quiet opening that leaves players confused (MSC's "find the parts in the garage" start) is risky.
  - A playable vehicle, or a guided first assembly, should appear within the first minute.
- **Older players are a reachable niche, with limits.** The 18+ share is growing, and adult spending earns a 42% DevEx bonus on R15 "novel" games. A grounded, older-skewing Finnish rural sim could suit that audience.
  - But a **Restricted** label (needed for alcohol, §5) limits the game to age-verified adults, about 29% of age-checked DAUs. It also cuts it off from Kids and Select discovery.
- **Plan for a 2–4 GB phone.** My Summer Car's PC minimum is 6 GB and My Winter Car's is 8 GB. Detail density (individual bolts, many loose physics objects, dense forest) must be built to scale down.

### Gaps
- No age or device skew is published for individual games (A Dusty Trip, Dead Rails, Greenville, Deepwoken). Session lengths for specific games are also not public.
- No device split for 2025–26 was found in the 10-K text: the DAU pie chart is an image.
- The DevEx base rate of $0.0038 comes from a news snippet; Roblox's own rate page was not read.

---

## 4. Can the Roblox engine do MSC/MWC-style systems? (official docs, Dec 2026)

### Takeaway
Everything My Summer Car needs exists on Roblox in some form:
- constraint vehicles and an open-source chassis kit;
- runtime welds;
- physical dragging of items;
- streaming of large maps;
- scripted day/night, atmosphere and wind;
- snow and ice terrain with very low friction;
- 4 MB saves per key;
- a unified cross-device input system;
- a fully released Server Authority mode.

The hard parts are:
- keeping **hundreds of loose physics parts** cheap on phones;
- **multiplayer physics ownership and anti-cheat** for vehicles;
- **touch controls for driving**;
- the fact that several key 2026 networking pieces are still beta or newly released.

### Cited Findings

#### 4a. Vehicles
- **VehicleSeat** sends driver input to motors connected directly to the seat or through a rigid connection. A wheel attached through a hinge on another moving part **will not respond**. — [VehicleSeat](https://create.roblox.com/docs/reference/engine/classes/VehicleSeat.md)
  - Key properties: `MaxSpeed`, `Torque`, `TurnSpeed`, `Throttle` and `Steer` (−1/0/1), the analog `ThrottleFloat` and `SteerFloat`, `HeadsUpDisplay`, `AreHingesDetected` and `Occupant`.
- **Constraint types for a car** — [Mechanical constraints](https://create.roblox.com/docs/en-us/physics/mechanical-constraints.md):
  - `HingeConstraint` with a motor or servo, for wheels and steering.
  - `CylindricalConstraint` and `SpringConstraint`, for suspension and steering knuckles.
  - `PrismaticConstraint`.
  - `UniversalConstraint`, which the docs suggest for power transmission to rear drive shafts.
- **Units.** **1 stud = 28 cm** and 1 m/s = 3.57 studs/s. Default gravity is **196.2 studs/s² (about 54.9 m/s²)**, while real gravity is 35 studs/s². Friction ranges from 0 to 2. — [Units](https://create.roblox.com/docs/en-us/physics/units.md)
- **A-Chassis, the community standard.** Its official GitHub page describes it as a free, open-source kit (MPL-2.0 licence, version 1.7.2 stable) used by "hundreds of experiences". It has a plugin system. — [GitHub](https://github.com/lisphm/A-Chassis)
  - Known issues: the whole car shifts when steering with the "New" steering type, and bike animations break layered clothing.
  - DevForum users say several racing games share A-Chassis [community]. — [DevForum, Apr 2023](https://devforum.roblox.com/t/ive-seen-this-exact-vehicle-system-in-many-games-how-do-i-get-it/2279557)
  - The A-Chassis tag lists a Jan 2026 thread about a "sound exploit" in the A-Chassis module [snippet]. — [DevForum tag](https://devforum.roblox.com/tag/a-chassis)
- **Other open-source chassis:** NGChassis and the MotorVehicle module [community]. — [NGChassis](https://devforum.roblox.com/t/introducing-ngchassis-102-open-source-simple-realistic/986580), [MotorVehicle](https://devforum.roblox.com/t/motorvehicle-chassis-programming-made-easy/2136669)
- **Official templates.**
  - "Racing" includes a working race car. "Classic Racing" adds checkpoints. — [Templates](https://create.roblox.com/docs/en-us/resources/templates.md)
  - "Village" includes a house, garden and orchard, and "Suburban" includes a gas station. These are useful for a rural prototype.
  - The Server Authority docs point to the Racing template as the vehicle example. — [Server authority](https://create.roblox.com/docs/en-us/projects/server-authority.md)

#### 4b. Attaching parts: welds, assemblies, breakable joints
- **Assemblies.** Parts joined by a `WeldConstraint` (or movable joints) form one **assembly**, which behaves as a single rigid body. — [Assemblies](https://create.roblox.com/docs/en-us/physics/assemblies.md)
  - The root part is chosen automatically, in this order: an anchored part; then a part with `Massless` set to false; then the highest `RootPriority`; then the largest size. Seats and VehicleSeats get the biggest size multiplier.
  - The root part handles physics replication and network ownership.
  - Anchoring every part is *slower* than anchoring only the root.
- **RigidConstraint** joins two Attachments or Bones. Use `WeldConstraint` to join two parts directly. — [RigidConstraint guide](https://create.roblox.com/docs/en-us/physics/constraints/rigid.md)
  - The API reference (Dec 2026) lists **no built-in break-under-force properties**. — [RigidConstraint API](https://create.roblox.com/docs/reference/engine/classes/RigidConstraint.md)

#### 4c. Carrying and dragging items (MSC's "grab anything" hands)
- **DragDetector** came out of beta on **11 Oct 2023**. The beta had been live in published games since 25 Sep 2023. — [DevForum announcement](https://devforum.roblox.com/t/announcing-dragdetectors/2641956), [beta thread](https://devforum.roblox.com/t/dragdetectors-beta/2387249)
- **How it works** — [3D DragDetectors](https://create.roblox.com/docs/en-us/ui/3D-drag-detectors.md):
  - Make a part or model draggable **without code** on mouse, touch, gamepad and VR.
  - **Drag styles (9):**
    - TranslateLine, TranslatePlane, TranslatePlaneOrLine, TranslateLineOrPlane, TranslateViewPlane;
    - RotateAxis, RotateTrackball;
    - BestForDevice;
    - Scriptable.
  - **Response styles:** Geometric (the part is temporarily anchored while dragged), Physical (constraint forces pull it), or Custom.
  - **Physical tuning defaults:** `MaxForce` 10,000,000; `MaxTorque` 10,000; `Responsiveness` 10.
  - **Where it runs:** `RunLocally` = false (the default) handles the drag on the server.
  - **Who can drag:** `PermissionPolicy` is Nobody, Everybody or Scriptable.
  - **Limits:** `MinDragTranslation` and `MaxDragTranslation`, plus `ReferenceInstance` for the frame of reference.

#### 4d. Keeping physics cheap
- **Sleep system.** An assembly falls asleep below 0.33 studs/s linear and 0.42 rotational velocity, if it is not accelerating faster than 0.24 studs/s². — [Sleep system](https://create.roblox.com/docs/en-us/physics/sleep-system.md)
  - It wakes on any collision with something moving faster than 1 stud/s, on a physics-property change, on a new constraint, or **while a player sits in its VehicleSeat**.
- **Stepping and collisions** — [Improve performance](https://create.roblox.com/docs/en-us/performance-optimization/improve.md):
  - Adaptive stepping runs physics at **60, 120 or 240 Hz**. Fixed stepping forces 240 Hz.
  - Anchor everything that doesn't need physics.
  - Use `CollisionFidelity` Box or Hull, and turn off `CanCollide`, `CanTouch` and `CanQuery` where not needed.
  - Reduce self-collision in vehicles with no-collision constraints.
- **Network traffic** — [Improve performance](https://create.roblox.com/docs/en-us/performance-optimization/improve.md):
  - Don't fire remotes every frame. Send vehicle state only when it changes.
  - Server-side moving parts send updates to every client every frame.

#### 4e. Big open maps
- **Streaming.** `Workspace.StreamingEnabled` is on by default for new places. — [Instance streaming](https://create.roblox.com/docs/en-us/workspace/streaming.md)
  - `StreamingMinRadius` defaults to 64 studs and `StreamingTargetRadius` to **1,024 studs** (about 287 m [derived from 28 cm/stud]).
  - `StreamingIntegrityMode` = `PauseOutsideLoadedArea` (recommended) pauses players who outrun streaming.
  - `ModelStreamingMode` is Nonatomic (the default), Atomic, Persistent or PersistentPerPlayer.
  - Physical assemblies stream in whole, and **physics only runs in streamed areas**. Large moving assemblies can cause network and CPU spikes.
- **SLIM** (distant models): merged, multi-level-of-detail composites for `Model.LevelOfDetail = SLIM`. — [SLIM](https://create.roblox.com/docs/en-us/workspace/streaming/slim.md)
  - It **excludes** models that change at runtime, are animated or use physics, as well as Humanoids. It needs streaming, a published place and Team Create.
  - For avatars at far distance it cut triangles from about 2.6M to about 170K.
- **Draw distance.** At the lowest graphics quality it is at least **500 studs**, and Roblox tunes it. Splitting a world into several places adds join time when teleporting between them. — [Design for performance](https://create.roblox.com/docs/en-us/performance-optimization/design.md)

#### 4f. Day/night, atmosphere, weather
- **Time of day.** `Lighting.ClockTime` (0–24) and `TimeOfDay` **do not advance unless a script changes them**, so a day/night cycle must be scripted. — [Lighting](https://create.roblox.com/docs/en-us/environment/lighting.md)
  - `GeographicLatitude` moves the sun and moon (useful for a Finnish latitude). `OutdoorAmbient`, `ExposureCompensation` and the environment light scales set the mood.
- **Atmosphere, clouds and sky.** `Atmosphere` (density, haze, glare, colour), `Clouds` (cover, density, colour) and `Sky`. — [Environment](https://create.roblox.com/docs/en-us/environment.md)
  - The docs index has **no official weather system**. There is only a how-to video on adding rain. — [docs index](https://create.roblox.com/docs/llms.txt)
- **Wind.** `Workspace.GlobalWind` moves terrain grass, clouds and particles that have `WindAffectsDrag` on and `Drag` above 0, which suits rain and snow. Fire and Smoke follow the wind by default. — [Global wind](https://create.roblox.com/docs/en-us/environment/global-wind.md)

#### 4g. Snow, ice and road grip
- **Terrain.** Materials include **Snow, Ice, Glacier**, Asphalt, Ground, Mud, Salt and others. Terrain is built from 4×4×4-stud voxels. — [Terrain](https://create.roblox.com/docs/en-us/parts/terrain.md)
  - Heightmaps can be up to 4096×4096 px. Terrain can be edited at runtime (`FillBlock`, `FillBall` and others).
- **Default friction** — [Materials](https://create.roblox.com/docs/en-us/parts/materials.md):

  | Material | Friction | Friction weight |
  |---|---|---|
  | **Ice** | **0.02** | 3 |
  | **Glacier** | **0.05** | 2 |
  | **Snow** | **0.3** | 3 |
  | Mud | 0.3 | 3 |
  | Asphalt | 0.8 | 0.3 |
  | Concrete | 0.7 | 0.3 |
  | Rubber | 1.5 | 3 |

  `CustomPhysicalProperties` can override these per part.
- **Deformable surfaces with EditableMesh** (for snow ruts or crash dents) — [EditableMesh](https://create.roblox.com/docs/reference/engine/classes/EditableMesh.md):
  - Capped at **60,000 vertices and 20,000 triangles**, within a strict client memory budget.
  - Collision only updates after calling `CreateMeshPartAsync()` or `ApplyMesh()` again.
  - Must be switched on in the Creator Dashboard ("Enable Mesh / Image APIs").
  - The batching APIs reached full release on 15 Sep 2026. — [DevForum](https://devforum.roblox.com/t/full-release-editablemesh-batching-apis-parallel-queries/4779401)

#### 4h. Saving complex state
- **Size and budget limits** — [Limits](https://create.roblox.com/docs/en-us/cloud-services/data-stores/error-codes-and-limits.md):
  - Value per key: **4,194,304 characters** (the serialized size). Key names up to 50 characters. JSON nesting up to 400 levels.
  - Per-key throughput: **25 MB/min read and 4 MB/min write**.
  - Per-server budgets: reads 60 + 40 × players per minute; writes 60 + 40 × players per minute.
- **Storage.** **500 MB + 1 MB × lifetime players** per experience, live since **29 Jul 2026**. The previous baseline was 100 MB. — [DevForum](https://devforum.roblox.com/t/unifying-data-stores-open-cloud-and-game-apis-and-increasing-storage-limits/4739240), [Limits](https://create.roblox.com/docs/en-us/cloud-services/data-stores/error-codes-and-limits.md)
- **Recommended practice** — [Best practices](https://create.roblox.com/docs/en-us/cloud-services/data-stores/best-practices.md):
  - Use one key per player (for example `User_{UserId}`).
  - Use `UpdateAsync` when the new value depends on the old one or several servers may write.
  - Keep a local copy and save every **180 seconds** (Roblox's own sample), on leave, on shutdown and at purchases.
  - Make the save interval shorter than any session lock.
  - Use versions rather than new keys.
  - Static key patterns allow automatic right-to-be-forgotten deletion.

#### 4i. Cross-device input
- **Input Action System (IAS)** — [DevForum](https://devforum.roblox.com/t/full-release-input-action-system-ias-newly-converted-player-scripts/4678416), [IAS docs](https://create.roblox.com/docs/en-us/input/input-action-system.md):
  - Fully released on **11 Jun 2026**.
  - Building blocks: `InputContext`, `InputAction` and `InputBinding`.
  - Action types: Bool, **Direction1D** (the docs' example is an accelerator pedal; gamepad triggers work as analog input), Direction2D, Direction3D and ViewportPosition.
  - Touch controls link to on-screen buttons through `UIButton`. `PreferredBinding` follows the player's current device.
- **Default player scripts on IAS** — [DevForum](https://devforum.roblox.com/t/full-release-input-action-system-ias-newly-converted-player-scripts/4678416), [IAS docs](https://create.roblox.com/docs/en-us/input/input-action-system.md):
  - Phase 1 (from June 2026) is opt-in.
  - Phase 2 (planned **early 2027**) makes it the default.
  - Phase 3 (planned **mid-2027**) removes the old scripts.
  - The Dec 2026 docs already describe the new behaviour as enabled by default. These two sources disagree.
- **Touch driving gotcha [community].** In June 2026 a developer reported that mapping four on-screen buttons to one Direction2D for mobile vehicle controls was "impossible currently". Staff followed up privately. — [DevForum thread](https://devforum.roblox.com/t/full-release-input-action-system-ias-newly-converted-player-scripts/4678416)

#### 4j. Server authority, network ownership and anti-cheat
- **Default ownership rules** — [Network ownership](https://create.roblox.com/docs/en-us/physics/network-ownership.md):
  - Clients automatically take ownership of nearby unanchored parts.
  - **A passenger who sits first can take ownership of the whole car**, which gives the driver input lag. The docs' sample sets ownership to the driver when the seat's `Occupant` changes.
  - Loose items on a vehicle should have the same owner as the vehicle.
- **What a client can do with parts it owns** — [Security: network ownership](https://create.roblox.com/docs/en-us/scripting/security/network-ownership.md):
  - teleport them;
  - fling them with NaN or Inf positions;
  - control `Touched` events.

  Vehicles are named as hard to validate.
- **Server Authority: fully released on 9 Jul 2026, opt-in.** — [DevForum](https://devforum.roblox.com/t/full-release-ship-fair-and-competitive-games-with-server-authority/4727993), [docs](https://create.roblox.com/docs/en-us/projects/server-authority.md)
  - Setting `Workspace.AuthorityMode = Server` also turns on:
    - `NextGenerationReplication` (still **beta**);
    - `PlayerScriptsUseInputActionSystem`;
    - `UseFixedSimulation`;
    - `StreamingEnabled`;
    - Deferred signals.
  - Gameplay logic runs in `RunService:BindToSimulation()`. Clients predict a few frames ahead and roll back when wrong.
  - **Welded parts are predicted together** as one assembly.
  - Only the first **64 attributes** per instance replicate, and strings are limited to 50 characters.
  - Don't call `Destroy()` or reparent inside bound functions.
- **Known issues at full release** — [DevForum](https://devforum.roblox.com/t/full-release-ship-fair-and-competitive-games-with-server-authority/4727993):
  - Mobile and console clients get fixes a few days after desktop.
  - 8 animation tracks per Animator.
  - Remote events are not synced with the simulation timeline (about 40–50 ms off).
  - Server CPU use goes up.
- **Conflicts in the docs.** The full-release post says Tools are now fully supported; the docs page still says they aren't fully supported. The security page still calls Server Authority "beta". — [docs](https://create.roblox.com/docs/en-us/projects/server-authority.md), [security page](https://create.roblox.com/docs/en-us/scripting/security/network-ownership.md)
- **Vehicles under Server Authority.** Roblox does not forward one client's inputs to others by default, so other players' cars can look out of place. The fix is to copy inputs into attributes on the server, as the Racing template does. — [Techniques](https://create.roblox.com/docs/en-us/projects/server-authority/techniques.md)
  - If the server's heartbeat drops below 59 FPS, quality degrades. A visualizer opens with Ctrl+Shift+F6.

#### 4k. Replication and physics changes in 2026 (moving targets)
- **Improved Physics Replication** fixes parts left floating when a final position update is lost. — [DevForum, 4 May 2026](https://devforum.roblox.com/t/heads-up-upcoming-rollout-of-improved-physics-replication/4618365), [DevForum, 9 Jun 2026](https://devforum.roblox.com/t/upcoming-improvements-to-physics-replication/4675512)
  - First rollout 4 May 2026, rolled back the next day.
  - Opt-in from 15 Jun 2026 through `Workspace.ImprovedPhysicsReplication`.
  - A Dec 2026 update plans to make it the default on "January 11" (year not stated; probably 2027).
- **Next Generation Replication.** Still beta. Developers report rubber-banding when a player's CFrame is set, and server writes being applied repeatedly. — [DevForum](https://devforum.roblox.com/t/workspacenextgenerationreplication-causes-rubberbands-when-manipulating-a-players-cframe/4795364), [DevForum](https://devforum.roblox.com/t/nextgenerationreplication-a-single-server-write-to-a-client-owned-object-is-delivered-and-applied-many-times/4779616)
- **Next Generation Physics Solver** [secondary source only]. Reportedly a Studio beta from **2 Dec 2026**, aimed at unstable mechanisms. It is slower for now, enabled with `Workspace.NextGenerationPhysicsSolver`, and not yet available in live games. — [Cinevva news](https://app.cinevva.com/news/2026-12-04-roblox-physics-solver-studio-beta)

#### 4l. Mobile performance budgets
- **Rendering budget.** Roblox's example baseline is **under 1,000 draw calls and under 1,000,000 triangles** on your chosen device, with **16.67 ms per frame** at 60 FPS. — [Design for performance](https://create.roblox.com/docs/en-us/performance-optimization/design.md)
- **Textures and shadows** — [Improve performance](https://create.roblox.com/docs/en-us/performance-optimization/improve.md):
  - Keep large textures around 512×512 and minor ones under 256×256. Texture memory grows with pixel count.
  - Shadows are off below graphics quality 4. Turn off `CastShadow` on small parts and shadows on moving objects.
  - Keep `ReplicatedStorage` lean: put spare vehicle models in `ServerStorage`.
- **Testing.** Studio's emulator is **not accurate for memory**. Test on real low-end Android devices. — [Test on hardware](https://create.roblox.com/docs/en-us/performance-optimization/test-on-hardware.md)

### Inferences

#### Mechanic-by-mechanic fit: MSC/MWC → Roblox
MSC/MWC features are from the [MSC](https://store.steampowered.com/app/516750/My_Summer_Car/) and [MWC](https://store.steampowered.com/app/4164420/My_Winter_Car/) store pages and notes 01–08. The fit ratings are my judgement from the findings above.

| MSC/MWC mechanic | Fit on Roblox | Why, and how to adapt |
|---|---|---|
| Building the car from 100+ (MSC) or about 200 (MWC) loose parts, bolt by bolt | **Medium. Simplify.** | Runtime `WeldConstraint` and assemblies handle attaching (4b), and DragDetector handles carrying (4c). Each bolt as its own part is too costly on 2–4 GB phones (3c, 4l). Use socket points with a bolt counter or progress bar; keep part condition as data. Roblox mechanic sims (Advanced Engine Simulator, Mechanic Legends) show the fantasy works when it is readable (1e). |
| Detailed driving and engine sim (carburettor, fluids, wear) | **Good.** | The maths is cheap and server-side. Start from A-Chassis or NGChassis, or the Racing template for Server Authority. Note that VehicleSeat only drives directly or rigidly connected motors (4a). Default gravity is about 5.6× real at 28 cm/stud, so tune gravity or mass for a realistic feel (4a). |
| Steering wheel and shifter support (MSC) | **Weak.** | Most players are on mobile. Give priority to touch and gamepad through IAS Direction1D/2D; there are known touch-mapping gaps (4i). |
| Survival needs (hunger, thirst, fatigue; MWC body temperature) | **Good.** | Already common on Roblox: A Dusty Trip even sells slower hunger for 149 Robux (1a). Keep rates forgiving; a game is played for up to 60 minutes a day per Discovery's cap (3d). |
| Permadeath (on by default in MSC) | **Poor as a default.** | It works against return-day signals and paid items (3d). Use death that ends a run, with revives (Dead Rails, 99 Nights) and a persistent garage. Offer a "Hardcore" mode, as A Dusty Trip did (3h). |
| Beer, getting drunk, drunk driving | **Bad.** | Alcohol is allowed only in Restricted (18+ verified) games, and the Community Standards ban depicting intoxicated behaviour (see §5). Replace it with non-drug, non-alcohol humour. |
| Smoking and stress relief | **Not allowed.** | Tobacco is banned on every label (§5). |
| Pub slot machine and betting | **Not allowed as a playable mechanic.** | Playable or simulated gambling is banned. A non-interactive prop is allowed at Moderate and up (13+) (§5). |
| Single-player life in a quiet village | **Poor, unless made co-op.** | Discovery rewards co-play days. Every journey hit uses crews of up to 4 per vehicle (3d, 3f, 1b). The single-player MSC ports peak below 300 players (1d). |
| A large world with dozens of km of roads and AI traffic | **Medium.** | 10 km ≈ 35,700 studs [derived]. Streaming (1,024-stud default target), SLIM, and `PauseOutsideLoadedArea` for fast vehicles (4e). AI traffic is moving physics or tweened parts that replicate every frame, so drive it on the client where possible (4d). |
| Day/night and dark winters | **Good.** | Script `ClockTime` and set `GeographicLatitude` for Finland (4f). |
| Weather: snowfall, blizzards, rain | **Good, but build it yourself.** | No official weather system. Use particles with `WindAffectsDrag`, Atmosphere density and Clouds (4f). |
| Icy and snowy roads, ice roads across a frozen lake (MWC) | **Good.** | Terrain Ice (friction 0.02), Glacier (0.05) and Snow (0.3) against Asphalt (0.8). Tune tyre grip with `CustomPhysicalProperties` (4g). Snow ruts and dents need EditableMesh (60k vertex / 20k triangle cap, client budget) or decals (4g). |
| Physical items everywhere (groceries, crates, tools) | **Medium.** | DragDetector works on every device (4c), and the sleep system helps resting items (4d). But every client-owned loose item is a possible exploit (4j), and many awake items cost CPU on phones. |
| Saving the whole car and world state | **Good.** | 4 MB per key is plenty for a car of about 200 parts stored as compact records [derived]. Use `UpdateAsync`, a 180-second autosave, versions and session-locking discipline (4h). |
| Multiplayer car physics that can't be cheated | **Hard but possible.** | Server Authority is fully released but needs beta Next Generation Replication, and its known issues include mobile clients lagging behind desktop for fixes (4j). Without it, give the driver ownership and validate on the server (4j). |

### Gaps
- No official Roblox numbers for physics replication rate, per-player bandwidth, or mobile memory limits in MB were found.
- Whether the A-Chassis "sound exploit" (Jan 2026) has been fixed is unknown.
- How well A-Chassis works with Server Authority, Improved Physics Replication and the new physics solver is unknown.
- The new physics solver's details come from a secondary source; no official DevForum post was read.
- Whether EditableMesh content replicates from server to clients: the docs are silent, and a developer reported that it does not.
- There is no official guidance on large worlds (precision far from the origin, or recommended map sizes).

---

## 5. IP, legal and content rules: what can't be copied from MSC/MWC, and what Roblox will not allow

### Takeaway
**Copy the mechanics, not the expression.** These are free to use:
- building a car part by part;
- survival meters;
- run-based death;
- a rural setting.

These belong to Amistech or third parties and must be original:
- the names, logos, the Satsuma and other car models, characters, place names, map, music and overall look;
- real car brands.

Roblox enforces takedowns through DMCA and its Rights Manager, and it also deprioritizes look-alike games. Separately, Roblox's content rules **ban tobacco, playable gambling and depictions of intoxication**, and allow alcohol only in 18+-verified Restricted games.

### Cited Findings

#### 5a. What is protected in MSC/MWC
- **Developer and dates.** Amistech Games (Johannes and Kaarina Rojola). My Summer Car: Early Access 24 Oct 2016, full release 8 Jan 2025. My Winter Car: announced 29 May 2020, Early Access 29 Dec 2025. — [Wikipedia](https://en.wikipedia.org/wiki/My_Summer_Car)
- **Distinctive expression to avoid** — [Wikipedia](https://en.wikipedia.org/wiki/My_Summer_Car):
  - the game names and logos;
  - the **Satsuma AMP** (modelled on the Datsun 100A) and its 3D model;
  - the **Corris Rivett** (modelled on the Ford Taunus TC);
  - characters such as **Teimo** and **Fleetari**;
  - place names (for example Peräjärvi);
  - music by the credited composers.
- **Real car brands** such as **Datsun and Ford** are third-party trademarks. Roblox acts on trademark notices that include a registration country and number. — [IP Guidelines](https://create.roblox.com/docs/en-us/production/publishing/ip-guidelines.md)
  - Big Roblox car games license brands: Driving Empire uses licensed brands, and Greenville runs a licensed Volkswagen event. — [API](https://games.roblox.com/v1/games?universeIds=371263894,1769712451,605887098,1202096104,274816972)
- **No takedowns found.** No trademark registration for "My Summer Car" and no Amistech takedowns or statements about clones were found. Four Roblox games named "My Summer Car" are still live (one credits Amistech; one group owner uses the name "Fleetarii") (§1d).
  - A search snippet suggested a related Roblox profile claims car meshes came from the original game [snippet, unverified]. The profile API returned no description to confirm it. — [users API](https://users.roblox.com/v1/users/139733783)

#### 5b. The legal principle
- **US statute.** US copyright law excludes any "idea, procedure, process, system, method of operation". — [17 U.S.C. §102(b)](https://www.law.cornell.edu/uscode/text/17/102)
- ***Tetris Holding v. Xio* (D.N.J. 2012).** Tetris's rules were not protected, but copying its visual expression and trade dress was infringement. — [Wikipedia summary](https://en.wikipedia.org/wiki/Tetris_Holding,_LLC_v._Xio_Interactive,_Inc.)
- **Roblox says the same.** Roblox's guidelines state that copyright protects expression, not facts or ideas, and that infringement can happen even without monetization, credit or intent. — [IP Guidelines](https://create.roblox.com/docs/en-us/production/publishing/ip-guidelines.md)

#### 5c. Roblox's IP machinery
- **DMCA process.** Takedowns follow the DMCA, with counter-notices. Content is generally restored within 14 business days unless the claimant sues. Repeat infringers can be suspended. — [IP Guidelines (updated 18 Dec 2026)](https://create.roblox.com/docs/en-us/production/publishing/ip-guidelines.md)
- **Rights Manager.** Rights holders verify ownership and file removal requests with up to 250 links per request. — [Rights Manager](https://create.roblox.com/docs/en-us/production/publishing/rights-manager.md)
- **Proactive removal.** Roblox may delete or archive suspected infringing assets on its own initiative. — [Community Standards](https://about.roblox.com/community-standards)
- **License Manager.** Rights holders can license their IP to creators, with a 0–95% revenue share, a minimum DAU requirement (over 1,000 or over 25,000) and a maximum maturity rating. — [License Manager](https://create.roblox.com/docs/en-us/ip-licensing/license-manager.md)
- **Misleading or duplicative content.** Content or metadata that is misleading, duplicative or confusingly similar, used to drive discovery, is banned. — [Community Standards](https://about.roblox.com/community-standards)
  - Look-alike games and mismatched metadata lose recommendations. — [Discovery](https://create.roblox.com/docs/en-us/discovery.md)

#### 5d. Takedown precedents
- **Pokémon Brick Bronze:** removed in April 2018, reportedly after Nintendo raised concerns. — [Wikipedia list](https://en.wikipedia.org/wiki/List_of_Roblox_games)
- **Notoriety:** removed on 23 Sep 2023 after a DMCA notice from Starbreeze. It returned under licence on 16 Dec 2024. — [Wikipedia list](https://en.wikipedia.org/wiki/List_of_Roblox_games)
- **NMPA music lawsuit:** filed in June 2021, seeking $200M, and dropped in September 2021 in favour of a partnership. — [Wikipedia](https://en.wikipedia.org/wiki/Roblox)
- **"Oof" death sound:** replaced in July 2022 after a dispute, then reinstated in July 2025. — [Wikipedia](https://en.wikipedia.org/wiki/Roblox)

#### 5e. Content rules that collide with MSC's humour
- **Alcohol.** Only the **Restricted** label allows it: "the presence of alcohol", with beer or wine bottles given as acceptable examples. — [Content ratings](https://create.roblox.com/docs/production/promotion/content-maturity)
  - Restricted games are open only to **age-verified 18+** users, and servers restart to remove anyone else.
  - Under-18 users stopped seeing Restricted games in search on **6 Nov 2025**. The requirement then rose from 17+ to 18+. — [DevForum](https://devforum.roblox.com/t/updating-age-requirements-for-experiences-with-%E2%80%98restricted%E2%80%99-content-maturity-label/3905863)
- **Intoxication.** The Community Standards list "depictions of intoxicated behavior" from alcohol or drugs among prohibited content. They refer Restricted games to a separate policy, which was not readable. — [Community Standards](https://about.roblox.com/community-standards)
  - The 2023 launch of 17+ games allowed the presence of alcohol but **banned alcohol-labelled assets** such as beer cans and labelled bottles. It did not address intoxication. — [DevForum, 20 Jun 2023](https://devforum.roblox.com/t/create-experiences-for-people-17-and-older-on-roblox/2432184)
  - The 2026 docs now list beer bottles as acceptable at Restricted, so the policy has loosened since 2023.
- **Tobacco and drugs.** Prohibited on every label. Fantasy items that mimic real drugs are also banned. — [Content ratings](https://create.roblox.com/docs/production/promotion/content-maturity), [Community Standards](https://about.roblox.com/community-standards)
- **Gambling.** Playable or simulated gambling (including interactive slot machines) is banned on every label. Gambling props and casino settings are allowed only at Moderate and up, for players 13+. — [Content ratings](https://create.roblox.com/docs/production/promotion/content-maturity)
- **Language.** Mild profanity ("Damn") is allowed. Strong language is Restricted only. — [Content ratings](https://create.roblox.com/docs/production/promotion/content-maturity)
- **Self-harm.** Content depicting suicide or self-harm is prohibited. — [Community Standards](https://about.roblox.com/community-standards)
  - Note 01 says MSC has an optional suicide scene. — [01_msc_history_development_tech.md](01_msc_history_development_tech.md)
- **Violence.** Moderate allows moderate violence and light realistic blood. Restricted allows strong violence and heavy realistic blood. Extreme gore is banned on every label. Vehicles count as non-human targets, but humans inside a vehicle count as human targets. — [Content ratings](https://create.roblox.com/docs/production/promotion/content-maturity)
- **Paid random items.** Odds must be shown as percentages totalling 100% before purchase. Players whose `PolicyService` flags restrict paid random items need a non-random alternative. Ads may not grant random items. — [Paid random items](https://create.roblox.com/docs/en-us/production/monetization/paid-random-items.md)

### Inferences
- **Name and branding.** Choose an original name and avoid "Summer Car" or "Winter Car" in the title or keywords. That avoids both a trademark claim and the misleading-metadata penalty.
  - Existing "My Summer Car" Roblox ports surviving is not evidence of permission. They are too small to have drawn action.
- **Cars.** Design an original 1970s-style compact car instead of a Satsuma or Datsun lookalike. Use fictional brands unless you go through brand licensing; big Roblox car games do license brands.
- **The setting.** A Finnish rural setting is free to use. MSC's specific towns, map layout, NPC names, jokes and in-game radio tracks are not.
  - Licence or commission original music. The NMPA case shows music rights are actively enforced on Roblox.
- **Replacing the vice mechanics.** A whole category of MSC humour (beer, kilju or vodka, drunk driving, cigarettes, the slot machine) cannot be used in a Moderate-rated game. Even at Restricted (18+ only), drunkenness itself may be banned.
  - Replace it with Roblox-safe comedy: car mishaps, mishaps with farm animals, sauna, sausages, coffee, and fixing NPCs' broken things.

### Gaps
- Roblox's Restricted Content Policy page could not be read, so it is unconfirmed whether intoxication can be shown at Restricted.
- The Roblox Help Center (Community Standards and Rules of Conduct) returned HTTP 403.
- No trademark registrations for Amistech were checked in the USPTO, EUIPO or Finnish (PRH) registers.
- No Amistech statements about clones or fan games were found.
- No Nintendo, Sega or anime-IP takedowns from 2024–2026 were documented.
- The launch dates of Rights Manager and License Manager were not found.

---

## Takeaways for a Roblox developer
1. **Build a co-op trip, not a solitary life sim.** A crew of up to 4 per vehicle, a clear destination or end goal, and a reason to stop (loot, sell, jobs, hazards). This is the only MSC-adjacent format proven at scale on Roblox: A Dusty Trip (2.69B visits), Dead Rails (1M concurrent), Road to Area 51 (145.7K concurrent in 5 weeks).
2. **Own a niche no one has filled.** Winter driving, real (simplified) car assembly and a Finnish rural setting are not taken: winter trip clones peak at 1.8K or less. Discovery penalises look-alikes, so avoid copying A Dusty Trip's desert, Dead Rails' train or My Summer Car's branding.
3. **Make it readable rather than deep.** Assembly through socket points and drag-and-drop (DragDetector), not individual bolts. The best-reviewed PC MSC-likes are "MSC without the misery", and Roblox's typical device is a 2–4 GB Android phone.
4. **Change how death works.** End the run on death, sell revives, and keep the garage and unlocks. Offer permadeath as an optional Hardcore mode.
5. **Rework the content.** No alcohol, drunkenness, tobacco, playable gambling or strong language if you want the 13+ (Moderate) audience.
6. **Engine stack (Dec 2026):**
   - A-Chassis or a custom constraint chassis.
   - Streaming with `PauseOutsideLoadedArea` and SLIM for distant scenery.
   - Terrain Snow, Ice and Glacier with tuned tyre friction.
   - IAS for input, with touch driving tested early.
   - `UpdateAsync` one-key-per-player saves.
   - Decide early on Server Authority (released, opt-in, relies on beta replication) versus giving the driver network ownership plus server-side checks.
7. **Monetise like the tolerated hits:** cheap convenience passes (tools, a bigger trunk, a radio), revives, cosmetic paint and parts, and private servers. Weapon and vehicle power passes draw pay-to-win backlash. Any loot crate needs odds disclosure.
8. **Plan seasonal content updates every few weeks.** That is how A Dusty Trip stayed relevant for almost three years. Mechanic sims without updates lose 40–60% of players in a month.

## Gaps and unverified claims
- **A Dusty Trip.** The 573K and 500K+ peaks are community claims only; trackers show 58K (Jul 2024) and 50.4K (Dec 2024) with incomplete coverage. The original developer and the details of the ownership change are unknown.
- **Dead Rails.** The reasons for its decline and its update history are unsourced.
- **YouTube.** Almost no video titles, view counts or dates could be checked. The search quota ran out, and video pages were not readable.
- **Roblox analytics.** RoMonitor all-time peaks are missing; it needs JavaScript. All Roblox peaks here are RoWatcher figures for the last 400 days unless stated.
- **PC sales.** Gamalytic and VG Insights estimates are missing. SteamSpy owner ranges are stale for 2025–26 games, and SteamDB was blocked.
- **Roblox audience.** There is no 2025–26 device split (the latest public split is 2024's 80% mobile, 17% PC, 3% console via PocketGamer.biz), no per-game age or session data, and the $0.0038 DevEx base rate comes from a news snippet.
- **Engine, conflicting or secondary:**
  - Whether IAS player scripts are on by default: the docs say yes, the June 2026 post says opt-in until early 2027.
  - Whether Tools are supported under Server Authority: the full-release post and the docs disagree.
  - The Next Generation Physics Solver: secondary source only.
  - The year of the planned "January 11" default-on for Improved Physics Replication.
  - Whether EditableMesh replicates.
  - The status of A-Chassis's Jan 2026 sound exploit.
- **Policy.** The Restricted Content Policy (whether intoxication is allowed at 18+) could not be read, and the Roblox Help Center returned 403.
- **IP.** No trademark search was run for "My Summer Car". No Amistech statement on clones was found. The claim that a Roblox port reuses original MSC meshes is a single unverified search snippet.
