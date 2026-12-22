# My Summer Car (MSC): developer, development history, technology and business

*Researcher #1 of 9. Notes compiled 20 December 2026. Scope: who made MSC, how and with what tools, the timeline from the first prototype to the latest patch, and how it did commercially. Gameplay, car-building detail, world/economy, bugs, community/modding and My Winter Car (MWC) are covered by other researchers. They appear here only where they explain the history.*

> **How to read the source labels.** **[P]** = primary (the developer's own words or official data: Steam news posts, the official site and changelog, the Steam store, the developer's YouTube uploads, Valve APIs). **[S]** = press. **[C]** = community source (fan wiki, Steam forum or guide, modding wiki). **[E]** = third-party sales estimate, not official. **[snippet]** = seen only in a search-engine summary; I could not open the page itself. Treat these as unverified.
>
> **Method note.** Steam's news pages do not render for scrapers, so all 36 developer announcements (2016–2025) were read in full through Valve's public news API ([api][api]). The official pre-release changelog (builds 138–181, 2014–2016) was read on the official site ([changelog][changelog]). YouTube views and upload dates were read from the video pages on 20 Dec 2026.

### At a glance

| Item | Value | Source |
|---|---|---|
| Developer / publisher | Amistech Games, a Finnish sole proprietorship of Johannes Rojola, based in Turku | [store][store] [P]; [Asiakastieto][asiakastieto]; [Profinder][profinder] |
| Core team | Johannes Rojola ("Toplessgun"): design and programming. Kaarina Rojola (wife): co-design and art. Third parties did music and voice work | [Wikipedia][wiki]; [RAVSim 2016][ravsim] |
| Engine | Unity. A pre-5 Unity until Build 160 (11 Mar 2015), then Unity 5. The developer confirmed version **5.0.0f4** in Aug 2017, and modders still must use 5.0.0f4 | [changelog][changelog] [P]; [Steam forum reply][unityver] [P]; [MSCLoader wiki][mscl-ab] [C] |
| Game logic | Mostly PlayMaker visual-scripting state machines (FSMs) | [Muropaketti 2016 interview][muro-int] [S/P]; [Steam guide][guide] [C] |
| First public video | 21 Jul 2013, "(1) My Summer Car – WIP" | [YouTube][yt-1] [P] |
| Steam Greenlight | Submitted 2 Aug 2016; passed 9 Aug 2016 ("after 6 days"); ~20,000 votes, 94% yes | [official site][site] [P]; [Muropaketti 10.8.2016][muro-gl] [S] |
| Early Access launch | 24 Oct 2016, €14.99 | [store][store] [P]; [Muropaketti review][muro-rev] [S] |
| Left Early Access ("1.0") | Patch v.241230-01 on 30 Dec 2024; store release date 8 Jan 2025 | [Steam news 30.12.2024][sn-241230] [P]; [store][store] [P] |
| Latest update found | "Minor bug fixes", 21 Sep 2025 (after v.250908-01 on 8 Sep 2025) | [Steam news][sn-250921] [P] |
| Price (Dec 2026) | $14.99 / €14.99, the same as at EA launch (€14.99, Oct 2016) | [SteamSpy][steamspy]; [store][store] [P] |
| Steam reviews (Dec 2026) | ~110.8k (SteamSpy: 105,193 positive / 5,650 negative) to 118.6k (Raijin). ~94–95% positive | [SteamSpy][steamspy]; [Raijin][raijin] [E] |
| Peak concurrent players | 7,812 (Jan 2026, at the MWC launch); 5,894 (Jan 2025, 1.0); 5,509 (Oct 2016, EA launch) | [SteamCharts][steamcharts] |
| Estimated units / gross | ~2.4–2.5M units, ~$22–29M gross (estimates vary widely) | [Raijin][raijin] [E]; [Gamalytic][gamalytic] [E, snippet] |
| Platforms | Windows only (64-bit since 2018, DX11 since 2022). Steam Deck rating "Playable". No console ports | [store][store]; [Steam news][sn-180430]; [Steam news][sn-220110]; [Valve Deck API][deckapi] [P] |
| Sequel | My Winter Car: first mentioned 29 May 2020; EA on 29 Dec 2025 | [Steam news 29.05.2020][sn-200529] [P]; [Wikipedia][wiki] |

---

## 1. Who made My Summer Car? (developer background, earlier work, team, collaborators, location)

### Takeaway
MSC is essentially one self-taught Finnish modder-turned-developer, Johannes Rojola ("Toplessgun"), with his wife Kaarina making art and props from about late 2015. Outside musicians, voice actors, a trailer editor and a closed tester group helped. Before MSC he had no finished commercial game: he had 1990s–2010s car-sim modding, RPG Maker prototypes, comedy and prank videos, and one 7-day game-jam game. He trades as **Amistech Games**, a sole proprietorship founded in 2016 and registered in Turku.

### Cited Findings

**Johannes Rojola: background**
- He began modding in the mid-1990s with *Stunts* and *Wolfenstein 3D*, then *NASCAR Racing 1/2/99*, *Monster Truck Madness* and *Interstate '76*. In NASCAR 1 he edited car models by typing vertex coordinates into a text editor; in later sims he modded physics. — [Muropaketti interview, 28.12.2016][muro-int] [S]
- Around 2000 he started making game prototypes, deliberately using early RPG Maker versions in "wrong" ways. — [Muropaketti interview][muro-int] [S]
- He described himself as largely self-taught, making prototypes since the late 1990s but no finished commercial games. He listed further mods for *Interstate 76*, *Monster Truck Madness* and *rFactor 1 & 2*. — [Muropaketti, 17.4.2015][muro-1504b] [S]
- He quit modding in the early 2010s after roughly 15 years of waiting for car games to improve. A game project with a few friends introduced him to Unity3D. — [RAVSim written Q&A, 26.8.2016][ravsim] [S/P]
- Another version of the same history: he learned Unity at a previous game company. — [Muropaketti interview][muro-int] [S] *(The two accounts may describe the same project; neither names it.)*
- He grew up in a small village and had an old 1960s BMW for a while, but was "more into mopeds and computers". — [Inverse, 1.12.2016][inverse] [S]
- He is known online for unconventional music, music videos and YouTube documentaries, avoids personal fame, and declined to describe himself. He would say only that he had lived in Finland for 34 years (as of Dec 2016). — [Muropaketti interview][muro-int] [S]
- The game's 2015 Pelit profile says he wants to be part of Finnish game culture and that 1990s Finnish shareware ("Suomipelit") is close to his heart. — [Pelit, 16.6.2015][pelit] [S]

**Pre-MSC public output on his YouTube channel "RoyalJohnLove" (handle @Petrooli; legacy URL youtube.com/user/Petrooli). View counts as of 20 Dec 2026** — [channel][yt-channel] [P]

| Upload | Title | Views | What it is |
|---|---|---|---|
| c. 2009 ("17 years ago") | "Turun Simppa" series (≈8 clips, e.g. calling the emergency number or a pizzeria) | 10K–69K each | Finnish comedy prank-call clips ("Turun" = "of Turku") — [channel][yt-channel] |
| 21 Feb 2010 | "Topless Gun ‑markkinointivideo" | 186,400 | Promo video to raise money for a feature-length comedy film about two Finnish Air Force fighter aces ("Fun Video Tuotanto 2010") — [YouTube][yt-topless] |
| c. 2010 | "Talo meren yllä (osa 1–2)" | ~19K each | Short videos — [channel][yt-channel] |
| c. 2011 | "Hullunkurinen perhekriisi Alpeilla" | ~17K | Comedy short. IMDb lists it as a credit (actor/writer/composer) — [channel][yt-channel]; [IMDb][imdb] [snippet] |
| 20 Aug 2013 | "Super Cycleball 8000 (7dfps)" | 16,963 | His entry to the one-week 7DFPS game jam, made with Unity — [YouTube][yt-cycle] |

**Team size and roles**
- In Aug 2016 Amistech was a "two people team", with the second person handling graphical assets and props. — [RAVSim][ravsim] [S/P]
- Kaarina joined about a year before Dec 2016. She helped with shop goods and the house interior. Johannes built the walls, floor and roof from the floor plan of a real Etuovi.com property listing. Before that he worked alone, as a side hobby. — [Muropaketti interview][muro-int] [S]
- Wikipedia's infobox: designers Johannes and Kaarina Rojola; programmer Johannes ("ToplessGun"); artist Kaarina; third parties for music and voice-overs. — [Wikipedia][wiki]
- The official site's copyright line names only Amistech Games, Johannes Rojola and Kaarina Rojola. — [official site][site] [P]
- Company data: sole trader; business ID 2785452-4; activity started 2016; PO Box 108, 20101 Turku; industry TOL 32400 (manufacture of games and toys); personnel class 1–4. Registered in the Trade Register, prepayment register, **Employer Register** and VAT register. — [Asiakastieto][asiakastieto]; [Profinder][profinder]
- Finnish press describes the developer as Turku-based. — [Respawn.fi, 18.2.2022][respawn-2022] [S]

**Collaborators named in primary or near-primary sources**
- **Composers credited on Wikipedia (12):** Heikki Mustonen, Dr. Vector, Johannes Rojola, Maria Korva, Iloiset Pojat, KTROPR, Juho Tukkinen, NinjaBaka, Martijn Frazer, Olli Hellander, Rami Airola, Wrathrone. — [Wikipedia][wiki]
- **Dr. Vector** made the Early Access trailer music. — [YouTube description][yt-ea] [P]
- **Simo Kauppinen** is credited for the 2025 release trailer. — [YouTube description][yt-release] [P]
- **Procyon Products** worked with him to put a "Peräjärvi edition" of their Finnish ice-fishing game *ProPilkki* inside the in-game computer (15.11.2019). — [Steam news][sn-191115] [P]
- Patch notes thank outside contributors by first name: "Arto" for clutch wear simulation ([9.5.2019][sn-190509]) and "Fredrik" for a held-object velocity fix ([15.11.2019][sn-191115]). [P]
- **Testers:** Build 154 went to testers on 24.11.2014 ([official site][site]). The EA FAQ says the game had been "extensively tested in closed group" ([2019 store snapshot][wb2019]). [P]
- **Voice acting:** Teimo the shopkeeper got voice acting in Build 175 (16.1.2016). The repair-shop owner (Fleetari), the player avatar and "drunken speech" followed on 14.10.2016. — [changelog][changelog] [P]. The store lists Finnish as "full audio". — [store][store] [P]. *Voice actors are not named in any source I could open (see Gaps).*
- **Sound:** sound libraries, including Yle's (the Finnish broadcaster's) free sound archive. — [Muropaketti interview][muro-int] [S]
- A 2017 Steam thread relays an older Finnish interview on retrolordi.com: the spouse makes graphics, items and house interiors, and friends were to help with music. — [Steam forum][devthread] [C]

**Online identities and channels**
- Steam developer account "Toplessgun" (posts most news from Nov 2016; earlier and later posts are signed "Amistech Games"). — [api][api] [P]
- YouTube "RoyalJohnLove" (@Petrooli); Twitter/X @mysummercargame; Facebook /mysummercar; Steam group (launched 12.2.2015). — [YouTube][yt-1]; [official site][site] [P]. Wikipedia cites the Twitter account from 6 Dec 2013. — [Wikipedia][wiki]. *(The X link now in the 2013 video descriptions was evidently edited in later, so it does not date the account.)*
- Twitch channel "jouhiraketi". — [Wikipedia external links][wiki]

### Inferences
- The "Toplessgun" handle very likely comes from his 2010 *Topless Gun* (a *Top Gun* parody) comedy-film project.
- Since Amistech is a sole proprietorship, business profits are taxed as his personal income. That is why Finnish tax-data stories about him (Section 6) work as a revenue proxy.
- The Employer Register entry and the "1–4 employees" class suggest at least one paid person beyond Johannes, possibly Kaarina. This is not confirmed.
- His background (physics modding, text-editing car models, sims like NASCAR/rFactor) explains why MSC's depth went into mechanical simulation rather than graphics or a story.

### Gaps
- Names of voice actors (Teimo, Fleetari, the uncle, etc.), which radio songs each musician made, and tester names: not found in accessible sources.
- Which "previous game company" or friends' project taught him Unity: not named anywhere I could open.
- His music projects (a low-quality search summary mentioned names such as "Marjatta", "Meat From Boers" and "Lennetään avaruustanssiin") and Philips CD-i documentary videos: not verified.
- IMDb lists a 2025 credit "Paulin kesäautokisa" [snippet]. What it is was not verified (IMDb blocked fetching).

---

## 2. Origin story: the idea, prototypes, teaser videos, Greenlight and inspirations

### Takeaway
The game began (probably 2012–13; the exact start is undocumented) as a **car-assembly physics prototype** made by a car-sim modder who was tired of games skipping the work before driving. A dirt road, beer and Finnish countryside life were layered on top. The first public video appeared on 21 Jul 2013. Ten numbered dev videos (2013–2014) built a niche audience. A 51-minute narrated video on 11 Apr 2015 went viral (now 1.42M views) and drew Kotaku and Boing Boing coverage within a week. Steam Greenlight passed in about a week in Aug 2016, and Early Access followed on 24 Oct 2016.

### Cited Findings

**Why he made it**
- He felt most car games skip the work that comes before driving. He wanted a game that reflects real cars' problems, such as repairs and maintenance, and said (Finnish) "Väsyin odottamaan, joten päätin itse ryhtyä hommiin" ("I got tired of waiting, so I got to work myself"). — [Pelit, 16.6.2015][pelit] [S]
- The trigger: buying a DVD of *Autovaras*, a 1991 Yle TV2 series he loved as a child, at the Anttila department store. A scene where boys steal beer and sausages through a kiosk window made him think it would make a fun game. Combined with ~25 years of car-game background, the idea came together. — [Muropaketti interview][muro-int] [S]
- **The first prototype was the car-assembly system.** Once it worked he added a dirt road and beer, then a summer car to assemble. There was no original design plan. Drinking, countryside and car tuning were central from the start. — [Muropaketti interview][muro-int] [S]
- Working alone meant he could only build **one** car properly, and the theme grew from that constraint. He chose rural Finland partly to showcase Finnish culture. He says the game started as an experiment, "even a joke". — [RAVSim][ravsim] [S/P]
- He said he "waited for many, many years" for such a game and nobody made it. — [Inverse][inverse] [S]

**Stated inspirations**
- *Surgeon Simulator* (studied closely, for its difficulty and doing everything by hand with the mouse), *Gone Home*, *Street Rod*, and 1990s Finnish homebrew games ("Suomipelit"). — [Pelit][pelit] [S]; [RAVSim][ravsim]
- His pitch in the 21 Jul 2013 video description reads: "Street Rod meets Surgeon Simulator meets Puzzle meets Suomipelit". The game would cover nearly all parts of the car (main bearings, pistons, spark plugs…), run on an accurate engine simulation, and support Logitech G25/G27 wheels. The goal was to get the car running in time to reach the liquor store, "get wasted and crash the car". — [YouTube (1)][yt-1] [P]

**Real-world references**
- The Satsuma is based on the **Datsun 100A**, unlicensed. He chose it from childhood memories but never owned one. He claims it is the first detailed digital 100A in any game, modelled from the official repair manual and photos because no model existed online. The manual also sets the order of repair tasks and the common faults. — [Pelit][pelit] [S]. Wikipedia names the car "Satsuma AMP". — [Wikipedia][wiki]
- Setting: summer 1995 around the fictional lake Peräjärvi, in "Alivieska". — [Wikipedia][wiki]. A 2016 review places the village in Pohjanmaa (Ostrobothnia), in the municipality of Alivieska. — [Muropaketti review][muro-rev] [S]
- Peräjärvi is not based on any real parish; it mixes Finnish landscape features. Teimo's shop is partly modelled on the facade of "Sepon kauppa" in Yttilä village, Satakunta, which closed in 2013 along with its post office. — [Respawn.fi, 23.6.2017][respawn-2017] [S, developer quoted]
- The house layout comes from a real Etuovi.com property listing's floor plan. — [Muropaketti interview][muro-int] [S]

**Dev-video timeline on the developer's channel (views as of 20 Dec 2026)** — all [P]

| Date | Video | Views | Notes |
|---|---|---|---|
| 21 Jul 2013 | [(1) My Summer Car – WIP][yt-1] | 253,807 | 3 min 46 s. Concept pitch (see above) |
| 4 Aug 2013 | [(2) Suspension rigging test][yt-2] | 64,076 | He explains even unseen parts are simulated: "TRUE CAR SIMULATOR" |
| 12 Oct 2013 | (3) Assembling tires, driving and crashing | 112,288 | [RSS][yt-rss] |
| 27 Nov 2013 | (4) Photography | 82,947 | [RSS][yt-rss] |
| 4 Dec 2013 | (5) Assembling front end and driving | 55,514 | [RSS][yt-rss] |
| 27 Jan 2014 | (6) Body panels and country road | 47,076 | [RSS][yt-rss] |
| 9 May 2014 | (7) Lets remove the engine! | 28,670 | [RSS][yt-rss] |
| 11 Jun 2014 | (8) Dashboard, crash, tractor! | 111,965 | [RSS][yt-rss] |
| 3 Oct 2014 | (9) Tuning the engine by ear | 129,146 | [RSS][yt-rss] |
| 29 Nov 2014 | (10) Motor Minimum! and "60fps full HD test" | 86,682 / 195,869 | [RSS][yt-rss] |
| **11 Apr 2015** | [**(11) My Summer Car: What is it all about!**][yt-11] | **1,419,140** | **51 min (3,065 s)** of him playing and narrating. This is the viral video |
| 2 Aug 2016 | [Greenlight Trailer][yt-gl] | 942,175 | Same day as the Greenlight submission |
| 23 Oct 2016 | [Early Access Gameplay Trailer][yt-ea] | 950,904 | Music by Dr. Vector |
| 25 Dec 2020 | [Amistech Games Holiday Special][yt-holiday] | 459,113 | 72 s, described as "Very much work in progress!" |
| 8 Jan 2025 | [Release Trailer][yt-release] | 484,642 | 1.0 launch. Credits: Simo Kauppinen |
| 28 Nov 2025 | MY WINTER CAR – Cinematic Trailer | 118,834 | [RSS][yt-rss] |

- Wikipedia dates closed development and beta testing from **December 2013** (via the Twitter account). — [Wikipedia][wiki]. The YouTube uploads show public work from **July 2013**. — [YouTube (1)][yt-1] [P]
- The public changelog starts at **Build 138 (6.7.2014)**, so about 137 earlier internal builds exist with no public notes. — [changelog][changelog] [P]

**The 2015 breakout**
- In mid-April 2015 a video showing driving and beer-drinking got wide Finnish media attention. He said the popularity surprised him and that viewers missed the repair work because the video focused on driving. — [Pelit][pelit] [S]
- He said the video was only meant to explain the game to his existing followers. Its reach was summed up as "jotain tapahtui" ("something happened"). At that point there was no playable version and no release date. — [Muropaketti, 14.4.2015][muro-1504a] [S]
- Within days, **Kotaku** (Nathan Grayson, "A Car Game So Realistic That It Has Permadeath") and **Boing Boing** (Leigh Alexander) covered it. — [Muropaketti, 17.4.2015][muro-1504b] [S]
- He had about 100 YouTube followers before an interim video with voice-over went viral. — [Muropaketti interview][muro-int] [S]. *(The translated summary dates that video "summer 2015"; the viral narrated video on his channel is dated 11 Apr 2015, so this is probably the same video.)*

**2015 release and pricing plans (never carried out as described)**
- The plan was to sell first on itch.io, at a price **randomised with each update between €1 and €20**, to pressure himself to update quickly while the price was low. Greenlight was hoped for "this year" (2015), with no promises. — [Pelit][pelit] [S]
- Features planned in 2015 that later shipped: firewood for the drunk neighbour, kilju (home-brew) for sale, renting the neighbour's tractor/van, gravel/forest races against AI, drag racing at the local airfield, police catching drunk or unregistered driving, and a strict car-inspection station. — [Pelit][pelit] [S]

**Steam Greenlight (2016)**
- 18.1.2016: official site moved to a new domain. **2.8.2016: submitted to Greenlight. 9.8.2016: "passed Greenlight after 6 days."** 19.8.2016: changelog back online. — [official site][site] [P]
- About 20,000 votes, 94% positive. He had expected the vote to take two weeks or a month; it took about one week. — [Muropaketti, 10.8.2016][muro-gl] [S]
- On 26 Aug 2016 he told RAVSim Greenlight was "doing surprisingly well"; an editor's note adds it was then greenlit. Initial release was "on the horizon". — [RAVSim][ravsim] [S]

### Inferences
- The project went from public prototype (Jul 2013) to Early Access (Oct 2016) in ~3.3 years. Including undocumented builds 1–137, it likely started around 2012–2013.
- The audience was built with **long, raw, narrated dev videos**, not trailers. The 51-minute "What is it all about!" video still has more views than any trailer.
- The "one car only" constraint created the game's identity: depth on a single vehicle, with the life-sim as cheap content around it.

### Gaps
- Exact start date of the first prototype (pre-July 2013), and builds 1–137: no public record found.
- Whether the itch.io random-price sale ever went live: no evidence it did. The official site's 2015 news shows no sales.
- Real-world models for the other vehicles (van, truck, tractor, muscle car, moped): not verified in primary sources. Left to researcher #3.

---

## 3. Full timeline: builds 138–181 → Early Access (2016) → 1.0 (2024/25) → latest patch (2025)

### Takeaway
Development ran in four phases:
1. **Public pre-release builds 138–181 (Jul 2014–Oct 2016).** Weekly to monthly. Assembly systems first, then the world, vehicles, survival, death and permadeath.
2. **Early Access (24 Oct 2016–30 Dec 2024).** Large themed updates every 1–3 months in 2016–2019, then one 99-item mega-update (29 May 2020), then small changelog-only patches in 2021–2023 while work moved to My Winter Car.
3. **Exit from Early Access** (patch 30/31 Dec 2024; store date 8 Jan 2025), with "no major feature changes" promised afterwards.
4. **Maintenance patches** (Jan 2025, Sep 2025).

The developer promised EA would last "a year"; it lasted about **8 years 2.5 months**.

### Cited Findings

**A. Selected pre-release milestones (official changelog)** — all from [changelog][changelog] [P]

| Build / date | Headline content |
|---|---|
| 138 – 6.7.2014 | Cooling, brake lining and master cylinder assemblies. Known issues included "engine vs. car collision issues (it might not be possible to solve this)" and player/items falling through the terrain |
| 142–145 – Aug–Sep 2014 | Engine cooling, brake-loss, oil, coolant and brake-fluid simulation. All mechanical simulation now runs even when the player is outside the car |
| 146 – 24.9.2014 | Valve adjustment; **first test version of the tractor** |
| 151 – 11.11.2014 | New player controller; tree collisions; F3 toggles bloom/AA "until Unity Pro trial runs out" |
| 154 – 24.11.2014 | Spray painting of assembled panels. Released to testers (official site) |
| 155–157 – Nov–Dec 2014 | F2 renderer quality (Best/Good/"Shitty"); fueling; brake/clutch lines; dashboard and gear linkage; **first drivable pick-up van**; respawn of parts that fall through the terrain |
| 158 – 17.1.2015 | Tuning-parts ordering; store and bar building |
| 159 – 2.3.2015 | All bolts need the correct spanner size; drunk mode; middle-finger gesture |
| **160 – 11.3.2015** | **"Project updated to new Unity 5 engine"** |
| 161–165 – Apr–May 2015 | Lights and turn signals; loose bolts let parts drop off; force feedback (experimental); save-file version check; gravel/grass/asphalt/swamp surfaces; airfield |
| 166–167 – Jul 2015 | IK solvers for suspension; player needs HUD (hunger etc.); sleep; urinating; store trips for beer and sausages; seat breakage can throw the player out |
| 168 – 12.8.2015 | Over-revving destroys the engine; ACC ignition; rain; credits |
| **170 – 12.9.2015** | **Rally event with online leaderboard**; drag strip with staging and timing; wood chopping for money |
| 171 – 6.10.2015 | Highway project begins; booze and passing out; buying gasoline; running |
| 173 – 22.12.2015 | **Bolting system overhauled**; settings menu; sledgehammer bodywork repair; **first road traffic** |
| 174 – 5.1.2016 | **All vehicle and player positions saved**; tractor trailer; slot machine; store hours 8–20 |
| **175 – 16.1.2016** | **"Player can now die"**; game-over screens; **Teimo voice acting**; any vehicle can tow any vehicle |
| 176 – 28.1.2016 | **Import your own .OGG songs into the radio**; car repair shop (at Loppe); **muscle car added** |
| 177–178 – Feb 2016 | Landfill re-spawn site; **boat and piers**; **sauna**; mirrors; pushing vehicles by hand |
| 179 – 21.3.2016 | English subtitles; moose crashes; giving lifts to a drunk NPC; carburettor dirt |
| 180 – 8.8.2016 | **Police**; **car inspection**; graveyard; rally trophies and prize money; detailed fuel-mixture simulation |
| **181 – 11.10.2016** | **Permadeath enabled**; saving via toilet bowls; Steam Achievements and Trading Cards; sewage/human-waste jobs; tractor front loader; car skinning via `/images` folder; first AI car on dirt roads |
| 11–23.10.2016 | 12 dated patches before the public launch (AI cars can kill the player; voice acting; rally entry fee; "Quit without saving"…) |

**B. Early Access and post-launch updates (Steam news unless noted)** — [P]

| Date | Headline content | Source |
|---|---|---|
| **24.10.2016** | **Early Access launch on Steam**, €14.99 | [store][store]; [Muropaketti review][muro-rev] |
| 26.10.2016 | "Thank you fans!" Reception "surpassing all our expectations" | [news][sn-161026] |
| 28.10.2016 | "Mortal" HUD tag for permadeath; **save encryption removed**; running added | [news][sn-161028] |
| 30.10 / 8.11 / 24.11 / 27.11.2016 | Vehicle re-spawner; night-TV; hitch-hiking; Amistech splash screen; **Fleetari odd jobs** (vandalism, junk cars); part collisions disabled once bolted tight | [news][sn-161030]; [news][sn-161108]; [news][sn-161124]; [changelog][changelog] |
| 19.12.2016 | Rally safety gear (cage, harness, bucket seat); first racing AI car; "death bump" fixed; brake-fluid leak | [news][sn-161219] |
| 5.2.2017 | **Cottage with wooden sauna**; railroad; sports ground; **bus travel**; sleeping in vehicles | [news][sn-170205] |
| 13.3.2017 | **Kilju brewing and selling**; intro sequence; rear-window sticker | [news][sn-170313] |
| 20.3.2017 | **Train** ("you cannot travel with it, but you can crash with it") | [news][sn-170320] |
| 17.4.2017 | **Moped**; camera (photos to Windows Pictures); more achievements incl. permadeath-only ones | [news][sn-170417] |
| 29.5.2017 | **Wear and failure simulation** (engine parts, gearbox; random starting condition); car fire; fire extinguisher; physics-step change for <40–50 fps | [news][sn-170529] |
| 20.6.2017 | Fleetari spare parts; theme music in menu; early release "because of the upcoming Summer Sale" | [news][sn-170620] |
| 31.7.2017 | Ratchet set; fireplaces; footsteps; police enforce 80 km/h for truck/van | [news][sn-170731] |
| 4.9.2017 | Fish grilling; shower; **stress**; **smoking**; racing carbs; **N2O**; engine-shake symptoms | [news][sn-170904] |
| 24.10.2017 (1st anniversary) | **Card game with money/car/house bets**; car and house keys (encrypted); **new drivable car**; battery simulation and charger; electricity bills; septic-waste rules | [news][sn-171024] |
| 5.12.2017 (Finland's 100th) | **Oil contamination** and dipstick; aero lift; seatbelts; **tire wear/puncture**; custom-song CD (max 15); house fire; drowning when drunk | [news][sn-171205] |
| 23.2.2018 | **Strawberry field**; **two-day rally**; racing flywheel; wasps (allergy); **Grandma**; kilju-guy story; camshaft alignment; bendable suspension | [news][sn-180223] |
| **30.4.2018** | **64-bit build** (32-bit kept as an option); electric wiring; amplifier; wearable spark plugs; death-screen statistics | [news][sn-180430] |
| 18.8.2018 | Fuel-oil pump; fuel price changes; fatigue no longer kills; grill system; moose meat; **Saturday dance and fist fights**; smoke detector; `meshsave.txt` note | [news][sn-180818] |
| 24.10.2018 (2nd anniversary) | Phone bills; **purchasable computer**; wristwatch; roll-down windows; weather saved | [news][sn-181024] |
| 23.12.2018 | Rain on windshields and wipers; teletext (weather on p.188); "we will come out of EA" during 2019 | [news][sn-181223] |
| **9.5.2019** | **Van and truck now owned by the Uncle** (unlocked by progress); **game ending and story**; player weight (79 kg start); clutch wear; Teimo advert job | [news][sn-190509] |
| 20.8.2019 | Bus timetables; AI rally cars; 4th hidden junk car; GT trim; rally timing becomes FPS-based | [news][sn-190820] |
| 15.11.2019 | **Helmet** (rally requirement); **lottery**; **ProPilkki** on the computer; digging bar | [news][sn-191115] |
| 23.12.2019 | **Drag racing vs AI**; **dynamometer**; Ferndale line-lock | [news][sn-191223] |
| **29.5.2020** | **Mega-update (99 items)**: rally split into Junior/Amateur Cup; **farm jobs** (haybales, combine harvester); periodic re-inspection; crime and jail-sentence system; videopoker. Called "one of the last major Changelogs". **First mention of the "snowy sequel, My Winter Car"** | [news][sn-200529]; [changelog][changelog] |
| 1.4 / 24.4.2021 | Prison tattoos; arrest warrant; Steamworks.NET wrapper updated; Grandma church rides | [news][sn-210401]; [news][sn-210424] |
| Jul–Nov 2021 | Changelog-only patches: drowning; tow rope snapping; **fuse table**; batteries for flashlight/radio; fridge food storage; car fires can kill | [changelog][changelog] |
| **10.1.2022** | **Converted to DX11** ("DX9 version… if there is a need") | [news][sn-220110] |
| 2022–2023 | Changelog-only: fluid-level checks; **Summer Theatre** (3.8.2022); LODs (6.12.2022); pedal deadzone fix (22.2.2023); NPCs report illegal waste dumps; **passengers can die** (3.12.2023) | [changelog][changelog] |
| **30.12.2024** (v.241230-01; changelog lists v.241231-01 / 31.12.2024) | 17 fixes and additions (rally "flying start" penalty, cousin voice lines…). **"Transitioning away from Early Access… expect no major feature changes any more."** Promotes My Winter Car | [news][sn-241230]; [changelog][changelog] |
| **8.1.2025** | Store "Release Date"; release trailer; 18% launch discount until 15.1.2025 | [store][store]; [yt-release][yt-release]; [PCGamesN][pcgamesn] |
| 20.1.2025 | Patch v.250120-01: waste-well, lottery, granny and odometer fixes | [news][sn-250120] |
| **8.9.2025** | v.250908-01: **windshield tax sticker required**; store prices **inflate until you deliver enough adverts**; Dance-hall fighter pulls a knife; electric shock when wiring with the battery connected; funeral candles at crash sites | [news][sn-250908] |
| **21.9.2025** | "Minor bug fixes" (hot-wiring, AI boat waypoints, fish-trap logic). **Latest MSC post in the Steam news feed as of 20 Dec 2026** | [news][sn-250921] |

**C. Early Access promises vs reality**
- The EA FAQ (as archived Feb 2019) said: EA "could take anything from few months to year… That should all happen in a year". The full version would add smaller supportive features plus a proper beginning and end ("story"); "Game is like bread dough, where some salt needs to be added." — [store snapshot 2019][wb2019] [P]
- On the 1st anniversary: "we are still not out of Early Access… hopefully finish this game some day". — [news 24.10.2017][sn-171024] [P]
- Dec 2018: EA had lasted longer than expected because of unplanned content, and he expected to leave EA during 2019. — [news 23.12.2018][sn-181223] [P]
- In Dec 2016 he already worried about how to exit EA. He planned to finish everything he wanted, then move on. — [Muropaketti interview][muro-int] [S]
- The official site's news log says "31.12.2024 Game leaving Steam Early Access". — [official site][site] [P]

**D. Release cadence (counted from the sources)**
- The official changelog has **44 numbered builds** (138–181: 20 in 2014, 16 in 2015, 8 in 2016) and **62 dated patches** (11.10.2016–31.12.2024). The 29.05.2020 entry is the largest at 99 items. — [changelog][changelog] [P]
- The Steam news feed has **36 developer posts**: 7 in 2016, 10 in 2017, 5 in 2018, 4 in 2019, 1 in 2020, 4 in 2021, 1 in 2022, 0 in 2023, 1 in 2024 and 3 in 2025. — [api][api] [P]
- The 2020 post says changes would appear first in an **Experimental Test Branch**. — [news 29.05.2020][sn-200529] [P]

**E. Platforms and ports**
- Windows only. Minimum spec today: 64-bit Windows 7/8/10, GTX 960, 6 GB RAM, "DirectX 9.0", 1 GB disk. Recommended: GTX 1070, 8 GB RAM. — [store][store] [P]. At EA launch the minimum RAM was 4 GB. — [Muropaketti review][muro-rev] [S]
- 64-bit since 30.4.2018 ([news][sn-180430]); DX11 since 10.1.2022 ([news][sn-220110]). [P]
- The official site says "PC-only game". — [official site][site] [P]
- Valve's compatibility API rates MSC **"Playable"** on Steam Deck (category 2). Notes: text input does not open the on-screen keyboard automatically, and external controllers are not supported as primary input; default controls, legibility and performance pass. The same API gives "Playable" for SteamOS and Valve's Steam Machine. — [Valve Deck API][deckapi] [P]
- Languages: English (interface and subtitles), Finnish (full audio). — [store][store] [P]

**F. Sequel milestones (detail belongs to researcher #7)**
- 29.5.2020: "work has already been started with snowy sequel, My Winter Car". — [news][sn-200529] [P]
- 25.12.2020: "Amistech Games Holiday Special" WIP video. — [YouTube][yt-holiday] [P]
- 18.2.2022: logo plus a cryptic "8.04" clock image on Steam set off release-date speculation. — [Respawn.fi][respawn-2022] [S]
- Aug 2025: Twitch Q&A over an hour long. MWC will be at least as hard as MSC, with more than one buildable car. — [Respawn.fi, 16.8.2025][respawn-2025] [S]
- 28.11.2025: MWC store page and cinematic trailer. 29.12.2025: MWC Early Access. — [Wikipedia][wiki]; [YouTube RSS][yt-rss]
- MSC + MWC Steam bundle: €20.08 (33% off €29.98). — [store][store] [P]

### Inferences
- The development rhythm was "big themed update every 1–3 months" for four years. After 2020 effort clearly shifted to MWC, with only small maintenance patches, many never announced on Steam.
- Nearly every system that defines MSC today (jobs, jail, the uncle progression and ending, inspection, wear) was added **during** Early Access. The EA version was a sandbox; structure came later.
- "Finished" was not a feature milestone. The 1.0 patch was a 17-item fix list, and the label mainly marked the end of major development before the sequel.

### Gaps
- SteamDB build/depot history (silent builds without news posts) could not be accessed. Small Steam-only builds may be missing.
- No MSC update after 21 Sep 2025 was found in the Steam news feed. If the developer pushed silent patches in 2026, I could not see them.
- The official changelog stops at the 2024 entry and does not list the 2025 patches.

---

## 4. Technology: engine, PlayMaker, physics, tools, saving and technical debt

### Takeaway
MSC runs on **Unity 5.0.0f4**, an early-2015 engine build. The developer confirmed it in 2017, and according to the modding community the game has never moved off it. It was rebuilt as 64-bit (2018) and switched to DX11 (2022). The gameplay logic is built mostly in **PlayMaker** visual-scripting FSMs rather than C#. The vehicle physics sit on Unity's PhysX through a **car-physics plugin the developer modified**; modders identify it as UnityCar. Saving uses text files in `AppData\LocalLow\Amistech\My Summer Car`, which the community identifies as the Easy Save 2 format. Many patch notes show long-running fights with physics stability, falling through the ground, save/load state and frame-rate-dependent behaviour.

### Cited Findings

**Engine and versions**
- Nov 2014: a temporary bloom/AA toggle existed "until Unity Pro trial runs out", which places early development on a pre-5 Unity with a Pro trial. **Build 160 (11.3.2015): "Project updated to new Unity 5 engine."** — [changelog][changelog] [P]
- On 31 Aug 2017 the developer, replying as "Toplessgun [developer]" to a modder's question, confirmed the exact version: **"5.0.0f4"**. The modder had noted managed DLLs dated 29 Oct 2016. — [Steam forum][unityver] [P]
- The MSCLoader wiki (current) says asset bundles must be built with **Unity 5.0.0f4 (32- or 64-bit)**, "currently used in game"; "Other newer versions will NOT work". It also describes a licensing workaround via Unity 5.6.7f1. — [MSCLoader wiki][mscl-ab] [C]
- The MSC multiplayer-mod repo (MSCMP) also tells contributors to install Unity 5.0.0f4. — [GitHub MSCMP][mscmp] [C, snippet]
- 64-bit since 30.4.2018, for "better memory usage", with 32-bit available via Steam betas. — [news][sn-180430] [P]
- DX11 since 10.1.2022, "might increase performance on some systems". — [news][sn-220110] [P]
- Other technical items named in patch notes: a **Steamworks.NET** wrapper (updated 1.4.2021, [news][sn-210401]); a **ForceFeedbackPlugin** (crash fix 29.5.2017, [news][sn-170529]); Steam Achievements and Trading Cards (Build 181, [changelog][changelog]). [P]

**PlayMaker (visual scripting / finite-state machines)**
- He uses Unity with the **PlayMaker** plugin, which turns coding into a node-based system and allows fast iteration. — [Muropaketti interview][muro-int] [S, developer's own account]
- Modders describe the logic as living in PlayMaker **FSMs** (variables, events, states, actions) instead of C# scripts, so decompiling the DLL with dnSpy does not show the game logic. Systems such as the uncle, Fleetari, Jouko, Suski, Grandma, the phone, police and jobs are FSM-driven. — [Steam guide "How My Summer Car Works" by Cedminer66, 19.1.2025, updated 17.10.2025][guide] [C] *(the page now carries a Steam "removed" notice but its text was readable)*
- Example from that guide: the Uncle's "States" FSM has a "Wait things" state. It checks installed Satsuma parts through bool actions, then waits 5 s before firing "FINISHED". Some FSMs are parented to LOD objects, so they deactivate far from the player. Fleetari's timer pauses within ~100 m of the shop. — [guide][guide] [C]
- The same guide calls the hierarchy "disorganised" and "a big pile of spaghetti". Teleport and time-skip mods are said to break state machines. — [guide][guide] [C]
- Scale indicator: the MSCLoader wiki lists about **192 PlayMaker global variables** (about 69 float, 40 bool, 34 GameObject, 23 string, 14 int, 5 Vector3, 5 Object, 2 Material) and **84 global events** (e.g. DEATH, SAVEGAME, ASSEMBLE, PURCHASE). The list was updated 30.12.2024. — [MSCLoader wiki][mscl-globals] [C] *(counts tallied from the wiki list; treat as approximate)*
- MSCLoader exposes helpers such as `PlayMakerExtensions.FsmInject` and `GetPlayMaker`. The wiki keeps separate "All known PlayMaker variables and events" pages for MSC and MWC. — [MSCLoader wiki index][mscl-wiki] [C]

**Vehicle physics and the car model**
- He found a car-physics plugin and modified it as the basis of development. — [RAVSim][ravsim] [S/P]
- The official site lists a **Pacejka tire model**, H-shifter and clutch, and a flight-sim-style dashboard. Quoted speeds: top speed 165 km/h downhill, trouble from ~80 km/h, ~200 km/h when tuned. — [official site][site] [P]
- Community identification: the physics system is **UnityCar**, said to be "UnityCar Pro 2.2 and standard Unity physics (PhysX)". Each car has a "Drivetrain" object acting as the car controller, with an `autoClutch` flag. — [fan wiki "Racing flywheel"][fw-flywheel] [C, snippet]; [Steam forum][unitycarthread] [C, unsupported claim]; [guide][guide] [C]
- Scope he described in 2016: fluids, per-cylinder combustion, cooling, exhaust, electrics, drivetrain and brakes. The main car is about **70% of the game's mechanics**, with "hundreds of parts" and "several hundred" bolts. Other vehicles are drivable but not mechanically simulated in detail. The driving model is "solid" but not top-sim level; his strength is mechanical realism. — [RAVSim][ravsim] [S/P]
- Design limits he named in 2015: washers and gaskets were left out so parts can be physical objects, with the spark plug at the limit. **Over-tightening is not modelled** because the engine cannot easily simulate delayed damage. The car is so detailed the engine might not cope with a second one, so multiplayer would likely be dropped. — [Pelit][pelit] [S]
- The store page advertises assembly "from over 100 parts". — [store][store] [P]

**How part attachment works (from patch notes and modders)**
- Patch-note evidence [P]:
  - The bolting system was overhauled in Build 173 (22.12.2015).
  - Loose bolts let parts drop off (Build 162).
  - Each bolt needs the right spanner size (Build 159).
  - Bolt states are saved when a part is removed (Build 157).
  - "Some car part collisions are now disabled after they are bolted tight", as a physics optimisation (24.11.2016).
  - Bolts that should not be reachable through other parts were masked out (9.5.2019).
  - Plug wires were re-parented to the car body instead of the engine (29.5.2020).
  - Heavy impacts can loosen a random bolt (29.5.2020).
  - IK solvers drive the suspension parts (Build 166).
  
  — [changelog][changelog]; [news][sn-161124]; [news][sn-190509]; [news][sn-200529]
- Modder description [C]: every attachment point has a small box or sphere trigger, and a part attaches only when both its position and rotation match. The guide also lists FSM thresholds, e.g. a collision force ≥33,600 (32,000 rear) can break lights, loosen bolts or puncture tires; ≥85,000 (65,000 rear) detaches a wheel; the engine self-destructs at up to 10,500 rpm. — [guide][guide]

**Saving**
- Single-file style saves at fixed save points: toilet bowls at home, store, repair shop and landfill from Build 181, later partly outhouses (13.10.2016). — [changelog][changelog] [P]
- A save-file version check existed from Build 163 (8.5.2015). — [changelog][changelog] [P]
- Save encryption was removed on 28.10.2016 to help with save/load issues. — [news][sn-161028] [P]
- Keys use encryption; players were warned not to save-edit them (24.10.2017). — [news][sn-171024] [P]
- Body-deformation data is saved separately: after a Satsuma model change, players were told to delete `meshsave.txt` (18.8.2018). — [news][sn-180818] [P]
- In Mortal (permadeath) mode the save is deleted at the exact moment of death (29.5.2020). — [news][sn-200529] [P]
- Save location (Windows): `C:\Users\<name>\AppData\LocalLow\Amistech\My Summer Car\`. The main file is `defaultES2File.txt`, described as Unity **Easy Save 2** format. Under Proton the path sits inside `steamapps/compatdata/516750/…`. Editing the file in a text editor can corrupt it. — [MWC fan wiki "Importing your MSC Save"][fw-import] [C, snippet]; [Steam discussions][savethread] [C, snippet]

**Content pipeline and audio**
- Tools: "basic Blender and Photoshop" for graphics; sound libraries including Yle's free archive. — [Muropaketti interview][muro-int] [S]
- Engine audio is sample-based: the Satsuma sample was pitched up "to make it sound like it is revving higher" (24.10.2017). Missing sound effects were still being added in 2018–2021. — [news][sn-171024]; [news][sn-181223]; [news][sn-210401] [P]
- Player-facing modding hooks the developer built in:
  - OGG radio import (Build 176; moved to the main menu 24.11.2016).
  - Custom-song CDs (max 15 songs, 5.12.2017; two more CDs 20.8.2019).
  - Car skinning via templates in `/images` (Build 181).
  - Moped re-texture template (30.4.2018).
  - Your own picture on the driver's licence (Build 176).
  
  — [changelog][changelog]; [news][sn-171205]; [news][sn-180430] [P]
- The store page discloses **AI-generated paintings** in the main house. — [store][store] [P]

**Technical debt the developer acknowledged (patch-note evidence)** — [P]
- "Engine vs. car collision issues (It might not be possible to solve this)" (known-issues list, Build 138). — [changelog][changelog]
- Recurring workarounds for objects falling through the terrain: respawn to the grease pit (Build 157), landfill respawn site and "safe zones" (Build 177), vehicle respawner (30.10.2016). — [changelog][changelog]; [news][sn-161030]
- Physics-step calculation changed to improve accuracy below 40–50 fps (29.5.2017). Rally timing changed to FPS-based "so slower computers will get improved Rally stage times" (20.8.2019). — [news][sn-170529]; [news][sn-190820]
- A memory leak in Satsuma wheels when a game was saved with the car upside down (29.5.2017). — [news][sn-170529]
- A steering-wheel bolt was wired to the distributor: "don't ask :D" (17.4.2017). — [news][sn-170417]
- "Possible fix… can't be confirmed as I can't reproduce the original issue" (26.10.2016). — [changelog][changelog]
- Roll-down windows on every vehicle except passenger sides, "for performance economic reasons" (24.10.2018). — [news][sn-181024]
- Boat trail disabled for FPS drops (Build 179). Tree collisions flagged as an FPS risk (Build 151). LODs added only in Dec 2022. — [changelog][changelog]
- The developer console was removed from players on 26.10.2016 because commands "can cause serious issues". — [changelog][changelog]

### Inferences
- **Never upgrading Unity** (5.0.0f4 for 10 years) was most likely a deliberate trade-off. PlayMaker FSMs, the modified physics plugin and the save format would all have to survive an engine migration, and the developer only took low-risk player-setting changes (64-bit, DX11).
- PlayMaker gave a solo developer very fast iteration and made odd, specific behaviours cheap to build (NPC phone calls, timers, "if X installed then Y"). The cost was hard-to-debug state bugs around save/load and time skips, which fill the patch notes.
- Disabling collisions for tightly bolted parts and keeping a single detailed car show the main performance strategy: keep the number of free rigidbodies low.

### Gaps
- No developer statement names the car-physics plugin. "UnityCar Pro 2.2" is a community attribution.
- The exact number of FSMs, states and lines of C# in `Assembly-CSharp.dll` was not found.
- Easy Save 2 is a community attribution (consistent with the file name); no developer confirmation found.
- Which other Asset Store packages were used (water, sky, IK) is not documented in accessible sources.
- MWC's engine version was not verified. The MSCLoader template is described only as working for "MSC/MWC".

---

## 5. Development process, communication and stated philosophy

### Takeaway
Work was solo or duo, hobby-paced and test-group-driven, with no fixed schedules. Communication ran through terse, joke-laden bullet-list patch notes on Steam and a 1990s-style website with a full changelog, plus raw dev videos and Twitch streams. The developer kept to a small set of firm stances: harsh difficulty and permadeath; PC-only; no official multiplayer or modding SDK (player-facing customisation only); no price increase; and from 2020, a sequel instead of endless MSC updates.

### Cited Findings

**Workflow and pace**
- No fixed schedules ("when this works, it works"). He takes testers' ideas and adds the ones that excite him. — [Muropaketti interview][muro-int] [S]
- In 2015 MSC was a side project alongside other work. — [Pelit][pelit] [S]
- The game's popularity made him consider it might provide "a small livelihood", but he did not change his working style. — [Muropaketti interview][muro-int] [S]
- **Burnout:** joy at the popularity was followed by severe burnout and depression. The hobby had become a mass phenomenon, and although he had promised nothing, he felt pressure. The month after launch was "a blur". — [Muropaketti interview][muro-int] [S]
- After the 2015 virality he withdrew from media attention and closed his email. He has said he made the game for himself, not for players. — [Muropaketti review][muro-rev] [S]
- Closed tester group from at least Nov 2014 (Build 154 to testers). — [official site][site] [P]

**Communication channels**
- Steam news: 36 posts in 2016–2025, mostly raw bullet lists with jokes such as "Adjusted targeting of piss". RPS ran a "Have You Played" piece (25.1.2018) largely about how good the patch notes are. — [api][api] [P]; [RPS via Steam feed][rps-hyp] [S]
- Official site: deliberately 1990s / GeoCities-style. It includes GIF buttons, an embedded Network54 forum, a full development changelog, and a "PLANS, BUT NOT PROMISED!" section. — [official site][site] [P]; Inverse also noted the GeoCities styling. — [Inverse][inverse]
- YouTube dev videos (2013–2015), Twitter @mysummercargame, a Steam group and Facebook. — [official site][site] [P]
- Twitch streams, including an hour-plus MWC Q&A in Aug 2025. — [Respawn.fi][respawn-2025] [S]
- He occasionally answers technical questions on the Steam forums (e.g. the Unity version). — [Steam forum][unityver] [P]

**Stances, with dates**

| Topic | Stated position | Source |
|---|---|---|
| Difficulty | Building should be hard and painstaking so success feels earned (2016). The game stays harsh with no softening, though bugs get fixed (Dec 2016). MWC "at least as hard" (2025). | [Inverse][inverse]; [Muropaketti int.][muro-int]; [Respawn 2025][respawn-2025] |
| Permadeath | Part of the concept from the start, to create fear and real loss. He weighed making it optional because an option would "lessen the idea" (Aug 2016). It shipped as a menu choice: non-permadeath deaths respawn you at the graveyard. | [RAVSim][ravsim]; [changelog Build 181][changelog] |
| Community ideas | The community can suggest ideas and fixes. The focus is on ideas that support the core idea and are practical to develop. | [store EA FAQ 2019][wb2019] |
| Bugs | Promises quick fixes after each big update ("expect us to roll out any quick fixes necessary"). The official site lists "physics bugs" among the features, tongue-in-cheek. | [news 17.4.2017][sn-170417]; [official site][site] |
| Modding | 2016: no official modding support. Texture modding (paint, posters) planned as an option. He built OGG radio and CD import, skin templates and a licence photo, but no mod API. Save-editing keys was explicitly discouraged. | [RAVSim][ravsim]; [changelog][changelog]; [news 24.10.2017][sn-171024] |
| Multiplayer | 2015: likely dropped because the car is too detailed for the engine to run two. 2016: will not be included. | [Pelit][pelit]; [RAVSim][ravsim] |
| Platforms / consoles | "PC-only game". No console statements found. | [official site][site] |
| Price | "No price increase after Early Access". A one-week launch sale and at most one sale during EA, none in 2016. | [store EA FAQ 2019][wb2019] |
| Early Access length | "should all happen in a year" (2016). Took ~8 years. | [store EA FAQ 2019][wb2019]; [news 30.12.2024][sn-241230] |
| Expansions | DLC or expansions possible later, but the base game must stand alone (2016). No MSC DLC was ever released. | [RAVSim][ravsim]; [store][store] |
| Sequel / future | Dec 2016: would like to make at least one more game. 2020: work started on My Winter Car. 2024: MSC gets only "important patches", "no major feature changes", while MWC is "under active development". | [Muropaketti int.][muro-int]; [news 29.5.2020][sn-200529]; [news 30.12.2024][sn-241230] |

### Inferences
- The patch notes double as marketing and community culture. Their deadpan humour was itself covered by the press (RPS).
- The developer avoided promises (no roadmap published, "plans, but not promised"). That probably protected a solo dev who reported burnout after the first wave of fame.
- Player-facing customisation (music, skins, photos) was supported, but systemic modding was left to the community (MSCLoader) with neither support nor blocking. This is inferred from the absence of any anti-mod statement in the sources I read.

### Gaps
- No primary statement on consoles beyond "PC-only" was found (search budget exhausted).
- No primary statement on the MSCLoader / MSCMP community mods was found. Researcher #6 may have it.
- Whether the "one launch sale plus at most one EA sale" pledge held is unknown. SteamDB price history was not accessible.

---

## 6. Business: price, sales, revenue, reviews, players, awards and press

### Takeaway
MSC sold at a flat **€14.99 / $14.99 from Early Access launch (Oct 2016) to today**, with occasional discounts. Hard numbers are rare. About 130–140k copies were sold in the first two months (developer's unofficial figure), and the developer's 2016 taxable income was over €580k after just two months on sale. Third-party estimates for Dec 2026 cluster around **2.4–2.5M Steam units and ~$22–29M gross**, with outliers much higher. Reviews grew from ~77k (Jan 2025) to ~111–119k (Dec 2026) at ~94–95% positive. The concurrent-player record was set in Jan 2026, when the sequel launched.

### Cited Findings

**Price history**
- Pre-release idea (2015): itch.io at a random €1–20 price per update (not carried out as far as found). — [Pelit][pelit] [S]
- EA launch price **€14.99** (24.10.2016). — [Muropaketti review][muro-rev] [S]
- **$14.99** in Feb 2019. — [store snapshot][wb2019] [P]
- $14.99 now (initial price 1499 cents, no discount, Dec 2026). — [SteamSpy][steamspy]
- €14.99 now. — [store][store] [P]
- 1.0 launch discount: 18% off, to **$12.29 / £9.01**, until 15 Jan 2025. — [PCGamesN, 9.1.2025][pcgamesn] [S]; [Notebookcheck, 13.1.2025][notebookcheck] [S]
- Lowest recorded price: **$9.44 (−37%) on 26 Jun 2025**. — [SteamDB][steamdb] [snippet]
- Bundle with MWC: €20.08 (−33% from €29.98). — [store][store] [P]

**Sales and income datapoints (official or near-official)**
- Unofficial sales of about **130,000–140,000 copies** by late Dec 2016 (≈2 months). — [Muropaketti interview][muro-int] [S]
- "Over €1.5 million worth of copies" (Dec 2016, unsourced). — [Inktank, 5.12.2016][inktank] [S, weak]
- Tax year 2016: Johannes Rojola's income was over **€580,000**, per Helsingin Sanomat's tax-data story, despite only ~2 months of sales. — [Muropaketti, 2.11.2017][muro-tax] [S]. V2.fi gives "nearly €600,000" of earned income. — [V2.fi, 2.11.2017][v2-tax] [S]
- On the day of that tax story the game was briefly #3 on Steam's top sellers. — [Muropaketti, 2.11.2017][muro-tax] [S]
- Company revenue class **€2–10 million** (reference year not stated); personnel 1–4. — [Profinder][profinder]
- Financial statements are not public for this sole trader. — [Asiakastieto][asiakastieto]

**Third-party estimates (Dec 2026 unless noted) — none confirmed by the developer** [E]

| Estimator | Units | Revenue | Note |
|---|---|---|---|
| Raijin (fetched 20.12.2026) | **2,487,662** | **$22.37M gross** (medium confidence) | Also: 118,572 reviews (94.94%), 145,297 followers, est. 524k wishlists, all-time peak 7,875 — [Raijin][raijin] |
| Gamalytic | 2.4M (range 1.7–3.1M) | $29.3M gross (range $20.7–37.8M) | [Gamalytic][gamalytic] [snippet] |
| VG Insights / Sensor Tower | — | $27.3M "total lifetime revenue" | [Sensor Tower][vgi] [snippet] |
| SteamSpy | owners 2,000,000–5,000,000 | — | Avg playtime 2,442 min (≈40.7 h), median 811 min (≈13.5 h) — [SteamSpy][steamspy] |
| Coilr | ~3.8M (2.2–7.5M) | ~$34M gross | [Coilr][coilr] [snippet] |
| GameRevenueData | 4.7–5.1M | ~$33.2M net | [GRD][grd] [snippet] |
| Markan | 2.9–14M (mid ~6.6M) | $15–74M net | [Markan][markan] [snippet] |

**Reviews and players**
- Greenlight (Aug 2016): ~20,000 votes, 94% positive. — [Muropaketti][muro-gl] [S]
- Jan 2025 (1.0): "over 77,000" reviews, 94% positive. — [Notebookcheck][notebookcheck] [S]; [GamesRadar headline][gamesradar] [S]
- PCGamesN at 1.0: 94% lifetime, 95% recent, 3,605 players right after the 1.0 release. — [PCGamesN][pcgamesn] [S]
- Dec 2026: SteamSpy 105,193 positive / 5,650 negative (≈94.9%); Raijin 118,572 reviews (94.94%). The Steam store shows English reviews only: 93% of 37,802; last 30 days 94% of 866; 297 curator reviews. — [SteamSpy][steamspy]; [Raijin][raijin]; [store][store]
- **Concurrent players (SteamCharts):** — [SteamCharts][steamcharts]
  - All-time peak **7,812 (Jan 2026)**. Other peaks: 5,894 (Jan 2025), 5,509 (Oct 2016), 4,586 (Jan 2024), 4,505 (Nov 2016), 4,450 (Dec 2023).
  - Lowest month: Jun 2018 (avg 354, peak 685).
  - 2026 monthly averages ~1,000–1,300 after Jan–Feb. Nov 2026: avg 1,026, peak 2,239.
- In Jan 2025 MSC topped SteamDB's "Hot Releases" and "Popular Games" charts for several days. — [Notebookcheck][notebookcheck] [S]

**Awards and recognition**
- **Finnish Game Awards, 27 Apr 2017 (for 2016): People's Choice Game of the Year**, presented by Pelit magazine with its "Kyöpeli" trophy. The gala was organised by the Finnish Game Developers' Association and Neogames Finland; the main award went to Supercell's *Clash Royale*. — [Visionist press release][fga] [S]
- Included among the 100 games of the **Finnish Museum of Games** (Vapriikki, Tampere). Wikipedia dates this to 2018, but its reference is a Vapriikki page archived in March 2017. — [Wikipedia][wiki]

**Notable press coverage (selection)**
- 2015: Kotaku (Grayson) and Boing Boing (Leigh Alexander), April. — [Muropaketti][muro-1504b]
- Pelit profile, June. — [Pelit][pelit]
- 2016:
  - RPS EA announcement (21.10). — [Steam feed][api]
  - Kotaku "22 life lessons" (25.10). — [Wikipedia refs][wiki]
  - Eurogamer "most hardcore driving game yet" (27.10). — [Wikipedia refs][wiki]
  - RPS "Premature Evaluation" (7.11). — [Steam feed][api]
  - Inverse interview (1.12). — [Inverse][inverse]
  
  RPS and Eurogamer both compared the difficulty curve to *Dark Souls*. — [Wikipedia][wiki]
- 2017–2020: RPS "Have You Played" (25.1.2018) and RPS lists of sunniest getaways and best cars (2020). — [api][api]
- 2025: PCGamesN, Notebookcheck, GamesRadar on 1.0; Ilta-Sanomat (15.1.2025). — [pcgamesn][pcgamesn]; [notebookcheck][notebookcheck]; [Wikipedia refs][wiki]

### Inferences
- Rough consistency check: 2.4–2.5M units × $14.99 ≈ $36–37M at full price. That is consistent with ~$22–29M gross after discounts, regional pricing and bundles. Estimators that assume more sales per review get 4–6M+ units. Treat ~2.5M as the conservative central estimate.
- Review counts grew ~45–55% in the two years after 1.0 (77k → 111–119k). Leaving Early Access and launching the sequel both drove new sales a decade after launch.
- For Finland, MSC is the standout one-person indie success of its era. It is recognised by the industry's own People's Choice award and the national game museum, and its creator appeared in national tax-data headlines.

### Gaps
- No official unit sales after Dec 2016 have been published that I could find.
- Tax data for later years appeared only in search summaries. They were not verified and **should not be relied on**:
  - Turun Sanomat listing (year label 2017): earned €528,666 + capital €24,366.
  - Salon Seudun Sanomat (5.11.2019, likely tax year 2018): earned €488,619, capital €8,674, taxes €237,721.
  - An undated "Verokone" entry: earned €2,143,021.
- SteamDB price and discount history could not be opened.
- No Steam Awards nominations were found (search budget ran out before checking).
- No Neogames industry-report mention was found.

---

## 7. Interviews, talks and self-published developer commentary

### Takeaway
Rojola gives few interviews. Most are Finnish and from 2015–2017; after the early fame he withdrew from media. His richest self-explanations are his own 51-minute narrated video (Apr 2015), a written Q&A with RAVSim (Aug 2016), the Muropaketti long interview (Dec 2016) and Twitch Q&As (2025).

### Cited Findings

| Date | Outlet / format (language) | Key content (summarised) | Source |
|---|---|---|---|
| 21.7.2013 → 29.11.2014 | Own YouTube dev videos (1)–(10) (EN text) | Concept pitch, suspension rigging, assembly and driving tests | [YouTube (1)][yt-1]; [RSS][yt-rss] |
| **11.4.2015** | **Own video "What is it all about!"**, 51 min, playing and talking | Explains the whole concept. Went viral (1.42M views) | [YouTube][yt-11] |
| 14 & 17.4.2015 | Muropaketti news (FI) | Short quotes on the surprise virality. Self-taught; modding history; "own car game on my own terms" | [Muropaketti 14.4.][muro-1504a]; [17.4.][muro-1504b] |
| **16.6.2015** | **Pelit** profile "Kesäauton tekijämies" (FI) | Motivation; Surgeon Simulator; Datsun 100A from the repair manual; no washers or over-tightening; multiplayer unlikely; itch.io random-price plan; planned features | [Pelit][pelit] |
| 10.8.2016 | Muropaketti news (FI) | Greenlight passed in about a week (~20k votes, 94% yes). The challenge now is an acceptable EA version | [Muropaketti][muro-gl] |
| **26.8.2016** | **RAVSim** written Q&A (EN) | Modding history; Unity via a friends' project; modified car-physics plugin; 2-person team; 70% of mechanics in the car; no official modding or multiplayer; possible DLC; Greenlight | [RAVSim][ravsim] |
| 26.10.2016 | Ilta-Sanomat (FI), article by Kauppinen | Cited by Wikipedia. Content not retrievable (site blocks fetching) | [Wikipedia ref][wiki] |
| **1.12.2016** | **Inverse** (Steve Haske) (EN) | Village childhood; mopeds and computers; waited years for such a game; permadeath makes speed dangerous | [Inverse][inverse] |
| **28.12.2016** | **Muropaketti** long interview (Jukka O. Kauppinen) (FI) | Autovaras origin; first prototype = assembly system; Unity + PlayMaker; Blender/Photoshop; Yle sound archive; wife Kaarina; burnout and depression; 130–140k sales; no softening; wants to make one more game | [Muropaketti][muro-int] |
| Undated (2010s) | Retrolordi "Mies ja kesäauto" (FI) | Spouse does graphics and items; friends to help with music (relayed second-hand) | [Steam forum summary][devthread] [C] |
| 23.6.2017 | Respawn.fi (FI) | Teimo's shop is partly based on Sepon kauppa (Yttilä); Peräjärvi is fictional | [Respawn][respawn-2017] |
| 31.8.2017 | Steam forum reply (EN) | Confirms Unity 5.0.0f4 | [Steam forum][unityver] |
| 15.1.2025 | Ilta-Sanomat (FI), article by Hartikainen | Cited by Wikipedia for the 1.0 release. Content not retrievable | [Wikipedia ref][wiki] |
| Aug 2025 | Twitch Q&A, recapped by Respawn.fi (FI) | MWC at least as hard as MSC; more than one buildable car | [Respawn 2025][respawn-2025] |

- A Gamereactor page titled "My Summer Car: What it is all about – Let's Play with developer Johannes Rojola" exists. It is probably a re-host of the Apr 2015 video (not verified). — [Gamereactor][gamereactor] [snippet]

### Inferences
- There are almost no English-language long interviews. The Muropaketti and Pelit pieces (Finnish) are the core primary record of his methods and motives.
- The developer's preferred medium is showing, not telling: long gameplay videos and streams.

### Gaps
- Not found or not retrievable: Helsingin Sanomat, Yle, Kauppalehti, Pelaaja or Suomen Kuvalehti interviews; any podcast or conference talk (none surfaced before the search budget ran out); the full Retrolordi interview; Ilta-Sanomat texts (blocked); Eurogamer, RPS and Kotaku full texts (blocked).

---

## Takeaways for a Roblox developer

- **Grow outward from one deep, fun-to-fiddle system.** MSC's first prototype was only the part-attachment system. Everything else (road, beer, jobs, NPCs) was layered on over ~3 years before EA ([Muropaketti][muro-int]). Prototype the bolt/attach loop first and make sure it feels good alone.
- **Cap physical complexity deliberately.** The developer cut washers and gaskets, simulated only one car in full detail, and disabled collisions on parts once bolted tight ([Pelit][pelit]; [news][sn-161124]). In Roblox, weld parts on attach, turn off `CanCollide` / use collision groups, keep unanchored part counts low, and fully simulate only the player's project car.
- **Data model per part:** attach point (position + rotation tolerance), bolt list with sizes and tightness, wear/condition, and fluids. MSC saves bolt state per part and randomises starting wear ([changelog][changelog]; [news][sn-170529]). Design your DataStore schema around this from day one and version it; MSC added a save-version check early (Build 163).
- **Expect save/load bugs to dominate.** MSC's notes are full of parts respawning, items "exploding" on load and state lost across reloads. Spawn saved parts anchored, then release them; persist every physics-relevant state; test reload loops.
- **Use explicit state machines, but keep them organised.** PlayMaker FSMs let one person ship fast, but modders call the result "spaghetti" ([guide][guide]). In Luau, use per-system modules with clear state enums and timers that survive save/load and time skips.
- **Build an audience with raw devlogs before launch.** A 51-minute narrated dev video reached 1.42M views and brought international press before any playable build ([YouTube][yt-11]). Short dev clips, a group/Discord and public test places serve the same role on Roblox.
- **Personality is marketing.** Deadpan, specific patch notes ("Adjusted targeting of piss") got their own press coverage ([RPS][rps-hyp]). Regular themed updates every 1–3 months kept MSC alive for 8 years of EA.
- **Difficulty and permadeath are identity, but offer a choice.** MSC never softened its difficulty, kept a 94% rating, and still had a non-permadeath mode from the start ([changelog][changelog]).
- **Content-policy check (verify with researcher #9 and Roblox's current rules):** MSC's humour relies on alcohol, drunk driving, gore, smoking and an optional suicide scene ([store][store]). These will need replacements or a restricted maturity label on Roblox.
- **Business calibration:** one flat €14.99 price for 10 years, ~2.5M estimated units and ~$22–29M gross ([Raijin][raijin]; [Gamalytic][gamalytic]). Peak players were modest (5.5k at launch) with a long ~1k daily tail, and 1.0 plus a sequel produced new peaks a decade later ([SteamCharts][steamcharts]).

## Gaps and unverified claims

- **Not found:** voice-actor names; per-song radio credits; tester names; the company or friends' project where he learned Unity; builds 1–137 and the exact prototype start date (before July 2013).
- **Community-only (no developer confirmation):**
  - Physics plugin = "UnityCar Pro 2.2" ([forum][unitycarthread]; [fan wiki snippet][fw-flywheel]).
  - Save format = Easy Save 2 ([fan wiki snippet][fw-import]).
  - Trigger-based attachment with position + rotation match, and the FSM damage thresholds ([guide][guide]).
  - ~192 PlayMaker globals and 84 events (approximate tally from the [MSCLoader wiki][mscl-globals]).
- **Engine version today:** the developer confirmed 5.0.0f4 in 2017. That it is *still* 5.0.0f4 rests on the current MSCLoader wiki, not on a developer statement.
- **Unverified figures (search summaries only):**
  - Tax data after 2016 (see Section 6).
  - SteamDB lowest price $9.44 (26.6.2025).
  - Gamalytic, Sensor Tower, Coilr, GameRevenueData and Markan estimates.
  - Profinder's revenue class: an earlier search summary showed "€1–2M"; the page fetched on 20.12.2026 shows "€2–10M" with no year.
- **Conflicting dates:**
  - 1.0 patch: v.241230-01 / 30.12.2024 (Steam news) vs v.241231-01 / 31.12.2024 (official changelog and site), with the store release date 8.1.2025.
  - Development start: Wikipedia says documented from Dec 2013, but YouTube shows Jul 2013.
  - Finnish Museum of Games inclusion: Wikipedia says 2018, but its reference is archived Mar 2017.
- **Possibly outdated:** player counts, review counts and estimates (fetched 20 Dec 2026). "Latest update = 21 Sep 2025" is based on the Steam news API only; silent Steam builds would not show there.
- **Not accessible:** SteamDB (depots, patches, prices); is.fi; eurogamer.net; rockpapershotgun.com; kotaku.com; IMDb; the fan wiki (HTTP 402). The shared web-search budget ran out mid-task, so consoles stance, podcasts, HS/Yle coverage and Steam Awards were not searched.

<!-- Reference-style link definitions -->
[api]: https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=516750&count=500&maxlength=0&format=json
[changelog]: https://www.amistech.com/msc/changelog.html
[site]: https://www.amistech.com/msc/
[store]: https://store.steampowered.com/app/516750/My_Summer_Car/
[wb2019]: http://web.archive.org/web/20190207102535/https://store.steampowered.com/app/516750/
[steamspy]: https://steamspy.com/api.php?request=appdetails&appid=516750
[deckapi]: https://store.steampowered.com/saleaction/ajaxgetdeckappcompatibilityreport?nAppID=516750
[steamcharts]: https://steamcharts.com/app/516750
[raijin]: https://raijin.gg/app/516750/My_Summer_Car/sales-revenue
[gamalytic]: https://gamalytic.com/game/516750
[vgi]: https://app.sensortower.com/vgi/developer/21831/amistech-games
[coilr]: https://coilr.org/game/516750/sales
[grd]: https://gamerevenuedata.com/games/my-summer-car/
[markan]: https://markan.games/games/516750-my-summer-car/
[steamdb]: https://steamdb.info/app/516750/
[wiki]: https://en.wikipedia.org/wiki/My_Summer_Car
[asiakastieto]: https://www.asiakastieto.fi/yritykset/fi/amistech-games/27854524/yleiskuva
[profinder]: https://b2b.profinder.fi/haku/amistech-games/27854524
[muro-int]: https://muropaketti.com/pelit/peliartikkelit/haastattelussa-my-summer-car-pelin-isa-johannes-rojola-suosiota-seurasi-masennus/
[muro-rev]: https://muropaketti.com/pelit/peliarvostelut/my-summer-car-nerokasta-suomihulluutta-sovi-kaikille-pc/
[muro-gl]: https://muropaketti.com/pelit/peliuutiset/kesaautokaljapeli-my-summer-car-sai-julkaisuluvan-ennatysajassa-94-prosenttia-rakasti-pikku-amista/
[muro-1504a]: https://muropaketti.com/pelit/peliuutiset/ei-heikkohermoisille-my-summer-car-game-kertoo-hulluuteen-syoksevasta-kesaautoprojektista/
[muro-1504b]: https://muropaketti.com/pelit/peliuutiset/torilla-tavataan-my-summer-car-rikkoi-kansainvalisen-uutiskynnyksen/
[muro-tax]: https://muropaketti.com/pelit/suomalaisen-summer-car-sekolupelin-isa-tienasi-viime-vuonna-yli-puoli-miljoonaa-euroa/
[v2-tax]: https://www.v2.fi/uutiset/pelit/27495/My-Summer-Car-tuotti-jattitulot/
[inktank]: https://inktank.fi/my-summer-car-finnish-simulator-game/
[pelit]: https://www.pelit.fi/artikkelit/johannes-rojola-kesaauton-tekijamies/
[inverse]: https://www.inverse.com/article/24082-my-summer-car-developer-johannes-rojola-intervie
[ravsim]: https://ravsim.com/2016/08/26/i-have-a-car-simulator-project-that-might-spark-some-interest-my-summer-car/
[respawn-2017]: https://respawn.fi/my-summer-car-pelista-tuttu-teimon-kauppa-loytyy-oikeasti-satakunnasta/
[respawn-2022]: https://respawn.fi/kotimainen-my-summer-car-saa-jatkoa-my-winter-car-logo-ja-mahdollinen-julkaisupaiva-selvilla/
[respawn-2025]: https://respawn.fi/koska-my-winter-car-tulee-ja-mita-siina-rakennellaan/
[fga]: https://visionist.fi/lehdistotiedotteet/the-best-games-made-in-finland-were-awarded-at-the-finnish-game-awards/
[pcgamesn]: https://www.pcgamesn.com/my-summer-car/steam-1-0
[notebookcheck]: https://www.notebookcheck.net/Unusual-simulation-game-reigns-over-SteamDB-charts-for-several-days.946327.0.html
[gamesradar]: https://gamesradar.com/games/simulation/this-ultimate-car-owning-and-permadeath-life-survival-simulator-leaves-early-access-with-77-000-steam-reviews-at-94-percent-positive
[rps-hyp]: https://steamstore-a.akamaihd.net/news/externalpost/rps/2356940714982115811
[gamereactor]: https://www.gamereactor.eu/video/219704/My+Summer+Car+What+it+is+all+about+-+Lets+Play+with+developer+Johannes+Rojola/
[imdb]: https://www.imdb.com/name/nm4148093/
[unityver]: https://steamcommunity.com/app/516750/discussions/2/1474221865184955365/
[devthread]: https://steamcommunity.com/app/516750/discussions/2/135508292189251216/
[unitycarthread]: https://steamcommunity.com/app/516750/discussions/2/2566438525216777239
[guide]: https://steamcommunity.com/sharedfiles/filedetails/?id=3363524807
[savethread]: https://steamcommunity.com/app/516750/discussions/2/154642447918332865
[mscl-ab]: https://github.com/piotrulos/MSCModLoader/wiki/How-to-create-and-use-Asset-Bundles
[mscl-globals]: https://github.com/piotrulos/MSCModLoader/wiki/All-Playmaker-Global-Variables-and-Events
[mscl-wiki]: https://github.com/piotrulos/MSCModLoader/wiki
[mscmp]: https://github.com/djoe45/MSCMP
[fw-flywheel]: https://my-summer-car.fandom.com/wiki/Racing_flywheel
[fw-import]: https://my-winter-car.fandom.com/wiki/Importing_your_MSC_Save
[yt-channel]: https://www.youtube.com/channel/UCoOaBB8eRui6ipSrRDsXE0Q/videos
[yt-rss]: https://www.youtube.com/feeds/videos.xml?channel_id=UCoOaBB8eRui6ipSrRDsXE0Q
[yt-1]: https://www.youtube.com/watch?v=dUyCHW0ASFc
[yt-2]: https://www.youtube.com/watch?v=uSbGgvJEoBQ
[yt-11]: https://www.youtube.com/watch?v=r0IZ_TEzg7M
[yt-cycle]: https://www.youtube.com/watch?v=mH5Nlte8Lcw
[yt-topless]: https://www.youtube.com/watch?v=kHyF2mzyfVI
[yt-gl]: https://www.youtube.com/watch?v=XBitEX-8IcM
[yt-ea]: https://www.youtube.com/watch?v=ZzPdPYtqBt0
[yt-holiday]: https://www.youtube.com/watch?v=qT9wSr3GbjQ
[yt-release]: https://www.youtube.com/watch?v=ulXkgdijz1c
[sn-161026]: https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/212060165286080905
[sn-161028]: https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/212060165296469633
[sn-161030]: https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/212060165302805241
[sn-161108]: https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/182787402058821351
[sn-161124]: https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/91591419809175632
[sn-161219]: https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/91593398114561214
[sn-170205]: https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/75835160701221422
[sn-170313]: https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/75838332271222106
[sn-170320]: https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/75839063731624015
[sn-170417]: https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/75841595763002940
[sn-170529]: https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/1904306757827036965
[sn-170620]: https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/3044845282405975469
[sn-170731]: https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/2093463643466112953
[sn-170904]: https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/2095718613781297180
[sn-171024]: https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/3111284858387987834
[sn-171205]: https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/2152021858915498437
[sn-180223]: https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/2361446846770050715
[sn-180430]: https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/2394103650902724483
[sn-180818]: https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/2444779293768752489
[sn-181024]: https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/2403127338426141116
[sn-181223]: https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/2417769111294179049
[sn-190509]: https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/2405396896208227983
[sn-190820]: https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/3556075649737260537
[sn-191115]: https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/3657414904091244288
[sn-191223]: https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/2592316573861843697
[sn-200529]: https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/3142896212092326924
[sn-210401]: https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/4023377846274320228
[sn-210424]: https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/4074045244010463607
[sn-220110]: https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/4224939386890972197
[sn-241230]: https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/1786573930972625
[sn-250120]: https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/1789039014469169
[sn-250908]: https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/1809869180152126
[sn-250921]: https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/1811138915483564
