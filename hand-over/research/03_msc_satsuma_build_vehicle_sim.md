# My Summer Car (MSC): building the Satsuma, vehicle simulation and the other vehicles

*Researcher #3 of 9. Compiled 20 December 2026.*

**Scope:** building, maintaining, tuning and driving the Satsuma, plus every other vehicle in the game.

**Covered by other researchers:** history and business, survival systems, world and economy, bugs, community and modding, and My Winter Car (MWC). This file touches those only where it needs to.

> **Read this first: source labels and how far to trust them**
> - **[DEV]**: Amistech Games' own words, from the Steam patch notes (dated by post) and the Steam store page. These are primary sources.
> - **[DATA]**: PinDrop.gg tables extracted from the game files of build **v.231210-01 (10 Dec 2023)**. PinDrop is a community site, but its numbers come from the files. The current Steam build is v.250908-01 (8 Sep 2025), so prices may have changed since.
> - **[CODE]**: open-source mods that read the original game's objects (MOP, tommojphillips/ModAPI). This is strong evidence of how the actual game is built.
> - **[MOD]**: mods that rebuild game-like behaviour in their own way. This shows what modders do, not proof of how the original game works.
> - **[GP]**: the Gamepressure guide. It is third-party, was last updated in Aug–Sep 2019, and was written for the 9 May 2019 build.
> - **[STEAM]**: Steam Community threads. These are community posts; post dates are given.
> - **[WIKI-S]**: Fandom wiki text seen only inside web-search results. The wiki blocked automated access (HTTP 402) and was never opened, so treat these as second-hand.
> - **[INF] / [CALC]**: my own inference or arithmetic.
>
> **Patch dates matter.** The game was patched from Oct 2016 to Sep 2025, and many community numbers predate later patches. Dates are given so you can judge how current each claim is.

**Status, for dating everything below:**
- MSC launched in Early Access on 24 Oct 2016 and reached version 1.0 on 8 Jan 2025 ([Steam store](https://store.steampowered.com/app/516750/My_Summer_Car/); [Wikipedia](https://en.wikipedia.org/wiki/My_Summer_Car)).
- When it left Early Access, the developer said patches would continue but players should not expect major feature changes ([DEV 30 Dec 2024](https://store.steampowered.com/news/app/516750/view/514071031546120457)).
- The newest MSC patch post in the Steam news feed is dated 21 Sep 2025 ([DEV feed](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=516750&count=100&maxlength=0&feeds=steam_community_announcements)).
- The car systems described here are therefore effectively frozen.

---

## 1. Satsuma assembly: parts, order, bolts, tools and how bolting works

### Takeaway
The Satsuma is built from loose parts; the store page says more than a hundred of them. Those parts are held by roughly 280 or more individually tightened fasteners in 5–15 mm sizes.

The player carries each part into a snap zone and clicks to attach it. Then they tighten every bolt, one notch at a time, with the mouse wheel and the right-size spanner.

Bolt state feeds the simulation:
- Unbolted parts fall off.
- Partly tightened assemblies fail inspection.
- Heavy impacts can loosen bolts.

### Cited Findings

#### 1.1 The car itself
- **What it is:** the "Satsuma AMP", the father's old car. The intro has the player born inside it, and a note on the fridge says to fix it. Most of its components start worn. ([GP Satsuma](https://www.gamepressure.com/my-summer-car/satsuma-car/z2c7e3); [WIKI-S Satsuma AMP](https://my-summer-car.fandom.com/wiki/Satsuma_AMP))
- **Specs:**
  - Based on the Datsun 100A, with a 1-litre petrol engine and a 4-speed manual gearbox ([GP Satsuma](https://www.gamepressure.com/my-summer-car/satsuma-car/z2c7e3)). Wikipedia also gives the Datsun 100A ([Wikipedia](https://en.wikipedia.org/wiki/My_Summer_Car)).
  - A Russian community wiki lists 670 kg and a 36 L fuel tank. This is unverified ([Cyclowiki](https://cyclowiki.org/wiki/Satsuma_AMP), via search).
  - The game's own object is named `SATSUMA(557kg, 248)`, but the bracketed numbers are not explained in the files ([DATA vehicles](https://pindrop.gg/my-summer-car/vehicles); [CODE MOP Vehicle.cs](https://raw.githubusercontent.com/Athlon007/MOP/HEAD/MOP/src/Vehicles/Vehicle.cs)).
- **Developer framing:**
  - You assemble both the car and its engine, and full assembly involves over a hundred parts.
  - The car can be tuned into a "disco machine", a rally car, or a factory-fresh restoration.
  - It must pass inspection, or the police get involved.
  - Source: [DEV store page](https://store.steampowered.com/app/516750/My_Summer_Car/).
- **Starting condition:**
  - Since 29 May 2017, the starting condition of engine parts is randomised ([DEV 29 May 2017](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/1904306757827036965)).
  - Since 24 Oct 2017, the original battery starts in bad condition ([DEV 24 Oct 2017](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/3111284858387987834)).
- **Wheels:**
  - The car starts without wheels. A set of four old wheels is hidden in the attic of a boarded-up purple building: you break in with a sledgehammer, and a lethal wasp nest guards the attic.
  - These wheels are fine for testing but fail inspection. New rims come from the catalogue and new tyres from Fleetari's shop.
  - Source: [GP wheels](https://www.gamepressure.com/my-summer-car/where-to-find-wheels/z7c7e8).
- **GT trim:** "GT" trim parts were added on 20 Aug 2019 ([DEV 20 Aug 2019](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/3556075649737260537)). The data files list a "Center console GT" part ([DATA car parts](https://pindrop.gg/my-summer-car/car-parts)).

#### 1.2 Tools

| Tool | How you get it | What it does | Source |
|---|---|---|---|
| **Spanner set** (wrenches 5–15 mm, a flat screwdriver, a spark plug wrench and a ruler) | In the garage at start | Every bolt. The screwdriver does the alternator belt, the valve screws and wiring jobs. The ruler checks tyre tread. | [GP basics](https://www.gamepressure.com/my-summer-car/the-basics/z1c80f). Plug wrench added [DEV 19 Dec 2016](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/91593398114561214); ruler added [DEV 30 Apr 2018](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/2394103650902724483) |
| **Ratchet set** | Parts magazine, 359 mk | Faster fastening. One fuel-tank fuel-line nut was deliberately made unreachable with it. | [DATA car parts](https://pindrop.gg/my-summer-car/car-parts); [DEV 31 Jul 2017](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/2093463643466112953); [DEV 4 Sep 2017](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/2095718613781297180) |
| **Car jack** | Garage corner | Lifts a corner: left mouse button raises, right mouse button lowers. Since 24 Nov 2016 it only works on the ground. | [GP basics](https://www.gamepressure.com/my-summer-car/the-basics/z1c80f); [DEV 24 Nov 2016](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/91591419809175632) |
| **Engine hoist** (blue mini-crane) | Garage | Bolts to the block with 2 × 10 mm. Lowers the engine into the bay. | [GP install](https://www.gamepressure.com/my-summer-car/installing-the-engine-in-the-car/zdc811); [STEAM Nov 2016 list](https://steamcommunity.com/app/516750/discussions/2/282992646968117272) |
| **Battery charger** | Garage (added 24 Oct 2017) | Recharges batteries. It was made faster on 23 Feb 2018. | [DEV 24 Oct 2017](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/3111284858387987834); [DEV 23 Feb 2018](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/2361446846770050715) |
| **"Wiring Mess" roll** | Garage shelf | Supplies every wire for the loom work | [GP electrical](https://www.gamepressure.com/my-summer-car/battery-and-electrical-system/z2c81f) |
| **Digging bar** | Added 15 Nov 2019 | Straightens bent suspension mounts yourself | [DEV 15 Nov 2019](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/3657414904091244288) |
| **Fuel canisters** | Garage (petrol); by the tractor (diesel) | Carry fuel from the pumps | [GP first start](https://www.gamepressure.com/my-summer-car/first-engine-start/zaca15) |
| **Sledgehammer** | — | Breaks the boards to reach the free wheels | [GP wheels](https://www.gamepressure.com/my-summer-car/where-to-find-wheels/z7c7e8) |

#### 1.3 How attaching and bolting works for the player
- **Modes:** key 1 is hand mode (carry and attach parts) and key 2 is tools mode (wrenches). An icon in the top-right shows the active mode ([GP basics](https://www.gamepressure.com/my-summer-car/the-basics/z1c80f)).
- **Attach:** carry the part with the left mouse button to its spot. When it lines up, an "OK" marker appears; click to attach ([GP basics](https://www.gamepressure.com/my-summer-car/the-basics/z1c80f)). The ModAPI rebuild copies this: a part inside its trigger volume shows an "Assemble" prompt, and a left click attaches it ([MOD Part.cs](https://raw.githubusercontent.com/tommojphillips/ModAPI/HEAD/ModAPI/Attachable/Part/Part.cs)).
- **Remove:** right-click an installed part, but only after all its bolts are loose ([GP basics](https://www.gamepressure.com/my-summer-car/the-basics/z1c80f)).
- **Bolts:**
  - Aim the centre crosshair at the bolt. If the selected wrench is the right size, the bolt glows green.
  - Mouse wheel up tightens and wheel down loosens.
  - Hidden bolts still highlight under the crosshair.
  - Source: [GP basics](https://www.gamepressure.com/my-summer-car/the-basics/z1c80f); [GP suspension](https://www.gamepressure.com/my-summer-car/suspension-and-steering-system/z0c80e).
  - Since 9 May 2019, bolts that should be blocked by other parts are masked ([DEV 9 May 2019](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/2405396896208227983)).
- **Notches per bolt** (mod values, not confirmed for the original game):
  - In the ModAPI rebuild a bolt has 8 tightness steps, one per mouse-wheel notch.
  - A spanner waits 0.28 s between notches and a ratchet 0.08 s.
  - The ratchet's direction comes from the game's own ratchet-switch flag.
  - Source: [MOD Bolt.cs](https://raw.githubusercontent.com/tommojphillips/ModAPI/HEAD/ModAPI/Attachable/Bolt/Bolt.cs). Section 1.6 shows that the game's inspection thresholds also fit 8 steps per bolt.
- **Sounds:** ModAPI plays the clips "assemble", "disassemble" and "bolt_screw" from a "CarBuilding" audio group. The MOP mod replaces a game action called `MasterAudioAssembleCustom`. Sources: [MOD Bolt.cs](https://raw.githubusercontent.com/tommojphillips/ModAPI/HEAD/ModAPI/Attachable/Bolt/Bolt.cs); [CODE MOP file tree](https://api.github.com/repos/Athlon007/MOP/git/trees/HEAD?recursive=1).
  - [INF] The original game probably uses the Master Audio plugin with a car-building sound group.
- **Special fastenings:**
  - Spark plugs: press F to take a plug from the box, then use the plug wrench ([GP engine](https://www.gamepressure.com/my-summer-car/engine-and-gearbox/zcc810)).
  - Oil filter: spun on by hand with the mouse wheel ([GP engine](https://www.gamepressure.com/my-summer-car/engine-and-gearbox/zcc810)).
  - Alternator belt: tensioned with the screwdriver and mouse wheel. Tip: tighten the roller fully, back it off two clicks, then lock the screw ([GP engine](https://www.gamepressure.com/my-summer-car/engine-and-gearbox/zcc810)).
- **Moving the engine:** click the block section to move the engine on the stand. Dropping it does not break it ([GP engine](https://www.gamepressure.com/my-summer-car/engine-and-gearbox/zcc810)).
- **Physics shortcut:** since 24 Nov 2016, some of a part's collisions are switched off once its bolts are tight, to save physics work ([DEV 24 Nov 2016](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/91591419809175632)).

#### 1.4 Parts and fasteners by subsystem
The two main lists agree on almost every size.

- **S16:** a full bolt list posted on Steam on 3 Nov 2016 and credited to the wiki ([STEAM](https://steamcommunity.com/app/516750/discussions/2/282992646968117272)).
- **GP:** Gamepressure's 2019 chapters: [engine](https://www.gamepressure.com/my-summer-car/engine-and-gearbox/zcc810), [suspension](https://www.gamepressure.com/my-summer-car/suspension-and-steering-system/z0c80e), [installing the engine](https://www.gamepressure.com/my-summer-car/installing-the-engine-in-the-car/zdc811), [electrics](https://www.gamepressure.com/my-summer-car/battery-and-electrical-system/z2c81f), [body](https://www.gamepressure.com/my-summer-car/body-and-interior/zdc820).
- **Notation:** "n × size" means n fasteners needing that wrench in mm.
- **Internal part names** in the game's `Database/DatabaseMotor` are given in brackets where known ([CODE DatabaseMotor.cs](https://raw.githubusercontent.com/tommojphillips/ModAPI/HEAD/ModAPI/Database/DatabaseMotor.cs)).

**A. Engine short block and head** (built on the engine stand)

| Part (internal name) | Fasteners | Notes |
|---|---|---|
| Block (`Block`) + crankshaft (`Crankshaft`) | Crank held by 3 main bearings (`CrankBearing1–3`), 2 × 9 mm each, 6 total | S16 and GP agree |
| Camshaft (`Camshaft`) | 2 × 5 mm | Adjusted later (GP) |
| Pistons ×4 (`Piston1–4`) | 2 × 7 mm each, 8 total | Inserted from the crank side (GP) |
| Head gasket (`Headgasket`) | none | — |
| Cylinder head (`Cylinderhead`) | 10 × 7 mm | — |
| Rocker shaft (`RockerShaft`) | 5 × 8 mm, plus 8 valve-adjust screws (screwdriver) | See §4 |
| Rocker / valve cover (`Valvecover`) | 6 × 7 mm | — |
| Camshaft gear (`CamshaftGear`) | 1 × 10 mm | Timing mark must be aligned (§4) |
| Timing chain (`Timingchain`) | none | — |
| Timing cover (`Timingcover`) | 6 × 6 mm | — |
| Crank pulley (`Crankwheel`) | 1 × 11 mm | — |

**B. Engine ancillaries**

| Part | Fasteners | Notes |
|---|---|---|
| Water pump (`Waterpump`) + pulley (`WaterpumpPulley`) | 5 × 7 mm + 4 × 7 mm | — |
| Carburettor (`Carburator`) | 4 × 8 mm | Twin and racing carbs are upgrades (§5) |
| Headers / exhaust manifold (`Headers`) | 5 × 8 mm | Steel headers are an upgrade |
| Air filter (`Airfilter`) | 2 × 6 mm | Fit after the hood, or remove it first (S16) |
| Distributor (`Distributor`) | 1 × 6 mm (S16) / screwdriver (GP) | Spark timing set here (§4) |
| Fuel pump (`Fuelpump`) | 2 × 7 mm | Wears (since 9 May 2019) |
| Spark plugs ×4 | Spark plug wrench | Box of 4 |
| Oil filter | Hand (mouse wheel) | Consumable |
| Alternator (`Alternator`) | 1 × 7 mm + 1 × 10 mm, belt tensioned with screwdriver | Fit the belt before tightening (S16) |
| Starter (`Starter`) | 2 × 7 mm | Plus wiring (§1.7) |
| Oil pan (`Oilpan`) | 8 × 7 mm + 1 × 13 mm drain plug | The drain plug is how you change oil |

**C. Drivetrain**

| Part | Fasteners | Notes |
|---|---|---|
| Engine plate (`Engineplate`) | none (GP) | Fitted with the block rotated |
| Flywheel (`Flywheel`) | 6 × 7 mm | Racing flywheel is an upgrade. Since 15 Nov 2019 it can be changed without removing the gearbox ([DEV](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/3657414904091244288)) |
| Clutch disc (`ClutchPlate`) + cover/pressure plate (`ClutchCoverplate`, `ClutchPressureplate`) | 6 × 6 mm | Clutch disc wears (since 9 May 2019) |
| Gearbox (`Gearbox`) | 6 × 7 mm + 1 × 10 mm | 4-speed |
| Drive gear (`Drivegear`) | 7 × 6 mm | — |
| Engine mounts | 11 mm (GP: two at the front, one at the rear) | Appear once the engine is in the bay |
| Halfshafts ×2 | 3 × 9 mm (gearbox side) + 1 × 14 mm (hub) each | The 14 mm hub bolt is shared with the disc brake, so fit halfshafts before tightening the discs (S16) |
| Gear linkage | 3 × 5 mm | — |
| Gear stick | 3 × 6 mm | Inside the cabin |
| Inspection cover (`InspectionCover`) | 4 × 7 mm | Added 9 May 2019 for clutch access without pulling the engine ([DEV](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/2405396896208227983)) |

**D. Suspension and steering**

| Part | Fasteners | Notes |
|---|---|---|
| Subframe ("sled") | 4 × 10 mm | The rear bolts are hidden under the cabin carpet near the pedals (GP) |
| Wishbones FL/FR | 2 × 10 mm each | Parts are side-marked FL/FR/RL/RR |
| Spindles FL/FR | 1 × 12 mm each | — |
| Struts FL/FR | 3 × 10 mm to the body + 4 × 9 mm to the spindle (+1 × 12 mm per S16) | Rally struts are an upgrade |
| Steering rack | 4 × 9 mm | Mounts to the subframe |
| Steering rods ×2 | 1 × 12 mm each, plus a 1 × 14 mm adjuster each (S16) | Adjusters set toe; front alignment is inspected |
| Steering column | 2 × 8 mm | The steering wheel needs the column first ([DEV 19 Dec 2016](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/91593398114561214)) |
| Steering wheel | 1 × 10 mm | Sport and rally wheels are upgrades |
| Rear trail arms RL/RR | 2 × 12 mm each | — |
| Rear coil springs ×2 | none | Longer rear springs were offered from 13 Mar 2017 |
| Rear shock absorbers ×2 | 1 × 12 mm (body, reached from the trunk) + 2 × 6 mm (arm) each | — |
| Wheels ×4 | 4 × 13 mm each | Since 29 May 2020 tyres must be lifted off the ground before removal (DEV, see §11) |

**E. Brakes, fuel, exhaust, cooling** (mostly fitted to the bay before the engine goes in)

| Part | Fasteners | Notes |
|---|---|---|
| Disc brakes (front) | 1 × 14 mm each | Leave loose until the halfshafts are in |
| Drum brakes (rear) | 1 × 14 mm each | — |
| Brake master cylinder | 2 × 8 mm + 1 × 9 mm | Front and rear circuits are separate since 30 Apr 2018 |
| Clutch master cylinder | 2 × 8 mm + 1 × 9 mm | — |
| Brake lines | 8 × 7 mm + 1 × 7 mm per wheel (S16, 2016). GP (2019) lists 7 × 7 mm + 1 per wheel. | One brake-lining bolt was removed on 20 Aug 2019 ([DEV](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/3556075649737260537)) |
| Clutch line | 2 × 7 mm | — |
| Handbrake | 4 × 8 mm (inside) + 1 × 5 mm (underneath) | — |
| Fuel strainer | 1 × 8 mm | — |
| Fuel tank | 7 × 11 mm + 1 × 12 mm | Under the trunk. Fuel spills if it is detached ([DEV 19 Dec 2016](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/91593398114561214)) |
| Fuel line (`FuelLine`) / filler pipe | Fuel-line nut (not ratchet-reachable) / none | — |
| Exhaust pipe | 3 × 7 mm (S16). GP gives a longer multi-point description. | The hardest part to fit, per S16 |
| Muffler | 1 × 7 mm | Removing just the muffler is a known power trick (§5) |
| Radiator | 4 × 7 mm | Racing radiator is an upgrade |
| Radiator hoses 1–3 | none originally. Hose-clamp screws were added on 29 May 2020 ([DEV](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/3142896212092326924)) | — |

**F. Electrics and gauges** (wiring procedure in §1.7)

| Part | Fasteners |
|---|---|
| Electrics box to body | 2 × 8 mm |
| Battery terminals (+/−) | 8 mm |
| Starter wiring | 5 mm connection |
| Headlights | 2 × 7 mm each |
| Dashboard | 2 × 10 mm (+1 in the glovebox) |
| Dashboard meters | 2 × 6 mm |
| Clock / RPM gauge | 2 × 7 mm |
| Radio, rear lights, fuse box | no bolts |

**G. Body and interior** (GP says the order doesn't matter)

| Part | Fasteners |
|---|---|
| Front fenders | 5 × 5 mm each |
| Hood | 4 × 6 mm |
| Doors | 4 × 10 mm each (on the hinges) |
| Bootlid | 4 × 6 mm |
| Grille | 2 × 6 mm |
| Bumpers front/rear | 2 × 8 mm each |
| Front seats | 4 × 9 mm each |
| Rear seat | 2 × 9 mm |
| Back panel (with or without speaker holes), mudflaps, hubcaps, dice | none |

- **[CALC] Total fasteners:** summing the S16 list gives about **107 engine fasteners and about 177 chassis and body fasteners, roughly 284 in total**. Later patches added more: battery terminals, hose clamps, the inspection cover, and the wiring connections. A complete build therefore means turning roughly 280–300 individual fasteners.
- **Size mix:** the 2016 list says sizes 6–14 mm plus an 11 mm for the engine mounts. The spanner set covers 5–15 mm ([STEAM S16](https://steamcommunity.com/app/516750/discussions/2/282992646968117272); [GP basics](https://www.gamepressure.com/my-summer-car/the-basics/z1c80f)).

#### 1.5 Assembly order and dependencies
This order is synthesised from GP and S16; the community agrees the body order is flexible.

1. **Shop first.** Each guide gives a different list:
   - GP: 1 alternator belt, 1 battery, 1 spark-plug box, 4 brake/clutch fluids, 2 coolants, 2 motor oils and 18 L of petrol. Bring at least 2,500 mk ([GP basics](https://www.gamepressure.com/my-summer-car/the-basics/z1c80f)).
   - The 2016 list: 1 fan belt, 3 fluids, 1 oil and 1 coolant ([STEAM S16](https://steamcommunity.com/app/516750/discussions/2/282992646968117272)).
2. **Engine on the stand.** Block and crank, main bearings, camshaft, pistons, head gasket, head, rocker shaft, rocker cover, headers, carb. Then the cam gear (align the mark at about 10 o'clock against the blade on the block), timing chain and cover, crank pulley, water pump and pulley, distributor, oil filter, fuel pump, plugs, and alternator with belt. Then the oil pan with its drain plug, and with the block rotated the engine plate, flywheel, clutch, starter, gearbox and drive gear ([GP engine](https://www.gamepressure.com/my-summer-car/engine-and-gearbox/zcc810)).
3. **Rolling chassis.**
   - Front: subframe, wishbones, spindles, struts, then the spindle bolts. Discs go on loose, then halfshafts, then front wheels.
   - Rear: trail arms, springs, shocks, drums, then rear wheels.
   - Steering: rack, rods, then column ([GP suspension](https://www.gamepressure.com/my-summer-car/suspension-and-steering-system/z0c80e)).
   - The 2016 guide adds: leave the steering rods loose until the struts are in, and lift the chassis before fitting wheels because it slides around ([STEAM S16](https://steamcommunity.com/app/516750/discussions/2/282992646968117272)).
4. **Engine bay before the engine:** fuel strainer, brake and clutch master cylinders, and brake lining. They can go in later, but their bolts become hard to reach ([GP install](https://www.gamepressure.com/my-summer-car/installing-the-engine-in-the-car/zdc811)).
5. **Fitting the engine.**
   - Hoist it in, tighten the 11 mm mounts, then unbolt the hoist.
   - Then fit the electrics box, air filter, exhaust pipe and muffler, radiator and hoses 1–3, clutch line and inspection cover.
   - Push the car over the pit (J) to fit the halfshafts to the gearbox, then the gear linkage, gear stick, handbrake, fuel tank and filler pipe ([GP install](https://www.gamepressure.com/my-summer-car/installing-the-engine-in-the-car/zdc811)).
6. **Wiring** (§1.7). Then the dashboard, gauges and steering wheel.
7. **Body and interior,** in any order ([GP body](https://www.gamepressure.com/my-summer-car/body-and-interior/zdc820)).
8. **Fluids and first start** (§2–3).
9. **Tuning** (§4), then **inspection** (§7).

**Hard dependencies reported:**
- The steering wheel needs the column ([DEV 19 Dec 2016](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/91593398114561214)).
- The halfshaft and disc brake share a 14 mm bolt ([STEAM S16](https://steamcommunity.com/app/516750/discussions/2/282992646968117272)).
- Bolts blocked by other parts are masked ([DEV 9 May 2019](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/2405396896208227983)).
- Fitting the alternator or starter with the battery connected can give an electric shock ([DEV 8 Sep 2025](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/1809869180152126)).
- Since 29 May 2020, plug wires are parented to the car body rather than the engine (DEV, see §11).

#### 1.6 Loose and missing bolts, and the numbers behind "bolted"
- **Unbolted parts fall off** ([GP basics](https://www.gamepressure.com/my-summer-car/the-basics/z1c80f)).
- **Impacts and bolts, by patch:**
  - **29 May 2020:** heavy impacts can loosen a random bolt ([DEV 29 May 2020](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/3142896212092326924)).
  - **8 Nov 2016:** a save bug around bolts loosened by damage was fixed, so damage loosened bolts even then ([DEV 8 Nov 2016](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/182787402058821351)).
  - **19 Dec 2016:** before this fix, the engine simulation ignored whether the pistons were bolted ([DEV 19 Dec 2016](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/91593398114561214)).
  - **18 Aug 2018:** battery terminals sometimes tightened themselves; fixed ([DEV 18 Aug 2018](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/2444779293768752489)).
- **Loose battery terminal:** players report a loose terminal still lets the ignition switch on, but the engine won't start ([STEAM threads via search; exact thread not pinned, e.g. 3267933887513981077](https://steamcommunity.com/app/516750/discussions/2/3267933887513981077)).
- **"Bolted" thresholds:** the game's internal check calls a part bolted once a counter reaches a set value, and 0 means not bolted. Examples ([DATA car parts](https://pindrop.gg/my-summer-car/car-parts); PinDrop notes that what each count measures is unverified):
  - Steering rack 24; subframe 26; steering column 10; steering rod 8 each; trail arm 12 each.
  - Fuel line 8; gear linkage 8; drum brake 8 each.
  - Brake master cylinder 6; handbrake 6; clutch lining 4; wiring starter 7.
  - Battery terminals 2 each; radiator 2; radiator hoses 1.

**Inspection thresholds fit 8 steps per bolt ([DATA inspection](https://pindrop.gg/my-summer-car/guides/pass-inspection) vs bolt counts above):**

| Assembly | Bolts (from §1.4) | Max if 8 steps per bolt [CALC] | Inspection minimum [DATA] |
|---|---|---|---|
| Handbrake | 4 + 1 = 5 | 40 | ≥ 39 |
| Steering rack | 4 | 32 | ≥ 30 |
| Subframe | 4 | 32 | ≥ 30 |
| Steering column | 2 | 16 | ≥ 15 |
| Trail arm / wishbone (each) | 2 | 16 | ≥ 15 |
| Rear shock (each) | 3 | 24 | ≥ 23 |
| Steering rod (each) | 1 | 8 | ≥ 7 |
| Driver seat | 4 | 32 | ≥ 28 |
| Fuel tank | 8 | 64 | ≥ 55 |
| Front strut (each) | 8 | 64 | ≥ 52 |
| Gear linkage (+ gear stick?) | 3 + 3 | 48 | ≥ 46 |

#### 1.7 Wiring the electrics (system added 30 Apr 2018)
- **When it arrived:** "electrical wiring work" for the Satsuma was added on 30 Apr 2018. The same patch let the engine run without a battery if the alternator is working and connected ([DEV 30 Apr 2018](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/2394103650902724483)).
- **How wiring works** ([GP electrical](https://www.gamepressure.com/my-summer-car/battery-and-electrical-system/z2c81f)):
  - Hold a wire end over a connection point until its name appears, press F, then do the same at the second point.
  - The order of the two ends doesn't matter, and the game rejects wrong pairings.
- **Connection list** ([GP electrical](https://www.gamepressure.com/my-summer-car/battery-and-electrical-system/z2c81f)):
  - The main harness connector (top-left of the bay) goes to the ignition coil, the regulator, the front-light connector, the positive terminal and the radiator fan.
  - Regulator to alternator; positive terminal to starter.
  - Front-light connector to the left and then the right headlight.
  - Battery ground connector to the negative terminal.
  - Ignition switch to fuse box; instrument panels 1 and 2 to fuse box.
  - Radio harness to radio; dash harness connector to the light switch; rear harness connector to the fuel tank sender.
- **Finishing the battery:** fit the terminal clamps and tighten them with an 8 mm spanner, positive first and then negative ([GP electrical](https://www.gamepressure.com/my-summer-car/battery-and-electrical-system/z2c81f)).
- **Test:** switch the ignition on and the dash should light up. Lights, wipers and radio can be tested before any fluids go in ([GP electrical](https://www.gamepressure.com/my-summer-car/battery-and-electrical-system/z2c81f)).
- **Later electrical changes:**
  - Charge warning light for an alternator that isn't charging ([DEV 18 Aug 2018](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/2444779293768752489)).
  - Several electrical bugs fixed; replaceable headlight bulbs ([DEV 29 May 2020](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/3142896212092326924)).
  - A missing ground wire must be rewired ([DEV 1 Apr 2021](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/4023377846274320228)).
  - Alternator and starter hot-wiring fixes ([DEV 21 Sep 2025](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/1811138915483564)).

### Inferences
- **Drive layout:** the Satsuma is front-wheel drive. The halfshafts run from the gearbox to the front hubs, and the rear only has trail arms, springs, shocks and drums.
- **Bolt depth:** the 8-steps-per-bolt pattern, together with a separate "bolted" threshold below the maximum, gives two levels. A part is attached once it is "bolted enough" (it stops falling off), but only "fully tight" passes inspection. Partial tightening is cheap to build and creates real failure states.
- **What makes it feel heavy:** the core loop for each part is carry, snap, select the size, then 8 notches per bolt. With about 280 fasteners, a full build is on the order of 2,000+ wheel notches. That is the source of the game's "laborious but satisfying" reputation and something to scale down deliberately.

### Gaps
- No official, complete, current bolt table was reachable; the Fandom wiki was blocked. The bolt sizes come from a 2016 list and a 2019 guide, which match each other but may not reflect post-2019 changes such as hose clamps.
- The exact mouse-wheel step count per bolt in the original game is unconfirmed. The figure of 8 comes from mod code plus the threshold pattern.
- Which sizes the ratchet set covers was not found.

---

## 2. Fluids and consumables

### Takeaway
Six fluids (oil, coolant, brake fluid, clutch fluid, petrol and two-stroke) plus batteries, plugs, belts, filters, bulbs and tyres are bought at Teimo's shop and poured by hand.

Most of them are simulated as levels that leak, get consumed or degrade. Oil has level, contamination and grade, and brake fluid level limits braking.

Exact capacities in litres were not found.

### Cited Findings

**Prices at Teimo's shop in Peräjärvi** ([DATA shops](https://pindrop.gg/my-summer-car/shops), build of 10 Dec 2023). Gamepressure gives the same prices for coolant, brake/clutch fluid and the belt ([GP shopping](https://www.gamepressure.com/my-summer-car/shopping/z0c7db)).

| Item | mk | Use and simulation notes |
|---|---|---|
| Motor oil (canister) | 149 | Poured into the engine. The dipstick reads level and quality, and oil contamination has been simulated since 5 Dec 2017. Drain it through the 13 mm plug on the oil pan. |
| Oil filter | 59 | Hand-tightened. Sold since 5 Dec 2017. |
| Coolant | 195 | Fills the radiator. Leaks from the hoses; hose clamps were added and the leak model made more detailed on 29 May 2020. |
| Brake & clutch fluid (one product) | 35 | Two brake reservoirs plus the clutch reservoir. GP says you need at least 3 bottles, and its shopping list says 4. |
| Petrol at the pump | 4.75 per L | Carried in a canister. Fuel prices have been variable since 18 Aug 2018. |
| Diesel at the pump | 4.23 per L | For the Gifu, Hayosiko and Kekmet. |
| Two-stroke fuel ("2-T" canister) | 99 | For the Jonnez and the boat. Not sold at the pumps. |
| Car battery | 495 | The original battery is in bad condition. Recharge batteries on the garage charger. |
| Spark plugs (box of 4) | 99 | Wearable and replaceable since 30 Apr 2018. Condition is visible since 24 Oct 2018. |
| Alternator belt | 295 | Called the fan belt until 24 Oct 2018. Can be bought if lost since 5 Feb 2017. |
| Car light bulb | 27.95 | Headlight bulbs replaceable since 29 May 2020. |
| Fuse package | 14.95 | For the fuse box. |
| Fire extinguisher | 249 | Required for the rally. |
| Spray paint can | 29 | Engine parts can be spray-painted since 30 Apr 2018. |

Sources for the dated notes: [DEV 5 Dec 2017](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/2152021858915498437), [DEV 29 May 2020](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/3142896212092326924), [DEV 18 Aug 2018](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/2444779293768752489), [DEV 30 Apr 2018](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/2394103650902724483), [DEV 24 Oct 2018](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/2403127338426141116), [DEV 5 Feb 2017](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/75835160701221422), [GP first start](https://www.gamepressure.com/my-summer-car/first-engine-start/zaca15), [GP basics](https://www.gamepressure.com/my-summer-car/the-basics/z1c80f), [GP Jonnez](https://www.gamepressure.com/my-summer-car/jonnez-es-minibike/z4c7df), [GP boat](https://www.gamepressure.com/my-summer-car/boat/z3c7de).

**How filling works:**
- Open the hood with the hood-lock lever under the left of the dashboard. Unscrew the radiator, oil and both brake-fluid caps, then pour from the bottle ([GP first start](https://www.gamepressure.com/my-summer-car/first-engine-start/zaca15)).
- For fuel, unscrew the filler cap and tilt the canister so fuel flows; a progress bar at the bottom of the screen confirms correct placement ([GP first start](https://www.gamepressure.com/my-summer-car/first-engine-start/zaca15)).
- Pouring is done with the mouse wheel on other vehicles too, for example the moped ([GP Jonnez](https://www.gamepressure.com/my-summer-car/jonnez-es-minibike/z4c7df)).
- Fixes to fluid pouring shipped as early as 28 Oct 2016 ([DEV feed](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=516750&count=100&maxlength=0&feeds=steam_community_announcements)).
- Since 4 Sep 2017 you must stand closer to the pump to refuel ([DEV 4 Sep 2017](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/2095718613781297180)).

**Oil:**
- Internally the oil pan's data holds three floats: `Oil` (level), `OilContamination` and `OilGrade` ([CODE OilPan.cs](https://raw.githubusercontent.com/tommojphillips/ModAPI/HEAD/ModAPI/Database/GameParts/OilPan.cs)).
- The dipstick was recalibrated on 23 Feb 2018 so that full reads closer to MAX ([DEV 23 Feb 2018](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/2361446846770050715)).
- Engines lose oil when the block or oil pan is badly damaged ([DEV 4 Sep 2017](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/2095718613781297180)).
- Worn pistons give bluish smoke and higher oil consumption ([DEV 30 Apr 2018](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/2394103650902724483)).
- A bug where the oil pan leaked forever was fixed ([DEV 20 Aug 2021](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/4022264629314519481)).
- One player said running the engine with the rocker cover off, to tune valves by ear, lost about 10% of their oil ([STEAM Sep 2018](https://steamcommunity.com/app/516750/discussions/2/1736589520004784607)).

**Coolant and heat:**
- A badly worn head gasket causes steam and coolant loss ([DEV 4 Sep 2017](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/2095718613781297180)), and since 9 May 2019 white exhaust smoke ([DEV 9 May 2019](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/2405396896208227983)).
- When coolant is very low the temperature gauge can't show the true temperature, and coolant levels can no longer go to impossible values ([DEV 29 May 2020](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/3142896212092326924)).
- The choice of grille and hood changes cooling airflow ([DEV 18 Aug 2018](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/2444779293768752489)).
- Radiator fan sound ([DEV 29 May 2017](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/1904306757827036965)).

**Brake and clutch fluid:**
- A slow brake-fluid leak was added ([DEV 19 Dec 2016](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/91593398114561214)) and its rate later reduced ([DEV 30 Apr 2018](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/2394103650902724483)).
- The amount of brake fluid caps maximum braking ([DEV 23 Feb 2018](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/2361446846770050715)).
- Each master-cylinder reservoir feeds the front or the rear brakes separately ([DEV 30 Apr 2018](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/2394103650902724483)).
- Visual leaks were added to help diagnose problems ([DEV 20 Aug 2019](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/3556075649737260537)).

**Fuel:**
- A random amount of fuel is lost if the tank is detached ([DEV 19 Dec 2016](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/91593398114561214)).
- Fuel evaporates from the carburettor float chamber, and a worn fuel pump refills the chamber more slowly ([DEV 29 May 2020](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/3142896212092326924)).
- Low-fuel symptoms on every vehicle ([DEV 9 May 2019](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/2405396896208227983)).
- The Satsuma fuel gauge works with the ignition in ACC ([DEV 24 Apr 2021](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/4074045244010463607)).
- Tank size: 36 L according to Cyclowiki (unverified, [Cyclowiki](https://cyclowiki.org/wiki/Satsuma_AMP)). GP's first-fill advice is 18 L ([GP basics](https://www.gamepressure.com/my-summer-car/the-basics/z1c80f)).

**Battery and charging:**
- A detailed battery-condition simulation and a charger were added, and alternator charging was slowed ([DEV 24 Oct 2017](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/3111284858387987834)).
- How well the alternator charges depends on its wear ([DEV 23 Feb 2018](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/2361446846770050715)).
- The battery can come loose in crashes, and a charged battery stays connected to the charger across a save and load ([DEV 30 Apr 2018](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/2394103650902724483)).
- The battery lasts longer when the alternator isn't working ([DEV 18 Aug 2018](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/2444779293768752489)).
- Inspection needs a battery charge of at least 80 ([DATA inspection](https://pindrop.gg/my-summer-car/guides/pass-inspection)).

**Tyres:**
- Tyre wear and punctures were added, and any tyre fits any corner ([DEV 5 Dec 2017](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/2152021858915498437)).
- Suspension crash damage can puncture a tyre ([DEV 18 Aug 2018](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/2444779293768752489)).
- Tread is checked with the ruler ([DEV 30 Apr 2018](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/2394103650902724483)).
- Tyre-explosion sound and louder flat-tyre rolling ([DEV 30 Dec 2024](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/1786573930972625)).
- Fleetari sells tyres, which take some time to fit ([GP wheels](https://www.gamepressure.com/my-summer-car/where-to-find-wheels/z7c7e8); [WIKI-S Tyre](https://my-summer-car.fandom.com/wiki/Tyre)).

### Inferences
- MSC treats every fluid as a stateful level that the player must physically pour, not a menu "refill". Leaks are slow, visible and diagnosable, which turns maintenance into detective work.
- The oil model has three axes (level, dirt, grade). That suggests even simple consumables can carry quality as well as quantity.

### Gaps
- Capacities in litres for oil, coolant, brake/clutch fluid and the fuel tank were not found in any reachable source. Bottle and canister sizes were also not found.
- No reachable source says whether players mix two-stroke fuel themselves; it is sold pre-mixed.
- Tyre prices were not found.

---

## 3. Starting and running the engine, and diagnosing a no-start

### Takeaway
Starting is a short manual ritual: fluids in, choke out if cold, key to the start position.

The interesting design is that each no-start symptom points to a specific subsystem:
- Battery and terminals
- Wiring
- Starter wear
- Fuel delivery
- Spark and timing
- Mixture

Players diagnose these by ear, by smoke colour and with gauges.

### Cited Findings
- **Procedure:**
  - Fill coolant, oil and both brake reservoirs, close the caps and the hood.
  - Pull the choke under the dashboard, then turn the key ([GP first start](https://www.gamepressure.com/my-summer-car/first-engine-start/zaca15)).
  - The ignition has an ACC position, which powers the fuel gauge ([DEV 24 Apr 2021](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/4074045244010463607)).
  - The choke was adjusted on 4 Sep 2017 ([DEV 4 Sep 2017](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/2095718613781297180)).
- **Starter:**
  - Since 20 Aug 2019 a worn starter may refuse to turn ([DEV 20 Aug 2019](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/3556075649737260537)).
  - A worn-starter sound and a fix for glitchy engine starts came on 29 May 2020 ([DEV 29 May 2020](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/3142896212092326924)).
  - The game checks the starter's state before starting ([DEV 24 Oct 2017](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/3111284858387987834)).
- **Hot-wiring:** a screwdriver can hot-wire (the Ruscko is hot-wired this way, [GP Ruscko](https://www.gamepressure.com/my-summer-car/ruscko-car/z1c7e2)). The Satsuma alternator and starter "hotwiring" was fixed in Sep 2025 ([DEV 21 Sep 2025](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/1811138915483564)).
- **Running without a battery:** the engine keeps running without one if a working alternator is connected ([DEV 30 Apr 2018](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/2394103650902724483)).

**No-start and running-fault diagnosis table** (community heuristics, with developer-confirmed symptoms marked [DEV]):

| Symptom | Usual cause | Source |
|---|---|---|
| Nothing happens, no dash lights | Flat or dead battery. The stock battery is weak, and one update left it at charge 40, which was not enough. Also check for a missing ground wire. | [STEAM Oct 2017](https://steamcommunity.com/app/516750/discussions/2/1480982338945353170); [DEV 24 Oct 2017](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/3111284858387987834); [DEV 1 Apr 2021](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/4023377846274320228) |
| Dash lights but no crank | A loose battery terminal (reported bug), the starter wire, or a worn starter [DEV] | [STEAM via search, thread not pinned](https://steamcommunity.com/app/516750/discussions/2/3267933887513981077); [DEV 20 Aug 2019](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/3556075649737260537) |
| Battery keeps dying | Alternator wire or belt missing, or a worn alternator. The charge warning light has existed since Aug 2018 [DEV]. | [STEAM via search, thread not pinned](https://steamcommunity.com/app/516750/discussions/2/3267933887513981077); [DEV 18 Aug 2018](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/2444779293768752489) |
| Cranks but won't fire | No fuel in the tank, or a fuel pump, line or strainer fault. One player's rule of thumb: a 1-second crank points to the starter; cranks-but-no-start points to the fuel pump. Spark plugs loose or worn. | [STEAM via search, thread not pinned](https://steamcommunity.com/app/516750/discussions/2/3267933887513981077); [DEV 30 Apr 2018](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/2394103650902724483) |
| Starts badly or idles roughly | Carb mixture, distributor timing, a misaligned cam gear, valves ticking | §4 sources |
| Black smoke when started cold | Normal on a fresh save with worn parts, and it clears when warm. If it persists, suspect a rich carb or a bad piston. | [STEAM 30 Apr 2018](https://steamcommunity.com/app/516750/discussions/2/1696045708660812393) |
| Blue smoke, oil use | Worn pistons [DEV] | [DEV 30 Apr 2018](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/2394103650902724483) |
| White smoke or steam, coolant loss | Head gasket [DEV] | [DEV 4 Sep 2017](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/2095718613781297180); [DEV 9 May 2019](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/2405396896208227983) |
| Shaking and power loss | Worn crankshaft [DEV] | [DEV 4 Sep 2017](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/2095718613781297180) |
| Ticking at idle | Valve clearance | [STEAM Sep 2018](https://steamcommunity.com/app/516750/discussions/2/1736589520004784607) |
| Light pinging or metallic rattle under load | Ignition too advanced | [STEAM 30 Apr 2018](https://steamcommunity.com/app/516750/discussions/2/1696045708660812393) |
| Overheating | Lean mixture [DEV], low coolant, head gasket, grille or hood choice [DEV] | [DEV 1 Apr 2021](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/4023377846274320228); [DEV 18 Aug 2018](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/2444779293768752489); [STEAM](https://steamcommunity.com/app/516750/discussions/2/2592234299552537097) |
| Stutters when low on fuel | Low-fuel starvation [DEV] | [DEV 9 May 2019](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/2405396896208227983) |

**Diagnostic tools in the game:**
- The dipstick and the ruler.
- The fuel-mixture (AFR) gauge, 549 mk.
- The tachometer, 829 mk.
- "Extra gauges", 299 mk ([DATA car parts](https://pindrop.gg/my-summer-car/car-parts)).
- The dyno at Fleetari's ([DEV 23 Dec 2019](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/2592316573861843697)).
- Visible leaks ([DEV 20 Aug 2019](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/3556075649737260537)).
- The failed-inspection sheet, in Finnish: "Hylätty" means rejected ([STEAM via search](https://steamcommunity.com/app/516750/discussions/2/1291817837619662273)).
- Many players also use the external save editor MSCEditor to read part condition ([GitHub MSCEditor](https://github.com/durkhaz/MSCEditor)).

### Inferences
- The game never shows a diagnostic UI. Every fault is shown through sound, smoke colour, gauges, leaks or behaviour, which is why the community built tables like the one above.
- A Roblox version could keep this "diegetic diagnosis" and add an optional in-world tool, such as a code reader or test light, for players less familiar with cars.

### Gaps
- The exact key-turn behaviour (hold to crank? separate steps for ACC, ON and START?) is not described in any reachable source.
- No minimum battery charge for cranking was found, other than one player's report that charge 40 failed and 100 worked.

---

## 4. Tuning: carburettor, ignition timing, cam timing, valves and gearing

### Takeaway
Tuning means turning screws in discrete steps (mouse-wheel notches) while listening and watching a gauge:
- **Carb mixture:** aim for about 14.05–16 air-fuel ratio (AFR) to pass inspection, or about 13.1 for maximum power.
- **Distributor:** advance it until it pings, then back off one notch.
- **Cam gear:** line up the timing mark.
- **Valves:** eight screws, set to just short of ticking.

Fleetari will set the engine to factory spec (1,290 mk) or tune it (4,065 mk).

### Cited Findings

**Carburettor**
- **Internal data:** the carb record holds `IdleAdjust` (the screw setting), `Min`, `Max` and `Dirt` ([CODE Carburator.cs](https://raw.githubusercontent.com/tommojphillips/ModAPI/HEAD/ModAPI/Database/GameParts/Carburator.cs)).
- **Patch history:**
  - New minimum and maximum mixture limits for all carbs ([DEV 24 Oct 2017](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/3111284858387987834)).
  - The AFR calculation was reworked, and fluctuating mixture and revs became normal behaviour ([DEV 9 May 2019](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/2405396896208227983)).
  - Running lean now raises engine temperature ([DEV 1 Apr 2021](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/4023377846274320228)).
  - Fixed: throttle and mixture could be adjusted on a carb that wasn't fitted ([DEV feed, 13 Mar 2017](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=516750&count=100&maxlength=0&feeds=steam_community_announcements)).
- **Inspection range:**
  - Inspection needs an AFR of at least 14.05 ([DATA inspection](https://pindrop.gg/my-summer-car/guides/pass-inspection)).
  - The wiki says the stock carb passes between 14.05 and 16.0 ([WIKI-S Carburator](https://my-summer-car.fandom.com/wiki/Carburator)).
- **Player targets:**
  - A gauge reading of 13.1 gives the most power (Dec 2017 and Apr 2024 posts).
  - About 14 is the inspection-safe choice.
  - One player runs 12.5.
  - Sources: [STEAM racing-carb thread](https://steamcommunity.com/app/516750/discussions/2/1489992713702612606); [WIKI-S/STEAM via search](https://steamcommunity.com/app/516750/discussions/2/3103515720273106883).
- **Stock carb by hand (2016):**
  - A quick setting: scroll down 30 notches, then up 24.
  - 3–5 notches either way is usually enough for a smooth idle.
  - These are pre-2017 values ([STEAM 3–4 Nov 2016](https://steamcommunity.com/app/516750/discussions/2/282992646968117272)).
- **Twin and racing carbs:** both need tuning; twin carbs need their own adjustment ([WIKI-S upgrading guide](https://my-summer-car.fandom.com/wiki/Satsuma_upgrading_guide)).
  - Racing carbs have four screws, which should be turned equally so the cylinders stay matched. One player starts them at 16 in the save editor ([STEAM Dec 2017](https://steamcommunity.com/app/516750/discussions/2/1489992713702612606)).
  - Another player's editor value of 14.15 read 13.1–13.3 on the gauge, depending on engine temperature ([STEAM Apr 2024](https://steamcommunity.com/app/516750/discussions/2/1489992713702612606)).

**Ignition timing (distributor)**
- **Added:** spark-timing adjustment on the distributor arrived on 30 Apr 2018 ([DEV 30 Apr 2018](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/2394103650902724483)).
- **Internal data:** the distributor record holds `SparkAngle` and `MaxAngle` ([CODE Distributor.cs](https://raw.githubusercontent.com/tommojphillips/ModAPI/HEAD/ModAPI/Database/GameParts/Distributor.cs)).
- **Community method:**
  - Warm the engine and loosen the distributor.
  - Rotate it clockwise until a faint metallic rattle or ping starts, back off one notch, and retighten straight away. Revving with it loose shifts the setting.
  - Others set it for the highest idle RPM (anywhere from stalling to about 1,000 rpm) or until the "chirping" stops.
  - Source: [STEAM 30 Apr 2018](https://steamcommunity.com/app/516750/discussions/2/1696045708660812393).
- **Reported value:** one player's save editor showed spark timing at 14.5. This is a single anecdote ([STEAM via search](https://steamcommunity.com/app/516750/discussions/2/3103515720273106883)).

**Cam timing**
- Camshaft alignment by turning the cam-gear bolt was added on 23 Feb 2018 ([DEV 23 Feb 2018](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/2361446846770050715)).
- Align the gear's mark with the blade on the block, at about 10 o'clock ([GP engine](https://www.gamepressure.com/my-summer-car/engine-and-gearbox/zcc810)).
- Internally the cam gear stores an `Angle` float ([CODE CamshaftGear.cs](https://raw.githubusercontent.com/tommojphillips/ModAPI/HEAD/ModAPI/Database/GameParts/CamshaftGear.cs)).

**Valves (rocker shaft, 8 screws, screwdriver)**
- **Screw order** along the head: exhaust, intake, intake, exhaust, exhaust, intake, intake, exhaust ([STEAM Sep 2018](https://steamcommunity.com/app/516750/discussions/2/1736589520004784607)).
- **Internal data:** the rocker-shaft record holds `MinIntake`, `MaxIntake`, `MinExhaust` and `MaxExhaust` ([CODE RockerShaft.cs](https://raw.githubusercontent.com/tommojphillips/ModAPI/HEAD/ModAPI/Database/GameParts/RockerShaft.cs)).
- **Before Aug 2018 (outdated):**
  - Each screw had 18 positions. Positions 1–6 and 14–18 ticked; 7–13 were silent.
  - The method was to scroll down 18 to bottom out, then up to the chosen position. Position 7 was preferred.
  - Source: [STEAM Nov 2016](https://steamcommunity.com/app/516750/discussions/2/282992646968117272).
- **18 Aug 2018 change:** valve adjustment became more precise, with smaller tolerances and less play at each end. The developer warned not to rev the engine until valves are re-adjusted ([DEV 18 Aug 2018](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/2444779293768752489)).
  - After this update, the best editor values were intake 8 and exhaust 7 (exhaust used to be 8). Fleetari's engine tuning sets these exactly ([STEAM Sep 2018](https://steamcommunity.com/app/516750/discussions/2/1736589520004784607)).
- **Methods by hand** ([STEAM Sep 2018](https://steamcommunity.com/app/516750/discussions/2/1736589520004784607)):
  - "20 down, then 7 up".
  - Or loosen until it ticks, then go up one notch. This is said to cost at most 2–3 hp against the optimum.
- **Trade-off:** tighter intake valves add top-end power but cost low-RPM power ([STEAM Apr 2024](https://steamcommunity.com/app/516750/discussions/2/1489992713702612606)).
- **12 Aug 2021 fix:** screws jumped to the wrong setting; screw rotation now matches the adjustment ([DEV 12 Aug 2021](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/4516534149055559856)).

**Gearing and other adjustments**
- **Final drive:** changed at Fleetari via the brochure's "Final gear change" job for 1,350 mk ([DATA car parts](https://pindrop.gg/my-summer-car/car-parts)).
  - Stock is 4.286, and the shortest option one player recalls is 4.625 ([STEAM via search](https://steamcommunity.com/app/516750/discussions/2/1777136225030915309)).
  - 3.700 is the longest and is said to allow more than 200 km/h ([WIKI-S Satsuma AMP](https://my-summer-car.fandom.com/wiki/Satsuma_AMP)).
  - Players in 2016 used 3.7 for speed, 3.9–4.1 for rally, and said 4.110 or lower with rally tyres earned the 200 km/h achievement ([STEAM Nov–Dec 2016](https://steamcommunity.com/app/516750/discussions/2/282992646965999493)).
  - There is no aftermarket gearbox, and individual gear ratios can't be changed ([STEAM 2016](https://steamcommunity.com/app/516750/discussions/2/282992646965999493)).
- **Fleetari engine services:**
  - "Engine adjustment factory spec", 1,290 mk.
  - "Engine tuning", 4,065 mk.
  - "Wheel alignment", 495 mk.
  - Source: [DATA car parts](https://pindrop.gg/my-summer-car/car-parts).
- **Front alignment:** set with the steering-rod adjusters, and must be within ±0.1 at inspection ([DATA inspection](https://pindrop.gg/my-summer-car/guides/pass-inspection)).
- **Rally dampers:** bump and rebound settings were added ([DEV 29 May 2020](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/3142896212092326924)).
- **Mods:** a Nexus mod adds sliders for valve lash, distributor timing and mixture, a sign that players find the by-ear process fiddly ([Nexus 11033](https://www.nexusmods.com/mysummercar/mods/11033), via search).

### Inferences
- Each tuning variable is a bounded float with a hidden optimum and an audible failure band:
  - Ticking valves.
  - Pinging timing.
  - Smoke or overheating from a bad mixture.
- That is a cheap pattern to build: a number with a sound mapped to its distance from the optimum.
- A paid "factory spec" service gives players who don't want to learn tuning a money sink as an alternative.

### Gaps
- No reachable source gives the numeric optimum for `SparkAngle`.
- No source gives the stock individual gear ratios.
- No source gives the full list of final-drive ratios between 3.700 and 4.625.

---

## 5. Performance and aftermarket parts

### Takeaway
Upgrades come from "Jokke's parts magazine" in the home garage, a 46-item catalogue priced from 49 to 9,550 mk. You mail the order slip, then pay and collect at Teimo's shop after a delay.

Fleetari sells installation services such as the roll cage and N2O refills.

Racing exhaust parts and N2O fail inspection. Measured power gains are small and poorly documented.

### Cited Findings

**Ordering flow:**
1. Pick a part in the magazine; this produces an envelope.
2. Post it in the mailbox by Teimo's shop ([GP custom parts](https://www.gamepressure.com/my-summer-car/how-to-get-customized-parts/zdca18)).
3. Teimo phones when the parcel has arrived, typically after 1–2 in-game days. Delivery-time reports conflict (see Gaps) ([WIKI-S upgrading guide](https://my-summer-car.fandom.com/wiki/Satsuma_upgrading_guide)).
4. Pay at the counter during opening hours. The parts appear outside on the loading bay ([STEAM via search](https://steamcommunity.com/app/516750/discussions/2/1741090666220396600)).

From launch, already-bought parts can't be reordered, and the postal price depends on what is delivered ([DEV 8 Nov 2016](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/182787402058821351)).

**Jokke's parts magazine, the performance, racing and tuning pages** ([DATA car parts](https://pindrop.gg/my-summer-car/car-parts), build of 10 Dec 2023). Legality reports are community ([STEAM 1](https://steamcommunity.com/app/516750/discussions/2/2273701484013349210), [STEAM 2](https://steamcommunity.com/app/516750/discussions/2/2273701484009552324)) unless marked.

| Part | mk | What it does / requires | Passes inspection? |
|---|---|---|---|
| Twin carburettors | 1,750 | Needs tuning | Reported yes |
| Racing carburettors | 7,250 | High-performance carbs ([DEV 4 Sep 2017](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/2095718613781297180)). Required for N2O ([WIKI-S](https://my-summer-car.fandom.com/wiki/Satsuma_upgrading_guide)). | Disputed |
| N2O kit | 5,145 | Added 4 Sep 2017. Boost drops as bottle pressure falls ([STEAM](https://steamcommunity.com/app/516750/discussions/2/3317485462239189631)). Refill at Fleetari's for 850 mk ([DATA](https://pindrop.gg/my-summer-car/car-parts)). | Reported no |
| Steel headers | 649 | Require the racing exhaust and racing muffler | No ([WIKI-S](https://my-summer-car.fandom.com/wiki/Satsuma_upgrading_guide)) |
| Racing exhaust | 429 | — | No |
| Racing muffler | 169 | — | No |
| Racing flywheel | 1,495 | Lowers engine mass and inertia ([DEV 23 Feb 2018](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/2361446846770050715)) | Reported yes |
| Racing radiator | 1,215 | Better cooling | Reported yes |
| Fuel mixture gauge | 549 | Reads AFR | — |
| Tachometer | 829 | Racing tachometer added 19 Dec 2016 | — |
| Extra gauges | 299 | — | — |
| Rally suspension kit | 9,550 | Suspension upgrades since 24 Oct 2017 | Reported yes; a 2021 list bans "long coil springs" |
| Rally steering wheel | 895 | Added 19 Dec 2016 | — |
| Sport steering wheel | 349 | — | — |
| Racing harness | 645 | Rally requirement | — |
| Bucket seat (driver) | 5,095 | Added 19 Dec 2016 | Reported yes |
| Ratchet set | 359 | Tool | — |

**The rest of the catalogue** ([DATA car parts](https://pindrop.gg/my-summer-car/car-parts)):
- **Audio:** subwoofers 1,995; CD player 1,395.
- **Body:** window grille 219; front spoiler 249; rear spoiler 199; rear spoiler 2 329; fender flares 1,195; fibreglass hood 2,245 (added 29 May 2017).
- **"Poulstery":** zebra, leopard or plush seat covers 278; wheel covers 49; dash covers 295; black window wrap 299.
- **Tuning:** marker lights 239 (added 24 Oct 2018); antenna 319; dual exhaust tip 59 (both added 23 Dec 2019).
- **Wheelsets:** steelwide 1,205; octo 1,895; hayosiko 1,975; slot 1,950; spoke 2,200; turbine 2,310; racing 2,545; rally 2,590.
- **Inspection:** rally and slick tyres are reported to fail ([STEAM](https://steamcommunity.com/app/516750/discussions/2/2273701484013349210)).

**Fleetari install jobs:**
- Roll cage install 5,500 mk; removal 790 mk; N2O bottle fill 850 mk ([DATA car parts](https://pindrop.gg/my-summer-car/car-parts)).
- The roll cage itself appeared on 19 Dec 2016 ([DEV 19 Dec 2016](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/91593398114561214)).

**Measured or claimed effects** (community, little controlled data):
- **Muffler removal on the dyno:** removing only the muffler (one 7 mm bolt) gave +6 hp with the stock carb and +3 hp with twin or racing carbs ([overtake.gg dyno thread](https://overtake.gg/threads/satsuma-horsepower-comparison.161624)).
- **A larger four-setup dyno comparison** (Stock; "Stock+" with headers, racing flywheel, exhaust and muffler; twin carb; racing carb) exists, but its figures could not be retrieved (HTTP 403) ([overtake.gg](https://www.overtake.gg/threads/satsuma-horsepower-comparison-updated.163895/)).
- **Dyno history:** Fleetari's dynamometer arrived on 23 Dec 2019, and its HP reading was corrected on 29 May 2020 ([DEV 23 Dec 2019](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/2592316573861843697); [DEV 29 May 2020](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/3142896212092326924)).
- **Developer performance changes:** high-RPM Satsuma performance was reduced on 9 May 2019 and reworked (marked work in progress) on 29 May 2020 ([DEV 9 May 2019](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/2405396896208227983); [DEV 29 May 2020](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/3142896212092326924)).
- **Top-speed anecdotes:**
  - About 120 km/h fully stock (one player, Sep 2018, [STEAM](https://steamcommunity.com/app/516750/discussions/2/1736589520004784607)).
  - Over 200 km/h with a long final drive plus twin carbs, racing radiator, racing exhaust and headers. That build is shown in "My Summer Car - 200km/h With Satsuma" by The Swamphell ([YouTube](https://www.youtube.com/watch?v=f-HcG1sPKKg); setup from the listing text via search).
  - 0–100 km/h in 18 s on a worn car (anecdote, [STEAM](https://steamcommunity.com/app/516750/discussions/2/1742229167228183340)).
- **Engine damage:** players disagree on whether racing carbs and N2O wreck engines. Over-revving destroyed three pistons and the crankshaft in one report ([STEAM](https://steamcommunity.com/app/516750/discussions/2/3317485462239189631)).
- **Mod-only parts:** turbochargers, superchargers and "racing ECUs" seen in videos are mods, not the base game. For example, MOP ships compatibility rules for "SatsumaTurboCharger" and "SuperchargerForSatsuma" mods ([CODE MOP file tree](https://api.github.com/repos/Athlon007/MOP/git/trees/HEAD?recursive=1); [Nexus 7355](https://nexusmods.com/mysummercar/mods/7355)).

### Inferences
- The catalogue creates a legal-versus-fast tension: the strongest parts (headers, racing exhaust, N2O) fail inspection. That gives players a choice between a street-legal car and a race car, and a reason to swap parts back before inspection day.
- A mail order with a delivery delay and pickup in person turns every upgrade into a trip, which is part of the game's pacing.

### Gaps
- Prices and the source of the GT trim parts were not found.
- Exact delivery time is contradictory. Reports range from about 1.5 hours of real time to 2 in-game working days.
- Dyno horsepower for each setup (other than the muffler test) was not retrieved.
- Prices may have changed after the Dec 2023 build.

---

## 6. Wear, damage and repair

### Takeaway
Since 29 May 2017, engine and drivetrain parts carry hidden wear values. They start randomised and fail with recognisable symptoms; for example, pistons lose power below 10% and die at 0%.

Crashes deform the body, bend suspension, puncture tyres, detach parts and loosen bolts.

Fleetari repairs or replaces parts from a 21-item price list. A cheaper rally parts salesman sells 12 engine parts.

### Cited Findings
- **The wear system:**
  - Wear and failure for engine and gearbox parts, with randomised starting condition, were added on 29 May 2017. Water pump and alternator friction now count toward engine friction ([DEV 29 May 2017](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/1904306757827036965)).
  - Fleetari repairs individual parts (same patch).
  - Engine wear values were reset on 9 May 2019 ([DEV 9 May 2019](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/2405396896208227983)).
- **Parts that wear:**
  - A mod lists 12: pistons, fuel pump, water pump, alternator, starter, clutch disc, gearbox, crankshaft, head gasket, rocker shaft, spark plugs and alternator belt ([Nexus 2291](https://www.nexusmods.com/mysummercar/mods/2291/)).
  - Internally, pistons carry a `Wear` float, and many parts (crankshaft, bearings, head gasket, alternator, starter, clutch plates and others) carry a `Time` float, whose meaning is undocumented ([CODE DatabaseMotor.cs](https://raw.githubusercontent.com/tommojphillips/ModAPI/HEAD/ModAPI/Database/DatabaseMotor.cs); [CODE GamePartWear.cs](https://raw.githubusercontent.com/tommojphillips/ModAPI/HEAD/ModAPI/Database/GameParts/GamePartWear.cs); [CODE GamePartTime.cs](https://raw.githubusercontent.com/tommojphillips/ModAPI/HEAD/ModAPI/Database/GameParts/GamePartTime.cs)).
- **Thresholds and rates:**
  - Pistons lose power below 10% condition and fail completely at 0%. The head gasket wears more slowly than before. More force is now needed to break the suspension ([DEV 20 Jun 2017](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/3044845282405975469)).
  - Inspection requires every piston's wear value to be at least 10 ([DATA inspection](https://pindrop.gg/my-summer-car/guides/pass-inspection)).
  - Fuel pump wear and clutch wear were added in May 2019; spark plugs wear from Apr 2018 (DEV, see §11).
- **Community wear anecdotes** (mostly from before the 2019 wear reduction, so they overstate wear):
  - At about 1,750 on the odometer: crankshaft and rocker shaft around 65%, gearbox around 45% ([STEAM 2018](https://steamcommunity.com/app/516750/discussions/2/1489992713689102491)).
  - Head gaskets gone after 54 km and after 185 km ([STEAM](https://steamcommunity.com/app/516750/discussions/2/3317484899036503621), [STEAM](https://steamcommunity.com/app/516750/discussions/2/1734336452592553754)).
  - Piston and crankshaft wear rates were cut in 2019 ([WIKI-S Piston](https://my-summer-car.fandom.com/wiki/Piston)).
- **Symptoms (all [DEV]):**
  - Crankshaft: shaking and power loss.
  - Head gasket: steam, coolant loss and white smoke.
  - Pistons: blue smoke and oil burn.
  - Starter: may refuse to turn.
  - Alternator: weaker charging, then the warning light.
  - Head gasket damage is also visible on the part ([DEV 17 Apr 2017](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/75841595763002940)).
  - Piston wear is visible ([DEV 20 Aug 2019](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/3556075649737260537)).
- **Overheating:**
  - The engine was made to run hotter and overheat more easily ([DEV 18 Aug 2018](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/2444779293768752489)).
  - Overheating was then reduced ([DEV 9 May 2019](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/2405396896208227983)).
  - Running lean raises temperature ([DEV 1 Apr 2021](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/4023377846274320228)).
- **Crash damage:**
  - Total suspension failure became possible ([DEV 29 May 2017](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/1904306757827036965)). Later the suspension usually bends instead (Fleetari straightens it), and only very hard hits break it off ([DEV 23 Feb 2018](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/2361446846770050715)).
  - The battery can come loose ([DEV 30 Apr 2018](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/2394103650902724483)), and front spoilers can break off ([DEV 23 Dec 2018](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/2417769111294179049)).
  - A random bolt can loosen ([DEV 29 May 2020](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/3142896212092326924)).
  - Body deformation is saved in a separate `meshsave.txt` ([DEV 18 Aug 2018](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/2444779293768752489)), and no longer happens while the car is stationary ([DEV 15 Nov 2019](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/3657414904091244288)).
  - Bent corners: a wheel corner rotated more than 0.5 from its undamaged angle fails inspection, as does a damaged windscreen ([DATA inspection](https://pindrop.gg/my-summer-car/guides/pass-inspection)).
- **Fleetari's repair shop** (Loppe, open Mon–Fri 08:00–16:00, [WIKI-S Repair shop](https://my-summer-car.fandom.com/wiki/Repair_shop); [GP wheels](https://www.gamepressure.com/my-summer-car/where-to-find-wheels/z7c7e8)).
  - Service brochure, 21 jobs, start-of-game prices in mk ([DATA car parts](https://pindrop.gg/my-summer-car/car-parts)):

| Job | mk | Job | mk |
|---|---|---|---|
| Final gear change | 1,350 | Wheel alignment | 495 |
| Car body (sheet metal and rust) | 8,750 | Brake check and repair | 1,230 |
| Door left / right | 1,230 each | Repair of broken engine parts | 2,915 |
| Fender left / right | 845 each | Engine adjustment, factory spec | 1,290 |
| Hood | 620 | Engine tuning | 4,065 |
| Bootlid | 475 | Windshield replacement | 2,110 |
| Bumper front / rear | 780 each | Suspension mounts straightening | 9,200 |
| Front grille | 510 | Roll cage install / removal | 5,500 / 790 |
| — | — | Nitrous oxide bottle fill | 850 |

  - Paint jobs, per the wiki: regular 10,150, metallic 18,950, custom artist 21,700 ([WIKI-S Repair shop](https://my-summer-car.fandom.com/wiki/Repair_shop)).
  - The wiki also says the shop gives a 10% discount, rising to 40% if you do vandalism for Fleetari; this may be dated ([WIKI-S](https://my-summer-car.fandom.com/wiki/Repair_shop)).
  - Broken engine parts are repaired only if they are left loose in his office ([WIKI-S](https://my-summer-car.fandom.com/wiki/Repair_shop)).
  - Players report repaired parts come back at about 50% condition, while new parts arrive above 90% ([STEAM 2017–18](https://steamcommunity.com/app/516750/discussions/2/1489992713689102491)).
- **Replacement engine parts, Fleetari vs the rally parts salesman (mk)** ([DATA car parts](https://pindrop.gg/my-summer-car/car-parts); [DATA rally](https://pindrop.gg/my-summer-car/guides/rally)):
  - Piston 349 vs 200 each.
  - Crankshaft 915 vs 400.
  - Rocker shaft 729 vs 300.
  - Head gasket 329 vs 150.
  - Alternator 425 vs 200.
  - Starter 295 vs 100.
  - Water pump 350 vs 150.
  - Fuel pump 320 vs 100.
  - Clutch disc 375 vs 200.
  - Fleetari only: gearbox 1,950, oil pan 520, engine block 2,490.
  - Fleetari has stocked spare engine parts since 20 Jun 2017 ([DEV](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/3044845282405975469)).
  - The salesman works at the rally (PinDrop notes his prices undercut Fleetari's on all 12 shared parts).
  - Buying all 12 shared parts from him instead of Fleetari saves 2,734 mk. [CALC] A full Fleetari refresh of the pistons, crank, rocker shaft, head gasket, water pump, alternator, starter and gearbox costs 6,389 mk.

### Inferences
- Wear is invisible without third-party tools. Players learn condition only from symptoms, which suits realism but frustrates many. A Roblox version should consider an in-game "condition check", for example a Fleetari diagnostic job or a tool.
- Price ladder: a full engine refresh (about 6,400 mk) is far cheaper than the biggest catalogue items (rally kit 9,550 mk) or a body restoration (8,750 mk). Upkeep stays affordable while customisation is the long-term money sink.

### Gaps
- Official wear rates per km or per hour are not available.
- Oil-starvation thresholds and temperature limits for engine failure were not found.
- Repair prices for individual parts at Fleetari are unknown beyond the flat 2,915 mk "broken engine parts" job.
- Tyre prices were not found.

---

## 7. Vehicle inspection and registration

### Takeaway
Inspection is a 325 mk, weekday-only, data-driven checklist of 33 thresholds. It covers bolt tightness, wear, alignment, AFR, tyre health, lights, battery charge and safety items. A single failure fails the car.

Passing gives license plates for 28 days. Without it, police fine the car.

### Cited Findings
- **Basics:**
  - The Lindell inspection shop is about 90 m from Teimo's shop ([WIKI-S](https://my-summer-car.fandom.com/wiki/Lindell_inspection_shop); [DATA](https://pindrop.gg/my-summer-car/guides/pass-inspection)).
  - Open weekdays 08:00–16:00; the door opens at 8, 10, 12 and 14. Opening hours have applied since 31 Jul 2017 ([DEV 31 Jul 2017](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/2093463643466112953)).
  - 325 mk per attempt, including failures ([DATA inspection](https://pindrop.gg/my-summer-car/guides/pass-inspection)).
- **Procedure:**
  - Drive onto the lift, switch off, apply the handbrake and talk to the inspector.
  - A pass gives plates; a fail gives a sheet listing the reasons ([GP inspection](https://gamepressure.com/my-summer-car/how-to-pass-technical-inspection/zcca17)).
  - The car must be within 2 units of the inspection spot ([DATA](https://pindrop.gg/my-summer-car/guides/pass-inspection)).
- **The 33 checks (thresholds, build of Dec 2023)** ([DATA inspection](https://pindrop.gg/my-summer-car/guides/pass-inspection)):
  - **Electrics:** battery charge ≥ 80; headlights and rear lights fitted; headlights bolted.
  - **Brakes:** brake efficiency ≥ 0.9; handbrake ≥ 39.
  - **Steering:** column ≥ 15; rack ≥ 30; each rod ≥ 7; wheel fitted; front alignment within ±0.1.
  - **Suspension:** trail arms and wishbones ≥ 15; rear shocks ≥ 23; front shocks ≥ 52; both rear springs fitted; each corner within 0.5 of its undamaged angle.
  - **Body and safety:** panels and dash parts fitted; windscreen undamaged; driver seat ≥ 28; subframe ≥ 30; warning triangle within 3 units of the car.
  - **Engine and fuel:** engine and exhaust fitted; fuel line bolted; fuel tank ≥ 55; gear linkage ≥ 46; AFR ≥ 14.05; each piston's wear value ≥ 10.
  - **Tyres:** tyre types 0, 3 and 4 rejected. Each tyre's health must exceed a limit drawn at random between 45 and 65 at every inspection.
- **Developer changes:**
  - A handbrake bug that made inspection always fail was fixed ([DEV 17 Apr 2017](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/75841595763002940)).
  - **29 May 2020** ([DEV 29 May 2020](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/3142896212092326924)):
    - Periodic re-inspection was introduced.
    - The inspection now also checks suspension damage, engine tune and emissions.
    - A bug that let cars with failed brakes pass was fixed.
    - Worn but in-limit tyres can pass.
- **Aftermarket parts:**
  - Gamepressure's 2019 advice ("no custom parts") is too broad ([GP inspection](https://gamepressure.com/my-summer-car/how-to-pass-technical-inspection/zcca17)).
  - Community lists ban racing exhaust, racing muffler, steel headers, N2O, slicks and rally tyres. Racing carbs are disputed.
  - Twin carbs, racing radiator, racing flywheel, rally suspension and bucket seat are reported OK ([STEAM](https://steamcommunity.com/app/516750/discussions/2/2273701484013349210)).
  - Any exhaust smoke reportedly fails ([STEAM](https://steamcommunity.com/app/516750/discussions/2/1640918469746707060)).
- **Validity:** 28 days after a pass, with a reminder letter on day 21 ([DATA inspection](https://pindrop.gg/my-summer-car/guides/pass-inspection)).
- **Other effects of the result:**
  - The player's stress drops 25 on a pass and rises 45 on a fail ([DATA inspection](https://pindrop.gg/my-summer-car/guides/pass-inspection)).
  - The rally entry form accepts only inspected cars ([DATA rally](https://pindrop.gg/my-summer-car/guides/rally)).
- **Police:**
  - Police fine an uninspected Satsuma ([DEV 24 Oct 2017](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/3111284858387987834)).
  - Fines are counted in day-fines: an unregistered car on the highway costs 8 day-fines, and speeding costs 1 day-fine per km/h over the limit ([WIKI-S Fine](https://my-summer-car.fandom.com/wiki/Fine)).
  - Since 8 Sep 2025, passenger cars also need a windshield tax sticker ([DEV 8 Sep 2025](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/1809869180152126)).

### Inferences
- The inspection is the game's main progression gate for the car. It is built entirely from the same per-part data as the simulation (tightness counters, wear floats, alignment angles, AFR), so it costs little extra code.
- The randomised tyre-health limit stops players from gaming the threshold exactly.

### Gaps
- The markka value of a day-fine was not found.
- Inspection behaviour for every individual aftermarket part is community-reported, not data-confirmed.

---

## 8. Driving model

### Takeaway
The driving model is a third-party Unity vehicle-physics package (components `CarDynamics`, `Drivetrain`, `Axles`, `Wheel`) that the developer has tuned for years, with these features:
- A 4-speed manual.
- Optional auto-clutch.
- Steering-wheel and H-shifter support with force feedback.
- Gear grinding.
- Clutch and pedal tuning settings.
- Aerodynamic lift and body roll.

A stock Satsuma reportedly tops out around 120 km/h. A long final drive and racing parts reach about 200 km/h.

### Cited Findings
- **Controls:**
  - Throttle, brake and steering on the move keys; gear up and gear down; clutch; handbrake; lights; wipers; indicators; and a "Nitro" or boost key for some cars ([GP controls](https://www.gamepressure.com/my-summer-car/controls/zec80c)).
  - Gamepressure's vehicle pages name G for gear up, B for gear down, and Enter to toggle driving mode ([GP Kekmet](https://www.gamepressure.com/my-summer-car/kekmet-tractor/z4c7e5); [GP Jonnez](https://www.gamepressure.com/my-summer-car/jonnez-es-minibike/z4c7df)).
  - An optional gear indicator came on 8 Nov 2016 ([DEV](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/182787402058821351)).
- **Hardware support:**
  - The store page lists steering-wheel and shifter support ([DEV store](https://store.steampowered.com/app/516750/My_Summer_Car/)).
  - Force feedback works on all vehicles ([DEV 13 Mar 2017](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/75838332271222106)), via a bundled force-feedback plugin whose crash without a compatible wheel was fixed ([DEV 29 May 2017](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/1904306757827036965)).
  - The analog clutch engages slightly earlier ([DEV 23 Feb 2018](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/2361446846770050715)).
  - A clutch-precision setting and brake/throttle delay settings were added ([DEV 29 May 2020](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/3142896212092326924)).
- **Manual-gearbox realism:**
  - Gears grind on missed shifts, but only with an H-shifter and manual clutch ([DEV 29 May 2017](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/1904306757827036965)).
  - An auto-clutch mode exists, with starter help for auto-clutch users on the van, tractor and truck ([DEV 30 Oct 2016](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/212060165302805241)). An auto-clutch setting linked to clutch wear was fixed ([DEV 20 Aug 2019](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/3556075649737260537)).
  - The gear lever shakes ([DEV 30 Apr 2018](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/2394103650902724483)), and the shift sound became 3D ([DEV 30 Oct 2016](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/212060165302805241)).
- **Physics changes over time:**
  - New standard suspension and handling ([DEV 24 Oct 2017](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/3111284858387987834)).
  - Basic aerodynamic lift, which makes the car less stable at speed, and weaker brakes ([DEV 5 Dec 2017](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/2152021858915498437)).
  - Wheel inertia and performance retuned for the Satsuma, Hayosiko, Ruscko and Ferndale ([DEV 23 Feb 2018](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/2361446846770050715)).
  - More precise Ackermann steering, and a brake-balance bug fixed ([DEV 30 Apr 2018](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/2394103650902724483)).
  - Higher centre of gravity, and suspension and drivetrain retuned ([DEV 29 May 2020](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/3142896212092326924)).
  - More accurate physics steps below 40–50 FPS ([DEV 29 May 2017](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/1904306757827036965)).
- **Speed:**
  - About 120 km/h stock (one player, 2018, [STEAM](https://steamcommunity.com/app/516750/discussions/2/1736589520004784607)).
  - Over 200 km/h with the 3.700 final drive and racing parts ([WIKI-S](https://my-summer-car.fandom.com/wiki/Satsuma_AMP); [STEAM 2016](https://steamcommunity.com/app/516750/discussions/2/282992646965999493)).
  - Seatbelts were added, and driving without one became an offence ([DEV 5 Dec 2017](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/2152021858915498437)).
- **Sound design:**
  - The engine sample was pitched up so the engine sounds like it revs higher ([DEV 24 Oct 2017](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/3111284858387987834)).
  - Radiator fan sound ([DEV 29 May 2017](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/1904306757827036965)).
  - Worn-starter and suspension-squeak sounds ([DEV 29 May 2020](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/3142896212092326924)).
  - Tyre explosions ([DEV 30 Dec 2024](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/1786573930972625)).
  - Players also rely on mechanical sounds for tuning: valve ticks, ignition pings, and gear grinds (§4).
- **Developer intent:** in a Dec 2016 interview the developer framed MSC around realism. Building is meant to be painstaking so that success and loss both feel meaningful, and permadeath makes fast driving feel risky ([Inverse, 1 Dec 2016](https://www.inverse.com/article/24082-my-summer-car-developer-johannes-rojola-intervie)).
- **Physics quirks the developer patched:**
  - The truck's waste hose was made to detach under force so the truck would stop being launched into the sky ([DEV 28 Oct 2016](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/212060165296469633)).
  - Parts floated or stuck after removal, for example the racing radiator ([DEV 8 Nov 2016](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/182787402058821351)).
  - The Satsuma lost tyre grip on load ([DEV 24 Nov 2016](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/91591419809175632)).
  - The popular MOP performance mod exists partly because so many physics objects are active. It freezes distant vehicles by disabling `CarDynamics` and `Axles` and making the Rigidbody kinematic ([CODE MOP Vehicle.cs](https://raw.githubusercontent.com/Athlon007/MOP/HEAD/MOP/src/Vehicles/Vehicle.cs)).

### Inferences
- The driving feel comes from a general-purpose physics package plus layered "flavour" systems (lift, centre of gravity, grinding, pedal delays), not from bespoke physics.
- In Roblox, a constraint-based chassis (or an established community chassis) plus similar flavour layers is the comparable approach.

### Gaps
- The Satsuma's stock gear ratios, power and torque figures, and an official top speed are not available.
- The default key bindings for throttle, brake and clutch are not confirmed from text sources.

---

## 9. The other vehicles

### Takeaway
Every other vehicle serves a job or errand:
- **Gifu:** septic pumping.
- **Kekmet:** firewood, haybales and recovery.
- **Hayosiko:** groceries.
- **Jonnez:** cheap early mobility.
- **Boat:** lake shortcut.
- **Ferndale:** loaner.
- **Ruscko:** puzzle reward.

Each has its own fuel type and start-up ritual, which teaches the player about engines before the Satsuma runs.

### Cited Findings
(Compiled from developer patch notes, the Gamepressure vehicle pages and wiki search snippets.)

**Source keys used in the table:**
- **GP:** Gamepressure pages for the [Gifu](https://www.gamepressure.com/my-summer-car/gifu-truck/z3c7e4), [Hayosiko](https://www.gamepressure.com/my-summer-car/hayosiko-the-blue-van/z0c7e1), [Kekmet](https://www.gamepressure.com/my-summer-car/kekmet-tractor/z4c7e5), [Jonnez](https://www.gamepressure.com/my-summer-car/jonnez-es-minibike/z4c7df), [Ferndale](https://www.gamepressure.com/my-summer-car/ferndale-muscle-car/zfc7e0), [Ruscko](https://www.gamepressure.com/my-summer-car/ruscko-car/z1c7e2) and [boat](https://www.gamepressure.com/my-summer-car/boat/z3c7de).
- **W:** wiki via search, for the [Gifu](https://my-summer-car.fandom.com/wiki/Gifu), [Fuel](https://my-summer-car.fandom.com/wiki/Fuel), [Kekmet](https://my-summer-car.fandom.com/wiki/Kekmet), [Trailer](https://my-summer-car.fandom.com/wiki/Trailer), [Jonnez ES](https://my-summer-car.fandom.com/wiki/Jonnez_ES), [Burnet Ferndale](https://my-summer-car.fandom.com/wiki/Burnet_Ferndale), [Ruscko](https://my-summer-car.fandom.com/wiki/Ruscko), [Boat](https://my-summer-car.fandom.com/wiki/Boat), [Hayosiko maker](https://my-summer-car.fandom.com/wiki/Hayosiko_(manufacturer)) and [Septic jobs](https://my-summer-car.fandom.com/wiki/Pumping_septic_tanks).
- **D:** developer patch notes (dates in §11).

| Vehicle | Basis | Role | How you get it | Fuel / tank | Drivetrain and controls | Signature mechanics |
|---|---|---|---|---|---|---|
| **Gifu** (septic truck) | Finnish Sisu truck; the wiki says a 1982 M-162 (GP, W) | Septic-tank pumping. Each full tank pays 1,200 mk. The sludge is dumped at the wastewater plant for 1 mk per 7 L, minimum 150 mk. Dumping it on the ground is a felony (D 24 Oct 2017; W). | Keys from the uncle. Since 9 May 2019 the uncle owns the truck (D; W) | Diesel or fuel oil; 300 L (W). A fill costs over 1,000 mk (GP); a wiki snippet says about 400 mk (conflict). | Worn 14 L turbo inline-6, 265 hp (W). 12 forward gears with hi/lo range (W). H-shifter users must rev-match (D 24 Oct 2018). | Engine-driven vacuum pump whose speed rises with RPM, plus a hand throttle (D 9 May 2019). Tank holds 10,000 L, about 2,500 L per job (W). Air brakes, an air leak and body roll (D 29 May 2020). Beacon (D 18 Aug 2018). 80 km/h police limit (D 31 Jul 2017). |
| **Hayosiko Pace** (van) | 2nd-gen Toyota HiAce (W) | Groceries and hauling (GP) | The uncle's van. Take grandma's errand, then "TAKE VAN KEYS". Availability is random (GP). | Diesel; 40 L; about 30 L per 100 km (W) | 2.2 L diesel inline-4, 63 hp, 143 Nm, 4-speed, rear-wheel drive. 0–100 km/h in about 40 s (W). | Return it with fuel oil in the tank and the uncle is fined and sells the van (GP). 80 km/h police limit (D). |
| **Kekmet** (tractor) + trailer | Valmet 502 (W) | Firewood, haybales, towing; the front loader lifts cars (GP) | Available from the start under the uncle's carport (GP) | Diesel or fuel oil; 65 L (W) | 3-speed with hi/lo range: 6 forward, 2 reverse (W). Diff lock; parking brake on by default since 29 May 2020 (D). | Front-loader hydraulics: left mouse button raises, right lowers (GP). Loader height raised and a rope attachment added (D 29 May 2020). Trailer holds 160 pieces of firewood or 8 bales and hitches only to the Kekmet (W). No fuel-oil tax with a haybale on the flatbed (D 29 May 2020). |
| **Jonnez ES** (moped) | Suzuki PV50 with an 80 cc kit (GP, W) | Early, cheap mobility | At home at the start, with a full tank (GP) | Two-stroke; 3.4–3.5 L (W); 99 mk canister | 4-speed sequential; 90–91 km/h (W) | Fuel tap ON/OFF/RES, kick-start, kill switch (GP; D 9 May 2019). Can be loaded into the van or boat (GP). Rack for 30 kg (D 20 Aug 2019). Fine for riding without a helmet (D 15 Nov 2019). Higher fuel use (D 30 Dec 2024). |
| **Burnet Ferndale** | 1960s–70s Dodge (GP) | Loaner muscle car | Fleetari's car, lent while your Satsuma is at his workshop. He takes it back if you keep it too long (GP; D 5 Feb 2017; D 30 Dec 2024). | Petrol; 79 L (W) | 7.2 L V8, 312 hp at 4,500 rpm; 3-speed automatic, the only one in the game; 177 km/h; 0–100 km/h in about 9 s (W) | Torque-converter simulation (D 30 Apr 2018). Line lock on the Boost button (D 23 Dec 2019). More power (D 1 Apr 2021). |
| **Ruscko** (small estate) | Skoda Octavia, model year given as 1958 or 1960 (W, GP) | Small car you can sleep in (GP) | Locked in a shed across the lake with a wasp nest inside. Tow it out with the Kekmet, submerge it for about 2 minutes, then hot-wire it with a screwdriver. Or win the keys at the card game ventti (GP; W). | Petrol; 30 L (W) | Not found | Police fine it for having no plates or registration since 29 May 2020. Deliberately "made worse" in 2020–21 (D). |
| **Boat** | "Tarja" outboard, based on Valmet's Terhi (W) | Lake shortcut to the shop and the island (GP) | Moored at your pier at the start (GP) | Two-stroke; 4 L; no fuel gauge (GP; W) | 250 cc 2-cylinder, 15 hp; N/1/R gears; 23 km/h (W) | Pull-cord start by yanking the mouse. Push it off with J when aground (GP). Fuel use since 17 Apr 2017 (D). |

**Rest of the world's vehicles:**
- **Pena's green Fittan:** a Fiat/Seat 133 driven drunk on the dirt roads. It can tow you home ([WIKI-S Fittan](https://my-summer-car.fandom.com/wiki/Fittan); D 23 Dec 2018).
- **Highway traffic:** a red Fittan, a Gifu beer lorry, the "Lamores", the bus, a white "Pölsa" and a yellow "Svoboda" ([WIKI-S Vehicles](https://my-summer-car.fandom.com/wiki/Vehicles)). Highway AI dips its high beams ([DEV 30 Dec 2024](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/1786573930972625)) and avoids parked player cars ([DEV 8 Sep 2025](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/1809869180152126)).
- **Bus:** rideable, with timetables (D 5 Feb 2017; 20 Aug 2019).
- **Train:** a hazard that can hit you, up to 140 km/h ([DEV 20 Mar 2017](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/75839063731624015); W).
- **Combine harvester:** the "Arvo-Algotson 3000"; the farmer phones to ask for it back ([WIKI-S Vehicles](https://my-summer-car.fandom.com/wiki/Vehicles)).
- **Rally cars:**
  - AI rally cars race on weekends ([DEV 20 Aug 2019](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/3556075649737260537)).
  - The rally is Satsuma-only.
  - **Entry fee and prizes (gold / silver / bronze)** ([DATA rally](https://pindrop.gg/my-summer-car/guides/rally)):
    - Junior: entry 500 mk; prizes 2,500 / 1,750 / 1,000 mk.
    - Amateur: entry 1,000 mk; prizes 8,000 / 5,000 / 3,000 mk.
  - **Seven registration checks:** a helmet, an inspected car, a harness, a roll cage, a fire extinguisher, acceptable tyres, and the driver not drunk.
- **Fuel-oil loophole:** cheap fuel oil was added at Teimo's on 18 Aug 2018, and it is illegal to use as diesel ([DEV 18 Aug 2018](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/2444779293768752489)).

### Inferences
- The secondary vehicles stage the learning curve. You kick-start a moped, pull-start a boat, work hi/lo range on the tractor and rev-match the truck, all before attempting the Satsuma. They also supply the income (septic and firewood jobs) that funds the Satsuma.

### Gaps
- Top speeds of the Gifu, Hayosiko and Kekmet were not found.
- The Ruscko's engine and gearbox were not found.
- Firewood job pay was not found.
- The Gifu's consumption (2.2 L/km, per a wiki snippet) looks implausible.
- These vehicle facts were compiled from a parallel search; the wiki snippets were not checked against full pages.

---

## 10. Implementation clues: how MSC builds parts, bolts and vehicles

### Takeaway
MSC is a Unity 5 game whose logic lives largely in PlayMaker visual-script state machines (FSMs).
- **Parts:** each part has a data record (installed, bolted, damaged, plus wear and time floats) under `Database/DatabaseMotor`, separate from the physical prop.
- **Bolts:** these are PlayMaker FSMs named `BoltCheck` or `Use`.
- **Attachment:** installed parts hang on Unity joints with break forces, so they can be torn off.
- **Physics:** a third-party vehicle-physics package (`CarDynamics`, `Drivetrain`, `Axles`, `Wheel`).

### Cited Findings
- **Engine and middleware:**
  - Unity 5 ([Wikipedia](https://en.wikipedia.org/wiki/My_Summer_Car)). A Nov 2022 Steam thread says the game moved from Unity 4 to Unity 5 in 2015 ([STEAM via search](https://steamcommunity.com/app/516750/discussions/2/6118730946115363554)).
  - A 64-bit build came on 30 Apr 2018 ([DEV](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/2394103650902724483)), and DirectX 11 on 10 Jan 2022 ([DEV](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/4224939386890972197)).
- **PlayMaker evidence:**
  - Mods hook game logic as PlayMaker `FsmStateAction`s. MOP replaces game actions such as `CustomSatsumaBumperAttach/Detach`, `CustomToggleAllBoltsAction`, `MasterAudioAssembleCustom` and `WindscreenRepairJob` ([CODE MOP file tree](https://api.github.com/repos/Athlon007/MOP/git/trees/HEAD?recursive=1)).
  - MSCLoader ships a set of helper methods for working with PlayMaker FSMs ([MSCLoader wiki](https://github.com/piotrulos/MSCModLoader/wiki/Methods_T_MSCLoader_PlayMakerExtensions)).
- **Vehicle physics:** MOP reads `Rigidbody`, `CarDynamics`, `Axles` (whose `allWheels[]` is a list of `Wheel` objects) and `Drivetrain` on each vehicle ([CODE MOP Vehicle.cs](https://raw.githubusercontent.com/Athlon007/MOP/HEAD/MOP/src/Vehicles/Vehicle.cs)). A runtime tuner mod edits each car's Engine, Drivetrain and Axles values ([MSTuner](https://www.racedepartment.com/downloads/mstuner.15295/), via search). The commercial package's name is not confirmed (see Gaps).
- **Satsuma object layout:** the root has a `CarSimulation` child, which has an `Engine` child that is active only while the engine runs ([CODE ModAPI Satsuma.cs](https://raw.githubusercontent.com/tommojphillips/ModAPI/HEAD/ModAPI/Database/Vehicles/Satsuma.cs)). MOP reports tow hooks `HookFront`/`HookRear` (an FSM with an `Attached` bool), a `FuelTank` FSM, a `LOD` FSM, and `HingeJoint`s on opening panels ([CODE MOP Vehicle.cs](https://raw.githubusercontent.com/Athlon007/MOP/HEAD/MOP/src/Vehicles/Vehicle.cs)).
- **Part database:**
  - `Database/DatabaseMotor` has one child per part: Block, Oilpan, Headgasket, Piston1–4, Crankshaft, CrankBearing1–3, RockerShaft, Camshaft, CamshaftGear, Timingchain, Timingcover, Valvecover, Cylinderhead, Carburator, Airfilter, Fuelpump, FuelLine, Headers, Distributor, Alternator, Starter, Waterpump, WaterpumpPulley, Gearbox, ClutchPressureplate, ClutchCoverplate, ClutchPlate, Flywheel, Drivegear, Crankwheel, Engineplate, InspectionCover ([CODE DatabaseMotor.cs](https://raw.githubusercontent.com/tommojphillips/ModAPI/HEAD/ModAPI/Database/DatabaseMotor.cs)).
  - There is also a `Database/DatabaseMechanics` object ([CODE](https://raw.githubusercontent.com/tommojphillips/ModAPI/HEAD/ModAPI/Database/DatabaseMechanics.cs)).
- **FSM variables per part:**
  - Common to every part: bools `Bolted`, `Installed` and `Damaged`, and object references `ThisPart`, `New` and `Damaged` (intact and broken meshes, so damage works by swapping models) plus `Trigger` ([CODE GamePart.cs](https://raw.githubusercontent.com/tommojphillips/ModAPI/HEAD/ModAPI/Database/GameParts/GamePart.cs)).
  - Specialised extra variables:
    - Pistons: `Wear`.
    - Many parts: `Time`.
    - Carb: `IdleAdjust`, `Min`, `Max`, `Dirt`.
    - Distributor: `SparkAngle`, `MaxAngle`.
    - Rocker shaft: `Min/MaxIntake`, `Min/MaxExhaust`.
    - Cam gear: `Angle` (plus an undocumented int).
    - Oil pan: `Oil`, `OilContamination`, `OilGrade`.
    - Block: `InHoist`.
    - Sources: CODE files linked in §4 and §2; [Block.cs](https://raw.githubusercontent.com/tommojphillips/ModAPI/HEAD/ModAPI/Database/GameParts/Block.cs).
- **Bolts and joints:**
  - Game bolts carry a PlayMaker FSM named `BoltCheck`, or `Use` if there is none. These FSMs restart when re-enabled, which MOP disables ([CODE SatsumaBoltsAntiReload.cs](https://raw.githubusercontent.com/Athlon007/MOP/HEAD/MOP/src/Vehicles/Managers/SatsumaManagers/SatsumaBoltsAntiReload.cs)).
  - Bolted parts sit on `FixedJoint` or `HingeJoint` components with finite `breakForce`/`breakTorque`. MOP temporarily sets these to infinity ("glue") so parts don't fall off while it optimises, which confirms that in normal play joints can break and parts can detach (same source).
- **Wrench sizes as numbers:** ModAPI's bolt-size enum uses 5 mm = 50, 6 = 60, 7 = 69, 8 = 80, 9 = 89, 10 = 100, 11 = 110, 12 = 120, 13 = 129, 14 = 139, 15 = 150, spark-plug wrench = 55 and flat screwdriver = 64 ([MOD BoltSize.cs](https://raw.githubusercontent.com/tommojphillips/ModAPI/HEAD/ModAPI/Attachable/Bolt/BoltSize.cs)). [INF] The odd values (69, 89, 129, 139) suggest they copy the game's internal wrench-size values rather than round millimetres.
- **How modders rebuild part attachment** ([MOD Part.cs](https://raw.githubusercontent.com/tommojphillips/ModAPI/HEAD/ModAPI/Attachable/Part/Part.cs)):
  - A trigger zone shows the "Assemble" prompt. Clicking re-parents the part to a pivot, zeroes its local transform and disables the trigger.
  - There are three attach modes: delete the Rigidbody, make it kinematic, or add a `FixedJoint`.
  - Joint break force scales with total bolt tightness: `breakForce = min + (max − min) × tightness/maxTightness`. Breaking the joint triggers disassembly.
  - Removal is allowed only at zero tightness.
  - Saves store position, rotation, install point and bolt tightness.
- **Other mod frameworks:**
  - MscModApi adds bolts and nuts, painting, kits and boxes, shop entries at Fleetari and Teimo, and install/bolt events ([GitHub MscModApi](https://github.com/MarvinBeym/MscModApi)).
  - An "Attachment System API" targets both MSC and My Winter Car ([Nexus 11728](https://www.nexusmods.com/mysummercar/mods/11728), via search).
  - MSCLoader now loads mods for both MSC and MWC ([MSCLoader README](https://raw.githubusercontent.com/piotrulos/MSCModLoader/master/README.md)).
- **Saves:**
  - Easy Save 2 format (`defaultES2File`) in `AppData\LocalLow\Amistech\My Summer Car`, editable with MSCEditor ([GitHub MSCEditor](https://github.com/durkhaz/MSCEditor)).
  - Body deformation is kept in `meshsave.txt` ([DEV 18 Aug 2018](https://steamstore-a.akamaihd.net/news/externalpost/steam_community_announcements/2444779293768752489)).
  - Save encryption was removed on 28 Oct 2016 ([DEV feed](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=516750&count=100&maxlength=0&feeds=steam_community_announcements)).

### Inferences
- **Architecture to copy:**
  1. A data registry of parts, kept separate from the physical props.
  2. Snap triggers.
  3. Bolts as small state machines with integer tightness.
  4. Joints whose strength scales with tightness.
  5. A central engine simulation that reads the registry (friction, wear, AFR, timing) instead of asking each part every frame.
- **Pitfall to avoid:** hundreds of individually simulated parts and FSMs were a lasting performance and bug source for MSC, as the existence of MOP and the 2016 collision-disable change show.

### Gaps
- The commercial vehicle-physics asset is still unnamed. The community often says "UnityCar", but nothing found ties those class names to that asset.
- No developer statement confirms PlayMaker use.
- The exact game-side names for wrench size and per-bolt tightness are unconfirmed.

---

## 11. Dated change log for the car systems (developer patch notes)
Source for all rows: the [Steam news feed for app 516750](https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=516750&count=100&maxlength=0&feeds=steam_community_announcements). Per-post links are in the earlier sections.

| Date | Car-system changes |
|---|---|
| 24 Oct 2016 | Early Access launch ([Wikipedia](https://en.wikipedia.org/wiki/My_Summer_Car)) |
| 28 Oct 2016 | Front brake nut saving, clutch cover plate, spark plug and fluid-pouring fixes; truck hose detaches under force |
| 30 Oct 2016 | Vehicles respawn after falling off the map; starter help for auto-clutch users; 3D gear-shift sound |
| 8 Nov 2016 | Optional gear indicator; catalogue postal pricing; bolts loosened by damage now saved correctly |
| 24 Nov 2016 | Collisions disabled for tightly bolted parts; jack only works on the ground; Satsuma grip-on-load fix |
| 19 Dec 2016 | Racing tachometer, bucket seat, 4-point harness, roll cage and rally wheel; rally needs safety gear; spark-plug wrench; brake-fluid leak; fuel spills when the tank is detached; steering wheel needs the column; piston bolting now counts |
| 5 Feb 2017 | Fan belt purchasable; truck power down; Fleetari wants his Ferndale back |
| 13 Mar 2017 | Force feedback on all vehicles; longer rear springs; fluid-cap indicator fix |
| 17 Apr 2017 | Moped added; head gasket damage visible; handbrake inspection fix; glovebox and gas cap; boat uses fuel; two-stroke fuel sold |
| 29 May 2017 | **Wear and failure system**; Fleetari repairs parts; total suspension failure; fibreglass hood; fire extinguisher; gear grinding; physics step accuracy |
| 20 Jun 2017 | Spare engine parts at Fleetari; piston thresholds (10% and 0%); slower head-gasket wear |
| 31 Jul 2017 | Ratchet set; new spark-plug fastening; inspection opening hours; 80 km/h limit for truck and van |
| 4 Sep 2017 | **Racing carbs and N2O kit**; engine shake; crank and head-gasket symptoms; adjusted choke |
| 24 Oct 2017 | Battery-condition simulation and charger; new carb mixture limits; suspension upgrades; police fine uninspected cars |
| 5 Dec 2017 | Oil contamination, dipstick and oil filters; aerodynamic lift; **tyre wear and punctures**; seatbelts |
| 23 Feb 2018 | Camshaft alignment; racing flywheel; alternator efficiency depends on wear; brake-fluid level limits braking; suspension bends instead of breaking |
| 30 Apr 2018 | **64-bit**; **wiring work**; spark timing; spark-plug wear; ruler; Ackermann steering; battery can detach; blue smoke from worn pistons |
| 18 Aug 2018 | New Satsuma model (`meshsave.txt`); tighter valve tolerances; cooling depends on hood and grille; charge warning light; puncture from suspension damage; fuel-oil pump |
| 24 Oct 2018 | Fan belt renamed alternator belt; marker lights; spark-plug condition visible; Gifu rev-matching |
| 23 Dec 2018 | Detachable front spoiler; truck and tractor engine sounds |
| 9 May 2019 | AFR rework; fuel-pump and clutch wear; inspection cover; high-RPM nerf; engine wear reset; less overheating; uncle owns the van and truck |
| 20 Aug 2019 | Worn starter can fail; visual leaks; GT trim parts; one brake-lining bolt removed; AI rally cars |
| 15 Nov 2019 | Flywheel can be changed with the gearbox fitted; digging bar; no deformation while stationary; rally helmet |
| 23 Dec 2019 | Dynamometer; Ferndale line lock; side skirts, antenna and dual exhaust tip |
| 29 May 2020 | **Large update:** random bolt loosening on impacts; hose clamps; float-chamber evaporation; clutch-precision and pedal-delay settings; higher centre of gravity; periodic re-inspection with suspension, tune and emissions checks; dyno fix; replaceable bulbs; rally cups |
| 1 Apr 2021 | Lean mixture runs hotter; ground-wire fix; Ferndale buffed; Ruscko nerfed; bolt pickup precision |
| 24 Apr 2021 | Fuel gauge works in ACC |
| 12 Aug 2021 | Valve screw rotation fix; truck bump steer |
| 20 Aug 2021 | Oil-pan infinite leak fix |
| 10 Jan 2022 | DirectX 11 |
| 30 Dec 2024 | Leaving Early Access; tyre-explosion sound; Fleetari reclaims the Ferndale; rally flying-start penalty |
| 8 Jan 2025 | Version 1.0 ([Steam store](https://store.steampowered.com/app/516750/My_Summer_Car/)) |
| 20 Jan 2025 | Odometers fixed and reset |
| 8 Sep 2025 | Windshield tax sticker; electric shock when fitting the alternator or starter with the battery connected |
| 21 Sep 2025 | Alternator and starter hot-wiring fixes (latest post found) |

---

## 12. Video sources found
YouTube search was not possible after the shared web-search quota ran out, and YouTube pages exposed only titles and channels through oEmbed. **View counts and upload dates could not be retrieved.** Researcher #6 covers YouTube in depth.

**Satsuma videos:**
- "Snazzy's My Summer Car Guide: Episode 5.5 - Satsuma GT Guide", Sgt Snazzy ([YouTube](https://www.youtube.com/watch?v=BATcDz4jdPM)).
- "My Summer Car - 200km/h With Satsuma", The Swamphell. The listing describes twin carbs, racing radiator, racing exhaust and headers ([YouTube](https://www.youtube.com/watch?v=f-HcG1sPKKg)).
- "NITRIOUS & INSTALLING NEW PARTS! - My Summer Car Gameplay" ([YouTube](https://www.youtube.com/watch?v=s1nL7sBOcYQ)).
- "How to INSTALL RACING HARNESS in MY SUMMER CAR" ([YouTube](https://www.youtube.com/watch?v=wWlJ3XBiCf4)).

**Gifu job videos:**
- "How to DO GIFU SEPTIC TANK JOB in MY SUMMER CAR", SimDEX ([YouTube](https://www.youtube.com/watch?v=c7oyOMhvxXM)).
- "Sewage Job Guide 2023 - My Summer Car", MSC Jefferson ([YouTube](https://www.youtube.com/watch?v=ERjttyTZRXM)).
- "My Summer Car - Driving The Gifu For The First Time How To Start The Gifu [GUIDE]" ([YouTube](https://www.youtube.com/watch?v=-U78oZOxiGw)).

---

## Takeaways for a Roblox developer
- **Copy the data model, not the bolt count.** Keep one record per part ({installed, bolted, damaged, wear, time} plus part-specific tuning floats), separate from the 3D prop, and drive the engine simulation and the inspection from it. MSC's about 280 fasteners at 8 notches each is a niche feature; a Roblox build probably wants 20–40% of that, with an optional "realistic mode".
- **Bolting in Roblox:**
  - A ProximityPrompt or tool raycast per bolt, with an integer tightness of 0–N and a wrench-size match that highlights the bolt.
  - Hold to tighten on mobile or gamepad instead of scroll notches.
  - On install, weld the part to the chassis and make it Massless with CanCollide off, as MSC switches off collisions on tight parts.
  - Roblox welds have no break force, so simulate detachment yourself: on a big impact, roll against tightness and then destroy the weld.
- **Server-authoritative state.** MSC is single-player. In Roblox, the server must own part, bolt, fluid and wear state, and the client only requests actions. Validate distance, tool and size on the server.
- **Diegetic feedback is cheap and deep.** Map each hidden variable to a sound or visual:
  - Valve ticks, ignition pings and grinding gears.
  - Black, blue or white smoke.
  - Leaks and gauges (AFR, temperature, charge light).
  - These give "realistic tuning" for the cost of a few floats and audio cues.
- **Inspection as a progression gate.** A data-driven checklist (tightness ≥ X, wear ≥ Y, AFR range, randomised tyre limit) is easy to build, easy to balance and gives players a clear goal. A failure sheet that lists reasons doubles as a tutorial.
- **Economy loop to emulate:**
  - Jobs earn money: septic 1,200 mk per tank; rally 1,000–8,000 mk.
  - Money buys catalogue parts: 49–9,550 mk.
  - Delivery delay, then pickup in person.
  - Install, inspect (325 mk), race.
  - Paid shop services such as "factory tune" (1,290 mk) and body work (475–8,750 mk) let players buy their way past systems they don't enjoy.
- **Physics budget.** MSC needed a community optimisation mod (MOP) to freeze distant vehicles and stop parts reloading. Plan for StreamingEnabled, sleeping or anchored far-away cars, and a few welded assemblies rather than hundreds of free bodies.
- **Use secondary vehicles as tutorials and income:** a moped (kick-start), boat (pull cord), tractor (hi/lo range, loader) and truck (pump job) each teach one mechanic before the project car runs.

## Gaps and unverified claims
- **Fandom wiki not opened** (HTTP 402 to automated access). Every [WIKI-S] item is a search-snippet paraphrase and may be outdated or mis-attributed by the search summariser.
- **Search quota exhausted mid-research.** The shared web-search budget ran out partway through, so several targeted searches (wheel and H-shifter setup guides, final-drive tables, fluid capacities, YouTube statistics) were not run.
- **Bolt table currency.** Sizes come from a Nov 2016 list and a 2019 guide. Post-2019 additions (hose clamps, inspection cover, terminals, the 2019 brake-line change) are only partly reflected. The 8-notches-per-bolt figure is inferred from mod code and inspection thresholds, not confirmed.
- **Satsuma specs.** Engine size (1.0 L, from GP and Cyclowiki), mass (670 kg per Cyclowiki versus the unexplained "557kg" in the object name), tank (36 L, Cyclowiki only), power and stock gear ratios are all unverified.
- **Tuning optimums.** These are player and editor values. AFR 13.1 for power and ≥14.05 for inspection are the best supported. The spark-timing value (14.5) and the valve values (intake 8, exhaust 7) each come from one or two players, and the valve values date from 2018.
- **Prices.** All [DATA] prices are from the Dec 2023 build. Later patches (2024–2025) could have changed them. Catalogue delivery time is contradictory: reports range from about 1.5 hours of real time to 2 in-game working days.
- **Performance numbers.** Only one community dyno delta (muffler removal) is reliable. Top speeds (about 120 km/h stock, about 200 km/h built) are anecdotal.
- **Vehicle physics package.** The class names `CarDynamics`, `Drivetrain`, `Axles` and `Wheel` are confirmed from mod code; the "UnityCar" asset attribution is not.
- **Other vehicles.** Several specs come from wiki snippets only (Gifu 14 L engine and 2.2 L/km; Hayosiko 63 hp; Ferndale 312 hp and 177 km/h; boat 23 km/h). Gifu refuel cost conflicts: over 1,000 mk (GP) versus about 400 mk (wiki snippet).
- **YouTube.** No view counts or upload dates.
- **MSC after Sep 2025.** No patch notes after 21 Sep 2025 were found. Builds pushed without announcements (visible only on SteamDB) were not checked.
