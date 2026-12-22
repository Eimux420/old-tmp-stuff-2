# My Winter Car (MWC): gameplay systems in detail

*Research topic 8 of 9. Researched on 20 December 2026. The notes describe the Steam Early Access build as of update v.261209-08 (9–15 Dec 2026) and the public beta v.261218-01 (18 Dec 2026).*

**Source labels.**
- **Primary** sources come from the developer or publisher:
  - the [Steam store page](https://store.steampowered.com/app/4164420/My_Winter_Car/);
  - the developer's patch notes on the [Steam news hub](https://store.steampowered.com/news/app/4164420). I read them through the [Steam News API](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=4164420&count=100&maxlength=0&format=json). The posts use Finnish DD.MM.YYYY dates;
  - Toplessgun's posts on the [Steam forum](https://steamcommunity.com/app/4164420/discussions/);
  - [amistech.com/mwc](https://www.amistech.com/mwc/);
  - the developer's own YouTube channel, RoyalJohnLove.
- **Community** covers everything else:
  - the [Fandom wiki](https://my-winter-car.fandom.com/wiki/My_Winter_Car), labelled "Fandom" in the links. It is the most detailed source and often quotes the developer's Steam posts;
  - press guides from Dexerto, Into Indie Games, NeonLights and Gamepressure;
  - the Japanese wiki, fan mirror sites and fan uploads of developer streams.

**Status tags.**
- **Released** means the feature is in the live game.
- **Beta** means it is only on the beta branch.
- **Planned** means the developer said it is coming or intended.
- **Unverified** means only one weak source supports it.

The developer is Johannes "Toplessgun" Rojola of Amistech Games, Finland. Topic 7 covers MWC's history and technology. This file covers only how the game plays.

---

## At a glance (20 Dec 2026)

| Question | Short answer | Main source |
|---|---|---|
| Status | Early Access on Steam since 29 Dec 2025, €14.99. English text with Finnish voice audio. No price change planned. | [Steam store](https://store.steampowered.com/app/4164420/My_Winter_Car/) |
| When and where | Early January 1999, in the same fictional Alivieska region as My Summer Car (MSC) | [Fandom: Time](https://my-winter-car.fandom.com/wiki/Time), [Fandom: Map](https://my-winter-car.fandom.com/wiki/Map) |
| Project car | **Corris Rivett**, based on the Ford Taunus TC1 (1971–76). Bought for 500 mk as a bare shell with 10–12 loose parts. The store says the build has "almost 200 unique parts". | [Fandom: Corris Rivett](https://my-winter-car.fandom.com/wiki/Corris_Rivett), [Steam store](https://store.steampowered.com/app/4164420/My_Winter_Car/) |
| Car at the start | **Sorbet** 1600 LTD, a 1984 Talbot 1510 look-alike with a block heater | [Fandom: Sorbet](https://my-winter-car.fandom.com/wiki/Sorbet) |
| Main new system | Body temperature, sweat, clothing, home heating, electricity bills, frozen pipes and cars, short days | [Fandom: Player attributes](https://my-winter-car.fandom.com/wiki/Player_attributes) |
| New money loop | Rent (525 mk/week), weekly bills, a salaried factory job (2,470 → 3,710 mk/week per Fandom), a taxi job, and a bank account plus ATM | [Fandom: Apartment](https://my-winter-car.fandom.com/wiki/Apartment), [Fandom: Main job](https://my-winter-car.fandom.com/wiki/Main_job) |
| Death | Optional permadeath, chosen when starting a new game. Dying with permadeath on deletes the save; otherwise you respawn at the church. | [Fandom: Death](https://my-winter-car.fandom.com/wiki/Death), [patch notes 30.12.2025](https://store.steampowered.com/news/app/4164420) |
| Latest stable update | v.261209-08: auction, hydrocopter, trailer, rentable garage, new rims and tyres | [v.261209-08 thread](https://steamcommunity.com/app/4164420/discussions/0/572682981909490723/) |
| Beta | v.261218-01 adds front anti-roll bars | [beta changelog](https://steamcommunity.com/app/4164420/discussions/5/694280898547414231/) |

---

## 1. Premise, setting, story and how a new game starts

### Takeaway
MWC picks up the MSC protagonist about three and a half years later, in the same Alivieska countryside, during the record-cold January of 1999. He rents a small-town apartment, drinks heavily, drives a weak daily car (the Sorbet) and has no project car. The intended arc is:
- survive the winter;
- keep up with work and bills;
- buy and build the Corris Rivett;
- optionally beat the alcoholism, which recovers faster the more of the Rivett's engine is assembled.

Story beats are unlocked by systems (an inspected car, access to the taxi) rather than by scripted missions. The game explains almost nothing. The first hour is about heating the flat, starting a frozen car, getting fuel and food, and finding income.

### Cited findings
- **Year: 1999.** Fandom says early January 1999. The developer reportedly chose it because January 1999 was record cold, which is why temperatures can reach −50 °C ([Fandom: Time](https://my-winter-car.fandom.com/wiki/Time)). The Japanese community wiki also says winter 1999 ([wikiwiki.jp](https://wikiwiki.jp/mwc/)), and so does NeonLights ([NeonLights beginner guide, 30 Dec 2025](https://www.neonlightsmedia.com/blog/my-winter-car-beginner-guide-survival-start)).
  - **Contradicted by** Into Indie Games, which says twice that you start in an apartment in **1991** ([Into Indie hub](https://intoindiegames.com/walkthrough-hub/my-winter-car-walkthrough-guide-hub/); [Into Indie walkthrough part 1, 1 Jan 2026](https://intoindiegames.com/walkthroughs/my-winter-car-walkthrough-part-1/)). No other source supports 1991, so it is probably a typo.
- **Currency.** Prices are in markka (mk). Finland adopted the euro in 1999 only as "book money", and markka cash stayed in use until 2002 ([Fandom: Markka](https://my-winter-car.fandom.com/wiki/Markka)).
- **Place.**
  - The map on the wall is the same 1989 printout of Alivieska as in MSC, covering about 4.2 × 3.3 km ([Fandom: Map](https://my-winter-car.fandom.com/wiki/Map)).
  - The player now lives in an apartment at Kirkkotie 4 A 6 in Peräjärvi town ([Fandom: Apartment](https://my-winter-car.fandom.com/wiki/Apartment)).
  - Fandom describes MWC as taking place three and a half years after MSC ([Fandom: Abandoned farmhouse](https://my-winter-car.fandom.com/wiki/Abandoned_farmhouse)). MSC is set in August 1995 ([Fandom: Player character](https://my-winter-car.fandom.com/wiki/Player_character)).
- **Protagonist.** He is the same character as in MSC, born in 1976 (his birthday is the real date you create the save). Between the games he got rid of the Satsuma, which never appears, started renting an apartment, got the Sorbet and developed severe alcoholism ([Fandom: Player character](https://my-winter-car.fandom.com/wiki/Player_character); [Fandom: The story](https://my-winter-car.fandom.com/wiki/The_story)).
- **Intro.** The story opens with his grandmother's funeral at Peräjärvi church in 1998 ([Fandom: The story](https://my-winter-car.fandom.com/wiki/The_story)).
  - An intro cutscene was officially added on **17.09.2026** ([patch notes 17.09.2026](https://store.steampowered.com/news/app/4164420)).
  - At launch the developer listed the missing intro and ending as known gaps ([Toplessgun's Early Access notes, 26 Dec 2025](https://steamcommunity.com/app/4164420/discussions/0/694248493352678508/)).
- **Family and neighbours.**
  - A note on the fridge in the parents' house implies they left again, for Madeira. It tells him to keep the house warm so the pipes don't freeze, to do firewood work and to stop drinking ([Fandom: The story](https://my-winter-car.fandom.com/wiki/The_story)).
  - Uncle Toivo now lives in the retirement home because of his health ([Fandom: Toivo](https://my-winter-car.fandom.com/wiki/Toivo)).
  - Cousin Pena drives a Heppa pickup. If you give him the finger while he is drink-driving, he may kill you ([Fandom: Pena](https://my-winter-car.fandom.com/wiki/Pena); [Fandom: Death](https://my-winter-car.fandom.com/wiki/Death)).
  - Neighbour Jouko "Jokke" lives in apartment A5, buys kilju and throws parties ([Fandom: Jouko](https://my-winter-car.fandom.com/wiki/Jouko)).
  - Teimo's shop is closed and he now runs Pub Nappo ([Fandom: Teimo](https://my-winter-car.fandom.com/wiki/Teimo)).
- **Official goals (store page).** The player buys, sells, assembles, repairs and tunes an old project car while managing money. The car can become a daily driver or a rally or circuit racer, or be restored as a historic vehicle. Other parts of the game:
  - surviving a harsh, dark Finnish mid-winter;
  - doing jobs;
  - racing;
  - avoiding the police.

  The store says the game is not recommended for anyone unfamiliar with MSC ([Steam store](https://store.steampowered.com/app/4164420/My_Winter_Car/)). PC Gamer's headline calls it "dangerous, depressing and tiring" ([PC Gamer, Fraser Brown, 13 Jan 2026](https://www.pcgamer.com/games/life-sim/my-winter-car-is-a-dangerous-depressing-and-tiring-life-sim-and-the-developer-doesnt-want-you-to-play-it-unless-youve-mastered-the-infamously-tricky-my-summer-car/)).
- **Story quests (Released 17.09.2026).**
  - "Leisure time" visits were added: the uncle's needs an inspected Corris and Jokke's needs the taxi ([patch notes 17.09.2026](https://store.steampowered.com/news/app/4164420)).
  - Toivo has a patience meter. If you accept his call but arrive too late, he dies and a grave with his dates appears in the cemetery ([Fandom: Toivo](https://my-winter-car.fandom.com/wiki/Toivo)).
- **Alcoholism arc.**
  - Hidden alcoholism starts at 150%. It falls slowly over time, and much faster the more bolts of the Rivett engine are tightened.
  - At 0% the "Problem" bar is renamed "Thirst" and the empty bottles disappear from the apartment.
  - ([Fandom: Player attributes](https://my-winter-car.fandom.com/wiki/Player_attributes))
- **Endings.** Sources disagree:
  - The store says the game is playable from the start to at least one intended ending, with more planned ([Steam store](https://store.steampowered.com/app/4164420/My_Winter_Car/)).
  - The developer's Early Access notes said the only ending condition was dying in permadeath ([EA notes](https://steamcommunity.com/app/4164420/discussions/0/694248493352678508/)).
  - Fandom says the planned endings are meant to be neither good nor bad ([Fandom: The story](https://my-winter-car.fandom.com/wiki/The_story)).
- **Starting kit.**
  - 3,640 mk: 2,140 mk cash and 1,500 mk in the bank ([Fandom: Markka](https://my-winter-car.fandom.com/wiki/Markka)).
  - The Sorbet ([Fandom: Sorbet](https://my-winter-car.fandom.com/wiki/Sorbet)).
  - A wristwatch that cannot be lost; in MSC you had to find it ([Fandom: Wristwatch](https://my-winter-car.fandom.com/wiki/Wristwatch)).
  - A winter jacket and a winter coverall in the apartment hallway ([Fandom: Clothing](https://my-winter-car.fandom.com/wiki/Clothing)).
- **First hour, according to community walkthroughs.**
  1. Put on the jacket and turn the radiators up. NeonLights says to set them to 30, because you can't sleep until the flat is warm ([NeonLights](https://www.neonlightsmedia.com/blog/my-winter-car-beginner-guide-survival-start)).
  2. Start the Sorbet: scrape the windows, unplug the block heater, pull the choke and add gas, then switch on the window heater and blower ([Gamepressure, Damian Gacek, 5 Jan 2026](https://www.gamepressure.com/newsroom/how-to-start-a-car-in-my-winter-car-mwc-step-by-step-guide-from-s/z98b78); [Into Indie part 1](https://intoindiegames.com/walkthroughs/my-winter-car-walkthrough-part-1/)).
  3. Refuel at PSK. The first PIN you type becomes your permanent PIN, and you have one minute to start fuelling ([Into Indie part 1](https://intoindiegames.com/walkthroughs/my-winter-car-walkthrough-part-1/)).
  4. Buy food, and phone the advert job at 08-231206 ([Into Indie part 1](https://intoindiegames.com/walkthroughs/my-winter-car-walkthrough-part-1/)).
  5. Find the Rivett ad on the PSK notice board and call 08-609553 ([Fandom: Reijo](https://my-winter-car.fandom.com/wiki/Reijo); [Dexerto: Corris Rivett, 2 Jan 2026](https://www.dexerto.com/wikis/my-winter-car/corris-rivett/)).

### Inferences
- MSC handed you a project car at home. MWC makes you **earn and fetch** it: get money, make a phone call, transport a 500 mk shell. Getting the project car becomes the first goal. Survival comes first, then the car.
- Linking the cure for alcoholism to engine assembly is the clearest piece of "meaning" in the design: working on the car is literally the character's recovery.
- At launch the narrative layer was thin (no intro, no ending). By Dec 2026 it has an intro and two "leisure time" arcs. The story is still a light layer over the systems.

### Gaps
- What ending content exists in the Dec 2026 build. Sources from Jan 2026 conflict, and I found nothing newer saying an ending or outro was added.
- The full fridge-note text and the story dialogue were not read in the original. The story summary relies on Fandom.

---

## 2. The main car project: the Corris Rivett

### Takeaway
The Rivett is a rear-wheel-drive 1970s European family coupé, modelled on the Ford Taunus TC1. It is far heavier and more powerful than MSC's Satsuma. You buy it as an empty shell and source almost 200 parts from four channels:
- Fleetari's shop (new parts);
- the AMIS mail-order magazine (tuning parts);
- the classifieds (random used parts);
- the flea market and auction.

What is new compared with MSC:
- **randomised factory trims** (L, LX, SLX and GT) that you decode from a VIN plate, with an official dealer sheet as reference;
- a **historic ("museum") restoration path** with its own inspection and plates;
- many more tuning options: anti-roll bars (beta), coil springs, final drives, an AFR gauge and a dyno;
- tyre and rim choice by season and by type of race;
- cold-start behaviour that gets in the way of using the car every day.

### Cited findings

**Getting the car**
- You buy the car rather than inherit it. Reijo Livaloinen, the "firewood guy", sells it for **500 mk**:
  - His number, 08-609553, is on the PSK notice board.
  - You must let him finish talking, or he won't appear.
  - A "Car for sale" pin then shows up on the map.
  - You get a bare body with **10–12 random loose parts**.
  - ([Fandom: Corris Rivett](https://my-winter-car.fandom.com/wiki/Corris_Rivett); [Fandom: Reijo](https://my-winter-car.fandom.com/wiki/Reijo); [Dexerto: Corris Rivett](https://www.dexerto.com/wikis/my-winter-car/corris-rivett/))
- Transport: the Kekmet tractor's front forks work best, or you can tow it with the Gifu below about 40 km/h ([Fandom: Corris Rivett](https://my-winter-car.fandom.com/wiki/Corris_Rivett)). NeonLights also suggests towing it with the Kekmet or the Gifu ([NeonLights](https://www.neonlightsmedia.com/blog/my-winter-car-beginner-guide-survival-start)).
- Buying the Rivett unlocks Reijo's firewood orders and the taxi job ([Fandom: Reijo](https://my-winter-car.fandom.com/wiki/Reijo); [Fandom: Taxi job](https://my-winter-car.fandom.com/wiki/Taxi_job)).

**Identity and specs.** All from community sources. Fandom is the most detailed, and Fandom treats the weight as unconfirmed.

| Item | Value | Source |
|---|---|---|
| Real-world basis | Ford Taunus TC1. Model year random between 1971 and 1976, with the post-1974 facelift look. During development a Morris Marina was nearly chosen; it became the NPC car "Marjada". | [Fandom: Corris Rivett](https://my-winter-car.fandom.com/wiki/Corris_Rivett); also [Into Indie vehicles](https://intoindiegames.com/walkthroughs/tips-tricks/my-winter-car-guide-all-vehicles/) |
| Layout | 2-door, front engine, rear-wheel drive, 4-link rear axle | [Fandom: Corris Rivett](https://my-winter-car.fandom.com/wiki/Corris_Rivett) |
| Engine | 2.0 SOHC inline-4 modelled on the Pinto TL20H. During development it was a 1.6 L of 71 hp. | [Fandom: Corris Rivett](https://my-winter-car.fandom.com/wiki/Corris_Rivett) |
| Power and torque | 98 hp / 155 Nm (Fandom) **vs** 99 hp @ 5,500 rpm / 154 Nm @ 3,700 rpm (fan mirror, low reliability) | [Fandom](https://my-winter-car.fandom.com/wiki/Corris_Rivett) vs [my-winter-car.pages.dev](https://my-winter-car.pages.dev/wiki/corris-rivett) |
| Weight and fuel | About 1,015 kg (unconfirmed); 54 L tank | [Fandom](https://my-winter-car.fandom.com/wiki/Corris_Rivett) |
| Gearboxes | 4-speed manual, 3-speed automatic, aftermarket 5-speed | [Fandom](https://my-winter-car.fandom.com/wiki/Corris_Rivett); [Into Indie vehicles](https://intoindiegames.com/walkthroughs/tips-tricks/my-winter-car-guide-all-vehicles/) |
| Limits | Speedometer reads to 220 km/h. Engine damage above about 9,100 rpm and from revving it hard while cold. | [Fandom](https://my-winter-car.fandom.com/wiki/Corris_Rivett) |
| Developer's label | A "European muscle car" (quoted by Fandom) | [Fandom](https://my-winter-car.fandom.com/wiki/Corris_Rivett) |
| Part count | The store says "almost 200 unique parts" and The Drive repeats about 200. Fandom trivia says "over 100" parts are needed. | [Steam store](https://store.steampowered.com/app/4164420/My_Winter_Car/); [The Drive, 29 Dec 2025](https://www.thedrive.com/news/the-sequel-to-the-internets-favorite-finnish-car-building-life-simulator-is-now-available); [Fandom](https://my-winter-car.fandom.com/wiki/Corris_Rivett) |

**Trims, VIN plate and the "historic" path**
- The official [dealer sheet](https://www.amistech.com/mwc/dealersheet.html) (primary) lists four trims for 1971–76: **L, LX, SLX and GT**, each with fixed options.

  | Option | Availability by trim |
  |---|---|
  | Engines | Standard 2.0 on L, LX and SLX. High Performance 2.0 on SLX and GT. |
  | Gearbox | 4-speed manual on all trims. 3-speed automatic on SLX only. |
  | Axle ratios | 3.44 (SLX); 3.75 and 3.89 (L, LX, SLX); 4.11 (SLX); 4.44 (GT) |
  | Limited-slip differential | SLX and GT |
  | Suspension | Standard, stiffened, lowered, or lowered and stiffened (GT) |
  | Brakes and steering | Power brakes on LX and SLX. Quick steering on GT. |
  | Wheels | 13" steel; 13" steel with hubcaps; 14" Sport (SLX); 14" steel or "Octo" (GT) |
  | Glass | Clear, tinted or sun-strip windscreen. Heated rear window on LX and SLX. |
  | Seats | Bucket seats on SLX and GT |
  | Instruments | Radio on L, LX and SLX. Clock on LX and SLX. Tachometer on SLX and GT. |
  | Paint | **19 colours**: 7 on L, 14 on LX, 18 on SLX and a "Special" for GT |
  | Vinyl roof | SLX only, in 5 colours |
- The VIN plate in the engine bay tells you which trim and options your shell had. Amistech also hosts an official VIN decoder page linked from [amistech.com/mwc](https://www.amistech.com/mwc/) ([Fandom: VIN decoding](https://my-winter-car.fandom.com/wiki/VIN_decoding)).
- **Conflicts.** Fandom says there are 22 factory colours, counting special variants ([Fandom: Corris Rivett](https://my-winter-car.fandom.com/wiki/Corris_Rivett)), against 19 on the dealer sheet. A fan mirror lists the trims as "Base/L/XL/GT", which the official sheet contradicts ([my-winter-car.pages.dev](https://my-winter-car.pages.dev/wiki/corris-rivett)).
- If you rebuild the car to its VIN-correct factory spec, it can pass the more expensive **historic (museum) inspection** and get old-style black plates ([Fandom: Nolla inspection shop](https://my-winter-car.fandom.com/wiki/Nolla_inspection_shop)). The store presents restoring it "as a historical vehicle" as a goal ([Steam store](https://store.steampowered.com/app/4164420/My_Winter_Car/)).

**Where parts come from**
- **Fleetari Repair Shop** sells new engine parts. All prices in mk ([Fandom: Fleetari Repair Shop](https://my-winter-car.fandom.com/wiki/Fleetari_Repair_Shop)):

  | Part | Price (mk) |
  |---|---|
  | Head gasket | 132 |
  | Thermostat | 59 |
  | Clutch disc | 180 |
  | Timing belt | 185 |
  | Water pump | 199 |
  | Oil pump | 239 |
  | Fuel pump | 240 |
  | Distributor | 399 |
  | Alternator | 445 |
  | Rocker set | 529 |
  | Camshaft | 545 |
  | Auxiliary shaft | 749 |
  | Main bearing set | 795 |
  | Starter | 825 |
  | Piston set | 1,750 |
  | Crankshaft | 8,500 |
  | **All of the above** | **about 15,771** |

  Performance parts at Fleetari:
  - camshafts 1,395–1,549 mk;
  - 2-barrel carburettor 1,225 mk; 4-barrel race carburettor 7,900 mk;
  - high-output fuel pump 975 mk; high-output alternator 1,645 mk;
  - rev limiter 495 mk; brake-bias regulator 849 mk.
- **AMIS AUTO parts magazine** (1998 catalogue). You can carry it around. Shipping costs 60 mk and there is no purchase limit ([Fandom: Parts magazine](https://my-winter-car.fandom.com/wiki/Parts_magazine)). Example prices in mk:

  | Part | Price (mk) |
  |---|---|
  | Lip spoiler | 229 |
  | Rear wing | 395 |
  | Fender flares | 495 |
  | Fibreglass hood | 2,100 |
  | Rim sets of 4 | 1,550–2,845 |
  | Rally lights | 1,499 |
  | Race instrument panel | 3,890 |
  | Tachometer (budget version) | 850 (329) |
  | AFR gauge | 535 |
  | Compression tester | 179 |
  | Skid plate | 729 |
  | Rally suspension kit | 9,125 |
  | Racing harness | 650 |
  | Racing bucket seats | 5,190 |
  | Aluminium race radiator | 1,150 |
  | Safety fuel tank | 1,790 |
  | Flywheels | 1,452 / 1,830 |
  | Side pipes | 3,190 |
  | Headers | 535–649 |
  | **Whole catalogue** | **about 57,764** |
- **Classifieds magazine "Kansalaisen Marketti".**
  - It costs 15 mk at PSK and updates on Tuesdays and Fridays.
  - It holds 39 random listings; there were 21 before 16.05.2026.
  - You phone the seller, then pay and pick up at the PSK post counter. Condition is random.
  - ([Fandom: Classifieds magazine](https://my-winter-car.fandom.com/wiki/Classifieds_magazine))
  - Dexerto says deliveries take about 40–200 in-game minutes and a notice arrives in your mailbox ([Dexerto: car parts, 2 Jan 2026](https://www.dexerto.com/wikis/my-winter-car/car-parts/)).
- **Duplicates and wear.**
  - You can own unlimited duplicate parts, except the engine block, cylinder head and steering column. Fandom cites a developer stream from 26 May 2024 for this.
  - Roughly 50–60% of parts can break.
  - Rust is only visual.
  - ([Fandom: Car parts](https://my-winter-car.fandom.com/wiki/Car_parts))
- **Unreliable data.** Dexerto's full price table lists generic items such as "mechanic gloves" and contradicts itself: an oil filter is 70 mk in one place and 15 mk in another. Don't use it for balancing ([Dexerto: car parts](https://www.dexerto.com/wikis/my-winter-car/car-parts/)).

**Tools, bolts and assembly rules**
- The bolt-size table runs from **6 to 15 mm**, plus screws, clips and a spark-plug wrench ([Fandom: Bolt sizes](https://my-winter-car.fandom.com/wiki/Bolt_sizes)). Examples:

  | Part | Bolts |
  |---|---|
  | Cylinder head | 10 × 9 mm |
  | Engine block | 2 × 12 mm |
  | Gearbox | 6 × 11 mm |
  | Flywheel | 6 × 12 mm |
  | Carburettor | 5 × 9 mm |
  | Oil pan | 10 × 7 mm + 1 × 13 mm |
  | Steering rack | 4 × 9 mm + 2 × 11 mm |
  | Rear axle | 4 × 15 mm |
- **Wheels.** Since **17.09.2026** wheels use 4 × 16 mm nuts and need a **lug wrench**, which costs 35 mk at PSK. Before that they used 4 × 15 mm nuts with a spanner or ratchet, as in MSC ([Fandom: Wheel](https://my-winter-car.fandom.com/wiki/Wheel); [patch notes 17.09.2026](https://store.steampowered.com/news/app/4164420); [Fandom: Store items (PSK)](https://my-winter-car.fandom.com/wiki/Store_items_%28PSK%29)).
- Rule changes in the patch notes ([Steam patch notes](https://store.steampowered.com/news/app/4164420)):

  | Date | Change |
  |---|---|
  | 31.12.2025 | The gearbox can only be fitted after the engine block |
  | 13.03.2026 | Racier camshafts make the engine "interference" type, so mistakes can damage the valves |
  | 08.10.2026 | Some bolts can no longer be done with the ratchet, and how fast you tighten depends on the tool |
- **Workshop equipment.**
  - The parents' garage has a pit, engine hoist, floor jack and battery charger ([Fandom: Parents' house](https://my-winter-car.fandom.com/wiki/Parents%27_house)).
  - Fleetari gained a motor hoist on 08.10.2026, and floor jacks became freely movable on 09.12.2026 ([patch notes](https://store.steampowered.com/news/app/4164420); [v.261209-08](https://steamcommunity.com/app/4164420/discussions/0/572682981909490723/)).

**Tuning and setup**
- **Valves.** A stock cam has 8 valves, adjusted with a 12 mm wrench. Clearance runs on a 2–8 scale at 0.05 per scroll. Fleetari's factory settings are intake 5.75 and exhaust 6.75 ([Fandom: Tuning](https://my-winter-car.fandom.com/wiki/Tuning)).
- **Ignition timing.** The distributor turns 0.2 per scroll, and the factory value is 14.75 ([Fandom: Tuning](https://my-winter-car.fandom.com/wiki/Tuning)).
- **Mixture.** Set it with the AFR gauge: about 14–15 to pass inspection, about 15 for performance ([Fandom: Tuning](https://my-winter-car.fandom.com/wiki/Tuning)). Since 19.01.2026 a bad mixture also costs power ([patch notes 19.01.2026](https://store.steampowered.com/news/app/4164420)).
- **Dyno.** Fleetari's dyno costs 195 mk/hour ([Fandom: Fleetari](https://my-winter-car.fandom.com/wiki/Fleetari_Repair_Shop)). At launch the developer admitted not every tuning combination had been tested and asked players to use the dyno and take notes ([EA notes](https://steamcommunity.com/app/4164420/discussions/0/694248493352678508/)).
- **Springs.** Custom coil springs from Fleetari (added 12.02.2026) cost 679 mk each, with rates of 50–500 lb/in and lengths of 3–8 in ([Fandom: Service brochure](https://my-winter-car.fandom.com/wiki/Service_brochure); [patch notes](https://store.steampowered.com/news/app/4164420)).
- **Final drive.** Fleetari changes it for 1,350 mk. Standard ratios are 3.440, 3.750, 3.890 and 4.110. The stronger rear axle added on 09.12.2026 allows 4.440, 4.625, 4.880, 5.140 and 5.375 ([Fandom: Service brochure](https://my-winter-car.fandom.com/wiki/Service_brochure); [v.261209-08](https://steamcommunity.com/app/4164420/discussions/0/572682981909490723/)).
- **Anti-roll bars (Beta 18.12.2026).** Front bars come in standard and tuning versions. The developer says they have a "huge positive effect on the handling". Inspection will require a front bar later, and a rear bar will "most likely" be added ([beta changelog](https://steamcommunity.com/app/4164420/discussions/5/694280898547414231/)).
- **Assists and cosmetics.**

  | Date | Feature |
  |---|---|
  | 22.01.2026 | "Corris Grip Helper" slider (a handling assist) |
  | 17.01.2026 | Custom paint import from a layered PSD template |
  | 27.02.2026 | Interior tuning materials |
  | 09.12.2026 | Side pipes, wheel covers, whitewall tyres, a tow bar and new rims |

  ([patch notes](https://store.steampowered.com/news/app/4164420); [v.261209-08](https://steamcommunity.com/app/4164420/discussions/0/572682981909490723/))

**Fleetari's workshop services** ([Fandom: Fleetari Repair Shop](https://my-winter-car.fandom.com/wiki/Fleetari_Repair_Shop); [Fandom: Service brochure](https://my-winter-car.fandom.com/wiki/Service_brochure))
- Open Monday–Friday, 08–16, in Loppe.
- **You pay after the work, unlike MSC where you paid first.** Fleetari keeps the keys until you pay.
- Job time depends on the job: tyres are quick, while paint and bodywork are slow. Fandom bases this on a developer post from 1 Jan 2024.
- While your car is in the shop he lends you his **Bachglotz**. If you don't return it, he dumps your Rivett in a ditch.
- Brochure prices in mk:

  | Service | Price (mk) |
  |---|---|
  | Wheel alignment | 495 |
  | Brake check | 1,230 |
  | Block repair | 2,915 |
  | Reset to factory spec | 1,290 |
  | Engine tuning | 4,065 |
  | Windscreen | 2,110 |
  | Suspension straightening | 4,500 |
  | Roll cage (removal) | 5,500 (790) |
  | Door safety nets | 450 |
  | N2O refill | 850 |
  | Limited-slip differential | 2,120 |
  | Body repair | 8,750 |
  | Paint: regular / metallic / custom artist / GT special | 10,150 / 18,950 / 21,700 / 13,900 |
  | Tyres | 439–960 per tyre depending on type, plus 50 mk fitting per tyre |
- Patch additions ([patch notes](https://store.steampowered.com/news/app/4164420)):

  | Date | Change |
  |---|---|
  | 11.01.2026 | 15 mk service fee |
  | 17.01.2026 | Rev limiter fitting |
  | 16.02.2026 | Painting the fibreglass hood |
  | 13.03.2026 | Brake-bias regulator |
- Scrap container: Fleetari pays scrap prices that are shown on Teletext page 175 and change on weekdays at 10:00 ([Fandom: Fleetari](https://my-winter-car.fandom.com/wiki/Fleetari_Repair_Shop)).

**Inspection** ([Fandom: Nolla inspection shop](https://my-winter-car.fandom.com/wiki/Nolla_inspection_shop))
- The Nolla shop replaces MSC's Lindell shop. It is open Monday–Friday, 08–16.

| Type | Price | Checks | Plates | Valid for |
|---|---|---|---|---|
| Standard | **349 mk** | Roadworthiness, emissions, warning triangle, spare tyre, body damage | 6 characters | **28 days** |
| Historic (museum) | **749 mk** | Car matches its VIN-correct factory spec | Black with white text, 5 characters | **56 days** |

- A reminder letter arrives 7 days before the inspection expires.
- Dated rule changes ([patch notes](https://store.steampowered.com/news/app/4164420); [v.261209-08](https://steamcommunity.com/app/4164420/discussions/0/572682981909490723/)):

  | Date | Change |
  |---|---|
  | 06.01.2026 | Warning triangle added |
  | 21.01.2026 | Museum inspection restored |
  | 23.01.2026 | A ruler measures tyre condition |
  | 26.01.2026 | Door safety nets fail road inspection |
  | 09.12.2026 | Museum inspection requires the new GT rear axles (old saves keep passing) |
- At launch the developer warned that the historic inspection was less accurate than planned ([EA notes](https://steamcommunity.com/app/4164420/discussions/0/694248493352678508/)).

**How the Rivett behaves in the cold**
- **Carburettor fuel.** The carburettor has a hidden fuel value from 0 to 30. Above 17.75 the car won't start below 0 °C. The fix is to crank for 4–5 s with throttle, then use the choke. Cold starts are reliable down to about −26 °C, and a warm garage helps ([Fandom: Cold start](https://my-winter-car.fandom.com/wiki/Cold_start)).
- Since 17.09.2026 fuel in the secondary chamber evaporates, so cranking takes longer ([patch notes](https://store.steampowered.com/news/app/4164420)).
- **Battery.** Saving the game in the cold drains power for accessories ([Fandom: Corris Rivett](https://my-winter-car.fandom.com/wiki/Corris_Rivett)). A battery left outside below about −22 °C when you save dies ([Fandom: Battery](https://my-winter-car.fandom.com/wiki/Battery)).
- Only the Sorbet has a **block heater** ([Fandom: Block heater](https://my-winter-car.fandom.com/wiki/Block_heater)).

**Rivett vs Satsuma**

| | MSC Satsuma AMP | MWC Corris Rivett |
|---|---|---|
| How you get it | Your father's car, already at home | Bought for 500 mk as a shell, then transported |
| Real basis | Datsun 100A / Nissan Cherry E10 | Ford Taunus TC1 |
| Drive and engine | FWD, 1.0 L OHV, about 45 hp (GT about 65 hp) | RWD, 2.0 SOHC, about 98–99 hp |
| Weight and tank | 670 kg, 36 L | About 1,015 kg (unconfirmed), 54 L |
| Gearbox | 4-speed manual | 4-speed manual, 3-speed automatic or 5-speed |
| Variants | AMP and GT (GT added in 2019) | Random year and trim (L, LX, SLX, GT), decoded by VIN |
| Wheel nuts | 4 × 15 mm with spanner or ratchet | 4 × 16 mm with a lug wrench (since Sep 2026) |
| Inspection | Lindell's shop | Nolla shop, with a standard (349 mk) and a historic (749 mk) route |

Sources: [MSC Fandom: Satsuma AMP](https://my-summer-car.fandom.com/wiki/Satsuma_AMP); [Fandom: Corris Rivett](https://my-winter-car.fandom.com/wiki/Corris_Rivett); [dealer sheet](https://www.amistech.com/mwc/dealersheet.html); [Fandom: Wheel](https://my-winter-car.fandom.com/wiki/Wheel).

### Inferences
- The Rivett is designed so that it is **unpleasant as a daily car in deep cold**: no block heater, a cold-start penalty and battery death below about −22 °C. That keeps the Sorbet useful and makes a heated garage valuable. It also explains why the rentable garage arrived as late-game content.
- The trim, VIN and dealer-sheet system is cheap content with high depth. It is a data table of which part variants are "correct", and it creates a collector or restorer goal on top of "make it run".
- The total cost of new engine internals (about 15.8k mk) against a weekly salary of 2.5–3.7k mk means a full engine rebuild costs roughly 4–6 weeks of wages. That pushes players toward the used classifieds and flea-market parts. *(Inference from the prices above.)*

### Gaps
- No primary source gives exact Rivett specs (power, weight, top speed). All figures are community figures.
- The exact number of parts and bolts (store: almost 200; Fandom: over 100) was not checked against game files.
- I didn't find whether oil viscosity (0W-30, 5W-40, 10W-60 are sold) changes cold starts. A Fandom "Motor oil guide" exists but reads as generic and was not used.

---

## 3. Winter mechanics

### Takeaway
Winter is built as one connected system around **ambient temperature**. It drives:
- your body temperature and whether you can sleep;
- clothing choice and sweating;
- home heating and electricity cost;
- frozen pipes, car windows, batteries and carburettors;
- tyre wear and grip;
- how many firewood orders arrive;
- whether police checkpoints appear.

Driving takes place on snow-covered gravel, polished-ice asphalt and a frozen lake, with studded, M+S or rally tyres. Days are short: dark by about 15–16 and light again around 08–09. The weather now has a 7-day forecast on Teletext.

What is **not** simulated:
- snow piling up on the ground or on cars;
- snow ploughing or shovelling (nothing found);
- falling through the ice (planned);
- fog (not planned).

### Cited findings

**Body temperature** ([Fandom: Player attributes](https://my-winter-car.fandom.com/wiki/Player_attributes))
- The temperature bar is visible. Its colour shows the outside temperature, not your clothing:
  - blue: very cold;
  - violet;
  - magenta: about −12 °C;
  - pink: about −5 °C;
  - red: warm.
- **You can't sleep if the room is below 7 °C.**
- From about **−25 °C**, clothing alone is not enough outdoors. From **−35 °C** you lose heat outside no matter what you wear or do. The game can reach **−50 °C**.
- Things that warm you: heated buildings, a warm car, a fire, being drunk and a hot shower ([Fandom](https://my-winter-car.fandom.com/wiki/Player_attributes); [Into Indie body temperature guide, 2 Jan 2026](https://intoindiegames.com/walkthroughs/tips-tricks/my-winter-car-body-temperature-guide/)).
- Into Indie adds that moving warms you and that body weight matters. It also says hypothermia can kill in about **10–15 minutes** (not a developer figure) ([Into Indie](https://intoindiegames.com/walkthroughs/tips-tricks/my-winter-car-body-temperature-guide/)).
- Hypothermia is a cause of death ([Fandom: Death](https://my-winter-car.fandom.com/wiki/Death)).
- The retirement home is open 24/7 and is heated, so you can warm up there if your power is cut ([Fandom: Retirement home](https://my-winter-car.fandom.com/wiki/Retirement_home)).

**Clothing and sweat**
- **Clothing.** There are three outfits: indoor (no extra layer), winter jacket and winter coverall. They start in the apartment hallway. Press F to put one on, or look down and press F to take it off. The helmet also counts as clothing ([Fandom: Clothing](https://my-winter-car.fandom.com/wiki/Clothing)).
- **Sweat** is new:
  - Being too warm, for example wearing outdoor gear indoors, makes you sweat. Sweat then makes you cool faster outside.
  - A shower removes sweat. A sauna maxes it out.
  - The developer described this on Steam in April 2022, as quoted by Fandom ([Fandom: Player attributes](https://my-winter-car.fandom.com/wiki/Player_attributes)).

**Heating your home**
- **Apartment radiators** have a dial from 10 to 30 (default 20) and need about **2 in-game hours** to warm up. You must heat the apartment or the parents' house to sleep there ([Fandom: Radiators](https://my-winter-car.fandom.com/wiki/Radiators)).
- **Parents' house.** There is no rent, but heating options and risks differ ([Fandom: Parents' house](https://my-winter-car.fandom.com/wiki/Parents%27_house)):
  - an **electric heater** warms the whole house but costs a lot;
  - a **brick fireplace** burns firewood, heats more slowly and only partly, and carries a fire risk.
  - If the house stays unheated the **pipes freeze**. That disables the electric heaters until you thaw the house with the fireplace.
- **Insulation tuning.** House and apartment insulation was raised on 06.01.2026 and lowered again on 30.03.2026 ([patch notes](https://store.steampowered.com/news/app/4164420)).
- **Electricity bills.**
  - Since 17.09.2026 a bill arrives **weekly** for each home, and unpaid bills cut the power ([patch notes 17.09.2026](https://store.steampowered.com/news/app/4164420); [Fandom: Electricity bill](https://my-winter-car.fandom.com/wiki/Electricity_bill)).
  - Into Indie adds that each home also has a phone bill. An unpaid phone bill blocks outgoing calls and taxi customers. Its tips: turn radiators down, switch them off in unused rooms and heat only the room you sleep in ([Into Indie bills guide, 2 Jan 2026](https://intoindiegames.com/walkthroughs/tips-tricks/my-winter-car-how-to-lower-electricity-and-phone-bills/)).
  - For comparison, MSC billed every 4 real hours and cut power 6 real hours after the last payment ([MSC Fandom: Electricity bill](https://my-summer-car.fandom.com/wiki/Electricity_bill)).
- **Home dangers.** House fires are a cause of death ([Fandom: Death](https://my-winter-car.fandom.com/wiki/Death)). **Carbon-monoxide poisoning**, which can kill, was added on 04.05.2026 ([patch notes](https://store.steampowered.com/news/app/4164420)). Fandom notes that the rentable garage's ventilation removes the CO risk from running vehicles inside it ([Fandom: Rentable garage](https://my-winter-car.fandom.com/wiki/Rentable_garage)). The Corris's CO output was fixed in v.261209-08 ([v.261209-08](https://steamcommunity.com/app/4164420/discussions/0/572682981909490723/)).

**Saunas**
- There is an electric sauna in the parents' house and a wood-fired sauna at the island cottage.
- One bucket of water gives 13 throws onto the stones, and stress drops step by step.
- Saunas warm up more slowly in the cold.
- ([Fandom: Sauna](https://my-winter-car.fandom.com/wiki/Sauna))
- Since 08.01.2026 the sauna temperature is separate from the house temperature ([patch notes](https://store.steampowered.com/news/app/4164420)).
- Sitting in a sauna sharply increases Problem/thirst and can kill within minutes ([Fandom: Player attributes](https://my-winter-car.fandom.com/wiki/Player_attributes)).

**Car heat**
- **Sorbet equipment.** The Sorbet has:
  - a block heater that plugs in at the apartment car park and at Teffelgren, and adds to the electricity bill;
  - a choke;
  - a heated rear window and a blower.

  ([Fandom: Block heater](https://my-winter-car.fandom.com/wiki/Block_heater); [Fandom: Sorbet](https://my-winter-car.fandom.com/wiki/Sorbet))
- **Heater fixes.** Sorbet block heater efficiency was raised on 31.12.2025, and the Sorbet and taxi idling with no heat was fixed on 12.01.2026 ([patch notes](https://store.steampowered.com/news/app/4164420)).
- A **cardboard grille cover** that keeps the radiator warm was added on 16.02.2026 ([patch notes](https://store.steampowered.com/news/app/4164420); [Fandom: Grille cover](https://my-winter-car.fandom.com/wiki/Grille_cover)).
- Since 17.09.2026 a car with **no windscreen** gets extra cold ([patch notes](https://store.steampowered.com/news/app/4164420)).
- The Kekmet's heater turns on by itself based on engine temperature ([Into Indie vehicles](https://intoindiegames.com/walkthroughs/tips-tricks/my-winter-car-guide-all-vehicles/)).
- The moped is the coldest vehicle ([Fandom: Jonnez ES](https://my-winter-car.fandom.com/wiki/Jonnez_ES)).

**Frozen windows and the ice scraper**
- Car windows are iced over when you load a save or wake up. Since 08.10.2026 they can also freeze while you sleep ([patch notes](https://store.steampowered.com/news/app/4164420)).
- At launch you scraped by holding the left mouse button and moving the mouse. With the window heater and blower on it goes much faster ([Gamepressure](https://www.gamepressure.com/newsroom/how-to-start-a-car-in-my-winter-car-mwc-step-by-step-guide-from-s/z98b78); [Into Indie part 1](https://intoindiegames.com/walkthroughs/my-winter-car-walkthrough-part-1/)).
- An **ice scraper** was added on 15.04.2026. It costs 39.95 mk, and one comes in the Sorbet's boot ([Fandom: Ice scraper](https://my-winter-car.fandom.com/wiki/Ice_scraper); [patch notes](https://store.steampowered.com/news/app/4164420)).
- The Sorbet's heated rear window melts the ice in about **1 in-game hour, about 5 real minutes** ([Fandom: Sorbet](https://my-winter-car.fandom.com/wiki/Sorbet)).

**Cold starts, batteries and fluids**
- **Sorbet start routine:** unplug the block heater, pull the choke, add gas and turn the key, then switch on the blower and window heater ([NeonLights](https://www.neonlightsmedia.com/blog/my-winter-car-beginner-guide-survival-start); [Gamepressure](https://www.gamepressure.com/newsroom/how-to-start-a-car-in-my-winter-car-mwc-step-by-step-guide-from-s/z98b78)). NeonLights says forgetting the block heater is the usual reason the car won't start, because the oil freezes (community claim) ([NeonLights](https://www.neonlightsmedia.com/blog/my-winter-car-beginner-guide-survival-start)).
- **Batteries.**
  - A battery costs 495 mk at PSK. It dies if left outside below about −22 °C when you save. A charger sits in the parents' garage ([Fandom: Battery](https://my-winter-car.fandom.com/wiki/Battery)).
  - Batteries can be thrown away at Fleetari or the landfill since 14.01.2026, and the Corris battery's temperature limit was changed on 11.01.2026 ([patch notes](https://store.steampowered.com/news/app/4164420)).
  - Into Indie lists the drains as sitting with the ignition on, lights and the blower. Cold weakens a battery, and saving and reloading temporarily restores it ([Into Indie battery guide, 2 Jan 2026](https://intoindiegames.com/walkthroughs/tips-tricks/my-winter-car-how-battery-works-and-stop-battery-drain/)).
- **Diesel vehicles.** The taxi and the Gifu truck have glow plugs ([Fandom: Machtwagen](https://my-winter-car.fandom.com/wiki/Machtwagen); [Fandom: Gifu](https://my-winter-car.fandom.com/wiki/Gifu)).
- **Fuel oil.** Cheap fuel oil is illegal in road diesel. Since 04.05.2026 police checkpoints test the taxi for it ([Fandom: Fuel](https://my-winter-car.fandom.com/wiki/Fuel); [patch notes](https://store.steampowered.com/news/app/4164420)).
- **Motor oils** are sold in three grades: 0W-30 (125 mk), 5W-40 (109 mk) and 10W-60 (89 mk) ([Fandom: Store items (PSK)](https://my-winter-car.fandom.com/wiki/Store_items_%28PSK%29)). The choice of oil was added on 15.04.2026 ([patch notes](https://store.steampowered.com/news/app/4164420)).

**Snow and ice driving: tyres and grip**
- **Tyre law.** Fandom references the Finnish winter-tyre requirement from 1 Nov to 31 Mar ([Fandom: Wheel](https://my-winter-car.fandom.com/wiki/Wheel)).
- **Tyre types** ([Fandom: Wheel](https://my-winter-car.fandom.com/wiki/Wheel); [Fandom: Service brochure](https://my-winter-car.fandom.com/wiki/Service_brochure)):

  | Tyre | Notes | Fleetari price per tyre |
  |---|---|---|
  | Standard studded | | 439–499 mk |
  | Gommer Gobra Leopard M+S | | 515–595 mk |
  | EURopeiska studded rally | Fails road inspection, wears fast | 895–960 mk |
  | Gobra Classic whitewall | Added 09.12.2026 | 615 mk |
  | Summer tyres | | — |
  | Used tyres | | — |
  | Nuijapoika premium studded | Classifieds only; a parody of the Hakkapeliitta | — |
- **Grip by surface.** Dirt roads grip best. The asphalt highway is the worst, because the ice is polished. The frozen lake is similar to the highway ([Fandom: Wheel](https://my-winter-car.fandom.com/wiki/Wheel)).
- **Grip and wear changes** ([patch notes](https://store.steampowered.com/news/app/4164420); [v.261209-08](https://steamcommunity.com/app/4164420/discussions/0/572682981909490723/)):

  | Date | Change |
  |---|---|
  | 15.04.2026 | Tractor grip on hard ice greatly reduced |
  | 04.05.2026 | EURopeiska durability greatly reduced |
  | 08.10.2026 | **Colder air means more tyre wear** |
  | 09.12.2026 | M+S grip on asphalt raised |
  | v.261209-08 | EURopeiska grip raised |
- **Rally tyre rules** (since 11.01.2026). The Junior class must use Standard studded or M+S tyres; the Amateur class uses EURopeiska ([patch notes](https://store.steampowered.com/news/app/4164420)).
- **Sandbags.** A 50 kg sandbag costs 65 mk and is used as ballast for traction. It has been sold at PSK since 09.12.2026 ([Fandom: Sandbag](https://my-winter-car.fandom.com/wiki/Sandbag); [v.261209-08](https://steamcommunity.com/app/4164420/discussions/0/572682981909490723/)). Sandbags already appeared in the developer's August 2025 stream ([MRom stream archive, 22 Aug 2025](https://www.youtube.com/watch?v=M-GrUnhPkh0)).
- **Driving assists:**
  - Corris Grip Helper (22.01.2026);
  - automatic "crawl" for automatic gearboxes (12.02.2026);
  - an automatic Corris will only start in P or N (15.04.2026);
  - less rear-wheel lock-up under braking with the automatic (09.12.2026).

  ([patch notes](https://store.steampowered.com/news/app/4164420))

**Daylight**
- It gets dark around **15:00–16:00** and light around **08:00–09:00**. The sun stays low, and the stars give some light at night ([Fandom: Time](https://my-winter-car.fandom.com/wiki/Time)).
- The Drive says there are at most about 6 hours of sunlight ([The Drive](https://www.thedrive.com/news/the-sequel-to-the-internets-favorite-finnish-car-building-life-simulator-is-now-available)).
- The Moon was added on 17.02.2026 ([patch notes](https://store.steampowered.com/news/app/4164420)).
- Northern lights are **Planned** ([Fandom: Upcoming features](https://my-winter-car.fandom.com/wiki/Upcoming_features)).

**Weather and forecasts**
- **At launch** the weather was a simplified, harsh test version. The plan was a forecast up to a week ahead, with harsh conditions made rarer ([EA notes](https://steamcommunity.com/app/4164420/discussions/0/694248493352678508/)).
- **22.01.2026:** a new weather model with a **7-day forecast on Teletext page 188** ([patch notes](https://store.steampowered.com/news/app/4164420)).
  - Fandom says page 188 is the local forecast and page 189 a radar map.
  - Teletext shows three states: clear, cloudy and snowfall. Snowstorms and blizzards also exist but are barely documented, and Teletext doesn't tell them apart.
  - Snowfall reduces visibility, and the wipers struggle.
  - ([Fandom: Weather](https://my-winter-car.fandom.com/wiki/Weather))
- **Later changes** ([patch notes](https://store.steampowered.com/news/app/4164420)):

  | Date | Change |
  |---|---|
  | 04.05.2026 | TV picture gets static in rain |
  | 17.09.2026 | Weather generation tweaked; **police checkpoints don't appear below −20 °C** |
- **Possible current issue (Unverified).** A busy Steam thread in December 2026 is titled "Global temperature cant go below -10" ([Steam forum](https://steamcommunity.com/app/4164420/discussions/)). It is user-reported and unconfirmed.
- **Firewood demand** rises when it is colder ([Fandom: Chopping and delivering firewood](https://my-winter-car.fandom.com/wiki/Chopping_and_delivering_firewood)).

**Not simulated (yet)**
- Snow doesn't pile up on cars or change the terrain, and fog is not planned ([Fandom: Weather](https://my-winter-car.fandom.com/wiki/Weather)).
- Falling through lake ice is planned but not implemented ([Fandom: Upcoming features](https://my-winter-car.fandom.com/wiki/Upcoming_features)).
- Snowballs are not implemented ([Fandom: Snowball](https://my-winter-car.fandom.com/wiki/Snowball)).
- There is no fishing at the cottage ([Fandom: Cottage](https://my-winter-car.fandom.com/wiki/Cottage)).

### Inferences
- Snow is purely visual (static), while **temperature carries the gameplay**. That is a cheap and effective trade-off: no deformable snow, but cold has consequences for everything.
- The balance changes after launch all eased early frustration:
  - a forecast and rarer harsh weather;
  - more insulation, later partly rolled back;
  - a grip assist;
  - an ice scraper;
  - no checkpoints in extreme cold.

  The launch tuning was probably too punishing, which fits PC Gamer's framing.
- Several winter mechanics are **chores with a skill element**: scraping, choke timing, plugging in the block heater, and setting the radiators before you sleep. They work because they block what you want to do (driving, sleeping), not because they are fun in themselves.

### Gaps
- Exact heat-loss rates, insulation values per clothing item and how fast vehicles warm up are not documented anywhere I found.
- Whether coolant can freeze, diesel can gel or tyre pressure changes with temperature: no source found.
- Snow clearing (plough jobs, shovels): no evidence either way.
- What the "Global temperature" complaint means (a bug, or a side effect of the Sep 2026 weather tweaks).

---

## 4. Survival needs, death, saving, controls and quality of life

### Takeaway
The needs bars from MSC mostly remain, with three twists:
1. **Thirst becomes "Problem"**, driven by hidden alcoholism.
2. **Temperature and sweat** are new visible bars.
3. Fatigue builds about **1.5× faster** than in MSC.

Dirtiness still exists but is hidden and has no effect. Money is split between cash and a bank account. Permadeath is chosen when you start a game. Saving skips at most 1 in-game hour (MSC skipped 2). Achievements, extra settings and many small conveniences arrived during Early Access.

### Cited findings

**HUD bars**

| Bar | MSC | MWC |
|---|---|---|
| Weekday | Yes | Yes |
| Thirst | Thirst | **Problem**, renamed Thirst once alcoholism reaches 0 |
| Hunger, Stress, Urine, Fatigue | Yes | Yes |
| Dirtiness | Visible (flies; Suski won't date you) | Hidden, no effect |
| Temperature | — | **New** |
| Sweat | — | **New** |
| Money | Cash only | Cash on the HUD plus a bank balance shown at the ATM |
| Mortal | Shown if permadeath is on | Shown above Problem if permadeath is on |

Sources: [Fandom: Player attributes](https://my-winter-car.fandom.com/wiki/Player_attributes); [MSC Fandom: Player attributes](https://my-summer-car.fandom.com/wiki/Player_attributes); [Into Indie stats guide](https://intoindiegames.com/walkthroughs/tips-tricks/my-winter-car-all-player-stats-and-how-to-fix-them/).

**Problem and alcoholism** ([Fandom: Player attributes](https://my-winter-car.fandom.com/wiki/Player_attributes))
- Hidden alcoholism starts at 150%. While it is high, water and other soft drinks can't bring Problem below about 90%. Below that, they can't bring it below the alcoholism level.
- Death comes at 200% Problem, with a "dehydration" death message.
- What lowers alcoholism:
  - time, sped up a lot by bolting the Rivett's engine together;
  - blacking out from drinking;
  - a very high thirst state (195%+), which is hard to exploit.
- One drink after you are cured can send alcoholism back to 150%.
- **Sources disagree on the bars:**
  - NeonLights lists Thirst as carried over from MSC and Problem as a new bar ([NeonLights](https://www.neonlightsmedia.com/blog/my-winter-car-beginner-guide-survival-start)).
  - Into Indie says Problem replaces thirst and that water does nothing ([Into Indie stats](https://intoindiegames.com/walkthroughs/tips-tricks/my-winter-car-all-player-stats-and-how-to-fix-them/)).
  - Fandom's detailed description fits both: water is weak while alcoholism is high, and the bar becomes Thirst at 0.

**Hunger and food**
- Hunger and thirst can drop to −200%, and you die at around 170% ([Fandom: Food and drink](https://my-winter-car.fandom.com/wiki/Food_and_drink)).
- Food spoils outside the fridge: sausages, macaroni, pizza, moose meat and milk ([Fandom: Food and drink](https://my-winter-car.fandom.com/wiki/Food_and_drink)).
- **Example items** ([Fandom: Food and drink](https://my-winter-car.fandom.com/wiki/Food_and_drink)):

  | Item | Price | Effect |
  |---|---|---|
  | Sausages (pack) | 10.95 mk | −100 hunger |
  | Pizza | 9.95 mk | −50 hunger |
  | PSK hamburger meal | 25 mk | |
  | PSK jumbo cheese meal | 37 mk | Its burger gives −120 hunger and −89 stress |
  | Meatballs | 65 mk | −101 hunger, −68 stress |
  | Grilled moose | Free | −150 hunger, −40 stress |
  | Tap or well water | Free | −100 thirst, +100 urine |
- **Moose.** Moose cross the roads late at night and early in the morning. An axe gets you meat, which must be grilled or it rots ([Fandom: Moose](https://my-winter-car.fandom.com/wiki/Moose)).
- **Launch problem.** PSK's burger and à la carte meals were disabled on 30.12.2025 because they caused crashes, and later fixed ([patch notes](https://store.steampowered.com/news/app/4164420)).

**Stress, urine and fatigue** ([Fandom: Player attributes](https://my-winter-car.fandom.com/wiki/Player_attributes))
- **What lowers stress:**
  - driving above 120 km/h;
  - chopping firewood;
  - winning a rally or passing inspection;
  - swearing (N), the sauna, alcohol, coffee and energy drinks;
  - grilled meat and PSK counter meals;
  - being on the island;
  - smoking.
- **What raises stress:** tickets, failing inspection, losing at Ventti, hangovers, and time passing. Smoking raises the hidden stress rate (default 1.2).
- **Urine.** Press P to urinate. A full bladder that bursts kills you. Urinating on live electronics electrocutes you ([Fandom: Death](https://my-winter-car.fandom.com/wiki/Death)).
- **Fatigue.**
  - Places to sleep: the apartment bed, the parents' bed, a sofa in a heated place, the cottage sofa and the Gifu's cab.
  - The hidden fatigue rate defaults to **1.5, against 0.98 in MSC** (about 1.5× faster) ([MSC Fandom: Player attributes](https://my-summer-car.fandom.com/wiki/Player_attributes)).
  - Coffee causes addiction, and overtiredness causes blackouts: shake the mouse to wake up.
- **Energy drinks.** Drinking about 15 cans quickly kills you. The overdose was added on 17.09.2026 ([Fandom: Death](https://my-winter-car.fandom.com/wiki/Death); [patch notes](https://store.steampowered.com/news/app/4164420)).

**Hidden stats** ([Fandom: Player attributes](https://my-winter-car.fandom.com/wiki/Player_attributes))
- **Drunkenness.**
- **Weight.** It starts at **83 kg, against 79 kg in MSC**, and you can check it on the scale in the parents' house. It affects walking speed, thirst, alcohol tolerance and vehicle physics.
- **Dirtiness.** No effect.
- **Net income.** Used to work out day fines.

**Death**
- **Causes** ([Fandom: Death](https://my-winter-car.fandom.com/wiki/Death)):
  - crashes, the train, drowning in sewage;
  - electrocution (the phone in a thunderstorm, wiring with the battery connected, fuses with the power on, urinating on electronics);
  - dehydration, starvation, a burst bladder, hypothermia or stress;
  - Pena's drunk driving;
  - smoking while refuelling, or a house fire;
  - being hit by NPC cars;
  - jail-related deaths and using the axe while drunk;
  - log-cutter accidents;
  - **carbon-monoxide poisoning**, an **energy-drink overdose** and the **hydrocopter propeller**.
- **Death screen.** A newspaper front page, "Rykiperän Sanomat", is shown with the song "Päättymätön syys" ([Fandom: Death](https://my-winter-car.fandom.com/wiki/Death)).

**Permadeath and saving**
- **Permadeath** is optional and can't be changed later ([Fandom: Death](https://my-winter-car.fandom.com/wiki/Death); [patch notes 30.12.2025](https://store.steampowered.com/news/app/4164420)):
  - You choose it when you create a new game, and the HUD then shows "Mortal".
  - A permadeath death **deletes the save**. Save deletion was implemented on 30.12.2025, a day after launch.
  - You get an autopsy report.
  - Since the 09.12.2026 fix, your gravestone appears in the graveyard ([v.261209-08](https://steamcommunity.com/app/4164420/discussions/0/572682981909490723/)).
  - The store calls MWC a "first-person survival game with Permanent Death feature" ([Steam store](https://store.steampowered.com/app/4164420/My_Winter_Car/)).
- **Without permadeath** you respawn at the church, as in MSC ([Fandom: Church](https://my-winter-car.fandom.com/wiki/Church)).
- **Save points** are toilets, for example in the apartment and the rentable garage. Fandom also lists a toilet at the landfill. You can't save at the factory toilet ([Fandom: Apartment](https://my-winter-car.fandom.com/wiki/Apartment); [Fandom: Rentable garage](https://my-winter-car.fandom.com/wiki/Rentable_garage); [Fandom: Landfill site](https://my-winter-car.fandom.com/wiki/Landfill_site); [Fandom: Main job](https://my-winter-car.fandom.com/wiki/Main_job)).
- **Saving and the clock.**
  - Saving moves the clock forward by **up to 1 hour** in MWC, against 2 hours in MSC ([Fandom: Time](https://my-winter-car.fandom.com/wiki/Time); [MSC Fandom: Time](https://my-summer-car.fandom.com/wiki/Time)).
  - Since 21.01.2026, saving between 23:00 and 00:00 no longer moves the clock ([patch notes](https://store.steampowered.com/news/app/4164420)).
  - On 23.01.2026 a safeguard was added against deadly low-speed crashes ([patch notes](https://store.steampowered.com/news/app/4164420)).
- **Save files** live in `%userprofile%\AppData\LocalLow\Amistech\My Winter Car`, split across several files ([Destructoid editor guide](https://www.destructoid.com/how-to-use-the-my-winter-car-editor-and-modify-game-data/)).

**Controls and interaction** (keyboard defaults from [Into Indie controls, 1 Jan 2026](https://intoindiegames.com/walkthroughs/tips-tricks/my-winter-car-all-keyboard-mouse-controls/))

| Context | Keys |
|---|---|
| On foot | F use or equip, Enter driving mode, Space jump, Shift run, Ctrl zoom, C crouch, Q reach, E lean, N swear, K gesture or talk, H hit, J push (to get unstuck), M middle finger, P urinate, O hitchhike, I smoke, U wristwatch, 1 hand mode, 2 car-tool mode |
| Vehicle | Space handbrake, G/B shift up/down, X clutch, R gearbox range, L lights, comma high beam, arrow keys blinkers, slash wipers, T boost |
| System | F1/Esc settings, F2 hide HUD, F3 mirrors, F5 reload car skin, F9 TV camera |

- Auto-clutch is on by default ([NeonLights](https://www.neonlightsmedia.com/blog/my-winter-car-beginner-guide-survival-start)).
- The store promises limited support for steering wheels and shifters ([Steam store](https://store.steampowered.com/app/4164420/My_Winter_Car/)).
- Most bindings can be changed in the settings ([Into Indie controls](https://intoindiegames.com/walkthroughs/tips-tricks/my-winter-car-all-keyboard-mouse-controls/)).
- **Settings named in the patch notes:**
  - Normalize controls;
  - Clutch Bite Point;
  - Headbob;
  - Corris Grip Helper (22.01.2026);
  - Blinker auto-return (08.10.2026).

  ([patch notes](https://store.steampowered.com/news/app/4164420); [v.261209-08](https://steamcommunity.com/app/4164420/discussions/0/572682981909490723/))

**Quality-of-life additions during Early Access** ([patch notes](https://store.steampowered.com/news/app/4164420); [v.261209-08](https://steamcommunity.com/app/4164420/discussions/0/572682981909490723/))

| Date | Change |
|---|---|
| 14.01.2026 | Batteries can be thrown away |
| 23.01.2026 | Ruler to check tyre condition |
| 13.03.2026 | Look up to take off the helmet |
| 23.03.2026 | The computer can be placed at the house or the apartment |
| 30.03.2026 | Garbage container at the apartment |
| 15.04.2026 | No post on weekends (a rule rather than a convenience) |
| 08.10.2026 | Automatic garage door at Fleetari |
| 09.12.2026 | Floor jacks movable; Fleetari's car-lift position is saved |

**Achievements.** There were none at launch ([EA notes](https://steamcommunity.com/app/4164420/discussions/0/694248493352678508/)). The first batch came on 13.03.2026 ([patch notes](https://store.steampowered.com/news/app/4164420)). Fandom counts **67** in three groups ([Fandom: Achievements](https://my-winter-car.fandom.com/wiki/Achievements)):
- permadeath ("mortal") only;
- non-permadeath;
- computer and diskette games.

**Importing an MSC save** ([Fandom: Importing your MSC Save](https://my-winter-car.fandom.com/wiki/Importing_your_MSC_Save))
- Before starting a new game, copy the MSC save file `defaultES2File.txt` into the MWC save folder.
- It carries over small things:
  - Sorbet marker lights;
  - hand tattoos;
  - a computer in the apartment's spare room;
  - losing the Gifu if the uncle sold it in MSC;
  - rally trophies from `trophies.txt` (since 10.02.2026);
  - access to Ritoranta's cabin (fixed 13.03.2026).
- The CD-player import was removed on 30.03.2026.
- Money does **not** carry over ([Fandom: Markka](https://my-winter-car.fandom.com/wiki/Markka)).

### Inferences
- **Problem** is a clever reuse of the MSC thirst code. One hidden variable (alcoholism) turns a maintenance bar into a story arc and an addiction loop.
- With faster fatigue and long nights, players sleep through the dark. Combined with the sleeping rules (a warm room, frozen windows in the morning), each day starts with a defined chore sequence.
- Making permadeath an opt-in choice at setup, with an extra achievement set for it, is a cheap way to serve both hardcore and casual players.

### Gaps
- Exact per-tick rates for the MWC bars (MSC's are documented as % per 45 s; for MWC only the hidden rate defaults are documented).
- Whether a whole in-game day still equals 2 real hours. It is likely: the window de-icing figure, 1 in-game hour ≈ 5 real minutes, matches MSC's 12× clock. No source states it outright.
- Full key-binding list for gamepads and wheels.

---

## 5. World: map, places, services and returning faces

### Takeaway
MWC reuses MSC's Alivieska map: the same paper map of about 4.2 × 3.3 km and the same towns (Peräjärvi, Loppe, Rykipohja). Winter changes how places are used:
- the lake freezes into ice roads, an island you can drive to and an ice-racing track;
- the airfield (MSC's drag strip) is snowed in;
- the beach and swimming are gone.

New or repurposed businesses:
- the 24/7 **PSK** service station (replaces Teimo's shop as the main store);
- the **Teffelgren** packaging plant (the main employer, in MSC's Kotimuoti factory building);
- the **Nolla** inspection shop;
- a **flea market**;
- a **retirement home**;
- a **ski hill** with a rally stage;
- an **auction** and a **rentable garage** (Dec 2026).

### Cited findings

**Map size and layout**
- The in-game map is the same 1989 printout as in MSC and covers about **4.2 × 3.3 km**. It doesn't show new buildings (PSK, the retirement home) or the ice roads ([Fandom: Map](https://my-winter-car.fandom.com/wiki/Map)).
- The store promises "dozens of kilometers" of snowy forest roads, icy highways and lake ice roads ([Steam store](https://store.steampowered.com/app/4164420/My_Winter_Car/)).
- **Highway** ([Fandom: Highway](https://my-winter-car.fandom.com/wiki/Highway)):
  - a loop of about **13 km**;
  - speed limit **80 km/h** (70 for the Gifu, 40 for the moped);
  - speed cameras.

  A fan site also gives about 13 km ([mywintercar-com.pages.dev](https://mywintercar-com.pages.dev/patch-notes), low reliability).
- **Frozen lake.** The island cottage can be reached on foot or by car instead of by boat ([Fandom: Island](https://my-winter-car.fandom.com/wiki/Island)). The ice track sits on the lake ([Fandom: Ice track](https://my-winter-car.fandom.com/wiki/Ice_track)).

**Locations, new or changed**

| Place | What it does in MWC | Source |
|---|---|---|
| **Apartment**, Kirkkotie 4 A 6, Peräjärvi | Home base. Rent 525 mk/week. Toilet for saving, shower, kilju bucket, TV and stereo, fridge, stove. Block-heater socket in the car park. | [Fandom: Apartment](https://my-winter-car.fandom.com/wiki/Apartment) |
| **Parents' house**, Kesselinperä | No rent, but higher heating cost. Heated garage with pit, hoist, jack and charger. Electric sauna, scale, computer desk. Pipes freeze if unheated. | [Fandom: Parents' house](https://my-winter-car.fandom.com/wiki/Parents%27_house) |
| **Island cottage** | Wood sauna, fireplace, grill. No fishing. | [Fandom: Cottage](https://my-winter-car.fandom.com/wiki/Cottage) |
| **PSK "Peräportti"** | 24/7 rest stop: fuel, food court, shop, post office, gambling machines, ATM, job notice board. A parody of the ABC station chain. | [Fandom: PSK](https://my-winter-car.fandom.com/wiki/PSK) |
| **Pub Nappo** | Teimo's pub, now his only business (shop closed). Beer 8 mk, vodka shot 30 mk. | [Fandom: Teimo](https://my-winter-car.fandom.com/wiki/Teimo); [Into Indie part 1](https://intoindiegames.com/walkthroughs/my-winter-car-walkthrough-part-1/) |
| **Teffelgren packaging plant** | Main job (packing Futufon phone chargers), in MSC's Kotimuoti factory building | [Fandom: Teffelgren](https://my-winter-car.fandom.com/wiki/Teffelgren_packaging_plant); [Fandom: Futufon](https://my-winter-car.fandom.com/wiki/Futufon) |
| **Nolla inspection shop** | Replaces Lindell. Standard and historic inspections. | [Fandom: Nolla](https://my-winter-car.fandom.com/wiki/Nolla_inspection_shop) |
| **Fleetari Repair Shop**, Loppe | Parts, services, dyno, scrap. Same wrecks as MSC plus the four MSC "wreck delivery" cars. MSC's unreleased "Fury" car is still a prop. | [Fandom: Fleetari](https://my-winter-car.fandom.com/wiki/Fleetari_Repair_Shop) |
| **Flea market** | Run by Ms. Lantakari. Open weekdays 10–18 and weekends 12–16. Shelf rent 150 mk/week to sell your own items. | [Fandom: Flea market](https://my-winter-car.fandom.com/wiki/Flea_market) |
| **Retirement home** | Uncle Toivo, Ritoranta's Ventti, TVs. Open 24/7 and heated. | [Fandom: Retirement home](https://my-winter-car.fandom.com/wiki/Retirement_home) |
| **Ski hill** | Two jumps and a lift without cables. Ski trails lit 24/7 (added v.260130-01), trailer park. Third rally stage (10.02.2026). | [Fandom: Ski hill](https://my-winter-car.fandom.com/wiki/Ski_hill); [patch notes](https://store.steampowered.com/news/app/4164420) |
| **Ice track** | Folk-race venue on the lake | [Fandom: Ice track race](https://my-winter-car.fandom.com/wiki/Ice_track_race) |
| **Rentable garage** (09.12.2026) | After the auction, rent it for 310 mk (heat and power included) via 08-642891. Heated and ventilated, with lift, hoist, charger, save toilet and sofa. | [Fandom: Rentable garage](https://my-winter-car.fandom.com/wiki/Rentable_garage) |
| **Auction lot** behind the inspection shop | One-time auction, Saturday 10:00 | [Fandom: Auction](https://my-winter-car.fandom.com/wiki/Auction) |
| **Church and graveyard** | Respawn point. Bell rings on Sundays. Graves of the player and NPCs. | [Fandom: Church](https://my-winter-car.fandom.com/wiki/Church) |
| **Landfill** | Disposal pit deletes items ("helps performance"). Items that fall through the world reappear here. An evicted tenant's furniture ends up here. | [Fandom: Landfill site](https://my-winter-car.fandom.com/wiki/Landfill_site) |
| **Airfield** | Snowed in and unused (it was MSC's drag strip) | [Fandom: Airfield](https://my-winter-car.fandom.com/wiki/Airfield) |
| **Abandoned farmhouse** | Still standing, nothing inside | [Fandom: Abandoned farmhouse](https://my-winter-car.fandom.com/wiki/Abandoned_farmhouse) |
| **Wastewater plant** | Where you dump septic waste: Mon–Fri 08–16, 150 mk plus 1 mk per 6 L | [Fandom: Pumping septic tanks](https://my-winter-car.fandom.com/wiki/Pumping_septic_tanks) |
| **Jail**, Rykipohja | Only visible while you serve time | [Fandom: Jail](https://my-winter-car.fandom.com/wiki/Jail) |
| **Ice hockey rink** | Decoration for now. Game files hint at future matches to bet on. | [Fandom: Ice hockey rink](https://my-winter-car.fandom.com/wiki/Ice_hockey_rink) |

**People** (community sources)

| Character | Role in MWC | Source |
|---|---|---|
| Toivo (uncle) | Retirement home. Story calls and the patience mechanic. | [Fandom: Toivo](https://my-winter-car.fandom.com/wiki/Toivo) |
| Pena (cousin) | Drives the Heppa (an FSO Polle look-alike). Can kill you if provoked. | [Fandom: Pena](https://my-winter-car.fandom.com/wiki/Pena) |
| Jouko "Jokke" | Neighbour in A5. Kilju buyer, parties, leisure-time arc. | [Fandom: Jouko](https://my-winter-car.fandom.com/wiki/Jouko) |
| Teimo | Pub owner. Commutes by kicksled at 10–15 km/h, as he cycled in MSC. | [Fandom: Kicksled](https://my-winter-car.fandom.com/wiki/Kicksled) |
| Fleetari | Mechanic in Loppe | [Fandom: Fleetari](https://my-winter-car.fandom.com/wiki/Fleetari_Repair_Shop) |
| Reijo Livaloinen | Sells the Rivett, orders firewood | [Fandom: Reijo](https://my-winter-car.fandom.com/wiki/Reijo) |
| Aulis Harvanen | Owns the taxi and employs you | [Fandom: Taxi job](https://my-winter-car.fandom.com/wiki/Taxi_job) |
| Ritoranta ("Pigman") | Ventti dealer at the retirement home | [Fandom: Ventti](https://my-winter-car.fandom.com/wiki/Ventti) |
| Jani Kärlä | Factory co-worker, 08–16 on weekdays, drives a modified Lamore | [Fandom: Jani](https://my-winter-car.fandom.com/wiki/Jani) |
| Kari "Kaupoi" Hetekka | Auctioneer | [Fandom: Auction](https://my-winter-car.fandom.com/wiki/Auction) |

**Police**
- **Checkpoints** ([Fandom: Police checkpoint](https://my-winter-car.fandom.com/wiki/Police_checkpoint); [patch notes](https://store.steampowered.com/news/app/4164420)):
  - They breathalyse you and appear at random at three highway spots.
  - If the police Victra is missing from PSK, a checkpoint is probably active.
  - Since 04.05.2026 they also check the Corris and the taxi's fuel.
  - Since 17.09.2026 there are none below −20 °C.
  - A radar detector is sold but illegal.
- **Fines** use the Finnish **day-fine** system based on your net income. Since 08.10.2026 that means yearly income ([patch notes](https://store.steampowered.com/news/app/4164420)).
- **Jail** ([Fandom: Jail](https://my-winter-car.fandom.com/wiki/Jail)):
  - Sentences: evading police 3 days each time, a traffic death 5 days, punching someone unconscious 2 days, running someone over 10 days. Unpaid fines are turned into days.
  - You get meals at 12:00 and 18:00.
  - Long sentences can last "many real-time hours".

### Inferences
- **Reusing the map** made a winter sequel affordable. The new content is mostly new **buildings and services** placed in the existing world, plus reinterpreted terrain: the lake becomes roads and a race track, the airfield is shut. For a Roblox team this is a strong model for seasonal variants of one map.
- PSK being open 24/7 is a design answer to the long nights: one always-open hub for fuel, food, post and jobs.

### Gaps
- No measured road length or drivable area for MWC against MSC beyond the paper map and the highway loop.
- A 2023 developer comment that Peräjärvi is "not much different" apart from new businesses was seen only in a search snippet and not verified.

---

## 6. Jobs, NPC economy and money

### Takeaway
MSC money came from odd jobs and one-off windfalls. MWC adds a **weekly budget** in both directions:

| Weekly costs | Weekly income |
|---|---|
| Rent (525 mk) | Factory salary (2,470 mk at first, later more; amount disputed) |
| Electricity and phone bills | Taxi shifts |
| Fuel at prices that change daily | Unemployment benefits if you don't work |

On top of that come piece-rate jobs (firewood, septic tanks, adverts, kilju) and big prize pools (rally up to 8,000 mk, ice race 6,000 mk). Spending is dominated by the car: new engine internals about 15.8k mk, paint 10–22k mk, the whole tuning catalogue about 57.8k mk.

### Cited findings

**Money basics**
- You start with 3,640 mk: 2,140 mk cash and 1,500 mk in the bank. MSC started you with 3,000 mk ([Fandom: Markka](https://my-winter-car.fandom.com/wiki/Markka); [MSC Fandom: Markka](https://my-summer-car.fandom.com/wiki/Markka)).
- **The ATM ("Veto+")** ([Fandom: ATM](https://my-winter-car.fandom.com/wiki/ATM); [patch notes](https://store.steampowered.com/news/app/4164420)):
  - Your PIN is set the first time you use it.
  - Withdrawals are 100–1,000 mk.
  - Cash deposits since 15.04.2026.
  - Interest on deposits since 04.05.2026, with the rate on Teletext page 172.
- Wages go to the bank, so you have to visit the ATM to spend them ([Fandom: Main job](https://my-winter-car.fandom.com/wiki/Main_job)).

**Fixed costs and benefits**
- **Apartment** ([Fandom: Apartment](https://my-winter-car.fandom.com/wiki/Apartment)):
  - Rent is **525 mk/week**, taken from the bank every Tuesday.
  - If you can't pay, you get a debit note with a collection fee, then eviction: you are locked out, your furniture goes to the landfill and your post is redirected.
  - The page lists two weekly benefit payments of 637.56 mk and 185.64 mk.
- **Unemployment form** ([Fandom: Unemployment form](https://my-winter-car.fandom.com/wiki/Unemployment_form)):
  - It arrives every 4 weeks.
  - Post it at PSK within 7 days, or benefits stop for 14 days.
- **Getting fired** from the factory is permanent and blocks benefits for 60–90 days ([Fandom: Main job](https://my-winter-car.fandom.com/wiki/Main_job)).
- **Bills.** Electricity is billed weekly for each home ([Fandom: Electricity bill](https://my-winter-car.fandom.com/wiki/Electricity_bill)). Phone bills are paid separately ([Into Indie bills guide](https://intoindiegames.com/walkthroughs/tips-tricks/my-winter-car-how-to-lower-electricity-and-phone-bills/)).

**Jobs**

**Main job: Teffelgren factory, packing Futufon chargers** ([Fandom: Main job](https://my-winter-car.fandom.com/wiki/Main_job); [Fandom: Futufon](https://my-winter-car.fandom.com/wiki/Futufon))
- **Getting it.** Interview with the boss by pressing K. You start the next Monday. Since 17.09.2026 the boss doesn't interview on Tuesdays.
- **Hours.** Monday–Friday. You choose your 8 hours within 07–17, use a punch clock and take lunch at 11–12. There is a compulsory meeting on Tuesdays at 13:00, and overtime earns days off.
- **Work.** 44 items per shipping box, with a quota of about 2 boxes a day.
- **Pay.** **2,470 mk/week** for the first 2 weeks, then **3,710 mk/week** after tax, paid to the bank on Monday or Tuesday.
- **Conflicting pay figures:**
  - Dexerto says pay rises to about **3,000 mk/week** ([Dexerto jobs, 2 Jan 2026](https://www.dexerto.com/wikis/my-winter-car/all-jobs-how-to-apply/)).
  - The 03.01.2026 patch raised the salary increase ([patch notes](https://store.steampowered.com/news/app/4164420)), which probably explains the difference.

**Taxi driver** ([Fandom: Taxi job](https://my-winter-car.fandom.com/wiki/Taxi_job); [Dexerto jobs](https://www.dexerto.com/wikis/my-winter-car/all-jobs-how-to-apply/))
- **Getting it.** Unlocked after you buy the Rivett. Call 08-712112 and meet at the PSK car park at 12:00.
- **Pay.** 40% of fares plus **3.7 mk/km**, minus phone costs. Paid to the bank from Tuesday to Wednesday midnight.
- **Meter tariffs.** Tariff 1 starts at 21 mk (weekdays 06–18). Tariff 2 starts at 32 mk (nights and weekends).
- **Penalties.** A customer delay timer (default 520 s), and +120 s if a passenger forgets luggage.
- **Later changes.** A pay-slip letter (30.03.2026) and idle control (08.10.2026) ([patch notes](https://store.steampowered.com/news/app/4164420)).

**Firewood** ([Fandom: Chopping and delivering firewood](https://my-winter-car.fandom.com/wiki/Chopping_and_delivering_firewood); [Dexerto jobs](https://www.dexerto.com/wikis/my-winter-car/all-jobs-how-to-apply/); [patch notes](https://store.steampowered.com/news/app/4164420))
- **Getting it.** Customers are Reijo and three other houses. You need the Kekmet tractor, its log cutter (powered from the tractor's PTO) and a trailer.
- **Pay.** **20 mk per piece**, up to **3,200 mk** for a full 160-piece load. Dexerto agrees on about 3,200 mk.
- **Penalties.** −120 mk per real hour late. Pay cuts for delays were added on 04.05.2026.
- **Hours.** Customers are outside 08–20, and colder weather brings more orders.
- NeonLights calls it the steadiest early income ([NeonLights](https://www.neonlightsmedia.com/blog/my-winter-car-beginner-guide-survival-start)).

**Septic pumping with the Gifu** ([Fandom: Pumping septic tanks](https://my-winter-car.fandom.com/wiki/Pumping_septic_tanks))
- **Getting it.** Customers call between 06 and 20.
- **Work.** The truck holds 10,000 L. Dumping costs 150 mk plus 1 mk per 6 L, and dumping illegally gets you fined.
- **Pay.** **500–1,200 mk per tank**.
- **Penalties.** −60 mk per real hour late.

**Advert delivery** ([Fandom: Delivering advertisements](https://my-winter-car.fandom.com/wiki/Delivering_advertisements); [Dexerto](https://www.dexerto.com/wikis/my-winter-car/all-jobs-how-to-apply/))
- **Getting it.** Call 08-231206.
- **Pay.** 27 mailboxes × 17 mk = **459 mk**, paid on Tuesdays and Fridays. Dexerto says about 450 mk.

**Kilju for Jokke** ([Fandom: Kilju](https://my-winter-car.fandom.com/wiki/Kilju))
- **Work.** A batch takes 6 bags of sugar and 1 yeast, costing about 50.65 mk.
- **Pay.** His price drops if you sell him more than 3 bottles within a few days.

**Other income**
- **Scrap** at Fleetari, priced on Teletext page 175 ([Fandom: Fleetari](https://my-winter-car.fandom.com/wiki/Fleetari_Repair_Shop)).
- **Flea-market selling** ([Fandom: Flea market](https://my-winter-car.fandom.com/wiki/Flea_market)):
  - shelf rent 150 mk/week;
  - a sale chance is rolled every 30 s;
  - your price must be below a hidden value.

  NeonLights says a sale takes about a week ([NeonLights](https://www.neonlightsmedia.com/blog/my-winter-car-beginner-guide-survival-start)).
- **Race prizes.** Rally Junior pays 2,500/1,750/1,000 mk (entry 500 mk). Rally Amateur pays 8,000/5,000/3,000 mk (entry 1,000 mk). The ice race pays 6,000/3,000/1,000 mk ([Fandom: Rally Sprint Race](https://my-winter-car.fandom.com/wiki/Rally_Sprint_Race); [Fandom: Ice track race](https://my-winter-car.fandom.com/wiki/Ice_track_race)).
- **Gambling** (Section 7) and **auction resale** ([Fandom: Auction](https://my-winter-car.fandom.com/wiki/Auction)).
- **MSC by comparison.** MSC's income list is odd jobs and windfalls: picking strawberries, haybales, the combine delivery, grandma errands, adverts, firewood, Jokke rides, kilju, septic, delivering wrecks, the suitcase, Ventti, the Suvi-Sprint rally, slots, the lottery ([MSC Fandom: Markka](https://my-summer-car.fandom.com/wiki/Markka)). MWC drops the summer jobs and adds salaried work, scrap, the flea market and betting ([Fandom: Markka](https://my-winter-car.fandom.com/wiki/Markka)).

**Typical prices** (Fandom unless noted)

| Item | Price | Source |
|---|---|---|
| Petrol / diesel / fuel oil per litre (changes daily) | 4.0–8.0 / 3.0–7.0 / 2.5–6.0 mk | [Fandom: Fuel](https://my-winter-car.fandom.com/wiki/Fuel) |
| Two-stroke oil, 5 L | 99 mk | [Fandom: Fuel](https://my-winter-car.fandom.com/wiki/Fuel) |
| Beer case at PSK | 149 mk (about 6.21 mk per bottle; 110 mk after a TV ad) | [Fandom: Store items (PSK)](https://my-winter-car.fandom.com/wiki/Store_items_%28PSK%29); [Fandom: Food and drink](https://my-winter-car.fandom.com/wiki/Food_and_drink) |
| Sausages / pizza / milk / energy drink / cigarettes | 10.95 / 9.95 / 5.5 / 12.95 / 13.95 mk | [Fandom: Store items (PSK)](https://my-winter-car.fandom.com/wiki/Store_items_%28PSK%29) |
| Coolant / fan belt / ATF / oil filter / spark plugs (box) | 195 / 295 / 79 / 59 / 99 mk | same |
| Fire extinguisher / lug wrench / sandbag / battery | 249 / 35 / 65 / 495 mk | same; [Fandom: Battery](https://my-winter-car.fandom.com/wiki/Battery) |
| Classifieds magazine | 15 mk | [Fandom: Classifieds](https://my-winter-car.fandom.com/wiki/Classifieds_magazine) |
| Bus fare | 25 mk | [Fandom: Vehicles](https://my-winter-car.fandom.com/wiki/Vehicles) |
| Filling the Gifu (300 L) | 900–2,100 mk | [Fandom: Gifu](https://my-winter-car.fandom.com/wiki/Gifu) |
| Rivett shell | 500 mk | [Fandom: Corris Rivett](https://my-winter-car.fandom.com/wiki/Corris_Rivett) |

### Inferences
- **Weekly arithmetic:** a full factory salary (3,710 mk) minus rent (525 mk) leaves about 3,200 mk a week, before bills, food and fuel. Roughly one full Rivett paint job a month, or a full set of new engine internals in about 5 weeks. *(Derived from Fandom figures.)*
- If the clock runs at 12× (see Section 4 Gaps), an in-game week is about **14 real hours**. A "week of wages" is therefore a long play session, which explains why piece-rate jobs and prizes matter so much to players.
- Pay penalties per *real* hour of delay (firewood −120 mk, septic −60 mk) tie the economy to real time, not game time, which is unusual. It discourages sleeping or saving to skip time while a delivery is pending.

### Gaps
- What a phone bill costs and how much a typical electricity bill comes to (no numbers found in MWC sources).
- Whether the benefit payments (637.56 mk and 185.64 mk) are weekly for each item, and how they interact with work income. The wiki wording is unclear.
- Main job pay after the 03.01.2026 change: 3,710 mk (Fandom) vs about 3,000 mk (Dexerto, written before the patch).

---

## 7. Other vehicles and activities

### Takeaway
Besides the Rivett you can drive:
- the Sorbet (daily car);
- the Kekmet tractor (loading, firewood, towing);
- the Gifu septic truck;
- the Machtwagen diesel taxi (taxi job only);
- the Jonnez moped (back since March 2026);
- Fleetari's loaner, the Bachglotz;
- since December 2026, a **hydrocopter** (airboat) won at the one-time auction, and a **trailer**.

Winter activities centre on **motorsport** (a rally every other weekend, ice-track folk racing on the alternate weekends), plus:
- gambling (hockey betting, slots, video poker, the lottery, Ventti);
- the sauna and the island;
- a BBS-era home computer;
- TV and Teletext.

Skiing, snowballs, snowmobiles and more vehicles are only **Planned** or wished for.

### Cited findings

**Vehicles you can use**

| Vehicle | Real-world basis | Key facts | Source |
|---|---|---|---|
| **Sorbet 1600 LTD** (also spelled "Sorbett") | 1984 Talbot 1510 | 1.6 OHV, 72 hp / 130 Nm, FWD 5-speed, 58 L tank, about 1,080 kg, 160 km/h, plate AOT-725. Block heater, choke, heated rear window, tow hitch. Radio and fur dice (30.03.2026). Colour choice (09.12.2026). | [Fandom: Sorbet](https://my-winter-car.fandom.com/wiki/Sorbet); [patch notes](https://store.steampowered.com/news/app/4164420) |
| **Corris Rivett** | Ford Taunus TC1 | Project car (Section 2) | [Fandom](https://my-winter-car.fandom.com/wiki/Corris_Rivett) |
| **Machtwagen taxi** | 1989 Mercedes W124 200D | Diesel, 72 hp, RWD 4-speed, 70 L tank, ABS, glow plugs, odometer about 485,000 km. Buying it yourself is Planned. | [Fandom: Machtwagen](https://my-winter-car.fandom.com/wiki/Machtwagen); [Fandom: Upcoming](https://my-winter-car.fandom.com/wiki/Upcoming_features) |
| **Kekmet 502** | 1975 Valmet 502 | 47 hp, 3,100 kg, 53 km/h. Always starts, heater turns on by itself. Front forks; PTO drives the log cutter; pulls a trailer. Can't run without fuel (19.01.2026). Ice grip cut (15.04.2026). | [Fandom: Kekmet](https://my-winter-car.fandom.com/wiki/Kekmet); [patch notes](https://store.steampowered.com/news/app/4164420) |
| **Gifu 405 T** | 1978 Sisu M-161 | 14 L turbo diesel, 265 hp, 300 L tank, about 600,000 km. Glow plugs, air brakes, 12 gears with a high/low range. Septic pump. | [Fandom: Gifu](https://my-winter-car.fandom.com/wiki/Gifu) |
| **Jonnez ES** moped | 1987 Suzuki PV | 80 cc, 9 hp, 91 km/h, studded tyres. Coldest vehicle. "Added back" on 23.03.2026. | [Fandom: Jonnez ES](https://my-winter-car.fandom.com/wiki/Jonnez_ES); [patch notes](https://store.steampowered.com/news/app/4164420) |
| **Bachglotz** | 1965 Oldsmobile 98 Holiday Coupe | 7.0 V8, 360 hp. Fleetari's loaner car. Into Indie calls it the replacement for MSC's Ferndale. | [Fandom: Bachglotz](https://my-winter-car.fandom.com/wiki/Bachglotz); [Into Indie vehicles](https://intoindiegames.com/walkthroughs/tips-tricks/my-winter-car-guide-all-vehicles/) |
| **Hydrocopter** (09.12.2026) | "Amphibian 3000" airboat | V6, 151 hp, about 100 km/h, no brakes, two fuel tanks. Only from the one-time auction (bids start at 100 mk and often end in the thousands, sometimes over 10,000 mk). The propeller can kill you. | [Fandom: Hydrocopter](https://my-winter-car.fandom.com/wiki/Hydrocopter); [Fandom: Auction](https://my-winter-car.fandom.com/wiki/Auction); [v.261209-08](https://steamcommunity.com/app/4164420/discussions/0/572682981909490723/) |
| **Trailer** (09.12.2026) | — | Fits the Sorbet and the Corris; the Corris also got a tow bar | [v.261209-08](https://steamcommunity.com/app/4164420/discussions/0/572682981909490723/) |

- **Conflict on who can drive what.** Into Indie lists the Gifu and Kekmet as NPC-only and says the moped is available early ([Into Indie vehicles](https://intoindiegames.com/walkthroughs/tips-tricks/my-winter-car-guide-all-vehicles/)). Other sources disagree:
  - Fandom and Dexerto say you drive both. Dexerto says firewood work needs the Kekmet ([Fandom: Kekmet](https://my-winter-car.fandom.com/wiki/Kekmet); [Dexerto jobs](https://www.dexerto.com/wikis/my-winter-car/all-jobs-how-to-apply/)).
  - The patch notes say the moped was "added back" in March 2026.
- **NPC traffic and props** ([Fandom: Vehicles](https://my-winter-car.fandom.com/wiki/Vehicles); [Fandom: Train](https://my-winter-car.fandom.com/wiki/Train); [Fandom: Kicksled](https://my-winter-car.fandom.com/wiki/Kicksled)):
  - Pena's Heppa (FSO Polle);
  - the bus (Scania-based, 25 mk, stops at Pub Nappo);
  - the EDM 500LX (BMW E34);
  - Victra (Opel Vectra A), including a reckless "techno" Victra;
  - Pölsa (Saab 900);
  - Svoboda 180 (Škoda);
  - GalaxyLiner van;
  - Marjada (Morris Marina);
  - police cars;
  - a VR Dr13 train at up to 140 km/h, which kills on contact;
  - rally and folk-race cars;
  - Teimo's kicksled;
  - the uncle's wrecked Hayosiko van.

**Motorsport**
- **Rally: "Peräjärven Hanki-Sprint", every other weekend** ([Fandom: Rally Sprint Race](https://my-winter-car.fandom.com/wiki/Rally_Sprint_Race)):
  - **Requirements:** valid inspection, fire extinguisher, helmet, working heater, roll cage with a 4-point harness, skid plate.
  - **Classes:**
    - Junior: entry 500 mk, prizes 2,500/1,750/1,000 mk.
    - Amateur: entry 1,000 mk, prizes 8,000/5,000/3,000 mk; needs 10 points.
  - **Format:**
    - Stages 1 and 2 on Saturday, stage 3 on Sunday at the ski hill (added 10.02.2026).
    - Arriving late costs 1 s per in-game minute.
    - There is a road book.
    - Results appear on Teletext page 250, and the race is shown on TV as "Rallisprint SM".
  - **Rule changes** ([patch notes](https://store.steampowered.com/news/app/4164420)):
    - since 11.01.2026, no front bumper together with rally lights;
    - since 30.03.2026, all stages are required.
- **Ice-track folk race ("jokkis"), on the alternate weekends** ([Fandom: Ice track race](https://my-winter-car.fandom.com/wiki/Ice_track_race)):
  - **Schedule:**
    - Friday 09–15: practice and inspection.
    - Saturday: heats of 2 laps.
    - Sunday 10–15: semi-finals and finals of 3 laps.
  - **Car rules.** The race has its own inspection. Required: mesh grille, fender marker lights, skid plate, mud flaps, door nets, roll cage, bucket seats, harness. Bumpers and lights must come off.
  - **Prizes:** 6,000/3,000/1,000 mk and a "Kyläkapina 1999" trophy.
  - **History:**
    - At launch there were no prizes or trophies ([EA notes](https://steamcommunity.com/app/4164420/discussions/0/694248493352678508/)).
    - Prizes and trophies arrived on 10.02.2026, and the inspection was made stricter on 26.01.2026.
    - Marker lights and a race-legal grille were added on 09.12.2026 ([patch notes](https://store.steampowered.com/news/app/4164420); [v.261209-08](https://steamcommunity.com/app/4164420/discussions/0/572682981909490723/)).
- **Roll cage.** Fitting one costs 5,500 mk and removing it 790 mk. A cage takes the place of the rear seat ([Fandom: Service brochure](https://my-winter-car.fandom.com/wiki/Service_brochure); [Fandom: Roll cage](https://my-winter-car.fandom.com/wiki/Roll_cage)).

**Auction (09.12.2026, one time only)** ([Fandom: Auction](https://my-winter-car.fandom.com/wiki/Auction))
- **When.** Announced on the PSK board, as early as week 3. Held on a Saturday at 10:00 behind the inspection shop.
- **Bidding.** Hold K to bid. Every lot starts at 100 mk and rises in 100 mk steps.
- **Lots:**
  - floor jack, minifridge, tool cart, car audio;
  - wrecks of a Satsuma, a Maryada and a Lamore;
  - tractor and truck engines;
  - a utility trailer;
  - the hydrocopter.
- **Rules.**
  - You pay for everything in cash at the end. If you can't, you lose all of it.
  - The auction can run into Sunday morning.
  - Unpaid lots vanish when you reload.
  - The rentable garage is listed for rent afterwards.

**Gambling and games** ([Fandom: Gambling](https://my-winter-car.fandom.com/wiki/Gambling); [Fandom: Lottery](https://my-winter-car.fandom.com/wiki/Lottery); [Fandom: Ventti](https://my-winter-car.fandom.com/wiki/Ventti))

| Game | Details |
|---|---|
| Megaveto ice-hockey betting | Stakes 5–500 mk on at least 3 matches. Games on Thursdays and Saturdays; Teletext pages 302 and 241. Worked from launch. |
| Slot machine "Markka-lama" | Max bet 5 mk, jackpot 250 mk |
| Video poker "Reetipokka" | — |
| Lottery | Saturdays at 21:00, Teletext page 301. Pick 7 numbers in each of up to 3 boxes, 3 mk per box. Missing at launch; working since 15.04.2026 ([patch notes](https://store.steampowered.com/news/app/4164420)). |
| Ventti with Ritoranta | Bets of 50–200 mk; the maximum rises by 50 mk with each win. He throws a tantrum at 7,000 mk of winnings. Hours are 20:00–08:00 per the retirement-home page but 00:00–08:00 per the Ventti page. |

**TV, Teletext, radio and computer**
- **TV channels and shows:** GSM K-18 Chat, Herää Suomi, Kulutus Kanava, Musamakasiini, news and weather, Usko Uskomatonta, and weekend rally broadcasts ([Fandom: TV](https://my-winter-car.fandom.com/wiki/TV)).
- **AI-generated content.** The store discloses that some TV images and speech, some radio music and some base textures are AI-generated ([Steam store](https://store.steampowered.com/app/4164420/My_Winter_Car/)).
- **Teletext pages** used in play ([Fandom: TV](https://my-winter-car.fandom.com/wiki/TV)):

  | Page | Content |
  |---|---|
  | 172 | Interest rate |
  | 175 | Scrap prices |
  | 188 | Weather forecast |
  | 189 | Radar |
  | 241, 302 | Hockey |
  | 250 | Rally results |
  | 301 | Lottery |
- **Radio.** Songs by Heikki Mustonen were added on 16.05.2026 ([patch notes](https://store.steampowered.com/news/app/4164420)).
- **Home computer "Mikropekka":**
  - Bought at the flea market since 23.03.2026.
  - Assembled from 4 parts.
  - Dials into BBS boards over the phone line, uses diskettes and has a DOS-like system.
  - Diskette games have their own achievement group.

  ([Fandom: Computer](https://my-winter-car.fandom.com/wiki/Computer); [Fandom: Achievements](https://my-winter-car.fandom.com/wiki/Achievements); [patch notes](https://store.steampowered.com/news/app/4164420))
- **Camera.** Only sold at the flea market since 23.03.2026 ([patch notes](https://store.steampowered.com/news/app/4164420)).

**Other winter pastimes**
- The sauna and the island cottage ([Fandom: Cottage](https://my-winter-car.fandom.com/wiki/Cottage)).
- Jokke's parties, with free alcohol ([NeonLights](https://www.neonlightsmedia.com/blog/my-winter-car-beginner-guide-survival-start)).
- Hunting moose on the roads at night ([Fandom: Moose](https://my-winter-car.fandom.com/wiki/Moose)).
- The ski trails are empty and **can't be used** ([Fandom: Ski hill](https://my-winter-car.fandom.com/wiki/Ski_hill)).
- Snowballs are not implemented ([Fandom: Snowball](https://my-winter-car.fandom.com/wiki/Snowball)).

**Planned or wished for** (Fandom compiles these from developer streams and posts) ([Fandom: Upcoming features](https://my-winter-car.fandom.com/wiki/Upcoming_features)):
- northern lights and chimney smoke;
- more drivable vehicles, possibly a caravan or tow hitch idea ([Kloop's summary of Toplessgun's 18.09.2026 stream](https://www.youtube.com/watch?v=0ntzxUJOmPY));
- 1990s rally cars and NPC snowmobiles;
- a bus-driver job and buying the taxi;
- an illegal street race;
- a skiing rhythm game;
- a PSK coffee machine, fizzy drinks and scratch cards;
- a games console;
- more endings;
- vehicles falling through the ice.

A rear anti-roll bar is "most likely" ([beta changelog](https://steamcommunity.com/app/4164420/discussions/5/694280898547414231/)).

### Inferences
- Motorsport carries the late game. Two event series alternate weekends, so something is always on soon, and the prizes (up to 8,000 mk) are the biggest legitimate payouts in the game.
- The auction plus the hydrocopter plus the rentable garage is the first real "late-game event" pattern: a one-off public event that unlocks permanent content.

### Gaps
- What the hydrocopter can actually be used for, beyond driving it (any jobs or races?).
- No holiday events (Christmas, New Year) are documented, even though the game is set in early January.
- How fast new vehicles will arrive: the developer's streams mention ideas without dates.

---

## 8. MWC vs MSC: system-by-system differences

| System | My Summer Car | My Winter Car | Sources |
|---|---|---|---|
| Season and year | Summer 1995 | Early January 1999, record cold, down to −50 °C | [MSC Fandom: Time](https://my-summer-car.fandom.com/wiki/Time); [Fandom: Time](https://my-winter-car.fandom.com/wiki/Time) |
| Map | Alivieska, 1989 map printout of about 4.2 × 3.3 km | Same region and printout. The lake is frozen and drivable, the airfield snowed in. New buildings: PSK, retirement home, Teffelgren, Nolla, flea market, ski trails, rentable garage. | [Fandom: Map](https://my-winter-car.fandom.com/wiki/Map); [Fandom: Airfield](https://my-winter-car.fandom.com/wiki/Airfield) |
| Clock on save | Jumps to the next even hour (2-hour steps) | At most 1 hour | [MSC Fandom: Time](https://my-summer-car.fandom.com/wiki/Time); [Fandom: Time](https://my-winter-car.fandom.com/wiki/Time) |
| Daylight | (summer; not quantified here) | Dark about 15–16, light about 08–09, about 6 h of sun | [Fandom: Time](https://my-winter-car.fandom.com/wiki/Time); [The Drive](https://www.thedrive.com/news/the-sequel-to-the-internets-favorite-finnish-car-building-life-simulator-is-now-available) |
| Home | Family house in Kesselinperä | Rented flat in Peräjärvi (525 mk/week), plus the parents' house (pipes can freeze), island cottage and rentable garage | [MSC Fandom: Electricity bill](https://my-summer-car.fandom.com/wiki/Electricity_bill); [Fandom: Apartment](https://my-winter-car.fandom.com/wiki/Apartment) |
| Project car | Satsuma AMP: inherited, FWD, 1.0 L, about 45 hp, 670 kg | Corris Rivett: bought for 500 mk, RWD, 2.0 L, about 98–99 hp, about 1,015 kg, random year and trim, VIN, historic route | [MSC Fandom: Satsuma AMP](https://my-summer-car.fandom.com/wiki/Satsuma_AMP); [Fandom: Corris Rivett](https://my-winter-car.fandom.com/wiki/Corris_Rivett) |
| Daily car at start | (see topics 2–4) | Sorbet 1600 LTD with block heater | [Fandom: Sorbet](https://my-winter-car.fandom.com/wiki/Sorbet) |
| Parts sourcing | (see topic 3) | Fleetari, AMIS mail order (60 mk shipping), classifieds (15 mk, twice a week), flea market, auction. Unlimited duplicates except block, head and steering column. | [Fandom: Parts magazine](https://my-winter-car.fandom.com/wiki/Parts_magazine); [Fandom: Car parts](https://my-winter-car.fandom.com/wiki/Car_parts) |
| Wheel nuts | 4 × 15 mm with spanner or ratchet | 4 × 16 mm, lug wrench required (since 17.09.2026) | [Fandom: Wheel](https://my-winter-car.fandom.com/wiki/Wheel) |
| Repair shop | You pay Fleetari before the work | You pay after the work; job time varies; loaner Bachglotz (Into Indie calls it the Ferndale's replacement); dyno; custom springs and final drives | [Fandom: Fleetari](https://my-winter-car.fandom.com/wiki/Fleetari_Repair_Shop); [Into Indie vehicles](https://intoindiegames.com/walkthroughs/tips-tricks/my-winter-car-guide-all-vehicles/) |
| Inspection | Lindell's shop | Nolla: standard 349 mk, valid 28 days; historic 749 mk, valid 56 days | [Fandom: Nolla](https://my-winter-car.fandom.com/wiki/Nolla_inspection_shop) |
| Visible needs | Thirst, hunger, stress, urine, fatigue, dirtiness | Problem/Thirst, hunger, stress, urine, fatigue, **temperature**, **sweat**. Dirtiness hidden. | [MSC Fandom: attributes](https://my-summer-car.fandom.com/wiki/Player_attributes); [Fandom: attributes](https://my-winter-car.fandom.com/wiki/Player_attributes) |
| Thirst | Plain thirst bar | "Problem" bar governed by hidden alcoholism (starts at 150%). Becomes MSC-style Thirst at 0%. | [Fandom: attributes](https://my-winter-car.fandom.com/wiki/Player_attributes) |
| Fatigue rate | 0.98 | 1.5 (about 1.5× faster) | same |
| Starting weight | 79 kg | 83 kg | same |
| Starting money | 3,000 mk in hand | 3,640 mk (2,140 cash + 1,500 bank) | [MSC Fandom: Markka](https://my-summer-car.fandom.com/wiki/Markka); [Fandom: Markka](https://my-winter-car.fandom.com/wiki/Markka) |
| Banking | Cash only | Bank account, ATM with PIN, deposits (Apr 2026), interest (May 2026) | [Fandom: attributes](https://my-winter-car.fandom.com/wiki/Player_attributes); [patch notes](https://store.steampowered.com/news/app/4164420) |
| Electricity | Billed every 4 real hours; cut 6 real hours after the last payment | Billed weekly in-game for each home; heating is the main cost | [MSC Fandom: Electricity bill](https://my-summer-car.fandom.com/wiki/Electricity_bill); [Fandom: Electricity bill](https://my-winter-car.fandom.com/wiki/Electricity_bill) |
| Income | Odd jobs and windfalls (strawberries, haybales, grandma, wrecks, etc.) | Salaried factory job (2,470 → 3,710 mk/week), taxi, plus firewood, septic, adverts, kilju, scrap, flea market, prizes, betting | [MSC Fandom: Markka](https://my-summer-car.fandom.com/wiki/Markka); [Fandom: Markka](https://my-winter-car.fandom.com/wiki/Markka) |
| Teimo | Runs the shop, cycles to work | Shop closed. Runs Pub Nappo, commutes by kicksled. | [Fandom: Teimo](https://my-winter-car.fandom.com/wiki/Teimo); [Fandom: Kicksled](https://my-winter-car.fandom.com/wiki/Kicksled) |
| Rally | Suvi-Sprint | Hanki-Sprint (Junior and Amateur classes, ski-hill stage), plus a new ice-track folk race | [MSC Fandom: Markka](https://my-summer-car.fandom.com/wiki/Markka); [Fandom: Rally](https://my-winter-car.fandom.com/wiki/Rally_Sprint_Race); [Fandom: Ice track race](https://my-winter-car.fandom.com/wiki/Ice_track_race) |
| Lake | Swimming and bathing in the lake | Frozen: ice roads, drive to the island, ice track. No swimming or fishing. | [MSC Fandom: attributes](https://my-summer-car.fandom.com/wiki/Player_attributes); [Fandom: Island](https://my-winter-car.fandom.com/wiki/Island) |
| Wristwatch | Must be found | Owned from the start, can't be lost | [Fandom: Wristwatch](https://my-winter-car.fandom.com/wiki/Wristwatch) |
| Permadeath | Optional ("Mortal" bar) | Optional, chosen at setup, deletes the save, autopsy report, gravestone, own achievement group | [MSC Fandom: attributes](https://my-summer-car.fandom.com/wiki/Player_attributes); [Fandom: Death](https://my-winter-car.fandom.com/wiki/Death) |
| New ways to die | — | Hypothermia, CO poisoning, energy-drink overdose, hydrocopter propeller | [Fandom: Death](https://my-winter-car.fandom.com/wiki/Death) |
| Weather information | (see topic 2) | 7-day Teletext forecast (page 188) and radar (page 189) | [Fandom: Weather](https://my-winter-car.fandom.com/wiki/Weather) |
| Carry-over | — | Optional MSC save import with small effects. Money doesn't carry over. | [Fandom: Importing your MSC Save](https://my-winter-car.fandom.com/wiki/Importing_your_MSC_Save) |

---

## 9. How the systems changed during Early Access (dated)

### Takeaway
Public patch-note posts came about every 1–3 weeks from January to mid-May 2026, then none until 17 September. Large updates followed in September, October and December 2026. The changes fall into five groups:
1. Fixing launch gaps: achievements, lottery, ice-race prizes, intro.
2. Softening harsh systems: weather forecast, insulation, grip assist, ice scraper.
3. Deepening car simulation: AFR, carb behaviour, oil starvation, tyre wear vs temperature, anti-roll bars.
4. Adding living costs and rules: weekly bills, day fines on yearly income, CO poisoning.
5. Adding late-game content: auction, hydrocopter, rentable garage.

### Cited findings
All entries come from the developer's patch notes ([Steam news hub](https://store.steampowered.com/news/app/4164420); [Steam News API](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=4164420&count=100&maxlength=0&format=json)) unless another source is linked.

| Date (DD.MM.YYYY) | Gameplay-relevant change |
|---|---|
| 26.12.2025 | Developer's known-issues list. Missing at launch: achievements, lottery, ice-race prizes, intro and ending, custom paint import, AMIS interior parts; weather simplified ([EA notes](https://steamcommunity.com/app/4164420/discussions/0/694248493352678508/)) |
| 29.12.2025 | Early Access launch ([Steam store](https://store.steampowered.com/app/4164420/My_Winter_Car/)). The Japanese wiki gives 30 Dec, probably a time-zone difference ([wikiwiki.jp](https://wikiwiki.jp/mwc/)). |
| 30.12.2025 | Permadeath now deletes saves. PSK burgers and à la carte disabled for crashes. |
| 31.12.2025 | Sorbet block heater stronger. Gearbox requires the block first. |
| 03.01.2026 | Salary rise increased (takes effect after two weeks) |
| 06.01.2026 | Warning triangle added. Insulation raised. |
| 08.01.2026 | Less internal engine wear. Sauna temperature separate. Oil pump and timing belt sold at Fleetari. |
| 11.01.2026 | 15 mk Fleetari fee. Rally tyre classes. No bumper with rally lights. Corris battery temperature limit changed. |
| 14.01.2026 | Batteries can be thrown away |
| 17.01.2026 | Hubcaps, rev limiter, custom paint import (PSD), fender flares |
| 19.01.2026 | 14" steel wheels. Power depends on AFR. Tractor needs fuel. |
| 21.01.2026 | Museum inspection back. Carburettor simulation changes. Saving at 23–00 no longer skips an hour. |
| 22.01.2026 | **Corris Grip Helper. New weather model with 7-day forecast.** |
| 23.01.2026 | Ruler for tyres. Safeguard against fatal low-speed crashes. |
| 26.01.2026 | Door nets fail road inspection. Stricter ice-race inspection. |
| v.260130-01 | Ski trails and trailer park at the ski hill ([Fandom: Ski hill](https://my-winter-car.fandom.com/wiki/Ski_hill)) |
| 10.02.2026 | Third rally stage (ski hill). Ice-race trophies and prize money. MSC trophy import. |
| 12.02.2026 | Automatic crawl. Fleetari custom coil springs. |
| 16.02.2026 | Cardboard grille cover. Fibreglass hood painting. |
| 17.02.2026 | Moon added |
| 27.02.2026 | Interior tuning materials. Grip changes for Gobra and EURopeiska tyres. |
| 13.03.2026 | **First achievements.** Interference-type engine with racier cams. Brake-bias regulator. |
| 23.03.2026 | **Moped back.** Random flea-market items. Computer from the flea market, placeable at the house or flat. |
| 30.03.2026 | Insulation lowered. Garbage container at the flat. Taxi pay slip. Rally requires all stages. Sorbet radio. |
| 15.04.2026 | **Lottery works.** ATM deposits. Choice of motor oil. Tractor ice grip cut. **Ice scraper.** No post on weekends. |
| 04.05.2026 | Interest on deposits. Pay cuts for late firewood and septic jobs. Checkpoints check the Corris and taxi fuel. **CO poisoning.** Worn carb can stick the throttle. EURopeiska wears faster. |
| 16.05.2026 | Heikki Mustonen songs. More classified ads. |
| 17.09.2026 | **Intro cutscene. Weekly electricity bills. Lug wrench required.** Energy-drink overdose. Oil starvation damage. No checkpoints below −20 °C. Leisure-time arcs for the uncle and Jokke. |
| 08.10.2026 | **Windows freeze while you sleep. Colder air means more tyre wear.** Tool-dependent bolting speed. Day fines use yearly income. Blinker auto-return. Taxi idle control. |
| 09.12.2026 (v.261209-08) | **Auction, hydrocopter, trailer, rentable garage.** New rims, whitewalls, side pipes, tow bar, stronger rear axle and final drives, sandbags at PSK, Sorbet colours, gravestone fix ([v.261209-08](https://steamcommunity.com/app/4164420/discussions/0/572682981909490723/)) |
| 18.12.2026 (beta) | Front anti-roll bars ([beta changelog](https://steamcommunity.com/app/4164420/discussions/5/694280898547414231/)) |

### Gaps
- The full text of every hotfix between the major posts was not checked. The table lists only gameplay-relevant lines from the developer's posts.

---

## 10. Video sources for how the game plays (YouTube)

### Takeaway
Most gameplay footage that can be traced to the developer comes from **Toplessgun's Twitch streams** (channel "jouhiraketti"), re-uploaded by fans: Benzbémo, MRom and Kloop. There is also one official cinematic trailer. I collected titles, channels, dates, lengths and view counts from the video pages. I did **not** watch the videos or read transcripts. Big gameplay YouTubers could not be researched because the web-search budget ran out.

### Cited findings
View counts were read on 20 Dec 2026.

| Video | Channel | Uploaded | Length | Views | What the description says it shows |
|---|---|---|---|---|---|
| [MY WINTER CAR – Cinematic Trailer](https://www.youtube.com/watch?v=ioBj4gDxpwI) | RoyalJohnLove (developer's channel) | 28 Nov 2025 | 1:39 | 118,834 | Official trailer, links to the Steam page |
| [Toplessgun FULL MY WINTER CAR SHOWCASE 22.8.2025](https://www.youtube.com/watch?v=OslaiqJDM38) | Benzbémo (fan re-upload) | 22 Aug 2025 | 2:08:28 | 68,262 | Part of the 22 Aug 2025 stream showing MWC gameplay |
| [Topless' Stream (22.08.2025 with chat)](https://www.youtube.com/watch?v=M-GrUnhPkh0) | MRom (stream archive) | 22 Aug 2025 | 8:47:27 | 1,410 | Chapters: house heater, thermometer, sandbags, AMIS catalogue, alarm clock, TV, ice race, clothes, race cars, Sorbet |
| [Topless' Stream (05.09.2025 with chat)](https://www.youtube.com/watch?v=x6oZCRfh9i0) | MRom | 5 Sep 2025 | 6:30:33 | 898 | Stream archive |
| [Topless' Stream (03.10.2025, repair shop showcase)](https://www.youtube.com/watch?v=vusFKNObndg) | MRom | 3 Oct 2025 | 7:22:32 | 4,901 | Fleetari repair shop showcase |
| [Toplessgun My Winter Car development and showcase stream 2.12.2025](https://www.youtube.com/watch?v=SA4vfwTmAPY) | Benzbémo | 2 Dec 2025 | 9:06:05 | 23,496 | Rivett builds, new PSK station, new job location |
| [Topless' Stream (14.09.2026, hydrocopter creation, new AMIS parts)](https://www.youtube.com/watch?v=JY_08WyVQmo) | MRom | 14 Sep 2026 | 8:47:28 | 3,088 | Hydrocopter modelled live; new catalogue parts |
| [Toplessgun Stream 18.09.2026 Summary](https://www.youtube.com/watch?v=0ntzxUJOmPY) | Kloop (fan summary) | 18 Sep 2026 | 10:38 | 20,413 | Q&A: why Pena drives the Heppa, a possible tow hitch and caravan, a radio in the racing dashboard |
| [Toplessgun Stream 24.09.2026 Summary](https://www.youtube.com/watch?v=7KS7ls1dmgQ) | Kloop | 24 Sep 2026 | 7:46 | 29,011 | Mostly modelling and gaming; much of it in Finnish. Fandom cites it for the developer planning fizzy drinks. |
| [Toplessgun Stream 26.10.2026 Summary](https://www.youtube.com/watch?v=JNAo7sxaNCY) | Kloop | 26 Oct 2026 | 10:14 | 35,974 | New side pipe (released 09.12.2026), police at PSK |
| [Polaventris VoD 25.5.2024, Toplessgun](https://www.youtube.com/watch?v=r2_8JeiqQIE) | Dunham | 25 May 2024 | 3:11:34 | 11,822 | A Twitch stream VOD with Toplessgun (content not reviewed) |

### Inferences
- In 2026 Kloop's short **summaries** (7–11 min) of developer streams get 20–36k views each. MRom's full 6–9 hour archives get about 1–5k. Benzbémo's re-uploads are the exception: 23k for a 9-hour stream and 68k for a 2-hour showcase. The audience mostly wants short digests of development news. A Roblox team could copy this with short devlogs.

### Gaps
- No data on the most-viewed MWC let's-plays or reviews (search budget exhausted). Topic 7's file may cover community and YouTube reception.

---

## Takeaways for a Roblox developer

1. **Use one ambient-temperature value per zone and feed every system from it.** In MWC it drives body temperature, sleep, batteries and cold starts, tyre wear, job demand and police presence. In Roblox, run a server-authoritative temperature per zone (weather × time of day × indoor heat sources) and let each system read it. Snow can stay purely visual; MWC's snow doesn't pile up either.
2. **Make the weekly budget the backbone of the loop.** MWC's tension is rent (525 mk) plus weekly bills against salary (2,470–3,710 mk) plus piece-rate jobs (firewood up to 3,200 mk a load), with big race prizes (6–8k) on top. Put these numbers in a config module and tune them live. MWC itself retuned salary, insulation and grip within weeks of launch.
3. **Make the project car something you earn.** Buying a 500 mk shell with a few random loose parts, then sourcing parts from four channels (new, mail order, random classifieds, flea market or auction), creates goals and scarcity. Model parts as **data**: slot, bolt count and size, wear, trim-correctness. Don't use hundreds of loose physics parts. Even MWC keeps a landfill "delete pit" to cut object counts.
4. **Use documents for depth: VIN plate, dealer sheet, service brochure.** A trim table decides what "historically correct" means. That gives a restorer goal for almost no extra art.
5. **Make chores short skill checks that block a goal.** Scraping ice, timing the choke, plugging in the block heater and heating the room before sleeping work because they stand between you and driving or sleeping. Keep each one under about 30 seconds and explain it in-game; MWC explains almost nothing, and guides call that out.
6. **Build in assists and opt-in difficulty from day one.** MWC added a Grip Helper slider, auto-clutch by default, a forecast and an ice scraper after launch. Permadeath is chosen at setup and has its own achievements. On Roblox, offer a "hardcore" save slot or server type.
7. **Run scheduled events in a shared world.** Rally every other weekend, ice racing on the alternate weekends, the Saturday auction, lottery draws on Saturdays at 21:00. On Roblox these can be server-wide events with a lobby and timer. That fits better than MWC's single-player calendar: no source I read describes a multiplayer mode, even though the store tags include "Multiplayer".
8. **Put diegetic UI on a phone, Teletext or a magazine.** Weather on Teletext page 188, scrap prices on page 175, phone numbers on a notice board, parts from catalogues. This adds atmosphere and cuts HUD clutter, and it can be built with SurfaceGuis.
9. **Reuse the map across seasons.** MWC reused MSC's map and changed how places are used: a frozen lake becomes roads and a race track, the airfield closes, new businesses open. One Roblox map with seasonal states is far cheaper than a new world.
10. **Design for real-time pacing.** At MSC's 12× clock an in-game week is about 14 real hours, far too long for typical Roblox sessions. Use a much faster clock or offline progress, and avoid MWC-style penalties per real hour of delay.
11. **Use original names.** The series parodies real brands (Corris ~ Ford, Sorbet ~ Talbot, Futufon ~ Nokia/Benefon, PSK ~ ABC). On Roblox use original names and shapes for cars and brands.

---

## Gaps and unverified claims

**Conflicts between sources**

| Topic | What the sources say | Most likely |
|---|---|---|
| Year | Fandom, wikiwiki.jp and NeonLights: 1999. Into Indie: 1991. | 1999 |
| Factory salary | Fandom: 3,710 mk/week after 2 weeks. Dexerto (2 Jan 2026, before the 03.01.2026 patch): about 3,000 mk. | — |
| Vehicle ownership | Into Indie says the Gifu and Kekmet are NPC-only. Fandom and Dexerto say you drive both. The moped was "added back" in March 2026, so it may not have been at launch. | Player-driven |
| Rivett figures | Power 98 vs 99 hp; torque 155 vs 154 Nm. Colours 19 (dealer sheet) vs 22 (Fandom). Parts "almost 200" (store) vs "over 100" (Fandom trivia). Trim names L/LX/SLX/GT (official) vs "Base/L/XL/GT" (fan mirror). | Official sheet for trims and colours |
| Launch date | 29 Dec 2025 (Steam) vs 30 Dec 2025 (Japanese wiki) | Probably a time-zone difference |
| Ventti hours | 20:00–08:00 vs 00:00–08:00 on two Fandom pages | — |

**Not verified at all**
- The exact clock speed of MWC. A 12× clock (2 real hours per day) is inferred from the de-icing figure of 1 in-game hour ≈ 5 real minutes.
- Exact temperature, insulation and clothing values.
- Coolant freezing, diesel gelling and whether oil viscosity matters.
- What a phone bill costs and the typical size of an electricity bill.
- What ending or outro content exists in Dec 2026.

**Possible current issues**
- A Steam thread from Dec 2026 says the global temperature "can't go below −10". It is user-reported and may relate to the 17.09.2026 weather tweaks.
- Wiki pages lag behind the patches. For example, the bolt-size table still says 4 × 15 mm wheel nuts while the wheel page says 4 × 16 mm with a lug wrench.

**Low-reliability sources** (used only where flagged)
- [my-winter-car.pages.dev](https://my-winter-car.pages.dev/wiki/corris-rivett) and [mywintercar-com.pages.dev](https://mywintercar-com.pages.dev/patch-notes) are fan mirrors with unsourced and partly wrong data, and possibly AI-written text.
- Dexerto's full parts price table is generic and contradicts itself.
- The Fandom "Motor oil guide" reads as generic and was not used.
- Into Indie pages contain errors: the year 1991, and a controls table with mislabelled walking keys.

**Unread or unfetchable sources**
- The body of the PC Gamer article (only its headline was retrieved).
- The Rock Paper Shotgun launch article (couldn't be fetched).
- A 2023 developer Steam post about Peräjärvi, seen only as a search snippet.
- The Destructoid map guide (HTTP 403).

**Coverage limits**
- No YouTube let's-plays or creator view counts were collected because the web-search budget ran out. Only developer-stream re-uploads and the official trailer are listed (Section 10).
- Store review numbers (93% positive of 7,396 English reviews at fetch time) and player counts belong to topic 7 and were not re-checked here.
