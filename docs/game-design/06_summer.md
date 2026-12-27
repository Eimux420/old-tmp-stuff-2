# Cold Start: summer

File 06 of the design plan. Version 1, 22 December 2026. On every server the year turns: a week of winter, a week of summer, and round again. Files 00 to 05 describe the game in winter. This file says what is different in summer and how the change happens. **Where this file says nothing about a rule, the winter rule holds all year.**

The developer's answers behind it are rows 14 to 35 of `Questions to decide.md`, and they are settled. The other numbers here are starting values for playtests. Section 16 lists the ones to tune, and section 17 says where two answers clashed and what this file does about it. The developer said yes to those choices too.

Words used here: the turn is the moment the season changes. Clock times are in-game times. Minutes and seconds are real time unless the text says in-game. An in-game hour lasts 75 s from 06:00 to 22:00 and 37.5 s from 22:00 to 06:00 (file 02, section 2.1). D is dalers. A storm is a blizzard in winter and a thunderstorm in summer.

## 1. Summer in short

| | Winter | Summer |
|---|---|---|
| Length | 7 in-game days, about 3 real hours | The same |
| What it is for | The hard season: staying warm, driving on the ice, the Ice Cup | The easy, busy season: earning, building and getting ready for winter |
| Air on the farms | Days -20 to -5 °C, nights -30 to -15 °C | Days 15 to 24 °C, nights 7 to 12 °C |
| Light | Dark for half of every day | Never dark |
| Storm | Blizzard | Thunderstorm |
| Rare weather | Cold snap | Heatwave |
| What wears you down | Cold | Being wet and chilly, or hot and thirsty |
| Loose ground | Snow | Mud |
| Lake Valkea | Ice: driving, walking, ice fishing | Open water: swimming, rowing, fishing from the shore |
| Way to Northpoint | The Ice Road (3,800 studs from the village) or the Radar Road (9,050) | The Radar Road, or 4 minutes in a rowboat |
| Races | The ice track and the Ice Cup | The gravel track and the Gravel Cup |
| Tyres allowed on the road | Winter and studded | Summer and winter |
| Jobs that change | Snow clearing, ice fishing, Mrs Aho's roof | Grass cutting, lake fishing, Mrs Aho's garden |
| Jobs that stay | Firewood, mail, towing, scrap | The same, at the same pay |
| Parked cars | Water freezes, weak batteries crack | Nothing freezes |

Goals:

1. Summer is a rest from the cold, and it always points at the next winter. The radio counts the days, winter gear is cheaper, and Halvor has a list (section 10).
2. Both seasons run on the same systems. Mud uses the levels of road snow, a thunderstorm the steps of a blizzard, grass cutting the checks of the snow job. Players learn one set of rules, and we build one.
3. The turn takes nothing away. It knocks nobody out, and no car, part or item is lost to it.
4. Everyone on a server sees the turn at the same moment.
5. The story goes on in both seasons, up to the final, which needs the ice.
6. The cheap phone decides. Section 13 is the test that has to pass before the rest of summer is built.

## 2. The calendar and the turn

### 2.1 The year

- A season is one in-game week, from Monday 00:00 to Sunday 24:00: 2 h 55 min. Winter and summer take turns, so a year is 5 h 50 min.
- It is always 1995. Nobody counts the years and nobody gets older.
- Each server has its own calendar. A new public server starts on winter's Monday at 07:30 (file 02, section 2.1).
- A public server forgets its season when it closes. When few people play, few servers live long enough to reach summer, and most of them show winter.

| Turn | Real time after a new public server starts |
|---|---|
| 1, to summer | 2 h 49 min |
| 2, to winter | 5 h 44 min |
| 3, to summer | 8 h 39 min |
| 4, to winter | 11 h 34 min |

No storm, cold snap or heatwave starts on a Sunday or on the last day of a season, so the cup finals always run on time. A storm that would start then becomes Snowfall or Rain. A cold snap that began on Saturday evening still lasts until 10:00 on Sunday.

### 2.2 How players see it coming

| When | What they see or hear |
|---|---|
| Always | The loading screen, the paper map and Halvor's notebook show the season and the days left: "Summer, day 3 of 7. The lake freezes on Monday." or "Winter, day 5 of 7. The ice melts on Monday." |
| From Saturday 07:00 | Every radio report says the turn is coming. The forecast card gets a badge in its corner with the days left: a green leaf for summer, an ice crystal for winter |
| The last day, 05:00 | Halvor's note, also for a farm that loads later that day. In winter: "Last day of ice. Be off the lake before six tonight." In summer: "Winter tonight. Water out, antifreeze in. Summer oil out too." |
| The last winter day, 16:24 | A banner with a 2-minute countdown: "Soft ice at 18:00. Drive off the lake." Drivers in a race at that moment do not get this one, because the track holds longer for them, and the next one reaches them after the race (2.3) |
| The last winter day, 18:00 | The banner changes: "Soft ice. Leave your car where it stands. It goes home free at midnight." |
| The last day, 21:24 | A banner with a 2-minute countdown to the turn |
| Midnight | The screen fades for 3 seconds and shows a card: "Summer comes to Frostvik" or "Winter comes to Frostvik" |
| The first day, 05:00 | Halvor's note. A farm that saw the other season last also gets it when it loads later. In summer: "Grille cover off, or she boils. Studded tyres off too." In winter: "Cover on, winter tyres on. Plug her in tonight." |

### 2.3 Soft ice on the last winter evening

From 18:00 to midnight (6 min 15 s) the lake no longer carries cars.

| Rule | Value |
|---|---|
| Ice strength | 0.15, whatever the weather, and the lane mark stops protecting (file 03, section 12.2). A lane then holds 750 kg and open ice 188 kg |
| Who breaks through | Every car, tractor and truck with somebody in the driver's seat, after the usual 2 s and 3 s (file 04, section 5.9). The lightest is the Kettu, 915 kg with its driver. A ridden snowmobile (an update after launch, 295 to 370 kg) breaks only the open ice, and the lanes still carry it |
| Who does not | People on foot, and kick-sleds even with two people (162 kg). As on a mild day, only the thin zones break under them (file 02, section 9.1). An empty parked car stands until midnight and then goes home free |
| How it looks | Dark and wet, with puddles, and a red flag stands at every ramp. Anyone who joins after 16:24 gets the banner of that moment as soon as they are in |
| Greta's track | The ice track and the shore strip to her hut go soft at 18:00 too, or 2 minutes after the last race has ended if that is later. On a cup Sunday it is later, because the Open final starts at 15:30 and ends at about 18:18. When a race ends after 16:24, everybody there gets a 2-minute countdown of their own: "The track is going soft. Drive ashore." When that runs out they get the 18:00 banner as well (2.2) |
| Pekka | Skips his lake run that day |
| A car that sinks | Costs the usual 350 D (Tuisku 450) and comes home at 07:00 on Monday (file 03, section 8.1) |

This happens on the last evening of every winter, also when a private server's owner ends the winter early (2.7).

### 2.4 Midnight

The turn runs on the server behind the 3-second fade, in this order:

1. Every screen fades out. The server stops every vehicle, and a running race gets Greta's red flag: places count as they stand, as in a storm.
2. People, cars and things go where the table below says.
3. The land changes: ground, ice, snow, trees, sky and light. Every road goes to level 0, and the fallen tree is gone from the Radar Road.
4. The new season's first weather is there at once, without the usual 60-second blend: Rain in summer, Snowfall in winter, until 11:00.
5. The screens fade in. Vehicles start again from standing still, so nobody meets fresh snow at 100 km/h. Job and knock-out timers stood still during the fade.

| At the turn | What happens |
|---|---|
| Everybody on the server | Dry, with a full warmth bar |
| People on the lake, in the water or in a boat | They stand on the nearest shore of the mainland with everything they carried |
| People on Hauki Island | At the turn to summer the same, so nobody is cut off. At the turn to winter they stay and can walk home over the ice |
| Cars, tractors, trailers and sleds standing on the lake or on Hauki Island | They go to their own farm's yard, free, with their load. A trailer goes home also when nothing pulls it |
| Job trucks on the lake | Back in their bay at the depot, free |
| Cars that sank before midnight | Bengt brings them at 07:00 for the usual price |
| Loose things on the ice, in the water or in a rowboat | To the Lost and Found crate of the farm that owns them |
| A person or a car where a hut or the grandstand appears | The person stands beside it. The car goes home free |
| A downed player | Somebody who is down from the cold gets up. Anybody else keeps the time on their ring, on the shore if they were on the lake |
| A tow rope | Comes off when one of the two vehicles was moved |
| An open snow or grass route | Ends and pays for the share that was done |
| Mrs Aho's roof or garden, still open | Counts as done and pays. In a spring clean only that part counts as done |
| Firewood, mail, towing and scrap | Go on |
| Frozen food and drinks, frozen washer fluid and frost on the glass | Thaw at once when summer comes, and when a farm loads into summer. What the frost broke stays broken |

The lake freezes to its full thickness at once: 50 cm on the lanes and 25 cm on open ice, from the first minute of winter.

### 2.5 The first five minutes

For 5 minutes after the turn, until 07:00, nobody loses warmth, and nothing freezes: no car part, no pipe, no food and no drink.

- A farm that loads into winter gets the same 5 minutes for its cars and its house. A sunk car gets them when Bengt delivers it.
- Freeze timers start only when the 5 minutes are over (cars: file 01, section 6.2; food and drinks: file 02, section 6.1).
- Halvor's freeze note shows at once when a car has coolant that would freeze above -35 °C, or a battery below 20%. It does not wait for dusk.
- Every loaded vehicle's engine temperature is worked out and saved at the turn, so an engine that was warm in summer cools down from there.

### 2.6 Farms, joining and leaving

- A farm takes the season of the server it loads on. Its save never decides the season. It only remembers which season it saw last, so Halvor knows when to leave his first-day note (2.2).
- Someone who joins during the fade stays on the loading screen until it is over. Someone who joins later gets the season the server is in.
- Mud, snow and the fallen tree belong to the server, not to a farm.

### 2.7 Private servers

A private server remembers its season, its day and its time, and goes on where it stopped.

| Rule | Value |
|---|---|
| Saved | The season, the day (1 to 7), the time, and the night the owner has set for a turn, under the private server's own id. Nothing about any player |
| When | At 06:00 every in-game day, after each turn, when the owner uses the button below, and when the server closes |
| Not saved | The weather: the server starts with Snowfall in winter and Cloudy in summer. The heats of a cup weekend: their points are gone. Whoever is on the server when it closes, also the last player to leave, gets back the entry fee of every final that has not run, and can enter again later |
| First start, no record yet | Winter, Monday 07:30, as on a public server. The server then writes its first record |
| The record cannot be read | The server starts in winter and does not write over the record |

The owner of a private server gets a button in the server menu: "Turn the year tonight".

- Pressed before 12:00, it means tonight. Pressed later, it means tomorrow night. The button says which night it is and that the rest of the week is skipped. From Saturday 12:00 the button is off, because the year turns on Sunday night anyway.
- The 12:00 radio report announces it, and Halvor's note for the last day (2.2) comes with it. Until then the owner can take it back.
- That day counts as the last day of the season: no storm, cold snap or heatwave starts (2.1), and a winter evening gets soft ice (2.3). If the button was pressed that same morning, this begins with the 12:00 report. Weather that the radio has already announced still comes.
- The next day is Monday, day 1 of 7.
- Public servers never show the button.

### 2.8 New players and the season

New players are sent to winter servers a little more often, because the frozen first start is the heart of the game and the picture on the game page shows it. It is a small push. A friend's server or a better connection wins over it, so the first hour has to be good in summer too (section 11). After a player's first hour the push stops.

## 3. Light and weather

### 3.1 Light

| Phase | In-game time | Real length | Light level | Look |
|---|---|---|---|---|
| Early morning | 03:00 to 05:00 | 1 min 15 s | 60% rising to 80% | The sun climbs out of the mist on the lake |
| Day | 05:00 to 21:00 | 19 min 23 s | 80 to 100%, highest at 12:00 | High sun, short shadows at noon |
| Evening | 21:00 to 23:00 | 1 min 53 s | 80% falling to 60% | The sun sinks, and the light turns gold |
| White night | 23:00 to 03:00 | 2 min 30 s | 60% | A low gold sun just above the trees, long shadows, no stars |

- Weather dims the light: sunny and heatwave 100%, cloudy 75%, fog 70%, rain 65%, thunderstorm 50%. At no hour does it get darker than a white night: 60%, or 55% under cloud, fog or rain, or 50% in a thunderstorm. A winter night has 30%.
- There are no northern lights in summer.
- The sky gets a summer curve beside the winter one in file 04, section 8.4. It keeps the sun above the trees all night (13.6).
- The night clock still runs at double speed. Shops keep their hours, and people still sleep.
- Headlights help only in fog, in a thunderstorm and in dark buildings. Street lamps and yard lights come on only in fog and in a thunderstorm. The village's cars also switch their lights on in rain, as the law asks (8.7).

### 3.2 Weather types

| Weather | Coldest (05:00) | Warmest (13:00) | Wind | Visibility | In short |
|---|---|---|---|---|---|
| Sunny | 9 °C | 22 °C | 0 to 2 m/s | 2,000 studs | Dries mud and people |
| Cloudy | 10 °C | 19 °C | 3 to 6 m/s | 1,200 studs | Dries them slowly |
| Rain | 9 °C | 17 °C | 4 to 7 m/s | 500 studs | Wets people, makes mud and slippery asphalt |
| Morning fog, 06:00 to 11:00 only | 9 °C | 19 °C | 0 to 2 m/s | 300 studs | Hides the road and wets nobody |
| Thunderstorm (event) | 10 °C | 17 °C | 14 to 20 m/s, gusts to 24 | 300 studs | Section 3.4 |
| Heatwave (event) | 18 °C | 27 °C, 29 in the village | 0 to 1 m/s | 2,500 studs | Section 3.5 |

- The table gives the air on farms and roads. The temperature through the day follows the curve in file 02, section 3.1, and the zone offsets and wind multipliers are the same as in winter (file 02, section 3.4).
- Each day gets a random offset of -2 to +2 °C, except in a heatwave. That keeps the farms at 15 to 24 °C by day and 7 to 12 °C at night.

### 3.3 How often it changes

The four weather slots a day stay as they are (file 02, section 3.2). Chance of the next slot's weather, in percent:

| Now, then next | Sunny | Cloudy | Rain | Thunderstorm |
|---|---|---|---|---|
| Sunny | 50 | 30 | 12 | 8 |
| Cloudy | 30 | 30 | 25 | 15 |
| Rain | 25 | 35 | 27 | 13 |
| Thunderstorm | 30 | 40 | 30 | 0 |

- At most one thunderstorm per in-game day, at least 30 minutes between two of them, none during a heatwave, and none on a Sunday or on the last day of summer (2.1). One that breaks a limit becomes Rain.
- One sunny or cloudy morning in four is foggy.
- A simulation of 12,000 summers with these rules gives 1.7 thunderstorms a summer, or one per 4.1 in-game days. 9 summers in 100 have none, and 76 in 100 have a heatwave. Of all the time, 30% is sunny, 26% cloudy, 27% rain, 8% heatwave and 3% morning fog, and 6% falls in slots with a thunderstorm.

### 3.4 Thunderstorms

| Step | When | What happens |
|---|---|---|
| Hint | The radio report before | DJ Frosty: "Thunder likely this evening. Bring the washing in." |
| Warning | 2 minutes before | Radio chime and a storm banner with a countdown on every screen |
| Build-up | The last 30 s | The wind rises, the sky darkens, the first thunder rolls far away |
| Storm | 3 to 5 minutes | Hard rain, gale and lightning. No races and no police checks. A 30% chance of a power cut on the farms. A tree falls across the Radar Road |
| After | The rest of the slot | "Storm over" banner, then Rain and extra grass work (8.6) |

- Lightning is light and sound. It never hits a person, a car or a house. The camera shake switch in the settings also turns the flashes into a soft glow.
- A power cut stops the lamps, the barn's battery charger and the compressor until the storm ends (file 01, section 7.5). The stove still cooks.
- The fallen tree lies at one of 3 fixed places on the Radar Road. It never comes down within 100 studs of a person or a car: the game takes another place, or leaves the tree out. Cars cannot pass it; people and kick-sleds can. Anyone can chop it up with an axe, like a woodlot tree, and it gives the same 3 rounds. If nobody does, Pekka's storm run clears it about 4 minutes after the storm. The map and the radio show where it lies.

### 3.5 The heatwave

| Step | What happens |
|---|---|
| Roll | 25% chance at 12:00, Monday to Friday, at most once a summer |
| Warning | In the 12:00 report, for the next day: "Heatwave tomorrow. Fill the water bottles, and grille covers off." |
| Event | The next day from 04:00 to 20:00 (18 min 45 s). It takes the place of all other weather, so it never rains. It is 25 °C or more on the farms from about 11:00 to 15:30. At 20:00 it turns Sunny, and the next weather follows from that |
| People and cars | People get Hot (5.2) and engines run hot (6.4) |
| Worth it for | Big Mauno bites from 04:00 to 07:00 near the North reeds (8.4), and rare finds at Northpoint are 1.5 times as likely, as in a cold snap |

### 3.6 What the weather does

| Weather | Roads | People |
|---|---|---|
| Sunny | Mud dries 1 level every 4 minutes | Dry 0.01 a second outdoors |
| Cloudy, fog, and any dry night (22:00 to 06:00) | Mud dries 1 level every 8 minutes | Dry 0.005 a second outdoors |
| Rain | Mud grows 1 level every 8 minutes, up to level 1. Asphalt grips 0.8 times as well | Get damp: 0.01 wetness every 10 s, up to 0.4 |
| Thunderstorm | Mud grows 1 level every 2 minutes, up to level 2 or 3 (4.2). Asphalt × 0.8 | As in rain |
| Heatwave | Mud dries 1 level every 2 minutes | Dry 0.01 a second, and get Hot |

Jobs are in 8.6 and engines in 6.3 and 6.4.

### 3.7 Reports

The radio reports, the forecast card and the 2-minute warnings work as in winter. At 12:00 Halvor's ice report becomes his lake report: the water, the wind, which fish bite, and from Saturday the days until the ice. The board at the harbour shows the same. A forecast that reaches past the turn already shows the new season's weather.

## 4. The map and the lake

### 4.1 The ground

The map is the same land in both seasons. Only the ground, the ice and a few places change.

| Road segments (file 03, section 2.3) | Winter | Summer | Mud |
|---|---|---|---|
| V1 to V3: village streets, car park, harbour road | Gritted asphalt | Asphalt | Never |
| W1 to W10 and E1 to E10: the loop road | Packed snow | Asphalt | Never |
| X1: factory road | Old concrete under snow | Old concrete. It grips like asphalt | Never |
| S1 to S5: side lanes | Packed snow | Gravel | Up to level 2 |
| RR1 to RR3: the Radar Road | Packed snow over gravel | Gravel | Up to level 2; RR2, over Radar Hill, up to 3 |
| F1 to F8: farm lanes and yards | Packed snow | Gravel | Up to level 2 |
| D1, D2: lanes to the derelict farms | Fresh snow | Overgrown earth | Up to level 3 |
| BT: the Bog Track | Packed path over the frozen bog | Peat path with old planks | Up to level 2. The 3 soft spots are mud holes all summer (level 3), and the old fence posts lead round them as in winter |
| GT1 and GT2, new: the gravel track and the short drive to it | Snow on a field | GT1 loose gravel, GT2 gravel | Never |
| IR, FL, SS and T1: the lanes and the track on the lake | Ice | Open water | None |

Fields and lawns are snow in winter and grass in summer. The forest floor turns to moss and needles, and the shore to sand and stones.

### 4.2 Mud

Mud is road snow with another look. It uses the same number per segment, the same levels, the same drag and the same ways to get free (file 01, section 12.2).

| Level | Depth | What it is | Drag | Stuck below 5 km/h (Kettu and van) |
|---|---|---|---|---|
| 0 | 0 to 4 cm | The road's own ground | 0 | Nobody |
| 1 | 5 to 14 cm | A soft top | 0.03 | Nobody |
| 2 | 15 to 24 cm | Deep ruts | 0.08 | Nobody |
| 3 | 25 to 30 cm | A mud hole | 0.15 | Every tyre without chains |

- In mud, summer tyres count as winter tyres in file 01's table, so they drive through level 2.
- Rain stops at level 1. A thunderstorm stops at level 2, except on the segments the table above lets go to 3.
- Pushing, digging, chains, grit and a tow help exactly as in snow. Tuisku and the trucks never get stuck, and traffic keeps off levels 2 and 3.
- Pekka's storm run clears the Radar Road about 4 minutes after a thunderstorm, and then the side lanes. Everything else dries by itself.
- The van pulls a full firewood trailer only on level 0, as in winter (file 01, section 12.3).
- In the simulation from 3.3, farm lanes are at level 0 for 63% of the time, at level 1 for 28% and at level 2 for 9%.

### 4.3 The open lake

| Rule | Value |
|---|---|
| Swimming | Roblox's own swimming: 0.875 of walking speed, so 10.5 studs a second. You keep what you carry |
| Cold | Warmth falls 5% a minute in the water, so a full bar lasts 20 minutes (5.1) |
| Getting out | At any shore, jetty, ramp or boat, first time. Ice claws are not needed |
| Drinking | Hold 2 s for a handful of lake water: +8 thirst. It costs no warmth |
| Electrical parts in your hands or backpack | Lose 15% condition in the water, as in winter (file 01) |
| Cars | They sink (6.6) |
| Farm Dog | Waits on the shore or the jetty while its owner swims or rows |

### 4.4 The rowboat

| Rule | Value |
|---|---|
| Where | One at the jetty of each lakeside farm (1, 4, 5 and 8), and one at Eino's beach by the harbour. The jetties stand outside the farm plots, so the boats can be used when a farm is empty or closed to visitors |
| Who | Anyone. A boat belongs to nobody and is never saved |
| Seats | One rows. Beside them sits a passenger or 30 kg of cargo, as on the kick-sled |
| Speed | 12 studs a second, as fast as walking, and no harder |
| Safety | It never tips and never sinks |
| Going home | When it is left for 5 minutes, it returns to its jetty, and things left in it go to Lost and Found. The 5 minutes wait while somebody who came in it is on Hauki Island, at Northpoint or within 100 studs of the boat |
| At the turn to winter | It lies upside down on the shore until summer |

| Trip | Studs | Time |
|---|---|---|
| Harbour to Northpoint | 2,870 | 4 min |
| Farm 5 to Northpoint | 1,090 | 1 min 31 s |
| Farm 8 to Northpoint | 1,560 | 2 min 10 s |
| Harbour to Hauki Island | 890 | 1 min 14 s |

Motorboats are an idea for a later update.

### 4.5 What moves, goes or changes

| Place or thing | In summer |
|---|---|
| Ice Road, Fish Lane, shore strip, spruce markers | Gone |
| Pressure ridge, the Gap, all thin ice | Gone |
| Ice ramps at the harbour, Greta's hut, Northpoint and farms 1, 4, 5 and 8 | Slipways into the water, with a white line where the road ends. A jetty stands beside each of them all year |
| Eino's camp | His huts stand in a row on the beach just west of the harbour, beside a small jetty, and tape 11 comes along. The other fishing huts (Spring, Pike, Ridge and Reed) stand there too |
| Grandstand | At the gravel track, with tape 13 and the helmet cache in it. It moves overnight at the turn |
| Fires on the ice | Gone. The huts and fires on land stay lit and dry wet swimmers: the harbour hut, the Northpoint hut, Greta's hut, the creek fire and the river fire |
| Hauki Island | A real island. Tape 12 and studded tyre 2 are there for anyone who rows or swims |
| Northpoint and the church tower | Everything is where it was. The catwalk of the radar dome and the ladder in the tower are not slippery |
| Old factory, Sandvik ruin, Burnt Barn | No icy floors and no snow from the roof. The dark halls, the floor hole and the rotten hayloft stay |
| Unused farms | Tall grass, boarded windows, a cold chimney, a dust sheet over the Kettu and a full mailbox. When someone moves in, the grass drops in the same 5 seconds as the snow |
| Farm yards | A hose on the barn wall. It is frozen in winter |
| The paper map | Shows the gravel track and the jetties. The Ice Road and the ice track are not on it |

### 4.6 Looks and sounds

- Outdoors is green and pale gold. Orange still belongs to houses, headlights and the Kettu (file 00, section 10).
- The villagers wear the same clothes without fur collars, mittens and winter boots. Constable Nyberg's fur hat and Mrs Aho's knitted hat stay on, as a joke.
- Birds by day, insects in the grass, and mosquitoes by the bog at night. Mosquitoes are only a sound.
- The two moose cross at the same places and hours as in winter.

## 5. The body

### 5.1 Wet and chilly

In summer warmth falls only while you are wet. A dry player never gets cold, not even at 7 °C at night.

| Where you are | What warmth does |
|---|---|
| Dry, anywhere | It never falls. Above 15 °C it rises as in file 02 |
| Wet, out of the water | The formula in file 02, section 5.1, and never faster than 5% a minute |
| In the lake | 5% a minute, whatever you wear. Swimming gives no body heat |

- There is no cold shock, and falling in costs no energy.
- Rain wets you a little, up to 0.4. A soaked player is dry again after 100 s in the sun. Any roof keeps the rain off. The house, a car with its heater on, stoves, fires, the sauna and the wardrobe dry people as in winter.
- The words change with the season. The low stages read "Chilly", "Shivering" and "Numb", and an empty bar "Chilled to the bone". The edges of the screen turn blue with drops of water. There is no frost, no crackle of ice and no breath cloud. While you are dry, the warmth panel says "You stay warm" in place of how long you would last.
- The hidden help for new players (Rookie warmth, their first 45 minutes) counts only winter minutes.

### 5.2 Hot

Hot is a status like Wet. It has no bar of its own.

| Question | Rule |
|---|---|
| When are you Hot? | Between 05:00 and 21:00, outdoors and dry, when the air where you stand is 25 °C or more, or when it is above 15 °C and your clothes have warmth 12 or more. The starter clothes have 8 |
| What does it do? | Thirst drains 1.5 times as fast. Heat alone never knocks you out and never slows bolting |
| What ends it? | Any roof, a car, the shade of the forest or getting wet. A cold drink or an ice cream stops it for 3 minutes. Every drink is cold except coffee, tea and cocoa |
| How do you notice? | A sun icon, a pale shimmer at the edges of the screen, panting, a wiped brow, and the crew card. Quick chat gets "This heat!" |

The wardrobe writes "Too warm for summer" on an outfit of warmth 12 or more. The Starter Pack's jacket goes into the wardrobe and is not put on in summer. The Farm Dog also barks when its owner is Hot.

### 5.3 House, barn and sauna

| Place | In summer |
|---|---|
| House | Always 20 °C, with or without a fire, so it counts as a warm room. The stove is for cooking. The tap never freezes, and nothing on the porch shelf does |
| Barn and shed | The same air as outside. They count as shade, so nobody gets Hot while bolting |
| Heaters | They never cool anything. The garage heater has nothing to do, and a car's heater never aims below the air outside |
| Sauna | As in winter. With the glow on, jump into the lake or tip a bucket of cold water over yourself: +2 minutes and the badge "Hot and cold", as for rolling in the snow. Hot does not count in there, because the sauna has its own "Too hot" (file 02, section 7.4) |

### 5.4 Food, drink and clothes

| New | Price | From | What it does |
|---|---|---|---|
| Ice cream | 4 D | Mirja's shop and café | +5 hunger, +5 thirst, and it stops Hot for 3 minutes. It never melts |
| Raincoat | 60 D | Mirja's shop | Goes in the coat slot, warmth 3. Rain, and winter's wet snow, add no wetness while you wear it |

Food never spoils, in any season. Hot drinks and hot meals keep their buffs.

### 5.5 Knock-outs

The rules, the 90 seconds, the help and the bill are the same.

- Someone who is knocked out or dozes off in the water, or alone in a boat, is moved to the nearest shore, with their bag beside them. With somebody else in the boat they stay in it, so that person can help.
- A handful of lake water helps someone who fainted from thirst, as a handful of snow does.
- The newspaper gets summer headlines, such as "Farmer found asleep beside a rowboat: 'The fish were winning.'"
- Hardcore (an update after launch): its board counts winter days only, or players would collect days on summer servers.

### 5.6 Badges

| Badges | Season |
|---|---|
| Under the lights, Cold snap survivor, Frozen solid, Through the ice, Ice Cup champion | Winter only |
| Ready for winter (section 10) | Summer only. New |
| The three Hardcore badges (an update after launch) | Winter days only (5.5) |
| All others, such as Hot and cold, Big Mauno, Moose magnet and Open winner | Both |

## 6. The car

### 6.1 Tyres through the year

| Tyre | Price | Summer | Winter |
|---|---|---|---|
| Summer tyre (new in the shops) | 60 D, used 30 to 40 | Allowed, and the best | Not allowed |
| Winter tyre | 75 D, used 35 to 50 | Allowed. A little less grip, and it wears 1.5 times as fast | Allowed |
| Studded tyre | 150 D | Not allowed | Allowed, and the best on ice |
| Race studs | 160 D | Only for Open races and the way there (8.7) | The same |
| Snow chains | 60 D a pair | For deep mud | For deep snow |

- The four old tyres on the Kettu's barn wheels are summer tyres. They start with 60% tread.
- A tyre swap trades places. The tyre that comes off becomes a loose tyre with its own type and tread, so a farm can keep a summer set and a winter set in the barn.
- Swap at the workbench (5 s a wheel, file 01), or let Oskari swap all four for 40 D. Bring the other set along, for example in the van. A loose tyre weighs 6 kg, and the tyres that come off go where the others were.
- Oskari's garage is shut from Saturday 19:00 to Monday 07:00, which is just when a season ends. So on Sundays from 10:00 to 15:00 he also swaps tyres in the paddock beside the track, next to the Road Check.

### 6.2 Grip

These rows go under the grip table in file 01, section 12.1. The winter rows do not change.

| Surface | Summer tyres | Winter tyres | Studded tyres | Snow chains | Race studs |
|---|---|---|---|---|---|
| Gravel road | 0.60 | 0.54 | 0.50 | 0.50 | 0.50 |
| Loose gravel, on the gravel track | 0.40 | 0.36 | 0.33 | 0.33 | 0.55 |
| Grass, forest floor, peat, earth and sand | 0.45 | 0.41 | 0.38 | 0.45 | 0.50 |
| Mud | 0.35 | 0.32 | 0.30 | 0.50 | 0.45 |

- Asphalt and concrete grip 0.8 times as well in rain and in a thunderstorm. This uses the place of the temperature factor in file 01.
- Low tyre pressure and the limited-slip differential help on gravel, grass and mud by the same numbers as on snow.
- At level 1 or higher a segment counts as mud, whatever its ground is.
- Anyone may drive on the gravel track between races, so every tyre has a number there. Which tyres may race is in 9.2.

### 6.3 Starting

- The rules are in file 01, section 7.3. A summer engine needs little choke: about 26% at 7 °C, 10% at 15 °C and none from 20 °C. Too much choke still floods it.
- A thunderstorm multiplies the catch chance by 0.8, or by 0.4 with no bonnet. Every other summer weather multiplies it by 1.2, as mild weather does (file 01, section 7.6).
- The first start of the game works within three tries, as in winter (file 01, section 7.4). Only the choke for the first two tries differs: in summer try 1 catches with the choke within 30 of what the engine needs, and try 2 within 60.

### 6.4 Engine heat

| Air outside | A good radiator holds the engine at |
|---|---|
| Below 20 °C | 85 °C, as in winter |
| From 20 to just under 25 °C | 90 °C |
| 25 °C or more | 95 °C |

- The engine warms up to that number at the usual rates (file 01, section 7.1). When it is hotter than that, because the air has cooled or the grille cover has come off, a good radiator brings it back down by 0.5 °C a second.
- A radiator below 30% or low coolant adds 0.3 °C a second (file 01, section 8.3). From 95 °C the gauge is in the red after 50 s.
- With the grille cover left on, a warm engine gains 0.2 °C a second while the air is 20 °C or more, on every drive. Below 25 °C the gauge is in the red after 100 s, steam comes after 125 s and the engine seizes after 200 s. From 25 °C each comes 25 s earlier.
- Halvor's note on the first day of summer says so (2.2), and the car checklist shows it as well.

### 6.5 Fluids and freezing

- Nothing in a car freezes in summer. Plain water is fine in the radiator and in the washer.
- Summer oil and winter oil are equally good above 0 °C, so the cheaper summer oil will do (30 D against 45).
- Water and summer oil have to come out again before winter. Halvor says so on the last day (2.2), and his list asks for antifreeze (section 10).

### 6.6 Into the lake

- A car whose middle goes under water sinks. Everyone inside gets the 5-second "Get out!" prompt and is then in the water beside it.
- Bengt brings the car home at 07:00 with the usual water damage: 350 D for the Kettu or the van, 450 for Tuisku, 20 for a kick-sled. A job truck costs nothing, but the job fails.
- An empty car within 30 studs of the water is locked in place at once. The lock comes off when somebody of its own crew pushes, tows or drives it. A tow rope to another crew's car comes off by itself there. So nobody can push or tow somebody else's car into the lake.

### 6.7 Road Check

- Check 10, tyre type: in summer all four wheels need `tyre` 0 (summer) or 1 (winter), in winter 1 or 2 as before. `chain` is 0 in both.
- A sticker stays good through the turn. Wrong tyres afterwards cost a fine (8.7), never the sticker.
- A Kettu can become road legal in summer on its barn tyres. That puts off the winter tyres, and Halvor's list reminds the crew of them. With the discount of 8.8, four used ones cost 100 to 140 D in summer and four new ones 220.

### 6.8 Dirt and washing

A small feature that makes a summer car look used. It is the last thing we build (section 14).

| Level | Look | Effect |
|---|---|---|
| Clean | Paint | None |
| Dusty | A thin grey-brown film | None |
| Muddy | Brown splashes | Headlights shine 30% less |

- The Kettu's bonnet, doors, bumpers, headlights and rear lights each have their own level. Every vehicle has one more for the rest of its body; for the van and Tuisku that one also counts for the lights.
- 3 km on dry gravel makes a clean car dusty. 500 studs in mud, or in slush on a mild winter day, makes it muddy, the low parts first. Snow adds no dirt. Only the levels are saved, so the distance starts again from 0 when a farm loads.
- Wash a panel with the hose on the barn wall: 2 s a level, free, only in summer. Or pay Oskari 10 D for the whole car, in any season.
- Dirt stays on through the turn, so a muddy car starts the dark season with 30% less light.
- The glossary and the code call it grime, because `dirt` already means dirty engine oil.
- Nyberg does not fine dirt, and the Road Check does not look at it.
- This is a new system. The template's wash demo, which painted dirt spot by spot, is out of the repository since 22 December 2026 (row 9 of `Questions to decide.md`).

## 7. Other vehicles

| Vehicle | In summer |
|---|---|
| Valko van | Drives as in winter, on its winter tyres. Its battery is still weak |
| Tuisku | A mower takes the place of the snow blade: 25 km/h, 15 while it mows. The chains stay on. It never gets stuck |
| Snow blower (farm upgrade, 800 D) | A mower: it cuts a lawn in 30 s and rides in the van |
| Kick-sled | Four little wheels under the runners: 14 km/h on asphalt, gravel and the Bog Track, 6 on grass and earth, and 3 in mud. The chair, the load and the wax (+10%) stay. A hard hit bends a wheel instead of a runner |
| Pekka's job trucks | A mower arm on the side in place of the plow, at the same speeds |
| Police car, plow truck, bus, logging truck, Bengt's truck | Summer tyres. They drive as in winter |
| Village cars and AI race cars | Summer tyres (race studs in Open races) |
| Rowboat | Section 4.4 |
| Snowmobile (an update after launch) | Can be repaired. It drives 20 km/h on any summer ground, and in the lake it sinks like a car |

The blades, runners and tyres of the village and of the tools change by themselves at the turn. Only the tyres on your own cars are your work.

## 8. People, jobs, police and prices

### 8.1 People

| Person | In summer |
|---|---|
| Halvor | From 10:00 to 11:30 on the harbour jetty with a thermometer on a string, then the lake report at 12:00. His bench stands at the gravel track from 12:30 to 15:00 |
| Eino | At his beach camp, 07:00 to 17:00. Friday is zander night, 22:00 to 02:00 |
| Pekka | Mows the roadsides on his usual morning run, for looks. "MOWING TIME! The grass never wins. Not on my watch." He names the tallest weeds. In summer he has no lake run |
| Greta | Her hut is open from 08:00 (weekends 07:30) to 20:00 |
| Mrs Aho | Rides her kick-sled on four wheels: "Still the fastest vehicle in Frostvik." She has a garden (8.5). "Better late than never, dear." |
| Constable Nyberg | On Sundays he fishes with Eino from the beach jetty |
| DJ Frosty | "Radio Frostvik. Bad news for snowmen: plus 22 today." |

Eino's lost auger and Nyberg's lost thermos are winter quests, because both lie on the ice. In summer Eino and Nyberg say they will look when the lake freezes. Whoever found one of them before the turn can still hand it in.

### 8.2 Jobs in short

Every job keeps its id, its pay and its limit, and both versions share one limit. Changing servers to change the season gives no extra jobs.

| Job | In summer |
|---|---|
| Snow clearing (`snow`) | Grass cutting (8.3) |
| Ice fishing (`fishing`) | Lake fishing (8.4) |
| Mrs Aho's errands (`errands`) | The garden replaces the roof (8.5) |
| Firewood | The same orders and pay: Frostvik cooks on wood and stacks for winter. No cold bonus, and no limit of 1 in mild weather. The Northpoint order goes by the Radar Road, and its clock stops while the fallen tree blocks the way |
| Morning mail | The same. The storm bonus counts for thunderstorms |
| Towing, scrap, neighbours' cars | The same |

There is no extra summer job at launch.

### 8.3 Grass cutting

| Route | Pay | Needs |
|---|---|---|
| 4 lawns | 100 D | From the end of Act 1. Tuisku's mower, the mower from the snow blower upgrade, or the free hand mower that stands on every lawn |
| 6 lawns | 150 D | The same |
| Short roadside: W1 to W3 or E1 to E3 | 150 D | From Act 2. One of Pekka's 2 job trucks |
| Long roadside: W6 to W9 or E7 to E10 | 200 D | The same |

- The lawns belong to the same houses as the driveways, and the grass is personal like the snow. The hand mower works like the shovel: the same reach, speed and checks.
- On a roadside the truck's mower arm hangs on the right, and one pass in either direction cuts that stretch.
- The shares, the 10 D for a hit fence or mailbox, the 10 minutes for a truck and the co-op rule are in file 03, section 6.4.

### 8.4 Lake fishing

| Step | In summer |
|---|---|
| Gear | A rod (40 D) and bait (5 D for 10). No auger |
| Where | From a jetty, the shore or a rowboat, 6 studs from the next line |
| Bite, line and sale | As in winter (file 03, section 6.7) |

| Fish | Price | When and where in summer |
|---|---|---|
| Perch | 8 D | Any time |
| Whitefish | 15 D | 07:00 to 10:00 and 14:00 to 17:00 |
| Zander, in burbot's place | 20 D | 20:00 to 06:00. Twice the bites on Friday's zander night |
| Pike | 25 D | Near the North reeds |
| Big Mauno | 300 D, or let him go | Once per player over both seasons. In summer from 04:00 to 07:00 in a heatwave, near the North reeds. Until the heatwave is built, only in a winter cold snap |

In summer the North reeds reach 300 studs round the Reed hut's winter place (3,450, 4,600). The north shore and farm 4's jetty lie inside that circle, so nobody needs a boat for a pike.

### 8.5 Mrs Aho's garden

- If it is not raining when she phones (07:00 to 10:00), the garden takes the place of the roof errand. She asks for one of three things: mow her lawn, water the beds or pick the berries. Each takes about 2 minutes and pays the same 100 D and 2 buns. If it rains, she offers another errand.
- The weekly spring clean is garden, woodbox and shopping, for the same 120 D and 3 buns.
- Kaneli the cat hides in the sunniest place nearby.
- The side quest "The roof" has a garden version, so the attic and tape 7 can be reached in summer.

### 8.6 Weather and jobs

| Weather | Effect |
|---|---|
| Dry | Pekka offers 1 grass route |
| Rain | 2 grass routes, and cars end up in the ditch twice as often |
| Thunderstorm | No races and no police checks. Mail storm bonus. Cars end up in the ditch three times as often. Afterwards 3 grass routes at +50% for the rest of the slot |
| Heatwave | Rare finds at Northpoint × 1.5 |

### 8.7 Police

| Offence | In summer |
|---|---|
| Wrong tyres, 30 D | Studded tyres in summer and summer tyres in winter. Race studs in both seasons, but not for a driver with Greta's licence card, who needs them to get to an Open race. The first time in an in-game week is a warning, so nobody pays for driving to Oskari on the first morning |
| Lights off or broken, 20 D | Only in rain and fog, because it never gets dark. Nyberg makes no checks in a thunderstorm |
| Frosted windscreen | Cannot happen. Rain blurs the glass as snow does, and the wipers clear it |

Everything else is in file 03, section 7.

### 8.8 Prices

Clothes and tyres for the other season cost 25% less, rounded down to a full 5 D. Nothing else has a season price. The price tag shows the old and the new price.

| In summer | Price | Off-season price |
|---|---|---|
| Winter tyre; studded tyre | 75; 150 | 55; 110 |
| Winter jacket; down parka; insulated coverall | 150; 280; 170 | 110; 210; 125 |
| Trapper hat; knit hat; wool scarf | 70; 25; 30 | 50; 15; 20 |
| Wool sweater; snow trousers; felt-lined boots | 60; 110; 120 | 45; 80; 90 |
| Lined work gloves; wool mittens | 50; 25 | 35; 15 |

| In winter | Price | Off-season price |
|---|---|---|
| Summer tyre; raincoat | 60; 60 | 45; 45 |

- The old work jacket, work gloves, rubber boots, race studs and chains fit both seasons and always cost the full price.
- Bengt's used tyres get the same 25% off. His stock does not look at the season.
- The Starter Pack's text names no shop price for the jacket, because the price changes.

## 9. Races and the story

### 9.1 The gravel track

The Valkea Gravel Ring lies on land near Greta's hut, between her lane, the loop road and the shore, centred at about (5,800, 1,440). It has the shape, the length and the gates of the ice track: 900 x 560 studs, a lap of about 2,600, a chicane, a hairpin and a joker loop. At least 30 studs stay free on every side. The map chat sets the exact line and lets the creek run under it in a pipe.

- The start line, the paddock and a race board stand together on the south straight, where a short gravel drive comes in from the loop road. Players pick races at that board, and invites go to everybody near it, because Greta's hut is about 900 studs away. Her helmets and parts stay in the hut.
- Straw bales make the chicane, and low earth banks line the outside. They act like the snow walls: half crash damage, and 2 to 4 s for an AI mistake.
- The gravel is loose, and it grips summer tyres exactly as ice grips studded tyres: 0.40, and 0.55 for race studs. So the target laps, the class minimum laps (file 03, section 9.1), the AI laps and the race lengths stay as they are.
- The track never gets muddy, so laps stay comparable. Greta has nothing to clear.
- The floodlights come on at 21:00.

### 9.2 Rules for racing in summer

- Race types, classes, entry fees, prizes and the 3 paid races per work day are in file 03, section 9. Both tracks share the limit of 3.
- Tyres: summer or winter in Stock and Modified. Open also allows race studs. The 150 D studded tyre is not allowed.
- Races start from 08:30 to 19:30, also on the last day of summer. A race that still runs at midnight ends with Greta's red flag (2.4).
- A thunderstorm stops races as a blizzard does.

### 9.3 The cup weekend

A cup weekend comes round every in-game week: the Ice Cup in winter, the Gravel Cup in summer. The Gravel Cup has the Ice Cup's points, fees and prizes.

| Day and time | Gravel Cup |
|---|---|
| Friday and Saturday, 08:30 to 19:30 | Every Sprint and Elimination race counts as a heat |
| Sunday 07:00 to 08:15 | Late entry at the race board, starting from the back |
| Sunday 08:30, 12:00 and 15:30 | Stock, Modified and Open finals |

When a private server's owner turns the year in the middle of a cup weekend, the finals that are left do not run, and their entry fees are paid back.

### 9.4 The story

Everything up to the final counts in either season: podiums on gravel stamp Greta's licence card, and the Viggo race can be run on gravel. The final itself is run only on the ice, on any winter day from 08:30 to 15:30. In winter it never waits for a schedule. In summer it waits for the ice, about 3 hours at most, and the notebook counts the days. A crew in a hurry can open a private server. It is free and starts in winter.

| Halvor's note | Its summer text | Its summer goal |
|---|---|---|
| 8 | "Winter always comes back. Fill the woodshed." | The same: 40 logs on the rack |
| 18 | "A little choke, then the key. Gently." | The same |
| 23 | "Bonnet, door, bumpers, seats. Keep the rain out." | The same |
| 24 | "Good rubber on all four. Summer tyres will do until the snow." | 4 summer or winter tyres with 20% tread or more |
| 26 | "Greta races on gravel now. Buy a helmet at her hut and go and lose one. It is good for you." | The same |
| 28 | "Harness now. Studded tyres in the barn. They go on with the ice." | The harness fitted and 4 studded tyres owned |
| 31 | "The final needs ice. Be patient. I waited sixteen years." | Waits for winter |

### 9.5 Lap boards

Ice laps and gravel laps never share a board. Roblox's built-in board stays Stock laps on the ice. In summer the wall of Greta's hut shows three gravel boards (Stock, Modified and Open) in place of the ice boards, and the server reads those instead. It still reads 7 boards a minute, which is all that a server with one player may read (file 04, section 9.2). Weekend points from both cups count on the same weekly board.

## 10. Halvor's winter list

A page in Halvor's notebook with four ticks. It appears on the first morning of summer, and nobody has to do it. A farm that loads later in the summer gets it at once. The page closes at the turn: a list that is not finished by then pays nothing, and the next summer brings a new one.

| Tick | Done when |
|---|---|
| Antifreeze | The coolant in the van holds to -35 °C or colder, and in the Kettu too once it has a radiator. Ready mix does (-38 °C) |
| Winter tyres | The farm has four winter or studded tyres for the van, fitted or stored, and four more for the Kettu once it has had its "First spark" |
| Firewood | 40 logs on the rack |
| A warm coat | The farm's owner has a coat of warmth 5 or more: winter jacket, down parka or insulated coverall |

- A tick shows how things are now. It goes away again when the logs are burned, so all four have to be true at the same moment. Only the day of the last pay is saved (12.5).
- The fourth tick pays 100 D at once, split evenly between the farm's owner and the crew members who are on the server. Each of them gets the badge "Ready for winter" the first time.
- After that the page stays away until the farm has been loaded for 7 more in-game days (farm days), counted like the factory bins (file 03, section 3.4). If that moment falls in a summer, the page comes back right then. Hopping from one summer server to the next earns nothing.
- Tuisku does not count for the list.
- When the list is done, Halvor writes: "Good. Now let it snow."

## 11. The first hour in summer

The first hour (main plan, section 6) runs on the same steps. This is what differs:

| Since joining (min:s) | In summer |
|---|---|
| 0:05 | Low evening sun over the farm gate. The radio reads out the server's real temperature: "Plus 16 this evening in Frostvik." The van's battery is weak after the long winter |
| 0:10 | PULL CHOKE A LITTLE, then HOLD TO START. It works within three tries (6.3) |
| 0:20 | The gravel crunches, and the back of the van steps out a little |
| 0:45 | The note says the same: "Light the stove and eat. There is bread in your bag. The Kettu is the orange car in the barn." |
| 1:00 | The prompt at the stove is "Light the stove and put the kettle on". A packet of tea stands beside it. The lesson is the stove and the kettle. The one about warmth waits for the first winter morning (below) |
| 5:00 | The moose crosses here too |
| 20:00 | It is light outside, but the barn is dim with its doors shut, so the dashboard lights still glow |
| 25:00 | Sauna, and then the lake or a bucket of cold water |

- All 8 players share one clock, so the evening light at the gate is drawn only for the new player, like the falling snow in winter. After 45 s it blends into the server's real light.
- A new player who arrives at night gets the white night in place of the northern lights.
- Someone who played their first hour in summer learns about the cold on their first winter morning: Halvor's note "Cold bites now. Light the stove first.", with the stove prompt of the winter script.

## 12. How it is built in Roblox

### 12.1 One answer to "which season is it?"

- The server owns the season, the day and the time of the next turn, beside the clock (file 04, section 8.4). Clients read them. No system guesses the season from the weather or the date.
- Prices, jobs and parts that differ by season stand in `Shared/Data` with a winter and a summer value (section 15), and every system keeps its own numbers in the same way. A value with only one number is the same all year.
- Phase 1 has no summer, but its code already asks this one place. It is always told "winter". While a server keeps one season, nothing of the turn runs: no days left, no countdown, no soft ice and no notes for the last day. The Sunday rule stays (2.1): no storm, cold snap or heatwave starts on a Sunday, because the cup finals run that day.
- No new remote is needed: the season goes out with the clock, the card uses the banner, and the button of a private server's owner is a server setting.

### 12.2 The turn on the server

- In the two minutes before the turn, clients load the other season's textures.
- Ten seconds before midnight the server picks a spot for everyone on the lake, from a short list of places on the mainland shore, and calls `Player:RequestStreamAroundAsync` for it. The middle of the lake is further from the shore than the streaming radius. If the shore has not arrived when the fade ends, that one player's screen stays dark a little longer.
- During the fade the server takes every vehicle, stops it and hands it back at rest, as it does after a fling (file 04, section 5.6).
- The Quality controller measures the frame time again for 5 s, starting 10 s after the fade has ended, when the change is over. It only ever steps down.

### 12.3 The ground

Terrain is painted once and never repainted. Every kind of ground gets its own custom terrain slot, and at the turn each client calls `Terrain:SetMaterialSlot` once per slot to give it the other season's material and look.

| Slot | Winter | Summer |
|---|---|---|
| Loop road | Glacier: packed snow | Asphalt |
| Lanes, yards and the Radar Road | Glacier: packed snow | Ground: gravel |
| Derelict lanes | Snow | Ground: earth and weeds |
| Bog Track | Glacier: packed path | Ground: peat |
| Bog | Snow | Mud |
| Fields and lawns | Snow | Grass |
| Forest floor | Snow | LeafyGrass: moss and needles |
| Shore | Snow | Sand |
| Gravel track and its drive | Snow | Ground: loose gravel |
| Village streets; factory road | Asphalt; Concrete | The same |

- **Every kind of ground in this table gets its own slot from the first map on, also where two of them look the same in winter.** One slot cannot become two kinds of ground. The loop road and the lanes are the pair that is easiest to forget. A place has room for 41 slots of our own, and this table needs 11.
- Grip comes from the road segment first (its season's surface and its level), and off the road from the slot and the season. The material alone is not enough, because gravel, loose gravel, earth and peat are all Ground in summer. So "Mud means slush" (file 04, section 5.8) holds in winter only. Wheel rays ignore water (`RaycastParams.IgnoreWater`), or cars would drive on the open lake.
- Roblox's docs say slots work without Expanded Terrain. They do not say whether a client may restyle a slot by itself, or what a wheel ray reads on one. `chassis-test` answered the second: the ray returns the slot's base material (file 04, section 5.8). The season test answers the first, and reads the ray again after a slot is restyled.
- `Terrain.Decoration` draws the grass blades. It is off on the low tier.

### 12.4 Ice, trees, snow and far houses

- The LakeIce parts leave the world in summer and come back as they were in winter. The terrain water under them is always there.
- Things that belong to one season (snowbanks, snow caps, leaves, straw bales) carry a tag for it.
- Far models use SLIM, which bakes them in Roblox's cloud and does not allow changes while the game runs. So every building is made without snow. Where a building is seen from far away, its snow cap is a far model of its own, or distant roofs would be bare in winter. Each forest and the far shore have a winter copy and a summer copy. At the turn the server moves the caps and copies that are not needed far outside the map with `PivotTo`, which the docs allow.
- The jetties stand all year, so fewer things have to change.

### 12.5 What is saved

| Save | New |
|---|---|
| Farm | Loose tyres with type and tread, the grime levels, the farm day the winter list last paid, the season the farm saw last |
| Private server | Its own record (2.7), by `PrivateServerId`, in its own data store |
| Player | One word for matchmaking (12.7), in the player's save. Roblox reads it from there |
| Never saved | The season of a public server, mud, rowboats, the fallen tree, the heats of a cup weekend |

A vehicle's engine temperature is worked out from the air of the server it loads on, as today.

### 12.6 Live settings, test commands and what we measure

- ConfigService gets the season's length in whole in-game weeks (1 at the start), a switch that keeps every server in winter, and the chances of thunderstorms, heatwaves and fog.
- The debug panel gets: turn the year now; set the season, day and time; start or stop a thunderstorm, heatwave, fog or soft ice; set the mud level.
- Every analytics event with a free custom field carries the season, from the first playtest on, so we see how many players ever reach summer. The KO event has no free field, so its cause carries it (`warmth_summer`).
- An experiment with warmth or with the cold start reads its value only on a winter server, and we compare our own events from winter sessions only. In summer both are easy and would hide the difference.

### 12.7 Matchmaking

- The server sets the attribute `Season` with `MatchmakingService:SetServerAttribute`.
- A player attribute says "winter" by default. After the first hour of play the game writes "any" for that player. No server has that value, so the push stops.
- One custom signal compares the two with a small weight. The developer adds it on the Creator Dashboard when Phase 2 needs it. The page also asks for the data store, the key and the field that hold the player's word, and the coder chat gives the exact clicks.

## 13. The season test

This is `season-test` in file 05, section 8. It has two lists of pass lines (13.2), because the developer had no cheap phone yet on 22 December 2026. The PC list runs in week 2 of Phase 0, after the chassis test. The phone list waits for a real phone, and for the phone memory test, which sets the memory budget.

### 13.1 The question

Can a server with 8 players turn the year, on the cheap phone, without anyone losing the picture, a car or a warm body?

### 13.2 What counts as a pass

The test map has a button that turns the year. A list passes when all its lines are true after 6 turns in a row.

**The PC list: 8 players in a Studio test server.** It can be judged as soon as the test is built. If the PC cannot hold 8 player windows, 4 of the players are robots (13.4).

| # | Passes when | How it is measured |
|---|---|---|
| 1 | All 8 players see the new season when the fade ends | Each device reports when its ground, ice, trees and sky have changed. Nobody on the server may be missing, at any turn. Only the player who arrives with the third fade does not count here: line 3 checks that one |
| 2 | Everyone who was on the lake is safe on the shore: no knock-out, no bill and no lost car | Before each turn the test puts some players on the lake: on the ice and in a car in winter, in the water and in the rowboat in summer. Before each turn to summer one of them stands on the ice at least 1,100 studs from the shore. From the end of the fade until 10 s later the panel checks that nobody swims, no car is under water, everyone from the lake stands on the shore and their cars stand at the farm. On every device the picture is back at most 5 s after the fade should have ended |
| 3 | Someone who joins during or after the change sees the right season | One player leaves before the third turn, and that fade starts the moment a new player arrives. After the fourth turn one leaves and another joins |
| 4 | The wheels feel the right ground: asphalt, gravel and mud in summer, snow and ice in winter | After every turn a car drives over each ground, the lane once dry and once muddy. The panel compares the surface each wheel gets its grip from with the tables in 4.1 and 6.2 |
| 5 | No snow is left in summer, and there are no red errors | A count of things from the other season that are still on the map, and of errors on the server and every device. Both are 0 |
| 6 | You look at both and say "that is summer" and "that is winter" | You, on foot and in the car |

**The phone list: a real Android phone with 2 to 4 GB of memory, in the online test place.** File 04, section 1.2, names two such phones. Studio's phone simulator cannot stand in for one, because it is not accurate for memory (file 04, section 13.2).

| # | Passes when | How it is measured |
|---|---|---|
| 7 | The picture never hangs for more than 1 second, and it is back at 30 fps within 10 seconds | The longest time between two frames from the start of the fade until 10 s after it, and the moment the average of the last 3 seconds is 30 fps again. Before the first turn, while its player still stands on land, the phone has to hold 30 fps too. If it does not, the test map is too heavy and gets lighter first |
| 8 | After turn 6 the phone uses at most 5% more memory than after turn 2 | `Stats:GetTotalMemoryUsageMb()`, 20 s after both turns, before the next season starts to load, standing in the same place. Both turns end in winter |
| 1, 2, 5 and 6 | The same as on the PC, once more on the phone | As above. The player who stands far out on the ice is the phone's own |

- The PC list belongs to Phase 0. Phase 1 builds winter only, so it does not wait for the phone.
- No summer work of Phase 2 begins before the phone list has passed. If there is still no phone by then, the chat asks the developer what to do.
- Until the phone is there, the coder runs the whole test once on the PC with a single player and reads lines 7 and 8 there. Red on the PC is a bug to fix now, because a cheap phone will not do better. Green on the PC says nothing about the phone.

### 13.3 The test map

- 2,400 x 2,400 studs with the real streaming settings (file 04, section 8.1), so a whole streaming circle of 1,024 studs fits round the middle.
- A piece of lake of 1,200 x 2,400 studs: terrain water with 1,800 LakeIce parts of 40 x 40 studs over it, a ramp, a jetty and a rowboat.
- 1,500 studs of loop road, 600 of farm lane and 300 of Bog Track, each with its own terrain slot. Some of the lane can be set to every mud level.
- One farm yard with its buildings, 12 houses with snow caps of their own, forests in both copies as far models, snowbanks, and a grandstand that moves. The real models do not exist yet, so the coder builds simple stand-ins and saves them in the test place, because Roblox makes no far models of things that a script builds during the game. Their shapes may be plain. The ground textures are as many and as big as in the real game, for both seasons, because lines 7 and 8 measure them.
- Two cars from `chassis-test`, and both seasons' light and weather.
- The coder sets up streaming and Team Create, which far models need, and checks that the far models show before you test.
- For part 2, filled with simple models until the cheap phone has about 48,000 instances streamed in, 80% of its budget (file 04, section 13.1), with textures of 512 and 256. An empty map would pass and prove nothing.
- No jobs, money, needs or saving. On the lake only a fall into the water knocks people out, and only a sunk car costs money, so the panel looks for those two (line 2).

### 13.4 How to run it

You can do both parts alone, and part 1 needs only your PC. One run takes about 15 minutes: 6 turns, two and a half minutes apart, because every device loads the next season's textures in the two minutes before a turn (12.2).

Part 1, on your PC (the PC list):

1. Close other programs and every other Studio window. The test opens one more window for each player and one for the server, and they need a lot of memory.
2. Open the test place in Studio and connect Rojo, as the pull request says.
3. In the bar at the top of Studio, open the list of test modes and choose "Server & Clients". Set the number of clients that the pull request names, 8 or 4, and press Play (or F7).
4. Press "Start season test" in the server window. All the players walk, swim and drive by themselves. Twice a player leaves and a new one joins, so a window closes and another one opens. The test does that itself (line 3).
5. Read the panel at the end. Lines 1 to 5 are green or red.
6. Press "End Session" in any of the windows. That closes them all.
7. Press F5 to play alone. Press "Turn the year", walk and drive in both seasons, and decide line 6.

8 clients will probably not fit on your PC, which has 31 GB of memory. On 22 December 2026 a test with two players took 2.4 to 2.8 GB for each of its three windows, and your own Studio window takes 4 to 5 GB. With 8 clients that makes 26 to 30 GB, and more on a bigger map. So the coder tries 2, then 4, then 8, looks at the free memory each time, and writes the number in the pull request. With 4 clients the test puts robot players in the 4 empty places, so the server still turns the year for 8, and line 1 counts the 4 real ones. If Studio still gets very slow, press "End Session" and tell the chat.

Part 2, on the cheap phone, in the online test place (the phone list):

1. The phone memory test comes first (file 05, section 8). The coder then fills the test map as 13.3 says.
2. The chat puts the test place online after your yes and sends you the link. Open it on the phone. 7 robot players are already there. They walk and drive.
3. Press "Start season test" and put the phone down. The test moves your player by itself. Do not touch the phone until the panel shows the result.
4. Then press "Turn the year" yourself. Walk and drive in both seasons, and decide line 6 for the phone.

A full server with 8 real people comes later: from Phase 2 on, the Team Test at the end of each phase (file 04, section 15) includes one turn.

### 13.5 If it fails

| What fails | What we do |
|---|---|
| Lines 1 to 5 | It is a bug: fix it and run the test again. If Roblox itself cannot do it, take the other way that 13.6 names |
| Line 6 | Change the look together with the developer |
| Line 7: the picture hangs or stays slow | First the usual work on speed: spread the change over more frames and load textures earlier. If the phone still cannot do it, a loading screen of up to 10 seconds takes the place of the 3-second fade, and line 7 counts from the moment it goes away |
| Line 8: memory grows | Find what stays behind after a turn |
| Line 7 or 8 still fails with the loading screen | Each server keeps one season and never turns. **The chat asks the developer before it does this.** New public servers would then start half in winter and half in summer, or nobody would ever see summer, and that is part of the question |

### 13.6 What the coder also finds out

- Does `SetMaterialSlot` called on one client change only that client, and does a player who joins later need it again? If a client cannot do it, the server restyles the slots for everybody.
- What does `RaycastResult.Material` return on a custom slot after it is restyled? Before that it is the slot's base material (`chassis-test`), so a ray cannot tell two slots with the same base apart. `Terrain:ReadVoxelChannels` gives the slot's number at any spot.
- Does Studio let a new player join after one has left? The test does it by script with `StudioTestService`: `LeaveTest` on a client lets that player go, and `AddPlayers(1)` on the server brings a new one. The docs allow up to 8 simulated players in one test, and do not say if a player who has left still counts. If it does, a test with 8 clients starts with two players fewer, and those two join during and after the first turn.
- Do grass blades show on a custom slot that is made from Grass?
- Can `Lighting.ClockTime` and `GeographicLatitude` keep the sun low over the trees from 23:00 to 03:00, without moonlight or stars? If they cannot, the sun stands still at its 23:00 place and moves to the morning side at 03:00, hidden by the mist.
- Do SLIM models keep their light version after `PivotTo` moves them away and back? And when they leave the world?
- How long does the server need to take out and put back 1,800 LakeIce parts? The real lake has about 8,500.
- How much memory do both seasons' textures need on the phone for the two minutes before the turn? The highest number has to stay under the budget in file 04, section 1.2.

## 14. Build order

| Phase | Summer work |
|---|---|
| 0 | The season test: its PC list in week 2, its phone list as soon as there is a phone (13.2) |
| 1 | Winter only. Every system asks the one season answer (12.1). Every kind of ground gets its own terrain slot (12.3). Buildings are made without snow, and their snow caps are models of their own (12.4). Analytics record the season |
| 2 | Begins when the phone list of the season test has passed. 1. The calendar, the turn and the private server record. 2. How summer looks: ground, trees, light. 3. Weather, the thunderstorm and the heatwave. 4. The body, new clothes and food. 5. The car: tyres, grip, mud, starting, engine heat and the Road Check. 6. Swimming, jetties, the rowboat and cars in the lake. 7. Grass cutting with the mowers, lake fishing, Mrs Aho's garden and the kick-sled's wheels. 8. Prices, fines, the winter list and matchmaking |
| 3 | The gravel track and the Gravel Cup. Then dirt and washing, last |

- Ice fishing moves from Phase 3 to Phase 2, so ice and lake fishing are built once, as one job.
- Phases 2 and 3 get longer because of summer. By how much we know after the season test.
- If time is short, dirt and washing move to an update first, then the heatwave, then the winter list.
- From Phase 2 on, the test server is turned to summer before some of the new testers join, so the summer first hour gets tried too.
- Later ideas: motorboats, a midsummer bonfire, and a swim in Warm Spring Bay that costs no warmth.

## 15. What the summer data pull request adds

The setup pull request holds the winter data. A small pull request before Phase 2 adds the summer values to `Shared/`. Saved ids never change.

| File | Adds |
|---|---|
| `Data/Prices.luau` | `tyre_summer` 60 D (Oskari; used at Bengt's), `raincoat` 60 D (Mirja), `ice_cream` 4 D (Mirja and the café). A season on the clothes and tyres of 8.8, and the 25%. `SERVICES`: a car wash, 10 D. `FINES.SummerTyres` becomes `WrongTyres`, 30 D |
| `Data/Jobs.luau` | A summer name for `snow`, `fishing` and `errands`. The fish `zander`, 20 D, and a season on it and on `burbot`. The garden errand, and a season on it and on the roof. The winter list's 100 D |
| `Data/Parts.luau` | A loose tyre, 6 kg, that keeps its type and tread |
| `Data/PartValues.luau` | A key for dirt, `grime`: 0 clean, 1 dusty, 2 muddy, on the Kettu's bonnet, doors, bumpers, headlights and rear lights, and one for each vehicle. (`dirt` already means oil dirt.) `tyre` and `tread` also belong to the loose tyre. The highest cabin temperature `cab` goes from 30 to 40 °C. A heatwave brings it to 32: 29 °C in the village, plus the 3 °C of file 01, section 12.5 |
| `Types.luau` | The private server record, the day the winter list last paid, the last season a farm saw, and a player's word for matchmaking (12.7) |

The road segments of the map also get a summer ground and a highest mud level (4.1). The grip rows of 6.2, the weather of section 3 and the body numbers of section 5 stay with the systems that use them.

## 16. Numbers to tune

The developer said yes to the numbers marked (decided), so only the developer changes them.

| Area | Number | Start value |
|---|---|---|
| Calendar | Length of a season | 7 in-game days (decided) |
| Calendar | Soft ice strength; hours | 0.15; 18:00 to midnight (decided) |
| Calendar | Safe time after the turn | 5 minutes (decided) |
| Light | Light level of a summer night | 60% |
| Weather | Next-weather table | Section 3.3: about one thunderstorm per 4 in-game days (decided) |
| Weather | Heatwave roll; hours | 25% a day, Monday to Friday; 04:00 to 20:00 |
| Weather | Foggy mornings | 25% of sunny and cloudy ones |
| Mud | Growing | 1 level per 8 minutes in rain (to 1), per 2 in a thunderstorm (to 2 or 3) |
| Mud | Drying | 1 level per 4 minutes in sun, 8 under cloud or at night, 2 in a heatwave |
| Body | Warmth lost in the lake; most while wet | 5% a minute (decided); 5% a minute |
| Body | Hot from; clothes; thirst | 25 °C; warmth 12 above 15 °C; × 1.5 (decided) |
| Body | Cold drink or ice cream | 3 minutes |
| Boat | Speed; time until it goes home | 12 studs a second; 5 minutes (both decided) |
| Car | Grip on gravel, grass, mud, wet asphalt | Section 6.2 |
| Car | Wear of winter tyres in summer | × 1.5 (decided) |
| Car | Engine at 20 and 25 °C; grille cover | 90 and 95 °C; +0.2 °C a second |
| Car | Dusty after; muddy after | 3 km of gravel; 500 studs of mud |
| Money | Off-season discount | 25% (decided) |
| Money | Winter list | 100 D (decided), again after 7 farm days |
| Races | Loose gravel, summer tyres and race studs | 0.40 and 0.55, so ice lap times hold |
| Races | Last start | 19:30 (decided) |
| Matchmaking | Weight of the winter push | Small. Set it after looking at the share of players who reach summer |

## 17. Where answers clashed

Some of the 22 answers did not fit together, or did not fit a winter rule, when they were worked out in numbers. This is what the plan does about each of the 17 points. The developer said yes to all of them on 22 December 2026, so they are settled like the answers themselves.

| What clashed | What this file does |
|---|---|
| The ice goes soft at 18:00, after the finals. The last final ends at about 18:18 | Greta's track and the way ashore hold until 2 minutes after the last race (2.3) |
| Cars break through soft ice, and cars on the lake go home free at midnight. Every parked car would have sunk by then | Only a car with a driver breaks through. A parked car stands until midnight (2.3) |
| Lanes hold 5,000 kg, so no car would ever break through | Soft ice has a strength of 0.15 (2.3) |
| A storm moves a final to the next free hour, and winter's Sunday has none | No storm starts on a Sunday or on the last day of a season (2.1) |
| Warmth falls only when wet, but the winter formula also chills dry people below 10 °C, and summer nights are colder than that | In summer the formula runs only while you are wet (5.1) |
| Mud works like road snow, but road snow stops summer tyres first, and they should be the best in summer | In mud they count as winter tyres for getting stuck, and they grip best (4.2 and 6.2) |
| Studded tyres are not allowed in summer, but the way to the final asks for them | Owning four is enough until winter (9.4) |
| Race studs in the Open class | They stay allowed on the gravel track, because Open means anything goes, and on the road to it for drivers with Greta's licence card. The ban is for the 150 D studded tyre (6.1 and 8.7) |
| The rowboat goes home after 5 minutes, but searching Northpoint takes longer | The 5 minutes wait while somebody who came in it is on Hauki Island, at Northpoint or beside the boat (4.4) |
| The heatwave is one day, and Big Mauno bites at dawn | The heatwave starts at 04:00, so it has a dawn (3.5) |
| The winter list pays every summer, and a farm can hop to another summer server | It pays again after 7 farm days (section 10) |
| "Turn the year tonight" can be pressed too late for the ice warning | Before 12:00 it means tonight, later it means tomorrow night (2.7) |
| Dirty headlights shine 30% less, but a panel can be dusty or muddy | Only mud dims them (6.8) |
| Dirt only dims headlights, and summer needs no headlights | Dirt stays on through the turn, and winter slush makes cars dirty too (6.8) |
| Nothing in a car freezes for 5 minutes, but people could | People keep their warmth for the same 5 minutes (2.5) |
| Lake fishing is Phase 2, and ice fishing was Phase 3 | Both are built in Phase 2, as one job (section 14) |
| If servers never turn, every server would be winter | Half of them would start in summer. The chat asks first (13.5) |
