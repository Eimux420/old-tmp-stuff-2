# Cold Start: car build and driving

File 01 of the design plan. Version 2, 20 December 2026. It follows the names, decisions and targets in `00_game_design_plan.md`, and it matches files 02 (survival), 03 (world and economy) and 04 (technical) where they meet. Every number in this file is a starting value for playtests.

Units used in this file:

- 1 stud = 28 cm. A speed in km/h is almost the same number in studs per second (100 km/h = 99 studs/s).
- Weights are in kg and money is in daler (D).
- An in-game hour is 75 real seconds in the daytime (main plan 7.1). Rates that must feel the same by day and by night are given in real seconds.

This file gives the winter rules. What differs in summer is in file 06: tyres, grip, starting, engine heat, the Road Check, dirt and washing and the other vehicles in sections 6 and 7, mud in section 4.2, soft ice in section 2.3 and races in section 9.

## 1. Goals and time targets

### What the car system must do

1. Feel built by hand. Every part is an object you carry, fit and bolt. Every part shows on the car and changes how it starts, sounds and drives.
2. Stay readable. 55 parts and 200 bolts, not the 280 or more fasteners of My Summer Car. Outlines show where parts go, and Halvor's notes teach each part the first time. Nobody should need a wiki.
3. Make winter the opponent. Cold oil, weak batteries, frozen water and thin ice decide whether the car starts and where it can go.
4. Never leave players without a clue. Every fault has a sound, a smell, a drip, a light or a line in Halvor's "won't start" checklist. Only 36% of My Summer Car players ever started their car's engine; we want 60% of players with 4 hours to reach "First spark".
5. Make failure funny, never cruel. Parts fall off and engines cook, but nothing is lost for good, and one mistake costs minutes, not hours.
6. Work on a cheap phone. Every action is a tap or a hold. Bolts are rings drawn on the screen in Work mode, never 3D objects.
7. Stay cheap on the server. One data record per part and a few central loops, so one server can run 16 vehicles easily.

### Time targets

Solo times from main plan section 5. A crew of 3 or 4 should be about twice as fast.

| Milestone | Target | How the car system meets it |
|---|---|---|
| First drive (the van) | Under 1 minute | The scripted first cold start always works within three tries (section 7.4) |
| First part bolted onto the Kettu | Under 5 minutes | The wheels wait in the barn. 16 wheel nuts at 2.4 s each take about 40 s |
| Engine runs ("First spark") | 3 to 4 hours | 18 engine, fuel, cooling and starting parts cost about 1,600 D on the cheap path |
| Road legal | 6 to 8 hours | 18 more parts and 4 winter tyres cost about 1,800 D cheap or 3,000 D new, plus the Road Check |
| Ready for the Ice Cup final | 10 to 12 hours | Helmet, harness, studded tyres and 2 to 4 upgrades cost about 2,250 to 4,000 D |
| Everything | 40 hours or more | Every upgrade, the Open class, fine tuning, the snowmobile project |

Hands-on car work (carrying, fitting, bolting, pouring and tuning) should fill about 1.5 hours of the time to road legal. Pure bolting with the starting wrench is 200 bolts × 2.4 s = 8 minutes. Earning money, finding parts and staying warm fill the rest.

### Money check

| Stage | What is needed | All new | Cheap path (used and found) |
|---|---|---|---|
| First session | Battery | 120 | 120 (bought new at Mirja's shop) |
| Act 2, "First spark" | 18 parts (section 3) | 3,410 | 1,615 |
| Act 3, road legal | 18 parts and 4 winter tyres | 2,960 | 1,790 |
| Total | 37 parts and 4 tyres | 6,490 | 3,525 |

Add about 150 D of oil, coolant and petrol before the first start, and 150 D for the Road Check. The socket set and ratchet (270 D) are optional speed-ups. The money balance belongs to file 03, so this is only a check. A session is 25 to 30 minutes and a focused session earns 700 to 1,000 D. If a solo player spends half of each session on jobs, they keep about 270 to 450 D per session after food and petrol: about 1,900 to 3,200 D by hour 3.5 and 3,800 to 6,300 D by hour 7, plus the 300 D start money. The cheap path needs about 1,900 D for "First spark" and about 3,800 D for road legal, so it meets both targets. An all-new build needs about 6,800 D, so solo players reach it only if they work more.

## 2. The Nordia Kettu 1300 (1978)

### Look

The Kettu ("fox") is a small, boxy two-door saloon: a long flat bonnet, a short boot, round headlights in a flat chrome grille, thin chrome bumpers and big windows. It is fox orange with black rubber trim and white steel wheels. Inside are brown vinyl seats, a dashboard with a wood-look strip, three round gauges, a pull-out choke knob with a small orange lamp and a slot for a cassette radio.

Keep the shapes chunky and low-poly. It must read as "the orange car" from 100 m away and in a thumbnail. The engine bay is roomy, so every part is easy to see and tap on a phone. The shape mixes several real 1970s saloons and never copies the Satsuma from My Summer Car.

### Specs

"Factory tune" means mixture 14.5 and timing 10°. "Best tune" means mixture 13.0 and timing at the knock limit (section 11). Top speed on a flat, dry road is 130 km/h × the square root of (power ÷ 58 hp), unless the gearing limits it first (section 8).

| | Stock | Modified build | Open build |
|---|---|---|---|
| What it has | Factory parts | Twin carburettors, sport camshaft, exhaust header, electronic ignition, rally suspension | Sport camshaft, header, electronic ignition, rally suspension, Halvor's racing carburettor, straight-through exhaust, roll cage |
| Engine | 1,297 cc four-cylinder, overhead valves, one carburettor | Same block | Same block |
| Power, factory tune | 58 hp at 5,500 rpm | 81 hp at 6,000 rpm | 89 hp at 6,300 rpm |
| Power, best tune | 64 hp | 90 hp | 99 hp |
| Torque | 92 Nm at 3,500 rpm | 102 Nm at 4,200 rpm | 106 Nm at 4,600 rpm |
| Rev limit | 6,200 rpm | 6,600 rpm | 6,600 rpm |
| Gearbox | 4-speed manual: 3.66, 2.18, 1.43, 1.00, reverse 3.66 | Same | Same |
| Final drive | 4.11 | 3.70 to 4.88 | 3.70 to 4.88 |
| Drive | Rear-wheel drive, open differential | Limited-slip differential possible | Same |
| Weight (empty, fluids, half a tank) | 840 kg | 840 kg | 865 kg (cage 40 kg on, rear seat 15 kg off) |
| Weight on front and rear wheels | 55% and 45% | 55% and 45% | 54% and 46% |
| Fuel tank and use (game scale, section 8.2) | 40 L, 0.8 L per km | 0.9 L per km | 1.1 L per km |
| Tyres | 155/80 R13 on steel wheels | Same | Same, race studs allowed |
| Ground clearance | 15 cm | 18 cm | 18 cm |
| Top speed, dry, factory tune | 130 km/h | 154 km/h | 161 km/h |
| Top speed, dry, best tune | 137 km/h | 162 km/h | 170 km/h (3.70 or 4.11 final drive) |
| 0 to 100 km/h, dry | 16 s | 12 s | 10.5 s |
| Seats | 4 (2 front with the driver on the left, rear bench for 2) | 4 | 2 (the cage replaces the rear seat) |
| Size | 4.05 m long, 1.60 m wide, 1.38 m high (14.5 × 5.7 × 4.9 studs), wheelbase 2.40 m | Same | Same |

### The car on arrival

The Kettu sits on four wooden blocks in the barn. The body is whole, the paint is faded on the roof and the sills have a little rust that is only for looks. The engine block sits on the engine stand beside the car.

30 of the 55 parts are in the barn: 18 good and 12 broken. 25 are missing.

These parts are already fitted to the shell, so the wheels can go on in minute 3: both front corners (strut, hub and disc brake), the rear axle with its drum brakes, the steering rack and column, the dashboard, the wiring loom, the heater, the left door, the cracked windscreen, and the rotten fuel lines and brake lines. The other barn parts are in wooden boxes marked MOTOR, BODY and SEATS. The four wheels lean against the wall.

Every broken part has a paper tag in Halvor's handwriting that says why it broke. Each tag teaches one winter lesson:

| Broken part | Halvor's tag |
|---|---|
| Radiator and hoses | "Filled with plain water. It froze and split. Use antifreeze." |
| Battery | "Left flat in the cold. It froze and cracked." |
| Head gasket | "Blew when the radiator split and the engine cooked." |
| Pistons and rods | "One piston cracked. Replace the set." |
| Clutch and flywheel | "Worn to the rivets." |
| Starter motor | "Seized with rust. A rebuild kit at the workbench can save it." |
| Spark plugs | "Worn out. Cheap. Buy new." |
| Exhaust pipe and silencer | "Rusted through." |
| Fuel lines, brake lines | "Rotten. Never trust old brake lines." |
| Front corner, right | "Strut leaks and the brake sticks. A rebuild kit can save it." |
| Windscreen | "An icicle fell on it." |

## 3. Parts list

### How to read the table

- **Fit first:** parts that must already be in place. "Engine in the car" means the engine has been lifted in with the hoist (section 4).
- **Bolts:** count × size in mm. Sizes are information only: every tool fits every bolt. Bolts always come with the part, so nobody ever buys or loses a bolt.
- **Barn state:** good (works, condition 60 to 90%), broken (must be replaced or rebuilt) or missing.
- **New D:** Oskari's price. "Order" means Oskari orders it: you pay at once, in person or by phone, and it is delivered free to your farm's mailbox the next in-game morning (main plan 7.3, file 03). Big parts come on a pallet beside the mailbox. Everything else is on his shelf.
- **Used D:** Bengt's price range. Price = new × (0.35 + 0.35 × condition), the formula in file 03, rounded to the nearest 5 D, for condition 40 to 85%. Head gaskets, spark plugs and brake lines are "new only": Bengt never sells them.
- **Also found:** "factory, fixed" is one copy per farm, always in the same spot in the old Nordia factory, condition 60 to 80%. "Factory bins" hold random free parts, condition 20 to 50%, refilled every 7 in-game days. Northpoint works the same way but is further away and rarer. Mirja's shop sells some items new.
- **Carry:** one hand is under 5 kg, at full walking speed. Two hands is 5 to 25 kg, at 80% speed with no running or jumping. Two players is 25 to 60 kg or big glass, at 70% speed; one player can move it alone on the free parts trolley at 50% speed. The hoist lifts the assembled engine.

### The 55 parts

| # | Part | Group | Fit first | Bolts | Barn state | New D | Used D | Also found | Carry | If missing, worn or loose |
|---|---|---|---|---|---|---|---|---|---|---|
| 1 | Engine block with crankshaft | Engine | Nothing (engine stand) | 3 × 14 (mounts) | Good, on the stand | 900, order | 440 to 585 | None | Two players (55 kg) | Missing: no engine. Does not wear. Frost plug popped (section 6.2): leaks coolant, overheats; an engine kit fixes it. Loose mounts: heavy shaking, engine parts loosen twice as fast |
| 2 | Pistons and rods (set of 4) | Engine | Block | 8 × 10 | Broken, one cracked | 420, order | 205 to 270 | None | One hand | Missing: no start. Worn: less power, blue smoke, burns oil. Loose: knocking, then the engine seizes |
| 3 | Camshaft and timing chain, with cover | Engine | Block | 3 × 8, 1 × 12 | Good, in a box | 220, order | 110 to 140 | Northpoint crates (sport cam) | One hand | Missing: no start. Worn: rattle at idle, 5% less power. Loose: timing slips, rough running, then no start |
| 4 | Oil pump | Engine | Pistons | 3 × 10 | Missing | 140 | 70 to 90 | Factory bins | One hand | Missing: oil light on, the engine seizes after 60 s running. Worn or loose: oil light flickers at idle, engine wears twice as fast |
| 5 | Oil pan with drain plug | Engine | Oil pump | 6 × 10, 1 × 17 (plug) | Good, in a box | 90 | 45 to 60 | Factory bins | One hand | Missing: oil pours out. Loose: drips oil, loses 1 L per 50 km |
| 6 | Head gasket | Engine | Pistons, camshaft | None (held by the head bolts) | Broken, blown | 45 | New only | None | One hand | Missing or blown: white smoke, coolant loss, overheating, hard starts. Worn: slow coolant loss |
| 7 | Cylinder head, with valves and rocker shaft | Engine | Head gasket | 8 × 14 | Good, in a box | 480, order | 235 to 310 | None | Two hands (16 kg) | Missing: no start. Worn: less compression. Loose: hissing, less compression, the head gasket blows within 10 km |
| 8 | Valve cover | Engine | Cylinder head | 4 × 8 | Good, in a box | 60 | 30 to 40 | Factory bins | One hand | Missing: oil sprays out, oil light within 10 km. Loose: oil drips on the exhaust, burning smell |
| 9 | Carburettor, with intake manifold and air filter | Engine | Cylinder head | 4 × 12 | Missing | 260, order | 125 to 170 | Northpoint crates | One hand | Missing: cranks, never fires. Worn: hard starts, uneven idle. Loose: air leak, runs lean, hisses, stalls |
| 10 | Exhaust manifold | Engine | Cylinder head | 4 × 12 | Missing | 150 | 75 to 95 | None | Two hands (7 kg) | Missing: runs but very loud, fails the Road Check. Loose: ticking, louder |
| 11 | Exhaust pipe and silencer | Engine | Exhaust manifold, engine in the car | 4 × 12 | Broken, rusted through | 190 | 95 to 125 | None | Two hands (12 kg) | Missing or broken: very loud, fails the Road Check. Loose: rattles, scrapes on bumps, falls off |
| 12 | Distributor and coil | Engine | Camshaft | 1 × 10, 2 × 8 | Missing | 160 | 80 to 105 | Factory, fixed | One hand | Missing: cranks, never fires. Worn: misfires, hard cold starts. Loose: timing drifts by up to 4° |
| 13 | Spark plugs (set of 4) | Engine | Cylinder head | 4 × 21 (plug socket) | Broken, worn out | 40 | New only | Mirja's shop (40) | One hand | Missing: no start. Worn: misfires, weak cold starts, less power. Loose: ticking, less compression |
| 14 | Clutch and flywheel | Drivetrain | Block | 6 × 10 | Broken, disc worn to the rivets | 260, order | 125 to 170 | None | Two hands (12 kg) | Missing: the engine runs but the car does not move. Worn: slips (revs rise, speed does not), burning smell. Loose: judder when pulling away |
| 15 | Gearbox, with gear lever | Drivetrain | Clutch, engine in the car | 6 × 14 | Missing | 520, order | 255 to 335 | Factory, fixed | Two players (28 kg) | Missing: the car does not move. Worn: grinds, jumps out of gear. Loose: clunks, jumps out of gear |
| 16 | Driveshaft | Drivetrain | Gearbox, rear axle | 4 × 12 | Missing | 210, order | 105 to 135 | None | Two hands (9 kg) | Missing: the car does not move. Worn: shakes above 80 km/h. Loose: clunks on the throttle, then drops and the car stops |
| 17 | Rear axle, with differential and leaf springs | Drivetrain | Nothing | 4 × 17 | Good, fitted | 700, order | 345 to 455 | None | Two players (55 kg) | Missing: no rear wheels. Worn: whines. Loose: the car steers itself under power |
| 18 | Fuel pump (mechanical) | Fuel | Camshaft | 2 × 10 | Missing | 110 | 55 to 70 | Factory bins | One hand | Missing: runs 3 s on the petrol already in the carburettor, then dies. Worn: stutters at high rpm. Loose: drips petrol, smell |
| 19 | Fuel lines | Fuel | Fuel tank | 4 × 8 (clamps) | Broken, cracked, fitted | 70 | 35 to 45 | None | One hand | Missing: no petrol reaches the engine. Broken or loose: drips petrol, smell, loses 1 L per in-game hour |
| 20 | Fuel tank | Fuel | Nothing | 4 × 12 | Missing | 190, order | 95 to 125 | None | Two hands (9 kg) | Missing: nowhere to put petrol. Loose: knocks on bumps, then drops |
| 21 | Water pump | Cooling | Block | 4 × 10 | Missing | 150 | 75 to 95 | Factory bins | One hand | Missing: overheats within 2 minutes. Worn: squeals, drips coolant. Loose: drips coolant |
| 22 | Thermostat | Cooling | Cylinder head | 2 × 10 | Missing | 35 | 15 to 25 | Factory bins | One hand | Missing: runs cold, warm-up and heater take twice as long. Worn: sticks shut, overheats. Loose: drips coolant |
| 23 | Radiator and hoses | Cooling | Water pump, thermostat, engine in the car | 2 × 10, 4 × 8 (clamps) | Broken, split by frozen water | 240, order | 120 to 155 | None | Two hands (7 kg) | Missing: overheats within 2 minutes. Split: green drips, temperature climbs. Loose: hose drips, steam |
| 24 | Heater (core and fan) | Cooling | Nothing | 4 × 8 | Good, fitted | 180, order | 90 to 115 | None | One hand | Missing: no cabin heat, windows fog. Worn: weak heat. Loose: rattles, drips inside |
| 25 | Battery | Electrics | Nothing | 3 × 10 (2 terminals, 1 clamp) | Broken, frozen and cracked | 120 | 60 to 80 | Mirja's shop (new, 120) | Two hands (14 kg) | Missing: nothing electric works. Worn: holds less charge. Loose terminal: start power × 0.3, dash lights flicker |
| 26 | Wiring loom | Electrics | Nothing | None; 9 plugs | Good, fitted | 300, order | 145 to 195 | None | Two hands (6 kg) | Plug off: that circuit is dead and the plug is named. Wet or worn: lights flicker, weak spark |
| 27 | Starter motor | Electrics | Clutch and flywheel | 2 × 14 | Broken, seized (a rebuild kit can save it) | 190 | 95 to 125 | Northpoint crates | One hand | Missing or seized: the key turns, dash lights on, nothing else. Worn: slow crank. Loose: grinds, slow crank |
| 28 | Alternator and fan belt | Electrics | Water pump | 2 × 12 | Missing | 220 | 110 to 140 | Northpoint, fixed | Two hands (6 kg) | Missing: no charging, and the belt also turns the water pump, so the engine overheats. Worn: battery light flickers, slow charge. Loose: belt squeals and slips |
| 29 | Headlights (pair) | Electrics | Nothing | 4 × 8 | Missing | 140 | 70 to 90 | Factory bins | One hand | Missing: dark at night, fails the Road Check. Worn: dim (range × 0.7). Loose: beam points at the road |
| 30 | Rear lights (pair, with brake lights and indicators) | Electrics | Nothing | 4 × 8 | Missing | 90 | 45 to 60 | Factory bins | One hand | Missing: fails the Road Check. Worn: one bulb out. Loose: flickers |
| 31 | Wipers and washer | Electrics | Windscreen | 2 × 10 | Missing | 120 | 60 to 80 | Factory bins | One hand | Missing: snow builds up on the glass while it snows. Worn: streaks. Loose: stops halfway |
| 32 | Brake master cylinder | Brakes | Nothing | 2 × 12 | Missing | 170, order | 85 to 110 | None | One hand | Missing: no foot brake. Worn: soft pedal, longer stops. Loose: drips fluid, then no brakes (brake light) |
| 33 | Brake lines | Brakes | Master cylinder | 6 × 10 | Broken, rusted, fitted | 110 | New only | None | One hand | Missing: no foot brake. Rusted: brakes at 30%, drips. Loose: drips fluid, soft pedal |
| 34 | Rear brakes (pair of drums) | Brakes | Rear axle | 4 × 12 | Good, fitted | 180, order | 90 to 115 | None | Two hands (14 kg) | Missing: brakes 40% weaker, no handbrake. Worn shoes: squeal, longer stops. Loose: grinds, pulls to one side |
| 35 | Handbrake | Brakes | Rear brakes | 3 × 10 | Missing | 80 | 40 to 50 | Factory bins | One hand | Missing: the parked car rolls on slopes, fails the Road Check. Worn or loose: weak hold |
| 36 | Front corner, left (strut, hub, disc brake) | Suspension and steering | Nothing | 3 × 12, 2 × 14 | Good, fitted | 280, order | 135 to 180 | None | Two hands (18 kg) | Missing: no front wheel. Worn: bouncy, pulls when braking. Loose: clunks, pulls to one side |
| 37 | Front corner, right | Suspension and steering | Nothing | 3 × 12, 2 × 14 | Broken, leaking strut and sticking brake, fitted (a rebuild kit can save it) | 280, order | 135 to 180 | None | Two hands (18 kg) | Broken: pulls right, the brake drags and gets hot. Otherwise as the left corner |
| 38 | Rear shock absorbers (pair) | Suspension and steering | Rear axle | 4 × 12 | Missing | 160 | 80 to 105 | Northpoint crates | One hand | Missing: bouncy rear, 10% less grip on bumps, fails the Road Check. Worn: bouncy. Loose: clunks |
| 39 | Steering rack, with column and track rods | Suspension and steering | Nothing | 2 × 14, 2 × 17 | Good, fitted | 340, order | 165 to 220 | None | Two hands (10 kg) | Missing: no steering. Worn: play in the steering. Loose: the car wanders and clunks |
| 40 | Steering wheel | Suspension and steering | Steering rack | 1 × 19 | Missing | 70 | 35 to 45 | Factory, fixed | One hand | Missing: cannot steer. Loose: turns before the wheels do, then comes off in your hands |
| 41 | Bonnet | Body | Nothing (must be off to hoist the engine) | 4 × 10 | Missing | 180, order | 90 to 115 | None | Two hands (14 kg) | Missing: snow falls on the engine (wet loom, harder starts), fails the Road Check. Loose: flaps, flies off above 80 km/h |
| 42 | Door, left | Body | Nothing | 4 × 12 | Good, fitted | 240, order | 120 to 155 | None | Two hands (22 kg) | Missing: cold cabin (heater at half), fails the Road Check. Loose: rattles, swings open on bumps |
| 43 | Door, right | Body | Nothing | 4 × 12 | Missing | 240, order | 120 to 155 | None | Two hands (22 kg) | As the left door |
| 44 | Front bumper and grille | Body | Nothing | 3 × 12 | Missing | 150 | 75 to 95 | Factory bins | Two hands (8 kg) | Missing: the radiator takes double crash damage, fails the Road Check. Loose: rattles, falls off |
| 45 | Rear bumper | Body | Nothing | 2 × 12 | Missing | 110 | 55 to 70 | Factory bins | Two hands (6 kg) | Missing: the fuel tank takes double crash damage, fails the Road Check. Loose: rattles, falls off |
| 46 | Windscreen | Body | Nothing | None (rubber seal) | Broken, cracked, fitted | 200, order | 100 to 130 | None | Two players (big glass) | Missing: wind and snow inside, heater useless, fails the Road Check. Cracked: fails the Road Check, breaks in a medium crash |
| 47 | Driver's seat, with belt | Interior | Nothing | 4 × 12 | Good, in a box | 160, order | 80 to 105 | Factory bins | Two hands (12 kg) | Missing: nobody can drive. Loose: slides when braking, fails the Road Check |
| 48 | Passenger seat, with belt | Interior | Nothing | 4 × 12 | Missing | 160, order | 80 to 105 | Factory bins | Two hands (12 kg) | Missing: one seat fewer, fails the Road Check. Loose: as the driver's seat |
| 49 | Rear seat | Interior | Nothing | 2 × 10 | Missing | 120, order | 60 to 80 | Factory bins | Two hands (15 kg) | Missing: two seats fewer (not on the Road Check). The roll cage replaces it |
| 50 | Dashboard (gauges, switches, ignition, choke knob) | Interior | Wiring loom | 2 × 10 | Good, fitted | 250, order | 125 to 160 | None | Two hands (9 kg) | Missing: no ignition, no start. Worn: a gauge sticks. Loose: rattles, gauges flicker |
| 51 | Cassette radio | Interior | Dashboard | 2 × 8 | Missing | 90 | 45 to 60 | Northpoint, fixed | One hand | Missing: no music. Loose: music skips on bumps |
| 52 to 55 | Wheel (steel rim and tyre), 4 of them | Wheels | Front corner (front) or rear brakes (rear) | 4 × 19 each | Good, against the wall, old summer tyres | Wheel 140; winter tyre 75 | Wheel 70 to 90; tyre 35 to 50 | Northpoint crates (studded tyres) | Two hands (11 kg), or roll it | Missing: the car cannot move. Summer tyres: poor grip on snow and ice, fail the Road Check. Tread below 30%: grip × 0.85. Loose: wobbles, then the wheel rolls away |

Parts with no bolts are fitted differently. The head gasket is held by the head bolts. The windscreen has one "seal" ring that you hold for 4 s. Each of the 9 loom plugs (starter, coil, alternator, dashboard, headlights, rear lights, wipers, heater fan, radio) is tapped once to connect. Plugs connect in 0.5 s and are not counted as bolts.

Tyres change at the workbench: put a wheel and a tyre on it and hold for 5 s. Oskari fits tyres for free when you buy them from him.

Bengt buys any part for 20% of its new price × condition, at least 5 D (file 03). That is always below his selling price, so trading with him never makes money.

Small parts ride in the backpack as data (file 04): spark plugs, the head gasket, the thermostat and the consumables in section 6.3 (bulbs, blades, belts, pads, shoes, filters).

### Totals by group

| Group | Parts | Bolts | Good | Broken | Missing | To get | New D | Cheap path D |
|---|---|---|---|---|---|---|---|---|
| Engine | 13 | 56 | 5 | 4 | 4 | 8 | 1,405 | 820 |
| Drivetrain | 4 | 20 | 1 | 1 | 2 | 3 | 990 | 295 |
| Fuel | 3 | 10 | 0 | 1 | 2 | 3 | 370 | 235 |
| Cooling | 4 | 16 | 1 | 1 | 2 | 3 | 425 | 265 |
| Electrics | 7 | 17 | 1 | 2 | 4 | 6 | 880 | 460 |
| Brakes | 4 | 15 | 1 | 1 | 2 | 3 | 360 | 265 |
| Suspension and steering | 5 | 19 | 2 | 1 | 2 | 3 | 510 | 275 |
| Body | 6 | 17 | 1 | 1 | 4 | 5 | 880 | 555 |
| Interior | 5 | 14 | 2 | 0 | 3 | 3 | 370 | 175 |
| Wheels | 4 | 16 | 4 | 0 | 0 | 4 winter tyres | 300 | 180 |
| **Total** | **55** | **200** | **18** | **12** | **25** | **37 parts, 4 tyres** | **6,490** | **3,525** |

30 of the 55 parts (55%) are in the barn at the start, and 12 of those are broken.

Rules for the cheap path column:

1. Fixed finds are free: gearbox, distributor and coil, steering wheel (factory), alternator, radio (Northpoint). Their new value is 1,060 D.
2. Four items are bought new: battery 120, head gasket 45, spark plugs 40, brake lines 110. Total 315 D.
3. The other 28 parts are bought used at 80% condition: new × 0.63, rounded to the nearest 5 D. Total 3,030 D. Worse parts cost less but wear out sooner.
4. Winter tyres: 4 used at 45 D, swapped onto the old rims at the workbench. Total 180 D.

Check: 0 + 315 + 3,030 + 180 = 3,525 D. Rebuilding the seized starter (electrical kit, 40 D) and the right front corner (suspension kit, 50 D) instead of buying them used saves another 205 D, for 3,320 D.

### Shopping list by act

| Act | Part (#) | New D | Cheap path D | Cheap path source |
|---|---|---|---|---|
| 1 | Battery (25) | 120 | 120 | Mirja's shop, new |
| 2 | Pistons and rods (2) | 420 | 265 | Bengt |
| 2 | Oil pump (4) | 140 | 90 | Bengt or factory bins |
| 2 | Head gasket (6) | 45 | 45 | Oskari, new only |
| 2 | Carburettor (9) | 260 | 165 | Bengt |
| 2 | Exhaust manifold (10) | 150 | 95 | Bengt |
| 2 | Distributor and coil (12) | 160 | 0 | Factory, fixed |
| 2 | Spark plugs (13) | 40 | 40 | Mirja or Oskari, new only |
| 2 | Clutch and flywheel (14) | 260 | 165 | Bengt |
| 2 | Gearbox (15) | 520 | 0 | Factory, fixed |
| 2 | Driveshaft (16) | 210 | 130 | Bengt |
| 2 | Fuel pump (18) | 110 | 70 | Bengt |
| 2 | Fuel lines (19) | 70 | 45 | Bengt |
| 2 | Fuel tank (20) | 190 | 120 | Bengt |
| 2 | Water pump (21) | 150 | 95 | Bengt |
| 2 | Thermostat (22) | 35 | 20 | Bengt |
| 2 | Radiator and hoses (23) | 240 | 150 | Bengt |
| 2 | Starter motor (27) | 190 | 120 | Bengt (or rebuild kit, 40) |
| 2 | Alternator and fan belt (28) | 220 | 0 | Northpoint, fixed |
| | **Act 2 subtotal (18 parts)** | **3,410** | **1,615** | |
| 3 | Exhaust pipe and silencer (11) | 190 | 120 | Bengt |
| 3 | Headlights (29) | 140 | 90 | Bengt |
| 3 | Rear lights (30) | 90 | 55 | Bengt |
| 3 | Wipers and washer (31) | 120 | 75 | Bengt |
| 3 | Brake master cylinder (32) | 170 | 105 | Bengt |
| 3 | Brake lines (33) | 110 | 110 | Oskari, new only |
| 3 | Handbrake (35) | 80 | 50 | Bengt |
| 3 | Front corner, right (37) | 280 | 175 | Bengt (or rebuild kit, 50) |
| 3 | Rear shock absorbers (38) | 160 | 100 | Bengt |
| 3 | Steering wheel (40) | 70 | 0 | Factory, fixed |
| 3 | Bonnet (41) | 180 | 115 | Bengt |
| 3 | Door, right (43) | 240 | 150 | Bengt |
| 3 | Front bumper and grille (44) | 150 | 95 | Bengt |
| 3 | Rear bumper (45) | 110 | 70 | Bengt |
| 3 | Windscreen (46) | 200 | 125 | Bengt |
| 3 | Passenger seat (48) | 160 | 100 | Bengt |
| 3 | Rear seat (49), not needed for the Road Check | 120 | 75 | Bengt |
| 3 | Cassette radio (51), not needed for the Road Check | 90 | 0 | Northpoint, fixed |
| 3 | Winter tyres, 4 | 300 | 180 | Bengt, 45 each |
| | **Act 3 subtotal (18 parts, 4 tyres)** | **2,960** | **1,790** | |
| | **Total** | **6,490** | **3,525** | |

Bengt always stocks at least 2 parts that the farm still needs, so the cheap path never stalls on luck. Halvor's notebook lists every missing part with its cheapest known source.

## 4. Assembly order

### 4.1 Build steps

Halvor's notes follow this order. Players may use any order the dependencies allow. Broken parts that start fitted (fuel lines, brake lines, right front corner, windscreen) must be removed first; the other broken parts are in the boxes.

| Step | Act | Area | Work | Bolts | Notes |
|---|---|---|---|---|---|
| 1 | 1 | Wheels | Fit the 4 wheels (52 to 55) | 16 | Tutorial, minute 3. The car comes off its blocks and can be pushed |
| 2 | 1 | Interior and engine bay | Driver's seat (47); battery (25) | 7 | First session, minute 20: the dashboard lights glow |
| 3 | 2 | Engine stand | Pistons and rods (2), oil pump (4), oil pan (5) | 18 | Pistons and oil pump fit only on the stand |
| 4 | 2 | Engine stand | Camshaft (3), head gasket (6), cylinder head (7), valve cover (8) | 16 | |
| 5 | 2 | Engine stand | Spark plugs (13), thermostat (22), carburettor (9), exhaust manifold (10), distributor (12), fuel pump (18) | 19 | |
| 6 | 2 | Engine stand | Water pump (21), alternator and belt (28), clutch and flywheel (14), starter (27) | 14 | |
| 7 | 2 | Engine bay | Hoist the engine in, bolt the 3 mounts (1) | 3 | The bonnet must be off |
| 8 | 2 | Underside | Gearbox (15), driveshaft (16) | 10 | Gearbox: two players or the trolley |
| 9 | 2 | Underside | Fuel tank (20); swap the cracked fuel lines (19) | 8, plus 4 loosened | |
| 10 | 2 | Engine bay | Radiator and hoses (23) | 6 | |
| 11 | 2 | Engine bay | Plug in the starter, coil and alternator | 3 plugs | |
| 12 | 2 | Fluids | Oil 3.5 L, coolant 5 L ready mix, petrol 5 L or more | | Section 6 |
| 13 | 2 | Driver's seat | First cold start | | "First spark" after 10 s of running |
| 14 | 3 | Underside | Brake master cylinder (32); swap the brake lines (33); brake fluid 0.5 L | 8, plus 6 loosened | |
| 15 | 3 | Interior | Steering wheel (40) | 1 | |
| 16 | 3 | Underside | Handbrake (35), exhaust pipe and silencer (11), rear shocks (38) | 11 | |
| 17 | 3 | Barn door | First drive in the Kettu | | Badge. Farm tracks are fine without a sticker |
| 18 | 3 | Front right wheel | Swap or rebuild the front corner (37) | 5, plus 5 loosened | |
| 19 | 3 | Front and rear | Headlights (29), rear lights (30); swap the windscreen (46); wipers and washer (31); washer fluid | 10, plus 3 plugs | |
| 20 | 3 | Body | Bonnet (41), right door (43), front bumper (44), rear bumper (45) | 13 | |
| 21 | 3 | Interior | Passenger seat (48); rear seat (49) and radio (51) if you have them | 4, or 8 with both | |
| 22 | 3 | Wheels | Winter tyres on all 4 rims | 16 refitted, plus 16 loosened | Workbench or Oskari |
| 23 | 3 | Whole car | Every bolt to 100%, mixture 13.8 to 15.5, tyre pressure 1.8 to 2.4 bar | | The car checklist shows what is left |
| 24 | 3 | Oskari's garage | Road Check | | "Road legal" badge |

Bolt count check: Act 1 has 23 bolts, Act 2 has 94 and Act 3 has 56 (with the rear seat and radio). The other 27 bolts are on good parts fitted at the start (rear axle, rear brakes, steering rack, dashboard, heater, left door, left front corner). 23 + 94 + 56 + 27 = 200.

Pure bolting time with the starting wrench is about 55 s for Act 1, 4 minutes for Act 2 and 4 minutes for Act 3, counting loosening. The rest of the 1.5 hours of hands-on work is carrying, fitting, pouring and learning.

### 4.2 Dependency tree

Each part needs the part it sits under. "Also needs" names a second parent.

```
Block (1), on the engine stand
    Pistons and rods (2), stand only
        Oil pump (4), stand only
            Oil pan (5)
    Camshaft and chain (3)
        Distributor and coil (12)
        Fuel pump (18)
        Head gasket (6), also needs pistons (2)
            Cylinder head (7)
                Valve cover (8)
                Spark plugs (13)
                Thermostat (22)
                Carburettor (9)
                Exhaust manifold (10)
    Water pump (21)
        Alternator and fan belt (28)
    Clutch and flywheel (14)
        Starter motor (27)

Car shell
    Engine in the car (bonnet off, hoist, 3 mounts on the block)
        Gearbox (15), also needs clutch (14)
            Driveshaft (16), also needs rear axle (17)
        Radiator and hoses (23), also needs water pump (21) and thermostat (22)
        Exhaust pipe and silencer (11), also needs exhaust manifold (10)
    Fuel tank (20)
        Fuel lines (19)
    Brake master cylinder (32)
        Brake lines (33)
    Rear axle (17), fitted at start
        Rear brakes (34), fitted at start
            Handbrake (35)
            Rear wheels (54, 55)
        Rear shock absorbers (38)
    Front corners (36, 37), fitted at start
        Front wheels (52, 53)
    Steering rack and column (39), fitted at start
        Steering wheel (40)
    Wiring loom (26), fitted at start
        Dashboard (50), fitted at start
            Cassette radio (51)
    Windscreen (46), fitted at start
        Wipers and washer (31)
    Nothing needed first: battery (25), heater (24), headlights (29),
    rear lights (30), bonnet (41), doors (42, 43), bumpers (44, 45),
    seats (47, 48, 49)
```

To lift the engine out later, first remove the gearbox, radiator and exhaust pipe, and unplug its 3 plugs.

### 4.3 What "First spark" needs

The engine runs only in the car, never on the stand.

| To... | The car needs |
|---|---|
| Crank (turn the engine over) | Battery with start power of 10 or more (section 7), starter plugged in, dashboard with ignition, wiring loom |
| Fire and keep running | Block, pistons, camshaft, head gasket, cylinder head, spark plugs, distributor and coil plugged in, carburettor, and petrol reaching the carburettor (tank, lines, fuel pump) |
| Run without damage | Oil pump, oil pan and at least 2 L of oil; water pump, thermostat, radiator and at least 3 L of coolant; alternator and belt |
| Not needed to run | Gearbox, driveshaft, exhaust (very loud without it), valve cover (sprays oil) |

Halvor's notes still ask for the gearbox and driveshaft before the first start, as the main plan's build order says, so the car can roll out of the barn soon after "First spark".

## 5. Fitting, bolting and Work mode

### 5.1 Carrying and fitting

1. Pick up a part: tap it (phone), press E (PC) or X / Square (gamepad). Drop it with the Drop button, Q or B / Circle. Dropping never damages a part.
2. Walk to the car. Within 7 studs of the part's spot, a ghost outline appears:
   - green: it fits now;
   - orange: another part must go first (tap it to see which);
   - red X: wrong part or the spot is taken.
3. Fit it: tap the green ghost, press E or X / Square. The part snaps in at 0% (Resting). Work mode for that area opens by itself (a setting, on by default).
4. Undo: for 10 s after fitting, an Undo button puts the part back in your hands.
5. Remove a part: loosen all its bolts to 0%, tap it, then tap Lift off. A part that others sit on shows a lock and lists the parts to remove first.

### 5.2 Work mode controls

Work mode has 10 areas: engine bay, underside, front, rear, interior, the 4 wheels and the engine stand. A small wrench marker shows over each area when you stand within 8 studs.

| Action | Phone | PC | Gamepad |
|---|---|---|---|
| Enter an area | Tap its wrench marker | Look at it, press E | Look at it, press X / Square |
| Move the camera | Drag one finger on empty space, pinch to zoom | A and D orbit, W and S zoom | Right stick |
| Choose a ring, ghost or plug | Tap it | Point the mouse at it | Left stick (snaps between targets) |
| Tighten a bolt | Hold its ring, with the Tighten / Loosen switch on Tighten | Hold left mouse on the ring, or scroll up one step per notch | Hold right trigger |
| Loosen a bolt | Switch to Loosen, hold the ring | Hold right mouse, or scroll down | Hold left trigger |
| Tighten all (Know-how 2) | Hold the Tighten all button for 1 s | Hold F for 1 s | Hold Y / Triangle for 1 s |
| Fit a carried part | Tap its green ghost | E | X / Square |
| Plug in or unplug | Tap the plug icon | Click the plug icon | A / Cross |
| Lift off a part at 0% | Tap the part, then Lift off | Click the part, then E | A / Cross, then X / Square |
| Hoist the engine | Hold Lift for 3 s, then Lower for 3 s | Hold E | Hold X / Square |
| Leave Work mode | Back button, top left | Q or Backspace (Roblox keeps Esc for its own menu) | B / Circle |

Rings:

- Each bolt is a flat ring drawn on the screen over the bolt's position. There are no 3D bolt objects; each part model has invisible points where rings are drawn (file 04).
- Rings are at least 48 × 48 pixels on phones. Rings that would overlap are spread out, with a thin line to the bolt.
- A ring has 8 segments, one per step (an eighth of a turn), to match file 04, which saves each bolt as one digit from 0 to 8. Segments are grey when empty, yellow when partly tight and green when tight. The ring shows the bolt size after Know-how 1.
- Each step plays a ratchet click, and the phone gives a light vibration.

### 5.3 Tools

| Tool | Seconds per bolt (tighten) | Seconds per bolt (loosen) | Price | Where | All 200 bolts |
|---|---|---|---|---|---|
| Adjustable wrench | 2.4 | 1.8 | Free at the start; a spare costs 20 D | The van's toolbox | 8.0 min |
| Socket set | 1.4 | 1.05 | 120 D | Oskari's shelf | 4.7 min |
| Ratchet | 0.8 | 0.6 | 150 D, needs the socket set (270 D for both) | Oskari's shelf | 2.7 min |
| Impact gun | Your best hand tool ÷ 3 | Same | Comes with the compressor farm upgrade (1,000 D, file 03) | The barn | 1.7 min with the ratchet |

- Loosening takes 0.75 × the tightening time.
- Hand tools belong to the player and come with them to any farm. The impact gun belongs to the farm. It works within 15 studs of the compressor, so only in the barn, and only on the 109 bolts of 12 mm or more: wheel nuts and big bolts, as file 03 says. Spark plugs always use a hand tool.
- Work mode always uses your fastest tool. Tools never break.

Things that change the time per bolt (the low-bar rules come from file 02 section 4.3):

| Situation | Time per bolt × |
|---|---|
| Shivering: warmth below 35% | 1.3 |
| Frostnip: warmth below 15% for 10 s. It lasts until warmth is back above 50% | 1.6, instead of the 1.3 for Shivering |
| Warm hands, from a heat pack (2 minutes) | No Shivering penalty, and Frostnip is cleared |
| Tired: energy below 25% | 1.15 |
| Wool mittens | 1.1 |
| Lined work gloves, or bare hands | 1 |
| A crewmate holds a torch within 6 studs (only one torch counts) | 0.8 |
| Underside work on the car lift (farm upgrade, 1,500 D, file 03) | 0.7 |

The numbers multiply. Example: Shivering and Tired in wool mittens, with the wrench: 2.4 × 1.3 × 1.15 × 1.1 = 3.9 s per bolt.

Other workshop items:

| Item | Price | Use |
|---|---|---|
| Engine stand, engine hoist, parts trolley, battery charger, foot pump | Free, in the barn | Charger: +8% charge per real minute, stops in a power cut. Foot pump: +0.1 bar per 2 s. The compressor (file 03): +0.1 bar per 0.5 s |
| Torch | 25 D, Mirja's shop | Light, and the torch helper bonus |
| Jumper cables | 35 D, Mirja's shop | Start a car from another vehicle's battery |
| Shovel | 30 D, Mirja's shop (the van has one) | Dig out a stuck car (section 12) |
| Ice scraper | 5 D, Mirja's shop (the van has one) | Clear frost (section 12) |
| Tow rope | 40 D, Mirja's shop (the van has one) | Tow or pull out a vehicle (section 12.3). Also works as a throw rope to pull a friend out of the water (file 02 section 9.3) |

### 5.4 Know-how

| Level | Reached after | What you get |
|---|---|---|
| 0 | Never fitted this part type | Halvor's note card opens: where the part goes, what must go first, how many bolts. The ghost pulses. Rings have no size labels |
| 1 | 1 fit | Bolt sizes on the rings. The part's tag lists what goes first and what the part does |
| 2 | 3 fits | Tighten all: hold for 1 s and the bolts turn one after another at your tool's speed. Leaving the area pauses it |

- A fit counts when the part reaches 100% and you turned at least one of its bolts. Every crew member who helped gets the fit.
- Know-how is counted per part type. The 4 wheels are one type, so the fourth wheel already has Tighten all. Left and right corners, doors and seats are one type each.
- Refitting the same part counts at most once per in-game hour.
- Know-how is saved with the player and works on every farm. Van and Tuisku parts are their own types.
- Tighten all saves taps, not time. Speed comes from tools.

### 5.5 Working together

- Up to 4 players can work in the same area, each on a different bolt. A held bolt is locked to that player and shows their name colour.
- Two players on one part halve its time. Two wrenches on the 8 head bolts take 9.6 s instead of 19.2 s.
- Heavy parts: each of two players holds a handle. Either one can fit the part.
- Torch helper: the torch gives everyone working within 6 studs 20% faster bolting.
- "Need part" ping: tap a ghost and choose Ping. Crewmates see the part's name, the marker and the cheapest known source.
- Crew members can fit parts and tighten bolts. Loosening bolts and lifting parts off need the owner's "remove parts" switch in the crew menu (main plan section 8, file 03 section 4.5). Visitors can look but not touch.

### 5.6 Bolt score and loose parts

Bolt score = tightened steps ÷ all steps on the part. Every bolt has 8 steps, so a part with 4 bolts has 32 steps. File 04 saves the steps as one digit per bolt, for example "8880".

| Bolt score | State | Effect |
|---|---|---|
| 0% | Resting | The part sits in place but does nothing. It falls off as soon as the car moves |
| 1 to 49% | Loose | Half effect and a loud rattle. Loses about 1 step per km driven. Breaks off in small crashes (section 9.1) |
| 50 to 99% | Snug | Full effect and a faint rattle. 20% chance per km to lose 1 step. Fails the Road Check |
| 100% | Tight | Full effect. Never loosens from driving; only crashes loosen it (section 9.1) |

A lost step comes off a random bolt of the part. A part that reaches 0% while the car moves drops off (file 04 section 5.5). Rattles come from the part's real position, so players can find them by ear. The car checklist (5.7) also lists every part below 100%.

### 5.7 Rules against frustration

- **Parts are never lost.** A part that falls below the world or into water, or lies untouched for 30 real minutes away from its farm, goes to the Lost and Found crate by the barn door. Stray parts also go there when their farm unloads (file 04 section 7.4).
- Undo any fit within 10 s.
- Outlines always show what to do: grey for an empty spot, green for "fits now", orange for "something must go first" (tap to see what), red X for the wrong part.
- Blocked bolts show a lock icon and name the part in the way.
- Parts cannot be fitted wrongly. There is no wrong angle and no wrong side.
- The car checklist is one screen listing all 55 parts by group: missing, resting, loose, snug or tight, plus condition and the cheapest known source of each missing part. Tapping a line highlights the part on the car.
- Every fit, bolt step and fluid change is saved with the farm (file 04). A disconnect loses at most the bolt being turned.

## 6. Fluids and consumables

### 6.1 Fluids

| Fluid | Capacity | Product and price | Freezes at | If low, wrong or frozen |
|---|---|---|---|---|
| Engine oil | 3.5 L | Winter oil 5W-30, 45 D per 4 L. Summer oil 20W-50, 30 D per 4 L. Oil filter 15 D | Never, but thickens in the cold (section 7) | Below 2 L: oil light, engine wear × 3. Empty: the engine seizes after 60 s. Summer oil: slow cold cranking. Dirty (dirt above 70%): wear × 2 |
| Coolant | 5 L | Ready mix (half antifreeze) 40 D per 5 L. Plain water: free at any tap | Ready mix -38 °C, plain water 0 °C, mixes in between: freeze point = -76 °C × antifreeze share | Below 3 L: overheats. Frozen: section 6.2 |
| Brake fluid | 0.5 L | 15 D per 0.5 L | Never | Below 80%: soft pedal, brake light, fails the Road Check. Empty: no foot brake |
| Petrol | Kettu 40 L, van 50 L | 2.5 D per litre (file 03). Diesel for Tuisku 2.2 D | Never | Below 5 L in the Kettu, 6 L in the van: fuel light. Empty: the engine stops and does not start again |
| Washer fluid | 2 L | Winter mix 12 D per 2 L. Plain water free | Winter mix -20 °C, water 0 °C | Frozen: the pump hums, nothing sprays, no damage |
| Gear oil | Filled at the factory in the gearbox and rear axle | 25 D per litre, only needed after a leak | Never | Low after a hard underside hit: whine, gearbox and axle wear × 3 |

- Pouring: in Work mode, hold the can over the filler cap. Oil and coolant pour at 1 L per 2 s, petrol from a can at 1 L per s.
- Checking: the dipstick shows oil level and colour (amber is clean, black is dirty, milky means coolant in the oil from a bad head gasket). The coolant tank is see-through: green for antifreeze, clear blue for water. The brake fluid tank shows its level.
- Oil change: loosen the drain plug and the oil runs out in 10 s. Refit the plug, fit a new filter (one 3 s hold), and pour 3.5 L. Overfilling above 4 L gives blue smoke but no damage.
- Draining coolant: one tap on the radiator drain takes 10 s. An empty cooling system cannot freeze.

### 6.2 What freezes

| What | When | Result | Fix |
|---|---|---|---|
| Coolant | Engine cold and the air at least 3 °C below the coolant's freeze point for 1 in-game hour | The radiator splits (broken). The block's frost plug pops out: block condition -40% and a leak of 0.5 L per 10 km | New or used radiator. An engine kit (120 D) at the workbench or Oskari fixes the frost plug |
| Battery | Charge below 20% and air below -10 °C for 1 in-game hour | The battery freezes and cracks (broken) | New battery |
| Washer fluid | Air below its freeze point for 1 in-game hour | No spray | Thaws after 5 real minutes with the engine warm, or indoors |
| Petrol line ice (optional rule, off at launch) | Air below -25 °C and less than 10 L in the tank: 20% chance at each cold start | The engine catches, then dies after 3 s | De-icer (10 D) in the tank, or fill the tank |

- Warnings come before damage. At dusk, if the night will be cold enough to freeze the coolant or the battery (file 02's forecast), Halvor's note says so: "Plain water in the radiator and -20 tonight. Drain it or add antifreeze."
- A car inside the barn uses barn air (file 02 section 7.3): outside air + 6 °C with the doors shut, 16 °C with the garage heater on.

### 6.3 Consumables

Consumables are values inside a part, not separate parts. Each is changed with one 3 s hold in Work mode on its part.

| Item | Inside part | Price | Lasts about | Where |
|---|---|---|---|---|
| Engine oil and filter | Oil pan | 60 D for 4 L winter oil and a filter | 280 km (dirt +25% per 100 km; dirty above 70%) | Mirja, Oskari |
| Spark plugs (part 13) | | 40 D | 330 km to 50% (wear 15% per 100 km) | Mirja, Oskari |
| Air filter element | Carburettor | 12 D | 600 km | Oskari |
| Fan belt | Alternator (Tuisku has its own) | 20 D | 1,500 km | Oskari, Mirja |
| Front brake pads, pair | Front corners | 30 D | 400 km | Oskari |
| Rear brake shoes, pair | Rear brakes | 30 D | 800 km | Oskari |
| Bulb | Headlights, rear lights | 8 D | Fails at random, about once per 20 in-game days of use | Mirja |
| Wiper blades | Wipers | 10 D | 30 in-game days | Mirja |
| Winter tyre | Wheel | 75 D new, 35 to 50 used | 1,200 km (tread -8% per 100 km) | Oskari, Bengt |
| Studded tyre | Wheel | 150 D (600 D for 4) | 1,000 km; studs wear twice as fast on dry asphalt | Oskari, Greta |
| Snow chains, pair | Rear wheels | 60 D | 200 km of use | Mirja |
| De-icer | Fuel tank | 10 D | One use | Mirja |
| Grit bag | Carried | 8 D | 3 uses (section 12) | Mirja |
| Sandbag, 25 kg | Boot | 10 D | Never wears | Mirja |
| Two-stroke premix (snowmobile, after launch) | Snowmobile tank | 30 D per 5 L | | Mirja |

## 7. Electrics, cold starts and the block heater

### 7.1 Engine temperature

Each vehicle has one temperature, Te, used for both the engine and the battery.

| Situation | How Te changes |
|---|---|
| Parked, engine off | The gap between Te and the air temperature halves every in-game hour. Worked out only when needed: Te now = air + (Te before - air) × 0.5 ^ (in-game hours passed) |
| Block heater plugged in | Same rule, but towards air + 35 °C instead of the air temperature |
| Engine idling | +0.5 °C per real second, up to 85 °C |
| Driving | +1.0 °C per real second, up to 85 °C |
| Grille cover fitted | Warm-up × 1.3 |
| No thermostat | Warm-up × 0.5, and Te stops at 65 °C |
| Other vehicles | Their own rates (section 12.5) |

At -20 °C, a cold engine reaches 85 °C after about 3.5 minutes of idling or 1.75 minutes of driving.

### 7.2 The battery in the cold

| Value | Rule |
|---|---|
| Cold factor | f = 0.8 + 0.015 × Te, kept between 0.2 and 1. So 0.8 at 0 °C, 0.5 at -20 °C, 0.35 at -30 °C |
| Start power | Charge (0 to 100) × f × (0.5 + 0.5 × battery condition). Heavy-duty battery × 1.3. Loose terminal × 0.3 (the dash lights flicker) |
| Oil factor | Winter oil: 1 + 0.005 × Te, kept between 0.75 and 1. Summer oil: 1 + 0.025 × Te, kept between 0.2 and 1 |
| Starter factor | 1; 0.7 if the starter is below 30% condition; 0 if broken, missing or unplugged |
| Crank speed | The smaller of 1 and (start power ÷ 40), × oil factor × starter factor |
| Click only | Start power below 10: the starter clicks and nothing turns |
| Too slow | Crank speed below 0.4: the engine turns but can never fire |
| Drain while cranking | 2% charge per second. After a 10 s rest the battery gets 2% back, once per rest |
| Drains with the engine off | Headlights 6%, ignition on 3%, heater fan 4%, radio 1% per in-game hour. Self-drain 0.5% per in-game day |
| Charging | Alternator: +2% per real minute at idle, +5% above 2,000 rpm, × alternator condition. Barn charger: +8% per real minute. Oskari: full charge for 15 D |
| Jumper cables | With the other vehicle's engine running, start power is fixed at 60 |

The engine also needs at least 5% charge to keep running. A car with a dead alternator dies when the battery reaches 5%.

### 7.3 The cold start mini-game

Controls:

| | Phone | PC | Gamepad |
|---|---|---|---|
| Choke | Slider, 0 to 100% | C pulls out 25% per tap, Shift + C pushes in 25% | D-pad up and down, 10% per press |
| Crank | Hold the Start button | Hold F | Hold A / Cross |
| Throttle | Normal gas pedal | W | Right trigger |

The start helper shows three lights for the first 10 starts, then whenever the player turns it on: a battery light (green, yellow or red by start power), a choke arrow (more, less or OK) and a fuel light (wet or flooded).

The rules:

1. **Choke needed:** Cneed = (20 - Te) × 2, kept between 0 and 100%. So 0% at 20 °C or warmer, 40% at 0 °C, 80% at -20 °C and 100% at -30 °C.
2. **Mixture factor** from the error e = the difference between choke and Cneed: 1 if e is 15 or less, 0.6 if 30 or less, 0.2 if 45 or less, otherwise 0.05.
3. **Spark factor** = plug factor × timing factor. Plugs: 1 at 50% condition or more, 0.6 at 20 to 49%, 0.2 below 20%. Timing: 1 between 6° and 14°, otherwise 0.6. Zero if the distributor is missing or the coil is unplugged.
4. **Compression factor:** 1 at 70% compression or more, 0.7 at 40 to 69%, 0.3 below 40%.
5. **Fuel:** without petrol reaching the carburettor, the carburettor bowl holds enough for 3 s. After that the engine cannot catch, and a running engine dies.
6. **Catch chance** per second while cranking: P = 0.45 × mixture × spark × compression × crank speed × weather (section 7.6). Every 0.5 s the game rolls with chance P ÷ 2. Electronic ignition multiplies P by 1.2, the sport cam by 0.85.
7. **Flooding:** while cranking with choke more than 15 above Cneed, wetness W rises by (choke - Cneed) ÷ 5 per second. At W = 100 the engine is flooded: petrol smell, fuel light red, and no catch until W is below 50. W falls by 3 per second when not cranking, or by 10 per second when cranking with the choke at 0 and full throttle (the clear-flood trick in Halvor's notes).
8. **After it catches:** in the first 20 s, the engine stalls if the choke is more than 40 below Cneed. Choke more than 30 above Cneed for over 60 s gives black smoke and fouls the plugs (-5% per 10 s).
9. **Choke helper** (a driving assist, on by default): after the engine catches, it pushes the choke in by itself to follow Cneed as the engine warms.

Chance to start within one crank of up to 15 s, with the choke set right, good plugs, the engine at air temperature and the weather factor at 1. Each cell shows winter oil, then summer oil:

| Engine temperature | 100% charge | 75% charge | 50% charge | 30% charge |
|---|---|---|---|---|
| 0 °C | 100%, 100% | 100%, 100% | 99%, 99% | 73%, 73% |
| -10 °C | 100%, 100% | 100%, 99% | 97%, 89% | 40%, 0% |
| -20 °C | 100%, 97% | 99%, 71% | 82%, 0% | 0%, 0% |
| -30 °C | 99%, 0% | 92%, 0% | 0%, 0% | 0%, 0% |
| -35 °C | 97%, 0% | 39%, 0% | 0%, 0% | 0%, 0% |

Worked example: at -20 °C with a full battery, winter oil and the choke at 80%, crank speed is 0.9 and P is about 0.4 per second, so the engine usually catches in about 2.5 s. With a half-charged battery the crank gets too slow after about 7 s, and the chance to catch before that is about 4 in 5.

### 7.4 The first cold start

The first start of the game, in the van, is scripted to succeed within three tries:

| Try | Catches when |
|---|---|
| 1 | The choke is 50 to 100% and Start is held for 2 s |
| 2 | The choke is above 20% |
| 3 | Always, after 1 s of cranking |

During these tries the battery cannot drop below 50% and flooding is off. After that, the normal rules apply. In summer the engine needs almost no choke, so the first two tries accept less of it (file 06, section 6.3).

### 7.5 Block heater

- An upgrade part: 150 D at Oskari's, 2 bolts in the engine bay, needs the block. The van has one from the start.
- Plug it in at the farm's power post, inside the barn, or at the posts in the village car park. Tap Plug in at the post; the cable reaches 12 studs. Driving off pops the cable out with no damage.
- While plugged in, Te moves towards air + 35 °C. At -25 °C air, a cold engine reaches about +1 °C after 2 in-game hours and about +10 °C overnight. That warms the battery too, so morning starts are easy.
- Power cuts: each blizzard has a 30% chance to cut the power on the farms (file 02). Farm block heaters, the barn battery charger and the compressor stop until the storm ends, and Te starts falling towards air at once. The posts in the village car park keep working.
- File 03 decides whether the village posts charge a fee.

### 7.6 Weather and starting

Each weather type in file 02 multiplies the catch chance P (rule 6 in section 7.3). The start chances below use the coldest air of that weather, winter oil and the choke set right.

| Weather | Coldest air | Catch chance × | Start chance with 100%, 75%, 50% charge | After a night on the block heater (75% charge) |
|---|---|---|---|---|
| Clear and very cold | -28 °C | 1.0 | 99%, 96%, 17% | 100% |
| Cloudy | -17 °C | 1.0 | 100%, 100%, 89% | 100% |
| Snowfall | -15 °C | 1.0 | 100%, 100%, 92% | 100% |
| Blizzard: blown snow in the air filter and on the distributor | -22 °C | 0.6, or 0.3 with no bonnet | 97%, 93%, 54% | 99%, if the power stayed on |
| Mild | -6 °C | 1.2 | 100%, 100%, 99% | 100% |
| Cold snap: petrol hardly turns to vapour | -35 °C | 0.7 | 91%, 29%, 0% | 99% |

This gives what file 02 section 3.5 asks for: easy in mild weather, hard in a blizzard, hard below -20 °C in clear weather without the block heater, and very hard in a cold snap without it.

## 8. Engine and car simulation

### 8.1 What runs where

- The server owns each vehicle's state: parts, bolts, fluids, Te, battery charge and tune.
- The server updates a running engine 2 times per second. Each update is about 60 multiplications and a few table lookups, so 16 running vehicles cost almost nothing.
- Parked vehicles cost nothing. Their Te and charge are worked out from timestamps only when someone touches the vehicle.
- Wear is applied every 100 m on the odometer, not every frame.
- The driver's device runs the wheel physics (file 04) using numbers from the server: torque multiplier, rev limit, grip factors and warnings. The server checks the reported speed and position for sanity.
- The cold start runs on the driver's device and on the server with the same random seed. The server has the final word (file 04 section 5.4).
- Other players' devices show smoke, drips, sounds and gauges from about 8 values per vehicle: rpm band, Te, charge, warning flags, smoke type, rattle level, lights and gear.

### 8.2 Power and top speed

Engine power = (58 hp + upgrade hp) × health × mixture × timing × cold.

| Factor | Rule |
|---|---|
| Upgrade hp | Section 11 |
| Health | (0.6 + 0.4 × compression) × (0.85 + 0.15 × ignition) × (0.9 + 0.1 × carburettor condition) |
| Compression | The lowest condition of pistons, cylinder head and head gasket, × 0.7 if the head bolts are below 100% |
| Ignition | The lower of the spark plug and distributor conditions |
| Mixture | (1 - 0.04 × the gap between the mixture and 13.0) ÷ 0.94, at least 0.9. So 1.0 at the factory 14.5 and 1.064 at 13.0 |
| Timing | +1% per degree above 10°, up to the knock limit (14°, or 15° with the sport cam). -1.5% per degree below 10° |
| Cold | 0.85 while Te is below 40 °C |

Stock torque curve at the factory tune. Upgrades scale the whole curve by their power ratio; the sport cam also moves the peak 700 rpm higher.

| rpm | 1,000 | 2,000 | 3,000 | 3,500 | 4,000 | 5,000 | 5,500 | 6,000 | 6,200 |
|---|---|---|---|---|---|---|---|---|---|
| Torque (Nm) | 70 | 82 | 90 | 92 | 91 | 81 | 75 | 66 | 62 |

Check: 75 Nm × 5,500 rpm ÷ 9,549 = 43.2 kW = 58 hp.

| Driving number | Value |
|---|---|
| Idle | 850 rpm when warm, 1,200 rpm with the choke out (fast idle). The engine stalls below 500 rpm |
| Fuel use (game scale, about 10 times real life, as file 03 assumes) | Kettu 0.8 L per km at the factory tune, × 1.5 at full throttle. Idling 0.1 L per real minute. Choke out × 1.3, mixture richer than 13.5 × 1.1, twin carburettors × 1.1, racing carburettor × 1.25 |
| Power reaching the wheels | 85% |
| Drag (air and rolling together) | 28 N × speed in m/s. This gives top speed = 130 km/h × square root of (power ÷ 58 hp) |
| Speed at 6,000 rpm in 4th | Final drive 4.88: 134 km/h. 4.44: 147. 4.11: 159. 3.89: 168. 3.70: 177. Scale by rpm for the rev limit |
| Top speed | The lower of the power limit and the gear limit |
| Braking strength | 0.6 × front brakes + 0.4 × rear brakes, × brake lines (1, or 0.3 if rusted) × fluid (1 at 80% or more, falling to 0 when empty). 100% stops from 100 km/h in about 45 m on dry asphalt |
| Studs and km/h | 1 km/h = 0.99 studs per second, so the numbers are almost the same |

### 8.3 Keeping the engine alive

| System | Rule |
|---|---|
| Cooling | Above 85 °C, the radiator holds Te steady if the water pump turns (belt on), the radiator is fitted and there are at least 3 L of coolant. If any of these is missing, Te rises 1 °C per second while running. Low coolant or a radiator below 30%: +0.3 °C per second |
| Overheating | 110 °C: gauge in the red. 115 °C: steam from the bonnet, head gasket -1% per second. 120 °C: head gasket -3% and pistons -1% per second. 130 °C: the engine seizes and stops (pistons -10%). It restarts once Te is below 90 °C |
| Oil pressure | Oil pump condition (0 if missing) × (1 with 2 L or more, otherwise litres ÷ 2). Oil light below 20%. At zero for 60 s of running, the engine seizes (pistons -50%) |
| Charging | Section 7.2. Battery light when not charging with the engine running |

### 8.4 Wear

Condition falls by the rate below for every 100 km driven, times any multipliers. Effects of low condition are in the parts table.

| Part or item | % per 100 km |
|---|---|
| Front brake pads | 25 |
| Oil dirt (rises, does not fall) | +25 |
| Air filter element | 16 |
| Spark plugs | 15 |
| Rear brake shoes | 12 |
| Tyre tread | 8 |
| Clutch, fan belt | 6 |
| Pistons, struts, shocks, steering rack | 3 |
| Water pump, fuel pump, alternator, starter, distributor | 2 |
| Carburettor, camshaft, gearbox, driveshaft, rear axle | 1.5 |
| Head gasket | 1 |
| Everything else | 0.5 |
| Battery | No distance wear; -5% each time it goes flat (below 10%) |

| Abuse | Parts affected | Wear × |
|---|---|---|
| Racing (in a race event) | Engine and drivetrain; brakes and tyres | 3; 2 |
| Oil below 2 L; dirty oil (dirt above 70%) | Engine parts | 3; 2 |
| Revving a cold engine (Te below 40 °C, above 4,000 rpm) | Pistons, camshaft | 4 |
| Knocking (timing past the knock limit, or mixture leaner than 16.0) | Pistons, head gasket | 4 |
| Clutch slipping (clutch below 30%, or launches above 4,000 rpm) | Clutch | 3 |
| Wheelspin | Tyres | 3 |
| Studded tyres on dry asphalt | Tyres | 2 |

### 8.5 Failure chains

Every chain starts small, shows clues, and can be stopped. Apart from crashes, no chain goes from the first clue to real damage in less than a few minutes.

| Chain | What happens | Where to stop it |
|---|---|---|
| Frost | Plain water in the radiator, a cold night, the radiator splits and the frost plug pops, a green puddle, Te climbs, the head gasket blows, white smoke and milky oil | Antifreeze or drain the water. Halvor warns at dusk |
| Oil | A loose oil pan or valve cover, brown drips and a burning smell, oil below 2 L, the oil light flickers, knocking, the engine seizes | Tighten, check the dipstick, top up |
| Wheel | Loose wheel nuts, wobble and clunk, the wheel rolls away, the car drops onto the hub and damages the front corner | Tighten the nuts. The car checklist lists them |
| Charging | A missing or loose fan belt, the battery light and a squeal, overheating because the belt also turns the water pump, dim lights, the engine dies at 5% charge, the flat battery freezes overnight | Fit or tighten the belt, charge the battery |
| Tune | A lean mixture and too much timing, pinging, pistons wear 4 times faster, blue smoke, less power, hard cold starts | Back off the mixture and timing |
| Brakes | Worn pads, squeal, grinding at 0%, the front corners lose 1% per hard stop, braking at 50% | New pads, 30 D |

### 8.6 Clues

Smoke:

| Smoke | Meaning |
|---|---|
| Blue | Burning oil: worn pistons, or too much oil |
| Black | Too much fuel: choke left out, mixture richer than 12.0, or flooded |
| Thin white for the first minute in the cold | Normal steam |
| Thick white that keeps coming | Burning coolant: blown head gasket |
| Steam from the bonnet | Overheating or a split radiator |

Drips leave a coloured puddle under a car that stands still for 1 in-game hour:

| Colour | Fluid | Likely source |
|---|---|---|
| Brown or black | Oil | Oil pan, valve cover, drain plug |
| Green | Coolant | Radiator, hoses, water pump, frost plug |
| Clear yellow | Brake fluid | Brake lines, master cylinder |
| Clear, petrol smell | Petrol | Fuel lines, fuel pump, tank |
| Blue | Washer fluid | Washer |

Sounds:

| Sound | Meaning |
|---|---|
| Click, no crank | Flat or frozen battery, or a loose terminal |
| Slow, heavy crank | Cold battery, summer oil, or a worn starter |
| Fast crank, no catch | No spark, no fuel, or flooded (petrol smell) |
| Rattle | A part below 100%, heard from where it sits |
| Squeal at start | Loose or worn fan belt |
| Pinging under load | Knocking: too much timing or too lean |
| Deep knock | Worn pistons or low oil |
| Hiss from the engine | Loose carburettor or cylinder head |
| Grinding when braking | Pads worn out |
| Whine from the back | Low gear oil or a worn rear axle |

Dashboard:

| Light or gauge | On when |
|---|---|
| Speedometer and rev counter | Ignition on |
| Battery light | Not charging with the engine running |
| Oil light | Oil pressure below 20% |
| Temperature gauge | Shows Te; red above 110 °C |
| Brake light | Brake fluid below 80%, or the handbrake on |
| Choke lamp | Choke above 0 |
| Fuel gauge and light | Petrol level; light below 5 L (the van's dial TANK: 6 L) |

### 8.7 Halvor's "won't start" checklist

The start helper offers this list after two failed tries. It is also in Halvor's notebook.

1. Do the dash lights come on with the key? No: the battery is missing, flat or loose, or the dashboard is unplugged.
2. Does the engine turn? Click only: the battery is too weak for this cold, so charge it, jump it, or use the block heater. Nothing at all: the starter is missing, seized or unplugged. Slow and heavy: cold battery or summer oil.
3. Does it cough? No, and it smells of petrol: it is flooded, so push the choke in and crank with full throttle. No smell: check the spark (plugs, distributor, coil plug) and the fuel (petrol in the tank, fuel pump, lines, carburettor).
4. Does it start and then die? After 3 s: no petrol reaches the carburettor. After 10 to 20 s: the choke is too low for the cold, so pull it out more.
5. Still stuck? Oskari's diagnostic card (25 D) names the 3 biggest problems in plain words.

## 9. Damage and repair

### 9.1 Crash damage

The server samples each vehicle's velocity 10 times a second (file 04 section 5.5). A change of more than 4 m/s (about 15 km/h) between two samples is a hit. Its direction gives the zone and its size gives the band. Condition loss is multiplied by each part's fragility (section 14.1).

| Hit | Speed change | Damage to parts in the hit zone |
|---|---|---|
| None | Under 15 km/h (4 m/s) | Nothing |
| Light | 15 to 25 km/h (4 to 7 m/s) | 1 or 2 parts lose 5 to 15% condition and 2 bolt steps |
| Medium | 25 to 45 km/h (7 to 12.5 m/s) | Every part loses 15 to 40% and 2 to 4 bolt steps. A cracked windscreen breaks |
| Heavy | Over 45 km/h (12.5 m/s) | Every part loses 40 to 80% and 4 bolt steps. Glass breaks and the engine stalls |

Breaking off: a part that can break off has a lower and an upper limit in section 14.1. It breaks off when the speed change is bigger than lower + (upper - lower) × bolt score, the rule in file 04. A tight front bumper (15 to 55 km/h) stays on up to 55 km/h; at 30% bolt score it comes off at 27 km/h. At most 3 parts break off in 2 s, and the rest break in place. Resting parts fall off as soon as the car moves.

| Zone | Parts |
|---|---|
| Front | Front bumper and grille, headlights, bonnet, radiator, steering rack, front corners and wheels, and every engine bay part (their low fragility keeps the damage small) |
| Rear | Rear bumper, rear lights, fuel tank, exhaust pipe, rear axle, rear brakes, rear wheels |
| Left or right side | Door, front corner and wheels on that side |
| Underbody (ditches, rocks, big bumps) | Oil pan, exhaust pipe, fuel tank, driveshaft, gearbox (gear oil leak) |
| Roof (rolling over) | Windscreen, bonnet, light bar |

| Case | Damage × |
|---|---|
| Hit by another crew's vehicle | 0.25 |
| Snowbanks | 0.5 |
| Missing front bumper: radiator; missing rear bumper: fuel tank | 2 |
| Skid plate: underside zone | 0.5 |
| Roll cage: roof and side zones | 0.5 |
| Traffic cars (run on players' devices) | Light at most |

A moose or other large animal (file 03) counts as a wall in the front zone but never flips the car.

### 9.2 Anti-fling and Unstuck

These follow file 04 sections 5.6 and 5.7.

- The server checks driven vehicles 10 times a second. A spin faster than 12 radians per second for 0.3 s, or a speed above the build's limit, is a glitch: the server stops the vehicle, sets it upright at its last good position and applies no damage. The build's limit is its top speed on a flat road × 1.3, and never below 60 km/h.
- Broken-off parts move no faster than 80 studs per second. Players on foot cannot push a vehicle faster than 5 km/h.
- **Unstuck button:** free, for any crew member, with a 60 s cooldown. It works when the server sees the vehicle upside down, with no wheel on the ground for 3 s, or with no progress for 10 s at full throttle. It lifts the vehicle 3 studs and sets it upright. In a ditch it moves the vehicle to the nearest road point within 25 studs, never across ice. It does not work in races, police stops or water; a sunk vehicle needs Bengt (section 12.8).
- Unstuck does not dig a car out of road snow, because the car is already on the road. Snow is solved with the shovel, pushing, chains, grit or a tow (section 12.2).

### 9.3 Workbench rebuild kits

The workbench is a farm upgrade (file 03). A kit brings one part back to 75% condition: put the part and the kit on the bench and hold Rebuild for 20 s.

| Kit | Price | Rebuilds |
|---|---|---|
| Engine kit | 120 D | Block (also fixes a popped frost plug), worn pistons and rods, cylinder head, camshaft, oil pump, carburettor |
| Drivetrain kit | 90 D | Clutch and flywheel, gearbox, driveshaft, rear axle |
| Suspension kit | 50 D | Front corners (strut, hub and brake), rear shocks, steering rack |
| Brake kit | 40 D | Brake master cylinder, rear brakes, handbrake |
| Electrical kit | 40 D | Starter, alternator, distributor and coil, headlights, rear lights, wipers, heater, dashboard, wiring loom, radio |
| General kit | 30 D | Water pump, fuel pump, thermostat, radiator (unless split), oil pan, valve cover, exhaust manifold and pipe, fuel tank, body panels, bumpers, seats, steering wheel, bent wheel rims |

These cannot be rebuilt and must be replaced: head gasket, spark plugs, fuel lines, brake lines, battery, windscreen, tyres, and any part marked cracked, split, frozen, rusted through or worn to the rivets.

### 9.4 Oskari's services

Jobs are done while you wait, in about 2 real minutes with the car in Oskari's bay, unless the table says otherwise.

| Service | Price |
|---|---|
| Repair a part to 85% (not cracked, split or frozen parts) | 40% of its new price, ready the next morning; or 60% while you wait (file 03) |
| Fit or remove a part for you | 20 D per part |
| Body repair: every panel in one zone to 85% | 150 D |
| Wheel alignment (stops pulling after a hit) | 60 D |
| Tyre fitting | 10 D per tyre, free with his new tyres |
| Factory tune (mixture 14.5, timing 10°, pressure 2.0 bar) | 50 D |
| Diagnostic card | 25 D |
| Battery charge to 100% | 15 D |
| Fluid top-up (oil, coolant, brake fluid, washer fluid) | The fluid's price + 10 D |
| Final drive change | 100 D labour, plus the gears (section 11) |
| Roll cage fitting | 300 D labour |
| Road Check | 150 D; a re-check of failed items within 3 in-game days costs 30 D |

## 10. Road Check

Drive the car into Oskari's bay and pay 150 D. Oskari tests from 08:00 to 18:00, Monday to Saturday, and from 10:00 to 15:00 on Sundays in the ice track paddock (file 03). The test takes about 2 real minutes. You get a printed sheet with all 20 checks, the measured value, the limit, and pass or fail. Failed items can be re-checked for 30 D within 3 in-game days.

Each check is a simple rule on part state, so the server can run it. Slot names and extra values (such as `bf` or `tread`) are in section 14. "Fitted" means installed with its plugs connected. "c" is condition (0 to 100).

| # | Check | Passes when |
|---|---|---|
| 1 | Headlights | `headlights` fitted, c 30 or more, `out` = 0 |
| 2 | Rear lights, brake lights, indicators | `rearlights` fitted, `out` = 0 |
| 3 | Foot brake | Braking strength (section 8.2) 70% or more |
| 4 | Brake balance | `corner_fl` and `corner_fr`: c within 15 of each other, and `pads` within 15 of each other |
| 5 | Handbrake | `handbrake` fitted, c 40 or more |
| 6 | Brake fluid | `master` has `bf` 80 or more; `master` and `brakelines` have c 30 or more |
| 7 | Steering | `rack` c 40 or more; `wheel_steer` fitted |
| 8 | Front struts | `corner_fl` and `corner_fr` c 30 or more; `rack` has `al` = 0 |
| 9 | Rear shock absorbers | `shocks_r` fitted, c 30 or more |
| 10 | Tyre type | All 4 wheels have `tyre` 1 (winter) or 2 (studded), and `chain` = 0. Summer tyres and race studs fail. In summer: file 06, section 6.7 |
| 11 | Tread | All 4 wheels have `tread` 20 or more |
| 12 | Tyre pressure | All 4 wheels have `bar` from 1.8 to 2.4 |
| 13 | Exhaust | `exmani` (manifold or header) and `exhaust` fitted, c 20 or more each, and the exhaust is a silencer, not the straight-through pipe |
| 14 | Mixture | `carb` has `mix` from 13.8 to 15.5 |
| 15 | Smoke | `pistons` and `gasket` c 30 or more, `oil` 4.0 L or less, `mix` 12.0 or more |
| 16 | Leaks | `oilpan`, `valvecover`, `waterpump`, `radiator`, `fuelpump`, `fuellines`, `tank`, `master` and `brakelines`: each fitted, c 30 or more, `crk` = 0; `block` has `fp` = 0 |
| 17 | Windscreen and wipers | `windscreen` fitted with `crk` = 0; `wipers` fitted, `blade` 20 or more, `wash` above 0 and not frozen |
| 18 | Body | `bonnet`, `door_l`, `door_r`, `bumper_f` and `bumper_r` fitted, c 20 or more each |
| 19 | Front seats and belts | `seat_d` and `seat_p` fitted |
| 20 | Bolts | Every fitted part at 100% bolt score |

The sticker:

- A pass puts a sticker on the plate, valid for 30 in-game days. Days count only while the farm is loaded on a server, so time offline never uses it up. 30 in-game days is 12.5 hours of play.
- Halvor's note and a tag on the dashboard remind you on day 25. A new check in the last 5 days adds 30 days after the old ones end.
- Changes made after the check do not cancel the sticker. Constable Nyberg can still stop a car that is very loud or has no lights (file 03).
- The van's sticker is valid for the first 30 in-game days, then it needs the same check. Tuisku, the kick-sled and the snowmobile never need one.

Without a valid sticker:

| Where | Rule |
|---|---|
| Farm yard and farm tracks | Always allowed |
| Public roads and the Ice Road | Allowed, but Constable Nyberg can stop the car: a 60 D fine and a "drive home" slip, at most 150 D a day (file 03). A car on its way to a booked Road Check carries Oskari's test-drive card and is not fined |
| Races | Not allowed. Greta checks the sticker |
| Jobs that use your own car | File 03 decides |

## 11. Tuning and upgrades

### 11.1 Upgrade parts

Greta sells racing parts once your car is road legal. Oskari sells the road parts marked "Oskari". Upgrades take the slot of the part they replace, so the car still has 55 slots plus the new parts listed with bolts.

| Upgrade | Price D | Fits | Effect | Road Check | Class |
|---|---|---|---|---|---|
| Twin carburettors | 650 | Replaces the carburettor, 6 × 12 | +10 hp, fuel use +10% | Pass | Modified |
| Sport camshaft | 700 | Replaces the camshaft | +8 hp above 4,000 rpm, -3 hp below 2,500 rpm, rev limit 6,600, knock limit 15°, catch chance × 0.85 | Pass | Modified |
| Exhaust header | 500 | Replaces the exhaust manifold | +5 hp | Pass | Modified |
| Straight-through exhaust | 200 | Replaces the silencer | +4 hp, very loud | Fail | Open |
| Halvor's racing carburettor | Not for sale | Halvor's gift after you win the Ice Cup. Replaces any carburettor | +14 hp, fuel use +25% | Fail | Open |
| Light flywheel | 300 | Replaces the clutch and flywheel | Revs rise 30% faster, +4% acceleration in 1st and 2nd, stalls more easily when cold | Pass | Modified |
| Electronic ignition (Oskari) | 280 | Replaces the distributor | Catch chance × 1.2, timing never drifts, ignition wear halved | Pass | Stock |
| Rally suspension | 1,400 | Replaces both front corners and the rear shocks | Grip × 1.08, ground clearance 18 cm, less body roll | Pass | Modified |
| Front anti-roll bar | 180 | New part, 4 × 12 | Sharper turn-in, less body roll | Pass | Modified |
| Limited-slip differential | 900 | Inside the rear axle | +15% traction on snow and ice | Pass | Modified |
| Quick-change gears | 600 | On the rear axle | All 5 final drives, changed at home in Work mode. Or buy one ratio for 250 D and pay Oskari 100 D to fit it | Pass | Modified |
| Light bar | 260 | New part on the roof, 4 × 10, plugs into the loom | +150 m of light | Pass | Modified |
| Roll cage | 900, plus 300 labour at Oskari's | Replaces the rear seat, 12 bolts | +40 kg; roof and side damage × 0.5 | Pass | Needed in Open |
| Racing seat | 450 | Replaces the driver's seat | -8 kg, driver camera sways less | Pass | Modified |
| Harness | 200 | On either front seat | Needed in Modified, Open and the Ice Cup final | Pass | Any |
| Helmet | 250 | Worn by the driver in the head slot, clothing warmth 1 (file 02) | Needed in every race | | Any |
| Fire extinguisher | 40 | Interior | Needed in Open | Pass | Any |
| Fibreglass bonnet | 380 | Replaces the bonnet | -10 kg | Pass | Modified |
| Race studs | 160 per tyre | Tyre | Ice grip 0.55 (section 12), tread wear × 3 | Fail | Open |
| Heavy-duty battery (Oskari) | 220 | Replaces the battery | Start power × 1.3, drains 25% slower | Pass | Stock |
| Block heater (Oskari) | 150 | New part, 2 bolts | Section 7.5 | Pass | Stock |
| Grille cover (Mirja) | 10 | Over the grille, no bolts | Warm-up × 1.3; above 85 °C in a race, Te +0.2 °C per second | Pass | Stock |
| Skid plate (Oskari) | 160 | New part, underside, 4 × 12 | Underside damage × 0.5 | Pass | Stock |
| Rally gauges | 120 | Dashboard | Exact numbers for mixture, oil pressure and Te, plus a knock light | Pass | Stock |

Cosmetic wheels from the Paint and Sticker Shop or the cosmetics store use exactly the same numbers as steel wheels.

### 11.2 Sliders

Sliders open in Work mode on the part they belong to. Each shows coloured zones: green for Road Check legal, orange for more power, red for damage risk. A Factory button resets all four.

| Slider | Range and step | Factory | Where | Effect |
|---|---|---|---|---|
| Fuel mixture (air to fuel ratio) | 11.0 to 17.0, steps of 0.2 | 14.5 | Carburettor | Most power at 13.0 (section 8.2). Richer than 13.5: fuel use +10%, plug wear × 1.5. Richer than 12.0: black smoke, plugs foul. Leaner than 15.5: fails the Road Check, Te +5 °C. Leaner than 16.0: knocking |
| Ignition timing (degrees before the piston reaches the top) | 4° to 20°, steps of 1° | 10° | Distributor | +1% power per degree up to the knock limit; past it, pinging and piston wear × 4. Below 10°: -1.5% power and Te +2 °C per degree. Outside 6° to 14°: harder cold starts |
| Tyre pressure | 1.4 to 2.6 bar, steps of 0.1, per wheel | 2.0 | Each wheel | Below 2.0: snow and ice grip +3% per 0.1 bar (at most +12%), asphalt grip -2% per 0.1, tread wear +10% per 0.1. Above 2.0: snow and ice grip -2% per 0.1, top speed +1% at 2.6. Letting air out is instant; adding air needs the foot pump or the compressor |
| Final drive | 3.70, 3.89, 4.11, 4.44, 4.88 | 4.11 | Rear axle, needs quick-change gears | Speed at 6,000 rpm in 4th: 177, 168, 159, 147, 134 km/h. A higher number gives faster acceleration and a lower top speed |

The best legal tune (mixture 13.8, timing at the knock limit) gives about 7 to 8% more power than the factory tune. The best race tune (mixture 13.0) gives about 11 to 12% more, but fails the Road Check.

### 11.3 Race class rules

Race events, prizes and schedules are in file 03. These are the technical rules. Greta checks every car at the start line and lists anything that breaks the rules of its class.

| Rule | Stock | Modified | Open | Ice Cup final |
|---|---|---|---|---|
| Valid sticker | Yes | Yes | Yes | Yes |
| Parts | Factory parts, plus parts marked Stock | Plus parts marked Modified | Anything | Modified rules |
| Silencer | Yes | Yes | Not needed | Yes |
| Final drive | 4.11 | Any | Any | Any |
| Tyres | Winter or studded | Winter or studded | Any, race studs allowed | Studded only, no race studs |
| Tune | Any | Any | Any | Any |
| Helmet | Yes | Yes | Yes | Yes |
| Harness | No | Yes | Yes | Yes |
| Roll cage and fire extinguisher | No | No | Yes | No |

On the gravel track in summer, Stock and Modified race on summer or winter tyres. Open allows those and race studs. The 150 D studded tyre is not allowed there in any class (file 06, section 9.2).

Assists are allowed in every class, so phone players are not punished. Results show a small icon for each assist used.

## 12. Winter driving

### 12.1 Grip

File 04's raycast chassis never lets the wheels touch the ground physically, so Roblox's terrain friction (such as 0.02 for ice) does not apply. This table is the whole grip model. For each wheel, every physics step:

grip = surface and tyre value × tyre condition × pressure factor × temperature factor × other factors

The wheel's largest force is grip × the load on that wheel. On a road, the road segment names the surface (file 04, section 5.8). Off the road, file 04 reads it from the terrain under each wheel ray: Asphalt is dry asphalt, Glacier is packed snow, Snow is fresh snow, Mud is slush and Ice is ice. A road segment at snow level 1 to 3 (section 12.2) counts as fresh snow, or as slush in mild weather, whatever the terrain under it. Summer adds its own rows for gravel, grass, mud and wet asphalt (file 06, section 6.2).

| Surface | Summer tyres | Winter tyres | Studded tyres | Snow chains | Race studs (Open class) |
|---|---|---|---|---|---|
| Dry asphalt | 1.00 | 0.90 | 0.85 | 0.60 | 0.80 |
| Packed snow (plowed roads) | 0.25 | 0.45 | 0.50 | 0.55 | 0.60 |
| Slush (mild days) | 0.35 | 0.50 | 0.50 | 0.45 | 0.55 |
| Fresh snow | 0.15 | 0.35 | 0.40 | 0.50 | 0.55 |
| Ice | 0.08 | 0.18 | 0.40 | 0.35 | 0.55 |

In winter, dry asphalt grips best for every tyre and ice least (or level with the least). Studded tyres keep ice drivable: at 0.40 a car stops from 50 km/h in about 25 m. The values are real-world friction numbers, so file 04 must work out the wheel load with real gravity (9.8 m/s²), not Roblox's gravity, which is about 5.6 times stronger.

| Factor | Value |
|---|---|
| Tyre condition | 1 at 30% tread or more, 0.85 below 30%, 0.7 at 0% tread |
| Pressure factor | 2.0 bar gives 1. On snow, slush and ice: +3% per 0.1 bar below 2.0 (at most +12%), -2% per 0.1 bar above. On dry asphalt: -2% per 0.1 bar below 2.0, no change above |
| Temperature factor | 0.75 on ice in mild weather (wet ice). 0.8 on packed snow in Clear and very cold weather, which polishes it (file 02 section 3.5). Otherwise 1 |
| Rally suspension | × 1.08 |
| Limited-slip differential | Driven wheels × 1.15 on snow, slush and ice |
| Sandbag in the boot | Rear wheels +3% per 25 kg bag, at most 2 bags |
| Grit thrown under the driven wheels | +0.15 for 1 in-game hour on that spot |
| Plow truck grit on a road | Packed snow +0.10 for 2 in-game hours |
| Chains | Snap above 60 km/h and go back in the boot, broken (fix: 20 D at Oskari's) |

### 12.2 Snow on the roads and getting stuck

File 04 stores the snow on each road segment as 0 to 30 cm. File 02 adds it: 1 level every 8 real minutes in snowfall and every 2 minutes in a blizzard, and in a blizzard open stretches drift to level 3. Tuisku's blade, the plow trucks and the snow blower (file 03) reset a road to level 0. Mud in summer uses the same levels (file 06, section 4.2).

| Level | Depth | Surface | Drag, as a share of the vehicle's weight | Summer tyres | Winter or studded tyres | Snow chains |
|---|---|---|---|---|---|---|
| 0, plowed | 0 to 4 cm | The terrain's own (packed snow on most roads) | 0 | Drive | Drive | Drive |
| 1, fresh snow | 5 to 14 cm | Fresh snow, or slush when mild | 0.03 (Kettu top speed 114 km/h) | Drive | Drive | Drive |
| 2, deep | 15 to 24 cm | Fresh snow | 0.08 (92 km/h) | Stuck | Drive | Drive |
| 3, drift | 25 to 30 cm | Fresh snow | 0.15 (70 km/h) | Stuck | Stuck | Drive |

- "Stuck" applies to the Kettu and the van. When such a car falls below 5 km/h on a level marked Stuck, its driven wheels spin and push with only 10% of their force. Above 5 km/h it keeps ploughing, slowed by the drag.
- In mild weather, road snow turns to slush: every level counts as level 1 with slush grip (file 02).
- Tuisku, the plow trucks, the snowmobile and Bengt's truck never get stuck. Traffic avoids roads at level 2 or 3.

While stuck, each second the car has this chance to break free:

| Help | Chance per second |
|---|---|
| Base (0 in a drift without chains) | 0.05 |
| Each player pushing (hold Push behind or in front, up to 3) | +0.15 |
| Each driven wheel dug out with the shovel (hold 4 s per wheel) | +0.15 |
| Snow chains fitted (hold 6 s at each rear wheel) | +0.20 |
| Grit under the driven wheels | +0.10 |
| Full throttle (wheels spin and dig in) | Total × 0.5 |
| Most it can be | 0.95 |

- After breaking free, the car has full force for 5 s, enough to reverse out or reach 5 km/h. Reversing out the way you came usually works. To pass a drift, fit chains, plow it or go round.
- Example: one player digs out both rear wheels (8 s), then drives out gently: 0.35 per second, so free in about 3 s.
- A tow from a vehicle that weighs at least 60% of the stuck one frees it in 2 s. Tuisku always frees it.
- Unstuck does not help in road snow (section 9.2). Bengt's land tow (150 D) is in file 03.

### 12.3 Towing

- The tow rope is 18 studs (5 m) long. Tap the tow hook on each vehicle to attach it.
- Above 40 km/h the rope snaps and goes back into the inventory, with no damage.
- The towed car steers itself to follow. Anyone in its driver's seat rides as a passenger until the rope comes off (file 04 section 4.5).
- A towing vehicle lighter than 60% of the towed one pulls with half force.
- The firewood trailer hitches to Tuisku or the van. When full (1,800 kg), the van can pull it only on plowed roads (level 0).
- On ice, each vehicle and trailer counts its own weight on its own spot (section 12.8).
- Rope rescue: the tow rope also works as a throw rope for a player in the water within 10 studs (file 02 section 9.3). Throwing it does not use it up.

### 12.4 Frost and the scraper

- Frost forms on the windscreen of a car that is parked outside at -2 °C or colder. In the first in-game hour nothing shows, and in the second the frost grows to its full 60%. Snowfall does not make it faster in Phase 1, because there it always snows a little.
- It shows as a frost overlay round the screen edges, covering up to 60% of the view in every camera, so third person cannot skip it.
- Scraping (not built yet): hold Scrape at the windscreen for 8 s alone, or 4 s with two players.
- Once the heater is warm (12.5), it clears the frost in about 60 s, or 30 s with the heater on high, starting from the bottom edge.

### 12.5 Heater and cabin air

File 02 uses this cabin air for everyone inside, with no wind.

| Vehicle state | Cabin air moves towards |
|---|---|
| Engine running, heater not warm yet | Outside air + 3 °C |
| Engine running, heater warm | The vehicle's warm value (table below). Each missing door halves the part above air + 3 °C, and so does a heater below 30% condition |
| Engine off | Outside air |
| No windscreen, or no cabin (kick-sled, snowmobile) | No cabin: outdoors, with half the vehicle's speed in m/s added to the wind (file 02) |

- Cabin air rises by 10% of the gap every real second and falls by 1%. So a warm heater reaches its value in about 20 s. After the engine stops, a cold car goes from air + 3 °C to outside air in about 4 minutes, and a warm Kettu at -20 °C drops below 0 °C in about 80 s.
- The van's heater has a switch (H), normal or high. On high the van's warm value is 24 °C, and the cabin air rises by 20% of the gap every second. An engine below 60 °C gives no more on high.
- The heater is warm when the engine runs, the heater is fitted and plugged in, and Te is 60 °C or more. Until then, file 02 counts the car as outdoors for freezing food and drink.
- From Te 30 °C the fan already blows lukewarm air. This is only a sound and a vent effect.

| Vehicle | Warm value | Te rise, idling and driving (°C per real second) | Heater warm after a cold start at -20 °C (idling, driving) | At -30 °C | After a night on the block heater at -20 °C |
|---|---|---|---|---|---|
| Kettu | 24 °C | 0.5, 1.0 | 160 s, 80 s | 180 s, 90 s | 90 s, 45 s |
| Valko van | 20 °C, 24 °C on high | 0.4, 0.8 | 200 s, 100 s | 225 s, 113 s | 113 s, 56 s |
| Tuisku | 12 °C | 0.25, 0.5 | 320 s, 160 s | 360 s, 180 s | Has no block heater |
| Plow truck | 22 °C | 0.4, 0.8 | Kept in the heated depot, so it starts at 40 °C: 50 s, 25 s | Same | |

The grille cover divides these times by 1.3. Without a thermostat they double.

### 12.6 Headlights

| Light | Reach |
|---|---|
| Low beam | 40 m (143 studs) |
| High beam | 90 m (321 studs) |
| Light bar | +150 m |
| Worn headlights | Reach × 0.7 |
| Battery below 20% with the engine off | Reach × 0.5 |

Roblox lights reach at most 60 studs, so file 04 must fake the long beams, for example with light cones and bright road patches.

### 12.7 Driving controls and assists

| | Phone | PC | Gamepad |
|---|---|---|---|
| Throttle and brake | On-screen pedals, right and left | W and S | Right and left trigger |
| Steer | Left and right buttons, or tilt (a setting) | A and D | Left stick |
| Gear up and down (manual) | Buttons | E and Q | RB and LB |
| Handbrake | Button | Space | B / Circle |
| Lights, high beam | Button, long press | L, H | D-pad left |
| Horn | Button | G | Left stick press |

| Assist | What it does | Default on touch | Default on PC and gamepad |
|---|---|---|---|
| Steering assist (off, light, strong) | Light: limits steering angle at speed and catches small slides. Strong: also gently steers back along the road | Strong | Off |
| Automatic gearbox | Shifts up at 5,500 rpm and down at 2,000 rpm; no clutch | On | Off |
| Grip helper | Eases the throttle when the driven wheels spin more than 15% | On | On with keys, because a key is full throttle or none. Off on a gamepad |
| Brake helper | Pulses the brakes when a wheel locks | On | Off |
| Choke helper | Section 7.3 | On | On |

All assists can be switched in the pause menu at any time, including during a race.

When the driver dozes off or is knocked out (file 02 sections 4.6 and 8):

- The car slows to a stop by itself. The throttle closes, the brakes go on at 30% with the brake helper, and the handbrake goes on once the car stops. The engine keeps idling, so the heater stays warm and petrol keeps burning (0.1 L per real minute in the Kettu).
- The player stays in the seat. A doze lasts 20 s; a knock-out follows file 02.
- Below 10% energy the driver sees a "Pull over" warning (file 02). A nap in a car seat needs cabin air of 0 °C or more (file 02), so in most weather the engine must run with a warm heater.

### 12.8 Thin ice and vehicle weights

File 03 places the ice and gives its thickness, file 02 gives the weather's ice strength, and this file decides when a vehicle breaks through. Players on foot follow file 02 section 9.1 instead.

Capacity of one LakeIce cell (file 04 section 5.9):

capacity in kg = 2 × (thickness in cm)² × ice strength

| Ice (file 03) | Thickness | Clear ×1.1 | Cloudy, snowfall, blizzard ×1.0 | Mild ×0.7 | Cold snap ×1.3 |
|---|---|---|---|---|---|
| Marked lanes (Ice Road, Fish Lane, shore strip, track) | 50 cm | Never breaks | Never breaks | Never breaks | Never breaks |
| Open ice | 25 cm | 1,375 kg | 1,250 kg | 875 kg | 1,625 kg |
| Thin zones | 6 cm | 79 kg | 72 kg | 50 kg | 94 kg |
| River mouth | Open water: any vehicle goes in at once | | | | |

- Thickness is file 03's "normal" column. Weather changes the capacity only through the ice strength, so file 03's cold snap and mild thicknesses are not added on top.
- Lane cells (file 04's Lane attribute) never break, so the lanes are safe for every vehicle in every weather, even the 8-tonne plow truck. The one exception is the last evening of winter, from 18:00 (file 06, section 2.3).
- Load = the vehicle's weight with fluids + 75 kg per person + cargo, on the cell under the vehicle's centre, checked 4 times a second (file 04). A trailer counts on its own cell.

| Load on the cell | What happens |
|---|---|
| 80 to 100% of capacity | The ice creaks under the vehicle. A warning only |
| Over capacity for 2 s | Loud cracks, and white lines spread from the wheels |
| Still over capacity 3 s later | The ice breaks |

- The timer runs while the vehicle is over any cell it overloads. It resets after 1 s on ice that holds it, so reaching stronger ice within the 5 s saves you, as file 03's crack warning promises.
- Weak spots look different (darker grey, with water seeping on top) so players can learn them. Fresh snow hides the colour (file 03).
- Breaking through: the vehicle drops into the water over 5 s and moves to file 04's "Sinking" group. Everyone inside gets a 5 s "Get out!" prompt and then is in the water beside the hole (file 02 section 9.3). Bengt pulls the vehicle out the next morning and brings it to the farm: 350 D for a light vehicle, 450 D for Tuisku, free for the plow truck (file 03).

Water damage after recovery: battery charge to 0 (it does not freeze), wiring loom -40%, starter and alternator -30%, headlights -20%, radio broken, and milky oil (engine wear × 3 until the oil is changed). Parts that were Loose or Resting stay in the lake and go to the Lost and Found crate.

Parts a player carries into the water stay in their hands or backpack (file 02). Electrical parts (the battery and every part the electrical kit rebuilds, marked L in section 14.1) lose 15% condition. Nothing else is harmed.

| Vehicle and load | Load | Open ice holds it | Thin zones hold it |
|---|---|---|---|
| Kick-sled, 1 person | 87 kg | Always | Only in a cold snap |
| Kick-sled, 2 people | 162 kg | Always | Never |
| Snowmobile, 1 or 2 riders | 295 to 370 kg | Always | Never |
| Kettu, 1 to 4 people and up to 100 kg of cargo | 915 to 1,240 kg | Except in mild weather | Never |
| Valko van, driver only | 1,325 kg | Only in clear weather or a cold snap | Never |
| Valko van, 2 or 3 people | 1,400 to 1,475 kg | Only in a cold snap | Never |
| Valko van, full (3 people and 400 kg) | 1,875 kg | Never | Never |
| Firewood trailer, empty or full | 600 or 1,800 kg | Empty: always. Full: never | Never |
| Tuisku with a driver | 2,675 kg | Never | Never |
| Plow truck with 1 or 2 people | 8,075 to 8,150 kg | Never | Never |
| Bengt's truck Gudrun | 6,500 kg | Stays on the lanes (scripted) | |
| Traffic, police car, bus, logging truck | | Never drive on the lake | |

This gives file 03's intended result: the lanes are always safe, open ice holds the Kettu in normal weather but not the van, mild weather leaves open ice only to people, kick-sleds and snowmobiles, and thin zones hold only a single person on a kick-sled in a cold snap.

## 13. Other vehicles

| | Valko 1800 van (1987) | Tuisku the tractor | Kick-sled | Plow truck | Ahma 340 snowmobile (1979) |
|---|---|---|---|---|---|
| Role | First ride. Carries parts, firewood and crew | Blade for the farm road, pulls out stuck vehicles, pulls the firewood trailer | Free, quick on ice, fun with a friend | Borrowed from Pekka's depot for road snow jobs (Act 2) | Repair project, fast on the lake (update after launch) |
| Engine | 1,796 cc petrol four-cylinder, 68 hp | Diesel with glow plugs, 38 hp | Your leg | Diesel, about 180 hp | 340 cc two-stroke, 28 hp |
| Gearbox and drive | 4-speed manual, rear-wheel drive | 4 speeds, rear-wheel drive, chains always on | | Automatic, rear-wheel drive, studded tyres | Automatic clutch, track |
| Top speed | 120 km/h | 25 km/h, 15 with the blade down | 20 km/h on ice, 14 on packed snow, 3 on fresh snow | 70 km/h, 40 when plowing | 90 km/h on snow, 70 on ice, 20 on asphalt |
| Seats and load | 3 seats, cargo bay 400 kg | 1 seat, tow hitch | 1 in the chair or 30 kg, 1 pushing | 2 seats | 2 seats |
| Fuel (game scale) | Petrol, 50 L, 1.1 L per km | Diesel, 60 L, 1.5 L per km, 0.15 L per real minute standing | None | Diesel, paid by the village | Two-stroke premix, 20 L, 1.5 L per km |
| Cabin (section 12.5) | Warm value 20 °C | Warm value 12 °C | Outdoors | Warm value 22 °C | Outdoors |
| Starting | Choke and crank, block heater fitted | Hold Glow until the lamp goes out (2 s + 0.2 s per degree below 0 °C), then crank. No choke | Kick | Key, always starts | Pull cord, no battery: each pull (hold 1 s) is a 1 s crank at crank speed 0.7, with the same choke rules as the Kettu |

How each one needs work:

| Vehicle | State at the start | Small repairs |
|---|---|---|
| Van | Runs. Worn: battery 45%, spark plugs 35%, heater fan 40%, silencer 30%, tyre tread 40%, wiper blades, one dim headlight bulb. Carries a scraper, shovel and tow rope | Battery 120 D (same as the Kettu's), plugs 40 D, heater fan 90 D, silencer 150 D, wiper blades 10 D, bulb 8 D, winter tyres 75 D each. Same bolting, fluids and wear rules as the Kettu |
| Tuisku | In the shed with no battery, no fan belt and an empty diesel tank (file 03) | Battery 120 D (the Kettu's type), fan belt 20 D (Oskari or Mirja, fitted with a 3 s hold), diesel 2.2 D per litre. The blade resets a road to snow level 0 at up to 15 km/h |
| Kick-sled | Ready in the shed | Bent runners after a hit above 10 km/h (speed × 0.7): fix free at the workbench or 10 D at Oskari's. Runner wax 5 D: +10% speed for 1 in-game day |
| Plow truck | Ready at the village depot | The blade's shear pins (safety pins) break when it hits a buried rock: the blade stops until you swap a pin in Work mode (2 spare pins per shift). Damage rules for the job are in file 03 |
| Snowmobile | Broken in the shed: 10 parts (engine, carburettor, pull cord, spark plug, drive belt, track, skis, fuel tank, seat, headlight) | About 300 to 400 D with scrapyard parts. Same fitting and bolting rules |

Traffic runs on each player's own device to save server power. Three things run on the server instead, because they change the game: Pekka's plow (it clears road snow), Constable Nyberg's police car (it gives fines) and the moose (file 03, and file 04 section 8.5). It follows fixed paths on the right side of the road, never drives on the lake, avoids roads at snow level 2 or 3, and is soft: it bumps players' vehicles lightly (light damage at most), and if it is blocked for 10 s it passes through.

| Traffic | Number on the map | Weight | Top speed |
|---|---|---|---|
| Village cars, 3 kinds | 4 to 6 | 950 kg | 70 km/h |
| Logging truck | 1 to 2 | 25,000 kg loaded | 60 km/h |
| Bus | 1 | 11,000 kg | 60 km/h |
| Village plow (Pekka), when no player has the job | 1 | 8,000 kg | 35 km/h |
| Police car (Nyberg) | 1 | 1,250 kg | 60 km/h on patrol, 90 at most (file 03) |

## 14. Car data for programmers

This section lists what file 04 section 1.3 asks file 01 for. A part record (file 04 section 6) stores the type id `t`, the place `at` (for example "car:v1:carb"), one digit per bolt from 0 to 8 in `b`, condition `c` from 0 to 100, quality `q` and the extra values `x` from section 14.2. Engine parts use the same slot ids on the engine stand, where `at` reads, for example, "stand:s1:carb". Cosmetic parts from tape caches (file 03: mud flaps, stripe and number decals, a gear knob, a wooden steering wheel and hubcaps) fit like any part, with 2 to 4 bolts of 10 mm and no effect on driving, and their ids start with `cos_`. The 3 weather mast parts in DJ Frosty's quest are quest items, not car parts.

Type ids, slot ids and `x` keys are stable: saved farms store them, so they must never be renamed after launch. A new part gets a new id.

### 14.1 Part catalog

- **Order:** the install level. When a vehicle is rebuilt on load, level 1 goes first. Within a level, any order works.
- **New D:** Oskari's price. Bengt's selling and buying prices come from the formulas in section 3 (new price × condition factor), so they are not stored per part.
- **Kit:** the rebuild kit from section 9.3: E engine, D drivetrain, S suspension, B brake, L electrical, G general, "No" cannot be rebuilt. L parts and the battery take water damage (section 12.8).
- **Zone:** where crashes reach the part (section 9.1). "Side" means the slot's own side.
- **Fragility:** multiplies condition loss in crashes. 0 means crashes never harm it.
- **Breaks off:** the lower and upper limits in km/h of speed change for the break-off rule in section 9.1. "In place" parts never come off; they only lose condition.
- One type can fit several slots: `corner_front` fits both front corners, `door` both doors, `seat_front` both front seats and `wheel_steel` all 4 wheels. The model is mirrored.

| # | Type id | Slot | Order | Bolts | kg | New D | Kit | Zone | Fragility | Breaks off |
|---|---|---|---|---|---|---|---|---|---|---|
| 1 | `block_1300` | `block` | 1 | 3×14 | 55 | 900 | E | Front | 0.25 | In place |
| 2 | `pistons_1300` | `pistons` | 2 | 8×10 | 4 | 420 | E | Front | 0 | In place |
| 3 | `cam_stock` | `cam` | 2 | 3×8, 1×12 | 4 | 220 | E | Front | 0 | In place |
| 4 | `oilpump` | `oilpump` | 3 | 3×10 | 2 | 140 | E | Front | 0 | In place |
| 5 | `oilpan` | `oilpan` | 4 | 6×10, 1×17 | 3 | 90 | G | Under | 1 | In place |
| 6 | `headgasket` | `gasket` | 3 | None | 0.3 | 45 | No | Front | 0 | In place |
| 7 | `head_1300` | `head` | 4 | 8×14 | 16 | 480 | E | Front | 0.25 | In place |
| 8 | `valvecover` | `valvecover` | 5 | 4×8 | 1.5 | 60 | G | Front | 0.5 | In place |
| 9 | `carb_single` | `carb` | 5 | 4×12 | 4 | 260 | E | Front | 0.5 | In place |
| 10 | `exmani_stock` | `exmani` | 5 | 4×12 | 7 | 150 | G | Front | 0.5 | In place |
| 11 | `exhaust_stock` | `exhaust` | 6 | 4×12 | 12 | 190 | G | Under, rear | 1.5 | 15 to 50 |
| 12 | `dist_stock` | `dist` | 3 | 1×10, 2×8 | 2 | 160 | L | Front | 0.5 | In place |
| 13 | `plugs` | `plugs` | 5 | 4×21 | 0.2 | 40 | No | Front | 0 | In place |
| 14 | `clutch_stock` | `clutch` | 2 | 6×10 | 12 | 260 | D | Front | 0 | In place |
| 15 | `gearbox_4` | `gearbox` | 3 | 6×14 | 28 | 520 | D | Under | 0.5 | In place |
| 16 | `driveshaft` | `driveshaft` | 4 | 4×12 | 9 | 210 | D | Under | 0.5 | In place |
| 17 | `axle_rear` | `axle` | 1 | 4×17 | 55 | 700 | D | Rear | 0.25 | In place |
| 18 | `fuelpump` | `fuelpump` | 3 | 2×10 | 1 | 110 | G | Front | 0.5 | In place |
| 19 | `fuellines` | `fuellines` | 2 | 4×8 | 1 | 70 | No | Under | 0.5 | In place |
| 20 | `tank_40` | `tank` | 1 | 4×12 | 9 | 190 | G | Rear, under | 1 | In place |
| 21 | `waterpump` | `waterpump` | 2 | 4×10 | 3 | 150 | G | Front | 0.5 | In place |
| 22 | `thermostat` | `thermostat` | 5 | 2×10 | 0.3 | 35 | G | Front | 0 | In place |
| 23 | `radiator` | `radiator` | 6 | 2×10, 4×8 | 7 | 240 | G | Front | 2 | In place |
| 24 | `heater` | `heater` | 1 | 4×8 | 4 | 180 | L | Front | 0 | In place |
| 25 | `battery_std` | `battery` | 1 | 3×10 | 14 | 120 | No | Front | 1 | In place |
| 26 | `loom` | `loom` | 1 | None; 9 plugs | 6 | 300 | L | Front | 0 | In place |
| 27 | `starter` | `starter` | 3 | 2×14 | 4.5 | 190 | L | Front | 0.5 | In place |
| 28 | `alternator` | `alternator` | 3 | 2×12 | 6 | 220 | L | Front | 1 | In place |
| 29 | `headlights` | `headlights` | 1 | 4×8 | 3 | 140 | L | Front | 2 | 15 to 40 |
| 30 | `rearlights` | `rearlights` | 1 | 4×8 | 1.5 | 90 | L | Rear | 2 | 15 to 40 |
| 31 | `wipers` | `wipers` | 2 | 2×10 | 2 | 120 | L | Front, roof | 1 | 15 to 40 |
| 32 | `master_cyl` | `master` | 1 | 2×12 | 2 | 170 | B | Front | 0.5 | In place |
| 33 | `brakelines` | `brakelines` | 2 | 6×10 | 1 | 110 | No | Under | 0.5 | In place |
| 34 | `brakes_rear` | `brakes_r` | 2 | 4×12 | 14 | 180 | B | Rear | 0.5 | In place |
| 35 | `handbrake` | `handbrake` | 3 | 3×10 | 3 | 80 | B | Under | 0 | In place |
| 36 | `corner_front` | `corner_fl` | 1 | 3×12, 2×14 | 18 | 280 | S | Front, side | 1 | In place |
| 37 | `corner_front` | `corner_fr` | 1 | 3×12, 2×14 | 18 | 280 | S | Front, side | 1 | In place |
| 38 | `shocks_rear` | `shocks_r` | 2 | 4×12 | 4 | 160 | S | Rear | 0.5 | In place |
| 39 | `rack` | `rack` | 1 | 2×14, 2×17 | 10 | 340 | S | Front | 1 | In place |
| 40 | `wheel_steer` | `wheel_steer` | 2 | 1×19 | 2 | 70 | G | Cabin | 0 | In place |
| 41 | `bonnet_steel` | `bonnet` | 1 | 4×10 | 14 | 180 | G | Front, roof | 1.5 | 15 to 60 |
| 42 | `door` | `door_l` | 1 | 4×12 | 22 | 240 | G | Side | 1 | 15 to 60 |
| 43 | `door` | `door_r` | 1 | 4×12 | 22 | 240 | G | Side | 1 | 15 to 60 |
| 44 | `bumper_front` | `bumper_f` | 1 | 3×12 | 8 | 150 | G | Front | 1.5 | 15 to 55 |
| 45 | `bumper_rear` | `bumper_r` | 1 | 2×12 | 6 | 110 | G | Rear | 1.5 | 15 to 55 |
| 46 | `windscreen` | `windscreen` | 1 | None; 1 seal ring | 14 | 200 | No | Front, roof | 2 | In place (shatters) |
| 47 | `seat_front` | `seat_d` | 1 | 4×12 | 12 | 160 | G | Cabin | 0 | In place |
| 48 | `seat_front` | `seat_p` | 1 | 4×12 | 12 | 160 | G | Cabin | 0 | In place |
| 49 | `seat_rear` | `seat_r` | 1 | 2×10 | 15 | 120 | G | Cabin | 0 | In place |
| 50 | `dash` | `dash` | 2 | 2×10 | 9 | 250 | L | Cabin | 0 | In place |
| 51 | `radio` | `radio` | 3 | 2×8 | 1.5 | 90 | L | Cabin | 0 | In place |
| 52 to 53 | `wheel_steel` | `wheel_fl`, `wheel_fr` | 2 | 4×19 | 11 | 140 | G | Front, side | 1 | 15 to 70 |
| 54 to 55 | `wheel_steel` | `wheel_rl`, `wheel_rr` | 3 | 4×19 | 11 | 140 | G | Rear, side | 1 | 15 to 70 |

"Cabin" parts are never harmed by crashes. A "shattered" windscreen counts as missing for wind and the Road Check until it is replaced.

Upgrade parts (section 11.1). Each takes the slot of the part it replaces, or a new slot:

| Type id | Slot | Order | Bolts | kg | New D | Kit | Zone | Fragility | Breaks off |
|---|---|---|---|---|---|---|---|---|---|
| `carb_twin` | `carb` | 5 | 6×12 | 6 | 650 | E | Front | 0.5 | In place |
| `carb_racing` | `carb` | 5 | 4×12 | 5 | Gift | E | Front | 0.5 | In place |
| `cam_sport` | `cam` | 2 | 3×8, 1×12 | 4 | 700 | E | Front | 0 | In place |
| `header` | `exmani` | 5 | 4×12 | 6 | 500 | G | Front | 0.5 | In place |
| `exhaust_straight` | `exhaust` | 6 | 4×12 | 8 | 200 | G | Under, rear | 1.5 | 15 to 50 |
| `clutch_light` | `clutch` | 2 | 6×10 | 8 | 300 | D | Front | 0 | In place |
| `ign_electronic` | `dist` | 3 | 1×10, 2×8 | 2 | 280 | L | Front | 0.5 | In place |
| `corner_rally` | `corner_fl`, `corner_fr` | 1 | 3×12, 2×14 | 18 | 500 each | S | Front, side | 1 | In place |
| `shocks_rally` | `shocks_r` | 2 | 4×12 | 4 | 400 (rally set of 3: 1,400) | S | Rear | 0.5 | In place |
| `arb_front` | `arb` (new) | 2 | 4×12 | 6 | 180 | S | Under | 0.5 | In place |
| `lightbar` | `lightbar` (new) | 1 | 4×10, 1 plug | 5 | 260 | L | Roof | 2 | 15 to 40 |
| `rollcage` | `seat_r` | 1 | 12×14 | 40 | 900, plus 300 fitting | No | Cabin | 0 | In place |
| `seat_race` | `seat_d` | 1 | 4×12 | 4 | 450 | G | Cabin | 0 | In place |
| `harness` | `harness_d`, `harness_p` (new) | 2 | 4×12 | 2 | 200 | No | Cabin | 0 | In place |
| `extinguisher` | `extinguisher` (new) | 1 | 2×10 | 2 | 40 | No | Cabin | 0 | In place |
| `bonnet_glass` | `bonnet` | 1 | 4×10 | 4 | 380 | G | Front, roof | 2 | 15 to 50 |
| `battery_hd` | `battery` | 1 | 3×10 | 18 | 220 | No | Front | 1 | In place |
| `blockheater` | `blockheater` (new) | 2 | 2×12 | 1 | 150 | L | Front | 0 | In place |
| `grille_cover` | `grille` (new) | 2 | None; clips on with a 1 s hold | 0.5 | 10 | No | Front | 1 | 15 to 30 |
| `skidplate` | `skidplate` (new) | 1 | 4×12 | 10 | 160 | G | Under | 0.25 | In place |
| `gauges` | `gauges` (new) | 3 | 2×8, 1 plug | 1 | 120 | L | Cabin | 0 | In place |

The limited-slip differential (900 D) and quick-change gears (600 D) are values on the rear axle record (`lsd`, `qc`). Oskari fits them while you wait; with `qc` = 1, the final drive `fd` can then be changed at home in Work mode. Race studs are tyre type 3 on a wheel. The helmet is clothing (file 02), not a part.

Mass: the bare Kettu shell is 283 kg. The 55 parts weigh 529 kg and the fluids (3.5 L oil, 5 L coolant, 0.5 L brake fluid, 2 L washer, gear oil, 20 L petrol) about 28 kg, so the finished car is 840 kg. Fluids weigh: petrol 0.74, diesel 0.84, oil and gear oil 0.9, coolant 1.07, brake fluid 1.05 and washer fluid 1.0 kg per litre. Each part's mass sits at its slot, so the centre of mass moves when the engine is out. Seated players count as 75 kg (file 04).

### 14.2 Extra values in a part record

| Part type | Key | Meaning | Unit | Range | Default when new |
|---|---|---|---|---|---|
| Any part | `crk` | Cracked, split or frozen: cannot be rebuilt or repaired | | 0 or 1 | 0 |
| Parts with a loom plug: starter, distributor and coil, alternator, headlights, rear lights, wipers | `pl` | Plug connected | | 0 or 1 | 0 |
| `block_1300` | `fp` | Frost plug popped: leaks coolant | | 0 or 1 | 0 |
| `oilpan` | `oil` | Engine oil | L | 0 to 4.5 | 0 |
| `oilpan` | `grade` | 0 summer oil, 1 winter oil | | 0 or 1 | 1 |
| `oilpan` | `dirt` | Oil dirt | % | 0 to 100 | 0 |
| `oilpan` | `milk` | Coolant in the oil (blown head gasket or water damage) | | 0 or 1 | 0 |
| `radiator` | `cool` | Coolant | L | 0 to 5 | 0 |
| `radiator` | `af` | Antifreeze share of the coolant | % | 0 to 100 | 50 |
| `master_cyl` | `bf` | Brake fluid | % | 0 to 100 | 0 |
| `tank_40` | `fuel` | Petrol | L | 0 to 40 | 0 |
| `tank_40` | `deice` | Fuel line de-icer added | | 0 or 1 | 0 |
| `battery_std`, `battery_hd` | `chg` | Charge | % | 0 to 100 | 80 |
| `carb_single`, `carb_twin`, `carb_racing` | `mix` | Air to fuel ratio | | 11.0 to 17.0, steps of 0.2 | 14.5 |
| Carburettors | `air` | Air filter element | % | 0 to 100 | 100 |
| `dist_stock`, `ign_electronic` | `tim` | Ignition timing | degrees | 4 to 20 | 10 |
| `alternator` | `belt` | Fan belt (0 means no belt) | % | 0 to 100 | 100 |
| Front corners | `pads` | Brake pads | % | 0 to 100 | 100 |
| `brakes_rear` | `shoe` | Brake shoes | % | 0 to 100 | 100 |
| `rack` | `al` | Out of alignment: the car pulls | | 0 or 1 | 0 |
| `headlights`, `rearlights` | `out` | Bulbs out | count | 0 to 2 | 0 |
| `wipers` | `blade` | Wiper blades | % | 0 to 100 | 100 |
| `wipers` | `wash` | Washer fluid | L | 0 to 2 | 0 |
| `wipers` | `wmix` | Winter mix share of the washer fluid | % | 0 to 100 | 0 |
| `wheel_steel` | `tyre` | 0 summer, 1 winter, 2 studded, 3 race studs | | 0 to 3 | 1 |
| `wheel_steel` | `tread` | Tyre tread | % | 0 to 100 | 100 |
| `wheel_steel` | `bar` | Tyre pressure | bar | 1.4 to 2.6, steps of 0.1 | 2.0 |
| `wheel_steel` (rear) | `chain` | Snow chains on | | 0 or 1 | 0 |
| `gearbox_4` | `gox` | Gear oil | L | 0 to 1.2 | 1.2 |
| `axle_rear` | `gox` | Gear oil | L | 0 to 1.0 | 1.0 |
| `axle_rear` | `fd` | Final drive | | 3.70, 3.89, 4.11, 4.44 or 4.88 | 4.11 |
| `axle_rear` | `lsd`, `qc` | Limited-slip differential, quick-change gears | | 0 or 1 | 0 |

Values for each vehicle, not each part:

| Key | Meaning | Unit | Range | Saved? |
|---|---|---|---|---|
| `te` | Engine temperature Te, with the time it was set | °C | -40 to 130 | Yes; worked out again on load (7.1) |
| `cab` | Cabin air | °C | -40 to 30 | No; worked out from `te` and the weather |
| `odo` | Odometer | km | 0 to 99,999 | Yes |
| `stk` | Sticker days left, counted down only while the farm is loaded (section 10) | in-game days | 0 to 35, 0 means none | Yes |
| `fuel` | Petrol in the van's tank (the Kettu's is in `tank_40`) | L | 0 to 50 | Yes |
| `frost` | Frost on the windscreen | % | 0 to 60 | Not in Phase 1: a farm starts with clear glass |
| `sunk` | Waiting for Bengt | | 0 or 1 | Yes |
| `blk` | Stands on its blocks, until the wheels are on and the car is let down | | 0 or 1 | Yes |
| Choke, wetness W, crank timer, stuck timer, ice timer | Live values | | | No |

### 14.3 Engine model numbers

| Item | Value | Section |
|---|---|---|
| Torque curve, stock | 70, 82, 90, 92, 91, 81, 75, 66, 62 Nm at 1,000, 2,000, 3,000, 3,500, 4,000, 5,000, 5,500, 6,000, 6,200 rpm | 8.2 |
| Idle, rev limit | 850 rpm (1,200 with the choke), stall below 500; rev limit 6,200 (6,600 with the sport cam) | 8.2, 11.1 |
| Gears | 3.66, 2.18, 1.43, 1.00, reverse 3.66; final drive 4.11 (3.70 to 4.88) | 2 |
| Power factors | Health, mixture, timing, cold (0.85 below Te 40 °C) | 8.2 |
| Driveline and drag | 85% of power at the wheels; drag 28 N per m/s of speed | 8.2 |
| Cold start | P = 0.45 × mixture × spark × compression × crank speed × weather, rolled every 0.5 s at P ÷ 2 | 7.3, 7.6 |
| Battery | Cold factor 0.8 + 0.015 × Te; cranking drains 2% per second; the engine dies below 5% charge | 7.2 |
| Heat | Te +0.5 °C per second idling, +1.0 driving, up to 85 °C; overheating at 110, 115, 120 and 130 °C | 7.1, 8.3 |
| Oil pressure | Pump condition × oil level factor; light below 20%; seizes after 60 s at 0 | 8.3 |
| Fuel use | 0.8 L per km, × 1.5 at full throttle; 0.1 L per real minute idling | 8.2 |
| Wear | Per 100 km table and abuse multipliers, applied every 100 m | 8.4 |
| Failure limits | Head gasket blows in 10 km with loose head bolts; seizes at 130 °C, or after 60 s with no oil pressure | 3, 8.3 |
| Braking | 0.6 × front + 0.4 × rear, × lines × fluid; 100% stops from 100 km/h in 45 m on dry asphalt | 8.2 |

### 14.4 Vehicle definitions for the shared chassis

File 04 drives every vehicle but the kick-sled with one raycast chassis. Spring stiffness is given as a natural frequency, so it works with any mass. The anti-fling speed limit is the top speed × 1.3, at least 60 km/h (section 9.2).

| | Kettu (stock) | Valko van | Tuisku | Plow truck | Police car | Bengt's truck Gudrun | Snowmobile |
|---|---|---|---|---|---|---|---|
| Mass (fluids, half tank) | 840 kg | 1,250 kg | 2,600 kg | 8,000 kg | 1,250 kg | 6,500 kg | 220 kg |
| Size, length × width × height | 4.05 × 1.60 × 1.38 m | 4.50 × 1.75 × 1.95 m | 3.40 × 1.80 × 2.50 m | 7.00 × 2.50 × 3.00 m | 4.80 × 1.75 × 1.45 m | 6.50 × 2.40 × 2.90 m | 2.70 × 1.00 × 1.10 m |
| Wheelbase, track | 2.40 m, 1.32 m | 2.60 m, 1.45 m | 2.10 m, 1.50 m | 4.00 m, 2.00 m | 2.75 m, 1.45 m | 3.80 m, 1.90 m | 4 rays: 2 skis, 2 under the track |
| Wheel radius | 0.29 m | 0.31 m | 0.40 m front, 0.65 m rear | 0.50 m | 0.31 m | 0.50 m | |
| Ground clearance | 15 cm (18 rally) | 17 cm | 40 cm | 30 cm | 15 cm | 30 cm | Floats on snow |
| Springs, front and rear | 1.4 and 1.6 Hz | 1.5 and 1.7 Hz | 2.2 Hz | 1.8 and 2.0 Hz | 1.4 and 1.6 Hz | 1.8 Hz | 1.2 Hz |
| Damping ratio | 0.35 | 0.35 | 0.4 | 0.4 | 0.35 | 0.4 | 0.3 |
| Most steering angle | 35° | 35° | 45° | 35° | 35° | 35° | 30° |
| Drive | Rear | Rear | Rear, chains | Rear | Rear | All 4 wheels | Track |
| Gearing | Section 2 | Kettu ratios, final drive 4.30, rev limit 5,800 | 4 speeds: 6, 11, 17 and 25 km/h at 2,400 rpm | Automatic, 5 speeds | Automatic | Automatic | Automatic clutch |
| Power | 58 hp | 68 hp | 38 hp | 180 hp | 100 hp | 150 hp | 28 hp |
| Drag, air and rolling | 28 N per m/s | 39 N per m/s | 120 N per m/s | 300 N per m/s | 30 N per m/s | 190 N per m/s | 28 N per m/s |
| Top speed | 130 km/h | 120 km/h | 25 km/h (gearing) | 70 km/h | 165 km/h; Nyberg drives at 90 at most | 80 km/h | 90 km/h on snow |
| Strongest braking on dry asphalt | 0.9 g | 0.8 g | 0.5 g | 0.6 g | 0.9 g | 0.6 g | 0.4 g |
| Tyres (section 12.1) | Old summer tyres on arrival; winter tyres (75 D each) before the Road Check | Winter, tread 40% | Chains | Studded | Studded | Studded | Own grip, below |
| Fuel tank, use | 40 L, 0.8 L per km | 50 L, 1.1 L per km | 60 L diesel, 1.5 L per km | Village | None | None | 20 L, 1.5 L per km |
| Idle fuel | 0.1 L per real minute | 0.12 | 0.15 | | | | 0.05 |
| Cabin warm value (12.5) | 24 °C | 20 °C, 24 °C on high | 12 °C | 22 °C | | | Outdoors |
| Gets stuck in road snow (12.2) | Yes | Yes | No | No | Stays on plowed roads | No | No |

AI racers use the Kettu's numbers for their class: the stock, Modified or Open build at the best legal tune, on studded tyres (race studs in Open). The snowmobile does not use the tyre table. Its grip is packed snow 0.60, fresh snow 0.60, slush 0.40, ice 0.30 and dry asphalt 0.30, where it also scrapes and slows to 20 km/h.

Other vehicles' part types: the van and Tuisku use the Kettu's `battery_std`, `plugs`, `headlights`, `wipers`, `alternator` and consumables. Their own types are `van_heaterfan` (90 D, 4×8), `van_exhaust` (150 D, 4×12) and `van_wheel` (4×19, with the `wheel_steel` extra values). Tuisku's fan belt is the `belt` value of its `alternator`. Tuisku starts by the rules in section 7.3, with mixture and spark counted as 1 once it has glowed. The snowmobile's 10 parts are defined with its update.

## 15. Tuning table

| Area | Value | Start | Section |
|---|---|---|---|
| Parts | Parts, bolts, steps per bolt | 55, 200, 8 | 3, 5.6 |
| Money | All new, cheap path, battery | 6,490 D, 3,525 D, 120 D | 1, 3 |
| Bengt | Sells, buys | New × (0.35 + 0.35 × condition); new × 0.20 × condition | 3 |
| Tools | Seconds per bolt: wrench, socket set, ratchet, impact gun | 2.4, 1.4, 0.8, best hand tool ÷ 3 | 5.3 |
| Tools | Price: socket set, ratchet | 120 D, 150 D | 5.3 |
| Bolting | Shivering, Frostnip, Tired, wool mittens, torch, car lift | × 1.3, 1.6, 1.15, 1.1, 0.8, 0.7 | 5.3 |
| Bolts | Step loss: Loose, Snug | About 1 per km; 20% chance per km | 5.6 |
| Know-how | Fits for level 1, level 2 | 1, 3 | 5.4 |
| Lost and Found | Untouched time away from the farm | 30 real minutes | 5.7 |
| Engine heat | Te rise idling, driving | +0.5, +1.0 °C per real second | 7.1 |
| Battery | Cold factor; drain while cranking | 0.8 + 0.015 × Te; 2% per second | 7.2 |
| Cold start | Base catch chance | 0.45 per second | 7.3 |
| Weather | Catch chance: blizzard, mild, cold snap | × 0.6, 1.2, 0.7 | 7.6 |
| Block heater | Target, price | Air + 35 °C, 150 D | 7.5 |
| Engine | Power, torque, rev limit | 58 hp, 92 Nm, 6,200 rpm | 2, 8.2 |
| Fuel | Kettu per km, idling | 0.8 L, 0.1 L per real minute | 8.2 |
| Overheating | Warning, steam, damage, seize | 110, 115, 120, 130 °C | 8.3 |
| Wear | Pads, oil dirt, plugs, tread per 100 km | 25, 25, 15, 8% | 8.4 |
| Crashes | Light, medium, heavy from | 15, 25, 45 km/h | 9.1 |
| Crashes | Break-off upper limits | Lights 40, exhaust 50, bumpers 55, panels 60, wheels 70 km/h | 14.1 |
| Unstuck | Cooldown | 60 s | 9.2 |
| Repairs | Oskari | 40% of new price next morning, 60% while you wait | 9.4 |
| Road Check | Fee, re-check, sticker | 150 D, 30 D, 30 in-game days | 10 |
| Upgrades | Twin carbs, sport cam, header, rally suspension | 650, 700, 500, 1,400 D | 11.1 |
| Race gear | Helmet, harness, studded tyre | 250, 200, 150 D | 6.3, 11.1 |
| Grip | Summer on dry asphalt; studded on ice | 1.00; 0.40 | 12.1 |
| Road snow | Drag at levels 1, 2, 3 | 0.03, 0.08, 0.15 of weight | 12.2 |
| Stuck | Base, each pusher, each dug wheel, chains | 0.05, 0.15, 0.15, 0.20 per second | 12.2 |
| Towing | Rope length, snap speed | 18 studs, 40 km/h | 12.3 |
| Heater | Warm at; Kettu, van | Te 60 °C; 24 °C, 20 °C (24 °C on high) | 12.5 |
| Ice | Capacity; crack, break | 2 × cm² × ice strength; 2 s, then 3 s | 12.8 |
| Water | Carried electrical parts | -15% condition | 12.8 |

## 16. Proposed changes to the main plan

The change below was accepted on 20 December 2026. The main plan and file 04 now use 07:00.

| # | Change | Why |
|---|---|---|
| 1 | Parts orders and Bengt's lake recovery arrive at 07:00, not 06:00 (main plan 7.3, 7.5 and 7.11) | File 03 has built Oskari's hours, mail and Bengt's recovery around 07:00. This file says "the next morning" so it works either way |

Points the other files had to match. All of them were matched on 20 December 2026:

- File 02: the cabin rules, heater warm-up times and doze stop are in sections 12.5 and 12.7. File 02 can drop the word "Expected" in section 5.3.
- File 03: the ice uses one thickness per zone and file 02's ice strength (section 12.8). File 03's cold snap and mild thickness columns should become examples only.
- File 03: the garage heater's "cold-hands slowdown (20% slower below -10 °C)" exists in neither file 01 nor file 02. Bolting uses only file 02's low-bar penalties, so the heater's benefit is that the crew stays warm and never starts Shivering.
- File 03: Mirja's shop should also sell fan belts (20 D), because Tuisku needs one in Act 1.
- File 03: its session table splits Kettu parts as 2,690 D in Act 2 and 810 D in Act 3. This file's cheap path is 1,735 D in Act 2 (with the battery) and 1,790 D in Act 3. The total of about 3,500 D is the same.
- File 04: bolts have 8 steps; grip values need real gravity for the wheel load; lane cells never break; the ice timer resets after 1 s on safe ice; the anti-fling limit is top speed × 1.3. File 04's backpack list names fuses, which this file does not have.
