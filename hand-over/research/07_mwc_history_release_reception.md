# My Winter Car (MWC): history, release, technology, reception and problems

*Researcher #7 · snapshot date **20 December 2026** · Steam figures were fetched on that date unless a different date is given.*

**How to read these notes**
- **Source labels:** **[Primary]** means Amistech's own words or Steam's own data (store page, Steam Web API, developer changelogs). **[Press]** means a news outlet. **[Data]** means a third-party tracker or estimator (SteamDB, SteamCharts, steamdata.ai and similar). **[Community]** means Steam forums and reviews, fan wikis, GitHub and Nexus mod pages, or YouTube.
- **Status labels:** **RELEASED** means it is in the game now. **PLANNED** means the developer has announced it but it is not in the game yet. **UNVERIFIED** means a rumor, an estimate or a single community claim.
- SteamDB, the Fandom wikis, Reddit, Nexus listing pages, Destructoid and Overtake blocked automated fetching. Anything taken from them comes from search-result excerpts and is flagged.
- Gameplay systems (cars, jobs, survival stats) belong to researcher #8 and are only mentioned here where they explain the history, the patches or the reception.

## At a glance (20 Dec 2026)

| Item | Value | Source |
|---|---|---|
| Developer / publisher | Amistech Games, self-published. Copyright: Johannes Rojola ("Toplessgun") and Kaarina Rojola, Turku, Finland | [Primary – official site](https://www.amistech.com/mwc/), [Primary – appdetails](https://store.steampowered.com/api/appdetails?appids=4164420) |
| Steam app ID | 4164420 | [Primary – store](https://store.steampowered.com/app/4164420/My_Winter_Car/) |
| First announced | 29 May 2020, one line in a My Summer Car (MSC) changelog | [Primary – Steam news API](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=516750&count=1&maxlength=0&enddate=1590800000) |
| Steam page live | 28 Nov 2025 | [Wikipedia](https://en.wikipedia.org/wiki/My_Summer_Car) |
| Release | **Early Access on 29 Dec 2025**; still Early Access; **no 1.0 date** | [Primary – store](https://store.steampowered.com/app/4164420/My_Winter_Car/) |
| Price | €14.99 / $14.99. "My Bundle Car" bundle with MSC: 20.08 instead of 29.98 (−33%) | [Primary – store](https://store.steampowered.com/app/4164420/My_Winter_Car/), [bundle 62547](https://store.steampowered.com/bundle/62547/My_Bundle_Car/) |
| Platform | Windows only (no Mac, Linux or console) | [Primary – appdetails](https://store.steampowered.com/api/appdetails?appids=4164420) |
| Latest update | v.261209-01, 9 Dec 2026 (13 developer update posts since launch) | [Primary – Steam news API](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=4164420&count=100&maxlength=0) |
| Steam reviews | Recent (30 days): **97% of 2,665**, Overwhelmingly Positive. English all-time: **93% of 7,396**, Very Positive. Total recommendations across all languages: **22,032** | [Primary – store](https://store.steampowered.com/app/4164420/My_Winter_Car/), [Primary – appdetails](https://store.steampowered.com/api/appdetails?appids=4164420) |
| All-time peak players | **24,107 on 1 Jan 2026** (SteamDB). SteamCharts shows 19,270 | [Data – SteamDB](https://steamdb.info/app/4164420/), [Data – SteamCharts](https://steamcharts.com/app/4164420) |
| Average players, Nov 2026 | 516 (Jan 2026: 4,842) | [Data – SteamCharts](https://steamcharts.com/app/4164420) |
| Estimated copies sold | about 380K (Feb 2026), then about 420K–505K (Aug–Dec 2026). **Estimates only** | see the Reception section |
| Achievements | 70 (the first batch was added 13 Mar 2026) | [Primary – appdetails](https://store.steampowered.com/api/appdetails?appids=4164420) |

---

## 1. Announcement: when and how MWC was announced, and why a sequel and why winter

### Takeaway
MWC was announced in one sentence inside an MSC changelog on 29 May 2020. For five and a half years after that it was teased only now and then: a 2020 holiday video, a cryptic logo image in 2022, a website in 2024 and Twitch Q&As in 2025. The Steam page and the only official trailer went up on 28–29 Nov 2025, about one month before Early Access. The developer presents it as a deliberately harsher winter sequel for MSC veterans and as a portrait of Finnish rural culture. I found no long-form interview that explains "why winter".

### Cited findings

**Timeline from announcement to launch**

| Date | What happened | Source |
|---|---|---|
| Dec 2013, then 24 Oct 2016 | Context: MSC closed development starts (Dec 2013); MSC enters Steam Early Access (24 Oct 2016) | [Wikipedia](https://en.wikipedia.org/wiki/My_Summer_Car) |
| **29 May 2020** | In the MSC post "UPDATE 29.05.2020", Toplessgun said MSC was heading into its final development stages and that "work has already been started with snowy sequel, My Winter Car." The post gave no date, platform or other details. | [Primary – Steam news API](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=516750&count=1&maxlength=0&enddate=1590800000); [post page](https://store.steampowered.com/news/app/516750/view/2220784205327276971) |
| 25 Dec 2020 | Video "Amistech Games Holiday Special": a sneak peek of the Corris Rivett (the new project car) being driven | [Community – MSC fan wiki, search excerpt](https://my-summer-car.fandom.com/wiki/My_Winter_Car) |
| 10 Jan 2022 | Context: MSC moved from DX9 to DX11. MWC requires DX11. | [Primary – MSC Steam news](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=516750&count=5&maxlength=0&feeds=steam_community_announcements) |
| ~18 Feb 2022 | An MWC logo appeared with an image of a punch-clock-style device showing the time "8.04". Fans guessed 8 April or 4 August as release dates; neither happened. Respawn also passed on unconfirmed rumors of new buildings and bus-driver work. | [Press – Respawn.fi (Finnish)](https://respawn.fi/kotimainen-my-summer-car-saa-jatkoa-my-winter-car-logo-ja-mahdollinen-julkaisupaiva-selvilla/) |
| 2023–2024 | Fan content filled the gap: a fan-made "My Winter Car trailer" (Jun 2023, about 184K views) and "Turning My Summer Car Into My Winter Car" (Jun 2024, about 483K views) | [Data – steamdata.ai](https://steamdata.ai/game/4164420/my-winter-car) |
| 18 Dec 2023 | The community MSCLoader 1.3 release rebuilt its installer to prepare for MWC | [Community – GitHub](https://github.com/piotrulos/MSCModLoader/releases) |
| Late Dec 2024 | The MWC website went up featuring the Corris Rivett. amistech.com/mwc still hosts a "Corris VIN plate decoder" and a "dealer sheet". | [Community – fan wiki excerpt](https://my-summer-car.fandom.com/wiki/My_Winter_Car); [Primary – site](https://www.amistech.com/mwc/) |
| 30 Dec 2024 | MSC update v.241230-01 said MSC was leaving Early Access and called MWC the official sequel, under active development | [Primary – MSC Steam news](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=516750&count=5&maxlength=0&feeds=steam_community_announcements) |
| 8 Jan 2025 | MSC's Steam release date (full release) | [Primary – MSC appdetails](https://store.steampowered.com/api/appdetails?appids=516750) |
| ~16 Aug 2025 | In a Twitch Q&A of over an hour, Rojola said MWC would be at least as hard as MSC and that players could build more than one car | [Press – Respawn.fi (Finnish)](https://respawn.fi/koska-my-winter-car-tulee-ja-mita-siina-rakennellaan/) |
| 8 and 21 Sep 2025 | The last MSC updates to date | [Primary – MSC Steam news](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=516750&count=5&maxlength=0&feeds=steam_community_announcements) |
| **28 Nov 2025** | The MWC Steam store page went live | [Wikipedia](https://en.wikipedia.org/wiki/My_Summer_Car) |
| 29 Nov 2025 | Finnish press reported the Steam page and the "Cinematic trailer" (a winter road with cars on it). No date or price yet; the developer advised newcomers to play MSC first. | [Press – V2.fi (Finnish)](https://www.v2.fi/uutiset/pelit/40698/Autopelien-todellinen-Suomi-klassikko-saa-jatkoa--katso-traileri-taalta) |
| 2 Dec 2025 | Toplessgun ran a "development and showcase stream" showing different Rivett builds | [Community – YouTube](https://www.youtube.com/watch?v=SA4vfwTmAPY) |
| 12 Dec 2025 | A Steam forum thread was already discussing AI music, so the AI disclosure was on the store page before launch | [Community – Steam forum](https://steamcommunity.com/app/4164420/discussions/0/685240084414423961/) |
| **29 Dec 2025** | Early Access launch | [Primary – store](https://store.steampowered.com/app/4164420/My_Winter_Car/) |

- The Steam page has one official video, "My Winter Car - Cinematic trailer" [Primary – appdetails](https://store.steampowered.com/api/appdetails?appids=4164420). Its upload date is given as 29 Nov 2025 by [VGTimes](https://vgtimes.com/games/my-winter-car/) and as 23 Dec 2025 by [IGDB](https://www.igdb.com/games/my-winter-car). The two sources conflict.

**What the developer has said about why a sequel and why winter**
- The store page pitches MWC as the MSC formula with added difficulty. Cold and darkness make life dangerous, depressing and tiring, and time is hard to keep track of. It says the game is meant for players who have mastered MSC and is not recommended for others. [Primary – store](https://store.steampowered.com/app/4164420/My_Winter_Car/)
- The official site calls it the long-awaited winter sequel to MSC. [Primary – site](https://www.amistech.com/mwc/)
- The 2020 post links the start of the sequel to MSC entering its final development stage, so the sequel was the next project as MSC wound down. [Primary](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=516750&count=1&maxlength=0&enddate=1590800000)
- A Toplessgun post, quoted second-hand by a player, says the game exists to support and represent local Finnish culture. The same post gives recreating a 1990s Finnish radio atmosphere as the reason for the AI-made songs. [Community, second-hand – Steam forum](https://steamcommunity.com/app/4164420/discussions/0/685240084414423961/)
- The Drive notes that Finnish midwinter has at most about six hours of daylight, which is the basis of the game's darkness. [Press – The Drive](https://www.thedrive.com/news/the-sequel-to-the-internets-favorite-finnish-car-building-life-simulator-is-now-available)
- Setting: the same region and village (Peräjärvi) as MSC, in midwinter of early 1999. [Wikipedia](https://en.wikipedia.org/wiki/My_Summer_Car) A fan wiki says January 1999. [Community – search excerpt](https://my-winter-car.fandom.com/wiki/My_Winter_Car)

### Inferences
- Amistech did almost no marketing for five years: one changelog line, one holiday video, one cryptic image, one website and a few streams. The game still reached 24K concurrent players at launch, so MSC's existing audience and YouTube scene did the marketing.
- The "for MSC veterans only" warning works as an audience filter. It presents harshness and jank as intended, which probably protected the review score.
- The long silence left room for fake release dates and fan trailers. The fan wiki warns readers to trust only dates that come directly from Toplessgun ([search excerpt](https://my-summer-car.fandom.com/wiki/My_Winter_Car)).

### Gaps
- I could not find when and where the 29 Dec 2025 release date was first announced. A forum post on launch day claiming a release hour was a troll post ([Steam forum](https://steamcommunity.com/app/4164420/discussions/0/694248809817057975/)).
- I found no English or Finnish long-form interview explaining the winter setting.
- I could not retrieve the trailer's view count.

---

## 2. Release status: dates, price, platforms, requirements and every update

### Takeaway
MWC entered Steam Early Access on 29 Dec 2025 at €14.99/$14.99, for Windows only. On 20 Dec 2026 it is still in Early Access with no 1.0 date. There have been 13 developer update posts (about 345 changelog lines). They were front-loaded in January–May 2026, followed by a 124-day summer gap and then three larger content updates (17 Sep, 8 Oct and 9 Dec 2026).

### Cited findings

**Core facts**
- Release and Early Access date: 29 Dec 2025. Steam genres: Indie, Racing, Simulation, Early Access. [Primary – appdetails](https://store.steampowered.com/api/appdetails?appids=4164420)
- Price: €14.99, with no discount at the snapshot. [Primary – appdetails](https://store.steampowered.com/api/appdetails?appids=4164420) US price $14.99. [Data – steamdata.ai](https://steamdata.ai/game/4164420/my-winter-car) The Drive rounded it to $14. [Press](https://www.thedrive.com/news/the-sequel-to-the-internets-favorite-finnish-car-building-life-simulator-is-now-available)
- **Bundle:** "My Bundle Car" (MSC + MWC) costs 20.08 instead of 29.98 (−33%). The price was the same at launch ([Press – GameRant, 30 Dec 2025](https://gamerant.com/new-steam-open-world-survival-games-my-winter-car/)) and at the snapshot ([Primary – store](https://store.steampowered.com/app/4164420/My_Winter_Car/), [bundle page](https://store.steampowered.com/bundle/62547/My_Bundle_Car/)). A fan site instead claims a 10% bundle discount for MSC owners, which conflicts with Steam's figure. [Community – mywintercar.com](https://mywintercar.com/patch-notes)
- **Pricing promise:** the Early Access section says no price change is planned during or after Early Access. [Primary – store](https://store.steampowered.com/app/4164420/My_Winter_Car/)
- Platforms: Windows only. [Primary – appdetails](https://store.steampowered.com/api/appdetails?appids=4164420)
- Languages: English interface and subtitles, full audio in Finnish. [Primary – store](https://store.steampowered.com/app/4164420/My_Winter_Car/)
- Steam features: single-player, Steam Achievements (70) and Family Sharing. MSC's page also lists Steam Cloud, Trading Cards and Partial Controller Support; MWC's does not. [Primary – MWC appdetails](https://store.steampowered.com/api/appdetails?appids=4164420), [MSC appdetails](https://store.steampowered.com/api/appdetails?appids=516750)
- Controllers: limited support for steering wheels and shifters. [Primary – store](https://store.steampowered.com/app/4164420/My_Winter_Car/)
- Content notes: alcohol, smoking, hit-and-run, and injuries or deaths in crashes. Ratings: DEJUS 14, Germany 16, IGRS 18. [Primary – appdetails](https://store.steampowered.com/api/appdetails?appids=4164420)

**The developer's Early Access statement on the store page (paraphrased)** [Primary – store](https://store.steampowered.com/app/4164420/My_Winter_Car/)
- Why Early Access: community feedback, and the team's Early Access record with MSC.
- How long: hard to estimate, because community ideas keep extending the schedule.
- Full version: gameplay and graphics are largely locked, but there is room for new features.
- State at launch: playable from start to at least one intended ending, with more endings **PLANNED**. Missing at launch: some audiovisual assets, polish, and the intro and outro cutscenes. Bugs may appear in long play.
- Feedback: suggestions through the official Steam forums.

**System requirements compared with MSC** [Primary – MWC appdetails](https://store.steampowered.com/api/appdetails?appids=4164420), [MSC appdetails](https://store.steampowered.com/api/appdetails?appids=516750)

| | MWC minimum | MWC recommended | MSC minimum | MSC recommended |
|---|---|---|---|---|
| OS | Windows 7, 64-bit | Windows 11, 64-bit | Win 7/8/10, 64-bit | Win 7/8/10, 64-bit |
| CPU | Intel i5 or equivalent; single-core speed over 3.2 GHz | Ryzen 5 / i5; same note | 3+ GHz dual core; high single-core speed | Core i5 or equivalent |
| RAM | 8 GB | 16 GB | 6 GB | 8 GB |
| GPU | GTX 1070 | RTX 3060 Ti | GTX 960 | GTX 1070 |
| DirectX | 11 | 11 | 9.0 (store text; MSC moved to DX11 in 2022) | 9.0 |
| Disk | 1 GB | 1 GB | 1 GB | 1 GB |

**Every announced update since launch** (developer posts in the Steam news feed; line counts are approximate counts of changelog entries) [Primary – Steam news API](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=4164420&count=100&maxlength=0), [news hub](https://store.steampowered.com/news/app/4164420)

| Date (UTC) | Version | ~Lines | Highlights |
|---|---|---|---|
| 11 Jan 2026 | v.260111-02 (covers 30 Dec – 11 Jan; "changelog for first two weeks") | 87 | Food sellers at the PSK location disabled on 30 Dec while crashes were investigated, workers "rehired" on 4 Jan. Fixed: permadeath not deleting saves; the apartment stove setting the *house* kitchen on fire. Engine wear rates lowered. Home insulation improved. Bigger salary rise. 15 mk service fee at Fleetari so orders no longer cost 0 mk. Oil pump and timing belt sold at Fleetari. Warning triangle. Voice for the flea-market owner. Choke/carburettor AFR fix (players must re-adjust carbs). Some items had to be bought again. |
| 26 Jan 2026 | v.260126-01 | 65 | 14" steel wheels, hubcaps, rev limiter, fender flares. **Custom paint import with a layered PSD template.** **7-day weather forecast** (Teletext page 188). Corris Grip Helper slider. Museum (historic) inspection returns, with suspension passing automatically. **Fail-safe against low-speed fatal collisions.** Fixes for paint codes not saving, the driveshaft flying through the windshield, and the clock jumping 1 h when saving between 23:00 and 00:00. |
| 10 Feb 2026 | v.260210-01 | 11 | Third rally stage (ski hill). Ice-racing trophies and prize money. MSC `trophies.txt` can be imported. Fixes: jail time for hitting rally spectators, log-cutter deaths, water pump working without a belt, BBS modem. |
| 27 Feb 2026 | v.260227-01 | 26 | Moon that lights the night. Interior tuning materials. Custom coil springs. "Crawl" for the automatic gearbox. Cardboard grille cover. Interior and trunk lights. Tire grip changes. Fixes: the 10th magazine item not delivered, sleeping while saving, sauna minimum of 20 °C. |
| 13 Mar 2026 | v.260313-01 | 10 | **First batch of Steam achievements.** Brake bias regulator. Racier camshafts make the engine interference-type. Taxi-pay fix. Ventti cabin fix for imported MSC saves. |
| 23 Mar 2026 | v.260323-01 | 7 | Random items at the flea market. Computer can be set up at the house or the apartment. **Moped returns.** |
| 30 Mar 2026 | v.260330-01 | 13 | Apartment garbage container. Radio and fur dice for the Sorbet. Taxi salary letter. Home insulation *lowered* again. The rally now requires all stages. |
| 15 Apr 2026 | v.260415-01 | 14 | Motor-oil choice. ATM deposits. Ice scraper. Lottery working again. Tractor ice grip cut. Attempted fix for tire wear turning into **NaN**. ATM exploit fixed. No post deliveries at weekends. |
| 4 May 2026 | v.260504-01 | 17 | Bank interest (Teletext page 172). **Carbon-monoxide poisoning**, which can kill. Durability values for Corris parts. Worn carburettors can make the throttle stick. Pay cuts for late jobs. More police checkpoint checks. |
| 16 May 2026 | v.260516-01 | 11 | New song by Heikki Mustonen and an updated song, tied to his "Routainen maa" EP. More classified ads. Brake-bias regulator on the rear line. Alternator drag fix. |
| — | *No announced updates for 124 days (16 May – 17 Sep)* | — | — |
| 17 Sep 2026 | v.260917-01 | 32 | **Intro cutscene.** A lug wrench is now required to change tires. Smaller tachometer. Imported fabric roll. Leisure time for the NPCs Uncle and Jokke. Weekly electricity bills. Secondary carburettor chamber evaporates, so cranking takes longer. No police checkpoints below −20 °C. Extra freezing without a windshield. Energy-drink overdose can kill. Oil starvation now damages the engine. |
| 8 Oct 2026 | v.261008-01 | 19 | Funeral candles. Blinker auto-return setting. Taxi idle control. Motor hoist and automatic door at Fleetari. **Day-fines based on yearly net income.** Colder weather means more tire wear. Bolting speed depends on the tool. Car windows can freeze during sleep. |
| 9 Dec 2026 | v.261209-01 | 33 | New rims and whitewall tires, wheel covers, side pipes. **Tow bar and trailer.** Ice-race grille and marker lights. **Auction event.** **Hydrocopter.** Stronger rear axle. Sandbags at PSK. Sorbet colour choice. Better M+S grip on asphalt. Gravestone after a Mortal-mode death fixed. |

- The feed also carries a Rock, Paper, Shotgun news item (8 Jan 2026) on the Early Access release. [Primary feed](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=4164420&count=100&maxlength=600)

### Inferences
- **Cadence:** 10 updates in the first 4.5 months (about one every two weeks), then a 4-month summer gap, then 3 larger content drops 3–9 weeks apart. Player counts tracked this pattern (see Reception).
- Versions use dates: `v.YYMMDD-NN`, the same scheme as MSC (for example v.250908-01). Players can tell at a glance how old a build is.
- Balance changed back and forth during Early Access (home insulation raised in January, lowered in March; engine wear lowered in week two). The developer tunes difficulty live in public builds.
- Early Access promises are partly delivered: the intro cutscene arrived (Sep 2026) and achievements (Mar 2026). An outro and the extra endings do not appear in the changelog summaries I read.

### Gaps
- Unannounced hotfix builds: SteamDB's patch list was blocked, so builds pushed without a news post are not listed.
- The exact launch hour.
- Steam Deck compatibility status.
- Any 1.0 date. One aggregator mentioned a 2028 full release, but I could not identify the source, so treat it as **UNVERIFIED**.

---

## 3. Technology: engine, PlayMaker, physics and vehicle tech, performance, saves and modding

### Takeaway
MWC appears to reuse MSC's tech stack: Unity 5 with nearly all game logic in PlayMaker visual-scripting state machines (about 2,000 of them). It requires DX11 and is CPU-bound on a single core. Vehicle and survival simulation was deepened through patches. There are no official mod tools, but the community MSCLoader added MWC support 10 days after launch. MSC saves can be partly imported into a new MWC game.

### Cited findings

**Engine and architecture**
- A community performance patch (PlayMakerTurbo) reports the following for MWC: PlayMaker 1.7.7.6; about **2,000 PlayMaker FSMs, about 1,900 of which run an Update call every frame**; the game is CPU-limited and barely uses the GPU. The patch modifies `PlayMaker.dll` in `mywintercar_Data\Managed`, a standard Unity Mono layout, and its notes refer to Unity 5 garbage-collection and collision behaviour. [Community – GitHub](https://github.com/Spagy69/PlayMakerTurbo)
  - A search excerpt of the same README named **Unity 5.0.0f4**. I could not see that exact string on the fetched page, so the exact build is **UNVERIFIED**.
- MSC is built on Unity 5. [Wikipedia](https://en.wikipedia.org/wiki/My_Summer_Car) Players also describe MWC as built in PlayMaker. [Community – Steam forum](https://steamcommunity.com/app/4164420/discussions/0/694249110938841863/)
- DirectX 11 only. MSC moved from DX9 to DX11 in January 2022, with DX9 offered as an option. [Primary – MWC appdetails](https://store.steampowered.com/api/appdetails?appids=4164420), [MSC Steam news](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=516750&count=5&maxlength=0&feeds=steam_community_announcements)
- The store says the game depends on single-core CPU speed, which should be above 3.2 GHz. [Primary – store](https://store.steampowered.com/app/4164420/My_Winter_Car/)
- The install is only 1 GB, the same as MSC. [Primary – appdetails](https://store.steampowered.com/api/appdetails?appids=4164420)

**Performance figures (community measurements)**
- Benchmark on a Ryzen 5 8645HS with an RTX 4060 Laptop GPU at 1080p, unmodified game: **13.86 ms per frame (72 FPS)**, p99 28.4 ms, **1% low 33 FPS**, 11.1 KB of managed allocations per frame. With PlayMakerTurbo: 8.00 ms (125 FPS), 1% low 85 FPS, 3.2 KB per frame. Other measurements: a full garbage collection takes about 140 ms at a 400 MB heap; entering the first car freezes the game for 185 ms (force feedback; patched to 0.12 ms); rendering is only about 2.7 ms of a 9.4 ms frame. [Community – GitHub](https://github.com/Spagy69/PlayMakerTurbo)
- Forum: a Ryzen 5 7600 with an RX 7700 XT drops from about 120 to about 90 FPS after a few in-game days; others report spikes from 60 to 48 FPS. Removing MelonLoader helped one player. Others advise not going above the "Good/Better" quality presets. No developer reply in the thread. [Community – Steam forum](https://steamcommunity.com/app/4164420/discussions/0/691998417117878985/)
- Players report stutter in fullscreen and borderless modes but about 180 FPS in windowed mode. Raising process priority reportedly took one player from 20–30 to 50–60+ FPS. [Community – Steam forum (search excerpts)](https://steamcommunity.com/app/4164420/discussions/0/694248809817096297/)

**Vehicle and simulation tech added during Early Access** (all **RELEASED**, from the patch notes) [Primary – Steam news API](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=4164420&count=100&maxlength=0)
- Carburettor and AFR simulation reworked (Jan 2026); power drops when the AFR is off-optimal.
- Grip Helper slider for the Corris (22 Jan 2026). Tire grip retuned by brand (Feb 2026). Tractor grip on hard ice cut (Apr 2026). More M+S grip on asphalt (Dec 2026). Tire wear rises in colder weather (Oct 2026).
- Automatic gearbox crawl (Feb 2026) and later improvements (Oct and Dec 2026). Brake-bias regulator (Mar and May 2026). Racier camshafts turn the engine into an interference engine (Mar 2026).
- Weather system with a 7-day forecast and gradual changes in temperature and rain (Jan 2026). Windows freeze during sleep (Oct 2026). Carbon-monoxide poisoning (May 2026).
- Tool-dependent bolting speed, and some bolts can no longer be tightened with a ratchet (Oct 2026).

**Save system**
- **Mortal mode** (permadeath) deletes the save. A bug where it did not was fixed on 30 Dec 2025; a missing gravestone after a Mortal death was fixed on 9 Dec 2026. [Primary](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=4164420&count=100&maxlength=0)
- **MSC save import is RELEASED.** Patches fixed Jokke not spawning during an MSC import (Feb 2026) and Ventti cabin functions after import (Mar 2026), and added import of MSC's `trophies.txt` (Feb 2026). [Primary](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=4164420&count=100&maxlength=0)
- Community guides say the import is partial and only works for a new game. It carries over selected items (for example marker lights, the CD player and the computer) but not money. It is triggered by copying MSC's `defaultES2File` (an Easy Save 2 file) into the MWC folder. Sources disagree on whether the radio and the PC transfer. [Community – my-winter-car.com wiki](https://my-winter-car.com/wiki/guides/save-import), [TheGamesWatch](https://thegameswatch.com/guides/my-winter-car-how-to-backup-find-save-file-location-and-import/), [Steam forum](https://steamcommunity.com/app/4164420/discussions/0/694248809817107723/)
- Fixes to save data during Early Access sometimes reset item positions or required items to be bought again (Jan 2026). Saving between 23:00 and 00:00 used to push the clock forward an hour (fixed 21 Jan 2026). [Primary](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=4164420&count=100&maxlength=0)

**Modding**
- There is no official mod SDK. The Steam categories list no Workshop. [Primary – appdetails](https://store.steampowered.com/api/appdetails?appids=4164420)
- **MSCLoader v1.4 (8 Jan 2026)** was its first release with MWC support. The MWC branch drops all API that was marked obsolete by 1.3.6, for performance. It adds a `SupportedGames` override and `ModLoader.CurrentGame`. MSC mods do **not** work on MWC. MSCLInstaller 1.3.3 adds a game selector. Follow-up releases: v1.4.1 on 5 Feb and v1.4.2 on 21 Jun (year inferred as 2026). [Community – GitHub](https://github.com/piotrulos/MSCModLoader/releases)
- **MWCLoader** is an alternative loader that injects through Unity Doorstop and claims compatibility with the MSCLoader API. [Community – GitHub](https://github.com/gabrielsk12/MWCLoader) Some players use MelonLoader. [Community – forum](https://steamcommunity.com/app/4164420/discussions/0/691998417117878985/)
- Official customisation hooks: custom paint-job import with a layered PSD template (17 Jan 2026) [Primary](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=4164420&count=100&maxlength=0). A toggle for the AI radio and TV content lets players substitute mods or their own audio [Press – IndieGames.eu, search excerpt](https://www.indie-games.eu/my-winter-car-sparks-debate-over-generative-ai/).

### Inferences
- Building on MSC's codebase let a two-person team ship a large simulation quickly, made MSC save import possible, and let the MSC mod loader be ported in 10 days. The cost is MSC's CPU bottleneck: about 1,900 state machines run every frame on one thread, and garbage collection causes hitches.
- Minimum GPU requirements went up from a GTX 960 (MSC) to a GTX 1070 (MWC). The likely causes are snow, lighting and weather effects. This is an inference; Amistech gave no reason.
- Most "new tech" is deeper simulation rules (temperature, wear, fuel and air mixture) rather than new engine technology.

### Gaps
- No official statement of the Unity version, the vehicle-physics middleware, or MWC's own save format.
- No developer statement on performance or optimisation, and no patch-note line aimed at FPS was found.

---

## 4. Reception: reviews, peak players, sales, press and comparisons with MSC

### Takeaway
By indie standards MWC is a commercial hit. It peaked at about 24K concurrent players, roughly three times MSC's own all-time peak. Estimates put sales at 0.38–0.5M copies within a year, and reviews are 93–97% positive. Press coverage was mostly news rather than scored reviews, and there is no Metacritic score. Players describe it as a harder, bleaker MSC. Player retention is low: average concurrent players in November 2026 were about 2% of the launch peak.

### Cited findings

**Steam reviews over time**

| Date | Figure | Source |
|---|---|---|
| 30 Dec 2025 | Overwhelmingly Positive, 97% | [Press – GameRant](https://gamerant.com/new-steam-open-world-survival-games-my-winter-car/) |
| Early Jan 2026 | About 11,000 reviews, 95% positive, within a few days of launch (headline) | [Press – GamesRadar+](https://www.gamesradar.com/games/survival/despite-ai-generated-textures-audio-and-music-steam-users-shower-hotly-anticipated-survival-game-in-11-000-95-percent-positive-reviews-in-just-a-few-days/) |
| 7 Jan 2026 | 95% positive, tens of thousands of players (headline) | [Press – iXBT](https://ixbt.games/en/news/2026/01/07/aktivisty-ne-smogli-otmenit-indi-xit-sozdannyi-pri-pomoshhi-ii-desiatki-tysiaci-igrokov-i-95-polozitelnyx-otzyvov-udalos-sobrat-my-winter-car-v-steam.html) |
| 13 Jan 2026 | Nearly 5,000 reviews, Overwhelmingly Positive. Probably English only; **UNVERIFIED**, from a search summary | [Press – PC Gamer](https://www.pcgamer.com/games/life-sim/my-winter-car-is-a-dangerous-depressing-and-tiring-life-sim-and-the-developer-doesnt-want-you-to-play-it-unless-youve-mastered-the-infamously-tricky-my-summer-car/) |
| Dec 2026 | Very Positive, 12.24K reviews, 93.12% rating (may count only Steam purchases or be stale) | [Data – steamdata.ai](https://steamdata.ai/game/4164420/my-winter-car) |
| **20 Dec 2026** | English all-time 93% of 7,396. Last 30 days 97% of 2,665. 22,032 total recommendations across all languages | [Primary – store](https://store.steampowered.com/app/4164420/My_Winter_Car/), [appdetails](https://store.steampowered.com/api/appdetails?appids=4164420) |

**Concurrent players**
- More than 20,000 within hours of launch ([Press – G2A News](https://www.g2a.com/news/game-spotlights/my-winter-car-hits-steam-early-access-with-over-20000-players-in-hours/), [GameRant](https://gamerant.com/new-steam-open-world-survival-games-my-winter-car/)). More than 21,000 by 30 Dec ([Press – iXBT](https://ixbt.games/en/news/2025/12/30/onlain-vyzivaca-pro-avtomobilista-my-winter-car-preodolel-otmetku-v-21-tysiacu-igrokov-za-neskolko-casov-posle-reliza.html)). GameRant put MWC's count about 255% above MSC's at the time.
- **All-time peak: 24,107 on 1 Jan 2026** according to SteamDB, read from a search excerpt because the page blocked fetching ([Data – SteamDB](https://steamdb.info/app/4164420/)). SteamCharts samples differently and shows an all-time peak of **19,270** ([Data – SteamCharts](https://steamcharts.com/app/4164420)).
- Monthly averages and peaks [Data – SteamCharts](https://steamcharts.com/app/4164420):

| Month | Avg players | Peak | Context |
|---|---|---|---|
| Jan 2026 | 4,842 | 19,270 | First full month after the 29 Dec launch |
| Feb 2026 | 1,295 | 4,265 | −73% |
| Mar 2026 | 615 | 1,579 | 3 updates |
| Apr 2026 | 479 | 1,016 | |
| May 2026 | 397 | 870 | Last update before summer |
| Jun–Aug 2026 | 395–404 | 770–776 | No updates (floor) |
| Sep 2026 | 491 | 1,460 | +23% (17 Sep update) |
| Oct 2026 | 615 | 1,462 | +25% (8 Oct update) |
| Nov 2026 | 516 | 1,249 | −16% |
| Last 30 days (to 20 Dec) | 680 | 2,141 | +32% (9 Dec update and holiday season); 1,834 playing at the time of fetching |

- steamdata.ai says MWC reached **#1 in Steam's Top Sellers on 8 Jan 2026** (it does not say which list or region). [Data – steamdata.ai](https://steamdata.ai/game/4164420/my-winter-car)

**Sales estimates** (Amistech has published no figures. "Amistech Games" is registered as a sole proprietorship in Turku, which normally files no public accounts. [Data – Asiakastieto](https://www.asiakastieto.fi/yritykset/fi/amistech-games/27854524/yleiskuva))

| Source | As of | Copies | Gross revenue |
|---|---|---|---|
| errori.net (Finnish; does not say where its figures come from) | 4 Feb 2026 | ~380,000 | ~$5M |
| Raijin | data as of 28 Aug 2026 | 422.5K | $3.8M (medium confidence) |
| Gamalytic (search excerpt) | undated | 502.6K (range 343.7K–661.5K) | — |
| steamdata.ai | Dec 2026 | 503.14K | $6.33M. Also wishlists 373.29K and followers 39.02K |
| Markan (search excerpt) | undated | 562K–2.5M | — |

Sources: [errori.net](https://errori.net/indieta-ja-jattimenestyksia-suomalainen-peliala-kovassa-vireessa-helmikuussa-2026/), [Raijin](https://raijin.gg/app/4164420/My_Winter_Car), [Gamalytic](https://gamalytic.com/game/4164420), [steamdata.ai](https://steamdata.ai/game/4164420/my-winter-car), [Markan](https://markan.games/games/4164420-my-winter-car/).

**Press coverage** (no scored English review found; Steam data lists no Metacritic score)
- **The Drive** (Adam Ismail, 29 Dec 2025): an amused, enthusiastic launch piece. It notes about 200 parts, a $14 price and about six hours of winter daylight, and treats the extra difficulty as a natural result of Finnish winters. [Press](https://www.thedrive.com/news/the-sequel-to-the-internets-favorite-finnish-car-building-life-simulator-is-now-available)
- **GameRant** (Mohsen Baqery, 30 Dec 2025): 97% positive, more than 20K players, and the bundle at about $20 (−33%). The writer found engine assembly engaging, noted Early Access bugs, and said the developer had promised regular patches. [Press](https://gamerant.com/new-steam-open-world-survival-games-my-winter-car/)
- **Rock, Paper, Shotgun** (8 Jan 2026): news on the Early Access release, presenting MWC as a frostier continuation of a famously punishing sim. [Primary feed listing](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=4164420&count=100&maxlength=600)
- **PC Gamer** (Fraser Brown, 13 Jan 2026): a news piece built around the developer's own warning that the game is harsh and meant for MSC veterans. Its subtitle tells readers not to expect much fun. [Press](https://www.pcgamer.com/games/life-sim/my-winter-car-is-a-dangerous-depressing-and-tiring-life-sim-and-the-developer-doesnt-want-you-to-play-it-unless-youve-mastered-the-infamously-tricky-my-summer-car/)
- **GamesRadar+** (Jan 2026): reviews stayed high despite the AI-asset disclosure. [Press](https://www.gamesradar.com/games/survival/despite-ai-generated-textures-audio-and-music-steam-users-shower-hotly-anticipated-survival-game-in-11-000-95-percent-positive-reviews-in-just-a-few-days/)
- **V2.fi**, Finnish (Jukka O. Kauppinen, 15 Jan 2026): an unscored video review. It calls MWC an "anti-game" with a compelling routine of eat, work, earn, spend and sleep. Some parts are tedious (serving jail time) or unsettling, it is clearly harder than MSC because you can no longer goof around carelessly, and the bugs add charm. The headline calls it a hardcore version of a Finnish children's game. [Press](https://www.v2.fi/uutiset/pelit/40858/Videoarvostelu-My-Winter-Car-on-Donalds-Ducks-Playgroundin-hardcore-versio)
- **Yle**, Finnish public broadcaster (22 Aug 2026): a games researcher cites MSC and MWC as examples of Finnish indie success built on local humour. Rojola is not quoted. [Press](https://yle.fi/a/74-20241993)

**How players compare MWC with MSC**
- All of the 10 most-helpful Steam reviews (as of 20 Dec 2026) are positive and mostly jokes. Their recurring themes are waking up cold, scraping ice, cars that will not start, flat batteries, crashing and dying, and unpaid rent. One reviewer with 137.9 h estimates the game at about 1.7 times as hard as MSC. Another says MSC now feels like a holiday by comparison. A thoughtful review says the town has changed, shops are sparse and the character feels trapped, where MSC felt free. [Community – Steam reviews](https://steamcommunity.com/app/4164420/reviews/?browsefilter=toprated)
- A critical thread (198 comments) argues the map feels like a re-textured MSC and that six years of development produced something like a demo at full price. Replies defend it as a fairly priced standalone expansion from a solo developer in Early Access. [Community – Steam forum](https://steamcommunity.com/app/4164420/discussions/0/694249702288287571/)

### Inferences
- **Retention:** average players fell 89% from January to November 2026. November's average is about 2.1% of the SteamDB peak (516 / 24,107). Each content update produced a 23–25% month-over-month rise; months without updates were flat at about 400.
- From March 2026 the older MSC had **more** concurrent players than MWC every month, between 1.7× and 3.3× as many (see section 7).
- A rough sales cross-check: 22,032 reviews × 20–60 copies per review gives about 0.44–1.3M, which is consistent with the lower estimates in the table. This is a heuristic, not data.

### Gaps
- No official sales or revenue figures.
- No Metacritic or OpenCritic critic score found.
- No scored reviews from major English outlets found. Destructoid's feature could not be fetched.
- The SteamDB peak comes from a search excerpt; the page itself was blocked.

---

## 5. Problems: bugs, performance, design complaints, missing features and developer responses

### Takeaway
The launch problems were typical of a small-team Early Access simulator: physics deaths, save and state bugs, simulation errors and exploits. Most were fixed fast, with about 150 changelog lines in the first four weeks. The structural complaints were mostly not "fixed" because they are design choices: darkness and tedium, a reused map, no guidance, untranslated Finnish, AI-made assets and CPU-bound performance. The AI-music issue was softened.

### Cited findings

**A. Most-reported bugs and how they were fixed**

| Problem (first reported) | Source | Developer fix |
|---|---|---|
| Instant death from low-speed bumps or snow banks. In Mortal mode this deletes the save; players turned permadeath off and kept backups (forum thread, 8 Jan 2026) | [Community – forum](https://steamcommunity.com/app/4164420/discussions/0/691998095298270853/) | Fail-safe for low-speed fatal collisions caused by illegal collision penetration, **23 Jan 2026** (v.260126-01) [Primary](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=4164420&count=100&maxlength=0) |
| Crashes at the PSK location | [Primary](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=4164420&count=100&maxlength=0) | Burger and à-la-carte sellers disabled 30 Dec; staff restored 4 Jan, and players were asked to report further crashes |
| Permadeath did not delete saves | Primary | Fixed 30 Dec 2025 |
| Car flipped when tires were installed; driveshaft flew through the windshield on removal | Primary | Fixed 11 Jan and 26 Jan 2026 |
| Wrong choke/carb AFR | Primary | Fixed 11 and 19–21 Jan; players had to re-adjust carburettors |
| Paint codes and roll-cage colour not saving; item positions reset | Primary | Fixed 17–23 Jan; some items had to be bought again |
| Tire wear data became NaN | Primary | Attempted fix 15 Apr 2026 |
| Economy exploits (0 mk Fleetari orders, ATM exploit, taxi pay counted during a ride) | Primary | 11 Jan, 15 Apr and 13 Mar 2026 |
| Ice-race and rally results and registration | Primary | Jan, Feb and Oct 2026 |
| Wheels disappearing | [Community – review via search summary](https://steamcommunity.com/app/4164420/reviews/?browsefilter=toprated) | Reportedly fixed shortly after release (**UNVERIFIED**) |

**B. Performance**
- The game is CPU-bound and single-threaded (about 1,900 FSMs run every frame), with garbage-collection hitches of about 140 ms. [Community – GitHub](https://github.com/Spagy69/PlayMakerTurbo)
- Frame rate falls over long saves (about 120 to about 90 FPS) and mod loaders add lag spikes. [Community – forum](https://steamcommunity.com/app/4164420/discussions/0/691998417117878985/)
- Players work around it with windowed mode, process priority, lower presets and mods such as PlayMakerTurbo or a stripped-down MSCLoader. I found no developer optimisation patch in the changelogs.

**C. Design complaints** (all from [Community] sources)
- **Darkness and tedium:** only about five hours of daylight, an 8-hour factory job, long phone calls, and sitting out jail time. [Forum](https://steamcommunity.com/app/4164420/discussions/0/694249702288287571/), [V2.fi](https://www.v2.fi/uutiset/pelit/40858/Videoarvostelu-My-Winter-Car-on-Donalds-Ducks-Playgroundin-hardcore-versio)
- **Map reuse:** the map feels empty and largely unchanged from MSC; the new gas station, apartment and similar additions are called minimal. [Forum](https://steamcommunity.com/app/4164420/discussions/0/694249702288287571/)
- **Parts logistics:** ordering by phone from magazine ads is tedious, ads repeat parts, and some parts cannot be found. [Forum](https://steamcommunity.com/app/4164420/discussions/0/694249702288287571/) (Patch 16 May 2026: duplicate classified-ad parts fixed and more ads added. [Primary](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=4164420&count=100&maxlength=0))
- **No onboarding:** the only starting hint is a note on the fridge at the parents' house; new locations are unmarked. [Forum writeup, 30 Dec 2025](https://steamcommunity.com/app/4164420/discussions/0/694248809817131740/)
- **Untranslated Finnish dialogue and missing subtitles.** [Forum writeup](https://steamcommunity.com/app/4164420/discussions/0/694248809817131740/), [forum](https://steamcommunity.com/app/4164420/discussions/0/694249702288287571/)
- **AI traffic** ends up in ditches and strands vehicles; keyboard braking is hard to use. [Forum writeup](https://steamcommunity.com/app/4164420/discussions/0/694248809817131740/)
- **Window frost** did not come back while sleeping. [Forum writeup](https://steamcommunity.com/app/4164420/discussions/0/694248809817131740/) This was later addressed: windows can freeze during sleep since 8 Oct 2026. [Primary](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=4164420&count=100&maxlength=0)

**D. Missing at launch, and what arrived since** [Primary – store](https://store.steampowered.com/app/4164420/My_Winter_Car/), [patch notes](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=4164420&count=100&maxlength=0)
- Intro cutscene: missing at launch, **RELEASED** 17 Sep 2026. Outro and extra endings: **PLANNED**.
- Achievements: none at launch; first batch 13 Mar 2026; 70 now.
- Moped: returned 23 Mar 2026. Computer: 23 Mar 2026. Museum inspection: back 21 Jan 2026, with suspension checks auto-passing because not all components exist yet.

**E. The AI-generated content controversy**
- The Steam disclosure says some base textures, some imagery and speech in the in-game TV programmes, and some in-game radio music are AI-generated. [Primary – store](https://store.steampowered.com/app/4164420/My_Winter_Car/)
- Threads debating it ran from before launch (12 Dec 2025) into February 2026, with players split between "small and optional" and "soulless". [Community – AI MUSIC?](https://steamcommunity.com/app/4164420/discussions/0/685240084414423961/), [AI slop allegations](https://steamcommunity.com/app/4164420/discussions/0/694249110938841863/)
- A player reports a toggle for the AI songs that is off by default. [Community](https://steamcommunity.com/app/4164420/discussions/0/685240084414423961/)
- A replier writing as "we" (Rami Airola; developer affiliation **UNVERIFIED**) said no more AI songs would be made and that human-made Finnish schlager is welcome. [Community](https://steamcommunity.com/app/4164420/discussions/0/685240084414423961/)
- Press reports (via search excerpts) add that the developer said a mostly solo developer on a tight schedule used AI to fill in details that would otherwise have been cut, that all lyrics and melodies are human-written, and that not all AI content may be gone by 1.0. [Press – IndieGames.eu](https://www.indie-games.eu/my-winter-car-sparks-debate-over-generative-ai/)
- In May 2026 a patch added songs by the human musician Heikki Mustonen. [Primary](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=4164420&count=100&maxlength=0)
- The backlash had no visible effect on sales: about 11K reviews at 95% in the first days. [Press – GamesRadar+](https://www.gamesradar.com/games/survival/despite-ai-generated-textures-audio-and-music-steam-users-shower-hotly-anticipated-survival-game-in-11-000-95-percent-positive-reviews-in-just-a-few-days/)

**F. How the developer responds**
- Through dated changelog posts on Steam: 13 in 2026, sometimes with humorous lines. In the six forum threads I sampled there were no developer replies; one player says the developer is active in discussions. [Forum](https://steamcommunity.com/app/4164420/discussions/0/694249702288287571/)
- Through Twitch streams. [Press – Respawn.fi](https://respawn.fi/koska-my-winter-car-tulee-ja-mita-siina-rakennellaan/)

### Inferences
- The fastest fixes went to anything that destroys progress, such as the death bugs combined with permadeath. Designers should expect permadeath to amplify every physics bug.
- Players accept tedium as theme, and even celebrate it in the top reviews. Opaque systems with no hints, and untranslated text, produce the angriest complaints.

### Gaps
- No official list of known issues and no developer performance roadmap.
- I could not quantify complaint frequency (for example, the share of negative reviews per theme).

---

## 6. Community and YouTube

### Takeaway
YouTube made MWC. steamdata.ai tracks about 1,460 videos from 285 creators with 24.6M total views. The biggest video by far is an edited death compilation (3.1M views), not a let's-play. Russian- and Eastern-European-language creators are heavily represented. Modders quickly built loaders, performance patches and at least four multiplayer co-op mods for this single-player game.

### Cited findings

**Top YouTube videos** (as listed by [Data – steamdata.ai](https://steamdata.ai/game/4164420/my-winter-car), Dec 2026)

| # | Title | Channel (subs) | Views | Length | Date |
|---|---|---|---|---|---|
| 1 | Getting Repeatedly Killed in My Winter Car | martincitopants (2.8M) | 3.1M | 21:05 | 14 Feb 2026 |
| 2 | MY WINTER CAR | martincitopants (2.8M) | 543.7K | 6:45:54 | 5 Jan 2026 |
| 3 | Turning My Summer Car Into My Winter Car *(pre-release)* | kurjala (26.1K) | 482.8K | 12:15 | 26 Jun 2024 |
| 4 | ИСТОРИЯ ДЛИНОЙ В ГОДЫ \| My Winter Car | Filipenkus (17.2K) | 317.0K | 1:41:14 | 20 May 2026 |
| 5 | Noul MY WINTER CAR este Aici! | iRaffael (2.7M) | 305.5K | 52:07 | 30 Dec 2025 |
| 6 | 100 Дней My Winter Car | Эвот (131K) | 287.9K | 54:16 | 5 Jan 2026 |
| 7 | My Winter Car Ruined My Life… | Medieval Cat (59.3K) | 261.9K | 25:26 | 12 Jan 2026 |
| 8 | MORE MY WINTER CAR | martincitopants | 239.6K | 6:52:39 | 6 Jan 2026 |
| 9 | MY WINTER CAR \| КАК СОБРАТЬ КОРИС РИВЬЕТТ… | LUAR (129K) | 206.4K | 37:05 | 25 Jan 2026 |
| 10 | My Winter Car Used Parts Dealer *(pre-release short)* | Mert Abbak | 205.0K | 0:14 | 17 Mar 2023 |
| 11 | My Winter Car trailer *(fan-made, pre-release)* | I. Diootti (1.3K) | 183.7K | 1:28 | 25 Jun 2023 |
| 12 | Fixing YOUR cars in My Summer Car and My Winter Car | Medieval Cat | 176.3K | 26:54 | 27 Feb 2026 |
| 14 | My Winter Car - Part 1 - The Beginning | TmarTn2 (5.6M) | 171.8K | 21:41 | 30 Dec 2025 |
| 15 | LEPŠÍ NEŽ MY SUMMER CAR! 🛠️ \| My Winter Car #1 | HouseBox (1.3M) | 164.6K | 22:46 | 4 Jan 2026 |
| 17 | My Winter Car ВЫШЛА! Первый СМОТР! | Runtig (1.0M) | 158.2K | 19:19 | 29 Dec 2025 |
| 20 | Hello My Old Friend...First Look at My Winter Car \| 1 | Jeff Favignano (1.5M) | 144.2K | 24:37 | 30 Dec 2025 |

The rank numbers follow steamdata.ai's list; ranks 13, 16, 18 and 19 are left out.

**Popular content types** (inferred from the list above)
- Edited death and failure compilations: the #1 video has about 6 times the views of the same creator's most-viewed 7-hour stream recording (3.1M vs 543.7K).
- Long stream recordings.
- First-look and let's-play series from large English creators (TmarTn2, Jeff Favignano).
- Challenge formats ("100 days").
- Russian-language build and registration guides for the Corris Rivett.
- Story and retrospective essays (1h41m).
- "Fixing viewers' cars" episodes.
- Pre-release hype content: fan trailers and MSC-to-winter conversion mods drew 180K–480K views years before launch.

**Running jokes** in the most-helpful Steam reviews [Community – Steam reviews](https://steamcommunity.com/app/4164420/reviews/?browsefilter=toprated)
- The top review (749 helpful, 276 funny) jokes that the only missing feature is melting window ice by urinating on it.
- Other recurring jokes: the car won't start and the rent is overdue, a sarcastic 10/10 rating as a Finland simulator, and the cycle of waking up freezing, crashing into snow and dying.
- Fake release dates were also a running forum gag, both before and on launch day. [Forum](https://steamcommunity.com/app/4164420/discussions/0/694248809817057975/)

**Mods and tools** (all [Community])
- Loaders: MSCLoader 1.4+ ([GitHub](https://github.com/piotrulos/MSCModLoader/releases)), MWCLoader ([GitHub](https://github.com/gabrielsk12/MWCLoader)) and MelonLoader. Performance: PlayMakerTurbo ([GitHub](https://github.com/Spagy69/PlayMakerTurbo)). Save editors also circulate ([fan-site guide](https://mywintercar.com/save-editor-guide)).
- **Co-op mods** (unofficial, early versions):
  - **WinterSync**: 2–4 players, v0.1.0 alpha, needs MSCLoader. [Nexus](https://www.nexusmods.com/mywintercar/mods/3691)
  - **My Seasons Car – Coop** (formerly MWCoop): open source, works with both MSC and MWC, shares the radio, the Futufon job, rally and ice races. Its page says it was built with Claude Code. [Nexus](https://www.nexusmods.com/mywintercar/mods/3180)
  - **Our Winter Car**: lobby-code hosting. [Nexus](https://www.nexusmods.com/mywintercar/mods/2802)
  - **My Winter Car - Coop** (andarium20): tagged for up to 7–8 players.
  - These details come from search excerpts; Nexus listing pages blocked fetching.
- Nexus has a dedicated My Winter Car section. Mod IDs there reach at least 3,691 (WinterSync). Because the IDs are sequential, that suggests thousands of uploads within a year, including removed ones. This is an inference.

**Forums, Discord and Reddit**
- The Steam forums are busy: 198 comments on one critical thread and 95 on a fake-release-date thread. [Forum](https://steamcommunity.com/app/4164420/discussions/0/694249702288287571/), [forum](https://steamcommunity.com/app/4164420/discussions/0/694248809817057975/)
- MWC has an entry in Discord's game directory ([Discord](https://discord.com/game/my-winter-car-1455259293006692565)); server sizes are unknown.
- Reddit could not be fetched (see Gaps).

### Inferences
- The "suffering" format suits creators: death and failure moments are the most shareable output of this design.
- The Steam store's user tags include "Multiplayer" even though the game is single-player, which probably reflects the co-op mods. The demand for co-op is obvious.

### Gaps
- Subscriber and activity counts for r/MySummerCar and r/MyWinterCar (Reddit blocked automated access).
- Size of the official Discord server.
- View count of the official trailer.
- Twitch statistics.

---

## 7. Effect on My Summer Car

### Takeaway
MSC has had no announced updates since 21 Sep 2025, so in practice it is in maintenance pause while MWC gets the updates. Its price is unchanged at €14.99, and a standing 33%-off bundle ties the two games together. The sequel's launch gave MSC its own all-time peak in January 2026. Through 2026, MSC kept about 2× MWC's average player count, at a slightly lower baseline than in 2025.

### Cited findings
- The most recent MSC Steam announcements are "Minor bug fixes" (21 Sep 2025) and v.250908-01 (8 Sep 2025). None appeared in the 15 months to 20 Dec 2026. The 30 Dec 2024 post had said patches would continue after 1.0 and that no major feature changes were expected. [Primary – MSC Steam news](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=516750&count=5&maxlength=0&feeds=steam_community_announcements)
- MSC's price is €14.99 with no discount at the snapshot; it has 110,867 recommendations and 77 achievements. [Primary – MSC appdetails](https://store.steampowered.com/api/appdetails?appids=516750) GameRant gave MSC's score as 94% positive from nearly 100,000 reviews (Dec 2025). [Press](https://gamerant.com/new-steam-open-world-survival-games-my-winter-car/)
- Bundle: "My Bundle Car", 20.08 instead of 29.98 (−33%), available from MWC's launch. [Primary – bundle](https://store.steampowered.com/bundle/62547/My_Bundle_Car/), [Press – GameRant](https://gamerant.com/new-steam-open-world-survival-games-my-winter-car/)
- MSC player counts [Data – SteamCharts](https://steamcharts.com/app/516750):

| Period | MSC avg | MSC peak | MWC avg (same month) |
|---|---|---|---|
| Jan 2025 (MSC 1.0) | 2,533 | 5,894 | — |
| Mar–Dec 2025 (baseline) | 1,160–1,799 | 2,410–3,952 | — |
| Dec 2025 | 1,799 | 3,952 | (launched 29 Dec) |
| **Jan 2026** | **3,160 (+75.7%)** | **7,812, MSC's all-time peak** | 4,842 |
| Feb 2026 | 1,601 | 3,966 | 1,295 |
| Mar–Nov 2026 | 1,026–1,310 | 2,035–2,511 | 395–615 |
| 20 Dec 2026, live | 1,812 | — | 1,834 |

- MSC saves can be imported into MWC, and MSCLoader now serves both games, so the two communities' tools are shared. [Primary – patch notes](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=4164420&count=100&maxlength=0), [Community – GitHub](https://github.com/piotrulos/MSCModLoader/releases)

### Inferences
- The sequel's launch also lifted the original, through the bundle, save import (an incentive to own or replay MSC) and media attention. SteamCharts does not state a cause, so this is a correlation.
- The 2026 MSC baseline (about 1.0–1.3K average) is below 2025's (about 1.2–1.8K). Some regular MSC players probably moved to MWC, but MSC still keeps more players than its sequel, which is a sign of MWC's steeper difficulty and smaller content footprint.

### Gaps
- MSC price history before 2025 and any price change around MWC's launch (SteamDB was blocked).
- Whether Amistech has formally ended MSC support. No statement was found.

---

## 8. MSC vs MWC comparison table

| Dimension | My Summer Car (MSC) | My Winter Car (MWC) |
|---|---|---|
| Announced / started | Closed development from Dec 2013 [Wikipedia](https://en.wikipedia.org/wiki/My_Summer_Car) | Announced 29 May 2020 [Primary](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=516750&count=1&maxlength=0&enddate=1590800000) |
| Early Access | 24 Oct 2016 (via Greenlight) [Wikipedia](https://en.wikipedia.org/wiki/My_Summer_Car) | 29 Dec 2025 [Primary](https://store.steampowered.com/app/4164420/My_Winter_Car/) |
| Full release | 8 Jan 2025, after about 8 years in Early Access [Primary](https://store.steampowered.com/api/appdetails?appids=516750) | None; no date [Primary](https://store.steampowered.com/app/4164420/My_Winter_Car/) |
| Time from announcement to Early Access | — | ~5 years 7 months |
| Price (Dec 2026) | €14.99 | €14.99 / $14.99; no change planned |
| Bundle | "My Bundle Car" 20.08 (−33%) | same bundle |
| Business | Self-published by Amistech Games, registered in Turku as a sole proprietorship ([Asiakastieto](https://www.asiakastieto.fi/yritykset/fi/amistech-games/27854524/yleiskuva)); copyright held by Johannes and Kaarina Rojola | same |
| Platform | Windows | Windows |
| Engine | Unity 5 [Wikipedia](https://en.wikipedia.org/wiki/My_Summer_Car); PlayMaker logic (see note 01) | Unity 5 with PlayMaker 1.7.7.6, about 2,000 FSMs [Community](https://github.com/Spagy69/PlayMakerTurbo) |
| Graphics API | DX9, then DX11 from Jan 2022 | DX11 only |
| Minimum GPU / RAM | GTX 960 / 6 GB | GTX 1070 / 8 GB (recommended RTX 3060 Ti / 16 GB) |
| Steam features | Achievements (77), Cloud, Trading Cards, partial controller support | Achievements (70), Family Sharing; no Cloud or Trading Cards listed |
| Modding | MSCLoader (community) | MSCLoader 1.4+ (community, from 8 Jan 2026), MWCLoader; MSC mods incompatible |
| Save link | — | Partial MSC save import into a new game |
| AI-generated content | None disclosed | Disclosed: some textures, TV imagery and speech, radio music |
| Steam reviews | 110,867 recommendations; about 94% positive (Dec 2025) | 22,032 recommendations; English 93% all-time, 97% recent |
| All-time peak players | 7,812 (Jan 2026, SteamCharts) | 24,107 (1 Jan 2026, SteamDB) |
| Avg players, Nov 2026 | 1,026 | 516 |
| Sales | see note 01 | about 380K–505K estimated (third-party) |
| Update status (Dec 2026) | Last update 21 Sep 2025 | Updated every 2–9 weeks; latest 9 Dec 2026 |
| Difficulty positioning | Notoriously hard | Marketed as harder, only for MSC veterans |

---

## Takeaways for a Roblox developer

1. **A seasonal "sequel" on the same map can relaunch a franchise.** MWC reused MSC's region, gave it new survival rules (cold, darkness, ice) and reached 3× MSC's peak. On Roblox, a winter mode, season or second place in the same universe is the cheap equivalent. But players attack a re-skin that adds too little new content, so add visible new locations and jobs.
2. **Updates drive retention, and silence kills it.** Concurrent players fell 89% in ten months, rose 23–25% in the months with content updates, and sat flat at about 400 during the 4-month summer gap. Plan a cadence of every 2–3 weeks early on, with dated, readable changelogs (MWC uses `v.YYMMDD-NN`).
3. **Cross-promote the two experiences.** The sequel launch gave MSC its all-time peak, and the save import and bundle tie them together. On Roblox, reward veterans of experience A in experience B through badges, shared DataStores within one universe, or teleports.
4. **Difficulty gating suits Steam better than Roblox.** "Only for veterans" worked for a paid niche game, but Roblox players leave within minutes. The most common complaint was lack of direction (the only hint was a note on a fridge), so build hints and first-session goals into the world.
5. **Do not copy the CPU architecture.** About 1,900 PlayMaker state machines run every frame on one thread, with 140 ms garbage-collection hitches. In Luau, use a few central update loops, CollectionService tags, putting idle objects to sleep, and StreamingEnabled instead of one Heartbeat script per part. Loose physics items and long saves are where frame rate degrades.
6. **Permadeath multiplies physics bugs.** Low-speed snow-bank deaths wiped saves until a fail-safe was added. Build damage fail-safes (speed thresholds, collision sanity checks) and let players opt out of permadeath, as MWC players do.
7. **Version your save data.** MWC's Early Access fixes reset items and forced players to buy things again. Use schema versions and migrations in your DataStore from day one.
8. **Be careful with AI assets.** Disclosure plus a toggle stopped the AI backlash from hurting reviews, but it took months of argument, and the developer moved to human-made songs. Note that MWC's disclosure is a Steam requirement; Roblox has its own rules.
9. **Make failure shareable.** The biggest video (3.1M views) is a death compilation, and the top reviews are jokes about suffering. Emergent, funny failure (cold, car won't start, crashing) is the marketing.
10. **Multiplayer is the gap modders filled.** At least four co-op mods appeared within a year. Roblox gives you multiplayer natively, and that is your clearest edge over this genre's leaders.

---

## Gaps and unverified claims

**Not found**
- When and where the 29 Dec 2025 release date was first announced.
- Official trailer view count.
- Any long-form interview with Rojola about the winter setting.
- Official sales or revenue figures (Amistech is a sole proprietorship with no public accounts).
- Metacritic or OpenCritic scores.
- Reddit subscriber counts and official Discord size.
- MSC price history.
- Steam Deck status.
- Any 1.0 date.

**UNVERIFIED or conflicting**
- **Unity version:** 5.0.0f4 appears only in a search excerpt of a community README.
- **Peak players:** 24,107 (SteamDB, via search excerpt) vs 19,270 (SteamCharts).
- **Review totals:** 22,032 recommendations (Steam API) vs 12.24K (steamdata.ai) vs about 5,000 (PC Gamer, Jan 2026, probably English only).
- **Bundle discount:** 10% for MSC owners according to a fan site, vs Steam's 33% bundle.
- **Trailer date:** 29 Nov 2025 (VGTimes) vs 23 Dec 2025 (IGDB).
- **"Full release 2028":** an aggregator claim with no identified source.
- **AI statements:** the "no more AI songs" reply comes from a forum user whose developer affiliation is unconfirmed. The "mostly solo developer / human-written lyrics" points come from an IndieGames.eu article I could only read as a search excerpt.
- **Early history:** the 25 Dec 2020 holiday video and the late-Dec 2024 website launch come from fan-wiki search excerpts.
- **Save import:** which items transfer (radio, PC) differs between community sources.
- **Real-world model of the starter car:** Wikipedia says the "Sorbet" is a Talbot 1510; a forum writeup calls it a VAZ 2109. This is researcher #8's topic.

**Possibly outdated**
- All live numbers (player counts, review totals, sales estimates and view counts) are as of 20 Dec 2026 or earlier.
- The Steam Winter Sale and the 9 Dec 2026 update may be inflating the December 2026 player numbers.
