# My Summer Car (MSC): bugs, performance, criticism and how players and the developer responded (Researcher #5)

Snapshot date: **20 December 2026**. Everything was checked against sources on that day unless a date is given.

**How this was researched (read this first)**
- **Primary sources:** the Steam store page and Steam's own data endpoints, fetched 20 Dec 2026 ([store](https://store.steampowered.com/app/516750/My_Summer_Car/), [review histogram](https://store.steampowered.com/appreviewhistogram/516750?l=english&review_score_preference=0), [Deck report](https://store.steampowered.com/saleaction/ajaxgetdeckappcompatibilityreport?nAppID=516750)). I also used all 36 developer announcements that Steam's news API returns (54 feed entries, because early posts appear twice), dated 26 Oct 2016 to 21 Sep 2025 ([news API](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=516750&count=1000&maxlength=0&feeds=steam_community_announcements), [news hub](https://store.steampowered.com/news/app/516750)), the developer's own forum posts, and the official site ([amistech.com/msc](http://www.amistech.com/msc/)).
- **Community sources** (labelled as such below): Steam forum threads, mod pages on GitHub and Nexus, and player reviews.
- **My own counts:**
  - (a) 619 unique English negative reviews and 287 positive ones, taken from Steam's "most helpful all-time" and "most helpful past year" lists and coded by keyword.
  - (b) 280 thread titles from the Steam **Bug Reports** forum. These are threads last active between 5 Jul 2025 and 8 Dec 2026, coded by hand.
  - Treat both as rough indicators, not a census.
- Patch-note links use Steam's announcement redirect, `steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/<id>`. Dates are written DD.MM.YYYY, as the developer writes them.
- Blocked or unreachable: PCGamingWiki (Cloudflare), Reddit, Kotaku, Destructoid and Ilta-Sanomat. The shared web-search budget ran out partway through, so some leads could not be followed up (see the last section).

---

## 1. Technical problems: what breaks, how often, and on what hardware

### Takeaway
The biggest *technical* problem is **state persistence**. Saves fail or get lost, bolted parts drop off or bolts reset after loading, and items or vehicles vanish. Together that is about 14% of recent bug threads and the most damaging category for players.

Next come **Unity-physics weirdness**, which the developer half-jokingly lists as a feature, and **CPU-bound frame rates**. On mid-range PCs the game often runs at 25–40 fps once the car is built. Software crashes exist, mostly at launch, but they are rarely the reason people leave a negative review (about 1%).

### Cited Findings

#### 1.1 Ranked catalogue of current problems, by how often players raise them

The bug-thread column covers 280 Steam Bug Report threads active between Jul 2025 and Dec 2026, coded by me ([forum](https://steamcommunity.com/app/516750/discussions/0/)). The review column covers 619 English negative reviews ([reviews](https://steamcommunity.com/app/516750/reviews/)). Categories overlap in the review coding.

| Rank | Problem cluster | Bug threads (n=280) | Negative reviews mentioning it (n=619) | Typical symptoms reported (community unless marked) |
|---|---|---|---|---|
| 1 | **Persistence (saves, reset after load, lost items)** | **40 (14.3%)**: 22 save not saving, lost or reset; 7 parts or bolts reset after load; 11 items or vehicles vanished | 3.4% lost save or progress; 1.8% save-system friction | Game "not saving"; save disappears; fuel tank, doors or engine parts fall off after every save; all bolts undone; wheels never generated in a new save; fish vanish from the fridge after a save |
| 2 | NPC, shop, jail and quest *logic* bugs | 44 (15.7%): 14 shop-related (Teimo/Fleetari stock), 8 jail or fines | 4.5% jail or police | Teimo's store not refreshing stock; can't buy an engine block or pistons; several "Jail" reports; sewage-dumping fines firing wrongly or unusually high; an NPC who never calls |
| 3 | Car won't start, gears won't engage, "unknown malfunction" (often a build mistake) | 28 (10.0%) | — | Gears popping into neutral after 2–3 seconds; carburettor problems (a 12-reply thread); can't shift gears |
| 4 | Assembly and interaction (can't attach, remove or pick up a part) | 23 (8.2%) | 10.0% controls, interaction or UI | Can't install the steering column; can't remove the radio or back shelf; fallen engine parts can't be picked up; reviews say parts must be placed "pixel-perfect" |
| 5 | Graphics, audio, UI | 24 (8.6%) | — | Shadow bug; total darkness; radio silent after sleeping; main-menu news returns a 404 error |
| 6 | Software crashes, launch failures, freezes, black or grey screens | 23 (8.2%) | 1.1% | Crash after the launcher's resolution screen; crash on Continue; crash when saving |
| 7 | Steering wheel, force feedback, shifter binding | 14 (5.0%) | — | Can't assign wheel axes (32-reply thread); can't bind shifter (17 replies); weak or missing force feedback on Fanatec, Moza and other wheels |
| 8 | Physics (flying, flipping, falling through the world, collisions) | 10 (3.6%) | **10.3%** | Falling off the map; steering-wheel cover flying away while driving; generic "collision bugs"; standing up through a tractor roof |
| 9 | Mod and third-party tool problems | 10 (3.6%) | 7.9% say mods or editors are needed | MSC Editor problems (mostly Russian-language threads); MSCLoader not showing mods; the WreckMP multiplayer mod not working |
| 10 | Softlocks | 4 (1.4%), plus 1 counted under saves | — | Grey screen after being punched; stuck in the bathroom after saving; leaning to answer the phone softlocks |
| 11 | Performance | 3 (1.1%) | 2.1% | "Stuck at 20 fps", "very low FPS" |
| — | Linux | 1 | — | Keyboard input problems on Linux |
| — | Unclear ("help", "bug") / minor exploits and oddities | 28 + 28 | — | — |

Source note: the review keyword counts are mine, from Steam's public review lists ([reviews](https://steamcommunity.com/app/516750/reviews/)). The thread counts are mine, from the [Bug Reports forum](https://steamcommunity.com/app/516750/discussions/0/), pages 1–20 as of 20 Dec 2026.

#### 1.2 Saves: format, corruption and loss
- **Save technology.** Saves use the Unity plugin **EasySave 2**. The community save editor MSCEditor exists to parse these files, can make a backup on every save, can teleport stuck objects and can "identify problems with your car" ([MSCEditor README](https://github.com/durkhaz/MSCEditor)).
  - Files live in `AppData\LocalLow\Amistech\My Summer Car` (community: the [Nov 2016 save thread](https://steamcommunity.com/app/516750/discussions/0/215439774872088824) walks through the AppData, LocalLow and Amistech folders).
  - Restoring a backup is fiddly. In 2018 a player who died in permadeath renamed an MSCEditor backup to `defaultES2File.txt`, but the game still forced a new game until the file extension was fixed as well, as MSCEditor's author pointed out ([thread](https://steamcommunity.com/app/516750/discussions/2/1742227264206237045)).
  - Named files include `defaultES2File.txt`, `items.txt` and `meshsave.txt`. The developer has told players to delete `items.txt` to clean up item mess after an update ([dev thread, 25 Jul 2017](https://steamcommunity.com/app/516750/discussions/2/1458455461497273517/)) and to delete `meshsave.txt` after the Satsuma model changed ([patch 18.08.2018](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/2444779293768752489)).
- **The developer removed save encryption** two days after launch "to possibly help save/load issues" and advised players to back up saves ([patch 28.10.2016](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/212060165296469633)).
  - In 2017 he added *encrypted* car and house keys and warned that save-editing them would break them completely ([patch 24.10.2017](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/3111284858387987834)).
- **Saves silently not sticking** (community, Nov 2016). Saving at the toilet showed "saving…" but the game reverted on reload. The reported causes were read-only flags on the save file or its parent folders, plus possible antivirus blocking. Unticking read-only fixed it for the original poster ([Steam Bug Reports thread](https://steamcommunity.com/app/516750/discussions/0/215439774872088824)).
  - The same symptom was still reported in Apr 2024. Every save reloaded to Monday with money and stats reset, some parts went back to the garage, and the read-only flag kept returning. That player had used MSCEditor before the problem began ([thread](https://steamcommunity.com/app/516750/discussions/2/6690735095224413148)).
- **Corruption after a crash or forced shutdown** (community, Sep 2020). The game froze while loading, and afterwards there was no Continue option. The save file showed an EasySave "Load failure at offset" error, and the player's editor backup also failed to load ([thread](https://steamcommunity.com/app/516750/discussions/2/2942496178845195192)).
  - In the same thread, one poster says deliberately crashing the game at the death screen, to dodge permadeath, can corrupt the save in the middle of writing it.
  - MSCEditor's author warns players not to open save files in a text editor and re-save them, because that destroys them.
- **Updates regularly reset parts of existing saves.** These are primary warnings in the patch notes:

| Patch | What got reset or removed in existing saves |
|---|---|
| [19.12.2016](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/91593398114561214) | Car body paint might reset |
| [Jul 2017 dev thread](https://steamcommunity.com/app/516750/discussions/2/1458455461497273517/) | Store items (juice, beer, fluids, etc.) might refill and reappear in a mess |
| [24.10.2017](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/3111284858387987834) | Battery respawns in the garage; cigarettes reset to 20 |
| [05.12.2017](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/2152021858915498437) | Tyre-system change: all aftermarket tyres might be lost |
| [23.02.2018](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/2361446846770050715) | Batteries, extinguishers and oil filters reset to the store; clutch cover plate respawns |
| [30.04.2018](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/2394103650902724483) | All spark plugs removed; batteries reset |
| [18.08.2018](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/2444779293768752489) | Delete `meshsave.txt`; valve settings changed |
| [24.10.2018](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/2403127338426141116) | Fan belt "might be gone" |
| [09.05.2019](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/2405396896208227983) | Vehicle keys and phone number reset; engine-part wear reset; **new save recommended** |
| [29.05.2020](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/3142896212092326924) | Game settings reset; headlight assembly reset |
| [20.01.2025](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/1789039014469169) | Vehicle odometers reset as part of an odometer fix |

- **State-restore bugs the developer fixed:**
  - bolts coming loose after damage followed by quitting without saving ([08.11.2016](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/182787402058821351))
  - removed parts respawning in the shop, and groceries marked as eaten after quitting without saving ([19.12.2016](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/91593398114561214))
  - item spawning reworked because items were "all messed up" after loading; exhaust pipes made *less likely* to fall off on load; a memory leak when loading a car saved upside-down ([29.05.2017](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/1904306757827036965))
  - shopping bags no longer burst open on load ([20.08.2019](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/3556075649737260537))
  - car body damage being saved even when quitting without saving ([15.11.2019](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/3657414904091244288))
  - vehicles stuck in the ground on load ([01.04.2021](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/4023377846274320228))
  - engine block snapping back to the hoist on load ([08.09.2025](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/1809869180152126))
- **Still reported in 2025–26** (community bug titles): fuel tank and muffler fall out after loading; engine parts fall off every two saves; Satsuma doors come off after saving even though they were bolted; some bolts are kept even without saving ([Bug Reports](https://steamcommunity.com/app/516750/discussions/0/)).
  - Reviews describe the car flipping and breaking its windscreen after being saved in the garage (Nov 2026), and a shopping bag, with the items and money in it, vanishing after save and reload (Aug 2022) ([reviews](https://steamcommunity.com/app/516750/reviews/)).
- **Permadeath ("Mortal" mode) deletes the save.** Since [29.05.2020](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/3142896212092326924) the save is deleted at the exact moment of death.
  - Before that, players say you could quit before the death "newspaper" screen and keep the save ([thread, 2021](https://steamcommunity.com/app/516750/discussions/2/2950411088497410135)).

#### 1.3 Crashes
- Crashes are 23 of 280 recent bug threads. Most are launch crashes: the game dies right after the launcher's resolution and quality screen, or when pressing Continue ([Bug Reports](https://steamcommunity.com/app/516750/discussions/0/); example: [Jan 2025 thread](https://steamcommunity.com/app/516750/discussions/0/600767415367799677/)).
  - A reply in that Jan 2025 thread reports the game crashing on every save attempt, costing an hour of play, with and without mods.
- **Possible regression:** three separate threads (7–14 Sep 2025) report a crash at 20:00 in-game time, just after the [08.09.2025 update](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/1809869180152126).
  - The developer then shipped hotfixes v.250908-02 and -03. Their notes cover the radio turning on at load, the new computer game, hotwiring, AI boat waypoints and fish-trap logic, but **not** a 20:00 crash ([pinned update thread](https://steamcommunity.com/app/516750/discussions/2/591781816976885457/)). Whether it was fixed is unknown.
- An access-violation crash (0xc0000005) thread from Mar 2023 got no developer reply. Users blame MSCLoader or outdated drivers (community; [thread](https://steamcommunity.com/app/516750/discussions/0/3790381090376468942)).
- **Crash fixes by the developer:**
  - Radio song import moved into the main menu to help loading problems ([24.11.2016](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/91591419809175632)).
  - A fix for the force-feedback plugin crashing the game when no FFB controller was attached ([29.05.2017](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/1904306757827036965)).
  - Updated Steamworks.NET wrapper ([01.04.2021](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/4023377846274320228)).
- Only about 1% of 619 negative reviews mention software crashes. One Jul 2026 negative review says crashes are common and cost the player progress several times ([reviews](https://steamcommunity.com/app/516750/reviews/)).

#### 1.4 Physics glitches (flying, exploding, falling through, stuck)
- **The developer's own feature list** on the official site includes physics bugs, alongside "PC-only game" ([amistech.com/msc](http://www.amistech.com/msc/)).
- **Physics failures acknowledged in patch notes** (primary):

| Patch | Physics problem acknowledged |
|---|---|
| [28.10.2016](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/212060165296469633) | The septic truck's hose could fling the truck into the sky; the hose now detaches under too much force. A "phantom hit-and-run death" got a possible fix |
| [30.10.2016](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/212060165302805241) | Respawner added for vehicles that fall out of the map |
| [08.11.2016](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/182787402058821351) | Racing radiator floated after removal; windscreen shattered after repair |
| [24.11.2016](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/91591419809175632) | Satsuma lost tyre grip when loaded on asphalt; items dropped into the sewage well now respawn at the landfill |
| [19.12.2016](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/91593398114561214) | The home road's "death bump" fixed; gauges shattering the windscreen |
| [13.03.2017](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/75838332271222106) | Car-pushing system rewritten; the developer jokes it may still be glitchy |
| [17.04.2017](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/75841595763002940) | Terrain levelled so vehicles stop sliding into the lake; warning that driving the moped *inside* another vehicle kills you; towed vehicles didn't collide properly |
| [29.05.2017](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/1904306757827036965) | Van and moped could explode from the auto-clutch starter helper; moped vanishing |
| [23.02.2018](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/2361446846770050715) | Random "ghost bumps" on the highway |
| [30.04.2018](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/2394103650902724483) | Tyre raycasts hitting fender-flare colliders |
| [15.11.2019](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/3657414904091244288) | Slot machine flying off the map; held objects keeping their velocity when dropped at speed; Satsuma deformation turned off while stationary |
| [29.05.2020](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/3142896212092326924) | Invisible collision point at the Satsuma's front-left fender; AI rally cars flying out of the map; tractor and combine driving underwater |
| [30.12.2024](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/1786573930972625) | Pistons turning invisible; "attempt to improve" truck collision safety |

- **Community examples still raised in 2025–26 reviews** ([reviews](https://steamcommunity.com/app/516750/reviews/)):
  - touching the Satsuma's body can fling the player, or lift and flip the car, sometimes shattering the windscreen
  - the moped often isn't upright when you get on
  - dropped items clip into furniture and walls, then get launched or lost
  - lining up the engine on the hoist for the mount bolts is "pixel-perfect" work, and one player had the car flip and fly off while trying
  - a long-standing "bouncing car" and constant background collision sound
- A 2022 suggestions thread lists:
  - items falling through the ground and not reappearing at the landfill
  - wheels left with Fleetari vanishing
  - AI that never yields
  - 25–30 fps on mid-to-high hardware

  The developer replied in that thread (see §2) ([thread](https://steamcommunity.com/app/516750/discussions/1/3185739394662311226/)).

#### 1.5 AI traffic and NPC problems
- **Fixes in patch notes:**
  - fewer AI cars drifting into the oncoming lane towards the player ([18.08.2018](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/2444779293768752489))
  - highway AI behaviour adjusted, and the bus can now overtake and brake ([12.08.2021](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/4516534149055559856))
  - police checkpoint areas made safer ([30.12.2024](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/1786573930972625))
  - highway AI should now avoid parked player vehicles ([08.09.2025](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/1809869180152126))
- **Community, 2017:** a 52-hour German bug list (translated) says NPC cars sometimes start "overtaking" when the player is oncoming, which plays out as a head-on ram ([thread](https://steamcommunity.com/app/516750/discussions/0/1471967615854877018/)).
  - The same list reports doors, jacks, hoists and flashlights resetting on load, bags unpacking themselves, and trailers detaching on load.

#### 1.6 Performance (FPS, CPU-bound behaviour, stutter, loading, memory)
- **The store itself warns that high single-core CPU performance is required**, under both minimum and recommended specs ([store](https://store.steampowered.com/app/516750/My_Summer_Car/)).
- **Frame rates reported by players** (community):

| Date | Hardware | Reported frame rate | Source |
|---|---|---|---|
| May 2018 | i5-6402P, GTX 1060 3GB, 8GB | about 40 fps while driving, whatever the settings | [thread](https://steamcommunity.com/app/516750/discussions/2/1696046342865228326/) |
| May 2018 | FX-8370, GTX 970 | 60 most of the time, dips to 40 or the high 20s | same |
| May 2018 | FX-8350, GTX 1050 | 60 before the Satsuma is built, **40 after** | same |
| May 2018 | i7-8700K, GTX 980 Ti | solid 60 | same |
| May 2018 | FX-6300 at 4 GHz / Phenom II X6 / Pentium G2120 | 30–57 / 25–47 / 18–46 | same |
| undated README | Ryzen 7 1800X, 16GB | about **25 fps once the Satsuma is built**; 50s with the KruFPS mod | [KruFPS](https://github.com/Krutonium/KruFPS) |
| Apr 2020 | GTX 1050 | 60 in 2019, 40 at lowest settings in 2020; the MOP mod raised 35 to 55–60 | [thread](https://steamcommunity.com/app/516750/discussions/2/2138589033213987498/) |
| Apr 2022 | Ryzen 5 1400, GTX 1060 | 80% CPU in game, 30–45% in the main menu | [thread](https://steamcommunity.com/app/516750/discussions/2/5456682769566050903/) |
| Apr 2022 | i9-9900K, 4K | locked 60; under 20% *total* CPU because one core is saturated | same |
| Jan 2025 | Xeon E5-2689, GTX 1650 | 40 max at minimum settings without MOP | [thread](https://steamcommunity.com/app/516750/discussions/2/600767308647919678/) |
| Jan 2025 | i5-13400F, RTX 4070 / Ryzen 7 5800X3D | stable 60 with V-Sync / 200+ fps, both without mods | same |
| Jul 2026 (review) | "good hardware" | about 30 fps or lower without performance mods | [reviews](https://steamcommunity.com/app/516750/reviews/) |

- **Causes players give** (community, unverified):
  - only one or two CPU threads are used, and the physics runs on a single core ([2018](https://steamcommunity.com/app/516750/discussions/2/1696046342865228326/), [2022](https://steamcommunity.com/app/516750/discussions/2/5456682769566050903/))
  - about a 20 fps drop once the Satsuma is assembled, especially after wiring
  - loose clutter (empty containers, food packs, beer cases) costs frames, so players dump it in the landfill pit, which deletes it on save/load
  - FPS falls the longer you play, and reloading helps ([2020](https://steamcommunity.com/app/516750/discussions/2/2138589033213987498/))
- **The developer's own performance work** (primary):

| Patch | Performance change |
|---|---|
| [24.11.2016](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/91591419809175632) | Collisions turned off on car parts once they are bolted tight |
| [29.05.2017](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/1904306757827036965) | Physics step calculation changed for accuracy below 40–50 fps |
| [31.07.2017](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/2093463643466112953) | Garbage pit added, which destroys empty store items |
| [04.09.2017](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/2095718613781297180) | Bolt materials optimised |
| [30.04.2018](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/2394103650902724483) | 64-bit build, for "better memory usage" |
| [18.08.2018](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/2444779293768752489) | FPS slowdown fixed when objects were under the Satsuma's wheels |
| [24.10.2018](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/2403127338426141116) | Roll-down windows on every vehicle, except passenger sides "for performance" |
| [20.08.2019](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/3556075649737260537) | Rally timing switched to FPS-based, so slow PCs post better stage times |
| [15.11.2019](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/3657414904091244288) | "Hopefully optimisation" across many car parts |
| [10.01.2022](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/4224939386890972197) | Converted to DX11, which "might increase performance" |

- **Memory and loading:** the 64-bit switch was framed as a memory improvement ([30.04.2018](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/2394103650902724483)). I found no reliable load-time measurements.

#### 1.7 Minimum and recommended specs versus what players actually get
| | Minimum | Recommended |
|---|---|---|
| OS | 64-bit Windows 7, 8 or 10 | same |
| CPU | 3 GHz dual core | Intel Core i5 or AMD equivalent |
| RAM | 6 GB | 8 GB |
| GPU | Nvidia GTX 960 | Nvidia GTX 1070 |
| DirectX | 9.0 | 9.0 |
| Disk | 1 GB | 1 GB |
| Note | High single-core CPU performance required | same |

Source: [Steam store, fetched 20 Dec 2026](https://store.steampowered.com/app/516750/My_Summer_Car/).
- **Outdated parts of the listing:**
  - It still says DirectX 9, although the main build has been DX11 since [10.01.2022](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/4224939386890972197).
  - It still lists Windows 7 and 8, while the store's own footnote says the Steam client has supported only Windows 10 and later since 1 Jan 2024 ([store](https://store.steampowered.com/app/516750/My_Summer_Car/)).
- **Reality versus the specs:** the GPU barely matters, and CPU single-thread speed decides the frame rate. A recommended-spec "Core i5" from 2016 gave about 40 fps in 2018 ([thread](https://steamcommunity.com/app/516750/discussions/2/1696046342865228326/)).

#### 1.8 Compatibility (Windows builds, Linux and Proton, Steam Deck, controllers)
- **64-bit since 30.04.2018,** with the old 32-bit build still selectable through Steam betas ([patch](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/2394103650902724483)).
- **DX11 since 10.01.2022;** the developer said a DX9 build would be offered "if there is a need" ([patch](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/4224939386890972197)).
- **Platforms:** Windows only on the store. The official site lists the game as PC-only ([site](http://www.amistech.com/msc/)). I found no developer statement on Linux or Mac.
- **ProtonDB (community Linux reports): Gold.** Score 0.79 from 166 reports, "strong" confidence. Best-reported and trending tier is Platinum ([ProtonDB API](https://www.protondb.com/api/v1/reports/summaries/516750.json), [page](https://www.protondb.com/app/516750)).
- **Steam Deck: "Playable"** (Valve category 2 of 0–3). The flagged issue is that text input does not open the on-screen keyboard automatically. Valve's checks pass the default controller configuration, text legibility and default-settings performance. SteamOS and Steam Machine ratings are also Playable ([Valve compatibility report](https://store.steampowered.com/saleaction/ajaxgetdeckappcompatibilityreport?nAppID=516750)).
- **Steam features:** the store lists Steam Cloud, achievements, trading cards and Family Sharing ([store](https://store.steampowered.com/app/516750/My_Summer_Car/)). It lists **no Steam Workshop**.
- **Wheels and controllers:**
  - Force feedback was extended to all vehicles ([13.03.2017](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/75838332271222106)).
  - A bug where controller deadzone settings didn't save was fixed ([05.02.2017](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/75835160701221422)).
  - Brake and throttle delay settings and a clutch-precision setting were added ([29.05.2020](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/3142896212092326924)).
  - Axis and shifter binding is still the 7th-largest bug-thread cluster in 2025–26 ([Bug Reports](https://steamcommunity.com/app/516750/discussions/0/)).

### Inferences
- The worst technical failures all come back to one weakness. **Game state lives in thousands of physics objects and per-object scripts rather than one authoritative data model**, so save, load and update can leave the world inconsistent: parts off the car, bolts reset, items gone.
- The developer's own patch notes show him repeatedly patching symptoms such as respawners, "less probable" pipe drops and spawn-logic changes rather than eliminating the cause.
- Performance is bottlenecked on the CPU, not the GPU. The car the player builds is itself the main cost (25 to 40 fps once built), so the game slows down as the player progresses.

### Gaps
- PCGamingWiki's "issues fixed / unresolved" list could not be read (Cloudflare 403), so its Windows-version and other fixes are not included.
- I found no measured load times, RAM-use figures or long-session memory-leak data from a reliable source.
- No developer statement on Linux or Proton was found.

---

## 2. Documented root causes (engine, PlayMaker, physics, solo development)

### Takeaway
The developer himself confirms the game is built on **Unity 5.0 with PlayMaker**, the visual-scripting add-on. He puts the remaining issues down to his own lack of programming skill rather than the tools. In a 9 Mar 2022 forum reply he wrote: **"I am not coder or professional game developer"** ([dev post](https://steamcommunity.com/app/516750/discussions/1/3185739394662311226/)).

The community adds two details: the exact engine build is Unity 5.0.0f4 (a 2015 engine), and the logic is reportedly about 90% PlayMaker state machines.

### Cited Findings
- **Developer statement, 9 Mar 2022,** replying to a request to fix the AI and physics ([thread](https://steamcommunity.com/app/516750/discussions/1/3185739394662311226/)). He:
  - would not blame Unity 5.0 or PlayMaker, but how the designer uses them
  - says the remaining issues are most likely down to his own shortcomings
  - says the quality can't be compared with professionally made games
  - kept the price low for that reason
  - is very happy with the game, so there will be no major changes
  - will still fix what he can
- **Engine version:**
  - The MSCLoader wiki, from the main mod-loader project, says the game uses **Unity 5.0.0f4** ([MSCLoader wiki](https://github.com/piotrulos/MSCModLoader/wiki/How-to-create-and-use-Asset-Bundles)).
  - A player's output log shows Unity 5.0.0f4 with Direct3D 9.0c, from before the 2022 DX11 change. It also shows `PlayMaker.dll` and `HOTween.dll` being loaded ([gist](https://gist.github.com/MaxwellRU/9f62830a70f7de00786e35592141dc93)).
  - A 2024 GamePressure explainer also names Unity 5.0.0 ([GamePressure](https://www.gamepressure.com/newsroom/my-summer-car-console-xbox-ps5-release-explained/z07081)).
  - A community member says the game moved from Unity 4 to 5 in 2015 and that another engine update is unlikely ([thread, Nov 2022](https://steamcommunity.com/app/516750/discussions/2/6118730946115363554/)). That claim is unverified.
- **How heavily PlayMaker is used** (community):
  - One modder estimates the game is about 90% PlayMaker state machines. They say the sheer number of state machines on the Satsuma is what pushes FPS down on CPUs with weaker clock speeds, and that rewriting just the Satsuma's simulation in C# could help a lot ([thread](https://steamcommunity.com/app/516750/discussions/1/3185739394662311226/)).
  - Decompiled code paths shown in a 2022 thread sit under PlayMaker's `HutongGames` action namespace ([thread](https://steamcommunity.com/app/516750/discussions/2/6118730946115363554/)).
- **Physics engine limits** (community):
  - Players attribute the odd physics to the old Unity 5.0 physics and to the developer pushing the engine beyond what it was designed for. They say a port to a newer Unity would mean converting hinges and similar joints, and might not change the physics engine much ([thread](https://steamcommunity.com/app/516750/discussions/1/3185739394662311226/)).
  - Several players in that thread said the unpredictable physics is part of the appeal.
- **Team size:** Wikipedia credits Johannes Rojola ("ToplessGun") as programmer and, with Kaarina Rojola, as designer. Outside contributors did music and voice work ([Wikipedia](https://en.wikipedia.org/wiki/My_Summer_Car)). Most of the GamePressure explainer's reasoning about ports rests on it being a one-person effort ([GamePressure](https://www.gamepressure.com/newsroom/my-summer-car-console-xbox-ps5-release-explained/z07081)).
- **Limited testing** (primary evidence from patch notes):
  - The developer often warned that big updates "might cause some unforeseen issues" and promised quick-fix updates ([08.11.2016](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/182787402058821351), [05.02.2017](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/75835160701221422)).
  - He rushed one update out before the Steam Summer Sale because it carried important fixes ([20.06.2017](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/3044845282405975469)).
  - From 2020 he said fixes would appear first in an Experimental Test Branch ([29.05.2020](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/3142896212092326924)). That branch was still in use in Aug 2025, judging by a bug thread tagged "Experimental 14" ([Bug Reports](https://steamcommunity.com/app/516750/discussions/0/)).
  - One note reads like a spaghetti-logic bug: a steering-wheel bolt was wired to the distributor ([17.04.2017](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/75841595763002940)).
- **Saves:** EasySave 2 files ([MSCEditor](https://github.com/durkhaz/MSCEditor)), with schema changes across updates resetting items (see the table in §1.2). The developer added key encryption to deter save editing ([24.10.2017](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/3111284858387987834)).

### Inferences
- The combination of a pinned old engine, logic spread across per-object PlayMaker state machines and one non-programmer developer explains both the single-core CPU bottleneck and why some bugs survive for years.
- This is inferred from community analysis plus the developer's own admission; no profiler data is public.
- The developer chose to "freeze" the game rather than refactor it (2022 statement; no major changes after 2024). That makes the remaining technical debt permanent for MSC.

### Gaps
- I found no developer statement on the exact Unity build after the 2022 DX11 conversion. 5.0.0f4 comes from community sources, but the developer confirms "Unity (5.0)".
- I found no official breakdown of how much of the game is PlayMaker versus C#.

---

## 3. Fixes: what the developer fixed (with dates), what remains, and community fixes

### Takeaway
During Early Access (Oct 2016 to Jan 2025) the developer shipped steady, terse patch notes that mixed new features, exploit closures and real fixes. After 2021, updates slowed sharply: between Aug 2021 and Dec 2024 the only update was the Jan 2022 DX11 conversion.

Many core problems (persistence, physics, performance) were never fully solved. The community fills the gaps with a mod loader, optimisation mods, a save editor and backup habits.

### Cited Findings
- **Announcements per year** from Steam's news API, deduplicated ([news API](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=516750&count=1000&maxlength=0&feeds=steam_community_announcements)):

| Year | 2016 | 2017 | 2018 | 2019 | 2020 | 2021 | 2022 | 2023 | 2024 | 2025 | 2026 (to 20 Dec) |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Announcements | 7 | 10 | 5 | 4 | 1 | 4 | 1 | 0 | 1 | 3 | **0** |

- **Key milestones and fix-type changes, in date order** (primary; links in §1 where already given):

| Date | What changed (problem-relevant) |
|---|---|
| 24.10.2016 | Early Access launch at $14.99 ([store](https://store.steampowered.com/app/516750/My_Summer_Car/), [RPS](https://www.rockpapershotgun.com/my-summer-car-early-access-review)) |
| 28.10 and 30.10.2016 | Save encryption removed; truck "launch" fix; vehicle respawner; auto-clutch starter help; sprinting added |
| 08.11.2016 | Bolt-state saving fixes; exploit fixes; optional gear indicator (a readability aid) ([patch](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/182787402058821351)) |
| 24.11.2016 | Physics optimisation (bolted parts stop colliding); loading-issue fix |
| 19.12.2016 | "Death bump" fixed; an attempt to block a lakeside shortcut; vehicles now die in water ([patch](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/91593398114561214)) |
| 05.02.2017 | Bus added (an anti-stranding measure); controller deadzone saving fixed ([patch](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/75835160701221422)) |
| 29.05.2017 | Item spawn-on-load reworked; moped vanishing; force-feedback crash; physics step below 40–50 fps; **part wear and random starting condition added** |
| 31.07.2017 | Ratchet set (faster bolting); landfill garbage pit ([patch](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/2093463643466112953)) |
| 04.09.2017 | "Stuck in kitchen" glitch fixed; bolt materials optimised; **stress meter added**; controls may need re-binding ([patch](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/2095718613781297180)) |
| 23.02.2018 | Highway "ghost bumps" fixed |
| 30.04.2018 | 64-bit build; day-advance-on-sleep/load bug fixed |
| 18.08.2018 | Objects-under-wheels FPS fix; **fatigue no longer kills** (you black out instead); less AI drifting into the oncoming lane |
| 23.12.2018 | Developer says Early Access should end "during 2019" and polishing will start ([patch](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/2417769111294179049)) |
| 09.05.2019 | Van and truck now belong to the uncle; game ending added; **hold-for-2-seconds** on risky actions; new save recommended |
| 20.08.2019 | Shopping-bag contents saved; HDR setting (off by default); visual fluid leaks to help diagnosis ([patch](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/3556075649737260537)) |
| 15.11.2019 | Slot machine flying fixed; car parts optimised; damage-saving bug |
| 29.05.2020 | "One of the last major changelogs"; work on My Winter Car started; save deleted at the moment of death; engine-start glitch fix; invisible collision fixed ([patch](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/3142896212092326924), [Steam news](https://store.steampowered.com/news/app/516750/view/2220784205327276971)) |
| 01.04.2021 | Vehicles stuck in ground on load fixed; better bolt pick-up precision |
| 12.08 and 20.08.2021 | Valve screws, highway AI, sewage-hose registration, infinite oil-pan leak ([12.08](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/4516534149055559856), [20.08](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/4022264629314519481)) |
| 10.01.2022 | DX11 conversion. **The only update between Aug 2021 and Dec 2024** |
| 30.12.2024 | Final Early Access patch: police checkpoints safer, truck collision safety; game leaving Early Access; "no major feature changes" from now on; My Winter Car in active development ([patch](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/1786573930972625)) |
| 08.01.2025 | Version 1.0 released ([store](https://store.steampowered.com/app/516750/My_Summer_Car/), [Wikipedia](https://en.wikipedia.org/wiki/My_Summer_Car)) |
| 20.01.2025 | Patch: odometer bug (readings reset), lottery exploit |
| 08.09 and 21.09.2025 | Last announced patches: block-reset-on-load, AI avoiding parked cars, plus hotfixes ([thread](https://steamcommunity.com/app/516750/discussions/2/591781816976885457/)) |

- **Still unresolved** (community evidence from 2025–26):
  - part detachment and resets after load; saves not saving; startup crashes; the Sep 2025 20:00 crash reports; wheel and shifter binding ([Bug Reports](https://steamcommunity.com/app/516750/discussions/0/))
  - CPU-bound FPS without mods ([Jan 2025 thread](https://steamcommunity.com/app/516750/discussions/2/600767308647919678/))
  - physics flings and windscreen shatters ([reviews](https://steamcommunity.com/app/516750/reviews/))
- **Community fixes:**

| Fix | What it does | Status and evidence |
|---|---|---|
| **MSCLoader** (piotrulos) | The standard mod loader; self-updates via MSCPatcher | The de facto standard loader ([README](https://github.com/piotrulos/MSCModLoader/blob/master/README.md)); I did not check its current release status. A 2023 crash thread blames it for one user's access violations (unverified) ([thread](https://steamcommunity.com/app/516750/discussions/0/3790381090376468942)) |
| **Mod Loader Pro** | A fork of MSCLoader (community description) | ([GitHub](https://github.com/MSCLoaderPro/MSCModLoaderPro)) |
| **MOP (Modern Optimization Plugin)** | Zero-configuration performance mod that grew out of KruFPS. Players report 35 → 55–60 fps | **Archived and unmaintained since 11 Aug 2023** ([GitHub](https://github.com/Athlon007/MOP)). A 2025 player calls it abandoned and buggy ([thread](https://steamcommunity.com/app/516750/discussions/2/600767308647919678/)) |
| **KruFPS** | MOP's predecessor; 25 → 50s fps on a Ryzen 1800X with a built Satsuma | Its README itself says it has "many bugs" and recommends MOP ([GitHub](https://github.com/Krutonium/KruFPS)) |
| **MSCEditor** (save editor) | Backup on every save, teleport lost objects, spawn items, diagnose the car | 102 GitHub stars ([GitHub](https://github.com/durkhaz/MSCEditor)). Negative reviewers say you "need" it to recover lost vehicles and items ([reviews](https://steamcommunity.com/app/516750/reviews/)) |
| Manual backups and file hygiene | Copy the save folder; rename backups rather than edit them; clear read-only flags; add antivirus exceptions | Community ([2016](https://steamcommunity.com/app/516750/discussions/0/215439774872088824), [2020–21](https://steamcommunity.com/app/516750/discussions/2/2942496178845195192)) |
| In-game workarounds | Dump clutter in the landfill pit for FPS; reload to restore FPS; buy the ratchet set to bolt faster | Community ([2018](https://steamcommunity.com/app/516750/discussions/2/1696046342865228326/), [2020](https://steamcommunity.com/app/516750/discussions/2/2138589033213987498/)); ratchet is primary ([31.07.2017](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/2093463643466112953)) |
| Poster and painting replacement mod | Restores the pre-AI house posters | Mentioned in a 2026 forum reply ([thread](https://steamcommunity.com/app/516750/discussions/1/688618329542240838/)); I did not open the mod page |

### Inferences
- The patch history shows a solo developer who fixed reported bugs quickly in 2016–2019. The fixes were mostly local workarounds (respawners, "less probable" failures, temporary resets), not structural changes.
- After he announced the sequel (May 2020), fixes dwindled. Optimisation was effectively outsourced to modders, and their main tool (MOP) has itself been unmaintained since 2023.

### Gaps
- The news API may leave out hotfixes and Experimental-branch notes that were posted only in forum threads.
- I could not open the Nexus pages to get MOP and MSCLoader download counts (403), or to confirm the "MSC AutoBackup" mod's features.

---

## 4. Design criticism: intentional systems that frustrate players

### Takeaway
Most complaints are about **deliberate design**, not bugs:
- no tutorial and opaque feedback
- punishing permadeath and save rules
- real-time chores (survival needs, stress, travel) and long jail sentences
- random instant deaths
- fiddly first-person interaction

The developer markets the game as "not fun" on purpose. Over the years he softened some systems (fatigue no longer kills, hold-to-confirm, diagnostic cues) and made others harsher (vehicle access, jail, wear, new death causes).

### Cited Findings

| Pain point | How MSC handles it | Evidence of criticism | Developer response, dated |
|---|---|---|---|
| **No tutorial; opaque systems** | No instructions; no minimap, only a printed map on the house wall; starting the van means holding the ignition while pumping the gas | RPS 2016 had to fall back on YouTube; SCMP 2016 likewise ([RPS](https://www.rockpapershotgun.com/my-summer-car-early-access-review), [SCMP](https://www.scmp.com/culture/arts-entertainment/article/2048901/game-review-my-summer-car-both-infuriating-and-liberating)); Eurogamer notes there is no minimap ([Eurogamer](https://www.eurogamer.net/my-summer-car-is-the-most-hardcore-driving-game-yet)). **12% of negative reviews, and even 10.5% of positive ones**, mention needing YouTube, guides or a wiki | Added in-world diagnostic cues rather than a tutorial: gear indicator ([08.11.2016](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/182787402058821351)), head-gasket damage you can see ([17.04.2017](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/75841595763002940)), symptoms such as engine shake and steam ([04.09.2017](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/2095718613781297180)), oil dipstick ([05.12.2017](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/2152021858915498437)), visible spark-plug wear ([24.10.2018](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/2403127338426141116)), smoke colour ([09.05.2019](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/2405396896208227983)), visible fluid leaks ([20.08.2019](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/3556075649737260537)) |
| **Permadeath ("Mortal" mode) on by default** | On by default. You can switch it off on the driver's licence when starting a new game, which unlocks an "I am coward" achievement. Since 2020 the save is deleted at the moment of death | RPS turned it off ([RPS](https://www.rockpapershotgun.com/my-summer-car-early-access-review)). One player lost a 10-hour save when the bus ran someone over and police shot the player for it (May 2022); another was killed by police on the first drive to town after building the car (Aug 2024) ([reviews](https://steamcommunity.com/app/516750/reviews/)). A 2021 thread splits: some say permadeath makes you care about the car or is more fun, while another says instant deletion is stressful because bugs, such as the car crushing you at the mechanic or windshields breaking on load, can kill you ([thread](https://steamcommunity.com/app/516750/discussions/2/2950411088497410135)) | "Mortal" shown on the HUD ([28.10.2016](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/212060165296469633)); death-screen stats only in permadeath ([30.04.2018](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/2394103650902724483)); immediate deletion closes the Alt-F4 escape ([29.05.2020](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/3142896212092326924)); "Toggle via driver's card" comes from the community FAQ ([FAQ](https://steamcommunity.com/app/516750/discussions/2/340412122421177746/)) |
| **Save rules and no pause** | Save only at toilets or outhouses, through a save-and-quit-to-menu option. Each save moves the clock forward two hours and overwrites a single save. No pause | GamePressure guide ([FAQ](https://gamepressure.com/my-summer-car/how-do-i-save-the-game/z0c7ea)). 2026 reviews: having to quit to the menu, the forced time skip, no autosave, and needing Cheat Engine just to pause while reading a wiki ([reviews](https://steamcommunity.com/app/516750/reviews/)). A pause request reportedly became a 5-page, 6-month forum argument (cited by a 2018 review, [thread](https://steamcommunity.com/app/516750/discussions/2/1480982338946533483/), which I did not open) | No pause added. One 2021 review says the official reason was that pausing would break the physics (not verified) |
| **Survival needs and stress** | Hunger, thirst, fatigue, urine and dirtiness; stress added in 2017. A sauna or shower is needed to stay clean | 9.5% of negative reviews. A 2022 review calls the stress meter the worst feature because working on the car raises it; a 2026 review calls it artificial difficulty ([reviews](https://steamcommunity.com/app/516750/reviews/)) | Softened: fatigue no longer kills ([18.08.2018](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/2444779293768752489)); non-lethal bars stay non-red ([09.05.2019](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/2405396896208227983)). Hardened: stress added ([04.09.2017](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/2095718613781297180)) |
| **Grind, travel and money** | Odd jobs (firewood, septic pumping, strawberries); a large map traversed on foot, moped, boat or bus | 9.5% of negative reviews. A Jan 2026 review (43 people found it helpful) says 80% of an 8-hour session was commuting. 2019 reviews: walking to the store takes about 10 real minutes ([reviews](https://steamcommunity.com/app/516750/reviews/)) | Bus added ([05.02.2017](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/75835160701221422)); **van and truck locked behind the uncle** ([09.05.2019](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/2405396896208227983)); a wood-job exploit closed ([29.05.2020](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/3142896212092326924)) |
| **Jail and police** | Fines, checkpoints and sentences. Evading police means an instant wanted status and 3 days; all crimes (unpaid fines, manslaughter, evasion) add up into one sentence ([29.05.2020](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/3142896212092326924)). Sentences of 10 or more days earn prison tattoos ([01.04.2021](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/4023377846274320228)) | A 2020 review says you can be jailed for crashes that weren't your fault and sit out "several real hours". The top-rated negative review says a drunk NPC ramming you and dying gets you 5 days ([reviews](https://steamcommunity.com/app/516750/reviews/)) | Release window set to 06:00–18:00; TV added to jail; tattoos after 10 or more days ([01.04.2021](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/4023377846274320228), [20.08.2021](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/4022264629314519481)) |
| **Random or instant deaths** | Wasp allergy ([23.02.2018](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/2361446846770050715)); bumblebee in the face when driving without a windscreen ([09.05.2019](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/2405396896208227983)) or without a moped helmet ([15.11.2019](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/3657414904091244288)); death from urinating in the wrong place ([01.04.2021](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/4023377846274320228)); house fire ([05.12.2017](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/2152021858915498437)); electric shock while installing parts ([08.09.2025](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/1809869180152126)) | 25.8% of negative reviews mention punishing, unfair or random deaths. The top negative review singles out the bumblebee instant death ([reviews](https://steamcommunity.com/app/516750/reviews/)) | Some easing: tractor death tolerance ([29.05.2020](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/3142896212092326924)); safer checkpoints ([30.12.2024](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/1786573930972625)) |
| **Fiddly first-person interaction** | Parts snap on only at an exact hotspot marked by a tick; about a dozen spanner sizes; one item carried at a time, no pockets; total darkness at night | RPS on hunting for the hotspot ([RPS](https://www.rockpapershotgun.com/my-summer-car-early-access-review)). 10% of negative reviews. A refunded Feb 2026 review (0.5 hours) describes wiggling the mouse to pick things up and spending 10 minutes fitting a hood; 2019 and 2024 reviews describe the same tick-hunting ([reviews](https://steamcommunity.com/app/516750/reviews/)) | Hold-for-2-seconds actions ([09.05.2019](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/2405396896208227983)); better bolt pick-up ([01.04.2021](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/4023377846274320228)); right-click cancels a shop purchase ([29.05.2020](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/3142896212092326924)) |
| **Audio and options** | No volume slider for mosquito and fly noise in 2016 | Community FAQ ([FAQ](https://steamcommunity.com/app/516750/discussions/2/340412122421177746/)). A 2026 review still asks for sound sliders and calls the game very loud ([reviews](https://steamcommunity.com/app/516750/reviews/)) | Music mute button in the main menu ([20.06.2017](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/3044845282405975469)); separate shadow settings ([19.12.2016](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/91593398114561214)) |
| **Little to do once the car is built** | The rally, drag racing and odd jobs are the endgame | Reviews from Dec 2016 (needs more meaning), Aug 2019 (functionally nothing to do, 142 hours) and Jul 2026 (no decent upgrade system) ([reviews](https://steamcommunity.com/app/516750/reviews/)) | Rally expanded with AI rally cars and a TV broadcast ([20.08.2019](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/3556075649737260537)), game ending added ([09.05.2019](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/2405396896208227983)), drag racing ([23.12.2019](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/2592316573861843697)) |
| **Realism versus fun** | The official site says the game is made because it needs to exist, not because it's fun ([site](http://www.amistech.com/msc/)); the 1.0 trailer says the game is not fun ([PC Gamer](https://www.pcgamer.com/games/life-sim/my-summer-car-the-absurdly-detailed-finnish-life-sim-about-vehicle-maintenance-and-drinking-in-your-underpants-smashes-into-1-0-after-nearly-a-decade-in-steam-early-access/)) | 7.1% of all-time negative reviews say it isn't fun, or is realism over fun | Deliberate positioning |

- **Changes that made the game harder over time** (primary; these fuel the "the developer vetoes fun" complaint in §7):

| Patch | Change |
|---|---|
| [19.12.2016](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/91593398114561214) | Attempt to block a lakeside shortcut |
| [13.03.2017](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/75838332271222106) | Swamp now traps vehicles |
| [29.05.2017](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/1904306757827036965) | Longer postal-order delivery times; part wear and failure added, with a randomised starting condition |
| [05.12.2017](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/2152021858915498437) | Worse Satsuma braking; aerodynamic lift |
| [29.05.2020](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/3142896212092326924) | Heavy impacts can loosen a random bolt; re-inspection every few weeks; raised centre of gravity |
| [12.08.2021](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/4516534149055559856) | Truck steering made worse |
| [08.09.2025](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/1809869180152126) | Windscreen tax sticker required; some shop prices keep rising until you deliver adverts |

- **A press note on the opposite trend:** RPS (2025) reports that, according to a comparison video, 1.0 is slightly more forgiving than 2016. You start with more food and there is a bus. It also claims parts no longer wear out, which contradicts patch notes that *add* wear in 2017–2019, so treat that one claim as doubtful ([RPS 2025](https://www.rockpapershotgun.com/my-summer-car-trundles-out-of-early-access-with-version-10-after-nine-years-in-the-chop-shop)).

### Inferences
- The developer's answer to "unclear feedback" was **diegetic diagnostics** (smoke, leaks, dipstick, visible wear) rather than a tutorial. The design stays consistent, but newcomers still depend on YouTube.
- Interruption systems (needs, stress, travel, jail) generate more criticism than the core assembly puzzle. Even negative reviewers often praise the building itself.

### Gaps
- In-game day length in real time, which decides how long jail really takes, is not verified here. One review claims an in-game day is just under 2.5 real hours.
- The developer's official reason for having no pause was not found.

---

## 5. Steam reviews: structured breakdown (recent vs all-time, themes)

### Takeaway
MSC sits at **about 94–95% positive on about 120,000 reviews**, just short of "Overwhelmingly Positive", and has been stable for years. English reviews are slightly more critical (93%).

Negative reviews come mostly from people who *did* play: the median is 24 hours, and 20% have 100+ hours. They complain about punishment, bugs, opacity and chores. Positive reviews celebrate exactly the same suffering, as comedy.

### Cited Findings
**Scores as of 20 Dec 2026** ([store data](https://store.steampowered.com/app/516750/My_Summer_Car/)):

| Measure | Positive / Total | % | Steam label |
|---|---|---|---|
| All languages, all purchase types | 114,184 / 120,265 | 94.9% | Very Positive |
| Steam purchases only (the global figure shown) | 105,218 / 110,867 | 94.9% | Very Positive |
| English, all-time | 35,259 / 37,802 | 93.3% | Very Positive |
| **English, last 30 days** | 815 / 866 | 94.1% | Very Positive |
| Reviews from non-Steam keys | 9,398 | — | — |

- At 1.0 (Jan 2025), coverage cited more than 77,000 reviews at 94% ([GamesRadar](https://www.gamesradar.com/games/simulation/this-ultimate-car-owning-and-permadeath-life-survival-simulator-leaves-early-access-with-77-000-steam-reviews-at-94-percent-positive/)), and 94% lifetime with 95% recent ([PCGamesN](https://www.pcgamesn.com/my-summer-car/steam-1-0)). That means about 40,000 more reviews came in after 1.0.

**By language** (selected; [store data](https://store.steampowered.com/app/516750/My_Summer_Car/)):

| Language | Reviews | % positive |
|---|---|---|
| English | 37,802 | 93.3% |
| Russian | 29,164 | 96.9% |
| Polish | 9,159 | 95.8% |
| Finnish | 7,714 | 97.0% |
| Brazilian Portuguese | 6,974 | 96.8% |
| Swedish | 2,898 | 96.0% |
| Turkish | 2,680 | **87.2%** |
| German | 2,421 | 92.6% |
| Ukrainian | 1,637 | 96.9% |
| Korean | 1,086 | 90.1% |
| French | 765 | 89.8% |
| Simplified Chinese | 392 | 89.5% |

**By year**, from Valve's review histogram (all languages; its total of 119,088 is slightly below the store's 120,265) ([histogram](https://store.steampowered.com/appreviewhistogram/516750?l=english&review_score_preference=0)):

| Year | 2016* | 2017 | 2018 | 2019 | 2020 | 2021 | 2022 | 2023 | 2024 | 2025 | 2026** |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Reviews | 3,563 | 4,831 | 3,307 | 5,511 | 9,026 | 9,626 | 10,670 | 13,552 | 20,035 | **24,042** | 14,925 |
| % positive | 92.4 | **90.2** | 92.6 | 93.8 | 94.6 | 93.8 | 93.3 | 93.8 | 93.9 | 94.7 | 93.5 |

\*from 24 Oct 2016. \*\*to mid-Dec 2026.

- **Notable months** ([histogram](https://store.steampowered.com/appreviewhistogram/516750?l=english&review_score_preference=0)):
  - Worst: Dec 2016 (84.7%), **May 2019 (84.9%)**, Aug 2019 (85.0%), Oct 2018 (85.9%). May 2019 is the month of the update that locked the van and truck behind the uncle ([09.05.2019](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/2405396896208227983)). That is a correlation, not proof.
  - Jan 2025 (1.0 launch): 3,333 reviews at 91.9%. Jan 2026 (just after My Winter Car's Early Access launch): 93.1%.
  - Nov 2025: 5,652 reviews at 98.1%, a spike whose cause I could not verify.

**Who writes the negative reviews** (my sample of 619 unique English negative reviews from the most-helpful lists; [reviews](https://steamcommunity.com/app/516750/reviews/)):
- Median **23.6 hours** played. 14% under 2 hours, 20% with 100+ hours. 10% marked "Product refunded". 24% are under 8 words (memes and one-liners).
- The past-year subset (n=250) skews newer: median 13.4 hours, 21% under 2 hours, 16% refunded.
- For contrast, the positive sample (n=287) has a median of **104 hours**, and 52% have 100+ hours.

**Negative themes** (keyword-coded, so themes overlap; the percentage is the share of reviews mentioning each):

| Theme | All-time helpful (n=450) | Past-year helpful (n=250) | Paraphrased examples |
|---|---|---|---|
| Punishing, unfair or random death | 30.2% | 18.0% | Built the car, it blew up, died, lost the save; killed by police on the first trip to town |
| Bugs, glitches, jank | 21.8% | 22.8% | "My summer *bug*" jokes; a Jan 2026 review says the original bugs survived years of development |
| Opaque, no tutorial, needs wiki or YouTube | 12.4% | 12.8% | Learning "wall"; parts ordering in untranslated Finnish |
| Physics weirdness | 12.0% | 10.0% | Car flips while hoisting the engine; moped on a boat glitches out |
| Controls, interaction, UI | 9.1% | 12.0% | Hitboxes; pixel-perfect part placement; very loud with no sliders |
| Tedium, grind, travel | 10.0% | 8.0% | Hours spent shopping and commuting |
| Survival needs, stress | 11.1% | 7.6% | "Eat-smoke-sleep simulator" |
| Needs mods or a save editor | 8.4% | 7.6% | Trailer softlocked after death, fixed only by a mod |
| Updates made it worse | **8.0%** | **0.8%** | Van and truck removal (2019); developer vetoing fun (2020) |
| Jail and police | 5.6% | 1.2% | Jailed for an NPC's crash |
| Lost save or progress | 3.8% | 3.2% | Crash-related loss; permadeath loss |
| AI-generated art | 1.6% | 2.4% | Objects to the AI paintings added late in development |
| Performance | 1.8% | 2.4% | About 30 fps without mods |
| Crashes | 1.1% | 0.8% | — |
| **Ironic negatives** (praise inside a thumbs-down) | 11.3% | 6.4% | One-liners that praise the game but give a thumbs-down |

- **The single most helpful negative review** (5,373 helpful votes, Sep 2020, 68.8 hours) argues that patches removed fun. It lists:
  - off-road shortcuts blocked
  - instant bumblebee deaths without a windscreen
  - 5-day jail sentences when a ramming NPC dies

  ([reviews](https://steamcommunity.com/app/516750/reviews/))

**Positive themes** (n=287):

| Theme | Share | Paraphrased examples |
|---|---|---|
| Comedy and absurdity (peeing, beer, swearing) | 34.8% | Urinating on the TV and dying; "wish Finland was real" |
| **Failure-loop stories** | 31.4% | Spent 40 hours on the engine, it blew up five minutes in, then got run over by a bus |
| Difficulty and suffering embraced | 26.5% | "The Dark Souls of car ownership" (722-hour player) |
| Finnish setting and culture | 24.4% | Swearing in Finnish; sauna |
| Realism and depth of the mechanics | 19.2% | A self-described real-life mechanic (176 hours, 574 helpful votes) recounts a first run with no tutorial, yet recommends it; Finnish players call it very realistic |
| Needed guides even so | 10.5% | Googling every engine noise |
| Bugs mentioned but tolerated | 5.2% | — |

### Inferences
- The reception shows the game's "hostile by design" brand works for its core audience. A large share of positive reviews tell the *same* frustrations as negative ones, framed as comedy.
- Frustration turns into a negative review when progress loss feels **unfair**: caused by bugs, NPCs or rule changes rather than the player's own mistake.
- Update-driven anger was concentrated in 2019–2021. Recent negatives are mostly first-timers who bounce off (21% under 2 hours) or hit bugs.

### Gaps
- The samples are English-only and taken from "most helpful" lists, not a random sample. Keyword coding misses sarcasm and context.
- Steam's JSON review API redirected to the storefront on 20 Dec 2026, so I scraped the Community review pages instead.

---

## 6. Professional critics and scores

### Takeaway
MSC has **no Metascore**: Metacritic lists one critic review and shows "TBD". Professional coverage is mostly 2016 Early Access impressions and 2025 news about 1.0. Critics consistently praise the depth and humour and warn about the difficulty, the confusion and the rough edges. The Dark Souls comparison appears everywhere.

### Cited Findings

| Outlet (date) | Type / score | Main criticism | Main praise |
|---|---|---|---|
| Eurogamer, Martin Robinson (27 Oct 2016) | Feature; no score | No minimap, only a printout on the wall; no hand-holding; rough edges; a head-on crash wiped the writer's progress; a fender popped off by itself | Depth; called "the most hardcore driving game yet"; Dark Souls comparison ([Eurogamer](https://www.eurogamer.net/my-summer-car-is-the-most-hardcore-driving-game-yet)) |
| Kotaku, Nathan Grayson (25 Oct 2016) | "22 life lessons" feature | Janky and weird | Fun (via [Wikipedia](https://en.wikipedia.org/wiki/My_Summer_Car); the original was blocked) |
| Rock Paper Shotgun, Brendan Caldwell (7 Nov 2016, build 1426952) | "Premature Evaluation" (Early Access impressions); no score | Permadeath on by default; no instructions; hunting for part hotspots; about a dozen spanner sizes; wheels popping off; a van that is hard to start | Summed up as funny, detailed and thoroughly confusing; atmosphere and detail ([RPS](https://www.rockpapershotgun.com/my-summer-car-early-access-review)) |
| South China Morning Post, Pavan Shamdasani (24 Nov 2016) | **4/5** | One of the most frustrating games to play or explain; the reviewer needed YouTube tutorials | Called both infuriating and liberating; fascinating realism ([SCMP](https://www.scmp.com/culture/arts-entertainment/article/2048901/game-review-my-summer-car-both-infuriating-and-liberating)) |
| Destructoid (date and score not verified) | Review | Nothing is explained, so you need outside resources; a separate Destructoid piece calls it glitchy (seen only in a search snippet; the page returned 403) | Commitment to realism magnifies every accomplishment ([Destructoid](https://www.destructoid.com/reviews/review-my-summer-car/)) |
| PCGamesN, Lauren Bergin (9 Jan 2025) | News at 1.0 | Calls it "punishing" | 3,605 concurrent players at the time of writing; 94% lifetime and 95% recent; 1.0 discounted 18% to $12.29 / £9.01 ([PCGamesN](https://www.pcgamesn.com/my-summer-car/steam-1-0)) |
| PC Gamer, Rick Lane (11 Jan 2025) | News at 1.0 | Defined by "preposterous difficulty"; feature-complete for years with only small, sporadic updates since 2020 | Over 77,000 reviews, Very Positive ([PC Gamer](https://www.pcgamer.com/games/life-sim/my-summer-car-the-absurdly-detailed-finnish-life-sim-about-vehicle-maintenance-and-drinking-in-your-underpants-smashes-into-1-0-after-nearly-a-decade-in-steam-early-access/)) |
| GamesRadar+, Kaan Serin (11 Jan 2025) | News at 1.0 | Building for hours only to wreck it in minutes | 77,000+ reviews at 94% ([GamesRadar](https://www.gamesradar.com/games/simulation/this-ultimate-car-owning-and-permadeath-life-survival-simulator-leaves-early-access-with-77-000-steam-reviews-at-94-percent-positive/)) |
| RPS, Brendan Caldwell (9 Jan 2025) | News at 1.0 | "Ambitiously hostile"; nine years in Early Access | Slightly more forgiving than in 2016 ([RPS 2025](https://www.rockpapershotgun.com/my-summer-car-trundles-out-of-early-access-with-version-10-after-nine-years-in-the-chop-shop)) |
| **Metacritic** (as of 20 Dec 2026) | Metascore **TBD** (1 critic review); **user score 8.6** from 108 ratings (81% positive, 13% mixed, 6% negative) | — | — ([Metacritic](https://www.metacritic.com/game/my-summer-car/)) |
| Finnish recognition | Finnish Game Awards 2017: People's Choice Game of 2016; included in the Finnish Museum of Games (2018) | — | — (via [Wikipedia](https://en.wikipedia.org/wiki/My_Summer_Car)) |
| Respawn.fi (Finnish, 18 Feb 2022) | News about the My Winter Car logo teaser | The developer's communication is cryptic: a time-clock image led fans to guess release dates (translated) | — ([Respawn.fi](https://respawn.fi/kotimainen-my-summer-car-saa-jatkoa-my-winter-car-logo-ja-mahdollinen-julkaisupaiva-selvilla/)) |

### Inferences
- Because there was no scored review cycle at 1.0, Steam user reviews are effectively the game's only verdict. Critics treated it as a cult phenomenon rather than a product to score.

### Gaps
- I could not open Ilta-Sanomat's 1.0 article (15 Jan 2025; cited by Wikipedia) or Kotaku. Destructoid's score and date are unverified. I could not check OpenCritic (the page needs JavaScript). No Pelaaja, Pelit or Muropaketti reviews were found before the search budget ran out.

---

## 7. Developer-related criticism and controversies

### Takeaway
The main controversies:
- **Feature changes that removed fun or added friction** (2019–2021)
- **Missed Early Access exit dates and long silences**, made worse by announcing a sequel while MSC was still unfinished
- **A hands-off stance on mods**
- More recently, **AI-generated paintings** added to the house

There is no official Linux, console or multiplayer support. That reads less as a stance than as the limit of a two-person studio.

### Cited Findings
- **Update pace and the Early Access timeline:**
  - In Dec 2018 the developer expected to leave Early Access during 2019 ([23.12.2018](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/2417769111294179049)).
  - In May 2020 he said the game was in its final stages and the update was one of the last major changelogs ([29.05.2020](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/3142896212092326924)).
  - 1.0 actually arrived on **8 Jan 2025**, about 5–6 years after the 2019 target ([store](https://store.steampowered.com/app/516750/My_Summer_Car/)).
  - Between 20 Aug 2021 and 30 Dec 2024 the only update was the DX11 conversion ([news API](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=516750&count=1000&maxlength=0&feeds=steam_community_announcements)).
  - A 232-hour Jul 2024 negative review says the game still isn't finished and feels like it ([reviews](https://steamcommunity.com/app/516750/reviews/)).
  - PC Gamer notes the game was more or less feature-complete for years ([PC Gamer](https://www.pcgamer.com/games/life-sim/my-summer-car-the-absurdly-detailed-finnish-life-sim-about-vehicle-maintenance-and-drinking-in-your-underpants-smashes-into-1-0-after-nearly-a-decade-in-steam-early-access/)).
- **Communication style:**
  - Short, humorous bullet patch notes with explicit warnings about save resets (see §1.2).
  - Occasional replies on the forum ([2017](https://steamcommunity.com/app/516750/discussions/2/1458455461497273517/), [2022](https://steamcommunity.com/app/516750/discussions/1/3185739394662311226/)).
  - The main FAQ is written by a fan, not the developer ([FAQ](https://steamcommunity.com/app/516750/discussions/2/340412122421177746/)).
  - Teasers are cryptic ([Respawn.fi](https://respawn.fi/kotimainen-my-summer-car-saa-jatkoa-my-winter-car-logo-ja-mahdollinen-julkaisupaiva-selvilla/)).
- **"The developer vetoes fun"** (community):
  - The most helpful negative review of all time (Sep 2020) and reviews from 2019, 2021 and 2023 accuse him of patching out emergent fun and adding random punishments ([reviews](https://steamcommunity.com/app/516750/reviews/)).
  - The specific changes are in the patch notes: blocked shortcuts, uncle-owned vehicles, bumblebee deaths and jail rules (§4).
  - One 2021 reviewer suspected new punishments were added to attract YouTubers. That is opinion.
- **Modding stance** (primary, through a dev quote preserved in a pinned thread, 24 Nov 2016):
  - He refused to open an official modding subforum, because that would mean officially approving the content and having to moderate it.
  - He suggested a third-party site and recommended RaceDepartment ([thread](https://steamcommunity.com/app/516750/discussions/2/154641879449993265/)).
  - There is no Steam Workshop ([store](https://store.steampowered.com/app/516750/My_Summer_Car/)).
  - He warned that save-editing the encrypted keys breaks them ([24.10.2017](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/3111284858387987834)).
  - The 2016 community FAQ says console commands were removed because they caused problems ([FAQ](https://steamcommunity.com/app/516750/discussions/2/340412122421177746/)).
- **Multiplayer:**
  - The fan FAQ says multiplayer will never come to MSC because it would need a complete remake ([FAQ](https://steamcommunity.com/app/516750/discussions/2/340412122421177746/)). This is not an official statement.
  - Fan multiplayer mods exist. MSCMP's team cancelled it in Aug 2021 as unstable ([MSCMP devlog](https://mscmp.itch.io/mscmp/devlog/283286/status-update-project-no-longer-in-development); seen through a search summary only). Newer mods such as WreckMP and MSCO appear in 2025–26 forum titles ([forum](https://steamcommunity.com/app/516750/discussions/)).
- **Linux and consoles:**
  - No developer statement found. The official site calls the game PC-only ([site](http://www.amistech.com/msc/)).
  - GamePressure (17 Jul 2024) put console chances near 0%, citing Early Access status at the time, one-person development and the old Unity 5.0.0. That is the outlet's speculation ([GamePressure](https://www.gamepressure.com/newsroom/my-summer-car-console-xbox-ps5-release-explained/z07081)).
- **AI-generated art:**
  - The store's content disclosure says some paintings in the main house are AI-generated ([store](https://store.steampowered.com/app/516750/My_Summer_Car/)).
  - A Suggestions thread (16 Dec 2025) asks for the two paintings to be removed so the disclosure label goes away. A 2026 reply says they replaced older posters, which a mod restores ([thread](https://steamcommunity.com/app/516750/discussions/1/688618329542240838/)).
  - The issue appears in about 2% of negative reviews. One 117-hour owner (May 2026) says they bought the game before AI content had to be declared ([reviews](https://steamcommunity.com/app/516750/reviews/)).
- **The sequel's effect on MSC:**
  - My Winter Car work was announced in May 2020 while MSC was still in Early Access ([29.05.2020](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/3142896212092326924)). A 2021 reviewer predicted MSC would be dropped ([reviews](https://steamcommunity.com/app/516750/reviews/)).
  - At 1.0 the developer promised "important patches" but no major features ([30.12.2024](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/1786573930972625)).
  - My Winter Car entered Early Access on **29 Dec 2025** ([Wikipedia](https://en.wikipedia.org/wiki/My_Summer_Car)). Its store page pitches added challenge for players who have mastered MSC ([PC Gamer, 13 Jan 2026](https://www.pcgamer.com/au/games/life-sim/my-winter-car-is-a-dangerous-depressing-and-tiring-life-sim-and-the-developer-doesnt-want-you-to-play-it-unless-youve-mastered-the-infamously-tricky-my-summer-car/)).
  - MSC has had **no announced update in 2026**, as of 20 Dec ([news API](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=516750&count=1000&maxlength=0&feeds=steam_community_announcements)). The two games are now sold as a bundle on the store ([store](https://store.steampowered.com/app/516750/My_Summer_Car/)).
  - A Jan 2026 reviewer believes the 2025 "release" was timed around My Winter Car ([reviews](https://steamcommunity.com/app/516750/reviews/)).
- **Price as expectation management:** $14.99 since launch ([store](https://store.steampowered.com/app/516750/My_Summer_Car/), [RPS 2016](https://www.rockpapershotgun.com/my-summer-car-early-access-review)). The developer said he kept the price low because of his own quality limits ([2022 post](https://steamcommunity.com/app/516750/discussions/1/3185739394662311226/)).

### Inferences
- Controversy was driven less by bugs than by **design changes that took away freedoms players already had**: vehicles, shortcuts and harmless NPC kills.
- The developer's candour (cheap price, "not fun" branding, open admission of his limits) seems to have bought a lot of tolerance for technical problems.

### Gaps
- No developer reply on the AI paintings was found, and I could not pin down which update added them; a review edited in 2025 already mentions them.
- No developer statement on Linux, consoles or the Steam Workshop was found.

---

## 8. Lessons: which problems come from solo development and visual scripting, and which from deliberate design

### Takeaway
The two sources can be separated cleanly:
- **Technical debt (accidental):** persistence bugs, physics glitches, the single-core performance ceiling, crash and regression risk, and years-long fix latency. These trace to one non-programmer, an engine version frozen in 2015, and logic spread across PlayMaker state machines.
- **Design friction (deliberate):** opacity, permadeath, toilet-only saving, survival chores, jail and random deaths. These are the developer's choices, which he defends, and they are what both fans and critics talk about most.

### Cited Findings

| Problem | Main origin | Evidence |
|---|---|---|
| Parts falling off or bolts resetting after load; items vanishing | Technical (state stored in physics objects; EasySave files; schema changes) | Patch notes list repeated load and spawn workarounds (§1.2); [MSCEditor](https://github.com/durkhaz/MSCEditor) |
| Saves reset by updates | Technical and process (no migration) | Nine-plus warnings of reset items between 2016 and 2025 (§1.2) |
| CPU-bound FPS that worsens as the car is built | Technical (PlayMaker state machine load; single-thread physics) | Community analysis ([thread](https://steamcommunity.com/app/516750/discussions/1/3185739394662311226/)); store CPU note ([store](https://store.steampowered.com/app/516750/My_Summer_Car/)) |
| Flying, flipping, falling through | Technical (Unity 5.0 physics pushed hard), *tolerated as charm* | Patch notes (§1.4); the official feature list includes physics bugs ([site](http://www.amistech.com/msc/)) |
| Regressions after updates, slow fixes | Process (solo developer, limited QA, Experimental branch) | Warnings of "unforeseen issues" (§2); the possible Sep 2025 20:00 crash (§1.3) |
| No tutorial or opaque feedback | **Deliberate** | Official "not fun" framing ([site](http://www.amistech.com/msc/)); diegetic cues added instead (§4) |
| Permadeath, toilet-only save, no pause | **Deliberate** | Patches harden the rules ([29.05.2020](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/3142896212092326924)) |
| Survival needs, stress, travel time, jail | **Deliberate** (some later softened) | §4 |
| Locking vehicles behind story progress; patching out shortcuts | **Deliberate** balancing | [09.05.2019](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/2405396896208227983), [19.12.2016](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/91593398114561214) |
| No mod support, Workshop, multiplayer or consoles | Capacity limits plus policy | Mod-moderation reasoning ([thread](https://steamcommunity.com/app/516750/discussions/2/154641879449993265/)); old engine ([GamePressure](https://www.gamepressure.com/newsroom/my-summer-car-console-xbox-ps5-release-explained/z07081)) |
| Bugs that the deliberate rules make worse | **Both**: bugs plus permadeath, a single save and no autosave mean a physics glitch can erase hours | 2021 forum post on dying to bugs in Mortal mode ([thread](https://steamcommunity.com/app/516750/discussions/2/2950411088497410135)); reviews (§5) |

### Inferences
- The most damaging cases come from the **interaction** of the two: harsh, irreversible rules on top of unreliable simulation. Players accept deaths they caused themselves (that is the comedy). They rage at losses caused by bugs or NPCs.

### Gaps
- No interviews in which the developer discusses his tools or process were found beyond the 2022 forum reply.

---

## Takeaways for a Roblox developer
- **Make persistence the first system you engineer, not the last.** Keep car assembly as *data* (part ID, slot, bolt states, wear) in one versioned schema, and rebuild the physical car from that data on load. Never save raw physics positions as the truth. Write migrations so updates never wipe player items; MSC reset saves at least nine times. Autosave, keep backups, and use DataStore session locking. Persistence is MSC's top technical complaint (§1.1–1.2).
- **Weld bolted parts into one assembly.** MSC's best early optimisation was turning off collisions on parts once they were bolted tight (Nov 2016). In Roblox, merge installed parts into a single welded model, and give loose items a cleanup or "landfill" rule. Clutter and the built car are what tank MSC's frame rate (§1.6).
- **Avoid per-object script swarms.** MSC is reportedly about 90% PlayMaker state machines and CPU-bound on one thread. Use central managers (CollectionService, one heartbeat loop) and StreamingEnabled, and put the distance-culling behaviour that modders added through MOP into the game from day one (§1.6, §2).
- **Physics chaos is great content only when it's cheap.** About 31% of positive reviews are failure-loop stories, but losing progress to a glitch drives negative reviews. Add vehicle reset or respawn, "unstuck" and recover-to-garage tools, and server-side sanity checks (§1.4, §5).
- **Replace "no tutorial" with diegetic, optional guidance.** MSC's best answer was in-world diagnostics: smoke colour, leaks, dipstick, visible wear. Add an in-world manual or hint item. Roblox players will not watch YouTube first, as 12% of MSC's negative reviewers had to (§4).
- **Make punishment opt-in.** Offer separate casual and hardcore (permadeath) modes. Avoid penalties that waste real time, like MSC's multi-day jail, and random instant deaths. Remember that Roblox cannot pause, so give players safe zones instead (§4).
- **Don't take away freedoms players already have.** MSC's worst review month coincided with locking the van and truck behind the uncle (§5, §7). Add challenge alongside existing freedoms instead of removing them.
- **Ship basic options early:** separate volume sliders, input remapping (MSC has years of wheel-binding complaints), and forgiving snap zones for attaching parts (§1.8, §4).
- **Write dated patch notes and avoid long silences.** MSC's candid notes earned trust; missed Early Access dates, a three-year gap and visible AI art cost goodwill (§7).

## Gaps and unverified claims
- **Inaccessible sources:** PCGamingWiki (Cloudflare 403), Reddit r/MySummerCar, Kotaku, Destructoid, Ilta-Sanomat, Nexus mod pages (403), and OpenCritic (needs JavaScript). The shared web-search budget ran out partway through, so these leads were **not** followed up:
  - the developer's 2016 crash/RAM thread
  - Destructoid's score and date
  - when the AI paintings were added
  - the official reason for having no pause
  - real time per in-game day (one review claims just under 2.5 hours)
  - MSC AutoBackup and MSCMP details (seen only in search snippets)
- **Community-only claims:**
  - Unity 5.0.0f4 as the exact build (the developer confirms only "Unity (5.0)")
  - "about 90% PlayMaker"
  - the Unity 4 → 5 move in 2015
  - 1–2 CPU threads used
  - about 20 fps lost after wiring
  - MOP causing parts to fall off (a Reddit claim seen only in a snippet)
- **My own analyses:**
  - The bug-thread and review coding is mine: English reviews only, "most helpful" sorting, and keyword matching that over-counts broad words like "die" and misses sarcasm.
  - The bug-forum sample is by last-activity date, and many threads are user error.
- **Data quirks:**
  - The histogram total (119,088) is slightly below the store total (120,265).
  - The Nov 2025 review spike (98.1% positive) has no verified cause.
  - The link between May 2019 and the uncle update is a correlation only.
  - The Steam Deck reading uses Valve's category enum, where 2 means Playable.
- **Contradiction:** RPS (2025) says parts "no longer wear down" in 1.0, but patch notes added wear in 2017–2019 and adjusted it later. The RPS writer says they hadn't played the latest version. Treat that claim as doubtful.
- **Possibly outdated:** the store still lists Windows 7/8 and DirectX 9. MOP is unmaintained since Aug 2023, so its compatibility with the 2025 patches is unknown. The status of the Sep 2025 "crash at 20:00" reports is unknown.
