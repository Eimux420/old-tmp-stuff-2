# Cold Start: survival, cold and health

Version 1, 20 December 2026. This file gives the full detail behind sections 7.1 and 7.2 of the main plan (00_game_design_plan.md). Every number is a starting value for playtests. Section 14 collects them.

This file gives the winter rules. Summer's light, weather and storms are in file 06, section 3, and what summer does to the body is in section 5 there.

Words used here: a bar is one of the four needs (warmth, hunger, thirst, energy), from 0% (empty) to 100% (full). KO means knocked out: a bar reached 0% and you fell down. A buff is a short status effect that helps you. A stud is the Roblox unit of length, about 28 cm. The survival loop runs on the server once per second.

## 1. Goals

1. Survival interrupts and shapes the car build, but never buries it. In a 25-minute session, survival stops take 3 to 5 minutes in total.
2. Every bar warns in three ways (screen, sound and the character's body) before it empties. In normal play, nothing knocks out a dry player with a full bar in under 3 minutes. Only ice water is faster.
3. A KO costs a little money and a few minutes, never the farm, the car, clothing or know-how.
4. A day lasts 25 minutes, and Roblox's Discovery counts at most 60 minutes of play per player per day. So hunger, thirst and warmth turn over inside one session, and a player who plays for an hour sleeps once.
5. Phones first: every survival action takes one or two taps, and every warning works without reading chat.
6. Cheap to run: one server loop updates 8 players once per second with table lookups and a few multiplications.

| Survival stop in a 25-minute session | How often | Time each |
|---|---|---|
| Eat | 2 or 3 times | 2 s |
| Drink | 3 to 5 times | 2 s |
| Warm up at a stove, heater or fire | 1 to 3 times | 30 to 90 s |
| Light or fill the stove | 1 or 2 times | 3 s |
| Buy food | Once | 30 s |
| Sleep or nap | 0 or 1 times | 30 to 75 s |

Lessons from the research: My Summer Car's bars are slow (thirst reaches the red after about 41 real minutes) but end the game with no further warning, and punishing or random game overs come up in about 30% of its negative reviews. My Winter Car's best idea is one air temperature that drives body heat, sleep, batteries, pipes and jobs. It launched with harsh weather and slow heating, and within a month it added a weather forecast and better insulation. Cold Start keeps the single temperature, makes the bars faster but forgiving, and warns before every storm.

## 2. Clock and daylight

### 2.1 The server clock

| Part of the day | In-game time | One in-game hour | Real time |
|---|---|---|---|
| Day clock | 06:00 to 22:00 | 75 s | 20 min |
| Night clock | 22:00 to 06:00 | 37.5 s | 5 min |
| Whole day | | | 25 min |
| Week of 7 days | | | 2 h 55 min |

- Each server has one clock, owned by the server. It sends the time and speed only when they change and when a player joins, and clients work out the time in between. The fast night runs for everyone on the server at once.
- Bars drain by real time, so the fast night only makes the coldest hours pass sooner. Temperature, light, shop hours and people's timetables follow in-game time.
- Sleep skips the night only when everybody on the server is in bed, because 8 players share the clock (4.5). It also restores energy.
- A new server starts at 07:30 on day 1, a Monday of winter, with Snowfall. A private server goes on where it stopped (file 06, section 2.7). In the first-hour script (main plan, section 6) the falling snow is a local effect for the new player, and the radio reads out the real server temperature.

### 2.2 Light through the day

| Phase | In-game time | Real length | Light level | Look |
|---|---|---|---|---|
| Night | 17:00 to 07:00 | 12 min 30 s | 30% | Blue moonlight, glowing snow, warm orange windows and lamps |
| Blue dawn | 07:00 to 08:30 | 1 min 53 s | 30% rising to 80% | Deep blue, then pink at the horizon |
| Day | 08:30 to 15:30 | 8 min 45 s | 80 to 100%, highest at 12:00 | Low sun just above the trees, long shadows |
| Blue dusk | 15:30 to 17:00 | 1 min 53 s | 80% falling to 30% | Pink turning blue. Street lamps on until 08:30 |

- Light level is a target that file 04 turns into Lighting settings. 100% is a clear noon.
- Weather dims daylight: Clear 100%, Cloudy 75%, Mild 70%, Snowfall 65%, Blizzard 45%. The night floor is 30% (25% under cloud, 22% in a blizzard), so nights are never black.
- Half of every day is dark, on purpose. The evening (about 6 real minutes) is when the crew works in the lit barn.

### 2.3 Northern lights

They show from 19:00 to 05:00, about 8 real minutes, on 70% of Clear nights, 15% of Cloudy nights and every cold-snap night, so beautiful means dangerous. A new player whose first session starts at night sees them as a local effect, whatever the weather (main plan, section 6). DJ Frosty announces them. Badge "Under the lights": stand on Lake Valkea while they show.

## 3. Weather

### 3.1 Weather types

| Weather | How often | Coldest (05:00) | Warmest (13:00) | Wind | Visibility |
|---|---|---|---|---|---|
| Clear and very cold | 20% | -28 °C | -17 °C | 0 to 2 m/s | 2,000 studs |
| Cloudy | 28% | -17 °C | -9 °C | 3 to 6 m/s | 1,200 studs |
| Snowfall | 39% | -15 °C | -7 °C | 4 to 7 m/s | 500 studs |
| Blizzard (event): whiteout, roaring wind | 1 every 4 in-game days, about 4% of the time | -22 °C | -14 °C | 14 to 20 m/s, gusts to 24 | 80 to 150 studs |
| Mild: wet snow, mist, slush | 9% | -6 °C | 0 °C | 2 to 4 m/s | 700 studs |
| Cold snap (event): still air, huge breath clouds | 1 night in most weeks | -35 °C | -27 °C | 0 to 1 m/s | 2,500 studs |

- Each day gets a random offset of -3 to +3 °C. Results stay inside the main plan's ranges (days -5 to -20 °C, nights -15 to -30 °C), except in mild weather and cold snaps.
- Wind is in metres per second (1 m/s is 3.6 km/h). Gusts change it by up to 30%.
- Road poles and the Ice Road's spruce markers glow and stay visible to 150 studs, so players can follow roads in a whiteout.

Temperature through the day = coldest + (warmest - coldest) × F, with a straight line between these hours:

| Hour | 00 | 03 | 05 | 07 | 09 | 11 | 13 | 15 | 17 | 19 | 21 |
|---|---|---|---|---|---|---|---|---|---|---|---|
| F | 0.15 | 0.05 | 0 | 0.1 | 0.4 | 0.8 | 1 | 0.85 | 0.55 | 0.35 | 0.25 |

When the weather changes, temperature, wind, light and visibility blend to the new values over 60 real seconds.

### 3.2 How often it changes

The server picks the weather for four slots a day: morning 06:00 to 11:00 (6 min 15 s), midday 11:00 to 16:00 (6 min 15 s), evening 16:00 to 22:00 (7 min 30 s) and night 22:00 to 06:00 (5 min). A slot can keep the same weather, so it really changes 2 or 3 times a day. Chance of the next slot's weather, in percent:

| Now, then next | Clear and very cold | Cloudy | Snowfall | Blizzard | Mild |
|---|---|---|---|---|---|
| Clear and very cold | 45 | 35 | 15 | 0 | 5 |
| Cloudy | 25 | 28 | 30 | 10 | 7 |
| Snowfall | 10 | 28 | 32 | 20 | 10 |
| Blizzard | 10 | 20 | 70 | 0 | 0 |
| Mild | 5 | 35 | 25 | 0 | 35 |

- At most one blizzard per in-game day, at least 30 real minutes between blizzards, and none on a Sunday or on the last day of winter (file 06, section 2.1). A blizzard that breaks a limit becomes Snowfall. That gives about one blizzard every 4 in-game days (about 1 h 40 min of real time), so an hour of play meets one about half the time.
- The server always knows the next slot's weather, so that part of the forecast is always right.

### 3.3 Weather events

| Blizzard step | When | What happens |
|---|---|---|
| Hint | The radio report before | DJ Frosty: "Storm likely this evening." |
| Warning | 2 real minutes before | Radio chime and a storm banner with a countdown on every screen |
| Build-up | The last 30 s | Wind rises, the sky darkens |
| Storm | 3 to 5 real minutes | Whiteout and gale, drifting roads, a 30% chance of a power cut on the farms. The forest road to Northpoint closes |
| After | The rest of the slot | "Blizzard over" banner, then Snowfall and snow-clearing work (file 03) |

| Cold snap step | What happens |
|---|---|
| Roll | 15% chance at 12:00, at most once per in-game week, and never on a Sunday or on the last day of winter |
| Warning | In the 12:00 report, then a banner 2 real minutes before 18:00: "Cold snap tonight. Fill the stove. Plug in the car." |
| Event | 18:00 to 10:00 (15 real minutes). Unheated houses cool 1.5 times faster, porch food freezes in 10 s, lake ice gets stronger |
| Reward | Badge "Cold snap survivor": stay through a whole cold snap without a KO |

### 3.4 Zones: one temperature feeds everything

The server works out one air temperature and wind speed from the weather and the clock, and each zone adds an offset. Body warmth, engines and batteries (file 01), rooms, food, lake ice and jobs all read the result.

| Zone | Temperature offset | Wind multiplier |
|---|---|---|
| Frostvik village | +2 °C | 0.6 |
| Farms and roads | 0 | 1.0 |
| Forest | 0 | 0.5 |
| Open fields and the frozen bog | -2 °C | 1.2 |
| Lake Valkea | -3 °C | 1.5 |
| Northpoint, the coldest place on the map | -6 °C | 1.5 |

File 03 draws the zones as tagged areas. The server looks up a player's zone when they cross a border, not every second.

### 3.5 Effects on other systems

| Weather | Roads | Engine starts (file 01) | Ice strength | Jobs and other (ideas for file 03) |
|---|---|---|---|---|
| Clear and very cold | No new snow. Packed snow polishes to ice | Hard below -20 °C without the block heater | ×1.1 | Firewood pays more below -20 °C. Northern lights |
| Cloudy | No change | Normal | ×1.0 | Normal |
| Snowfall | Unplowed roads gain 1 snow level every 8 real minutes | Normal | ×1.0 | More snow-clearing routes. Windscreens frost faster |
| Blizzard | 1 level every 2 minutes. Open stretches drift to level 3 | Hard | ×1.0 | No races and no police spot checks. The mail gets a storm bonus. Snow clearing pays 50% more afterwards |
| Mild | Slush (level 1, low grip) | Easy | ×0.7, so thin ice spreads | Fewer firewood orders. Wet snow makes players damp (9.4) |
| Cold snap | No new snow | Very hard without the block heater | ×1.3 | Firewood pays much more |

- Ice strength is one number. File 01 multiplies it into the break-through check for vehicles, and file 03 grows or shrinks the thin ice with it.
- Snow levels on roads, for file 01 to tune: 0 plowed, 1 fresh snow (small slowdown), 2 deep (summer tyres get stuck), 3 drift (blocks the van and the Kettu without chains). The tractor's blade and the plows reset a road to 0. File 03 sets the plow routes.

### 3.6 Forecasts and warnings

- Radio Frostvik reports at 07:00, 12:00, 17:00 and 21:00 on any radio (car, house, barn): the weather now, the next two slots, and tomorrow (at 17:00 and 21:00). DJ Frosty talks in the villagers' mumble with subtitles, and a forecast card shows one big icon per slot with a temperature under each and a red frame on a storm, so no reading is needed.
- Tapping the house TV or the hallway barometer shows the card any time. Mirja's shop window has a chalkboard, updated at 07:00. Repairing the Northpoint weather mast (file 03) adds a 3-day forecast on the farm's answering machine each morning.
- Storm and cold-snap warnings reach every player 2 real minutes ahead, wherever they are: a banner with an icon and a countdown, plus the radio chime.
- The next slot is always right. Tomorrow is right 80% of the time, because each of tomorrow's slots is re-rolled with a 20% chance. When DJ Frosty was wrong, he says sorry on air.

## 4. The four needs

### 4.1 Base rates

| Bar | Full to empty | Drain per real minute |
|---|---|---|
| Warmth | 8 minutes outdoors at -15 °C in starter clothes, 25 in full winter gear. No drain in a warm room | Section 5 |
| Hunger | 30 minutes | 3.33% |
| Thirst | 20 minutes | 5% |
| Energy | 50 minutes | 2% |

With work and cold counted, a player uses about 100 hunger and 150 thirst per in-game day: 2 or 3 meals and 3 to 5 drinks.

### 4.2 What changes the rates

| Condition | Hunger | Thirst | Energy |
|---|---|---|---|
| Hard work: chopping, splitting, shovelling, pushing a car, drilling ice | ×1.5 | ×1.5 | ×1.5 |
| Sprinting | ×1.25 | ×1.5 | ×1.25 |
| Shivering | ×1.5 | | ×1.25 |
| Starving or parched | | | ×1.25 each |
| In a hot sauna | | ×3 | |
| Asleep or napping | ×0.5 | ×0.5 | Fills up |
| Well fed | | | ×0.9 |
| Coffee boost | | | No drain |
| Downed (KO) | Paused | Paused | Paused |

Multipliers multiply together. Warmth has its own rules (5.1).

### 4.3 Low bars

| Bar | Stage 1 | Stage 2 | Stage 3 | Empty |
|---|---|---|---|---|
| Warmth | Below 50%: Chilly | Below 35%: Shivering. Bolting and tool work take 1.3 times as long | Below 15% for 10 s: Frostnip. Walking 20% slower, no sprint, bolting takes 1.6 times as long, until warmth is back above 50% | KO: "Frozen stiff" |
| Hunger | Below 40%: Hungry. Warmth loss ×1.1 | Below 20%: Starving. Walking 15% slower | Below 10%: stops to hold the stomach every 20 s | KO: "Fainted from hunger" |
| Thirst | Below 40%: Thirsty | Below 20%: Parched. No sprint | Below 10%: the view sways a little | KO: "Fainted from thirst" |
| Energy | Below 25%: Tired. Bolting takes 1.15 times as long | Below 10%: Exhausted. Walking 15% slower, "Pull over" in a car | Below 5%: long blinks | "Dozed off" (4.6) |

Each stage plays one short sound and shows a body cue that crewmates can see (section 13). From the first warning to empty at base rates: warmth 4 minutes in starter clothes and 12.5 in full gear at -15 °C, hunger 12 minutes, thirst 8, energy 12.5.

### 4.4 Joining

- A brand-new player starts in the van with 75% hunger and one rye bread in the bag, so the first warning comes early. The other bars are full (in Phase 1 warmth is about half full, file 07).
- A returning player wakes in their farm's bed with energy and warmth at 100% and hunger and thirst at 60% or more, because time passed while they were away. The house starts at 8 °C with the stove out, so lighting it is the first job of every session. Hardcore keeps bars exactly as saved.

### 4.5 Sleep and naps

| Where | Energy | Limit | Needs |
|---|---|---|---|
| Bed: tap "Sleep" | +1.33% a second, empty to full in 75 s | 100% | A room at 10 °C or more. 0 to 10 °C: half speed. Below 0 °C: "Too cold to sleep" |
| Sofa, car seat or sleeping bag: tap "Nap" | +25% over 30 s | 80% | A car seat needs a cabin at 0 °C or more |

- Phase 1 has sleep without energy and naps. From 18:00 to 06:00 you can lie down on any free bed of your own farm. When everybody on the server is in bed, also when you are alone, the night passes to 06:00. The stove burns on, and the room cools once it is out. Warmth follows the room, and hunger drops half as fast. By day the bed says "Too early to sleep. Come back after 18:00." Below 0 °C it says "Too cold to sleep. Light the stove."
- A full sleep takes 75 seconds, a typical evening sleep from 40% takes 45 seconds, and a nap 30 seconds. Sauna glow makes sleep 25% faster.
- The sleeper sees a cosy view of the room, a filling energy ring and a "Tap to wake" button. A storm warning or a crewmate's KO wakes you, and a crewmate can tap "Wake up" on you.
- Coffee gives +20% energy at once and stops the energy drain for 4 minutes.

### 4.6 Empty bars

An empty warmth, hunger or thirst bar knocks you out for 90 seconds (section 8). An empty energy bar makes you doze for 20 seconds where you are and wake with 20% energy: no Health Centre and no bill, unless the cold empties your warmth meanwhile. A moving car first slows to a stop by itself (file 01).

## 5. The warmth model

### 5.1 The formula

Once per second, for each player:

1. Exposure temperature (Tx) is what the body meets (file 01 uses Te for engine temperature). Outdoors, Tx = zone air - wind chill, where wind chill = 0.8 × wind (m/s) × the zone's wind multiplier, at most 16 °C. Shelters and heat sources set Tx by 5.3.
2. Wetness runs from 0 (dry) to 1 (soaked). Cold gap = 10 - Tx, or 0 when Tx is 10 °C or more. Feels-like gap = cold gap × (1 + 2 × wetness), and feels like = 10 - feels-like gap. When Tx is 10 °C or more, feels like is Tx itself. The warmth panel shows this number.
3. Feels like below 10 °C: warmth falls by 4 × feels-like gap / CW percent a minute. From 10 to 15 °C: no change. Above 15 °C: warmth rises by 3 × (feels like - 15) percent a minute, at most 80.
4. Buffs cut the loss: Warm drink 50%, Sauna glow 40%, Well fed 15%, Huddle 15% per crewmate (at most 30%), together at most 60%. Then multiply: Hungry ×1.1, sitting still outdoors ×1.2 (ice fishing, riding in the kick-sled's chair), rookie warmth ×0.7 (section 10). Then add body heat: hard work +5% a minute, sprinting +2%.

CW is clothing warmth (5.4). At -15 °C dry, the loss is 100 / CW percent a minute, so CW is the number of minutes a full bar lasts at -15 °C: 8 in starter clothes and 25 in full winter gear, the main plan's targets. Chopping wood at -15 °C in full gear loses 4% and gains 5% a minute, so work keeps a well-dressed player warm. In starter clothes it still loses 7.5% a minute.

### 5.2 How long a full bar lasts

Minutes = CW × 25 / (10 - feels like). Dry, standing or walking:

| Feels like | Example | Starter clothes (CW 8) | First upgrade (CW 17) | Full winter gear (CW 25) |
|---|---|---|---|---|
| -5 °C | Mild day | 13 | 28 | 42 |
| -15 °C | Cold calm day | 8 | 17 | 25 |
| -25 °C | Clear night, or a cold windy day | 6 | 12 | 18 |
| -35 °C | Blizzard night or cold snap | 4.4 | 9.4 | 14 |
| -45 °C | Cold snap at Northpoint | 3.6 | 7.7 | 11 |

Damp (wetness 0.4) divides these times by 1.8, and soaked by 3.

### 5.3 Shelters and heat sources

| Where the player is | Tx |
|---|---|
| Outdoors | Air - wind chill |
| Under a roof outdoors: porch, bus shelter, fishing hut with no stove | Air + 3, wind chill ×0.3 |
| Car cabin | Cabin air from file 01 (section 12.5), no wind. With the engine off, it starts at air + 3 and falls to air. A warm heater gives 20 °C in the van (24 °C on high) and 24 °C in the Kettu |
| Car with no windscreen, or the kick-sled | Outdoors, with half the vehicle's speed (m/s) added to the wind. A missing door halves the heater instead (file 01) |
| Barn | Barn air (7.3) |
| House room | Room temperature (7.1) |
| Within 6 studs of a lit stove | Room temperature + 15 |
| Hot sauna | 80 |
| Within 8 studs of a campfire | Tx of the spot + 40 (+25 in a blizzard) |
| Fishing hut with a stove (file 03) | 20 |
| In the water | Special rule (9.2) |

| Warming from 30% to 100% | Gain per minute | Time |
|---|---|---|
| Next to the stove | +66% | 64 s |
| Hot sauna | +80% | 53 s |
| Heated house room (22 °C) | +21% | 3 min 20 s |
| Kettu with a warm heater | +27% | 2 min 35 s |
| Van with a warm heater | +15% | 4 min 40 s |
| Campfire at -15 °C with no wind (at -30 °C it only holds you steady) | +30% | 2 min 20 s |

File 01 decides how quickly each car heater warms its cabin.

### 5.4 Clothing warmth

The avatar's own outfit always gives 3. Seven slots add to it: head, neck, body (sweater), coat, hands, legs and feet (items in 6.2).

| Outfit | Items | CW | Cost |
|---|---|---|---|
| Starter | Own clothes, old work jacket, work gloves, rubber boots | 8 | Free |
| First upgrade | Own clothes, knit hat, wool scarf, winter jacket, wool mittens, felt-lined boots | 17 | 350 D |
| Full winter gear | Own clothes, trapper hat, wool scarf, wool sweater, down parka, lined work gloves, snow trousers, felt-lined boots | 25 | 720 D |

Clothing has one number, with no separate wind or water rating, so two jackets compare at a glance. The wardrobe shows it as "Warmth 17: about 17 minutes outdoors at -15 °C".

## 6. Items

### 6.1 Food and drink

Values are percent of a bar, and a minus lowers the bar. Everything is sold at Mirja's shop unless the name says otherwise.

| Food | Hunger | Thirst | Warmth | Energy | Buff | Price | Freezes |
|---|---|---|---|---|---|---|---|
| Rye bread, 4 slices | +12 a slice | | | | | 12 D | No |
| Crispbread, 8 pieces | +6 each | -3 each | | | | 10 D | No |
| Oat porridge, 5 portions (cook 15 s) | +35 | -5 | +10 | | Well fed | 15 D | No |
| Sausages, 4 (grill 10 s) | +15 raw, +25 grilled, each | -4 each | +5 grilled | | | 18 D | Yes |
| Pea soup, tin (heat 20 s) | +30 cold, +40 hot | +10 | +15 hot | | Well fed when hot | 14 D | Yes |
| Smoked fish, from Eino's hut | +30 | -10 | | | | 12 D | No |
| Fresh fish from ice fishing (cook 20 s) | +35 | | +10 | | Well fed | Free | Yes |
| Chocolate bar | +10 | | | +10 | | 5 D | No |
| Cinnamon bun, from the café or Mrs Aho | +15 | | | +10 | | 6 D | No |
| Meat pie, hot, from the café | +45 | | +20 | | Well fed | 18 D | No |
| Lunch of the day, eaten at the café | +60 | +20 | +25 | +10 | Well fed 8 min | 28 D | |

| Drink | Thirst | Hunger | Warmth | Energy | Buff | Price |
|---|---|---|---|---|---|---|
| Tap water at the house, café or Health Centre | +30 | | | | | Free |
| Water bottle, 4 sips, refills free at taps | +25 a sip | | | | | 8 D |
| Lingonberry juice | +35 | +5 | | +5 | | 7 D |
| Milk | +20 | +15 | | | | 6 D |
| Coffee | +15 | | +10 | +20 | Warm drink 3 min, Coffee boost 4 min | 5 D a cup at the café, 20 D for 10 |
| Tea | +25 | | +15 | | Warm drink 3 min | 4 D a cup, 15 D for 10 |
| Hot cocoa | +20 | +10 | +20 | | Warm drink 4 min | 6 D a cup, 25 D for 10 |
| A handful of snow (hold 2 s) | +8 | | -6 | | | Free |

- Eat or drink with one tap on the hotbar item: 2 s, while walking. To cook, tap "Cook" at a lit stove or campfire. Packets of coffee, tea and cocoa are brewed at the house kettle (10 s) into a mug or the thermos. File 03 sets shop and café hours.
- A mug stays hot for 60 s away from heat, then gives no warmth or buff. The thermos keeps 4 cups hot for 25 real minutes.

| Item | Freezes in a place below -5 °C | In the backpack |
|---|---|---|
| Drinks in bottles and cartons | 90 s | 270 s |
| Wet food: sausages, soup, fresh fish | 120 s | 360 s |
| Dry food | Never | Never |
| Anything on the porch shelf | 30 s (10 s in a cold snap) | |

- A frost ring fills on the item's icon as it freezes. A frozen item can't be used but keeps forever. It thaws in 60 s in a warm room, 20 s by a stove, fire or sauna, and 90 s in a warm car.
- A car counts as outdoors until its heater is warm, so long trips need the thermos and dry food.

| A day of food | Hunger | Thirst | Cost |
|---|---|---|---|
| Home cooking: porridge, 2 slices of bread, 2 grilled sausages, juice, a thermos of home-made coffee, 2 glasses of tap water | 114 | 142 | 33 D |
| Café day: lunch, coffee and a bun, 2 slices of bread, 4 glasses of tap water | 99 | 155 | 45 D |
| Northpoint trip: a café thermos of cocoa, meat pie, smoked fish, 2 chocolate bars, a water bottle filled at home | 135 | 170 | 60 D |

Most days cost 30 to 50 D, inside the main plan's 50 to 80 D a day for food and petrol. The 300 D start covers about a week of in-game days of food.

### 6.2 Clothing

Mirja's shop sells clothing unless the price says otherwise.

| Item | Slot | CW | Price | Note |
|---|---|---|---|---|
| Own clothes | Base | 3 | | The avatar's own outfit |
| Old work jacket | Coat | 3 | Starter, or 40 D at Oskari's garage | |
| Work gloves | Hands | 1 | Starter, or 10 D at Oskari's garage | |
| Rubber boots | Feet | 1 | Starter, or 20 D | |
| Knit hat | Head | 2 | 25 D | |
| Trapper hat | Head | 3 | 70 D at Eino's hut | |
| Racing helmet | Head | 1 | File 03 (Greta) | Needed for every race (file 03) |
| Wool scarf | Neck | 2 | 30 D | |
| Wool sweater | Body | 2 | 60 D | Shows when no coat is worn |
| Winter jacket | Coat | 5 | 150 D | Same as the Starter Pack's orange jacket |
| Down parka | Coat | 7 | 280 D from the post office catalogue | Arrives the next morning |
| Insulated coverall | Coat and legs | 7 | 170 D at Oskari's garage | Cheap, but parka and trousers give 10 |
| Wool mittens | Hands | 2 | 25 D | Bolting takes 1.1 times as long |
| Lined work gloves | Hands | 2 | 50 D at Oskari's garage | No bolting penalty |
| Snow trousers | Legs | 3 | 110 D | |
| Felt-lined winter boots | Feet | 3 | 120 D | |

- Winter gear goes on top of the player's own avatar: hats and scarves as accessories, and coats, sweaters and trousers as layered clothing. File 04 checks the cost on cheap phones.
- Nothing covers the face, so there are no masks, balaclavas or goggles. A player may hide their hat and keep its warmth.
- Each item comes in 4 to 6 free colours. More are paid cosmetics (main plan, section 11).
- Clothing is never lost, not in a KO and not in the water. Change at the house wardrobe in two taps, which also dries you at once.

### 6.3 Heating and safety supplies

| Item | What it does | Price and where |
|---|---|---|
| Woodpile round | Splits into 4 logs and 1 kindling (4 taps) | Free on the farm. File 03 sets the refill |
| Firewood bundle | 6 logs | 15 D, Mirja's or the sawmill |
| Kindling or newspaper | Lights a cold stove in 2 s instead of 8 s | Free from splitting, 2 newspapers a day in the mailbox, or 5 D for 10 |
| Matches, box of 20 | Light stoves and campfires, but not while you are soaked | 5 D. A full box waits in the house |
| Fire steel | Never runs out, works wet | 40 D, Eino's hut |
| Heat pack | +10% warmth and Warm hands for 2 minutes | 10 D, Mirja's or Oskari's |
| Thermos | 4 hot cups for 25 minutes. Fill at home from packets, or at the café for 15 D (coffee, tea) or 20 D (cocoa) | 45 D |
| Ice claws | Climb out of an ice hole first time | 35 D, Eino's hut |
| Throw rope | Rope rescues. The car's tow rope also works | 20 D, Eino's hut |
| Sleeping bag | Nap on any indoor floor, such as at Northpoint | 60 D, post office catalogue |

There is no lighter in the game, so nothing hints at smoking.

## 7. The house, the barn and the sauna

### 7.1 The stove and the rooms

The house is one heat zone. The porch counts as a roof outdoors (5.3).

| Stove | Logs | Burn time per log | Full stove lasts | Room with a fire | Warm-up |
|---|---|---|---|---|---|
| Old stove, at the start | 6 | 2 real minutes | 12 minutes: filled at 17:30, it burns until about 07:00 | 22 °C | About 1 minute |
| Better stove, a farm upgrade (file 03 price) | 10 | 2.5 real minutes | 25 minutes, a whole day | 24 °C | About 40 s |

Every 2 seconds the room closes part of the gap to its target:

| Situation | Target | Gap closed every 2 s | Result |
|---|---|---|---|
| Fire burning | 22 °C (better stove 24 °C) | 10% (better stove 15%) | Warm in about a minute |
| No fire | Outside air + 4 °C | 0.55% (insulated 0.37%) | On a -20 °C night: below 10 °C after about 2 minutes 20 seconds, below 0 °C after about 5 minutes |
| No fire, blizzard or cold snap | Outside air + 4 °C | 0.8% | About 1.5 times faster |
| Door open | | Cooling ×3 | Doors close themselves after 10 s |

- One tap each: "Add log", "Fill" (from your backpack and the 20-log woodbox) and "Light" (a match or the fire steel: 2 s with kindling, an 8 s hold without). On a player's first visit, Halvor has laid kindling and a log, as the first-hour script needs.
- Embers light a new log without a match for 2 minutes after the fire burns out.
- The kettle and cooking plate sit on the stove, so cooking needs a fire.
- A stove burning all day uses about 12 logs. Most players burn 6 to 10: two or three woodpile rounds, under 20 seconds of splitting that also warms you.

### 7.2 Storage

The fridge (12 slots) never freezes. The porch shelf (20 slots) freezes drinks and wet food in 30 s. It is free cold storage and a Nordic joke: in winter, the fridge is what stops food freezing. Kitchen shelves (20 slots) freeze only when the house falls below -5 °C. Food never spoils, in any season. In winter, freezing already gives the fridge and the porch a job.

### 7.3 The barn and the garage heater

| Barn | Barn air |
|---|---|
| No heater, doors shut | Outside air + 6 °C |
| Big door open | Moves toward air + 2 °C, 5% of the gap every 2 s, so a minute with the door open loses most of the heat. The door closes itself 15 s after the doorway is clear |
| Garage heater on | Rises toward 16 °C (20 °C insulated), 5% of the gap every 2 s: about 2 minutes from cold |
| Heater off | Falls toward air + 6 °C, 1.1% of the gap every 2 s |
| Power cut in a blizzard | Heater stops until the storm ends |

The garage heater is an electric fan heater on the farm's power, with no running cost. File 03 sets its price. The evening build lasts about 6 real minutes. On a -25 °C night without the heater, a player in starter clothes lasts about 7 minutes in the barn and needs one trip to the stove. With the heater, the crew builds without stopping. This file assumes most crews own one by their second or third session.

### 7.4 The sauna

| Rule | Value |
|---|---|
| Stove | 3 logs, 2 real minutes each. The upgrade (file 03 price): 5 logs, hot in 45 s |
| Heating | Warm (50 °C) after 60 s, hot (80 °C) after 90 s. Below 50 °C 2 minutes after the fire goes out |
| Inside, when hot | Warmth +80% a minute, wetness -0.04 a second, thirst ×3 |
| Sauna glow | After 30 s in the hot sauna. Lasts 6 minutes after you leave: warmth loss -40%, sleep 25% faster |
| Extras | "Throw water": +1 minute of glow, 3 times a visit. Two or more crew together: glow +50%. With the glow on, "Roll in the snow" outside: +2 minutes and the badge "Hot and cold" |
| Too hot | After 3 minutes at full warmth: a "Step outside to cool off" prompt, and thirst doubles again. Never a KO |
| Clothes | Winter gear hides inside and comes back when you leave. Avatars keep their own Roblox clothes |

Sauna, then bed: the glow shortens the night's sleep, so it becomes the evening ritual.

### 7.5 Things that can go wrong

| Problem | What happens and the fix | Decision |
|---|---|---|
| Stove goes out | The house cools. Add a log within 2 minutes, or light it again | Launch. The main reason to plan |
| Frozen tap | House below 0 °C for 2 minutes: no tap water, and Halvor's note "Pipes frozen. Warm the house." Fixed by 60 s above 10 °C | Launch. Cheap, and no bill |
| Door left open | Cooling ×3. Doors close themselves | Launch |
| Power cut | 30% chance per blizzard. Lamps, garage heater and block heater stop until the storm ends. The wood stove still works | Alpha. Shows why the old stove matters |
| Burst pipes with a repair bill | | No. A bill with no choice in it is punishment, not play |
| Chimney or house fire | | No. Random disasters were among the most hated moments in MSC |
| Smoke or fumes indoors | | No carbon-monoxide mechanic |

## 8. Knock-outs and revives

### 8.1 Downed

When warmth, hunger or thirst empties, you are downed for 90 s, with a big ring timer.

| Rule | Value |
|---|---|
| Bars | Paused |
| Moving | Crawl at 2 studs a second, for example off the road |
| Calling for help | The ping wheel and quick-chat still work. An orange beacon shows through snow to your crew up to 300 studs away and to other players within 100 studs |
| Giving up early | A "Go to the Health Centre" button |
| In the water | You are moved onto the nearest solid ice. Nobody sinks |
| Driving | The car slows to a stop by itself (file 01). You stay in the seat |

### 8.2 Reviving

| Cause | What a helper within 4 studs does | You get up with |
|---|---|---|
| Cold | Hold "Help" 4 s with a hot drink in the hotbar (a thermos cup counts), or carry you somewhere warm (heated room, warm car, sauna, stove, campfire) and hold "Help" 4 s with no item | 35% warmth, plus the drink |
| Hunger | Hold "Help" 4 s with any food | 30% hunger, plus the food |
| Thirst | Hold "Help" 4 s with any drink, even a handful of snow | 30% thirst, plus the drink |
| Dozing (4.6) | Tap "Wake up" | 20% energy |
| Helper has nothing | Hold "Help" 4 s to steady you: +60 s on your timer, once per KO, with the quick-chat line "Hold on!" | Time to fetch something |

- The item is used up. Every hold can be a toggle instead (main plan, section 9).
- Anyone can revive, not only crew. Reviving another crew's player pays 15 D from the game, at most 3 times a real hour.
- Quick Revive (25 Robux): get up where you fell with 50% in the bar that emptied. Not in Hardcore.

### 8.3 Carrying

Tap "Carry" on a downed player within 4 studs. You walk at 70% speed, with no sprint, jump or tools. Tap "Put down", or tap a car seat, bed, sauna bench or the spot by the stove. Their timer keeps running, so a warm place nearby beats a long walk. A friend in a passenger seat can be driven somewhere warm, or revived once the heater is warm.

### 8.4 The Frostvik Health Centre

| Rule | Value |
|---|---|
| When | The 90 s run out, or you tap the button. You wake in a bed at the village Health Centre |
| Bars | All four at 50% |
| Bill | 10% of your cash, at least 20 D, at most 250 D. With less than 20 D it takes what you have. Never a debt |
| Leaving | A free cup of tea from the nurse (Warm drink) |
| The joke | A "Frostvik Weekly" clipping about your KO, such as "Farmer found asleep in snowdrift: 'It was a test'". One headline per cause and place |
| Carried items | Drop in a lost bag where you fell, marked on your map, for you and your crew only. If you leave, it goes to your Lost and Found crate |
| Kept | Clothing, know-how, and all money except the bill |
| Getting back | A crewmate's lift, Bengt's tow (150 D or the Tow Truck product), or the bus (file 03), free from the Health Centre after a KO |

### 8.5 A car left on the road

It stays where it stopped, marked on the crew's map, and a running engine keeps burning petrol (file 01). Traffic steers around it. Crewmates can drive it home, other players can't. If the owner leaves, it is in the farm yard at the next load, free: "Bengt towed it home." A sunk car follows the main plan (Bengt pulls it out the next morning for a fee). Files 01 and 03 must agree.

Every KO is logged with its cause and place for analytics. Badges: "Frozen solid" (first cold KO) and "Good neighbour" (revive another crew's player).

## 9. Falling through ice and getting wet

File 03 places thin ice, and file 01 decides when vehicles break through. This section covers the body.

### 9.1 Falling in

Thin ice cracks under your feet, creaks and shows a "Thin ice" icon. It holds one walking player. It breaks after 3 s standing still (1.5 s in mild weather), at once if you jump or land on it, or when 2 or more players stand on it within 6 studs of each other. A crack ring fills round your feet for the last 1.5 s, so stepping off in time saves you.

### 9.2 In the water

You are soaked at once (wetness 1). Cold shock lasts 4 s: a white flash, camera shake and slow controls. Warmth falls 30% a minute whatever you wear (3 min 20 s from full), or at the soaked outdoor rate if that is faster. Energy drops 10% once. You keep hold of what you carry, even a new battery. File 01 decides water damage to parts.

### 9.3 Getting out

| Way out | How | Result |
|---|---|---|
| Climb out | Swim to a glowing edge and hold "Climb out" 2 s | A thick edge always holds. A thin edge breaks on the first try 50% of the time and on the second 25%. The third always works |
| Ice claws | Hold "Climb out" 1 s | Works first time |
| Rope rescue | A friend on solid ice within 10 studs taps "Throw rope" (throw rope or tow rope), you tap "Grab", they hold "Pull" 2 s | Out in about 4 s |
| A vehicle goes through (file 01) | Everyone inside gets a 5 s "Get out!" prompt, then is in the water beside the hole | Nobody stays in a sinking car |

The badge "Through the ice" (main plan) unlocks the first time.

### 9.4 Wet and drying off

| Rule | Value |
|---|---|
| Soaked (wetness 1) | Warmth drains 3 times faster |
| Damp | Wet snow in mild weather adds 0.01 wetness every 10 s outdoors, up to 0.4 (1.8 times faster). Roofs and cars keep it off |
| Frozen clothes | Soaked outdoors below -5 °C for 30 s: icicles, crunchy steps, walking 10% slower |
| Drying, per second | Warm room or warm car 0.01 (100 s from soaked). Stove, campfire or hut stove 0.025 (40 s). Sauna 0.04 (25 s). Wardrobe: at once. Never outdoors below 0 °C |
| Matches | Won't light until you are dry. The fire steel works wet |

Soaked at -15 °C, starter clothes last 2 min 40 s and full gear 8 min 20 s. So file 03 should place heat points along the Ice Road (a fishing hut with a stove, or a fire pit) within 60 to 90 seconds' walk of every part of the lane and the thin ice near it.

## 10. Status effects

The low-bar statuses are in 4.3. Status icons sit in a row under the bars, and each buff shows a ring that empties as its time runs out.

| Status | From | Effect | Lasts |
|---|---|---|---|
| Wet | Wet snow (damp) or the water (soaked) | Warmth loss ×1.8 (damp) to ×3 (soaked) | Until dry (9.4) |
| Frozen clothes | Soaked outdoors for 30 s | Walking 10% slower | Until dry |
| Well fed | A hot meal (6.1) | Warmth loss -15%, energy drain ×0.9 | 6 minutes, café lunch 8. Crew meal +50% |
| Warm drink | A hot drink | Warmth loss -50% | 3 minutes, cocoa 4 |
| Coffee boost | Coffee | No energy drain | 4 minutes. A new cup restarts it |
| Sauna glow | 30 s in a hot sauna | Warmth loss -40%, sleep 25% faster | 6 to 9 minutes after you leave. Crew +50%, snow roll +2 minutes |
| Warm hands | Heat pack | Clears Frostnip. Shivering no longer slows bolting | 2 minutes |
| Too hot | 3 minutes in the sauna at full warmth | Thirst ×2 again, a prompt to step out | Until you leave |
| Huddle | A crewmate within 4 studs outdoors | Warmth loss -15% each, at most -30% | While close |
| Rookie warmth (hidden) | A player's first 45 minutes of total play | Warmth loss ×0.7 | 45 minutes. Never in Hardcore |

Warm drink, Sauna glow, Well fed and Huddle together cut warmth loss by at most 60%.

## 11. Co-op survival

| Crew action | How | Effect |
|---|---|---|
| Give food, a drink or the thermos | Tap a crewmate within 6 studs, then the item | The thermos changes hands: 4 hot cups for the crew |
| Crew meal | Two or more crew members eat hot meals within 10 studs and 30 s of each other | Well fed lasts 50% longer for each |
| Huddle | Stand within 4 studs outdoors, for example while waiting for a tow | Warmth loss -15% per crewmate, at most -30% |
| Shared heat | A warm cabin, a campfire, the sauna | One heater warms everyone. A crew sauna glows 50% longer |
| Revive, steady, carry, rope rescue, wake up | Sections 8 and 9 | No bill and no long trip back |

Crew warmth cards sit on the right near the top, away from the driving pedals: one per crewmate (up to 3), with their avatar's head, a warmth ring, icons for wet, shivering and downed, and their distance when over 100 studs away. A downed crewmate's card flashes, shows the 90 s timer and an arrow, and plays one alarm. Tap a card for a map marker. Friends also read each other's bodies: shivering, breath clouds, yawns.

Everything works solo. Solo players get rookie warmth, the crawl, the early Health Centre button, Quick Revive and the Farm Dog pass that barks at low warmth (main plan). They just pay the bill more often. A crew loses less, which is the pillar "Better together".

## 12. Hardcore mode (update after launch)

| Rule | Value |
|---|---|
| Farm | A separate Hardcore farm per player, played only on Hardcore servers so everyone there shares the rules. File 04 decides how |
| Start | 300 D, starter clothes, a new farm. Know-how, badges and cosmetics carry over, but money, items and clothing don't. The Starter Pack jacket gives only CW 3 here, so Robux can't buy leaderboard places |
| The rule | A KO with nobody to revive you within 90 s ends the farm for good. The story: the ambulance takes you to the city hospital, and the council gives the farm to the next newcomer |
| Harder | No Quick Revive, rookie warmth or early Health Centre button. Blizzard chances in the table ×1.5. Cold snap chance 30% a day, up to 2 a week. Bars save exactly as they are |
| Crew | A crewmate who isn't revived is out of that farm. If the owner isn't revived, the farm ends for everyone |
| Leaving in danger | Quitting never saves you, and a disconnect or server shutdown never ends a farm. You rejoin where you left, in the same state: bars, wetness, and a downed timer with the time that was left. If that spot is gone, file 04 picks the nearest road. MSC players hated losses caused by bugs |
| The end | A "Frostvik Weekly" front page with days survived, kilometres driven and parts fitted, and a farm photo on the wall of Mirja's café. The online leaderboard counts days survived |
| Badges | "Hardcore: 7 days", "Hardcore: 30 days", "Ice Cup on Hardcore" |

## 13. Feedback and HUD

Players should feel a need before they read a number.

| Need | Screen | Sound | Body, seen by others |
|---|---|---|---|
| Warmth | Frost grows from the edges at 50%, thicker at 35%, blue tint and heavy frost at 15%. An orange edge glow while warming fast | Ice crackle at each stage, chattering teeth below 35%, muffled world below 15% | Breath clouds that grow as warmth falls, shivering, arms wrapped round the body, frost on the hat |
| Hunger | The bowl icon pulses | Stomach rumble | Hand on the stomach |
| Thirst | The drop icon pulses. Slight sway below 10% | Dry cough | Wipes mouth |
| Energy | Slow blinks below 10% | Yawn | Yawning, slow walk |
| Wet | Drops at the screen edge | Squelchy steps | Darker clothes, drips, icicles |
| KO | Fade to white, ring timer | A soft thump, then wind | Lies down in the snow. No blood, no scream |

HUD rules:

1. Four small bars at the top left, below Roblox's own buttons. Each icon has its own shape as well as its colour: snowflake (warmth), bowl (hunger), drop (thirst), moon (energy).
2. Above 50% the bars are small and see-through. Below 35% they grow, and below 15% they pulse. Each stage plays one sound, never a loop.
3. The warmth bar shows one to three arrows, up or down, for changes under 5% a minute, 5 to 15%, and over 15%. Below 25% it also shows the time left, such as "1 min".
4. Tapping the warmth bar opens a panel: air temperature, feels like, wind, wetness, clothing warmth, and how long you would last where you stand.
5. One big centre warning at a time, in this order: your own KO, a downed crewmate, a storm or cold-snap warning, "Pull over", a frozen item.
6. No warning is text only: each has an icon and a sound plus a few big words. Numbers on the bars are an option, off by default.
7. In first person the frost stays at the screen edges, and small breath puffs show in front of the camera.

## 14. Tuning table

All values are starting values. File 04 should load them from one config module through ConfigService, so they can change without a restart (main plan, section 13). Big tables stay in their sections.

| Area | Starting values |
|---|---|
| Clock (2.1) | Day hour 75 s, night hour 37.5 s (22:00 to 06:00). New server 07:30 Monday, Snowfall |
| Light (2.2, 2.3) | Dawn 07:00, day 08:30 to 15:30, dusk to 17:00. Daylight by weather 100, 75, 70, 65, 45%. Night 30% (cloud 25%, blizzard 22%). Northern lights 19:00 to 05:00: clear 70%, cloudy 15%, cold snap 100% |
| Weather (3.1, 3.2) | Weather table, hour curve F, slot chance table. Daily offset -3 to +3 °C. Blend 60 s |
| Blizzard (3.2, 3.3) | 1 a day at most, 30 real minutes apart, none on a Sunday or on the last day of winter. Warning 2 min, build-up 30 s, storm 3 to 5 min, power cut 30% |
| Cold snap (3.3) | 15% at 12:00, 1 a week at most, not on a Sunday or on the last day of winter, 18:00 to 10:00. House cooling ×1.5, porch freezing 10 s |
| Forecast (3.6) | Tomorrow right 80% of the time |
| Zones and ice (3.4, 3.5) | Zone table. Ice strength: clear ×1.1, mild ×0.7, cold snap ×1.3, others ×1.0. Road snow +1 level per 8 min (snowfall) or 2 min (blizzard) |
| Needs (4.1 to 4.3) | Hunger 30 min, thirst 20, energy 50. Rate table. Stages: warmth 50, 35, 15%. Hunger and thirst 40, 20, 10%. Energy 25, 10, 5%. Stage penalties in 4.3 |
| Joining (4.4) | Energy and warmth 100%, hunger and thirst at least 60%. House 8 °C |
| Sleep (4.5, 4.6) | Bed +1.33% a second. Nap +25% in 30 s, up to 80%. Full speed from 10 °C, half from 0 °C. Coffee +20%, no drain for 4 min. Doze 20 s, wake at 20% |
| Warmth (5.1) | Neutral 10 to 15 °C. Loss 4 × gap / CW. Gain 3 per °C above 15, at most 80% a minute. Wind chill 0.8 °C per m/s, at most 16. Wet gap × (1 + 2 × wetness). Buff cap 60%. Hungry ×1.1, still ×1.2, rookie ×0.7 for 45 min. Hard work +5%, sprint +2% a minute |
| Shelters (5.3) | Porch air + 3, wind ×0.3. Stove +15 within 6 studs. Sauna 80. Campfire +40 (blizzard +25) within 8 studs. Hut 20 °C. Car targets 20 and 24 °C |
| Clothing (5.4, 6.2) | Base 3. Item warmth and prices in 6.2 |
| Food and supplies (6.1, 6.3) | Item tables. Mug 60 s. Thermos 4 cups, 25 min. Freezing: drinks 90 s, wet food 120 s, backpack 3 times slower, porch 30 s. Thawing 60, 20 or 90 s |
| House (7.1, 7.5) | Old stove 6 logs × 2 min, 22 °C. Better stove 10 × 2.5 min, 24 °C. Warming 10% (15%) per 2 s. Cooling 0.55% (insulated 0.37%, storm 0.8%) toward air + 4. Open door ×3, closes after 10 s. Embers 2 min. Lighting 2 s or 8 s. Frozen tap after 2 min below 0 °C, fixed by 60 s above 10 °C |
| Barn (7.3) | No heater air + 6, door open air + 2. Heater 16 °C (insulated 20 °C), 5% per 2 s, cooling 1.1%. Door closes after 15 s |
| Sauna (7.4) | 3 logs × 2 min. Warm 60 s, hot 90 s. Glow after 30 s, lasts 6 min, steam +1 min (3 at most), crew +50%, snow roll +2 min. Too hot after 3 min |
| KO (8) | Downed 90 s. Crawl 2 studs a second. Beacon 300 and 100 studs. Revive hold 4 s. Steady +60 s. Wake with 35% warmth, or 30% hunger or thirst. Carry 70% speed. Stranger reward 15 D, 3 an hour. Health Centre bars 50%, bill 10%, 20 to 250 D |
| Ice and water (9) | Breaks after 3 s still (1.5 s mild), on a jump, or 2 players within 6 studs. Water -30% a minute, shock 4 s, energy -10%. Climb 2 s, thin edge fails 50% then 25%. Claws 1 s. Rope 10 studs, pull 2 s. Damp +0.01 per 10 s, up to 0.4. Drying 0.01, 0.025 or 0.04 a second. Frozen clothes after 30 s, walking -10% |
| Hardcore (12) | Blizzard chances ×1.5. Cold snap 30% a day, up to 2 a week. Starter Pack jacket CW 3 |
| HUD (13) | Arrows at 5 and 15% a minute. Time left below 25% warmth |

## 15. Proposed changes to the main plan

All five were accepted on 20 December 2026. The main plan now follows them, and the tractor is called Tuisku. File 03 sets the new morning mail hours.

| # | Change | Reason |
|---|---|---|
| 1 | An empty energy bar makes you doze for 20 s where you are and wake with 20% energy, with no Health Centre and no bill unless the cold empties your warmth meanwhile. The main plan gives every empty bar the 90 s KO (section 7.2) | Players empty energy late in long building sessions. A bill and a trip to the village for falling asleep punishes the most loyal players, the kind of meter punishment MSC is criticised for. Dozing in the snow is still dangerous, because the cold keeps working |
| 2 | Anyone can revive, not only crewmates. Reviving another crew's player pays 15 D from the game, at most 3 times an hour. Add "revive" to what other players can do (main plan, section 8, Permissions) | It turns strangers into helpers, matches "Helping other crews pays" (section 8), and gives solo players a safety net |
| 3 | Add "except in mild weather" to the temperature ranges (main plan, section 7.1) | Mild means near 0 °C, so its days (about 0 °C) and nights (about -6 °C) can't fit "days -5 to -20 °C, nights -15 to -30 °C" |
| 4 | Rename the tractor. "Toivo" is a character's name in both My Summer Car and My Winter Car | The plan's own rule bans their names. Suggestion: "Tuisku", Finnish for drifting snow, good for a tractor with a snow blade. This file just says "the tractor" |
| 5 | Open the morning mail job (main plan, section 7.9) at 04:00 and close it at 10:00, or make the job shorter | "Before 09:00" with a 5 to 6 minute job doesn't fit: 06:00 to 09:00 is only 3 min 45 s of real time. From 04:00 to 10:00 is about 6 real minutes, thanks to the fast night |
