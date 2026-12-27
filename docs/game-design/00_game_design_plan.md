# Cold Start: game design plan

Version 1, 20 December 2026. All numbers are starting values to test in playtests and change. Your later decisions are in `Questions to decide.md`, in this folder. Where they differ from this plan, they win.

Cold Start is a co-op winter survival game for Roblox about rebuilding an old car by hand. You and up to three friends move into a free farm in a snowed-in northern village in 1995. The farm comes with a work van that barely starts and a 1978 Nordia Kettu in pieces in the barn. You keep warm and fed, earn money with winter jobs, buy and scavenge parts, and bolt the Kettu together until it runs. The long goal is to win the Frostvik Ice Cup, a race on the frozen lake.

The game keeps the core of My Summer Car and My Winter Car: a car you build yourself, in a small world where every trip costs time, fuel and warmth. It changes the parts that fail on Roblox. It is co-op, it runs on cheap phones, nobody ever loses their save, and there is no alcohol, smoking or gambling.

Winter and summer take turns on every server, one in-game week each. Files 00 to 05 describe the game in winter, and file 06 says what changes in summer.

## Files in this folder

| File | What it covers |
|---|---|
| 00_game_design_plan.md (this file) | Vision, big decisions, every system in short, multiplayer, controls, art, money, Roblox rules, roadmap, risks |
| 01_car_build_and_driving.md | The Kettu's full parts list, bolting, tools, fluids, cold starts, damage, the Road Check, tuning, driving on snow and ice, other vehicles |
| 02_survival_cold_and_health.md | Clock and weather, body warmth, hunger, thirst, energy, clothing, heating, knock-outs and revives, falling through ice |
| 03_world_npcs_jobs_economy.md | The map, places, people, jobs, prices, the money balance, races, quests and collectibles |
| 04_technical_plan_roblox.md | How to build it in Roblox: code structure, car physics, saving, streaming, input, security, performance, testing |
| 05_ai_team_workflow.md | How we build it: you as the boss and tester, Claude chats as coders and model makers, GitHub, phases and versions |
| 06_summer.md | How the year turns, and everything summer changes: light and weather, the open lake, mud, tyres, jobs, races, the winter list and the season test |

The research behind this plan is on your PC, in the `my roblox car` folder that also holds the `cold-start` repository: `reports/My Summer and Winter Car research.md` and the nine notes in `research_notes/My Summer and Winter Car research/`.

## 1. The big decisions

These choices shape everything else. Each one comes from the research. If you disagree with one, change it now, because changing it after building starts costs weeks.

| # | Decision | My pick | Other options | Why |
|---|---|---|---|---|
| 1 | Kind of game | Co-op sandbox: your farm, a village and a frozen lake, with the car as the long goal and dangerous trips across the ice | A road-trip run game like A Dusty Trip; a solo life sim like My Summer Car | Faithful solo My Summer Car copies on Roblox peak under 300 players. Road-trip games are huge but crowded, and Roblox's Discovery system pushes look-alikes down. A sandbox keeps what made MSC special and borrows the trip idea for the lake crossing |
| 2 | Season | Winter and summer from the start. The year turns on every server, one in-game week each (your choice, 21 December 2026). File 06 is the summer plan | Winter only, with summer as a big update later | Winter is still free on Roblox (the winter road-trip games peak under 2,000 players). Cold replaces the vices Roblox bans, and it is allowed for every age. You chose to have summer from the start as well |
| 3 | Players | 1 to 4 per farm (a crew). 8 players and 8 farms per server. Free private servers | Solo only; big servers of 25 to 50 | Discovery rewards playing with friends, and every road-trip hit uses crews of up to 4. Small servers where each player has a plot work on Roblox: Grow a Garden runs 4 players per server |
| 4 | Death | You get knocked out. Friends, or any other player, can revive you; if nobody does, you wake up at the health centre with a bill. You never lose your farm or your car | Permadeath by default, like MSC | Death and permadeath come up in 30% of MSC's negative reviews. A Hardcore mode with permadeath comes as an opt-in update after launch |
| 5 | Car depth | About 55 parts and about 200 bolts, with hints, and faster tools as you progress | MSC depth (about 284 fasteners and no hints); arcade (10 parts) | Only 36% of MSC players ever started the car's engine. Readable assembly sells (Car Mechanic Simulator), while bolt-level realism stays niche (Wrench peaked at 387 players) |
| 6 | Camera | First person, with third person one tap away. In cars, the driver's-seat view (your choice, 21 December 2026) | Third person by default; first person only | You chose first person. Many Roblox players expect third person, and it helps on small screens, so it stays one tap away |
| 7 | Combat | None. Winter is the enemy | Guns and monsters, like most road-trip games | It sets the game apart from every road-trip hit and keeps the content rating low |
| 8 | Content rating | Mild | Moderate; Restricted (18+) | Mild keeps every age tier open. Alcohol would need Restricted, which only age-verified adults can play (about 29% of age-checked players) |
| 9 | Look | Low-poly models with real photo textures, like My Summer Car, kept small for phones (your choice) | Stylised low poly with plain colours; realistic | Simple shapes run on 2 to 4 GB phones, and photo textures make the world feel real. Textures are the biggest memory cost, so they stay small (section 10) |
| 10 | Name | Cold Start (your choice, 21 December 2026) | Frostvik; Bolts and Blizzards; Snowbound Garage | It names the signature mechanic, starting a frozen engine, and the fresh-start story. On 21 December 2026 no Roblox experience used the name; a small indie game on PC, Switch and Android does |

## 2. The pitch

### In one sentence

Rebuild a frozen 1970s car bolt by bolt with your friends while a northern winter tries to stop you.

### What players should feel

- "I built this car with my own hands. It is ugly and orange and it is mine."
- "We got home through the blizzard because we packed the thermos and kept the van running."
- "Everything went wrong at once, and we got it on video."

### Who it is for

The main audience is Roblox players aged about 10 to 17 who like cars, building things and playing with friends. Most of them play on phones: 80% of Roblox players were on mobile in 2024, and about 60% of Android players have only 2 to 4 GB of memory.

The second audience is older players who know My Summer Car from YouTube and want to play something like it with friends. 29% of age-checked Roblox players are adults, and from June 2026 Roblox pays 42% more for qualifying spending by verified US adults, if the game counts as "novel".

### Platforms

Phones and tablets first, then PC, then console (Xbox and PlayStation). Every feature must work with touch.

### The hooks

1. The cold start. Starting a frozen engine is a small skill game: pull the choke, crank, and catch the engine before the battery dies. It is the first thing you do in the game, and you get better at it over time.
2. A car you build yourself. The Kettu starts as a shell in the barn. Every part you add shows on the car and changes how it drives and sounds.
3. The frozen lake. A marked ice road crosses Lake Valkea to Northpoint, where the best parts are. Leave the marked lane and the ice can crack under you.
4. Friends. Four people, one car, one farm: one drives, one holds the torch, one bolts and one complains.

The thumbnail is the fox-orange Kettu, the only warm colour in a blue and white world, stuck nose-down in a snowbank with four players pushing it.

### Games to learn from

| Game | What we take | What we avoid |
|---|---|---|
| My Summer Car and My Winter Car (PC) | A hand-built car, survival needs, a small world where every trip costs something, cold as a system that touches everything (MWC) | Permadeath by default, broken saves, no guidance, alcohol, gambling, hours of work before the first drive |
| A Dusty Trip and Dead Rails (Roblox) | Crews of up to 4, a goal to drive toward, revives, a new title tag at every update | Guns, monsters, selling power |
| A desrt [SANDBOX] (Roblox, 313.9 million visits) | Starting in a garage with a car in pieces | The desert |
| Mon Bazou (PC, 97% positive) | Reviewers call it "My Summer Car without the punishment": rewarding jobs, scrapyards, upgrades you bolt on yourself | |
| Grow a Garden (Roblox) | Small servers where each player has their own plot | |

## 3. Design pillars

Every feature must support at least one pillar. A feature that supports none gets cut.

1. Built by hand. Every part is an object you carry, fit and bolt. The car's look, sound and speed come from what you installed.
2. Winter fights back. Cold drains your body, freezes your engine, kills your battery and turns the roads to glass. Good planning beats it, and summer is the time to plan.
3. Better together. Everything works solo, and everything is faster, safer and funnier with a crew.
4. Failure is funny, never cruel. Crashes, ditches and frozen players are loud and easy to film. Nobody loses hours of work to a bug or to one mistake.
5. One minute to fun, weeks to master. You drive in the first minute. Tuning the car to win the Ice Cup takes weeks.

## 4. Story and setting

### The setting

Frostvik is a small, invented village in the far north of Europe in 1995. Swedish and Finnish names sit side by side, as they do on the real Finnish coast.

- Winter and summer take turns. It is always 1995, and nobody gets older.
- Lake Valkea is the big lake in the middle of the map, frozen all winter and open water in summer.
- Northpoint is an old radar station and an empty fishing harbour on the far shore. In winter you reach it across the ice, and in any season by a long forest road that storms often close.
- The old Nordia factory built the Kettu here until 1982. Its ruins are full of old parts, and almost every barn in Frostvik still has a Kettu in it.
- Period details: cassette tapes, a landline phone with an answering machine, a boxy TV with the weather report, paper maps and carburettors.

### The premise

The village is emptying, so the council gives away its abandoned farms. Their newspaper ad says:

> FREE FARM. Must take the car. Car does not run.

You answer it and arrive in a snowstorm in the farm's old work van. In the barn, a fox-orange 1978 Nordia Kettu sits on wooden blocks with its parts in boxes around it. On the wall is a note from Halvor Lind.

Halvor is 80. He built Kettus at the factory and won the Frostvik Ice Cup in one in 1979. Now he drinks coffee at Mirja's café every morning and leaves notes in every newcomer's barn telling them what to do next. His old rival, Greta Holm, beat him in 1980 and has run the Ice Cup ever since. She thinks the Kettu is junk.

### The goal

Rebuild the Kettu, make it road legal, and win the Ice Cup in it, as Halvor did in 1979.

### The story in four acts

| Act | Name | What you do | It ends when |
|---|---|---|---|
| 1 | Arrival | Start the van, heat the house, buy food, do your first jobs, get the tractor working | You have food, firewood, a working tractor and 500 daler saved (in a crew, everyone's cash counts) |
| 2 | The fox wakes | Build the engine on the stand, lift it into the car, connect fuel, cooling and wiring, add fluids | The Kettu's engine starts for the first time ("First spark") |
| 3 | Road legal | Finish the brakes, lights, body and tyres, then pass the Road Check | The Kettu gets its plate sticker |
| 4 | The Ice Cup | Win Greta's qualifying races, fit racing parts, beat Greta's team in the final | You win the Ice Cup. Halvor gives you his 1979 trophy and his old racing carburettor |

After the ending you keep playing: higher race classes, Northpoint, tuning, collectibles, and later Hardcore mode and new project cars.

### Tone

Warm, dry Nordic humour. The villagers are odd but kind. Things go wrong in funny ways: the van dies right in front of the police, or your friend falls through the ice still holding the new battery. There is no gore, no cruelty, no drinking and no smoking.

## 5. Core loops

### Moment to moment (seconds)

You do a task (bolt, drive, chop wood, fish) while your warmth and other needs tick down. You warm up, eat and drink, and keep going.

### One session (25 to 30 minutes, about one in-game day)

```
Morning:   warm up, eat, start the van (cold start)
Day:       drive to the village, buy food and parts, do 2 or 3 jobs
Afternoon: scrapyard run or a trip across the ice to Northpoint
Evening:   back at the farm, bolt parts onto the Kettu, sauna, sleep
Next time: the scrapyard restocks, an ordered part arrives, the Ice Cup weekend is coming
```

### Across many sessions

```
earn money -> buy or find parts -> install them -> the car gets better
     ^                                                      |
     |                                                      v
earn more, find better parts  <-  race and reach Northpoint
```

### Long term (weeks and months)

Race classes, tuning, collectibles, farm upgrades, Hardcore mode, new project cars and seasonal events.

### Time targets

Playing solo. A crew of 3 or 4 should be about twice as fast.

| Milestone | Target play time |
|---|---|
| First drive (the van) | Under 1 minute |
| First part bolted onto the Kettu | Under 5 minutes |
| First money from a job | Under 15 minutes |
| Engine runs ("First spark") | 3 to 4 hours |
| Road legal | 6 to 8 hours |
| Ready for the Ice Cup final | 10 to 12 hours |
| Everything (all classes and collectibles) | 40 hours or more |

For comparison, MSC's main story takes about 34 hours, and only 14% of its players ever passed the car inspection.

## 6. The first hour

Roblox counts players who leave in their first 60 seconds against a game, so the opening is scripted and fast. Wait until the player has fully loaded before it starts (Roblox's Player.Presence feature exists for this).

| Time | What happens | What it teaches |
|---|---|---|
| 0:00 | Loading screen: the newspaper ad, hand drawn | The premise |
| 0:05 | You sit in the van at the farm gate. Snow is falling. The radio reads out the temperature, such as "Minus 18 this morning in Frostvik." The engine is dead | The mood |
| 0:10 | Big prompts: PULL CHOKE, then HOLD TO START. The first cold start always works within three tries | The signature mechanic |
| 0:20 | The van roars and its heater fan whirrs. You drive up the farm track to the house, and the van slides a little on the ice | Driving, cold, heat |
| 0:45 | At the house, Halvor's note is on the door: "Light the stove and eat. There is bread in your bag. The Kettu is the orange car in the barn." | Notes guide you |
| 1:00 | You light the stove with one log, and warmth comes back fast indoors | Heat sources |
| 2:00 | You open the barn: the orange Kettu on blocks, parts in boxes. Note: "Eat some bread first. Then start with the wheels." | The long goal |
| 3:00 | You bolt on the four wheels in a guided Work mode lesson, then jack the car down off the blocks | Bolting |
| 5:00 | Note: "You need food and a battery. Mirja's shop, in the village." You drive there, and a moose crosses the road | Travel and hazards |
| 8:00 | At Mirja's you buy food, coffee and a battery. The job board offers the starter job: 6 village mailboxes or a firewood bundle | Shops and jobs |
| 10:00 to 20:00 | You do the first job. With friends, one drives and the others carry | Money and co-op |
| 20:00 | You drive home at dusk and fit the battery. The Kettu's dashboard lights glow in the dark barn | Visible progress |
| 25:00 | Sauna, food, sleep. Halvor's note for tomorrow: "Bengt's scrapyard gets new parts every morning." | A reason to return |

If you arrive at night, the northern lights are out. Nights in Frostvik are blue and moonlit, never black.

Friends who join a crew later get a 30-second version: a welcome message, the crew's current goal and the ping wheel.

## 7. Systems in short

### 7.1 Time and weather

- One in-game day lasts 25 real minutes. From 06:00 to 22:00 an in-game hour is 75 seconds. From 22:00 to 06:00 the clock runs twice as fast, so the night lasts only 5 minutes.
- Daylight runs from about 08:30 to 15:30, with long blue dawns and dusks around it. Nights are moonlit, with northern lights on clear nights.
- Each server has its own clock. An in-game week is 7 days, about 3 real hours.
- Each server also has its own calendar: a week of winter, a week of summer, and round again. The numbers in this section are winter's. Summer has light nights, thunderstorms and days of 15 to 24 °C (file 06).
- Weather types: clear and very cold, cloudy, snowfall, blizzard, and mild (wet snow near 0 °C). Days are usually -5 to -20 °C and nights -15 to -30 °C. Mild weather is warmer, about 0 °C by day and -6 °C at night. On one night in most in-game weeks, a cold snap drops it to -35 °C.
- Blizzards are events. Radio Frostvik warns about 2 minutes ahead, then the wind rises, visibility drops, snow drifts across the roads and the cold gets worse.
- Full detail: 02_survival_cold_and_health.md.

### 7.2 Survival

Four bars drain from full to empty.

| Bar | How fast it empties | How to refill it |
|---|---|---|
| Warmth | Outdoors at -15 °C: about 8 minutes in starter clothes, about 25 minutes in full winter gear | Heated rooms, a running car's heater, fire, sauna, hot drinks |
| Hunger | About 30 minutes | Food such as sausage, rye bread, pea soup and cinnamon buns |
| Thirst | About 20 minutes | Water, juice, coffee, tea or hot cocoa. Bottles left in the cold freeze |
| Energy | About 50 minutes | Sleep or a nap in a bed, on a sofa or in a car seat. Coffee gives a short boost |

- Low bars slow you down. Shivering makes bolting slower and hunger makes you walk slower. An empty warmth, hunger or thirst bar knocks you out. An empty energy bar only makes you doze off for 20 seconds where you are, with no bill, and a car you are driving rolls to a stop by itself.
- A knock-out (KO) puts you on the ground for 90 seconds. Any player can revive you by holding the help button for 4 seconds with the right item: a hot drink if you froze, any food if you fainted from hunger, any drink if you fainted from thirst. A player who revives someone from another crew earns 15 daler from the game, up to 3 times an hour. If nobody revives you, you wake up at the Frostvik Health Centre with half-full bars and a bill of 10% of your cash (at least 20 and at most 250 daler). Anything you carried stays where you fell, marked on your map.
- Falling through the ice soaks you. Wet, you lose warmth three times faster until you dry off at a heat source. You climb out at the edge, or a friend pulls you out with a rope.
- There is no permadeath in normal play. Hardcore mode, an update after launch, gives you a separate farm where a KO with nobody to revive you ends that farm for good. The ended farm stays hidden in the save for 30 days, so support can restore it if a bug caused the KO.
- Full detail: 02_survival_cold_and_health.md.

### 7.3 The project car: Nordia Kettu 1300 (1978)

- A small two-door saloon with rear-wheel drive and a 1.3 litre four-cylinder engine with one carburettor. Fox-orange by default. Stock top speed about 130 km/h; a full race build about 170 km/h on a dry road.
- About 55 parts and about 200 bolts. When you arrive, about half the parts are in the barn and some of those are broken. You get the rest new from Oskari's garage (in stock, or ordered for delivery at 07:00 the next in-game morning), used from Bengt's scrapyard, or free if you find them at the old factory and at Northpoint. An order still waits at your farm if you leave the server before it arrives.
- A new battery should cost about 120 daler, so a new player can buy one in their first session.
- Build order: the engine on the engine stand, then into the car with the hoist, then gearbox, driveshaft, fuel, cooling, wiring and fluids, then the first cold start. Body, brakes, lights and tyres finish the car.
- Fitting a part: carry it to the car and hold it near its spot until a ghost outline appears, tap to fit it, then tighten its bolts. Loose bolts cause leaks and rattles, and parts can fall off on the road.
- Work mode is how bolting works on a phone. You tap an area of the car (engine bay, a wheel, the interior) and the camera moves in close. Empty spots show as outlines, and each bolt shows as a ring that fills as you tighten it.
- Tools get faster as you progress: the adjustable wrench you start with, then a socket set, a ratchet, and an impact gun that needs a compressor.
- Know-how is what you have learned. The first time you fit a type of part, Halvor's notes walk you through it. After you have fitted it once, you see its bolt sizes and steps. After three times, one long press tightens all its bolts. Know-how belongs to the player, so it comes with you to a friend's farm.
- Fluids: engine oil (winter or summer grade), coolant (plain water freezes, splits the radiator and pops the engine's frost plug), brake fluid, petrol and washer fluid (winter mix). The battery loses power in the cold.
- The cold start uses choke, throttle and the starter. Cold oil, a weak battery, worn spark plugs or the wrong amount of choke make it harder, and too much choke floods the engine. A block heater, plugged in at the farm or at the posts in the village car park, makes winter mornings easy.
- Clues replace a manual: smoke colour (blue means oil, black means too much fuel, white means coolant), drips under the car, knocking sounds, warning lights, and Halvor's notebook with a "won't start" checklist.
- Parts wear with use and break in crashes. The workbench rebuilds worn parts with a kit, and Oskari repairs anything for money.
- The Road Check at Oskari's garage tests about 20 things, including lights, brakes, tyres, exhaust, steering and fuel mixture. Pass it and the car gets a plate sticker for 30 in-game days.
- Tuning starts once the car is road legal: twin carburettors, a sport camshaft, an exhaust header, rally suspension, studded tyres, a light bar, a roll cage, a racing seat and a harness. Simple sliders set fuel mixture, ignition timing, tyre pressure and final drive.
- Full detail: 01_car_build_and_driving.md.

### 7.4 Other vehicles

| Vehicle | Role | Available |
|---|---|---|
| The van (1987 Valko 1800) | Your first ride: 3 seats, a cargo bay and a weak heater. It runs from the start, but several parts are worn and can be fixed. Its Road Check sticker lasts for the first 30 in-game days | From the start |
| Tuisku the tractor | Snow blade and tow hitch. Clears the farm road, pulls cars out of ditches, pulls the firewood trailer. Needs a battery and a little work first | Act 1 |
| Kick-sled | A Nordic kick-sled: a chair on long metal runners that you push with one foot. Free, quick on ice, fun with a friend in the chair | From the start |
| Plow truck | The village's truck, borrowed for the snow-clearing job | Act 2 |
| Snowmobile | Found broken in the shed as a small repair project. Fast over the lake and risky on thin ice | Update after launch |
| Traffic | A few village cars, logging trucks and the bus run on players' devices to save server power. The village plow and the police car run on the server | From the start |

### 7.5 Winter driving

- Grip depends on the surface: dry asphalt, packed snow, fresh snow, slush and ice. Each wheel reads the terrain material under it, and our own tyre model sets the grip from tables in file 01. Roblox's built-in friction values (such as 0.02 for ice) don't apply, because our car code simulates the tyres itself.
- Tyres: summer (useless on ice), winter, studded (best on ice) and chains (best in deep snow, but slow). The season decides which ones are allowed on the road (file 06).
- Fresh snow builds up away from the plowed roads, and ditches catch cars. You get out with a shovel, by pushing with friends, with a tow rope or with Tuisku.
- The windscreen frosts over while the car stands outside. Scrape it, or wait for the heater to clear it.
- Headlights matter, because half of every day is dark.
- The Ice Road is a lane across Lake Valkea marked with spruce branches, the way real ice roads are marked. The ice is thick on the lane and thinner away from it, especially in mild weather, and heavy vehicles off the lane can break through. Bengt's recovery truck pulls a sunk car out at 07:00 the next in-game morning, for a fee, and the water damages its electrics.
- Optional driving help for phones: steering assist and an automatic gearbox.
- Full detail: 01_car_build_and_driving.md.

### 7.6 The farm

- Every farm has a house with a wood stove, a barn that is your garage, a shed, a wood-fired sauna, a woodlot and a power post outside for the block heater.
- The stove burns logs and warms the house in about one real minute. The barn stays cold until you buy the garage heater.
- Storage: shelves, a fridge (or the porch, where food freezes) and the car's boot.
- Nothing gets lost for good. A part that falls through the floor or gets left somewhere ends up in the Lost and Found crate by the barn door.
- Upgrades are the long-term money sinks: garage heater, workbench, car lift, compressor with impact gun, a better stove, a snow blower, sauna upgrades and insulation. After the story, money goes to farm decorations (50 to 500 D) and, in a later update, the parts of a second project car.
- Farm plots nobody is using look like snowed-in, abandoned farms until someone moves in. They stay locked, so nobody can strip a future crew's farm for scrap.
- Full detail: 03_world_npcs_jobs_economy.md.

### 7.7 The world

The map is about 8,000 by 6,000 studs (about 2.2 by 1.7 km). A road loop of about 20,000 studs (5.6 km) goes round Lake Valkea, and a full lap at 70 km/h takes about 5 minutes. Any farm is a 1.5 to 3 minute drive from the village. MSC's 13 km road loop would be too long here: one MSC review estimated that 80% of an eight-hour session went on driving between places.

| Place | What is there |
|---|---|
| Frostvik village | Mirja's shop and café, petrol pumps, Oskari's garage with the Road Check, the health centre, the post office, the church, Radio Frostvik, and the harbour where the Ice Road starts |
| 8 farms | One per player on the server, spread round the loop |
| Bengt's scrapyard | Used parts with new stock every real day, scrap buying, the recovery truck |
| Sawmill and woodlot | The firewood job |
| Lake Valkea | The ice race track, fishing huts and the Ice Road |
| Northpoint | The radar station and empty harbour on the far shore: rare parts, collectibles, the coldest place on the map |
| Old Nordia factory | Ruins with Kettu parts to find and a story to uncover |
| Frozen bog | A tempting shortcut that traps cars in deep snow |

### 7.8 People

| Name | Who they are | What they do in the game |
|---|---|---|
| Halvor Lind | 80 years old, built Kettus at the factory, won the Ice Cup in 1979 | Mentor. His notes are the tutorial and the main quest. Drinks coffee at Mirja's every morning |
| Mirja | Runs the shop and café | Food, drinks, clothing, petrol, basic supplies, the job board |
| Oskari | The village mechanic | New parts, work clothing, repairs, the Road Check |
| Bengt | Owns the scrapyard | Used parts, buys scrap, pulls sunk cars out of the lake |
| Greta Holm | Won the Ice Cup in 1980 and has run it ever since | Races, racing parts, the rivalry |
| Constable Nyberg | The village police officer | Spot checks on the roads. He gives fines, never jail |
| Mrs Aho | Old neighbour | Errands: shopping, shovelling her roof, firewood. Pays in daler and cinnamon buns |
| Eino | Ice fisherman | Teaches ice fishing, buys fish, and sells smoked fish, the trapper hat and ice safety gear |
| Pekka | Drives the village plow | The snow-clearing job |
| DJ Frosty | Host on Radio Frostvik | Weather warnings, job news, jokes, music |

Villagers talk in a short, Nordic-sounding mumble with subtitles. It is funny, cheap to make and needs no voice translation.

### 7.9 Jobs and money

The money is the daler (D), the Scandinavian form of the old coin name thaler that the English word "dollar" also comes from.

| Job | How it works | Pay (solo) | Time |
|---|---|---|---|
| Starter job | Every new player's first job, at any hour: 6 village mailboxes, or 1 firewood bundle to the health centre | 80 D | About 3 min |
| Firewood | Cut logs at the woodlot, split them, deliver bundles to village houses | About 150 to 250 D an order | 6 to 10 min |
| Snow clearing | Clear driveways with Tuisku's blade, later whole roads with the plow truck | About 100 to 200 D a route | 6 to 8 min |
| Morning mail | Deliver post and newspapers between 04:00 and 10:00 | About 120 D, plus 30 D on time | 4 to 6 min |
| Towing and rescue | Pull stuck village cars, and other players, out of ditches | About 80 to 150 D a tow | 3 to 5 min |
| Ice fishing | Drill a hole, fish, sell the catch to Eino or Mirja | About 50 to 150 D a trip | About 10 min, relaxed |
| Scrap | Collect scrap at derelict farms, roadside wrecks, the factory and Northpoint, and sell it to Bengt | By weight | Any time |
| Mrs Aho's errands | Shopping, shovelling, firewood | About 60 to 120 D plus food | 3 to 6 min |
| Races | Ice track races, and the Ice Cup | Entry fees; prizes up to 2,500 D | 3 to 5 min |
| Fixing neighbours' cars (update) | Find the fault in a villager's car and fix it | About 200 to 400 D | About 10 min |

The table shows the winter jobs. In summer, snow clearing becomes grass cutting, ice fishing becomes lake fishing and Mrs Aho's roof becomes her garden, all at the same pay (file 06).

When friends do a job together, each extra helper adds 50% to the total pay, split equally. Crew jobs finish faster, so each player earns about the same per minute as solo, with more fun.

Money targets:

- You start with 300 D.
- A focused 25-minute session earns about 700 to 1,000 D solo.
- Food and petrol cost about 50 to 80 D per in-game day.
- If you can't pay a tow, a lake recovery or a fine, the rest goes on your slate, at most 500 D, and half of each job's pay clears it. Cash never goes below zero, and health centre bills never go on the slate.
- All of the Kettu's missing and broken parts cost about 6,500 D new, or about 3,500 D using scrapyard parts and finds.
- After the car runs, money goes to tools, farm upgrades, tuning, racing, repairs and paint.
- Daler is never sold for Robux at launch.
- Full detail: 03_world_npcs_jobs_economy.md.

### 7.10 Races and the Ice Cup

- Greta runs races on the ice track on Lake Valkea. You can start a race from her hut any time in daylight, and AI drivers fill the grid so a race always has 6 cars. Other players on the server can join it.
- Classes: Stock (road-legal cars as built), Modified (bolt-on upgrades) and Open (anything goes).
- Every race needs a road-legal car and a helmet. Modified and Open races also need Greta's licence card and a harness. The story's Ice Cup final uses Modified rules with studded tyres.
- The story's Ice Cup final is a race you start from Greta's hut once you have qualified. In winter it never waits for a schedule. In summer it waits for the ice, at most about 3 real hours. On top of that, every in-game weekend the server holds a cup weekend for all players with bigger prizes: the Ice Cup in winter, the Gravel Cup in summer.
- In summer the same races run on a gravel track on land near Greta's hut, from 08:30 to 19:30 (file 06).
- Winning the final in a Kettu ends Act 4.
- Full detail: 03_world_npcs_jobs_economy.md for the events and 01_car_build_and_driving.md for the cars and parts.

### 7.11 Goals, collectibles and badges

- Halvor's notes give the main quest. Side quests come from Mrs Aho, Eino, Greta and the radio.
- Collectibles: 20 of Halvor's lost cassette tapes hidden around the map. Each tape is a short funny story from 1979 and a clue to a hidden part.
- Badges such as "First spark", "Road legal", "Ice Cup champion", "Through the ice", "Moose magnet", "Frozen solid" and "Long haul" (1,000 km in a Kettu).
- Leaderboards: ice track lap times on Roblox's built-in friends and global board (a game can show only one), and boards on the wall of Greta's hut for other records, such as the longest trip without a breakdown.
- Reasons to come back each day: the scrapyard restocks every real day, ordered parts arrive at 07:00 the next in-game morning, and a cup weekend comes round every in-game week.

## 8. Multiplayer

### Servers and farms

- A public server has 8 players and 8 farm plots. Everyone who joins gets a free plot and their saved farm loads onto it. Players who join a friend can join that friend's crew instead.
- A crew is up to 4 players on one farm. The farm, its cars and everything on it belong to the farm's owner and save to the owner's data.
- Crew members keep their own money, know-how, clothing, badges and stats wherever they play. Parts they buy while on a friend's farm are delivered there and belong to the owner.
- When the owner leaves, their farm saves at once, so they can join another server straight away. The farm stays for 2 more minutes, read-only, so the crew can get out of the cars. Then it unloads, and each crew member is offered a farm of their own on a free plot.
- Private servers are free, so friend groups can play alone together. Discovery counts joins, invites and private servers as playing with friends on purpose.
- Use Roblox's Party API so a party that joins together lands on the same server and the same farm.

### Permissions

| Who | What they can do by default |
|---|---|
| The farm's owner | Everything |
| Crew members | Drive, fit parts, tighten bolts, use the house and storage. Loosening bolts, removing parts from the Kettu and selling things need the owner's OK, which is a switch in the crew menu |
| Other players | Visit, wave, help push or tow, revive you, and warm up in your house and sauna unless you turn off "Visitors welcome". They cannot pick up your items, open your storage or drive your cars |

### Other crews and griefing

- Cars from different crews collide, but damage caused by another crew's car is cut to a quarter. A player who keeps ramming other players turns into a ghost with no collisions for 2 minutes.
- Other crews cannot pick up your things. Items you leave away from your farm go back to your Lost and Found crate when you leave the server.
- Helping other crews pays: towing someone out of a ditch earns a tow fee, and reviving a knocked-out player earns 15 D. The game pays these, not the player you helped.

### Talking without chat

Roblox now requires an age check before a player can chat and only lets players chat with similar ages, so many players on a server cannot text each other. Everything important must work without chat:

- A ping wheel: "Here", "Help", "Part needed", "Get in" and "Danger".
- Quick-chat lines such as "I'm freezing!", "Hold on!", "Nice!" and "Bring the tow rope".
- Crew cards on screen show each friend's warmth and whether they are knocked out.
- Spatial voice chat works for players who have it.

## 9. Controls, camera and UI

### Controls

| Action | Phone | PC | Gamepad |
|---|---|---|---|
| Move | Left thumbstick | WASD | Left stick |
| Interact or grab | Tap the object or the button | E or click | X / Square |
| Throttle and brake | On-screen pedals on the right | W and S | Right and left triggers |
| Steer | On-screen buttons or tilt (option) | A and D | Left stick |
| Handbrake | Button | Space | B / Circle |
| Work mode | Tap an area's wrench marker | Look at it, press E | Look at it, press X / Square |
| Tighten or loosen a bolt | Hold the bolt ring | Hold the mouse button or scroll | Hold the right or left trigger |
| Cold start | Choke slider, then hold the start button | C for choke, hold F to crank | D-pad for choke, hold A / Cross |
| Ping wheel | Button | T or middle mouse | D-pad right |

All input goes through Roblox's Input Action System, with separate sets of controls for walking, driving, Work mode and menus. Test touch driving early: in June 2026 a developer reported that mapping four on-screen driving buttons to one input in this system was not possible yet.

### Camera

First person by default, with third person one tap away. In cars, the driver's-seat view by default, with the chase and bonnet cameras as options. In Work mode, a close camera orbits the part of the car you tapped.

### What is on screen

- Small bars for warmth, hunger, thirst and energy in the top left corner. They grow and pulse when low.
- You see the cold before you read a number: frost creeps in from the edges of the screen, your breath clouds and your character shivers.
- In a car: speed, revs, fuel, engine temperature and warning lights, shown on the vehicle's own dashboard.
- Your money shows only when it changes, and in menus.
- A paper map opens full screen and shows where you are. A small corner map is an option, off by default. Players clearly want one: the Minimap mod for My Summer Car has 487,030 downloads.
- Halvor's notebook shows the current goal, the next step, the "won't start" checklist and the tapes you have found.

### Accessibility

Text size option, icons that use shapes as well as colours, a hold-or-toggle choice for every hold action, a camera shake switch, and subtitles on by default.

## 10. Art and audio

### Look

Low-poly models with real photo textures, the look players know from My Summer Car. You chose it on 20 December 2026. Simple shapes keep phones fast, and photo textures make them feel real.

- Textures come only from sources we have the rights to: our own photos, free CC0 libraries such as Poly Haven and ambientCG, and AI-made images. Never from Google Images, other games or My Summer Car.
- Textures stay small: 512 by 512 pixels for big surfaces and 256 by 256 for small ones, packed into shared texture sheets, with one colour map on most models. Phase 0 measures their memory on the cheap test phone.
- Every model is our own, built in Blender by script (file 05). The Kettu's shape comes from several real 1970s cars mixed together, never from the Satsuma.
- Blues and whites outside; warm orange inside houses, in headlights and on the Kettu. Warm colour always means safety. In summer the outside is green and pale gold, and orange keeps its meaning.
- 1990s details: wood panelling, cassette players, boxy TVs, push-button phones, tiled stoves, hand-painted shop signs.
- Invented brands only: Nordia for cars, Valko for vans, Mirja's own label for food. No real car brands.
- Snow effects: footprints and tyre tracks that fade, banks of snow along plowed roads, ice that shows cracks.

### Sound

- The engine sound comes from the car's real state. A missing silencer is loud, worn bearings knock, and a cold engine runs rough until it warms up.
- Crunchy footsteps, wind that rises with the weather, and ice that groans and cracks under heavy cars.
- Radio Frostvik plays original or properly licensed music only, plus DJ Frosty's weather reports and jokes. Halvor's tapes play on any cassette player.
- Use Roblox's new Audio API (AudioPlayer, AudioEmitter, AudioListener) for engine and radio sound.

## 11. Making money

### Rules

1. Never sell car parts, car performance or daler at launch. Building the car is the game, and buying it would end the game early.
2. Sell comfort, style and social items. Players who don't pay must never feel weaker.
3. Keep most prices between 25 and 299 Robux.
4. No paid random items. If any come later, show the odds in percent before purchase, check PolicyService, and offer a non-random option.

### What to sell

| Item | Type | Robux | What it does |
|---|---|---|---|
| Big Backpack | Game pass | 99 | 4 more backpack slots |
| Paint and Sticker Shop | Game pass | 149 | Any paint colour, stripes, stickers, custom plate text (filtered) |
| Radio Mixtapes | Game pass | 99 | Extra music for car and house radios |
| Farm Dog | Game pass | 249 | A dog that follows you, barks when your warmth gets low, and sniffs out lost items and tapes |
| Big Garage | Game pass | 199 | More storage, and a second car bay for future project cars |
| Starter Pack | One-time pass | 149 | An orange winter jacket (the same warmth as the shop's 150 D winter jacket), a socket set and 2 free tow calls |
| Tow Truck | Product | 29 | Bengt arrives in about a minute and tows your car and crew to your farm or Oskari's. Without Robux, the same tow costs 150 D in the game |
| Quick Revive | Product | 25 | Get up where you fell, with the bar that ran out refilled to half. Not in Hardcore |
| Cosmetics | Product | 25 to 149 | Wheels, horns, fuzzy dice, seat covers, jacket colours |
| Support the developer | Product | 25 to 1,000 | A thank-you badge |
| Private server | Free | 0 | Play with friends only |

Rewarded video ads, if the game qualifies: watch an ad for a free tow or 10 minutes of 10% higher job pay. Roblox does not allow ads to give random items.

For comparison, A Dusty Trip sells 39 passes, including weapons and vehicles at up to 699 Robux, and has drawn pay-to-win complaints. Dead Rails sells only 4 passes and earns from revives (45 Robux to revive yourself). Mechanic Legends sells tools, such as a diagnostic tool for 99 Robux.

## 12. Roblox rules, safety and originality

- No alcohol, drinking, smoking, drugs or gambling of any kind: no slot machines, card games for money or lotteries. Peril stays mild: crashes and knock-outs, no blood. Fill in the content maturity questionnaire honestly. The target label is Mild, which keeps the game open to every age tier.
- Roblox's Kids and Select catalogues need an evaluation (100 unique plays from engaged players within 60 days, plus a safety review). Plan for that after launch.
- Every name, car, character, place, map, piece of music, 3D model and badge is our own. Badges must not reuse My Summer Car's achievement names, such as "It runs!", "Welcome to Finland" or "1000 km". Never use My Summer Car, My Winter Car, Satsuma, Corris Rivett, Teimo, Fleetari, Toivo, Peräjärvi, kilju or Amistech's music, and keep those words out of the title, description and tags. Game rules and systems are free to reuse; names and looks are not.
- Anything players type that others see (plate text, the dog's name, crew names) goes through TextService filtering.
- Save data keys use the player's UserId, so Roblox's right-to-be-forgotten deletions work automatically.
- Before the first model upload, switch on Roblox's asset privacy setting, so other games can't use our models.

## 13. Technical plan in short

- The server owns every important fact: money, part records, bolt states, items and farm saves. Clients only ask, and the server checks distance, ownership, tools and cooldowns before it says yes.
- A part is data first and a 3D object second. MSC's own part database works this way, and it is what makes wear, the Road Check and saving simple.
- A few central loops update needs, weather, engines and jobs, instead of thousands of small scripts. My Winter Car has about 2,000 visual-script state machines, about 1,900 of them updating every frame, which is why it stutters.
- Car physics: in week 2 of pre-production, test two options on a cheap Android phone and pick one. Option A is Server Authority, Roblox's 2026 mode where the server runs the game and clients predict ahead; its vehicle example is Roblox's official Racing template, but it relies on Next Generation Replication, which is still in beta. Option B gives the driver's device control of the car's physics and checks the results on the server. File 04 recommends option B, built so the game can still switch to A, with our own simple chassis: each wheel is an invisible ray with a spring, which is cheap on phones and gives full control over winter grip.
- Saving: one data key per player (by UserId) holding their profile and farm, session locking with the free ProfileStore module, autosave every minute plus on leaving and on server shutdown, versioned saves that upgrade themselves, and no save wipes ever.
- Streaming on with PauseOutsideLoadedArea. Farms load and unload with their owners. SLIM models stand in for distant scenery, and traffic runs on players' devices. Pekka's plow, Constable Nyberg's police car and the moose run on the server, because they clear road snow, give fines and count for badges.
- Budgets: on a 2 to 4 GB Android phone, a steady 30 frames a second with under 600 draw calls and 500,000 triangles in view. On mid phones and PC, 60 frames a second with under 1,000 draw calls and 1 million triangles.
- ConfigService for changing prices and drain rates live without a restart, and AnalyticsService for funnels and the money flow.
- Code starts from your own roblox-game-template: Rojo, pesde, Jest specs, Selene, StyLua, and CI that tests every pull request and publishes each merge to a staging copy of the game (file 05).
- Full detail: 04_technical_plan_roblox.md.

## 14. Measuring success

Track these with AnalyticsService from the first playtest:

- First-hour funnel: joined, van started, reached the farm, stove lit, barn opened, wheels on, first drive to the village, first purchase, first job done.
- Build funnel: engine assembled, engine in the car, "First spark", first drive in the Kettu, Road Check passed, first race, Ice Cup won.
- Money: every source and sink of daler, by type.
- KOs: what caused them and where.
- Crew size per session, and device type.
- The season, from the first playtest on: how many players ever reach summer, and what they do in it.

Targets for the soft launch. These are starting goals, to adjust once real data arrives:

| Measure | Target |
|---|---|
| Players who leave in the first 60 seconds | Under 20% |
| Day 1 retention | 25% or more |
| Day 7 retention | 8% or more |
| Average session | 20 minutes or more |
| Players with 4 or more hours who have reached "First spark" | 60% or more (in MSC, 36% of all players ever started the car) |
| Like ratio | 85% or more (faithful MSC copies on Roblox get 65 to 72%) |

## 15. Roadmap

The team is you and a group of Claude chats (file 05). You decide, test and merge. Two or three Claude chats write the code at once, one builds the models in Blender, and one checks all finished work. The speed limit is how fast you can play and judge each piece, not how fast the code is written.

| Phase | Length | Goal | Done when |
|---|---|---|---|
| 0. Pre-production | 2 weeks | Answer the risky questions | A test place where a car drives well on snow and ice on a cheap Android phone, one part can be fitted and bolted with touch, the cold start feels good, Server Authority or driver ownership has been chosen, a saved 55-part car loads back exactly, and a test map turns from winter to summer and back for 8 players (file 06, section 13; its phone list waits for a real phone) |
| 1. Vertical slice | 6 weeks | The first 30 minutes, polished | Farm, van, village shop, one job, warmth and hunger, 12 Kettu parts (the 4 wheels, battery, driver's seat, pistons, oil pump, oil pan, camshaft, head gasket and cylinder head), saving, crews of 2 to 4. 10 to 20 outside testers have played it |
| 2. Alpha | 8 weeks, plus summer | The whole Kettu and the core loop | All parts, all launch jobs, the scrapyard, weather and blizzards, traffic, police, KO and revive, the Road Check, crews and permissions, Halvor's notes for Acts 1 to 3. Then summer: the turn of the year, its look, weather, mud, tyres, swimming, the rowboat and the summer jobs (file 06, section 14) |
| 3. Beta and soft launch | 4 to 6 weeks, plus summer | Ready for real players | Races and the Ice Cup, the gravel track and the Gravel Cup, the Ice Road and Northpoint, car dirt and washing, paid items, analytics, phone performance, tutorial polish, a small ad test to measure retention |
| 4. Launch | | Public release | Released with the [EARLY ACCESS] tag in the title |
| 5. Live updates | Every 2 to 3 weeks | Keep players coming back | See the update plan below |

That was about 5 to 6 months to launch for a game with winter only. Summer makes phases 2 and 3 longer, and the season test in phase 0 shows by how much.

### What goes in when

| For launch | Next updates | Only if the numbers are good |
|---|---|---|
| The Frostvik map, 8 farms, the Kettu, the van, Tuisku, the kick-sled, 6 jobs plus Mrs Aho's errands, the Ice Road and Northpoint, races and the Ice Cup, crews, KO and revive, free private servers, and summer, with the year turning on every server (file 06) | Hardcore mode, the snowmobile, fixing neighbours' cars, a second project car, seasonal events, more Northpoint | Expedition mode (a long road trip north in its own place, in your own car), trading between players |

### The first 12 weeks after launch

| Week | Title tag | What's new |
|---|---|---|
| 0 | [EARLY ACCESS] | Launch |
| 2 | [HARDCORE] | Hardcore farms with permadeath and a leaderboard for days survived |
| 4 | [SNOWMOBILE] | Snowmobile repair project and a fishing contest, on the ice or on the open lake |
| 6 | [NORTHPOINT] | More of Northpoint: the radar station's story and new rare parts |
| 8 | [MECHANIC] | Fixing neighbours' cars and diagnostic tools |
| 10 | [SEASON] | An event that fits the real calendar, such as Christmas lights or New Year fireworks. It shows on servers in both seasons |
| 12 | [EXPEDITION] or [NEW CAR] | Whichever the data supports |

A Dusty Trip has stayed popular for almost three years by adding a new tag such as [HARDCORE] or [XMAS] to its title at every update. Roblox mechanic games that stopped updating lost 40 to 60% of their players within a month.

## 16. Risks

| Risk | Why it matters | What we do |
|---|---|---|
| Seen as another A Dusty Trip copy | Discovery pushes look-alikes down | Lead every thumbnail and the first minute with what is ours: the cold start, the orange Kettu, the frozen lake. No desert, no guns |
| Car physics bugs such as flying cars or stuck parts | Physics comes up in 10 to 12% of MSC's negative reviews | A simple, tested chassis; installed parts become one welded body; limits on forces; an Unstuck button with a cooldown |
| Lost saves | MSC players hated updates that broke their saves | Session locks, versioned saves that upgrade themselves, a rollback tool, never a wipe |
| Phones can't run it | Most players use 2 to 4 GB Android phones | Performance budgets from day one, and a test on a real cheap phone every week |
| Photo textures use too much memory | Textures are the biggest memory cost on a phone | Small textures in shared sheets, budgets checked by script, and a memory test on the cheap phone in Phase 0 |
| The turn of the year is too heavy for cheap phones | The whole map changes behind a 3-second fade | The season test. It has to pass on a real phone before summer is built, with a longer loading screen as the first way out (file 06, section 13) |
| One tester for many coders | You play and judge every piece, so finished work can pile up | At most 3 coder chats at once, the main chat plays the pieces together before you do, and outside testers from Phase 1 |
| Too complicated for kids | MSC has no tutorial, and 12% of its negative reviews say you need guides | Halvor's notes, know-how, Work mode outlines, the "won't start" checklist |
| Scope too big | The car alone is a lot of work | Ship the launch list only; everything else waits for player data |
| Griefing | Public servers mix strangers | Permissions, reduced damage between crews, ghost mode for rammers |
| Copyright claims | Copying MSC's names, models or textures could get the game taken down, and our look is close to MSC's on purpose | Original names, cars, map and music; our own models and textures, with the Kettu drawn from several real cars and never from the Satsuma; no mention of MSC in the game's description or tags |
| Players run out of things to do | Roblox hits fade fast without updates | An update every 2 to 3 weeks; races and collectibles after the ending |

## 17. Questions for you

You answered these on 21 December 2026. The answers are in `Questions to decide.md`.

1. Is Cold Start a good name, or do you want another one?
2. Winter only for now, or do you want summer in the game from the start?
3. How many hours a week can you play and test? That sets the pace more than anything else (file 05).
4. Do you want Hardcore mode at launch instead of two weeks after?
5. Is 8 players per server right, or do you want bigger, busier servers?

## 18. Names used in this plan

| Name | Meaning |
|---|---|
| Cold Start | The game's name |
| Frostvik | The village and the land around it |
| Lake Valkea | The big lake, frozen in winter (valkea is an old Finnish word for white) |
| Northpoint | The old radar station and harbour across the lake |
| Nordia Kettu 1300 | The project car (kettu is Finnish for fox) |
| Valko 1800 | The starter van |
| Tuisku | The farm tractor (tuisku is Finnish for drifting snow) |
| Daler (D) | The money |
| Crew | Up to 4 players sharing one farm |
| Work mode | The close-up camera for fitting and bolting parts |
| Know-how | What a player has learned about each type of part |
| KO | Knocked out: one of your bars ran out and you fell down |
| Road Check | The car inspection at Oskari's garage |
| Ice Road | The marked lane across the frozen lake |
| Ice Cup | The big race on the frozen lake |
| Gravel Cup | The weekend cup of summer, on the gravel track |

## 19. Research sources

These are on your PC, in the `my roblox car` folder, outside the repository.

- The summary report: `reports/My Summer and Winter Car research.md`
- The nine detailed notes: `research_notes/My Summer and Winter Car research/`, especially 09 for Roblox numbers, engine features and rules.
