# My Summer Car (MSC): World, NPCs, Jobs and Economy

Researcher #4 notes, written 20 December 2026. Covers the game world and everything the player can do besides building the car.

---

## Read this first: status, sources and limits

**Status of the game (Dec 2026)**
- **No longer Early Access.**
  - Early Access began 24 Oct 2016.
  - The developer's UPDATE 30.12.2024 said the game was leaving Early Access and promised no more major feature changes, with patches continuing after 1.0. [PN 30.12.2024](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=516750&count=1&enddate=1735603200&maxlength=0&format=json&feeds=steam_community_announcements) (primary)
  - Full release was 8 Jan 2025. [Wikipedia](https://en.wikipedia.org/wiki/My_Summer_Car) (secondary)
- **Latest updates.**
  - The newest developer posts are UPDATE 08.09.2025 (build v.250908-01) and a "Minor bug fixes" post on 21.09.2025.
  - No 2026 MSC posts appear in the developer feed. [Steam patch-note feed](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=516750&count=100&maxlength=0&format=json&feeds=steam_community_announcements) (primary)
- **Sequel, My Winter Car (MWC):**
  - Announced 29 May 2020.
  - Steam page opened 28 Nov 2025.
  - Early Access began 29 Dec 2025.
  - Same region, set in winter.
  - [Wikipedia](https://en.wikipedia.org/wiki/My_Summer_Car) (secondary)
  - **Many 2026 search results about septic, firewood, kilju and Ventti are about MWC, not MSC.** I excluded those.

**Where the numbers come from, and how old they are**

| Label used below | What it is | Vintage |
|---|---|---|
| **PN** (primary) | Developer patch notes, read through the Steam News API. These date changes but almost never give amounts. | 2016–2025 |
| **PinDrop** (community, data-mined) | Values read from the game files: prices, pay, map pins, rally and fishing scripts. | Build v.231210-01 (10 Dec 2023), which predates the 2024–25 updates |
| **HOW** (community) | Steam guide "How My Summer Car Works" by Cedminer66. Gives timers and probabilities that appear to come from the game's logic. Posted 19 Jan 2025, updated 17 Oct 2025. The page now carries a "removed" banner. Unverified. | 2025 |
| **GER, DE, RU, COND** (community) | Steam guides on locations, characters and general play. | 2019–2024; partly outdated |
| **Wiki snippet** (community) | Text from the Fandom wiki (my-summer-car.fandom.com) seen only in search-result snippets. The wiki refuses automated fetches (HTTP 402) and was deliberately not bypassed. | Unknown |

**Other limits**
- Some Steam guides returned HTTP 429.
- NamuWiki and TV Tropes returned HTTP 403.
- Reddit could not be fetched.
- The shared web-search budget ran out near the end, which is why some items are listed as gaps.

**Units:** currency is the Finnish markka (mk or MK). In-game time is given as 24-hour clock times.

---

## 1. Map: size, layout, roads, travel times and every location

### Takeaway
There is no official map size.

**Layout (community data):**
- About 13 km of asphalt highway forms a ring around the central lake, Peräjärvi.
- Inside the ring, a chain of named dirt roads (1.7–6.5 km each) links four areas:
  - Kesselinperä: the player's and the uncle's homes.
  - Loppe: Fleetari's garage.
  - Peräjärvi village: shop, pub, inspection, church.
  - Rykipohja: landfill, airfield and strawberry field.

**Opening hours:** services keep strict hours (shop Mon–Sat 10–20, Fleetari and inspection Mon–Fri 08–16, pub 20–02). Social events happen at night or at weekends.

### Cited Findings

**Size and shape**
- **Setting:** the fictional region of Alivieska, Finland, centred on the lake Peräjärvi, in summer 1995. [Wikipedia](https://en.wikipedia.org/wiki/My_Summer_Car) (secondary)
- **Developer's claim:** the store page advertises dozens of kilometres of roads to drive, but gives no area figure. [Steam store](https://store.steampowered.com/app/516750/My_Summer_Car/) (primary)
- **Highway ("Main road of Alivieska"):**
  - About a 13 km ring with six intersections. Another wiki page counts seven junctions.
  - [Main road of Alivieska](https://my-summer-car.fandom.com/wiki/Main_road_of_Alivieska), [Junctions](https://my-summer-car.fandom.com/wiki/Junctions) (community: wiki snippet)
  - NamuWiki also gives ~13 km per lap and a 100 km/h limit. [NamuWiki places](https://en.namu.wiki/w/My%20Summer%20Car/%EC%9E%A5%EC%86%8C) (community: snippet)
- **Map size from the sequel:** a fan guide for MWC, which uses the same terrain, measures 4.2 × 3.3 km (13.86 km²). The main difference is ice roads over the frozen lake. This is a different game and unverified for MSC. [MWC fan map guide](https://mywintercar-com.pages.dev/map-guide) (community)
- **In-world map:** the only overview inside the game is a paper map on the wall of the player's house. [Junctions](https://my-summer-car.fandom.com/wiki/Junctions) (wiki snippet); [GER locations guide](https://steamcommunity.com/sharedfiles/filedetails/?id=1806658971) (community)
- **PinDrop fan map:** 197 pins in 18 layers, including:
  - 35 landmarks and 24 barns;
  - 19 spawn and teleport points;
  - 14 houses;
  - 13 job and event spots;
  - 13 spawn points for Jokke's suitcase;
  - 7 bus-stop pins;
  - 5 septic tanks;
  - 4 fishing areas;
  - 3 police checkpoints.

  [PinDrop map](https://pindrop.gg/my-summer-car/map) (community, data-mined)

**Named roads** (all community: wiki snippets)

| Road | Surface | Connects | Length | Limit |
|---|---|---|---|---|
| Main road of Alivieska | Asphalt | Ring round the whole map | ~13 km | 100 km/h ([NamuWiki](https://en.namu.wiki/w/My%20Summer%20Car/%EC%9E%A5%EC%86%8C)) |
| [Loppentie](https://my-summer-car.fandom.com/wiki/Loppentie) | Dirt | Rykipohja → Loppe. Meets the highway 3 times. | 6,508 m | 60 km/h |
| [Peräjärventie](https://my-summer-car.fandom.com/wiki/Per%C3%A4j%C3%A4rventie) | Dirt | Loppe ↔ Peräjärvi | 3,170 m | not found |
| [Kesselinperäntie](https://my-summer-car.fandom.com/wiki/Kesselinper%C3%A4ntie) | Dirt | Off Loppentie to the player's home. No highway link. | 1,682 m | 40 km/h |
| [Rykipohjantie](https://my-summer-car.fandom.com/wiki/Rykipohjantie) | Asphalt | South-west highway junction → landfill and airfield | not found | not found |

**Other road and transport facts**
- **Dirt-road-only places:** Teimo's house, the radio mast, the Ventti house and the dance pavilion. [Dirt roads](https://my-summer-car.fandom.com/wiki/Dirt_roads) (wiki snippet)
- **Bridges:** two, a small tricky one near Fleetari's and a large one on the highway. [GER guide](https://steamcommunity.com/sharedfiles/filedetails/?id=1806658971) (community)
- **Railway:**
  - Tracks were added 05.02.2017 with no train. The train arrived 20.03.2017, with the developer's comment: "No, you cannot travel with it, but you can crash with it." [PN feed](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=516750&count=100&maxlength=0&format=json&feeds=steam_community_announcements) (primary)
  - The line passes under the highway, so the level crossings are on dirt roads. [Junctions](https://my-summer-car.fandom.com/wiki/Junctions) (wiki snippet)
  - The train picks a random direction and respawns 250 s after reaching the far end. [HOW](https://steamcommunity.com/sharedfiles/filedetails/?id=3363524807) (community)
  - A swamp beside the tracks traps vehicles (13.03.2017) and was made deeper (17.04.2017). [PN feed](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=516750&count=100&maxlength=0&format=json&feeds=steam_community_announcements) (primary)
- **Bus:**
  - History: added 05.02.2017; timetables 20.08.2019; driver Lätänen put in charge of the bus 23.12.2019; overtaking 12.08.2021. [PN feed](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=516750&count=100&maxlength=0&format=json&feeds=steam_community_announcements) (primary)
  - Route and fare: runs clockwise round the highway, stopping at Peräjärvi, Loppe, Loppentie and Rykipohja. The fare is 25 mk and a full loop takes about 3 in-game hours. The timetable is reliable only at Peräjärvi. [Bus](https://my-summer-car.fandom.com/wiki/Bus) (wiki snippet)
  - The bus's start time is randomised on load. [Steam discussion](https://steamcommunity.com/app/516750/discussions/2/135508292188362701?ctp=2) (community)

**Travel times**

All measured by players in a Nov 2016 build, from the van at home to Teimo's shop door. [Steam thread "Travel Times"](https://steamcommunity.com/app/516750/discussions/2/215439774867633434) (community)

| Route | Vehicle | Real time |
|---|---|---|
| Across the lake | Boat | ~5:56 average |
| Around the lake on field and dirt roads | Van | ~4:35 average (4:52 reversed) |
| Highway, counter-clockwise | Stock Satsuma | ~6 min; one player put this at 1.2 in-game hours |
| Filling an empty tank | — | ~5 min |

- The van gets unstable above ~100 km/h. Same thread.
- **The car's two routes to the shop:** a field-road route that is risky for fast cars, and a railway/asphalt route past the ski jumps. The boat goes from the home pier, passing the island on its left side. [GamePressure shopping guide](https://www.gamepressure.com/my-summer-car/shopping/z0c7db) (community)
- Walking from the dock to the store is long unless you bring the moped. [GameSkinny](https://www.gameskinny.com/g6d3u/my-summer-car-guide-the-most-fun-way-to-find-the-shop) (community: snippet)

**Location table**

Opening hours in **bold** are the most reliable. "GER" is the community Steam locations guide by Markus03 (2020, updated 2022): [GER](https://steamcommunity.com/sharedfiles/filedetails/?id=1806658971).

| Location | Area | What it offers (date added or changed) | Hours | Sources |
|---|---|---|---|---|
| Player's home | Kesselinperä, at the end of a 1,682 m dirt road | 2 bedrooms; phone; wall map; shower (04.09.2017); electric sauna; toilet (save point); fireplace (31.07.2017); kWh meter (23.02.2018); weight scale (09.05.2019). Garage with pit for the car. Barn with Kekmet tractor, trailer, diesel can and firewood chopping. Pier with boat. The red mailbox stands at the entrance to the uncle's farm. | Always | GER; [PN feed](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=516750&count=100&maxlength=0&format=json&feeds=steam_community_announcements); [GamePressure electricity](https://www.gamepressure.com/my-summer-car/why-is-there-no-electricity/z2c7ec) |
| Uncle Toivo's house | Kesselinperä, across from the player | Small house with sauna; uncle drinks outside. Since 09.05.2019 the van and the Gifu septic truck belong to him. | Uncle present at times | [RU dossiers](https://steamcommunity.com/sharedfiles/filedetails/?id=3013404410); GER; PN feed |
| Teimo's shop | Peräjärvi main intersection | Groceries, car supplies, lottery, slot machine. Petrol and diesel pumps, two-stroke fuel (17.04.2017), fuel-oil pump (18.08.2018). Mail-order parcels collected here. Toilet. | **Mon–Sat 10–20, closed Sunday** (23.02.2018). Restocks Thursdays (20.08.2019). | [PN 23.02.2018](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=516750&count=1&enddate=1519430400&maxlength=0&format=json&feeds=steam_community_announcements); PN feed |
| Pub Nappo (Teimo's pub) | Same building as the shop | Bar food and drinks, arcade, video poker (29.05.2020). Regulars Simppa and Jokke. | **20:00–02:00.** The Saturday close used to be midnight. Probably closed Sunday (see Inferences). The door auto-locks at closing (30.12.2024). | [GamePressure](https://www.gamepressure.com/my-summer-car/shopping/z0c7db); [Pub Nappo](https://my-summer-car.fandom.com/wiki/Pub_Nappo) (snippet); PN |
| Inspection station (Lindell) | Peräjärvi, about 90 m from Teimo's | 33 checks for 325 mk. A pass lasts 28 days; a reminder letter comes on day 21. Lindell also issues plates. | **Weekdays 08–16**, closed at weekends | [PinDrop inspection](https://pindrop.gg/my-summer-car/guides/pass-inspection); [PinDrop rally](https://pindrop.gg/my-summer-car/guides/rally); RU |
| Fleetari repair shop | Loppe, Loppentie 8, a yard full of wrecks | Repairs, tuning, paint, parts counter, dyno (23.12.2019). Lends his Ferndale. Odd jobs: vandalism and junk-car hauling (24.11.2016). | **Mon–Fri 08–16**; fully closed outside hours (20.06.2017). At weekends he staffs the rally tent. | [Fleetari Repair Shop](https://my-summer-car.fandom.com/wiki/Fleetari_Repair_Shop) (snippet); PN feed; RU |
| Church and graveyard | Peräjärvi | Graves of dead permadeath characters, overflowing into the forest (08.09.2025). Death respawn at the gate (24.10.2018). Grandma's Sunday church rides (01.04.2021). | — | GER; PN feed; [PN 08.09.2025](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=516750&count=1&enddate=1757376000&maxlength=0&format=json&feeds=steam_community_announcements) |
| School yard | Peräjärvi | Rally results tents (since 23.02.2018) | Rally weekends | PN 23.02.2018 |
| Sports field | Far end of Peräjärvi | Guard Reijo Nieminen fires warning shots at trespassers; amis racers lap the field | — | GER; [CHARS thread](https://steamcommunity.com/app/516750/discussions/2/4521136683853205272/) |
| Apartments (Jokke's new home) | Edge of Peräjärvi | Row of 6 units, one enterable; parties | Parties after 22:00 | [Jouko's new house](https://my-summer-car.fandom.com/wiki/Jouko's_new_house) (snippet); HOW |
| Radio mast | ~1 km east of Peräjärvi; dirt road only | Landmark, 351 m tall | — | [Radio mast](https://my-summer-car.fandom.com/wiki/Radio_mast) (snippet) |
| Tohvakka's farm | Just east of Peräjärvi | Barn, combine, silo, well. Hay-bale and combine jobs (29.05.2020). | Jobs by phone | GER; RU; [PinDrop jobs](https://pindrop.gg/my-summer-car/jobs) |
| Strawberry field (Lantakari) | Rykipohja (RU); "on the road toward the village" (GER) | House, barn, 2 greenhouses; picking job (23.02.2018) | 06–20 daily ([COND guide](https://steamcommunity.com/sharedfiles/filedetails/?id=3655022964)) | PN 23.02.2018 |
| Dance pavilion | Between Loppe and Peräjärvi; dirt road; jetty | Saturday dance night (18.08.2018) with band, bouncer, fighter, Petteri's booze sales and Kuski | **Saturday**, 20:00–04:00 ([Jörkka](https://my-summer-car.fandom.com/wiki/J%C3%B6rkka), snippet) or 20–02 (RU) | PN feed |
| Ventti cabin ("pig man") | Across the lake from home; dirt road; jetty | Ventti card game (24.10.2017); stove; barn with the Ruscko car | **Dealer 20:00–08:00** | [Ventti](https://my-summer-car.fandom.com/wiki/Ventti) (snippet); RU; GER |
| Cottage | The lake's only island, visible from home | Wood sauna (05.02.2017), fireplace (31.07.2017), brick grill (18.08.2018), fish trap, kilju bucket, fireworks. Best pike water is nearby. | Always | GER; PN feed; [PinDrop fishing](https://pindrop.gg/my-summer-car/guides/fishing) |
| Grandma Sirkka's house | Near the railway toward the airfield or Rykipohja; sources differ | Delivery basket, coffee, well, flagpole, "Kesseli" mailbox | **Sits outside 08–16** in good weather | [GamePressure grandma](https://www.gamepressure.com/my-summer-car/the-grandmother/z5c7e6); GER; [DE characters](https://steamcommunity.com/sharedfiles/filedetails/?id=1722145768) |
| Jokke's old house | By the railway, east side near Loppe; exact spot differs by source | Kilju sales; the train passes close by | — | [Jouko's house](https://my-summer-car.fandom.com/wiki/Jouko's_house) (snippet); RU |
| Landfill | Rykipohja corner, behind the airfield | Toilet and sofa to sleep on (05.02.2017). Lost items respawn here. Garbage pit (31.07.2017). Disposal of extinguishers, batteries and oil filters (23.02.2018). | Always | PN feed; GER |
| Airfield / drag strip | Off Rykipohjantie | 3 tents, timing boards, start light; AI drag racing (23.12.2019) | **Fridays** (drag racing legal) | GER; PN feed |
| Rally | Stages not mapped. Saturday and Sunday start forms on the map; results at the school yard. | Two-day event | **Sat + Sun** | [PinDrop rally](https://pindrop.gg/my-summer-car/guides/rally); PN |
| Water facility | Location not found | Septic waste unloaded for a fee (24.10.2017); office worker (23.02.2018) | Mon–Fri 08–16 (GER) | PN feed |
| Firewood buyer (Livaloinen) | Toward Loppe | Orders by phone | When he stands outside | GER; RU |
| Ski jump | High hill at the map edge, reached via the highway | Two ramps; a Suski date spot | — | GER; HOW |
| Abandoned house | Just after the small bridge | Boarded up (open with a hammer or ram); 4 Satsuma tyres in the attic; wasps by day | — | GER |
| Barns, junk cars, wells | Scattered | 24 barns. Junk-car spots randomised, plus a hidden 4th junker and new wells (20.08.2019). | — | [PinDrop map](https://pindrop.gg/my-summer-car/map); PN feed |
| Jail | Not located | Release 06–18 (01.04.2021); TV (20.08.2021). You wake at the bus stop by Teimo's. | — | PN feed; GER |
| Police checkpoints | 3 highway sites | See section 7 | Random | HOW; PinDrop map |
| Toilets | Spread across the map | Save points. Saving moves the clock forward 2 hours. | — | GER; [GamePressure](https://www.gamepressure.com/my-summer-car/) |
| Other Peräjärvi buildings | Peräjärvi | Theatre, construction site, factory and "Kotimuoti Oy" (decor) | — | GER; [Island](https://my-summer-car.fandom.com/wiki/Island) (snippet) |

- Teimo's shop is modelled on a real store, Sepon Kauppa in Yttilä, Säkylä. [Wikipedia](https://en.wikipedia.org/wiki/My_Summer_Car) (secondary)

### Inferences
- **"Both" in the hours patch.** The 23.02.2018 note sets the store to 10–20 and says "both" are closed on Sundays, without naming the second place. The pub, in the same building, is the likely second one; community guides read it that way.
- **Derived distances** (low confidence; they depend on snippet junction order):
  - Home → nearest highway ≈ 2.9 km.
  - Home → Loppe ≈ 4.8 km.
  - Home → Peräjärvi by dirt road ≈ 8 km.
  - Total named road length ≈ 24 km. This fits the store page's claim of dozens of kilometres.
  - A 13 km ring also fits the sequel's ~4.2 × 3.3 km footprint, so ~14 km² is a reasonable working estimate for MSC.
- **Three hubs:** Peräjärvi for services, Loppe for mechanics, and the south-west for waste and motorsport. Social and secret places (Ventti, dance, radio mast, cottage) sit at the ends of dirt roads or across the lake.

### Gaps
- No official or measured map dimensions or coordinates.
- No current-build travel or walking times.
- No exact positions for the uncle's house, water facility, jail, Teimo's house, rally stages or parc fermé.
- No train timetable.
- Exact dance hours and pub Sunday status unconfirmed.

---

## 2. NPCs, family and AI actors

### Takeaway
The cast is small and each NPC is tied to one place, one service or job, and a weekly or nightly schedule.

Most NPCs also punish bad behaviour:
- Teimo bills you or shuts the till.
- Jokke sabotages your car or comes at you with an axe.
- Fleetari dumps your car in a lake.
- Jani punches you out.
- The pig man can win your house.

The family thread is: absent parents, grandma Sirkka Kesseli, uncle Toivo Kesseli, and the cousin who drives drunk.

### Cited Findings

**Name corrections** (common confusions)
- **Kesselinperä is a place, not a person.** The uncle is Toivo Kesseli. [RU](https://steamcommunity.com/sharedfiles/filedetails/?id=3013404410); [Toivo](https://my-summer-car.fandom.com/wiki/Toivo) (snippet)
- **Sirkka is grandma**, not a septic customer. [wikiwiki.jp index](https://wikiwiki.jp/msc/data/%E4%BA%BA%E7%89%A9); RU
- **"Jokke" (Jouko Ollevi) is one person with several roles:** the drunk you drive home, the kilju buyer, the man who moves house, and the secret millionaire.
  - Patch notes call him the "drunk lifter", "kilju guy" and "drunk guy", and later "Jokke". [PN feed](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=516750&count=100&maxlength=0&format=json&feeds=steam_community_announcements) (primary)
  - A different Jokke is a pub regular, alongside Simppa. RU; [CHARS](https://steamcommunity.com/app/516750/discussions/2/4521136683853205272/)
- **The farmer (Tohvakka) and the firewood buyer (Livaloinen) are two different people.** RU; CHARS
- **The Ventti dealer is called Ritoranta** in community sources; the developer calls him the "Ventti-pig". DE; PN 29.05.2020

**Character table** (sources: [RU](https://steamcommunity.com/sharedfiles/filedetails/?id=3013404410), [DE](https://steamcommunity.com/sharedfiles/filedetails/?id=1722145768), [HOW](https://steamcommunity.com/sharedfiles/filedetails/?id=3363524807), [COND](https://steamcommunity.com/sharedfiles/filedetails/?id=3655022964), [GamePressure grandma](https://www.gamepressure.com/my-summer-car/the-grandmother/z5c7e6), and [PN feed](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=516750&count=100&maxlength=0&format=json&feeds=steam_community_announcements); all community except PN)

| Name | Role | Where | Schedule | Gives / asks | Reacts to abuse |
|---|---|---|---|---|---|
| Teimo Pielinen | Shopkeeper and pub owner | Shop and pub, Peräjärvi; cycles from his own house | Shop 10–20 Mon–Sat; pub 20–02; cycles home after 02:00 | Groceries, fuel, parcels, lottery; Friday advert job; phones about parcels or unpaid fuel | Bills broken windows; angry phone demands after fuel theft (the owed amount can double or triple); since 08.09.2025 shuts the till if you urinate in the store |
| Leif Fleetari | Mechanic and rally organiser | Loppe garage | Mon–Fri 08–16; rally tent at weekends | Repairs and parts; Ferndale loan; vandalism and junk-car jobs; discount 10% → 40% | Keep his Ferndale too long and he dumps your Satsuma in a lake or swamp and repossesses the Ferndale (formalised 30.12.2024) |
| Jouko "Jokke" Ollevi | Drunk; kilju buyer; secret millionaire | Old house by the railway near Loppe, later a new flat in Peräjärvi | Calls ~02:00 when the pub closes | Ride-home pay; buys kilju; moving job; hidden cash suitcase | Fake kilju triggers sabotage (all four tyres 36%, or brake, radiator, oil or fuel line 16% each). Stealing the suitcase brings axe attacks. |
| Toivo Kesseli | Uncle; runs a contracting and septic business; heavy drinker | Kesselinperä | Appears after car-build milestones | Lends the van, then hands over the Gifu septic truck | Put fuel oil in his van and he is fined for tax fraud and sells the Gifu |
| Sirkka Kesseli (78) | Grandma | House near the railway | Outside 08–16; calls about every 3 h; Sunday church calls | Grocery and fish errands; church rides; pays after you listen to her stories | Scolds rude gestures and eventually stops talking to you |
| Pena | Cousin; drunk driver of a small green car | Roams rural roads | Random | Hitchhiking rides home; tows your car home (23.12.2018) | Speeds up if insulted; can be killed (05.02.2017) |
| Jani "Jasu" Kärlä | Rude street racer, yellow Ricochet | Outside Teimo's or at the dance pavilion | Wed, Fri, Sat, Sun 16:00–02:00, not during a rally (HOW); RU says 00–04 and 16–24 | Insults you, races you | Punches you out |
| Petteri Kaartoranta | Friendly racer, blue Svoboda 180 | Same places as Jani | Saturday dances | Sells booze: asks 1,000 mk, haggles down to 600 | Hits back |
| Suski | Jani's girlfriend, later the player's | With Jani; dance nights | — | The date leads to a pregnancy call and the game's ending | — |
| Lindell | Vehicle inspector | Inspection station | Mon–Fri 08–16 | 325 mk inspection; plates | Miserable, sometimes cries; strict about the Satsuma |
| Kari Lätänen | Bus driver | Bus | Timetable | 25 mk rides | Throws out annoying passengers; quits for good if the bus gets badly stuck (29.05.2020) |
| Ritoranta ("Ventti pig") | Half-man, half-pig card dealer | Lakeside cabin | 20:00–08:00 | Ventti; you can win his Ruscko and house or lose yours | Flips the table and crawls off squealing when he loses his house |
| Tohvakka | Elderly farmer after a heart attack | Farm east of Peräjärvi | First call ~6,000 s after a new save (HOW) | 23 hay bales (3,500 mk), then moving the combine (1,500 mk) | — |
| Livaloinen | Firewood buyer, about 40 | His house, name on the mailbox | Drinks outside | Firewood orders by phone | — |
| 5 waste-well owners | Septic customers | 5 houses | Call when their well is full, once you hold the truck keys | Septic job | Some reportedly fail to pay |
| Water-facility worker | Takes septic loads | Water facility | Mon–Fri 08–16 (DE) | Legal disposal for a fee | — |
| Kuski and passenger | Designated driver, crimson EDM 500LX | Dance hall | Saturdays (09.05.2019) | Drives a drunk player home | Can be goaded into speeding (01.04.2021) |
| Simppa and Jokke | Pub regulars | Pub Nappo | Pub hours | Background; show up at Jouko's parties | — |
| Dance-hall fighter ("wristwatch guy") | Drunk brawler | Dance pavilion and pub | Saturday nights | Fist fight; you can win his watch | Draws a knife if he loses his cap (08.09.2025) |
| Jörkka Sten, band, bouncer | Singer and security | Dance pavilion | Saturday nights | Songs and jokes | Bouncer ejects troublemakers |
| Reijo Nieminen | Sports-field guard | Sports field | — | — | Shotgun warning shots |
| Lantakari | Strawberry farmer | Strawberry field | 06–20 | Buys berries by the box | — |
| Rally parts salesman | Trader | Rally area | Rally weekends | 12 engine parts cheaper than Fleetari | — |
| K. Nygren | Techno Victra driver (267 hp); never seen behind tinted windows | Highway, drag strip | Fridays at the drags | AI drag opponent | — |
| Police | Checkpoints, chases, arrests | 3 highway checkpoints | See section 7 | Fines, breath tests, jail | — |

**Family and backstory**
- **The player:** unnamed, aged 18 or 19. His parents are on holiday in Tenerife, leaving him the family home. [Wikipedia](https://en.wikipedia.org/wiki/My_Summer_Car) (secondary)
- **The parents' note:** asks him to fix his father's Satsuma, get it through inspection, and go easy on drinking. [RU](https://steamcommunity.com/sharedfiles/filedetails/?id=3013404410) (community)
- **The intro** shows the player's birth in a car in 1976. RU (community). The intro was added 13.03.2017. [PN feed](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=516750&count=100&maxlength=0&format=json&feeds=steam_community_announcements) (primary)
- **The Kesselis:** Toivo is the brother of the player's mother. Most of the family in the region is absent or dead. [Toivo](https://my-summer-car.fandom.com/wiki/Toivo) (snippet)
- **The cousin:** patch notes call the green car "the cousin's car" (29.05.2020) and add cousin voice lines plus the cousin as a possible cellmate (30.12.2024). [PN 30.12.2024](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=516750&count=1&enddate=1735603200&maxlength=0&format=json&feeds=steam_community_announcements) (primary)
  - DE says the cousin is Toivo's son. DE (community)
  - Pena's character is said to be modelled on a real Finnish man caught drunk-driving about 100 times. [NamuWiki](https://en.namu.wiki/w/My%20Summer%20Car/%EB%93%B1%EC%9E%A5%EC%9D%B8%EB%AC%BC); RU (community)
- **Pig-man lore:** grandma says the pig man killed his father after losing at cards. DE (community)

**AI traffic and world actors**
- **Highway AI** ([PN feed](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=516750&count=100&maxlength=0&format=json&feeds=steam_community_announcements), primary):
  - Randomised, and less likely to drift into your lane (18.08.2018).
  - Retuned (12.08.2021).
  - Switches high and low beams at night (30.12.2024).
  - Steers around parked player cars (08.09.2025).
  - Killing AI drivers in a crash carries 5 days of jail (29.05.2020).
- **Amis cars:** added 05.02.2017 and 04.09.2017. Since 09.05.2019 they no longer spawn every day. [PN 09.05.2019](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=516750&count=1&enddate=1557446400&maxlength=0&format=json&feeds=steam_community_announcements) (primary)
- **Other moving actors:** an AI beer truck (spawn fix 08.09.2025) and an AI boat on the lake (route fix 21.09.2025). [PN feed](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=516750&count=100&maxlength=0&format=json&feeds=steam_community_announcements) (primary)
- **Teimo's bike rides:** an amis car can knock him off his bicycle at night. The shop then stays shut the next morning. [Teimo's house](https://my-summer-car.fandom.com/wiki/Teimo's_house) (snippet)
- **Rally:** AI cars race the stages on Saturdays and Sundays (20.08.2019); spectators were added 23.02.2018. PN (primary). All rally drivers wear identical helmets and suits. DE (community)
- **Gestures, not dialogue choices:** there is a nod or wave key, a middle-finger gesture, three cursing buttons and drunken speech.
  - Since 29.05.2020 pedestrians react to waves. PN (primary)
  - [Kotaku 2016](https://kotaku.com/22-life-lessons-i-learned-from-a-permadeath-car-game-1788208794) (press); [Carsales](https://www.carsales.com.au/editorial/details/game-preview-my-summer-car-104973/) (press: snippet)

### Inferences
- **The 02:00 pub closing is a hub moment.** Teimo cycles home, Jokke phones, the amis cars are out, and the uncle may be at the pub. Overlapping schedules produce unscripted incidents.
- **Patch notes use role labels** (kilju guy, cousin, farmer) more than names. Most surnames come from community readings of in-game text.
- **Content warning for adaptation:** several arcs involve drunk driving, suicide (community reports about Jokke), weapons and pregnancy.

### Gaps
- No verbatim dialogue collected.
- Homes of Teimo, Pena, Jani, Petteri and the septic owners not found.
- Conflicting values: Jani's hours, grandma's location, and Jokke's pay (see section 3).
- When the pig man, Lindell and Suski first appeared is unclear.

---

## 3. Jobs and income

### Takeaway
About 20 income sources exist. Five carry most of the money:
- **Septic wells:** 1,200 mk each × 5 houses.
- **Firewood:** 20 mk per split piece, up to 3,200 mk per load.
- **Kilju sold to Jokke:** about 170 mk per bottle for a good batch.
- **Fleetari's 4 junk cars:** 10,900 mk, paid once.
- **Rally:** an Amateur win pays 8,000 mk against a 1,000 mk entry.

Pay is mostly limited by **how often a job comes up** (calls, cooldowns, weekly slots) and by risk, not by low rates.

### Cited Findings

**Income table** (c = community, p = primary)

| Method | How it works | Payout | Requirements, limits, risks | Sources |
|---|---|---|---|---|
| Septic wells | The owner phones when the well is full. Drive the Gifu there, pump, and get paid on site. Then unload at the water facility for a fee. | 1,200 mk per well; 5 wells = 6,000 mk per full round | Gifu keys come via the uncle. A full refuel costs more than 1,000 mk. Dumping waste illegally is a felony, fined by mail (24.10.2017). You can die in a well. Fill levels have been randomised since 30.12.2024; partly full wells sometimes pay in full since 20.01.2025. | [PinDrop jobs](https://pindrop.gg/my-summer-car/jobs) c; [GamePressure Gifu](https://www.gamepressure.com/my-summer-car/gifu-truck/z3c7e4) c; PN p |
| Firewood | Phone order. Split logs with an axe, load the flatbed, deliver. | 20 mk per split piece; cap 160 pieces = 3,200 mk. Unsplit logs pay 0. | Tractor and flatbed; an order delay since 30.04.2018. One player waited 4+ in-game days for a call; half a flatbed paid 1,600. | [PinDrop money](https://pindrop.gg/my-summer-car/guides/how-to-make-money) c; [Steam thread](https://steamcommunity.com/app/516750/discussions/2/312265526376684085) c; PN p |
| Kilju (sugar wine) | 6 sugar + 1 yeast + water in the bucket, lid on, wait, bottle, sell to Jokke at his house | ~170 mk per bottle for a good batch, 70–80 for a weak one; ~20 bottles per bucket; one guide estimates ~3,200 mk profit per batch | Inputs cost ~51 mk (sugar 6.95, yeast 8.95). Wait about 2.5 h (unclear whether real or game time). Jokke tastes it and catches cheats (23.02.2018). You must drink with him, which risks a blackout. | [Steam thread](https://steamcommunity.com/app/516750/discussions/2/1636417554420467846) c; [recipe thread](https://steamcommunity.com/app/516750/discussions/0/1760230437369687332) c; [Ginauz video](https://www.youtube.com/watch?v=78vRvAK5WnU) c; [General guide](https://steamcommunity.com/sharedfiles/filedetails/?id=1706643494) c; PN 13.03.2017 p |
| Junk cars to Fleetari | Haul 4 wrecks (two are in old barns) to his yard | 2,000 + 3,200 + 4,500 + 1,200 = 10,900 mk, once | One-off | [PinDrop money](https://pindrop.gg/my-summer-car/guides/how-to-make-money) c; PN 24.11.2016 p |
| Farm jobs (Tohvakka) | 23 hay bales with the Kekmet's pallet fork and trailer; then move the combine | 3,500 mk + 1,500 mk | One gameplay run took about 17 min | [PinDrop jobs](https://pindrop.gg/my-summer-car/jobs) c; [Ogygia video](https://www.youtube.com/watch?v=kyEzv5l7ZMA) c; PN 29.05.2020 p |
| Rally | Two-day weekend race | Junior 2,500 / 1,750 / 1,000; Amateur 8,000 / 5,000 / 3,000 | Entry 500 or 1,000 mk; inspected car and safety gear (section 6) | [PinDrop rally](https://pindrop.gg/my-summer-car/guides/rally) c |
| Jokke's moving job | His story job, added 23.02.2018 and triggered earlier from 30.04.2018 | 4,000–6,000 mk (wiki snippet) or 7,200 (DE) | Triggers after his 5th ride (~10,000 s later per HOW), and only if you have not stolen his suitcase | [Jouko](https://my-summer-car.fandom.com/wiki/Jouko) (snippet); [DE](https://steamcommunity.com/sharedfiles/filedetails/?id=1722145768); HOW; PN p |
| Driving Jokke home | He calls ~02:00; faster driving pays more (23.12.2018) | 40–60 mk (PinDrop data); 50–1,240 (RU); 500–675 (COND). **These conflict.** | No pay if you leave the drop-off point (01.04.2021) | PinDrop jobs c; RU c; COND c; PN p |
| Other lifts and tips | Uncle, hitchhikers | Random 10–70 mk | — | PinDrop jobs c |
| Grandma | Visit, listen to her stories, put groceries or fish in her basket, drive her to church | Hidden formula (HOW): 3–9 progress points, clamped to 20–1,000 mk; +500 for a church ride; a prison tattoo divides pay by 2.5; leaving early pays nothing. PinDrop: 10 mk per comment; grocery order 65; pike 100 / grilled 200 when she has ordered fish | Following her conversations pays more (23.02.2018). Tattoo penalty since 24.04.2021. | HOW c; PinDrop c; PN p |
| Teimo's advert job | Accept on Friday, deliver adverts to mailboxes, collect pay in shop hours | 25 mk per leaflet (DE); no other figure found | Since 08.09.2025, skipping it lets some store prices keep rising | DE c; PN 09.05.2019, 15.11.2019, 08.09.2025 p |
| Vandalism job (Fleetari) | Dump sewage at the inspection station (COND) | Paid in booze bottles (DE). Raises Fleetari's discount from 10% to 40%. | Comes as a night call (22–06), only once you own the Gifu (HOW) | COND c; DE c; PN 09.05.2019 p |
| Strawberries | Pick and drop off boxes at the field | 40 mk per box (PinDrop) or 60 (GER) | Slow; off the books (23.02.2018) | PinDrop c; GER c; PN p |
| Fishing | Katiska fish trap (see section 6) | Grandma is the only buyer: pike 10 / grilled 20 mk, or 100 / 200 with an open order | — | [PinDrop fishing](https://pindrop.gg/my-summer-car/guides/fishing) c |
| Holiday present | An item in the home yard | 1,000 mk, once | When it appears is unknown | PinDrop money c |
| Jokke's suitcase | Find it at one of 13 spawn points after he reveals his wealth | "Millions" per video titles; unverified | He hunts you with an axe; kilju and ride jobs vanish (2017 video) | [COND](https://steamcommunity.com/sharedfiles/filedetails/?id=3655022964) c; [R0CK3R video](https://www.youtube.com/watch?v=8jFmxm27b4Q) c |
| Ventti | Card game (21-style) vs the pig man, 20:00–08:00 | Bets rise 50 per win from a 150 start (wiki), 200 (forum) or a 50 stake (qnnit). Cap 4,500. At ~4,000–4,100 you can stake the house or the Satsuma. | House edge; reloading resets the bet; wins and losses change stress | [Ventti](https://my-summer-car.fandom.com/wiki/Ventti) (snippet); [Steam thread](https://steamcommunity.com/app/516750/discussions/2/3647273545695307453) c; [qnnit](https://qnnit.com/my-summer-car-every-price-in-every-shop/) c; PN 24.10.2017 p |
| Lottery | 3 mk per box, up to 3 boxes of 7 numbers, one ticket a week; draw Saturday | 4 to 7 matches win; the pot is split between winners; amounts not given | Remote cash-out bug fixed 20.01.2025 | [Prodigy Gamers](https://prodigygamers.com/2025/01/12/my-summer-car-how-to-win-know-you-won-the-lottery/) c; PN p |
| Video poker (pub) | Gambling machine (29.05.2020) | Payout unknown | Players steal the machine (Ginauz video) | PN p; [Ginauz video](https://www.youtube.com/watch?v=6vAl3YsU-XA) c |
| Drag racing | AI drag races on Fridays (23.12.2019) | **No prize found** | — | [PN feed](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=516750&count=100&maxlength=0&format=json&feeds=steam_community_announcements) p |

**Not found:** bottle deposits ("pantti"), scrap selling beyond the junk cars, scratch cards, selling the player's own vehicles, and a starting-money figure.

**Off-the-books income**
- Since 23.02.2018, kilju and strawberry money no longer counts as official income. [PN 23.02.2018](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=516750&count=1&enddate=1519430400&maxlength=0&format=json&feeds=steam_community_announcements) (primary)
- This matters because police fines scale with official income (section 7).

**What the developer and players say**
- **Developer:** the store page pitches the jobs as random paid work that covers food, drink and fuel. [Steam store](https://store.steampowered.com/app/516750/My_Summer_Car/) (primary)
- **Community ranking:** septic is most lucrative; firewood is steady; kilju has a high margin but is slow and capped; junk cars are the best one-off (~10k); Ventti is high risk; strawberries are poor. [Steam thread](https://steamcommunity.com/app/516750/discussions/2/1734336452575828153/); [General guide](https://steamcommunity.com/sharedfiles/filedetails/?id=1706643494) (community)

**Exploits the developer fixed** (all from the [PN feed](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=516750&count=100&maxlength=0&format=json&feeds=steam_community_announcements), primary)
- Firewood chopping exploit (08.11.2016).
- Unlimited sugar in the kilju bucket (17.04.2017).
- Leaving without accepting kilju pay (29.05.2017): Jokke now keeps his money.
- Free fuel (18.08.2018).
- Unlimited wood deliveries in one session (29.05.2020).
- Remote lottery cash-out (20.01.2025).

**YouTube money guides** (community; view counts read 20 Dec 2026 from YouTube watch pages)

| Title (short) | Channel | Views | Date | Method |
|---|---|---|---|---|
| [MY SUMMER MILLIONAIRE! SUITCASE FOUND…](https://www.youtube.com/watch?v=2mkjOPFCSRQ) | GrayStillPlays | ~1.07M | 2017-07-24 | Suitcase (modded gameplay) |
| [ALL WAYS TO MAKE MONEY](https://www.youtube.com/watch?v=aGxrzORUiR0) | LUAR (Russian) | 787k | 2023-09-05 | All methods |
| [How to make Money](https://www.youtube.com/watch?v=wi9qxxHT5U8) | R0CK3R | 493k | 2017-05-09 | Lifts, firewood, kilju, septic, junk cars |
| [Ranking EVERY Job…](https://www.youtube.com/watch?v=jX0HYLoHzlQ) | kurjala | 271k | 2025-09-21 | Job ranking; content not captured |
| [How to Win the Lottery](https://www.youtube.com/watch?v=Il-D3LUzA9Q) | Ginauz | 262k | ~2024 | Lottery |
| [Becoming a Millionaire!…](https://www.youtube.com/watch?v=8jFmxm27b4Q) | R0CK3R | 219k | 2017-07-31 | Stealing Jokke's money |
| [How to Make Perfect Booze (Kilju)](https://www.youtube.com/watch?v=78vRvAK5WnU) | Ginauz | 149k | 2023-07-17 | 6 sugar + 1 yeast, ~2.5 h |
| [Earning EASY Money… Chopping Firewood](https://www.youtube.com/watch?v=VaAIHmYwhC8) | Ginauz | 131k | 2023-08-21 | Firewood |
| [EASIEST Way to make money](https://www.youtube.com/watch?v=6vAl3YsU-XA) | Ginauz | 124k | 2023-06-26 | Stealing the pub poker machine |
| [How to Beat Pigman (Win Ventti)](https://www.youtube.com/watch?v=EV0zfT3o_0c) | Ginauz | 107k | ~2024 | Ventti |
| [Gifu Poop Pump Job like a Pro](https://www.youtube.com/watch?v=wdX9SqnBelE) | Ginauz | 94k | 2024-08-05 | Septic |

### Inferences
**Best-case net per action:**

| Method | Approx. net |
|---|---|
| Septic round | Under ~5,000 mk (after fuel and the fee) |
| Firewood load | ~3,200 mk |
| Kilju bucket | ~1,100–3,350 mk |
| Rally Amateur win | ~6,700–7,000 mk (after entry and inspection) |
| Junk cars | 10,900 mk, once |
| Farm jobs | ~5,000 mk, once |

Money per hour cannot be computed: there is no reliable day length and no job durations.

**Pay models used by the game:**
- Per unit: firewood, strawberries.
- By quality: kilju.
- By speed: lifts.
- By fill level: septic.
- By placing: rally.
- Fixed one-offs: junk cars, farm, present.
- Chance: Ventti, lottery, poker.

**Likely early-game order:**
1. Pocket money and kilju.
2. Septic and firewood, once the uncle's vehicles unlock.
3. One-off windfalls (~17k).
4. Rally, once the car passes inspection.

### Gaps
- Starting cash.
- Septic disposal fee.
- Drag prizes.
- Video poker and lottery payouts.
- Advert pay confirmation.
- Suitcase amount.
- Kilju price formula.
- Real-time job durations.
- Which PinDrop (Dec 2023) values changed in 2024–25 builds.

---

## 4. Spending, prices and economy balance

### Takeaway
**Living is cheap:**
- Groceries cost 5.50–19.95 mk an item; a beer case is 149.
- Bills are about 120 mk for the phone plus ~200 for electricity per billing cycle.

**The big costs:**
- The car, and optional upgrades: magazine parts 49–9,550 mk.
- Fleetari services: up to 21,700 mk at list price.
- Police fines that scale with official income.
- Gambling.

**Inflation:** since Sept 2025, some store prices rise every day until you deliver Teimo's adverts.

### Cited Findings

All prices are base values. Sources: [PinDrop shops](https://pindrop.gg/my-summer-car/shops) (2023 build, data-mined) and the [qnnit list](https://qnnit.com/my-summer-car-every-price-in-every-shop/) (2020–22), both community.

**Teimo's shop: food and everyday items** (mk)

| Item | Price | Item | Price |
|---|---|---|---|
| Milk | 5.50 | Juice concentrate | 12.95 |
| Sugar | 6.95 | Cigarettes | 13.95 |
| Yeast | 8.95 | Potato chips | 14.95 (one snippet says 4.95) |
| Pizza | 9.95 | Grill charcoal | 18.50 |
| Sausages | 10.95 | Ground coffee | 19.95 |
| Macaroni box | 11.95 | Mosquito spray | 32.95 |
| Beer case | 149 | R20 batteries | 34.50 |
| Lottery box | 3 | "Markka-lama" (probably the slot machine; the source doesn't say) | 1 per play (qnnit) |

**Teimo's shop: car supplies** (mk)

| Item | Price | Item | Price |
|---|---|---|---|
| Fuses | 14.95 | Two-stroke fuel | 99 |
| Light bulb | 27.95 | Motor oil | 149 |
| Spray paint | 29 | Coolant | 195 |
| Brake/clutch fluid | 35 | Fire extinguisher | 249 |
| Oil filter | 59 | Fan belt | 295 |
| Spark plugs | 99 | Car battery | 495 |

"Suomi" wheel, seat and dash covers cost 79, 169 and 299.

**Pub** (mk): coffee 7, beer 8, cigarettes 17, sausage with fries 25, vodka shot 30.

**Fuel, per litre at Teimo's**

| Fuel | 2023 build data | 2020–22 list |
|---|---|---|
| 98 petrol | 4.75 | 5.23 |
| Diesel | 4.23 | 3.83 |
| Light fuel oil (tax-free; illegal in road vehicles) | 2.13 | 2.42 |

Fuel prices have floated since 18.08.2018. [PN feed](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=516750&count=100&maxlength=0&format=json&feeds=steam_community_announcements) (primary)

**Fleetari services** (list price, mk; [qnnit](https://qnnit.com/my-summer-car-every-price-in-every-shop/), community)
- **Body panels and small jobs:** bootlid 475; alignment 495; hood 620; bumper 780; fender 845; door 1,230.
- **Mechanical:** brakes 1,230; engine adjustment 1,290; final gear 1,350; windshield 2,110; motor tuning 4,065; roll cage 5,500.
- **Tyres:** 1,750–3,200 per set.
- **Major repairs:** body repair 8,750; engine repair 8,915; suspension straightening 9,200.
- **Paint:** 10,150 / 13,900 / 18,950 / 21,700.
- **Dyno:** 195 per hour.

**Fleetari's parts counter** (mk): starter 295, piston 349 each, clutch disc 375, crankshaft 915, gearbox 1,950, engine block 2,490.
- The rally parts salesman sells 12 of the same parts cheaper, saving 2,734 in total. Examples: crankshaft 400, rocker shaft 300. [PinDrop rally](https://pindrop.gg/my-summer-car/guides/rally) (community)

**Mail-order parts magazine:** 46 items, 49–9,550 mk, adding up to ~63,950. Examples:
- Racing harness 645.
- Twin carbs 1,750.
- N2O kit 5,145.
- Racing carbs 7,250.
- Rally suspension 9,550.
- Rally wheels 2,590.

[PinDrop car parts](https://pindrop.gg/my-summer-car/car-parts) (community)

**Other costs** (mk)

| Item | Price | Source |
|---|---|---|
| Inspection | 325 per attempt | [PinDrop](https://pindrop.gg/my-summer-car/guides/pass-inspection) |
| Bus | 25 | — |
| Rally entry | 500 or 1,000 | — |
| Petteri's booze | 1,000, haggled to 600 | — |
| Computer (from a mailbox ad) | 6,495 | qnnit |
| Breaking Teimo's window | 2,760 | qnnit |
| Electricity | 0.78 per kWh | PinDrop; [HOW](https://steamcommunity.com/sharedfiles/filedetails/?id=3363524807) |

**Store and repair-shop rules** (primary unless noted)
- **Hours and restocking:** the store is open 10–20 (since 23.02.2018) and restocks Thursdays (since 20.08.2019). Each purchase goes in its own bag (09.05.2019). [PN feed](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=516750&count=100&maxlength=0&format=json&feeds=steam_community_announcements)
- **Inflation:** since 08.09.2025, some store prices keep rising until you deliver enough adverts. [PN 08.09.2025](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=516750&count=1&enddate=1757376000&maxlength=0&format=json&feeds=steam_community_announcements)
  - The wiki puts the rise at +0.054 per in-game day from 1.0, reset when the advert job is completed. [Teimo's shop](https://my-summer-car.fandom.com/wiki/Teimo's_shop) (wiki snippet)
- **Fleetari discounts:** 10% by default and 40% after the vandalism job (09.05.2019). 75% off on 24–26 December (23.12.2019). [PN feed](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=516750&count=100&maxlength=0&format=json&feeds=steam_community_announcements)
  - Fleetari's part repairs restore parts to only about 80%. [Steam discussion](https://steamcommunity.com/app/516750/discussions/2/2259060348505243317/) (community: snippet)
- **Mail order:**
  - You pay only for delivered parts (08.11.2016), and delivery is slow (29.05.2017).
  - Since 15.11.2019, parcels and advert pay can only be collected during shop hours. [PN feed](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=516750&count=100&maxlength=0&format=json&feeds=steam_community_announcements)
  - Delivery takes about 1 h 25 min of real time. The timers run in real time, so sleeping does not speed them up. [Steam thread 2019](https://steamcommunity.com/app/516750/discussions/2/3344417304759156729) (community)

### Inferences
- **A typical grocery run** costs about 64 mk; add a beer case and cigarettes and it is about 227 mk.
- **Utilities** come to about 320 mk per 4-hour billing cycle (see section 5).
- **Repeatable jobs pay 1,200–3,500 per action,** so living costs are trivial. The economy's real tension is in car parts, Fleetari repairs, fines and gambling.
- **If the +0.054 per day inflation applies:** prices are ×1.54 by day 10 and ×2 by about day 18.5. This creates a slow "do your chores" pressure tied to a weekly job.
- **Must-buy store items for a running car** probably total around 1,300 mk: belt, battery, oil filter, plugs, oil, coolant and fluid. Add 325 per inspection and fuel. The car-building researcher should confirm.

### Gaps
- Live prices after the Sept 2025 inflation change, and which items inflate.
- Cost of plates and of the windshield tax sticker (required since 08.09.2025).
- Typical total spend for a playthrough.
- Starting cash.

---

## 5. Household and daily life

### Takeaway
The house is a small simulation:
- **Power:** metered electricity (0.78 mk/kWh) and a phone bill arrive by mail on a timer. Unpaid power is cut.
- **Storms:** thunderstorms cause blackouts, blown fuses, and a rare lethal "thunder phone call".
- **Fire:** the sauna, stove, TV, a cigarette in bed, and grills or barrels used indoors can all burn the house down.
- **Food:** spoils outside the fridge.
- **Phone and mail:** most jobs, errands and story beats arrive by phone or mail.

### Cited Findings

**Bills**
- **Introduced:** electricity bills on 24.10.2017; phone bills on 24.10.2018. [PN feed](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=516750&count=100&maxlength=0&format=json&feeds=steam_community_announcements) (primary)

| Bill | Amount | Timer | If unpaid | Sources |
|---|---|---|---|---|
| Electricity | kWh used × 0.78 mk. About 200 mk typical; can reach several hundred. | New bill every 14,400 s. Power cut once more than 22,000 s pass since the last payment. | Lights, TV and the electric sauna stop until you open (pay) the bill from the mailbox. | [HOW](https://steamcommunity.com/sharedfiles/filedetails/?id=3363524807); [GamePressure](https://www.gamepressure.com/my-summer-car/why-is-there-no-electricity/z2c7ec); [qnnit](https://qnnit.com/my-summer-car-every-price-in-every-shop/) (community) |
| Phone | 120 mk base, plus 0.48 per Tele-BBS connection and 0.06 per 5 s online (HOW). PinDrop gives different rates. | Same timers | Tele-BBS access blocked | HOW; [PinDrop shops](https://pindrop.gg/my-summer-car/shops); [Phone bill](https://my-summer-car.fandom.com/wiki/Phone_bill) (snippet) |

**Storms and electrics** ([HOW](https://steamcommunity.com/sharedfiles/filedetails/?id=3363524807), community, unless noted)
- **Blackouts:** each lightning strike within 2,000 m of home (3,000 m before 08.09.2025) has a 20% chance of a blackout. If it causes one, there is a 10% chance of blowing a random fuse, about 2% per strike.
- **Thunder phone call:** strikes within 1,000 m have about a 1% chance of ringing the phone. Answering that call has a 10% chance of killing the player.
- **Fuses:** changing a fuse with the power on carries a 0.05% death chance.
- **Patch history** ([PN feed](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=516750&count=100&maxlength=0&format=json&feeds=steam_community_announcements), primary):
  - Storm power cuts lengthened (29.05.2020).
  - Storms made less severe on average (08.09.2025).
  - Installing the alternator or starter with the battery connected can shock you (08.09.2025).

**Sauna, shower and fire**
- **Sauna basics:** the wooden sauna at the cottage was added 05.02.2017. Since 04.09.2017 the sauna no longer cleans you; showering and swimming do. [PN feed](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=516750&count=100&maxlength=0&format=json&feeds=steam_community_announcements) (primary)
  - The stove has temperature and timer knobs and works from about 50 °C; 80 °C is recommended.
  - Throwing water on the stones makes steam, and hotter means faster stress relief.
  - [GamePressure sauna](https://www.gamepressure.com/my-summer-car/how-do-i-use-the-sauna/zec821); [gamerblurb](https://gamerblurb.com/articles/how-to-use-the-sauna-in-my-summer-car) (community: snippets)
- **Sauna fire:** at maximum temperature the stove smokes after 750 s, then catches fire after a random 110–230 s. HOW (community)
- **Other fire sources** (HOW, community):
  - Stove: smoke at a hazard value of 700, fire at 1,000.
  - TV: 0.118% chance per 297 s by day and per 120 s by night; 0.039% per 120 s during the rally broadcast.
- **House-fire history** ([PN feed](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=516750&count=100&maxlength=0&format=json&feeds=steam_community_announcements), primary):
  - House fires and cigarette-in-bed fires added 05.12.2017.
  - Grills and garbage barrels used indoors can start fires (20.08.2019).
  - The 249 mk extinguisher was added 29.05.2017.

**Food spoiling**
- **What spoils:** sausages, pizza, macaroni, moose meat and pike spoil outside the fridge, and milk needs it. [KosGames](https://kosgames.com/my-summer-car-all-player-attributes-guide-41236/); [GamePressure](https://www.gamepressure.com/my-summer-car/character-attributes/z1c7c4) (community: snippets)
- **Player reports:** milk spoiled in about 2 days, sausages lasted more than a week in the fridge, and chips never spoil. [Steam thread 2023](https://steamcommunity.com/app/516750/discussions/2/3781372783224856353) (community)
- **A mod's default rates:** 0.034 per tick outside the fridge, 0.0005 in the fridge and 0.0001 in the freezer, so the fridge is about 68× slower. These are the mod's defaults, not confirmed game values. [FridgeAPI mod](https://github.com/maceeikodev/FridgeAPI) (community)

**Phone and mail**
- **Callers:**
  - Teimo: parcels, fuel theft.
  - Fleetari: repair done, vandalism job, wants his Ferndale back, rally congratulations.
  - Grandma: about every 3 h; Sunday church.
  - Jokke: around 02:00.
  - The farmer, the firewood buyer, the septic customers.
  - Suski: pregnancy call.
  - Thunder.

  Sources: [PHONE thread](https://steamcommunity.com/app/516750/discussions/2/2260188150873634246/); [HOW](https://steamcommunity.com/sharedfiles/filedetails/?id=3363524807); [GamePressure grandma](https://www.gamepressure.com/my-summer-car/the-grandmother/z5c7e6) (community); [PN feed](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=516750&count=100&maxlength=0&format=json&feeds=steam_community_announcements) (primary)
- **Phone requirements:** it must be plugged in and paid for calls to arrive. Since 24.04.2021 you cannot answer while wearing a helmet or with both hands full. PHONE (community); PN (primary)
- **No outbound ordering:** no evidence of phoning for pizza or a taxi was found.
- **Mailbox contents:** bills, an ad catalogue, the computer ad (8,000 s into a new save), a Pro Pilkki letter (2,000 s after buying the computer), the day-21 inspection reminder, and septic-dumping fines. HOW; [PinDrop inspection](https://pindrop.gg/my-summer-car/guides/pass-inspection) (community); PN 24.10.2017 (primary)

**Sleep**
- **When you can sleep:** only above 10% fatigue.
- **Hours skipped:** 2–10, scaled to fatigue.
- **Side effects:** other needs rise, dirtiness rises 10%, and a wanted arrest can happen while you sleep.
- [HOW](https://steamcommunity.com/sharedfiles/filedetails/?id=3363524807) (community)
- Since 18.08.2018, fatigue causes blackouts rather than death. You can also sleep in the truck, on the landfill sofa and on the Satsuma's back seat. [PN feed](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=516750&count=100&maxlength=0&format=json&feeds=steam_community_announcements) (primary)

### Inferences
- **The sauna:** left at maximum, the house can burn in about 15–16 minutes.
- **Utility bills are tiny next to job pay.** Their design role is friction and remembering, not money pressure.
- **The phone is the game's quest log.** Missing calls (unplugged phone, being away, or in a storm) means missing work.

### Gaps
- Whether bill timers run in real time or game time.
- What a house fire destroys, and whether it ends the run.
- Whether the fridge needs power.
- Whether there is any water bill (none found).

---

## 6. Events, activities, weekly schedule and random events

### Takeaway
The week has a fixed rhythm:
- **Weekdays:** work, with garages and inspection open.
- **Thursday:** the shop restocks.
- **Friday:** adverts, drag racing, and a higher chance of police.
- **Saturday:** rally day 1, dance night and the lottery draw.
- **Sunday:** rally day 2, grandma's church ride, and the shops closed.

Random hazards layer over this rhythm: moose at night, thunderstorms, wasps, the train, drunk AI drivers and police checkpoints.

### Cited Findings

**Weekly schedule** (pulled together from the sources cited in this section and in sections 1–2)

| Day | Fixed openings and events | Chance-based or conditional |
|---|---|---|
| Mon–Fri | Shop 10–20; pub 20–02; Fleetari, inspection and water facility 08–16 | Checkpoint chance 10% per day (Mon–Thu) |
| Monday | — | Jokke party at his new flat guaranteed (after 22:00) |
| Wednesday | — | Jani out 16:00–02:00 |
| Thursday | Shop restocks (00:01 per RU) | — |
| Friday | Teimo's advert job; drag racing at the airfield | Checkpoint 50%; Jani out |
| Saturday | Rally day 1. Dance night (20–04 or 20–02): Jörkka's band, fighter, Petteri's booze, Kuski. Lottery draw, results after 21:00. Garages and inspection closed. | Checkpoint 50%; Jani out (not during the rally) |
| Sunday | Rally day 2, with prizes at the Sunday finish. Shop (and probably pub) closed. Grandma's church-ride call. | Checkpoint 50%; Jokke party guaranteed |
| Every day | Ventti dealer 20–08; strawberry field 06–20; grandma outside 08–16; jail release 06–18 | Jokke's ride call around 02:00 (60% roll if you sleep at home with the phone plugged in); moose 22–06; Jokke party 30% on other days; storms |

Sources for the schedule:
- [PN feed](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=516750&count=100&maxlength=0&format=json&feeds=steam_community_announcements) (primary)
- [HOW](https://steamcommunity.com/sharedfiles/filedetails/?id=3363524807), [PinDrop rally](https://pindrop.gg/my-summer-car/guides/rally), [Prodigy Gamers](https://prodigygamers.com/2025/01/12/my-summer-car-how-to-win-know-you-won-the-lottery/), [Jörkka](https://my-summer-car.fandom.com/wiki/J%C3%B6rkka) (snippet), [RU](https://steamcommunity.com/sharedfiles/filedetails/?id=3013404410), [GER](https://steamcommunity.com/sharedfiles/filedetails/?id=1806658971) (community)

**Rally** (main source: [PinDrop rally](https://pindrop.gg/my-summer-car/guides/rally), community, from game scripts)
- **History** ([PN feed](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=516750&count=100&maxlength=0&format=json&feeds=steam_community_announcements), primary):

  | Date | Change |
  |---|---|
  | 19.12.2016 | Rally needs installed safety gear |
  | 23.02.2018 | Two-day format with two special stages; spectators |
  | 20.08.2019 | AI rally cars |
  | 15.11.2019 | Helmets required |
  | 29.05.2020 | Junior and Amateur cups; all tyres allowed except racing slicks; running over a spectator becomes a crime |
  | 30.12.2024 | Flying-start penalty |

- **Format:** Saturday and Sunday stages. Prizes go by the two-day total and are collected at the Sunday finish.
- **Registration:** at a form at each day's start. The entry fee (500 or 1,000 mk) is charged once.
- **Entry checks:** PinDrop says the form checks seven things and stops at the first failure. Its list covers:
  - helmet worn;
  - car inspected and registered;
  - racing harness (645 mk);
  - roll cage;
  - fire extinguisher (249 mk);
  - allowed tyres;
  - sobriety (drunk value of 1 or less);
  - the entry money.
- The inspection station is closed at weekends, so you must pass inspection on a weekday beforehand.
- **Classes:** you start at 1 class point. Each Junior result adds 1, plus 4 for gold, 2 for silver and 1 for bronze. Amateur opens at 10 points.
- **AI times:**

  | Class | Saturday | Sunday |
  |---|---|---|
  | Junior | 355–490 s | 385–420 s |
  | Amateur | 325–460 s | 355–390 s |

  So each stage takes about 5.5–8 minutes. Sources: PinDrop; [HOW](https://steamcommunity.com/sharedfiles/filedetails/?id=3363524807)
- **Penalties:** 60 s per parc fermé violation; jump-start penalties too.
- **Prizes:** see section 3. An Amateur gold triggers a call from Fleetari.
- **TV:** the rally is broadcast on TV, which has its own fire-risk roll. HOW (community)

**Drag racing**
- AI drag racing was added 23.12.2019. [PN feed](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=516750&count=100&maxlength=0&format=json&feeds=steam_community_announcements) (primary); [OnlineRaceDriver, 28 Dec 2019](https://www.onlineracedriver.com/2019/12/28/new-my-summer-car-update-brings-drag-racing/) (press; no rules or prizes given)
- **Where and when:** at the airfield with 3 tents, timing boards and a start light. Racing is legal on Fridays. A Friday organiser assigns lanes. K. Nygren's 267 hp Techno Victra is a known opponent. [GER](https://steamcommunity.com/sharedfiles/filedetails/?id=1806658971); [DE](https://steamcommunity.com/sharedfiles/filedetails/?id=1722145768); [RU](https://steamcommunity.com/sharedfiles/filedetails/?id=3013404410) (community)
- **Achievement:** a DRAG achievement exists, unlocked by 1.7% of players. [Steam achievements API](https://api.steampowered.com/ISteamUserStats/GetGlobalAchievementPercentagesForApp/v0002/?gameid=516750&format=json) (primary)
- **No hours or prizes were found.**

**Dance night**
- **Added 18.08.2018:** Saturday dancing with fist fights. [PN feed](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=516750&count=100&maxlength=0&format=json&feeds=steam_community_announcements) (primary)
- **Band:** Jörkka Sten's band plays every Saturday 20:00–04:00. [Jörkka](https://my-summer-car.fandom.com/wiki/J%C3%B6rkka) (wiki snippet). RU gives 20–02.
- **Other people there:**
  - Petteri sells booze on Saturdays (23.12.2018).
  - Kuski spawns on Saturdays (09.05.2019).
  - Since 08.09.2025 the fighter pulls a knife if he loses his cap.
  - [PN feed](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=516750&count=100&maxlength=0&format=json&feeds=steam_community_announcements) (primary)
- **The watch:** winning the fight earns the fighter's watch. [Steam thread (snippet)](https://steamcommunity.com/app/516750/discussions/2/1742231705675678408) (community)

**Ventti (card game)**
- **Patch history:** added 24.10.2017 with cars and houses as stakes; results affect stress (05.12.2017); betting made easier (23.12.2018); fix for the pig winning your house (29.05.2020). [PN feed](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=516750&count=100&maxlength=0&format=json&feeds=steam_community_announcements) (primary)
- **When and stakes:** the dealer plays 20:00–08:00. Stakes are covered in section 3.

**Lottery**
- **Ticket:** one per week at Teimo's counter, 3 mk per box, up to 3 boxes of 7 numbers.
- **Draw:** Saturday. Results are on the home TV, channel 301, after 21:00.
- **Prizes:** 4 to 7 matches win, and the pot is split between winners.
- Any win earns the Lottery Winner achievement.
- [Prodigy Gamers, Jan 2025](https://prodigygamers.com/2025/01/12/my-summer-car-how-to-win-know-you-won-the-lottery/) (community); added 15.11.2019 per [PN feed](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=516750&count=100&maxlength=0&format=json&feeds=steam_community_announcements) (primary)

**Indoor entertainment** ([PN feed](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=516750&count=100&maxlength=0&format=json&feeds=steam_community_announcements), primary)
- **TV:** night TV (08.11.2016), and Teletext with the weather on page 188 (23.12.2018).
- **Computer:** a purchasable computer with Tele-BBS (24.10.2018), and Pro Pilkki "Peräjärvi edition" (15.11.2019).
- **Pub:** a video poker machine, plus fixes to a game called "Run the Gauntlet" (29.05.2020).
- **17 computer-game achievements:** the Steam achievement list has 17 entries prefixed "386_". [Achievements API](https://api.steampowered.com/ISteamUserStats/GetGlobalAchievementPercentagesForApp/v0002/?gameid=516750&format=json) (primary)
  - Their names: PROPILKKI, GAUNTLET, RALLY95, JOULU, GRILLI, FISHGAME, ALCO, RAPULA, ALLIKKO, PIENO, SORMILKI, WILDVEST, WORLDMAN, MASSACRE, FILOSOFI, INVAPASI, JFKRACE.

**Fishing and grilling**
- **Gear:** the only fishing tool in the game files is the fish trap (katiska) at the cottage. PinDrop found no rod or lure in the start items or the shop. [PinDrop fishing](https://pindrop.gg/my-summer-car/guides/fishing) (community)
- **How the trap works:**
  - It must be sunk with its hatch closed.
  - It rolls for a catch every 20–60 min of script time.
  - It holds up to 12 pike.
  - Catch chance per roll by area: two "good" areas catch every roll, the average area 50%, the bad area 20%.
- **Patch history:** pike spots added 24.10.2017; fish can be grilled and eaten (04.09.2017); a new grilling system (18.08.2018); no grilling in the rain (29.05.2020); a katiska fix (21.09.2025). [PN feed](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=516750&count=100&maxlength=0&format=json&feeds=steam_community_announcements) (primary)

**Random and conditional events**
- **Moose:** two moose are active 22:00–06:00, each with 13 routes. [HOW](https://steamcommunity.com/sharedfiles/filedetails/?id=3363524807) (community). Routes were randomised and dead moose can be butchered for meat (18.08.2018). PN (primary)
- **Insects:**
  - Wasps were added 23.02.2018, and the player is allergic. PN (primary)
    - A wasp stings 30% of the time within 0.5 m. Each sting adds 21 allergy, and over 100 is fatal.
    - An open door lets a wasp in after 300–1,200 s. HOW (community)
  - A bumblebee hits your face if you drive fast without a windshield (09.05.2019). [PN 09.05.2019](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=516750&count=1&enddate=1557446400&maxlength=0&format=json&feeds=steam_community_announcements) (primary). A helmet prevents this. [Wikipedia](https://en.wikipedia.org/wiki/My_Summer_Car)
  - Mosquito sounds are limited to evening and night (01.04.2021). PN (primary)
- **Weather:** rain and wipers (23.12.2018); weather is saved (24.10.2018); thunderstorms as in section 5. PN (primary)
- **Traffic:**
  - Drunk cousin Pena.
  - The amis racers.
  - The train.
  - Teimo knocked off his bike, which shuts the shop the next morning.
  - Funeral candles appear where the player died in a crash (08.09.2025). [PN 08.09.2025](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=516750&count=1&enddate=1757376000&maxlength=0&format=json&feeds=steam_community_announcements) (primary)
- **NPC consequences:**
  - Fleetari's revenge for an unreturned Ferndale.
  - Jokke's sabotage or axe attack.
  - The uncle's visits, 2,000–5,000 s after build milestones, only when you are asleep or more than 1,600 m from home. HOW (community)

**Time scale and calendar**
- **No official day length.** Community estimates conflict:
  - About 6 real minutes for about 1.2 in-game hours, i.e. ~5 min per game hour, or ~2 h per day. [2016 thread](https://steamcommunity.com/app/516750/discussions/2/215439774867633434)
  - "Maybe 2 minutes" per game hour. Unmeasured; search snippet of a [Steam thread](https://steamcommunity.com/app/516750/discussions/2/312265589446831176).
  - 8 real hours ≈ 4–8 in-game days, including sleep and save skips. [2017 thread](https://steamcommunity.com/app/516750/discussions/2/2906376154326969263)
  - All community.
- **Real-time timers:** many timers (mail orders, firewood, the uncle, Suski's call, Fleetari repairs of 25–45 real minutes) run in real time, so sleeping does not speed them up. [2019 thread](https://steamcommunity.com/app/516750/discussions/2/3344417304759156729); [2021 thread](https://steamcommunity.com/app/516750/discussions/2/3105766250710525782) (community)
- **Day and night:** the game treats 06–20 as day and 22–06 as night. HOW (community)
- **Calendar:** days of the week drive the schedule. No start date was found.
- **Christmas:** the Fleetari discount runs on 24–26 December (23.12.2019). PN (primary)
- **No Juhannus (midsummer) event** was found in the patch notes or in search results.

### Inferences
- **The schedule is the content.** Every weekday has a "reason to be somewhere", and the weekend concentrates events. That gives the player a weekly plan with no quest UI.
- **The Christmas discount** probably uses the real-world date, since the in-game calendar seems to track weekdays only. Unverified.
- **Weekend police (50%) overlaps the drinking and driving events** (dance, pub, rally), a pointed piece of design.

### Gaps
- Drag hours and prizes.
- Exact dance hours.
- Video poker and arcade details.
- Rally stage lengths and locations.
- Real day length.
- What each "386_" game is.
- Whether any random weather event besides storms affects gameplay.

---

## 7. Police and law

### Takeaway
**Checkpoints:** police set up random checkpoints at three highway sites, more often at weekends.

**What they check:**
- speed by vehicle class;
- alcohol;
- inspection and plates;
- seatbelt or helmet;
- radar detectors;
- fuel-oil misuse.

**Fines:** Finnish-style day-fines that scale with official income, so the same offence costs far more as you progress.

**Running and arrest:** running gives instant wanted status and jail. Jail is not game over: days pass, and you are released between 06:00 and 18:00.

### Cited Findings

**Checkpoints**
- **Chance per in-game day or load:** 50% at weekends (Friday counts) and 10% otherwise, at one of three equally likely sites. [HOW](https://steamcommunity.com/sharedfiles/filedetails/?id=3363524807) (community)
- **Patch history** ([PN feed](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=516750&count=100&maxlength=0&format=json&feeds=steam_community_announcements), primary):
  - Random police spawns (24.11.2016).
  - Breath tests (31.07.2017).
  - A fine sheet to open (29.05.2020).
  - Checkpoint areas made safer (30.12.2024).

**Speed limits**
- Petrol cars 100 km/h, diesels 80, moped 45. [NamuWiki](https://en.namu.wiki/w/My%20Summer%20Car/%EA%B3%B5%EB%9E%B5) (community: snippet)
- The van and truck 80 limit is confirmed in the patch notes (31.07.2017). PN (primary)

**Fine formula** (decompiled; [HOW](https://steamcommunity.com/sharedfiles/filedetails/?id=3363524807), community)
- **Day-fine value** = clamp((official net income − 1,530) ÷ 60, 35, 90,000).
- **Total fine** = day-fine value × clamp(days, minimum, 180) + any fixed fine.
- **Checked against real fine sheets players posted in 2016–17:**
  - At 109,640 income, a day-fine of 1,802 mk.
  - At 15,590 income, 120 day-fines = 28,120 mk.

  [Steam 2016](https://steamcommunity.com/app/516750/discussions/2/312265256997032022); [Steam 2017](https://steamcommunity.com/app/516750/discussions/2/1480982971158807885/) (community)
- **The cap rose** from 120 day-fines (2016) to 180 (2025 decompile).

**Fines** (HOW, community; dates from PN, primary)

| Offence | Day-fines or fixed fine | Notes |
|---|---|---|
| Speeding | 1 day-fine per km/h over (minimum 2) | Moped over 60 counts as "dangerous": 28 |
| Drunk driving | 6 per 0.1 alcohol level | Breath test since 31.07.2017 |
| Unregistered or uninspected vehicle | 8 | Fixed so it fines uninspected Satsumas (24.10.2017) |
| Missing or expired plates | 8 | The Ruscko is fined (29.05.2020) |
| Not stopping at a checkpoint | 20 | Instant wanted + 3 days jail (29.05.2020) |
| Attacking an officer | 45 | Running over a cop means instant wanted (15.11.2019) |
| Radar detector | 20 | — |
| No seatbelt | 420 mk fixed | — |
| No moped helmet | 420 mk fixed | Since 15.11.2019 |
| Fuel oil in a vehicle | 1 per 60 L, plus fixed: tractor 12,000, van 60,000, truck 120,000 mk | Tractor exempt with a hay bale aboard (29.05.2020) |
| Illegal septic dumping | 1 per 400 L, fine arrives by mail | Felony since 24.10.2017 |

**Paying and jail**
- **Deadline:** you have 30,000 s (8 h 20 min) to pay before becoming wanted. [HOW](https://steamcommunity.com/sharedfiles/filedetails/?id=3363524807) (community)
- **Arrest:** happens on your next sleep, if you wake between 06:00 and 20:00. If you try to dodge the sentence, police wait at Teimo's (29.05.2020). HOW (community); PN (primary)
- **Jail days** (HOW, community):

  | Offence | Days |
  |---|---|
  | Punching pedestrians | 2 |
  | Evasion | 3 |
  | Traffic fatality | 5 |
  | Running someone over | 10 |
  | Unpaid fines | 1 per 3 day-fines |

  Totals are clamped to 2–1,200 days, and all offences are combined into one sentence (29.05.2020).
- **Jail life** ([PN feed](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=516750&count=100&maxlength=0&format=json&feeds=steam_community_announcements), primary):
  - Release happens 06:00–18:00 (01.04.2021).
  - A sentence of 10 or more days gives prison tattoos (01.04.2021), which cut grandma's pay (24.04.2021).
  - TV in the cell (20.08.2021).
  - Your cousin may be your cellmate (30.12.2024).
- **Rally:** running over a spectator means jail. PN (primary)

### Inferences

**Cost of common offences by income** (from the formula)

| Offence | 35 mk/day-fine (low income) | 391 (≈25k income) | 1,641 (≈100k income) |
|---|---|---|---|
| 10 km/h over | 350 | 3,912 | 16,412 |
| Drunk at 0.5 | 1,050 | 11,735 | 49,235 |

- **Strategy implications:**
  - Off-the-books income (kilju, strawberries) keeps the day-fine low.
  - Weekday driving avoids most checkpoints.
- **Forgiving on most days; ruinous when you are caught late in the game.**

### Gaps
- Whether radar speed traps exist away from checkpoints.
- Whether driving without a licence is an offence.
- What happens to your car on arrest.
- The penalty for the 2025 tax sticker.
- Whether the timers run in real time or game time.

---

## 8. Story, lore, endings, achievements, secrets and Finnish culture

### Takeaway
**The goal:** MSC is mainly a sandbox. Its stated goal is to build and inspect your father's Satsuma while your parents are away.

**The scripted ending:** added in May 2019, it runs through Suski: a date, a pregnancy call, then a hospital dash that mirrors the intro, where the player was born in a car.

**Lore:** comes in fragments, through NPC side-stories: Jokke's hidden millions, the pig man's past, the drunk cousin.

**Achievements:** 77 Steam achievements double as a catalogue of Finnish in-jokes. Their unlock rates show a steep progress funnel:
- 36% got the car to start;
- 14% passed inspection;
- about 2% earned "Thank you for playing".

### Cited Findings

**Story beats**
- **Premise:** summer 1995, Alivieska. The player is 18 or 19, his parents are in Tenerife, and the job is to assemble and upgrade the Satsuma AMP (a Datsun 100A pastiche). The game gives no build instructions. [Wikipedia](https://en.wikipedia.org/wiki/My_Summer_Car) (secondary)
- **Intro:** added 13.03.2017. [PN feed](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=516750&count=100&maxlength=0&format=json&feeds=steam_community_announcements) (primary). It shows the player's own birth in a car in 1976. [RU](https://steamcommunity.com/sharedfiles/filedetails/?id=3013404410) (community)
- **Ending:** the 09.05.2019 update added the game ending and related story content. [PN 09.05.2019](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=516750&count=1&enddate=1557446400&maxlength=0&format=json&feeds=steam_community_announcements) (primary)
  - **Trigger:** Jani dies in a crash, and the player takes Suski home. RU; [player report](https://steamcommunity.com/app/516750/discussions/2/3267935171642236302/) (community)
  - **The date** (HOW, community):
    - A "car value" score starts at 10. Missing accessories add to it: leopard seat covers +12, window tint +16, subwoofers +20, CD player +28, and a dirty car +20.
    - If her beer sips exceed the car value, she asks to go to the dance pavilion or the ski ramps.
    - She gets bored after 1,212 s.
  - **The call:** her pregnancy call is queued 9,000 s after the date, starting after one reload. HOW (community)
  - **The finale:** the ending replays the intro, this time rushing Suski to hospital in the Satsuma, and you can keep playing after it. [End Game](https://my-summer-car.fandom.com/wiki/End_Game) (wiki snippet)
  - **MWC tease:** the ending clip is set in winter, teasing My Winter Car. [Steam thread (snippet)](https://steamcommunity.com/app/516750/discussions/1/2552901289735139497/) (community)
- **Jokke's arc** (primary dates from the [PN feed](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=516750&count=100&maxlength=0&format=json&feeds=steam_community_announcements)):
  - He tells his life story during rides (13.03.2017), and the story got an ending on 31.07.2017.
  - Progression and a job followed (23.02.2018).
  - Community details ([COND](https://steamcommunity.com/sharedfiles/filedetails/?id=3655022964); RU; [DE](https://steamcommunity.com/sharedfiles/filedetails/?id=1722145768), community):
    - He is divorced.
    - After 5 rides he reveals he is a millionaire, and his cash suitcase is at one of 13 spawn points.
    - Stealing it leads to axe attacks.
    - DE and RU report that his arc can end in suicide.
- **Fleetari's revenge:** if you keep his Ferndale, he scraps your car in a swamp. [Wikipedia](https://en.wikipedia.org/wiki/My_Summer_Car) (secondary). The repossession was formalised 30.12.2024. [PN 30.12.2024](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=516750&count=1&enddate=1735603200&maxlength=0&format=json&feeds=steam_community_announcements) (primary)
- **Permadeath ("Mortal" mode)** ([PN feed](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=516750&count=100&maxlength=0&format=json&feeds=steam_community_announcements), primary):
  - The save is deleted at the moment of death (29.05.2020).
  - Death-screen stats appear only in permadeath (30.04.2018).
  - Full graveyards spill into the forest, and candles mark the fatal crash site (08.09.2025).
  - Dead characters get graves at the church. [GER](https://steamcommunity.com/sharedfiles/filedetails/?id=1806658971) (community)

**Achievements**
- **77 achievements in total.** [Steam global achievement stats](https://steamcommunity.com/stats/516750/achievements); [Steam achievements API](https://api.steampowered.com/ISteamUserStats/GetGlobalAchievementPercentagesForApp/v0002/?gameid=516750&format=json) (primary)
- **Early additions:** "Feel Alive" (29.05.2017) and three more achievements (04.09.2017). PN (primary)
- **Most common** (display name, paraphrased meaning, global %):

  | Achievement | Meaning | % |
  |---|---|---|
  | Proud to be mortal | Pick permadeath | 73.8 |
  | I am coward | Pick non-permadeath | 68.9 |
  | Ultimate survivor | Drink your own urine | 51.9 |
  | Party time | Drink a booze bottle fast | 43.8 |
  | And it is gone! | Lose your saves | 36.7 |
  | It runs! | The car starts | 35.9 |
  | Jonne! | — | 33.6 |
  | Poor people go away | Money-related (condition unknown) | 30.5 |
  | A true hillbilly | Shop "with style" | 30.5 |
  | Case solved | 24 beers drunk | 29.4 |
  | Welcome to Finland | Take a sauna | 25.6 |
  | Finnish wedding | Drunkenness joke | 21.1 |
  | Magic portal | Probably a blackout, waking up elsewhere | 20.7 |
  | 100 km | Drive 100 km in the Satsuma | 19.2 |
  | Golden steam | — | 17.1 |
  | An idiot | — | 16.3 |
  | Money well spent | Description hints at a loss (condition unknown) | 15.4 |
  | Grand Theft Teimo | Steal from Teimo | 14.9 |
  | Granny's little helper | Help grandma | 14.9 |
  | Responsible citizen | Pass inspection | 14.0 |
  | Yeast festival / Mr. Kilju | Home brew | 13.5 / 11.3 |
  | Bad Guy | Serve jail time | 12.6 |
  | You have a new friend! | Drunk friend | 12.6 |
  | Dakar rally | — | 10.9 |
  | You have a computer! | Buy the computer | 9.6 |

- **Rare ones (internal API names):**
  - Shock point 8.9; Working man's Saturday 8.2; Finnish summer 6.6; Dalton of Peräjärvi 5.8.
  - 1000 km 5.2; GT Satsuma 5.0; Full of crap 4.8; 100 kg 4.5; Kelataxi 4.4; Pimped 3.9; Total idiot 3.8; Amisauto 3.5.
  - Thunder rings 3.4; Smoking kills 3.2; Feel alive 3.2; Jackpot 2.6.
  - Thank you government 2.3; Rusting fast 2.3; Can't stop smoking now 2.1.
  - **Thank you for playing 2.0.**
  - Too much power 1.9; 10000 km 1.9; Methanol man 1.8; Drag 1.7; Strawberry pro 1.5; Darwin award 1.5; Lottery winner 1.3; Kiddy champ 1.1.
  - Finnish sisu, First loser and Flying Finn 1.1 each.
  - Hannes Kolehmainen and Sliding Swede 1.0 each.
  - Pokerireeti 0.9.
  - The 17 "386_" computer games: 0.3–1.4 (the rarest, 386_ALCO, at 0.3%).
- HOW names two more conditions: reaching 100 kg body weight, and stress reaching its 8.5 cap. [HOW](https://steamcommunity.com/sharedfiles/filedetails/?id=3363524807) (community)

**Secrets and rumours** (treat as unverified unless marked primary)
- **Jokke's suitcase:** the biggest real secret, with 13 spawn points. [PinDrop](https://pindrop.gg/my-summer-car) (community)
- **The hidden 4th junk car:** added 20.08.2019. PN (primary)
- **The abandoned house:** 4 Satsuma tyres in the attic, guarded by wasps. GER (community)
- **The "thunder call":** answering the phone during a storm can kill you, and the THUNDER_RINGS achievement exists. HOW (community); achievements API (primary)
- **MWC teasers:** a pinned Steam post collects official MWC information the developer released through the in-game Tele-BBS. [Steam pinned discussion](https://steamcommunity.com/app/516750/discussions/7/2993170476565936949) (community: snippet)
- **Ghost and UFO stories:**
  - Players report a "2 m tall black figure" at a "new mansion" near Fleetari's around 20:00 (thread of 24 Oct 2018). Nobody confirmed it, and there was no developer reply. [Steam thread](https://steamcommunity.com/app/516750/discussions/2/1734342793780697401) (community)
  - Other threads describe triangular UFO lights late at night, and doors opening by themselves. One poster says the developer called the doors a bug. [Steam discussion (snippet; exact thread not isolated)](https://steamcommunity.com/app/516750/discussions/2/144513248273878761) (community)
- **No officially confirmed supernatural content was found.**

**Finnish culture in the game**
- **Sauna:** at home and at the cottage. The "Welcome to Finland" achievement is for taking one. [Achievements](https://steamcommunity.com/stats/516750/achievements) (primary)
- **Kilju (sugar wine):** a core money job, with two achievements, and its income is off the books. PN 23.02.2018 (primary)
- **Day-fines (päiväsakko):** the real Finnish income-scaled fine system is modelled. See section 7 (community decompile).
- **1990s Finland:** markka currency; Teletext weather on page 188; a 386 PC with Tele-BBS; Pro Pilkki ice fishing; Teimo's shop modelled on Sepon Kauppa in Säkylä. PN; [Wikipedia](https://en.wikipedia.org/wiki/My_Summer_Car)
- **Achievement names that are Finnish jokes:**
  - "Jonne" and "Amisauto". In my reading (not sourced) these are slang for teenage moped kids and tuned vocational-school cars.
  - "Kelataxi" (the Kela social-insurance taxi).
  - "Finnish sisu"; "Flying Finn" and "Sliding Swede" (rally-driver clichés).
  - "Hannes Kolehmainen" (a Finnish Olympic runner).
  - "Finnish wedding" (drunkenness).

  [Achievements API](https://api.steampowered.com/ISteamUserStats/GetGlobalAchievementPercentagesForApp/v0002/?gameid=516750&format=json) (primary for the names; the glosses are my background knowledge)
- **Swearing and gestures:** three cursing buttons, drunken speech and a middle-finger key. [Kotaku 2016](https://kotaku.com/22-life-lessons-i-learned-from-a-permadeath-car-game-1788208794); [Carsales (snippet)](https://www.carsales.com.au/editorial/details/game-preview-my-summer-car-104973/) (press)
  - "Perkele" itself was not confirmed in any source I read.
- **Recognition:** People's Choice award ("Kyöpelit") at the 2017 Finnish Game Awards; inducted into the Finnish Museum of Games in 2018. [Wikipedia](https://en.wikipedia.org/wiki/My_Summer_Car) (secondary)
- **Juhannus:** no midsummer event found.

**Key world changes across updates** (all from the [PN feed](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=516750&count=100&maxlength=0&format=json&feeds=steam_community_announcements), primary, unless noted)

| Date | Change to the world |
|---|---|
| 24.10.2016 | Early Access launch ([Wikipedia](https://en.wikipedia.org/wiki/My_Summer_Car)). Septic, firewood and the rally already existed in 2016: the Nov–Dec 2016 patches fix them. |
| 08.11.2016 | Hitchhiking with the green car; night TV |
| 24.11.2016 | Fleetari odd jobs; random police |
| 05.02.2017 | Bus, railway (no train yet), sports field, cottage sauna, yellow-car driver (Jani) with voice |
| 13.03.2017 | Kilju; intro; Jokke's life story |
| 20.03.2017 | Train |
| 29.05.2017 | Fire extinguisher; slower deliveries and repairs; "Feel Alive" achievement |
| 31.07.2017 | Inspection hours; 80 km/h for van and truck; breath tests; fireplaces |
| 04.09.2017 | Shower; second amis car; grilled fish; three more achievements |
| 24.10.2017 | Electricity bills; Ventti; water facility and dumping fines; pike fishing |
| 05.12.2017 | House fires |
| 23.02.2018 | Grandma, strawberries, wasps, rally weekend, shop hours, Teimo's bike, off-the-books income ([PN 23.02.2018](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=516750&count=1&enddate=1519430400&maxlength=0&format=json&feeds=steam_community_announcements)) |
| 18.08.2018 | Dance night; grandma's calls; random moose; floating fuel prices; grill |
| 24.10.2018 | Computer and Tele-BBS; phone bills; weather saved |
| 23.12.2018 | Teletext; rain; Petteri's booze; Jokke paid by speed; cousin can tow |
| 09.05.2019 | **Ending and story**; uncle owns the vehicles; adverts; Kuski; bumblebees ([PN 09.05.2019](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=516750&count=1&enddate=1557446400&maxlength=0&format=json&feeds=steam_community_announcements)) |
| 20.08.2019 | Bus timetables; AI rally cars; weekly restock; wells; hidden junker |
| 15.11.2019 | Lottery; Pro Pilkki; helmet fines; fine fixes |
| 23.12.2019 | Drag racing; dyno; Christmas discount |
| 29.05.2020 | Farm jobs; Junior/Amateur rally; video poker; wanted and jail rules; periodic re-inspection; work begun on the "snowy sequel" |
| 01.04.2021 | Jail release window; tattoos; grandma's church rides |
| 10.01.2022 | DX11 support |
| 30.12.2024 | Leaves Early Access; cousin voice lines; Ferndale repossession; septic randomiser ([PN 30.12.2024](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=516750&count=1&enddate=1735603200&maxlength=0&format=json&feeds=steam_community_announcements)) |
| 08.01.2025 | Full release ([Wikipedia](https://en.wikipedia.org/wiki/My_Summer_Car)) |
| 08.09.2025 | Store inflation tied to adverts; tax sticker; graveyard overflow; crash candles; milder storms ([PN 08.09.2025](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=516750&count=1&enddate=1757376000&maxlength=0&format=json&feeds=steam_community_announcements)) |
| 21.09.2025 | Minor fixes (fish trap, AI boat). The last MSC post found. |

### Inferences
- **The achievement funnel** suggests most players experience MSC as a sandbox of survival, drinking and jobs rather than as a completed car or story. Global rates fall from 35.9% (car starts) to 14.0% (inspection) to about 2% ("Thank you for playing", probably the ending; unverified).
- **The world grew by accretion over 2016–2021.** Each update added a person, a place and a schedule slot. 2024–25 was polish, plus one economic lever (store inflation).

### Gaps
- Descriptions for 51 achievements; only API names were readable.
- What "Thank you for playing", "Dalton of Peräjärvi", "Pokerireeti" and others require.
- No YouTube secrets or Easter-egg video data: the search budget ran out.
- No developer interview on the story or culture: the Finnish-language search could not run.

---

## 9. World-design lessons: distance, roads, darkness and time

### Takeaway
MSC makes a small map (about a 13 km ring) feel large by charging for every trip in five ways:
- **Time:** businesses close.
- **Fuel:** one station.
- **Vehicle wear and crashes:** bumpy dirt roads, swamps, water, moose at night.
- **Legal risk:** checkpoints.
- **Bodily needs:** hunger, fatigue, drink.

### Cited Findings
- **Developer framing:**
  - Rojola stressed realism as the game's core in a 2015 interview. [Inverse](https://www.inverse.com/article/24082-my-summer-car-developer-johannes-rojola-intervie) (press: snippet)
  - The store page pitches jobs as covering food, drink and fuel. [Steam store](https://store.steampowered.com/app/516750/My_Summer_Car/) (primary)
- **Road roughness is tuned, not removed** ([PN feed](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=516750&count=100&maxlength=0&format=json&feeds=steam_community_announcements), primary):

  | Date | Change |
  |---|---|
  | 19.12.2016 | Fixed a "death bump" on the home road |
  | 31.07.2017 | Smoothed dirt roads |
  | 23.02.2018 | Fixed ghost bumps |
  | 24.10.2018 | Made the highway bumpier |

- **Terrain traps** ([PN feed](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=516750&count=100&maxlength=0&format=json&feeds=steam_community_announcements), primary):
  - Vehicles "die" in water (19.12.2016).
  - The swamp traps cars (2017).
  - Slopes at the piers were levelled so cars stop sliding into the lake (17.04.2017).
- **Darkness:** nights are described as pitch black (RPS review quoted in the feed). Since 30.12.2024 AI cars dip their headlights. [PN feed](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=516750&count=100&maxlength=0&format=json&feeds=steam_community_announcements)
- **Closed businesses:** a 2016 player had to wait out the night to refuel. [Steam thread](https://steamcommunity.com/app/516750/discussions/2/312265589446831176) (community)
- **Saving costs time:** each toilet save moves the clock forward 2 hours. [GamePressure](https://www.gamepressure.com/my-summer-car/) (community)
- **Walking and getting lost:** the world feels mostly empty, walking is slow, and players get lost in forests. Unscripted mishaps make the stories. [Kotaku 2016](https://kotaku.com/22-life-lessons-i-learned-from-a-permadeath-car-game-1788208794) (press)
- **Alternatives to driving are deliberately weaker:**
  - The boat (~6 min to the shop in 2016).
  - The bus (25 mk, clockwise only).
  - Hitchhiking with the drunk cousin.

  The train cannot be ridden (PN).
- **Map size limits:** one player argued the map cannot grow much because of floating-point precision limits. Not a developer statement. [Steam discussion](https://steamcommunity.com/app/516750/discussions/1/2260188150860843066/?ctp=2) (community)

### Inferences
- **Friction layers:**
  - Distance is a resource cost (time, fuel, risk), not just space.
  - Opening hours turn the cost into planning: a trip that arrives at 20:05 or on a Sunday is wasted.
  - Night adds danger (moose, darkness, drunk drivers, Jokke's calls) but also opportunity (Ventti, the pub, dance night).
- **Dirt roads vs highway** is a risk/time trade-off:
  - The highway is longer, smoother, policed and has a speed limit.
  - The dirt roads are shorter, bumpier, have rail crossings and a swamp.
- **Diegetic information** (paper map, phone calls, mailbox, Teletext, paper fine sheets) replaces a HUD and quest log. The player has to remember and plan.
- **Real-time timers mixed with game time** stop players sleeping past waits. That has the side effect of making sessions long.

### Gaps
- No measured fuel range, breakdown rate per road type, or sunrise and sunset times.
- No developer interview specifically on map scale.

---

## Takeaways for a Roblox developer
- **Build the world around a weekly schedule table:**
  - shop 10–20 Mon–Sat;
  - garage 08–16 weekdays;
  - pub 20–02;
  - Friday drags and adverts;
  - Saturday dance, rally and lottery;
  - Sunday closures and church.

  One shared server clock with day-of-week makes every location matter. Keep a weekly event board in the world, like MSC's timetables and Teletext.
- **Scale and pacing:**
  - MSC's ~13 km ring with 1.7–6.5 km dirt spurs is large for a Roblox map. Compress distances, but keep the three-hub layout (services, mechanic, motorsport) plus remote night spots (card cabin, dance pavilion, island) reachable by dirt road or boat.
  - Real-time job timers (MSC's 25–45 min repairs, ~85 min mail order) suit a solo sim but frustrate short Roblox sessions. Scale them down or make them run offline.
- **Copy the income ladder** (pocket money 10–70 → per-unit jobs 1,200–3,500 → one-off windfalls ~11k → event prizes 8k).
  - Throttle jobs by phone calls and cooldowns, not low pay.
  - Validate all payouts on the server.
- **Money sinks that create choices:**
  - income-scaled fines;
  - a store-inflation meter reset by a weekly chore;
  - repair discounts earned through side jobs;
  - gambling with real stakes (car, house).

  Pair big sinks with optional upgrades so living costs stay trivial.
- **NPCs = one place + one service + one schedule + one punishment.**
  - Consequence systems (Fleetari's revenge, Jokke's sabotage, Teimo's bills) give memorable stories cheaply.
  - Use phone calls and the mailbox as the quest log.
- **Random hazards on simple rules:**
  - 2 moose × 13 routes at night;
  - checkpoints 50% at weekends and 10% on weekdays at 3 sites;
  - lightning blackouts;
  - wasps;
  - a train.

  All cheap to build and they produce stories.
- **Adapting for Roblox's audience:** MSC's culture is drinking, kilju, drunk driving, urine jokes, suicide and weapons. Swap in age-appropriate local-culture humour (sauna, regional food, slang achievements) and keep the "weird small-town" tone.
- **Use achievements and badges as a funnel tracker:** MSC drops from 36% (car runs) to 14% (inspected) to ~2% (ending). Put goals and rewards earlier.

---

## Gaps and unverified claims
- **Fandom wiki.** It was never fetched (HTTP 402, not bypassed). Every "wiki snippet" claim is second-hand from search results, and the page attribution of a snippet may be approximate.
- **Old data.** PinDrop values come from build v.231210-01 (Dec 2023), and the price tables predate the 08.09.2025 store-inflation change. Many Steam guides are from 2019–2024. HOW's "decompiled" numbers are unverified and the guide shows a removal banner.
- **Unresolved conflicts:**
  - Jokke ride pay: 40–60 vs 50–1,240 vs 500–675.
  - Jokke moving pay: 4,000–6,000 vs 7,200.
  - Strawberries: 40 vs 60 per box.
  - Ventti opening bet: 50, 150 or 200; house/car threshold 4,000–4,100; cap 4,500.
  - Dance hours: 20–04 vs 20–02.
  - Jani's hours.
  - Grandma's house location.
  - Shop hours in old guides (08–20, outdated).
  - Whether the pub closes on Sundays.
- **Not found:**
  - starting cash;
  - drag prizes and hours;
  - video poker and lottery payouts;
  - septic disposal fee;
  - real day length (community estimates range from ~48 min to ~2 h per in-game day);
  - map dimensions;
  - rally stage lengths;
  - full achievement descriptions (51 of 77);
  - verbatim NPC dialogue;
  - any Juhannus event;
  - the word "perkele";
  - YouTube secrets and Easter-egg videos;
  - Finnish-language developer interviews. The web-search budget ran out before these searches.
- **Rumours** (ghost figure, UFO lights, Jokke's suicide ending) are community reports only, with no developer confirmation.
- **Interpretive glosses** of Finnish slang in achievement names (Jonne, Amisauto, Kelataxi) are my background knowledge, not sourced.
