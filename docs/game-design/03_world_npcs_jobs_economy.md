# Cold Start: world, people, jobs and economy

File 03 of the design plan. Version 2, 20 December 2026. It follows the main plan (file 00) and matches file 01 (vehicles, parts, tools and their prices), file 02 (clock, weather, needs, food and clothing prices, the Health Centre) and file 04 (the Roblox build). Every number is a starting value for playtests. Section 13 lists the ones to tune.

This file gives the winter rules. What differs in summer is in file 06: the map and the lake in section 4, people, jobs, police and prices in section 8, and races and the story in section 9.

Terms used here:

- Work day: a rolling window of 25 real minutes per player, used for job limits. It is saved with the player, so changing servers does not reset it.
- Real day: starts at 00:00 UTC.
- "W 2,700" or "E 2,300": a point on the loop road, in studs from the village going west or east.
- Personal: each player or crew gets its own copy, so nobody can take it from someone else. Client side: it runs only on that player's device.
- Map coordinates (x, y): studs from the south-west corner, x east and y north. Builders turn y into Roblox's -Z.
- Next delivery: 07:00 the next in-game morning on the same server. If the owner has left, it arrives when the farm next loads, once at least 10 real minutes have passed (files 00 and 04). Orders, catalogue goods, farm upgrades and Bengt's lake recoveries all arrive this way: parts at the farm mailbox, with big parts on a pallet beside it (file 01), and vehicles in the yard.

## 1. Goals

1. Every trip has a reason. Each place sells something, pays for something or hides something.
2. Short travel. Any farm is 1.5 to 3 minutes from the village by car, and a lap of the lake takes about 5 minutes.
3. Shortcuts have a price. The Ice Road halves the trip to Northpoint but can break. The Bog Track helps walkers but traps cars.
4. Clear goals. Halvor's note always names the next step, and the job board always has paid work.
5. First money within 15 minutes of joining, at any in-game hour.
6. Nobody waits for real time. The night lasts 5 real minutes, and food, petrol, tows and the Health Centre always work. The one long wait is the story final, which needs the ice (file 06, section 9.4).
7. Soft penalties: no jail, no lost cars, no lost progress. The worst result of a job is no pay, and the worst result of a trip is a bill.

What we learned: one My Summer Car review found that 80% of an 8-hour session was driving, and tedium, travel and unclear goals appear in about 22% of its negative reviews.

## 2. The map

### 2.1 Sketch and size

One column is 100 studs and one row is 200 studs. North is up.

```
+--------------------------------------------------------------------------------+
|            =                                                                   |
|          F  =                                                                  |
|          :: ==    3      ############################       6                  |
|           :  ==   ########                           #####                     |
|            :#######            4               5          #####                |
|            ##   ==                                             #####           |
|           P#      ===h     ~~~~~~~~~~~~~~~~~~~~~~~~           ::::::J          |
|          ##          =x~~~~~~~~~~h~~~~~~~~~~~~~~~~~~~~    :::::     ##         |
|         ##         ~~~~~~~~~~~~~~x~~~~~~~~~~~~~~~~~~~   ::R          #         |
|     2   #        ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~x~  :::  ~~        ##        |
|        #       ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~++N ~~~~~~~~       ##  7    |
|       ##      ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~++++~~~~~~~~~~~~       #       |
|       #      ~~~~~^^^^^^^^^^~~~~~~~~~~~~~~~~~+++h~~~~~~~~~~~~~~~~      #P      |
|       #      ~~~~~~~~~~~~~~~^^^^^^^^^^^^x~~+++~~~~x~~~~~~~~~~~~~~      #       |
|       #      ~~~~~~~~~~~~~~~~~~~~~~~~~~~~++h^x^^^^^^^^^^~~~~~~~~~      #       |
|       #   1  ~~~~~~~~~~~~~~~~~~~~~~~~~~~++~~~~~~~~~~~~~^^^^^~~~~~      #       |
|       #       ~~~~~~~~~~~~~~~~~~~~~~~~+h+~~~~~~~~~~~~~~~~~~~~~~~    8  #       |
|       :::      ~~~~~~~~~~~~~~~~~~~~~~++~~~~~~~~oooo~~~~~~~~~~~~        #       |
|       # ::::   % ~~~~~~E.~~~~~~~~~I~++~~~~~~ooo~~~~ooo~~~~~~~          #       |
|        #  %:::%%%%%~~~~~....~~~~~~~~+~h~~x~~oo~~~h~~oo~~~~x          ###       |
|        ##%%%%:::%%%%%%~~~~~....~~~~~++~~~~~~~oooooooo~~~  h         ##         |
|     D   ##%%%%%::::%%%     ~~~.h....~++~~~~~~~~~~~~                ##    D     |
|          #%%%%%%%%::::             ...H         G                 ##           |
|          ## %%%%%%%  :::::            :         :                ##            |
|           ######         ::A::        :         :           ######             |
|          B     #####P########::::#####V################P#####                  |
|                          #                         #        :                  |
|                                                     ttttttttStttttttttttttt    |
|                                    M                ttttttttttttttttttttttt    |
|                                                     ttttttttttttttttttttttt    |
+--------------------------------------------------------------------------------+
```

Symbols: `#` loop road, `:` side roads and the Bog Track, `+` Ice Road, `.` Fish Lane, `~` lake ice, `^` pressure ridge, `x` thin ice or open water, `h` heat point, `o` ice track, `%` frozen bog, `t` sawmill woodlot, `=` river.

Letters: V village, H harbour, A Mrs Aho, B Bengt's scrapyard, S sawmill, G Greta's hut, E Eino's camp, I Hauki Island, N Northpoint, R Radar Hill, J Radar Road junction, F old Nordia factory, M Mast Hill radio mast, D derelict farms (Sandvik ruin west, Burnt Barn east), P police check sites, 1 to 8 farm plots.

Size: 8,000 x 6,000 studs (2.2 x 1.7 km at 28 cm a stud). Lake Valkea is about 5,200 x 3,400 studs. The loop road is about 20,000 studs (5.6 km) and stays 300 to 1,200 studs from the shore. The village is 700 x 500 studs and a farm plot about 300 x 260.

Five landmarks show from almost everywhere, so the paper map is enough: the church tower and the red-lit radio mast (south), the sawmill smoke (south-east), the radar dome (north-east) and the factory chimney (north-west).

### 2.2 The loop and side roads

The village is point 0, and the harbour road runs 550 studs north to the lake. Going clockwise:

| Point | Place | Side road (studs) |
|---|---|---|
| W 600 | Bog Track (rejoins at W 4,300) | 3,000 |
| W 1,050 | Mrs Aho | 150 |
| W 1,800 | Police site 1 | |
| W 2,700 | Bengt's scrapyard | 300 |
| W 3,500 | Sandvik ruin | 400 |
| W 4,600 | Farm 1 | 350 |
| W 5,900 | Farm 2 | 400 |
| W 6,500 | Police site 3 | |
| W 6,825 | Factory road | 700 |
| W 7,150 | Loop Bridge over the river | |
| W 7,500 | Farm 3 | 350 |
| W 8,800 | Farm 4 | 350 |
| W 9,650 | Top of the loop, Pine Hill | |
| E 8,800 | Farm 5 | 400 |
| E 7,500 | Farm 6 | 350 |
| E 6,650 | Radar Road junction | 2,400 to Northpoint |
| E 5,800 | Farm 7 | 400 |
| E 5,300 | Police site 4 | |
| E 4,600 | Farm 8 | 350 |
| E 3,500 | Burnt Barn | 400 |
| E 2,300 | Sawmill | 500 |
| E 1,800 | Police site 2 | |
| E 1,050 | Greta's lane | 700 |

- Speed limits: village 40 km/h, loop 80, side roads 50. The Ice Road's 40 km/h is Halvor's advice, not policed.
- Along the loop: 10 roadside wrecks (scrap), 12 ditch points (stuck cars), 8 moose crossings and about 60 roadside driveways (snow jobs), so no 2,000-stud stretch is empty.
- The Bog Track is a packed footpath over the frozen bog and the quickest way west on foot. Cars average 20 km/h and sink at 3 soft spots unless they follow the old fence posts. Tuisku never sinks.

### 2.3 Road segments, snow and plowing

Every road is split into segments. The server keeps a snow level for each one (file 04 stores it as a depth), and file 01 sets the grip of each surface.

| Level | Depth | Meaning |
|---|---|---|
| 0 | 0 cm | The segment's own surface |
| 1 | 10 cm | Fresh snow, or slush in mild weather |
| 2 | 20 cm | Deep: summer tyres stick, cars slow down |
| 3 | 30 cm | Drift: the van and the Kettu stick without chains (file 01 section 12.2) |

- Snowfall adds 1 level every 8 real minutes, and a blizzard 1 level every 2 minutes. In a blizzard, segments marked "drifts" go straight to level 3 (file 02).
- Mild weather turns any snow into slush at level 1. Clear weather and cold snaps add none.
- Sheltered segments (village streets, side lanes and the factory road) never pass level 2.
- A plow pass, Tuisku's blade or the snow blower sets a segment to 0.
- In summer the lanes, the Radar Road and the Bog Track carry mud on the same levels. The loop road is asphalt then and never gets muddy (file 06, sections 4.1 and 4.2).

| Segments | Road | Studs | Surface at level 0 | Drifts | Plowed by |
|---|---|---|---|---|---|
| W1 to W10 | Loop, village to Pine Hill going west, about 965 each | 9,650 | Packed snow | W1, W2, W3, W5, W10 | Pekka |
| E1 to E10 | Loop, village to Pine Hill going east, about 960 each | 9,610 | Packed snow | E1, E4, E5, E10 | Pekka |
| V1 to V3 | Village streets, car park, harbour road | 1,750 | Gritted asphalt | No | Pekka |
| S1 to S5 | Lanes to Mrs Aho, the scrapyard, the sawmill, Greta's hut and the depot | 1,750 | Packed snow | No | Pekka |
| RR1 to RR3 | Radar Road (file 02's forest road to Northpoint), closed in blizzards | 2,400 | Gravel under packed snow | RR2, over Radar Hill | Pekka, first after every storm |
| F1 to F8 | Farm lanes and yards | 350 to 400 each | Packed snow | Yes | The farm's crew |
| D1, D2, X1 | Lanes to the derelict farms; factory road | 400, 400, 700 | Fresh snow; old concrete | D1, D2 | Never |
| BT | Bog Track | 3,000 | Packed footpath, 3 soft spots | Yes | Never |
| IR1 to IR4 | Ice Road lane | 3,250 | Ice | Yes | Pekka |
| FL1, FL2, SS | Fish Lane; shore strip | 1,750; 950 | Ice | Yes | Pekka |
| T1 | Ice track | 2,600 | Ice | Yes | Greta, at 08:00 and after storms |

Pekka's plow is a server timeline: the server resets each segment as the timeline passes it, and every device draws the truck in the same place. He drives at 35 km/h (file 01's traffic table), and he skips segments a crew is plowing for a job.

| Plow run | Starts | Route | Real time |
|---|---|---|---|
| Morning | 05:00 | V1 to V3, then the loop clockwise (W1 to W10, E10 to E1), plowing each side lane and the Radar Road out and back as he passes | About 14 min, ends about 16:45 |
| Lake | When the morning run ends | Harbour road, SS, IR1 to IR4 and back, FL1 and FL2 and back. Lane ice never breaks, so this runs in any weather. He skips it on the last day of winter (file 06, section 2.3) | About 6 min, ends about 21:30 |
| Storm | When a blizzard ends | E1 to E7, the Radar Road (it reopens about 4 min after the storm), then the rest of the loop and the side lanes. Then he finishes the run he left | About 13 min |

So every plowed road is cleared once a day and again after each blizzard. Snowfall alone rarely lasts the 24 real minutes it takes to bury a road to level 3, so most stuck cars come from blizzards and drifts.

### 2.4 Temperature zones

File 02 gives each zone a temperature offset and a wind multiplier. They are drawn here on the same grid as the sketch: `V` village, `.` farms and roads, `f` forest, `o` open fields and the frozen bog, `L` Lake Valkea, `N` Northpoint.

```
+--------------------------------------------------------------------------------+
|ffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffff|
|ffffffffffffffffff...fffffffffffffffffffffffffffffffffffffffffffffffffffffffffff|
|fffffffffffffff.................................................ffffffffffffffff|
|fffffffffffffff.................................................ffffffffffffffff|
|fffffffffffffff.................................................ffffffffffffffff|
|fffffffffffffff.........................................NNN.....ffffffffffffffff|
|fffffffffffffff.............LLLLLLLLLLLLLLLLLLLLLLLL....NNNNNNNNNfffffffffffffff|
|ffffff.................LLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLNNNNNNNNNffffffffffffffff|
|ffff................LLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLNNNNNNNNN.ffffffffffffffff|
|ffff..............LLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLNNNNNNNLL...............fff|
|ffffff..........LLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLNNNLLLLLLLL.............fff|
|ffffff.........LLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLL............fff|
|ffffff........LLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLL...........fff|
|ffffff........LLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLL.......ooooooo|
|ffffff........LLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLL.......ooooooo|
|ffffff........LLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLL.......ooooooo|
|ffffff.........LLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLL........ooooooo|
|ooooooo.........LLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLL.........ooooooo|
|ooooooo.......ooooLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLL...........ooooooo|
|ooooooo....oooooooooLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLL.............ooooooo|
|ooooooo...oooooooooooooLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLL................ooooooo|
|ooooooo...ooooooooooooo.....LLLLLLLLLLLLLLLLLLLLLLLL.....................ooooooo|
|ooooooo...ooooooooooooo..................................................ooooooo|
|ooooooo.....ooooooooo.............VVVVVVVVVV.............................ooooooo|
|..................................VVVVVVVVVV.............................ooooooo|
|..................................VVVVVVVVVV....................................|
|.............oooooooooooooooooooooVVVVVVVVVV....................................|
|.............ooooooooooooooooooooooooo...............ffffffffffffffffffffffff...|
|.............oooooooooooooooooooooooooo..............ffffffffffffffffffffffff...|
|.............ooooooooooooooooooooooooo...............ffffffffffffffffffffffff...|
+--------------------------------------------------------------------------------+
```

| Zone tag | Offset | Wind | Shapes (x, y in studs) |
|---|---|---|---|
| Village | +2 °C | 0.6 | Box x 3,450 to 4,400, y 650 to 1,450 |
| Farms and roads | 0 | 1.0 | Everything not tagged, plus a circle of radius 200 round each farm plot |
| Forest | 0 | 0.5 | Woodlot box x 5,300 to 7,700, y 0 to 650. North strip y above 5,700. North-west x below 1,500 and y above 4,600. West strip x below 550 and y above 2,500. North-east x above 6,400 and y above 4,300. East strip x above 7,700 and y above 3,400 |
| Open fields and frozen bog | -2 °C | 1.2 | Bog ellipse at (1,650, 1,750), half-widths 700 and 600. South fields x 1,300 to 3,400, y below 700. Mast Hill, radius 300 round (3,600, 300). West fields x below 650, y 1,300 to 2,500. East fields x above 7,350, y 1,100 to 3,400 |
| Lake Valkea | -3 °C | 1.5 | Ellipse at (4,000, 3,200), half-widths 2,600 and 1,700, minus Northpoint |
| Northpoint | -6 °C | 1.5 | Polygon (5,650, 4,950), (6,500, 4,750), (6,350, 4,350), (5,800, 3,950), (5,350, 3,800), (5,250, 4,050), (5,550, 4,500) |

Where shapes overlap, the first match in this order wins: Northpoint, lake, village, farm circle, open field, forest, farms and roads. The server checks a player's zone only when they cross a border (file 02).

### 2.5 Lake routes

- Ice Road: 3,250 studs from the harbour to the Northpoint ramp, a lane 30 studs wide (section 12).
- Fish Lane: 1,750 studs, harbour west to Eino's camp.
- Shore strip: 950 studs, harbour east to Greta's hut and the ice track.
- Lakeside farms (1, 4, 5 and 8) have a ramp to the ice. Open ice has no lane.

### 2.6 Farm plots

| Farm | Gate name | Point | Type | Close to |
|---|---|---|---|---|
| 1 | Koivuranta | W 4,600 | Lakeside | Bog Track, Sandvik ruin |
| 2 | Granlund | W 5,900 | Forest | Factory |
| 3 | Vikström | W 7,500 | Forest | Factory, about 1,000 studs |
| 4 | Mäkikangas | W 8,800 | Lakeside | Factory, North reeds |
| 5 | Sjöholm | E 8,800 | Lakeside | Northpoint over the ice |
| 6 | Kuusela | E 7,500 | Forest | Radar Road |
| 7 | Strandberg | E 5,800 | Forest | Radar Road |
| 8 | Lehtonen | E 4,600 | Lakeside | Burnt Barn, sawmill |

- All 8 plots use one farm template (house, barn, shed, sauna, woodshed, power post, yard), only turned to face the lane, so a farm save loads onto any free plot (file 04). Plot centres are at the map positions of labels 1 to 8.
- Plot extras sit outside the template: lakeside plots have a shore path and an ice ramp, and forest plots have 10 more woodlot trees. Extras belong to the plot, not the save.
- Near farms are close to the village. Far farms are close to the factory or Northpoint.
- Friends in the same Roblox party get neighbouring plots when free.

### 2.7 Travel times

Assumed average speeds, slowing for bends: van 55 km/h on the loop, 30 on lanes, 40 on ice, 35 on the Radar Road. Stock Kettu 65 on the loop, 35 on lanes, 40 on ice and gravel. Both 20 on the Bog Track. Kick-sled at file 01's speeds, 14 km/h on packed snow and 20 on ice, so it is a little faster than walking on land and twice as fast on the lake. Walking 12 studs/s and 10 on ice (file 04). 1 km/h is about 1 stud/s.

| Trip | Studs | Van | Kettu | Kick-sled | On foot |
|---|---|---|---|---|---|
| Village to farm 1 or 8 (nearest) | 4,950 | 96 s | 81 s | 5.9 min | 6.9 min |
| Village to farm 2 or 7 | 6,250 | 2.0 min | 102 s | 7.4 min | 8.7 min |
| Village to farm 3 or 6 | 7,850 | 2.5 min | 2.1 min | 9.3 min | 10.9 min |
| Village to farm 4 or 5 (farthest) | 9,175 | 2.9 min | 2.5 min | 10.9 min | 12.7 min |
| Village to Bengt's scrapyard | 3,000 | 60 s | 51 s | 3.6 min | 4.2 min |
| Village to the sawmill | 2,800 | 59 s | 50 s | 3.3 min | 3.9 min |
| Village to Greta's hut (road, or shore ice) | 1,750 or 1,500 | 42 s | 36 s | 1.4 min | 2.3 min |
| Village to Eino's camp | 2,300 | 63 s | 60 s | 2.1 min | 3.7 min |
| Village to the old factory | 7,525 | 2.5 min | 2.1 min | 9.0 min | 10.5 min |
| Village to Northpoint by the Radar Road | 9,050 | 3.2 min | 2.7 min | 10.8 min | 12.6 min |
| Village to Northpoint by the Ice Road | 3,800 | 100 s | 98 s | 3.4 min | 6.2 min |
| Village to farm 1 by the Bog Track | 4,250 | 3.0 min | 2.9 min | 5.1 min | 5.9 min |
| Farm 4 to the old factory | 3,025 | 72 s | 61 s | 3.6 min | 4.2 min |
| One lap of the loop | 20,000 | 6.1 min | 5.2 min | 24 min | 28 min |

Players without a running vehicle take the bus (section 11.2).

## 3. Places

### 3.1 Opening hours

From 06:00 to 22:00 an in-game hour lasts 75 real seconds, and from 22:00 to 06:00 it lasts 37.5 s (file 02).

| In-game time | 04:00 | 06:00 | 07:00 | 09:00 | 10:00 | 12:00 | 15:30 | 18:00 | 22:00 |
|---|---|---|---|---|---|---|---|---|---|
| Real minutes after 06:00 | 1:15 before | 0:00 | 1:15 | 3:45 | 5:00 | 7:30 | 11:53 | 15:00 | 20:00 |

| Place | Open (in-game) | Notes |
|---|---|---|
| Mirja's shop | 06:00 to 22:00 every day | Night bell 22:00 to 06:00: Mirja comes down in 10 s, same prices. Wednesday is bun day (2 for 1) |
| Mirja's café | 06:00 to 20:00 every day | |
| Petrol pumps, Health Centre, bus | Always | |
| Oskari's garage | 07:00 to 19:00, Monday to Saturday | Orders by farm phone at any hour. Road Check 08:00 to 18:00, and Sunday 10:00 to 15:00 at the track paddock |
| Post office | 04:00 to 17:00, Monday to Saturday | Mail bags 04:00 to 10:00. Catalogue orders arrive at the next delivery |
| Nyberg's office | 07:00 to 09:00 | Fines and leaflets |
| Bengt's scrapyard | 07:00 to 20:00, Monday to Saturday; Sunday 10:00 to 16:00 | Land tows at any hour |
| Sawmill | 06:00 to 18:00, Monday to Saturday | |
| Pekka's depot | 06:00 to 18:00 | |
| Greta's hut | 08:00 to 16:00; weekends 07:30 to 16:00 | Races start 08:30 to 15:30 |
| Eino's camp | 07:00 to 17:00; Friday Burbot night 22:00 to 02:00 | Huts always open and heated |
| Church | 08:00 to 20:00 | |
| Factory, derelict farms, Northpoint | Always | |

### 3.2 Who sells what

Prices are in file 01 (car items, tools, services) and file 02 (food, drink, clothing, supplies), and are not repeated here.

| Seller | Sells |
|---|---|
| Mirja's shop | Most food, drinks and clothing in file 02; firewood bundles, kindling, matches, heat packs, the thermos. From file 01: battery, fan belt (20 D, Tuisku needs one in Act 1), spark plugs, oil, coolant, brake fluid, washer fluid, gear oil, bulbs, wiper blades, chains, de-icer, grit, sandbags, torch, jumper cables, shovel, scraper, tow rope, grille cover. Bait, yarn, jerry cans. Petrol and diesel at the pumps outside |
| Mirja's café | Meat pie, lunch of the day, cups of coffee, tea and cocoa, cinnamon buns, thermos fills |
| Oskari's garage | New parts, orders, tools and services (file 01). The old work jacket, work gloves, lined work gloves, insulated coverall and heat packs (file 02). Workshop upgrades (section 4.4) |
| Post office catalogue | The down parka and sleeping bag (file 02) and the home upgrades (section 4.4). All arrive at the next delivery |
| Eino's hut | Trapper hat, smoked fish, fire steel, ice claws and throw rope (file 02). Auger, rod and bait. Buys fish |
| Greta's hut | Racing helmet, 250 D (file 01's price; warmth CW 1 in file 02). Racing parts and studded tyres, once your car is road legal (file 01). Race entries |
| Bengt's scrapyard | Used parts (section 8.6). Buys scrap and parts. Tows and lake recovery |
| Sawmill | Firewood bundles, firewood orders |
| Pekka's depot | The snow blower, snow jobs |

### 3.3 Place list

| Place | Purpose and services | Loot | Hazards | Size (studs) |
|---|---|---|---|---|
| Mirja's shop and café | Section 3.2, job board, warm café | Tape 2 | None | 60 x 40 |
| Oskari's garage | Parts, orders, repairs, Road Check lane | Tape 5 | None | 80 x 50 |
| Health Centre | Wake-up after a knock-out (file 02), village bus stop at the door, free bus ticket home after a KO | Tape 6 | None | 50 x 40 |
| Post office and Radio Frostvik | Mail job, catalogue, fines by post. DJ Frosty's studio upstairs | Tape 4, stripe decal cache (loft) | None | 40 x 30 |
| Church | Tower 90 studs high | Tape 3 (tower) | Slippery ladder | 40 x 60 |
| Village car park | 10 free block heater posts, petrol pumps | None | None | 80 x 40 |
| Pekka's depot | Snow jobs, 2 job trucks to borrow, Pekka's own plow | None | Reversing trucks | 60 x 40 |
| Harbour | Start of the Ice Road and Fish Lane, warming hut, phone box, board with the daily ice report | None | Ice edge | 120 x 80 |
| Mast Hill | Red-lit radio mast and a small hut | Heavy-duty battery cache | Wind | 300 x 300 |
| Mrs Aho's house | Errands, buns, Kaneli the cat | Tape 7 (attic) | Roof snow slides | Yard 100 x 80 |
| Bengt's scrapyard | Personal shelf, scrap scale, wrecks, crane "Big Margit" | Tape 8 (bus wreck), gear knob cache | Under the crane | 300 x 250 |
| Sawmill | Firewood orders and bundles | Tape 9, studded tyre 1 cache | Logging truck | 250 x 200 |
| Greta's hut and ice track | Races, helmet and racing parts, licence, the Ice Cup | Tapes 10 and 13, helmet cache | Snowbanks | Track 900 x 560 |
| Eino's camp | Fishing gear, fish sales, 6 huts with stoves | Tape 11 | Warm Spring Bay nearby | 150 x 150 |
| Hauki Island | Sauna ruin and boathouse, no heat (its stove sank in 1979) | Tape 12, studded tyre 2 cache | Spring bay nearby | 200 x 150 |
| Old Nordia factory | Free Kettu finds and scrap (section 3.4) | Tapes 16 and 17 | Dark halls, icy floors, roof snow, a floor hole to the basement (ladder out, about 30 s) | 400 x 300 |
| Frozen bog | Bog Track, the big birch | Tape 14, hubcap cache | 3 soft spots trap cars | 1,300 x 1,100 |
| Sandvik ruin, Burnt Barn | Derelict farms, never claimable | Tape 15, studded tyre 3 and steering wheel caches, scrap | Roof snow, rotten hayloft floor (you drop one floor, no injury) | 200 x 150 each |
| Roadside wrecks (10) | Scrap, 20 to 60 kg of steel each | | Near bends | Car size |
| Radar Road and Radar Hill | Land route to Northpoint, lookout tower | Tape 18, fox-tail flag cache | Drifts; closed in blizzards | Tower 40 high |
| Northpoint | Section 12.4 | | | 700 x 600 |

Interaction points are tagged objects, one manager per tag (file 04):

| Tag | Count | Where |
|---|---|---|
| Counter | 10 | Shop, café, garage, post office, Nyberg's office, scrapyard, sawmill, Greta's hut, Eino's hut, Pekka's depot |
| JobBoard, Phone | 1; 11 | Board outside Mirja's. Phones in the 8 farmhouses, the harbour box, Northpoint and Greta's hut |
| PetrolPump, BlockHeaterPost | 4; 26 | 2 petrol (Phase 1 has one, beside Mirja's shop), 1 diesel, the Northpoint drum. 10 village posts and 2 per farm |
| BusStop | 15 | Section 11.2 |
| Mailbox, Woodbox, Driveway | 40; 24; 60 | Job pools (section 6) |
| DitchPoint, MooseCrossing, PoliceSite | 12; 8; 4 | Along the loop |
| ScrapPile, LootSpot | 19; 60 | Wrecks, derelict farms, factory, Northpoint; tapes, caches and finds |
| HeatPoint, RaceGate | 13; 10 | Section 12.3; section 9.1 |
| Scale | 1 | Bengt's scrap scale |

### 3.4 The old factory

Finds are personal.

| Spot | Find | Refresh |
|---|---|---|
| Fixed finds (file 01) | Gearbox (hall), distributor and coil (office), steering wheel (paint shop), at 60 to 80% condition | Once per farm |
| 6 parts bins | One part each from file 01's factory-bin list (oil pump, oil pan, valve cover, fuel pump, water pump, thermostat, lights, wipers, handbrake, bumpers, seats) at 20 to 50% condition. Each bin has a 70% chance of a part the farm still needs | Every 7 in-game days the farm is loaded |
| Main hall | Steel scrap, 60 to 120 kg | Every real day |
| Office | Copper wire, 3 to 6 kg | Every in-game day |
| Sealed room | Prototype twin carburettors (file 01's part, 60% condition), opened with the code from tapes 16, 17 and 19 | Once per player |

## 4. The farms

### 4.1 Shared layout

| Part | Size (studs) | Use |
|---|---|---|
| House | 40 x 30 | Wood stove and 20-log woodbox, kitchen and fridge, porch shelf, beds, wardrobe, phone with answering machine, radio, TV weather, wall map, Halvor's notebook |
| Barn | 60 x 40 | The Kettu's garage. Cold until the garage heater (file 02) |
| Shed | 30 x 20 | Tuisku, tools, kick-sled |
| Sauna | 15 x 12 | Wood-fired (file 02). Same model on every plot |
| Woodshed | 15 x 8 | Woodpile of rounds, a rack for 60 logs, chopping block |
| Woodlot | 150 x 100 | 20 trees (30 on forest plots). A tree gives 3 rounds. 2 trees grow back each in-game morning |
| Power post | | Block heater cables for 2 cars |
| Yard and gate | 80 x 60 | Mailbox (2 free newspapers a day, letters, fines and parts deliveries) with a pallet spot beside it for big parts, Lost and Found crate by the barn door, gate sign with the old family name |

### 4.2 Start kit and firewood

| Where | What |
|---|---|
| House | Stove laid with kindling and a log, 10 logs in the woodbox, a full box of matches, food for 1 day (file 02), starter clothes in the wardrobe |
| Barn | Kettu on blocks with 30 of its 55 parts (file 01), engine stand, engine hoist, parts trolley, battery charger, foot pump, work lamp, 8-slot shelf |
| Shed | Tuisku with no battery, no fan belt and an empty diesel tank (file 01), an empty 20 L jerry can, axe, kick-sled |
| Woodshed | 6 rounds on the pile, 12 logs on the rack, the firewood trailer (file 01) |
| Gate | Van with half a tank, carrying a scraper, shovel, tow rope and the adjustable wrench (file 01) |
| Wallet | 300 D |

The woodpile (file 02: a round splits into 4 logs and 1 kindling):

- At each 06:00 it refills to 6 rounds (24 logs). Big Arvid drops them off overnight.
- If the farm was not loaded at 06:00, it refills when the farm loads, if 25 real minutes have passed since the last refill.
- 24 logs a day covers the house stove (6 to 12 logs) and the sauna (3 to 5), with a little to spare. Firewood jobs need woodlot trees or bought bundles.

### 4.3 Unused plots and moving in

- Unused plots look abandoned: snow up to the windows, boarded glass, no smoke, a Kettu-shaped snow mound in the open barn, a full mailbox, no tracks and a "FREE FARM" sign. They are locked, with no entry and no loot.
- A joining player picks a free plot on the paper map. Moving in takes 5 seconds: snow slides off the roof, smoke rises and the lights come on. Players from other crews inside the plot are moved to the gate.
- When the owner leaves, the farm saves at once and stays read-only for 2 minutes, then fades back to unused (file 04).

### 4.4 Upgrades

Upgrades belong to the farm save. A crew member who pays for one gives it to the owner's farm. You take the garage heater and the snow blower home yourself; everything else is delivered and fitted at the next delivery.

| Upgrade | Price (D) | Seller | Effect | Needs |
|---|---|---|---|---|
| Garage heater | 250 | Oskari's shelf: carry it home and plug it in | Electric fan heater, no running cost. Keeps the barn at 16 °C (20 °C insulated, file 02 section 7.3), so Shivering and its bolting penalty never start while the crew works. Stops in power cuts | |
| Barn insulation | 400 | Catalogue | Heated barn reaches 20 °C | Garage heater |
| Workbench | 400 | Oskari | Rebuild kits and tyre changes (file 01), 6 small-part slots | |
| Car lift | 1,500 | Oskari | Underside bolts take 0.7 of the time (file 01) | Workbench |
| Compressor with impact gun | 1,000 | Oskari | The impact gun (file 01: 3 times as fast as your best hand tool on big bolts, in the barn) and tyre air at +0.1 bar per 0.5 s | |
| Parts rack | 350 | Oskari | Holds 4 big parts | |
| Better stove | 500 | Catalogue | 10 logs, burns a whole day, 24 °C, warm in 40 s (file 02) | |
| House insulation | 300 | Catalogue | House cools at 0.37% instead of 0.55% (file 02) | |
| Sauna stove | 200 | Catalogue | 5 logs, hot in 45 s (file 02) | |
| Extra shelves | 150 each, up to 3 | Catalogue | +8 slots each | |
| Yard light | 120 | Catalogue | Lights the yard at night | |
| Snow blower | 800 | Pekka's depot | Clears the yard and lane in 30 s. Rides in the van for driveway jobs | |

The garage heater is cheap on purpose: file 02 expects most crews to own one by their 2nd or 3rd session. Everything together costs about 6,300 D.

### 4.5 Crew permissions

File 01 leaves crew permissions to this file. They follow the main plan's table (section 8), with these details:

| Action on a farm | Owner | Crew members | Other players |
|---|---|---|---|
| Drive the farm's vehicles, fit parts, tighten bolts | Yes | Yes | No. The seat ejects them (file 04) |
| Loosen bolts and remove parts on the farm's vehicles, sell farm items or parts | Yes | Only when the owner's switch in the crew menu is on | No |
| Use the house, barn, sauna, woodpile, woodlot and storage | Yes | Yes | Warm up in the house and sauna if the owner's "Visitors welcome" switch is on (the default). No storage, logs or tools |
| Order parts and buy upgrades for the farm | Yes | Yes, with their own money. Everything belongs to the owner (main plan) | No |
| Push, tow and revive | Yes | Yes | Yes |

Turning "Visitors welcome" off moves other crews' players to the gate, as when moving in (section 4.3).

## 5. The people

Villagers speak a Nordic-sounding mumble with subtitles (file 00). They are kind and funny, never mean.

### 5.1 Main characters

| Person | Look and personality | Where and when | What they do for you | Voice and running jokes |
|---|---|---|---|---|
| Halvor Lind, 80, mentor | Tall and thin, white moustache, orange Nordia factory jacket, stopwatch on a string. Proud, warm, patient | Café 06:30 to 09:30. Checks the ice at the Spring hut 10:00 to 11:30 and gives the ice report at 12:00. Track bench 12:30 to 15:00, "just looking" at Bengt's 15:30 to 17:00, home by the church to 22:00 | Notes and hints, 200 D at "First spark", his 1979 trophy and racing carburettor after the final | Short, like his notes: "She has slept since 1982. Wake her gently." His 1979 win grows with every telling. He greets the Kettu before you. Nobody sees him deliver a note: wait in the barn at 05:00 and you doze off for 2 s |
| Mirja, about 50, shop and café | Round glasses, red apron, a pencil in her bun. Warm, fast, knows everyone's business | Shop 06:00 to 22:00, then the night bell. Café to 20:00 | Food, drink, clothing, supplies, petrol, the job board | "Battery? Thought so. You have the battery face." Answers the night bell in slippers: "You young people never sleep." |
| Oskari, about 30, mechanic | Tall, oily blue overalls, beanie. Quiet and very good | Garage 07:00 to 19:00, Monday to Saturday. Café 19:00 to 21:00. Sundays at the track paddock 10:00 to 15:00 | Parts, orders, tools, repairs, the Road Check, work clothing, workshop upgrades | Mostly "Hm.", with the meaning in the subtitle: "Hm. (That bolt is upside down.)" Eats lunch lying under cars |
| Bengt, about 60, scrapyard | Huge, grey beard, fur-lined overalls, glasses on a chain. Cheerful hoarder | Weighs himself on the scrap scale at 06:30. Yard 07:00 to 20:00, then tows all night from his truck Gudrun | Used parts, buys scrap, tows, lake recovery with his crane Big Margit | "Nearly new! Only one owner. Well, four." The radio reports his weight every morning |
| Greta Holm, about 74, Ice Cup | Small, short white hair, red 1980 racing jacket, sunglasses in all weather. Sharp, competitive, kind underneath | Hut 08:00 to 16:00. At the track all weekend | Races, licence stamps, the racing helmet and racing parts | "The tin fox runs? Bring it to my track and we will see." Calls your best lap "nearly respectable". Keeps Halvor's 1979 photo facing the wall |
| Constable Nyberg, about 45, police | Neat uniform, fur hat with badge, thermos of cocoa. Formal, polite, kind | Office 07:00 to 09:00. Checks 09:00 to 11:00 and 14:00 to 16:00, lunch at the café at 13:00. Sundays fishing with Eino | Spot checks (section 7). Side quest: his lost thermos | "Good afternoon, citizen. A short safety check. You also get a leaflet." A leaflet for everything ("Leaflet 12: You and the moose"). He never drives his 1971 estate car over 90 km/h |
| Mrs Aho, 85, neighbour | Tiny, purple knitted hat, huge fur boots, always on her kick-sled. Fierce and generous | Phones errands 07:00 to 10:00. Café 10:00 to 11:00, church 15:00 to 16:00, home to 21:00 | Errands paid in daler and cinnamon buns | Calls you by your plot's old family name: "Young Granlund! You have grown." Her kick-sled is "the fastest vehicle in Frostvik". Her cat Kaneli sits in the warmest spot, often your engine bay |
| Eino, about 70, ice fisher | Giant fur hat, round red face, huge mittens. Slow and patient | Camp 07:00 to 17:00. Friday Burbot night 22:00 to 02:00. Keeps the hut stoves lit | Fishing gear, ice safety gear, the trapper hat, smoked fish. Buys fish | Whispers: "Shh. The perch are listening." Names every fish, and swears Big Mauno is "as long as your van" |
| Pekka, about 24, plow driver | Orange hi-vis jacket, headphones, big grin. Loud and happy | Plow runs (section 2.3). Snow jobs by phone from his cab. The depot is self-serve 06:00 to 18:00 | Snow jobs, job trucks, the snow blower | "PLOW TIME! The snow never wins. Not on my watch." Names snowdrifts. Phones Frosty with requests. Gets stuck in the bog |
| DJ Frosty, Radio Frostvik | Never seen: a big-hatted shadow behind the frosted studio window. Cheerful weather nerd | On air 06:00 to 24:00, then night tapes | Weather, warnings, the ice report, job news, music, tape hints | "Radio Frostvik. Bad news for your nose: minus 28 tonight." The weather horn before every warning. Bad snow jokes |

People move between places off-screen. They leave when no player is within 150 studs and appear at the next place on time.

### 5.2 Small extras

| Name | Role | Detail |
|---|---|---|
| Ritva | Sawmill boss | Gives firewood orders. Counts everything twice |
| Mr Sjöberg | Postmaster | Stamps every letter twice "to be sure" |
| Nurse Kaija | Health Centre | Calm. A smiley sticker on every bill |
| Saga and Nils | Bus drivers | Saga sings along to the radio by day. Nils drives at night, never speaks, always waves |
| Big Arvid | Logging truck driver | Takes the whole road on bends, always waves |
| Viggo Holm | Greta's grandson, 19 | Sawmill in the morning, track in the afternoon. Polite and fast, says sorry after overtaking |
| Old Gunnar and Lilla | The two moose | Gunnar has a crooked antler |

## 6. Jobs

### 6.1 Rules for all jobs

Jobs come from Mirja's job board, the farm phone, the giver in person and the radio. A pencil mark on the paper map shows where to go.

Many crews at once:

- Job offers are personal: each crew sees its own cards.
- Shared things, such as a stuck village car or a job truck, go to the first crew that accepts. Others see "taken".
- Mailboxes, woodboxes, driveways and scrap piles come from big pools. Each job books its own, and their snow and scrap are personal, so crews never fight over one pile.
- Every step ends in something the server can check, shown in each job's steps. Pay always comes from the server's table (file 04).

Crew pay rule: each extra helper adds 50% to the total pay, which is split equally. A helper counts if they stayed within 200 studs of the job for half its time, or did at least 20% of its actions. Fish and scrap sales are personal and not split.

| Crew size | Total pay for a 200 D job | Each player |
|---|---|---|
| 1 | 200 | 200 |
| 2 | 300 | 150 |
| 3 | 400 | 133 |
| 4 | 500 | 125 |

- Lateness and failure lower pay but never below zero. An abandoned job returns to the board after 60 s. There is no reputation to lose.
- Starter job: every new player's first job works at any hour: 6 village mailboxes, or 1 firewood bundle from the woodshed to the Health Centre. It pays 80 D and takes about 3 minutes. The server checks three steps: you take it at Mirja's board; you post 6 letters at the listed mailboxes, or carry 1 bundle into the Health Centre's woodbox; and you get 80 D after at least 90 s.
- Jobs that use your own car (file 01 leaves this rule to file 03): no sticker is needed and the job pays in full, so a half-built Kettu can earn its own parts. Nyberg's checks still apply on public roads (section 7). Two exceptions: races need the sticker (Greta checks it), and Mrs Aho will not ride in a car without one ("I am 85, not foolish").

| Job | Giver | Unlocks | Solo pay (D) | Real time | Limit per work day |
|---|---|---|---|---|---|
| Firewood | Ritva | After the starter job | 150 to 250; Northpoint 400 | 6 to 10 min | 3 orders |
| Snow clearing | Pekka | Driveways after Act 1, roads in Act 2 | 100 to 200 | 6 to 8 min | 3 routes |
| Morning mail | Mr Sjöberg | After the starter job | 120, plus 30 on time | 4 to 6 min | 1 round per in-game day |
| Towing and rescue | Bengt | After the starter job | 80 to 150 | 3 to 5 min | 6 tows, 3 paid rescues |
| Ice fishing | Eino | Talk to Eino | 50 to 150 a trip | About 10 min | 15 fish at full price |
| Scrap | Bengt | Halvor's note 6 | By weight | Any | 500 D at full price |
| Mrs Aho's errands | Mrs Aho | Her first call | 60 to 120, plus buns | 3 to 6 min | 2 errands |
| Neighbours' cars | Oskari | Road legal and the [MECHANIC] update | 200 to 400 | About 10 min | 2 cars |

### 6.2 Weather and jobs

| Weather (file 02) | Effect on jobs |
|---|---|
| Clear and very cold | Firewood +20% below -20 °C |
| Snowfall | Pekka offers 2 snow routes instead of 1 |
| Blizzard | No races and no police checks. Mail storm bonus. Stuck cars 3 times as often. The Radar Road closes. Afterwards: 3 snow routes at +50% for the rest of the weather slot |
| Mild | Only 1 firewood order per work day. Slush on the roads. Open ice holds only people, kick-sleds and snowmobiles (section 12.2) |
| Cold snap | Firewood +50%. Northpoint rare finds ×1.5 |

### 6.3 Firewood

| Step | Player | Server check |
|---|---|---|
| 1 | Takes Ritva's order card: customer, bundles, deadline | Order booked to the crew |
| 2 | Makes bundles of 6 logs: splits rounds at the chopping block and ties them, or buys bundles at the sawmill or Mirja's | Bundle items exist |
| 3 | Drives them to the customer and stacks each bundle in the woodbox | Bundle stored in that order's woodbox. Pay comes with the last one |

| Order | Bundles | Pay (D) | Time |
|---|---|---|---|
| Small | 2 | 150 | 6 min |
| Medium | 3 | 200 | 8 min |
| Large | 5 | 250 | 10 min |
| Northpoint warming hut, over the Ice Road (from Act 2, 1 per work day) | 3 | 400 | 10 min |

- Tip +15% if delivered within 6 real minutes. Weather bonuses in section 6.2.
- After 12 real minutes, -25%. After 24 minutes the order is cancelled, with no other penalty.
- 24 customer woodboxes: village houses, the Health Centre, the church, Mrs Aho, sawmill cottages, roadside cottages and Northpoint.
- Co-op: one splits, one carries, one drives.

What we learned: My Summer Car paid per piece and players exploited it, and My Winter Car charged for every late hour. We pay per order, cap the orders and never charge for lateness.

### 6.4 Snow clearing

Driveways: Pekka marks 4 or 6 driveways within 1,500 studs of your farm, because Tuisku drives at 25 km/h and plows at 15 (file 01). Clear them with Tuisku's blade, the snow blower or a shovel, pushing the snow onto the marked heap.

Roads (from Act 2): borrow one of Pekka's 2 job trucks at the depot, plow a loop section between the snow poles at 20 to 40 km/h, and park the truck back in its bay.

| Step | Player | Server check |
|---|---|---|
| 1 | Accepts a route from Pekka or the phone | Route booked. For roads, a truck is assigned |
| 2 | Clears each driveway, or plows the section with the blade down | Snow cells cleared per driveway; studs plowed per segment |
| 3 | Ends the route (driveways), or parks the truck in its bay (roads) | Truck in the bay. Pay from the share cleared |

| Route | Pay (D) |
|---|---|
| 4 driveways | 100 |
| 6 driveways | 150 |
| Short road section: W1 to W3 or E1 to E3, about 2,900 studs | 150 |
| Long road section: W6 to W9 or E7 to E10, about 3,850 studs | 200 |

- Pekka offers 1 route per crew on clear days, 2 in snowfall, and 3 after a blizzard at +50% (file 02).
- 90% cleared or more gives full pay, 70 to 89% gives 75%, below 70% gives 50%.
- Each mailbox or fence hit costs 10 D, at most 30 D. The truck has 2 spare shear pins (file 01). With none left, the blade stops and the job pays for what was cleared. The truck is the village's, so there is no repair bill.
- A truck not back within 10 real minutes ends the job, paying for what was cleared. If both trucks are out, Pekka offers driveways.
- Co-op: one drives, the others shovel the corners the blade cannot reach.
- In summer this job is grass cutting (file 06, section 8.3).

### 6.5 Morning mail

The window is 04:00 to 10:00. 04:00 to 06:00 is 2 night hours of 37.5 s (75 s), and 06:00 to 10:00 is 4 day hours of 75 s (300 s): 375 s in all, about 6 real minutes. A solo round of 4 to 6 minutes fits if the player starts within the first minute or two.

| Step | Player | Server check |
|---|---|---|
| 1 | Picks up the bag at the post office counter, 04:00 to 10:00, Monday to Saturday | Within 10 studs of the counter, time in the window, no round taken today |
| 2 | Sees 12 mailboxes and 2 parcels on the map, from a pool of 40, avoiding other crews' routes where possible | Route list saved for the crew |
| 3 | Posts at each mailbox, on foot or from a passenger seat within 20 studs below 20 km/h | Mailbox on the list, distance, speed |
| 4 | Carries each parcel to its door | Parcel stored in the door box. Pay comes with the last delivery |

| Finished | Pay (D) |
|---|---|
| By 10:00 | 150 (120 plus 30 on time) |
| 10:00 to 12:00 | 120 |
| Not done by 12:00 | 8 per delivery made, and the round ends |

- Storm bonus: +50 D if a blizzard blows while you carry the bag, and the 10:00 deadline moves back by the storm's length.
- About 3 minutes for 2 players: one drives, one posts from the window. A round done by 08:30 earns the "Early bird" badge.

### 6.6 Towing and rescue

| Step | Player | Server check |
|---|---|---|
| 1 | Accepts a call from the board, phone or radio: "A car is in the ditch at the church bend." | Call booked to the crew |
| 2 | Drives there | Within 30 studs of the car |
| 3 | Hooks the rope to both cars, holding 2 s at each hook | Rope joins the two cars |
| 4 | Pulls slowly (the rope snaps above 40 km/h, file 01). For "to the garage" calls, tows the car to Oskari's while the villager steers | Car upright within 5 studs of a road point, or inside Oskari's yard |

| Call | Needs | Pay (D) |
|---|---|---|
| Shallow ditch | Any car and a tow rope | 80 |
| Deep ditch | The van, Tuisku or a plow truck. A deep ditch counts the stuck car twice for file 01's 60% weight rule, so the Kettu is too light | 120 |
| Tow to Oskari's | Tow rope | 150 |
| Rescue another crew's car | Pull it out or tow it | 80, paid by the game (file 00) |

- Rescue rules: the car was stuck at least 20 s and moved at least 30 studs. At most 3 paid rescues per work day, the same two players once per real hour, and never your own crew.
- A call left for 5 minutes after booking returns to the board, with no penalty. A snapped rope only needs hooking again.

### 6.7 Ice fishing

| Step | Player | Server check |
|---|---|---|
| 1 | Eino's lesson "First fish" lends a rod. Then buy an auger (80 D), a rod (40 D) and bait (5 D for 10) | Gear owned |
| 2 | Drills a hole (5 s) or uses one of Eino's 6 huts | Ice of 20 cm or more, 6 studs from other holes |
| 3 | Waits 10 to 40 s, taps within 1 s of the float dipping, keeps the line in the green band for 5 to 10 s | Bite timer and catch rolled on the server |
| 4 | Sells to Eino (all fish) or Mirja (perch and whitefish). The bucket holds 12 | Fish removed in the same step as the payment |

| Fish | Price (D) | When and where |
|---|---|---|
| Perch | 8 | Any time |
| Whitefish | 15 | 07:00 to 10:00 and 14:00 to 17:00 |
| Burbot | 20 | At night; twice the bites at Friday Burbot night |
| Pike | 25 | Near the reeds, where the ice is thin |
| Big Mauno | 300, or release him for a badge and Eino's lucky lure | Once per player, at dawn (07:00 to 08:30) in a cold snap near the North reeds |

A relaxed 10-minute trip earns 50 to 150 D. Each crew member fishing within 30 studs adds 10% to everyone's bite rate, at most +30%. After 15 fish in a work day, prices halve. In summer this job is lake fishing, without the auger (file 06, section 8.4). The [SNOWMOBILE] update adds a fishing contest.

### 6.8 Scrap

| Step | Player | Server check |
|---|---|---|
| 1 | Finds scrap at the derelict farms, roadside wrecks, factory and Northpoint. It shows a rusty outline within 10 studs | Pile not yet taken by this player |
| 2 | Carries small pieces, or loads big ones into a vehicle | Scrap items with a weight |
| 3 | Drops them on Bengt's scale, or drives onto it | Items on the scale, removed in the same step as the payment |

| Material | Price |
|---|---|
| Steel | 1.2 D per kg |
| Aluminium | 3 D per kg |
| Copper | 6 D per kg |
| Old battery | 15 D each |

Wrecks and derelict farms refresh every in-game morning, the factory and Northpoint piles every real day. All piles are personal. A van load is worth 200 to 350 D. Bengt pays full price for the first 500 D per work day, then 25%.

### 6.9 Mrs Aho's errands

She phones from 07:00 to 10:00, or waves you down in the village. Each errand ends in a server check: items in her pantry, bundles in her woodbox, roof snow cells cleared, Mrs Aho dropped inside the destination, the cat tapped, or the parcel on the post office counter.

| Errand | What you do | Pay |
|---|---|---|
| Shopping | Buy 3 items on her list at Mirja's, with her money | 60 D + 1 bun |
| Woodbox | Fill her woodbox with 2 bundles | 90 D + 2 buns |
| Roof | After snowfall, shovel her roof (about 2 min) | 100 D + 2 buns |
| Ride | Drive her to the café or the Health Centre in a car with a valid sticker. She comments on your driving | 70 D + 1 bun |
| Kaneli | Find her cat in the warmest place nearby | 60 D + 3 buns |
| Parcel | Take a parcel to the post office | 60 D + 1 bun |
| Spring clean, once per in-game week | Roof, woodbox and shopping in a row | 120 D + 3 buns |

In summer her garden takes the place of the roof (file 06, section 8.5). The crew rule splits the daler, and every crew member gets the buns. Lateness has no penalty: "Better late than frozen." After 2 errands in a work day she says: "That is enough for today, dear. Go and eat something."

### 6.10 Neighbours' cars (update)

| Step | Player | Server check |
|---|---|---|
| 1 | Takes Oskari's overflow job: "Lina's Kettu will not start." | Job booked |
| 2 | Drives to the car or tows it to the barn, and finds the fault with the update's tools (file 01) | Player within 30 studs of the car, or the car in the barn; diagnosis used on the faulty part |
| 3 | Fits the part: Oskari's voucher for a new one, or a used part from your shelf for +50 D | Part record installed on that car |
| 4 | Starts the car, test-drives 500 studs and returns it | Engine started, 500 studs driven, car in the owner's yard |

Pay is 200 to 400 D for about 10 minutes, and the crew rule applies. A wrong fix shows "still broken" and you try again. Giving up returns the car to Oskari ("Hm.") with no pay.

## 7. Police

Constable Nyberg runs spot checks. There is no jail, no chase and no taking of cars. What we learned: jail and police caused 5.6% of My Summer Car's negative reviews.

| Rule | Value |
|---|---|
| When | 2 checks per in-game day, 09:00 to 11:00 and 14:00 to 16:00 |
| Where | 1 of the 4 P sites at random. Frosty hints: "Nyberg's thermos was seen near the sawmill." |
| Never | On Sundays (he fishes with Eino), below -25 °C ("Nobody should be out in this. Including me."), or in blizzards (file 02) |
| Who is stopped | Every car without a valid sticker (file 01: the Kettu before its Road Check, the van after its first 30 in-game days), any car with an obvious fault, and 1 in 3 other cars. Tuisku, the kick-sled and the snowmobile need no sticker |
| How long | About 20 s: stop in the cone box, he checks 2 to 4 things and gives the result |
| Server check | The car is inside the stop zone and below 5 km/h. Offences come from the server's own state: sticker, radar speed, lights, tyres, frost, seats and exhaust |

| Offence | Fine (D) |
|---|---|
| No valid sticker | 60, plus a "drive home" slip so you are not fined for it again that day |
| Speeding up to 20 km/h over (radar 150 studs before the stop) | 25 |
| Speeding more than 20 km/h over | 50 |
| Lights off or broken in the dark (15:30 to 08:30) or snowfall | 20 |
| Wrong tyres on the road: summer tyres, or race studs without Greta's licence card (in summer: file 06, section 8.7) | 30 |
| Very loud exhaust: none, or straight-through (file 01) | 25 |
| Riders outside seats (roof, cargo bay, tractor hitch) | 15 each, at most 45 |
| Windscreen frosted over | 20 |

- The first offence of each type in an in-game week is a warning with a leaflet.
- Fines are capped at 150 D per player per work day.
- A car driving to a booked Road Check carries Oskari's test-drive card and is not fined for the sticker.
- Pay on the spot, or the fine goes on your slate (section 8.1).
- A clean check earns a smile, a leaflet and a step toward the "Clean check" badge.

Driving off: Nyberg does not chase. The fine doubles and arrives in your mailbox the next morning, and at 07:30 he visits your gate with the leaflet "Stopping is quicker". After 3 drive-offs in an in-game week, he checks every car on your farm at the gate the next morning.

## 8. The economy

### 8.1 Price list

The currency is the daler (D), never sold for Robux (file 00). Car parts, tools, services and the Road Check (150 D, a sticker for 30 in-game days) are in file 01, and food, clothing and supplies in file 02. Fines, race fees, upgrades and job pay are in their own sections.

| Item | Price (D) | Notes |
|---|---|---|
| Petrol | 2.5 a litre | Village pumps, any hour. One button, "Fill up", fills the tank |
| Diesel | 2.2 a litre | Tuisku |
| Jerry can, 20 L, empty | 40 | Mirja's. In Phase 1 a full one with 10 L is coming instead |
| Northpoint fuel drum | Free | 10 L per player per in-game day |
| Bus | 10 | Free from the Health Centre after a KO |
| Land tow by Bengt | 150 | He arrives in about 1 minute and takes the car and crew to your farm or Oskari's. The Tow Truck product (29 Robux) and the Starter Pack's 2 tow calls do the same at no daler cost, because they were paid with Robux |
| Lake recovery | 350 light (Kettu, van, snowmobile), 450 Tuisku (file 01), 20 kick-sled | At the next delivery, to your yard, with water damage (file 01). Robux cannot skip it |
| Lake recovery, job truck | 0 | Pekka gets it back, but the job fails and you cannot borrow a truck until the next 07:00 |
| Health Centre bill | 10% of cash, at least 20, at most 250 | With less than 20 D it takes what you have. Never a debt (file 02) |
| Hold a part at Bengt's | 10% of its price | Keeps it 1 real day, at most 2 holds |
| Village block heater posts | Free | File 01 leaves the fee to file 03. Free, because a fee would be a fiddly charge for a 12-stud cable, and free posts give players a reason to park and meet in the village. They also keep working in power cuts (file 01) |
| Deliveries | Free | At the next delivery |

The slate: if you cannot pay a tow, a lake recovery or a fine, the rest goes on your slate, at most 500 D. Half of each job payment goes to the slate until it is clear. Cash never goes below zero, and Health Centre bills never go on the slate. When the slate is full, Bengt tows only for cash. The free Unstuck button, a crewmate's rope and the bus still work.

Rewarded video ads (main plan section 11), if the game qualifies: one ad gives a free tow call or 10 minutes of 10% higher job pay, at most 3 ads a real day.

### 8.2 Money in and out

| Money in | Typical |
|---|---|
| Jobs | 350 to 500 a session while also building; 700 to 1,000 in a session of only jobs |
| Scrap and fish | 0 to 200 a session |
| Selling parts to Bengt | 20% of the new price × condition, at least 5 (file 01) |
| Race prizes | 70 to 2,500, from Act 4 |
| Story gifts | 200 at "First spark" and 2,500 for the final, per farm |
| Side quests | 50 to 300 each, once |
| Daily favour | +100 on the first finished job of each real day |
| Reviving another crew's player | 15, at most 3 a real hour (file 02) |
| Rescuing another crew's car | 80, at most 3 a work day |

| Money out | Typical |
|---|---|
| Kettu parts (file 01) | 3,525 on the cheap path with finds; 6,490 all new |
| Tools (file 01) | 270 for the socket set and ratchet |
| Food (file 02) and petrol | Food 30 to 50 a day. Petrol 15 to 25 a day at file 01's game-scale fuel use (Kettu 0.8 L per km, van 1.1) |
| Road Check renewals (file 01) | 150 per car every 30 in-game days (12.5 hours of play), including the van from its 31st day |
| Farm upgrades | Up to about 6,300 |
| Racing gear and upgrades (file 01) | 2,250 to 4,000 for the Ice Cup |
| Race entries | 10 to 250 each |
| Bad luck: tows, recovery, bills, fines | 0 to 400 on a bad day |

A focused solo session of only jobs: the mail by 10:00 (150), the Northpoint firewood order (400) plus scrap there (about 150), and two tow calls (200). That is 900 D, or 1,000 with the daily favour.

### 8.3 Solo balance

One session is 25 minutes, about one in-game day, with about half of it on jobs. Living is food and petrol: 55 to 65 D at file 01's game-scale fuel use. Spending covers parts, tools, gear, upgrades, fees and bills. Parts follow file 01's cheap path: the 120 D battery in session 1, then 1,615 D plus 150 D of fluids in Act 2 (file 01 counts the battery here too, making 1,735 D), then 1,790 D plus the 150 D Road Check in Act 3. That is 3,525 D of parts in all. The table leaves out the daily favour and side quests, counts only 2 tape caches (2 studded tyres) and assumes no Robux purchases (the Starter Pack's socket set would save 120 D).

| Session | Jobs | Other in | Living | Spending | Balance | What happens |
|---|---|---|---|---|---|---|
| Start | | | | | 300 | |
| 1 | 230 | 0 | 55 | 120 | 355 | First pay by minute 14 (starter job). Kettu battery |
| 2 | 430 | 0 | 65 | 184 | 536 | Tuisku: battery, fan belt, 20 L of diesel. Act 1 done |
| 3 | 380 | 0 | 65 | 370 | 481 | Garage heater, socket set |
| 4 | 400 | 120 | 65 | 400 | 536 | Pistons, oil pump, head gasket. Scrap |
| 5 | 350 | 150 | 65 | 300 | 671 | Carburettor, plugs, manifold. Factory: gearbox, distributor, steering wheel |
| 6 | 420 | 0 | 65 | 450 | 576 | Clutch, starter, water pump, thermostat. Health Centre bill |
| 7 | 380 | 200 | 65 | 365 | 726 | Driveshaft, fuel system. Northpoint: alternator and scrap |
| 8 | 450 | 0 | 65 | 300 | 811 | Radiator, ratchet |
| 9 | 380 | 200 | 65 | 150 | 1,176 | Fluids. "First spark" at 3.75 h, Halvor gives 200 |
| 10 | 420 | 0 | 65 | 265 | 1,266 | Brakes |
| 11 | 450 | 0 | 65 | 220 | 1,431 | Exhaust, rear shocks. First drive |
| 12 | 400 | 120 | 65 | 380 | 1,506 | Front corner, lights. Fine for no sticker |
| 13 | 450 | 0 | 65 | 600 | 1,291 | Wipers, windscreen, workbench |
| 14 | 420 | 100 | 65 | 615 | 1,131 | Bonnet, door. The van goes through the ice: recovery |
| 15 | 480 | 0 | 65 | 840 | 706 | Bumpers, seats, better stove |
| 16 | 450 | 120 | 65 | 330 | 881 | Winter tyres. Fails the first Road Check |
| 17 | 400 | 0 | 65 | 30 | 1,186 | Re-check. Road legal at 7.1 h |
| 18 | 450 | 0 | 65 | 290 | 1,281 | Helmet. First Stock race |
| 19 | 400 | 70 | 65 | 380 | 1,306 | 2 Stock races, one podium. House insulation |
| 20 | 350 | 350 | 65 | 80 | 1,861 | 2 Stock races, 2 podiums: licence |
| 21 | 450 | 0 | 65 | 700 | 1,546 | Harness, exhaust header |
| 22 | 500 | 250 | 65 | 380 | 1,851 | 2 studded tyres (2 more from tapes). Modified race, 2nd |
| 23 | 500 | 0 | 65 | 700 | 1,586 | Sport camshaft |
| 24 | 450 | 0 | 65 | 980 | 991 | Limited-slip differential. Modified race |
| 25 | 400 | 420 | 65 | 80 | 1,666 | Beats Viggo: Ice Cup ready at 10.4 h |
| 26 | 200 | 2,500 | 65 | 0 | 4,301 | Wins the final at 10.8 h |

Totals: jobs 10,590, other income 4,600, living 1,680, spending 9,509. Act 4 costs 3,290 D for gear, upgrades and race entries (plus 300 D of house insulation), inside file 01's 2,250 to 4,000. The player keeps 700 to 1,900 D through Acts 3 and 4, room to buy some parts new and save time. Milestones: "First spark" at 3.75 h, road legal at 7.1 h and Ice Cup ready at 10.4 h, inside the plan's 3 to 4, 6 to 8 and 10 to 12 hours.

### 8.4 Crew of 3 balance

Money is the three players' cash added together; each starts with 300. The crew buys new parts to save time (2,510 D in Act 2 and 2,800 D in Act 3: file 01's new prices less the free finds) and the big tools early. After the story it rebuilds the second and third members' farms (B and C).

| Session | Jobs | Other in | Living | Spending | Balance | What happens |
|---|---|---|---|---|---|---|
| Start | | | | | 900 | |
| 1 | 900 | 0 | 150 | 554 | 1,096 | Kettu battery, Tuisku, garage heater. Act 1 done |
| 2 | 1,100 | 0 | 150 | 875 | 1,171 | Socket set, ratchet, new pistons, oil pump, gasket |
| 3 | 1,150 | 250 | 150 | 1,110 | 1,311 | Carburettor, plugs, manifold, clutch, workbench. Factory trip |
| 4 | 1,150 | 200 | 150 | 955 | 1,556 | Starter, cooling, driveshaft, fuel. Northpoint trip |
| 5 | 1,100 | 200 | 150 | 1,390 | 1,316 | Radiator, fluids, compressor. "First spark" at 2.1 h |
| 6 | 1,200 | 0 | 150 | 710 | 1,656 | Brakes, exhaust, shocks |
| 7 | 1,250 | 0 | 150 | 2,330 | 426 | Front corner, lights, glass, car lift |
| 8 | 1,250 | 150 | 150 | 740 | 936 | Bonnet, door, bumpers. Fine |
| 9 | 1,200 | 0 | 150 | 730 | 1,256 | Seats, winter tyres, Road Check. Road legal at 3.75 h |
| 10 | 1,200 | 290 | 150 | 570 | 2,026 | Helmet, harness, 3 Stock races |
| 11 | 1,250 | 350 | 150 | 1,680 | 1,796 | 4 studded tyres, header, better stove. Licence |
| 12 | 1,250 | 420 | 150 | 1,760 | 1,556 | Sport cam, differential. Beats Viggo: Ice Cup ready at 5.0 h |
| 13 | 900 | 2,500 | 150 | 0 | 4,806 | Wins the final at 5.4 h |
| 14 | 1,100 | 0 | 150 | 1,650 | 4,106 | Car A: roll cage, racing seat |
| 15 | 1,150 | 0 | 150 | 1,000 | 4,106 | Farm B starts: battery, Tuisku, heater, engine parts |
| 16 | 1,100 | 0 | 150 | 1,100 | 3,956 | Farm B: engine, workbench |
| 17 | 1,100 | 800 | 150 | 1,050 | 4,656 | Farm B: drivetrain. Car A 2nd in a weekend Modified final |
| 18 | 1,150 | 200 | 150 | 800 | 5,056 | Farm B: "First spark" |
| 19 | 1,100 | 0 | 150 | 1,600 | 4,406 | Farm B: brakes, body. Car A: twin carburettors |
| 20 | 1,200 | 0 | 150 | 1,100 | 4,356 | Farm B: glass, tyres |
| 21 | 1,150 | 0 | 150 | 700 | 4,656 | Farm B: road legal |
| 22 | 1,150 | 0 | 150 | 1,650 | 4,006 | Car A: rally suspension, weekend Open entry |
| 23 | 1,100 | 1,400 | 150 | 0 | 6,356 | Car A 2nd in the weekend Open final |
| 24 | 1,150 | 0 | 150 | 1,150 | 6,206 | Farm C starts |
| 25 | 1,100 | 0 | 150 | 1,400 | 5,756 | Farm C: engine, workbench |

Totals: jobs 28,450, other income 6,760, living 3,750, spending 26,604. The crew reaches each milestone about twice as fast as a solo player: sessions 5, 9 and 12 against 9, 17 and 25. It holds 4,000 to 6,400 D late on, which is why section 14 asks for more sinks.

### 8.5 Anti-exploit limits

| Risk | Limit |
|---|---|
| Fake pay from the client | The server owns all money and checks every job step (distance, time, items) |
| Finishing jobs with tricks | Minimum job times: mail 150 s, firewood 180 s, snow 150 s, tow 45 s |
| Server hopping | Limits use the saved work day. Personal loot is saved with pickup times. Bengt's stock is seeded by the real date and the farm (file 04) |
| Idle players | No pay after 120 s without input. A job fails after 5 minutes idle |
| Friends towing or reviving each other for money | Rescue rules (section 6.6). Revive pay only for another crew, 3 a real hour |
| Buying and selling for profit | Bengt buys at 20% of new × condition and sells at 49 to 65% of new (file 01) |
| Bots and endless grinding | After 6,000 D from jobs in one real day, job pay halves |
| Endless fish or scrap | Full-price limits per work day |
| Racing an empty grid for prizes | Prize money for 3 races per work day. Laps must pass every gate and be no faster than the class minimum (section 9.1) |
| Free fuel | Northpoint drum: 10 L per player per in-game day |
| Copying parts | Every part is a server record with a unique id (file 04) |
| Debt | The slate covers only tows, recovery and fines, at most 500 D |

### 8.6 Bengt's shelf

Each farm has a personal 12-slot shelf at Bengt's.

| Rule | Value |
|---|---|
| Full restock | Every real day at 00:00 UTC, seeded by the date and the farm, so every server shows the same stock |
| Slots | 7 Kettu parts, 3 consumables (filters, plugs, belts, hoses), 1 rare, 1 oddity (hubcap, road sign, fox figurine) |
| Weighting | At least 2 parts the farm still needs (file 01). Each other part slot has a 70% chance of a needed part |
| Rare slot | 25% chance of a tuning part, otherwise a body part |
| Price and condition | New × (0.35 + 0.35 × condition), rounded to 5 D, condition 40 to 85% (file 01). Head gaskets, spark plugs and brake lines are never sold used |
| Morning top-up | 2 new items in empty slots at each in-game 07:00 while the farm is loaded, at most 4 times a real day. The seed adds the top-up number, saved with the farm |

Halvor's morning note mentions the best item: "Bengt has a gearbox. Looks like yours."

## 9. Races and the Ice Cup

This section describes winter. Summer's gravel track, its rules and the Gravel Cup are in file 06, section 9. Classes, fees, prizes, race types and AI drivers are the same on both tracks. Only the AI cars' tyres change: summer tyres in summer, and race studs in Open (file 06, section 7).

### 9.1 The track, gates and race types

The Valkea Ice Ring lies on the ice in front of Greta's hut: an oval of 900 x 560 studs centred at (5,000, 2,150), with a hairpin at the east end and a chicane of snow walls on the north straight. A lap is about 2,600 studs, run anticlockwise seen from above. Snowbanks 3 studs high line the outside, floodlights come on after 15:30, and an infield fire basket warms the marshals. Target laps for files 01 and 04: Stock about 50 s, Modified about 45 s, Open about 40 s.

| Gate (40 studs wide) | Position (x, y) | Where |
|---|---|---|
| G0 start and finish | 4,900, 1,870 | South straight, by the grandstand |
| G1 | 5,250, 1,880 | End of the south straight, where the joker loop leaves |
| G2 | 5,450, 2,150 | Hairpin apex |
| G3 | 5,250, 2,420 | Start of the north straight, where the joker loop rejoins |
| G4, G5 | 5,000, 2,430; 4,850, 2,400 | Chicane in and out |
| G6 | 4,600, 2,420 | End of the north straight |
| G7 | 4,550, 2,150 | West turn |
| G8 | 4,700, 1,880 | Back onto the south straight |
| J1 joker | 5,650, 2,200 | Apex of the joker loop, which runs (5,250, 1,890), (5,600, 2,000), (5,650, 2,200), (5,550, 2,400), (5,250, 2,420). A joker lap passes J1 instead of G2 and adds about 350 studs |

The server times every lap from its own gate checks. A lap counts only if it passes every gate in order and is no faster than the class minimum: Stock 42 s, Modified 38 s, Open 34 s.

| Type | Format | Real time |
|---|---|---|
| Sprint | 3 laps, grid of 6 | About 3 min |
| Elimination | 4 laps. The last car is out after laps 1, 2 and 3 | About 3.5 min |
| Time attack | Solo, 3 laps. Beating Greta's marker lap pays 50 D once per work day | About 3 min |
| Crew relay | One car per crew. Each member drives a lap and swaps in the pit box (5 s) | 3 to 5 min |
| Final | 3 laps, one of them through the joker loop | About 3.5 min |

Races start from Greta's hut at any time in daylight (08:30 to 15:30). The player picks the type and class. Players near the hut get an invite card and 30 s to join, and AI drivers fill the grid to 6. No race starts after a storm warning. If a storm reaches a running race, Greta waves the red flag and pays places as they stand.

### 9.2 Entry, fees and prizes

Classes are Stock, Modified and Open, with the technical rules in file 01. Every race needs a valid Road Check sticker and a helmet. Modified and Open need Greta's licence card and a harness. Open needs a roll cage and fire extinguisher. File 01's "Ice Cup final" rules are for the story final: Modified rules, a harness, and studded tyres with no race studs. The weekend finals use their own class rules.

| Race | Entry (D) | 1st | 2nd | 3rd |
|---|---|---|---|---|
| Weekday Stock | 40 | 220 | 130 | 70 |
| Weekday Modified | 80 | 420 | 250 | 130 |
| Weekday Open | 150 | 600 | 350 | 180 |
| Weekend Stock (heats and final) | 80 | 800 | 450 | 250 |
| Weekend Modified | 150 | 1,400 | 800 | 400 |
| Weekend Open | 250 | 2,500 | 1,400 | 700 |
| Story final | 0 | 2,500, Halvor's 1979 trophy and racing carburettor | | |
| Time attack | 10 | 50 for beating Greta's marker lap | | |

Prize money counts for 3 races per player per work day. After that, races are free and pay nothing. Crew relay prizes use the class table and the crew pay rule.

### 9.3 Qualifying path to the story final

1. Get the Road Check sticker (end of Act 3) and a helmet.
2. Finish on the podium in 3 Stock races. Greta stamps your licence card each time.
3. Fit a harness and studded tyres. In summer it is enough to own the four tyres.
4. Fit at least one Modified part.
5. The Viggo race: a Modified Sprint with Viggo on the grid. Finish ahead of him.
6. The story final, started from the hut on any winter day in daylight: you against Greta, Viggo, Jussi, Lina and Aino, to the final's rules in file 01 (Modified rules, studded tyres only). You can retry at once for free, and Greta says something new each time.

### 9.4 AI drivers

Every AI car uses file 01's Kettu numbers for its class at the best legal tune, on studded tyres (race studs in Open), whatever its body. The server steers it along a racing line through the gates and scales its speed to hit a target lap on a clear track. File 01 leaves the skill numbers to this file; they are live config.

| Driver | Body | Classes | Target lap (s) | Spread per lap | Mistakes per lap | Style |
|---|---|---|---|---|---|---|
| Tor Eklund | Old Kettu | Stock | 54 | ±1.0 s | 10% | Brakes early, waves to the crowd |
| Kalle Sund | Nordia Kettu | Stock | 51 | ±0.8 s | 8% | Always second, waves when he loses |
| Aino Rask | Nordia coupe | Stock, Modified | 49.5; 46 | ±0.6 s | 5% | Fast and clean |
| Lina Berg | Nordia Kettu | Modified | 46 | ±0.4 s | 3% | Very steady |
| Jussi Varg | Ström 300 | Modified, Open | 44.5; 39.5 | ±1.2 s | 15% | Fast, often in the snowbank |
| Elsa Nord | Ström 400 | Open | 39 | ±0.5 s | 4% | Fastest AI |
| Viggo Holm | Ström 400 | Modified | 45 | ±0.5 s | 5% | Polite and fast, the story rival |
| Greta Holm | Ström 400, No. 1 | Story final only | 44.5 | ±0.3 s | 3%, never on the last lap | Perfect lines, polite, gives nothing away |
| Club drivers | Kettu or Nordia coupe | Any, to fill the grid | Class target + 2 to 4 | ±1.0 s | 10% | Random village names |

- A mistake is a slide into the snowbank that costs 2 to 4 s. Start reaction is 0.2 to 0.6 s. AI cars never ram or block, and they leave a car's width on the inside.
- No catch-up during a race. Retry help: after 3 lost tries at the Viggo race or the final, each further loss slows the AI target laps by 0.3 s, up to 1.5 s, until you win. Greta: "Halvor would call this practice."
- With these numbers a clean driver at the class targets (Stock 50, Modified 45, Open 40 s) reaches the Stock podium most times, beats Viggo about half the time, and needs laps under 44.5 s to beat Greta, or a few retries.

Ström is an invented brand, like Nordia and Valko.

### 9.5 The Ice Cup weekend

Every weekend in winter. Summer weekends have the Gravel Cup, so there is a cup about every 3 real hours and an Ice Cup about every 6:

| Day and time | What |
|---|---|
| Friday and Saturday, 08:30 to 15:30 | Every Sprint or Elimination race counts as a heat for its class. Points 10, 6, 4, 3, 2, 1, and each player's best 2 set the Sunday grid |
| Sunday 07:00 to 08:15 | Late entry, starting from the back |
| Sunday 08:30, 12:00 and 15:30 | Stock, Modified and Open finals, 262 s apart. The floodlights cover the last one |

One entry fee per class covers the heats and the final. On Sunday, 10:00 to 15:00, Oskari runs Road Checks in the paddock (file 01), and Frosty reports live. No storm starts on a Sunday (file 06, section 2.1), so the finals run on time.

### 9.6 Greta and Halvor

Halvor won the 1979 Ice Cup in a Kettu. Greta beat him in 1980 by "a nose" in a photo finish and has run the Cup ever since. She says he only won in 1979 because of a moose. He says her Ström handles like a fridge on skis. The side quest "The 1980 photo" shows the finish was a dead heat. After you win the final, Greta sits at Halvor's café table every morning, for players who have won.

## 10. Quests and goals

### 10.1 Halvor's notes

Notes appear in the barn at 05:00 and in Halvor's notebook, in file 01's build order. Story progress belongs to the farm, and crew members present at a milestone get its badge. Each goal is a server event.

| # | Halvor's note | Goal |
|---|---|---|
| 1 | "Light the stove and eat. There is bread in your bag. The Kettu is the orange car in the barn." | Stove lit |
| 2 | "Eat some bread first. Then start with the wheels." | 4 wheels bolted on |
| 3 | "You need food and a battery. Mirja's shop, in the village." | Food and a battery bought |
| 4 | "Mirja has work on her board. Take something small." | Starter job done |
| 5 | "The battery goes in the Kettu. Red to red." | Battery fitted: the dash lights glow |
| 6 | "Bengt's scrapyard gets new parts every morning. He buys scrap too." | Bengt visited |
| 7 | "Tuisku sleeps in the shed. A battery, a fan belt and diesel from the village pump." | Tuisku started |
| 8 | "Winter is long. Fill the woodshed." | 40 logs on the rack |
| 9 | "Put 500 daler away. The fox is hungry." | 500 D held (a crew counts everyone present). Act 1 ends |
| 10 | "The engine sleeps on its stand. Count what is missing." | MOTOR box opened: the missing parts list fills the notebook |
| 11 | "Oskari has new, Bengt has old, the factory has free." | 3 missing parts collected |
| 12 | "Pistons, oil pump, oil pan. Then a new gasket and the head." | Steps 3 and 4 of file 01 |
| 13 | "Plugs, carburettor, distributor, pumps, clutch, starter. The best alternator sleeps at Northpoint." | Engine complete on the stand |
| 14 | "Bonnet off. Hoist her in. Three mounts." | Engine in the car |
| 15 | "Gearbox and driveshaft. Two of you, or the trolley." | Fitted |
| 16 | "Fuel tank, new lines. Radiator with antifreeze, not water." | Fuel and cooling |
| 17 | "Battery cables. Then oil, coolant and petrol." | Plugged in and filled |
| 18 | "Choke out, then the key. Gently." | First spark. Halvor arrives on his kick-sled: "She sounds like 1979." Act 2 ends |
| 19 | "Brakes first. A fast car that cannot stop is a bad car." | Brakes |
| 20 | "Steering wheel, handbrake, exhaust. Then take her outside." | First drive |
| 21 | "The right front corner sticks. Swap it or rebuild it." | Front corner |
| 22 | "Lights, glass, wipers. Nyberg likes lights." | Lights and glass |
| 23 | "Bonnet, door, bumpers, seats. Keep the snow out." | Body closed |
| 24 | "Winter tyres. Bengt has some, if you are lucky." | Winter tyres |
| 25 | "Every bolt tight. Then book the Road Check at Oskari's." | Road Check sticker. Act 3 ends |
| 26 | "Greta runs races at her hut. Buy a helmet and go and lose one. It is good for you." | A Stock race entered |
| 27 | "Three podiums and Greta stamps your card." | Licence |
| 28 | "Harness and studded tyres. Greta will not bend." | Safety gear |
| 29 | "The fox needs more breath. One racing part." | A Modified part fitted |
| 30 | "Viggo is fast and polite. Beat him anyway." | The Viggo race won |
| 31 | "The final. I will be on the bench with my stopwatch." | The final won |
| 32 | "She is yours now. So is this." | Trophy and racing carburettor. Act 4 ends |

Notes 8, 18, 23, 24, 26, 28 and 31 have another text in summer (file 06, section 9.4).

### 10.2 Side quests

| Giver | Quest | Reward |
|---|---|---|
| Mrs Aho | The roof: shovel it before it groans | 100 D, buns, attic access (tape 7) |
| Mrs Aho | Buns for Halvor, delivered to the café. He blushes | Halvor's hint for the sealed room |
| Mrs Aho | The scarf: bring yarn from Mirja | A wool scarf (file 02) |
| Eino | The lost auger, near the pressure ridge | 80 D and free bait each morning |
| Eino | Big Mauno | 300 D, or release him for the lucky lure |
| Eino | Fish for the nurse: 3 whitefish to Nurse Kaija | 60 D, and your next Health Centre bill is halved |
| Greta | The 1980 photo (tape 20) | 300 D and a rare kind word |
| Greta | Marshal duty at a weekend final | 100 D and a marshal jacket |
| DJ Frosty | The record crate, in the bus wreck at Bengt's | A song request on air and 100 D |
| DJ Frosty | Repair the Northpoint weather mast (3 parts) | A 3-day forecast on your answering machine each morning |
| Oskari | The 1982 parts catalogue, in the factory office | 10% off new parts |
| Bengt | The hubcap wall: bring 8 Nordia hubcaps | 200 D, and a wreck named after you |
| Pekka | Stuck in the bog: pull his plow truck out with Tuisku | Road snow jobs unlock early |
| Nyberg | The lost thermos, somewhere on the Ice Road | One warning turned into a free pass |
| Halvor | The sealed room: the code from tapes 16, 17 and 19 | Prototype twin carburettors |

### 10.3 The 20 cassette tapes

Each tape is a funny story from the winter of 1979 and a clue to a hidden cache. Tapes and caches are personal, and tapes play on any cassette player. Caches worth money: a fan belt (20 D), spark plugs (40), 4 studded tyres (600), Halvor's helmet (250), rally gauges (120), a heavy-duty battery (220) and the twin carburettors (650).

| # | Where | Story | Clue points to |
|---|---|---|---|
| 1 | Your Kettu's glovebox | A fox rode in the first Kettu | Tuisku's spare fan belt behind a loose barn plank |
| 2 | Café, behind the counter | Greta promised to wash the winner's car, and used snow | Spark plugs under the bus shelter roof |
| 3 | Church tower | Halvor tuned his engine to the church bell | No. 7 decal under Greta's hut bench |
| 4 | Radio studio | The race reporter fell asleep on air | Studded tyre 1, sawmill tyre pile |
| 5 | Oskari's tyre stack | Oskari's father and the upside-down bolt | Studded tyre 2, Hauki Island boathouse |
| 6 | Health Centre waiting room | A nurse timed the race with her pulse watch | Studded tyre 3, Sandvik ruin cellar |
| 7 | Mrs Aho's attic | She beat a Kettu across the harbour on her kick-sled | Studded tyre 4, Northpoint boathouse 2 |
| 8 | Bus wreck at Bengt's | The crowd bus got stuck and everyone pushed | Rally gauges, factory crane cabin |
| 9 | Sawmill office | The grandstand was built in one night | Fox-tail flag, Radar Hill tower |
| 10 | Greta's hut, under a floorboard | Greta's version of 1979, with the moose | Halvor's 1979 helmet (counts for races), grandstand roof |
| 11 | Eino's hut | Big Mauno's grandfather watched the race | Mud flaps under the Loop Bridge |
| 12 | Hauki Island sauna ruin | The pre-race sauna whose stove sank | Nordia hubcaps in the big bog birch |
| 13 | Ice track grandstand | The crowd argued about the finish for an hour | Fox gear knob in Bengt's desk |
| 14 | Big bog birch | Halvor's 1977 bog shortcut cost him a wheel | Wooden steering wheel, Burnt Barn hayloft |
| 15 | Sandvik ruin | The Sandvik twins' snowball war | Heavy-duty battery, Mast Hill hut |
| 16 | Factory office | The factory's last day in 1982. Code part 1 | Roof rack, Northpoint fish store loft |
| 17 | Factory hall | The secret twin-carb prototype. Code part 2 | Grille badge, radar dome catwalk |
| 18 | Radar Hill tower | Radar men watched the race from the tower | Stripe decal kit, post office loft |
| 19 | Northpoint boathouse | Halvor drove the race car across the lake to the start. Code part 3 | Prototype twin carburettors, factory sealed room |
| 20 | Radar dome | The radar crew photographed the finish | The 1980 photo, barracks darkroom |

The radio's night tapes (00:00 to 06:00) play a short part of a tape you have not found yet, as a hint.

### 10.4 Badges, boards and daily reasons

Badges from this file: New in town (join), First pay (a job), Settled in (Act 1), First spark, First drive (the Kettu leaves the barn), Road legal, Ice Cup champion, Moose magnet (stop safely for 10 moose), Long haul (1,000 km in a Kettu), Roadside hero (rescue 10 other crews' cars), Early bird (mail done by 08:30), Bun collector (25 buns), Big Mauno, Tape collector (all 20), Northpoint (reach it), Clean check (10 checks with no fine), Photo finish (win by under 0.1 s), Full crew (a milestone with 4 present) and Open winner (a weekend Open final). File 02 adds Under the lights, Cold snap survivor, Hot and cold, Frozen solid, Good neighbour, Through the ice and the Hardcore badges. File 06 adds Ready for winter.

Leaderboards:

- Roblox's built-in friends and global board shows one ranking only: Stock class lap times on the ice track, in whole milliseconds, written only from server-timed laps (file 04).
- Boards on the wall of Greta's hut: Modified and Open lap times, the longest distance without a breakdown (engine dying from a fault, a part falling off, a tow or a sinking), Hardcore days survived, the biggest fish and weekend points. The biggest fish and weekend points are weekly boards and reset on Monday at 00:00 UTC. The others are all-time.

Daily reasons to come back: Bengt's shelf every real day, the daily favour, ordered parts at 07:00, Halvor's morning note with news, a cup every in-game weekend, the weekly board reset, and the weather (cold snaps bring rare Northpoint finds, blizzards bring tow and snow work).

## 11. World events and traffic

### 11.1 Events

| Event | How often | What happens |
|---|---|---|
| Moose crossing | 2 moose, each crossing every 3 to 5 real minutes from 15:00 to 09:00, rarely by day | They use the 8 signed crossings. Honking moves a moose after 2 s. A hit counts as a wall for the car (file 01), but the moose is never shown hurt: it shakes its head and walks off. A slow scripted moose crosses on every new player's first drive |
| Village car in a ditch | 1 per 2 crews online, at most 4. A new one 4 to 6 real minutes after one is cleared, twice as often in snowfall, 3 times in blizzards | A tow call (section 6.6) at one of the 12 ditch points |
| Blizzard (file 02) | About 1 every 4 in-game days | Warning 2 real minutes ahead. Drift segments go to level 3 (section 2.3), the Radar Road closes, the spruce markers glow. Weather effects on jobs in section 6.2 |
| Cold snap | At most once a week, 18:00 to 10:00 | Ice strength ×1.3, Northpoint rare finds ×1.5, firewood +50% |
| Mild day | About 9% of the time | Ice strength ×0.7: open ice then holds only people, kick-sleds and snowmobiles (file 01). The harbour board reads "Mild: stay on the lanes" |
| Northern lights | Clear nights (file 02) | Visual only |

### 11.2 Traffic and shared vehicles

Traffic runs on each player's device (file 04): at most 3 cars within 600 studs on low phones and 6 on others. On the loop a player meets a car every 60 to 90 s. Traffic never enters the lake, the Bog Track, the factory road or farm lanes. Pekka's plow, Nyberg's car and the moose are server objects.

| Route | Vehicles | Path | Times |
|---|---|---|---|
| T1 village cars | Within the device budget | Loop both ways, village streets, lanes to the scrapyard, sawmill and Greta's hut | All day, half as many from 22:00 to 06:00 |
| T2 logging truck (Big Arvid) | 1 or 2 (file 01) | From the logging track at Pine Hill down the east loop (E10 to E3) to the sawmill | Leaves 07:00, 11:00 and 15:00, back empty the same way |
| T3 bus (Saga by day, Nils by night) | 1 | Loop clockwise, 15 stops: village (at the Health Centre door), Mrs Aho, scrapyard, 8 farm gates, factory road, Radar Road junction, sawmill, Greta's lane | 24 hours |
| T4 police car (Nyberg) | 1, server, 60 km/h on patrol | Patrols the loop between checks | Checks 09:00 to 11:00 and 14:00 to 16:00; patrols 11:00 to 13:00 and 16:00 to 18:00 |
| T5 plow (Pekka) | 1, server timeline, 35 km/h | Section 2.3 | Section 2.3 |

The bus: tap a stop sign and the bus pulls in within 30 s. Pick a stop on the map. The ride is a short warm scene from the window seat: 20 s plus 1 s per 300 studs of the shorter road route (about 50 s to the farthest farm), and then you step off at your stop. The server takes the fare and moves you there, so nobody sits through a 3-minute empty drive. Crew members who board together ride together. The cabin is warm, so the ride also warms you. A fare is 10 D, and the ride is free from the Health Centre after a KO. The service runs in any weather, even when deep snow keeps the visible bus off a road (file 01).

### 11.3 The radio

The radio is the voice of the world. Weather reports at 07:00, 12:00, 17:00 and 21:00 (file 02). The 07:00 show adds job news, Bengt's weight and "new stock at Bengt's". The 12:00 report includes Halvor's ice report. Ice Cup news runs at 08:00 on Saturday and Sunday, with live reports from the finals. Storm and cold snap warnings come 2 real minutes ahead. Night tapes play from 00:00 to 06:00. Everything important also appears on the job board or the paper map.

## 12. Northpoint and the Ice Road

### 12.1 The route

The Ice Road runs 3,250 studs from the Frostvik harbour (3,950, 1,500) to the Northpoint ramp (5,450, 3,950), with bends at (3,700, 2,200) and (4,400, 3,200). It bends west to avoid Warm Spring Bay, then crosses the pressure ridge at the Gap, the only break in the ridge. The lane is 30 studs wide, with spruce branches every 40 studs on both sides and reflector posts every 120 studs. In blizzards the markers glow and stay visible to 150 studs (file 02). Halvor walks the lane every morning, so the 12:00 ice report on the radio and the harbour board is always fresh.

Warning signs: darker grey ice with a wet shine, water seeping on top, and loud cracking. Fresh snow hides the dark colour, and a blizzard hides everything but the markers.

### 12.2 Ice thickness and thin ice

Each ice part carries an IceCm (thickness) and a Lane flag (file 04). File 01 turns them into a load limit with file 02's ice strength for the weather: capacity in kg = 2 × IceCm² × ice strength (clear ×1.1, mild ×0.7, cold snap ×1.3, others ×1.0). One thickness per zone; the weather enters only through the ice strength.

| Ice | IceCm | Lane | Where |
|---|---|---|---|
| Lanes: Ice Road, Fish Lane, shore strip, ice track, farm ramps | 50 | Yes: never breaks, in any weather (file 01), until the last evening of winter (file 06, section 2.3) | IR1 to IR4, FL1, FL2, SS, T1, 4 ramps |
| Open ice | 25 | No | Every lake cell not tagged otherwise |
| Thin zones | 6 | No | TZ1 to TZ7 below |
| River mouth core | 0 | No | Open water: anything goes in at once |

Worked examples of the formula, for checking only:

| Ice | Clear | Normal | Mild | Cold snap |
|---|---|---|---|---|
| Open ice, 25 cm | 1,375 kg | 1,250 kg | 875 kg | 1,625 kg |
| Thin zone, 6 cm | 79 kg | 72 kg | 50 kg | 94 kg |

- Results (file 01): the lanes are safe for every vehicle, even the plow truck. Open ice holds the Kettu (840 kg) in normal weather but not the van. In mild weather open ice holds only people, kick-sleds and snowmobiles. Thin zones hold a person on a kick-sled only in a cold snap.
- People on foot follow file 02's thin-ice rules (section 9.1) inside thin zones: the ice holds one walker but breaks after 3 s standing still (1.5 s in mild weather), at once on a jump, or under 2 players within 6 studs.
- Where a lane part overlaps a zone part, the lane wins.
- Thin zones look darker and wet. The darker colour also shows 40 studs beyond each edge, as a warning with no effect on strength.

| Zone | Name | Centre (x, y) | Radius | Nearest lane, from the centre |
|---|---|---|---|---|
| TZ1 | Warm Spring Bay | 4,200, 2,050 | 160 | Ice track west turn, 364 studs |
| TZ2 | Ridge spring | 5,100, 3,300 | 140 | Ice Road, 325 |
| TZ3 | Gap leads | A strip 20 studs wide along the ridge, 300 studs each side of the Gap | | Crosses the Ice Road at the Gap, where the lane wins |
| TZ4 | North reeds | 3,400, 4,350 | 190 | Farm 4 ramp, about 500 |
| TZ5 | River mouth | 2,350, 4,500 | Open water to 80, thin to 180 | None within 2,000 |
| TZ6 | Creek mouth | 5,950, 2,200 | 130 | Joker loop, 300 |
| TZ7 | Northpoint harbour mouth | 5,150, 4,100 | 120 | Ice Road, 296 |

Apart from the Gap leads, which the Ice Road crosses, every thin zone stays at least 150 studs from a lane edge, so only drivers who leave a lane meet one. At the Gap the spruce branches stand closer together, every 20 studs.

### 12.3 Heat points

Soaked at -15 °C, starter clothes last 2 minutes 40 seconds (file 02). Every point of every lane and every thin zone is within 590 studs of a heat point: under 60 s on foot at 10 studs/s, or about 65 s with frozen clothes (walking 10% slower, file 02). Huts have stoves Eino keeps lit (20 °C inside), and fire baskets never go out (+40 within 8 studs, +25 in a blizzard). All are public. Open ice far from the lanes is not covered: leaving the lane is the risk.

| Id | Heat point | Type | Position (x, y) | Covers |
|---|---|---|---|---|
| HP1 | Harbour warming hut | Hut | 3,950, 1,450 | Start of the Ice Road, Fish Lane and shore strip |
| HP2 | Spring hut | Fishing hut | 3,900, 2,150 | Ice Road first bend, Warm Spring Bay |
| HP3 | Pike hut | Fishing hut | 4,080, 2,680 | Ice Road middle |
| HP4 | Gap fire | Fire basket | 4,400, 3,200 | The Gap, the leads |
| HP5 | Ridge hut | Fishing hut | 4,918, 3,570 | Ice Road last leg, ridge spring |
| HP6 | Northpoint harbour hut | Hut | 5,450, 3,950 | Northpoint ramp, harbour mouth |
| HP7 | Fish Lane fire | Fire basket | 3,200, 1,750 | Fish Lane bend |
| HP8 | Eino's camp | 6 fishing huts | 2,400, 2,300 | End of the Fish Lane |
| HP9 | Greta's hut | Hut | 4,900, 1,550 | Shore strip, track start |
| HP10 | Infield fire | Fire basket | 5,000, 2,150 | The whole ice track |
| HP11 | Creek fire | Fire pit on the shore | 5,950, 1,990 | Creek mouth, joker loop |
| HP12 | Reed hut | Fishing hut | 3,450, 4,600 | North reeds, farm 4 ramp |
| HP13 | River fire | Fire pit on the bank | 2,200, 4,650 | River mouth |

Worst distances to the nearest heat point, in studs: joker loop 587, Fish Lane 485, ice track 483, shore strip 481, the far edge of Warm Spring Bay 476, the Ice Road 359.

### 12.4 Northpoint

Northpoint is the coldest place on the map (-6 °C, file 02): the old radar station on Radar Hill and an empty fishing harbour. Finds are personal.

| Spot | Find | Refresh |
|---|---|---|
| Generator hall (dark) | Alternator and fan belt (file 01 fixed find); copper 5 to 10 kg | Alternator once per farm; copper every real day |
| Barracks radio room | Cassette radio (fixed find); 2 to 4 food tins (file 02) | Radio once per farm; food every in-game day |
| 4 crates in the boathouses and fish store | Each: carburettor, starter motor or rear shocks (25% each), studded tyre 15%, sport camshaft 5%, light bar 5%, at 20 to 50% condition (file 01) | Every 7 in-game days the farm is loaded. Rare chances ×1.5 in a cold snap |
| Fish store | Aluminium 10 to 20 kg, 1 or 2 old batteries | Every in-game day |
| Boathouses (3) | Copper 2 to 5 kg | Every in-game day |
| Warming hut | Stove, bed, phone (Bengt's tow), fuel drum (10 L per player per in-game day) | |

Dangers: the cold, the harbour mouth ice, the icy dome catwalk (a slip slides you into a snowbank, no injury), dark buildings that need a torch, drifts on the Radar Road, blizzards that close it, and an empty tank.

### 12.5 A good trip and a failed trip

A good trip:

1. The radio says "cold, lanes safe". The crew takes the van with a full tank, warm clothes, a torch and the Northpoint firewood order.
2. They stay on the lane at 40 km/h and arrive in under 2 minutes.
3. They deliver the firewood (400 D), loot the boathouses and the generator hall (about 250 D of scrap) and find the alternator.
4. They warm up in the hut and are home before dark at 15:30.

A failed trip:

1. The driver leaves the lane to save 20 seconds. Open ice holds the Kettu but not the van (section 12.2).
2. The ice creaks, then cracks. The driver brakes instead of steering back to the lane within the 5 seconds (file 01), and the van breaks through near Warm Spring Bay.
3. Everyone climbs out (file 02), and a friend pulls the last player out with the rope. They warm up in the Spring hut, 300 studs away, and phone Bengt.
4. Bengt brings the van to the yard at 07:00 the next morning for 350 D, with wet electrics (file 01). Nothing is lost for good, and the crew now trusts the spruce branches.

## 13. Tuning table

| Area | Parameter | Start value |
|---|---|---|
| Map | World size; loop length | 8,000 x 6,000 studs; about 20,000 studs |
| Map | Farm distance from the village | 4,950 to 9,175 studs (1.6 to 2.9 min by van) |
| Map | Ice Road, Fish Lane, Radar Road, Bog Track | 3,250; 1,750; 2,400; 3,000 studs |
| Map | Speed limits | Village 40, loop 80, side roads 50, Ice Road 40 km/h (advice) |
| Map | Walking speed (file 04) | 12 studs/s, 10 on ice |
| Snow | Levels and depths | 0, 10, 20, 30 cm |
| Snow | Build-up | +1 level per 8 real min (snowfall) or 2 min (blizzard); drifts to 3 |
| Snow | Pekka's plow | 35 km/h. Morning run from 05:00 (about 14 min), then the lake (about 6 min), a storm run after each blizzard (about 13 min) |
| Zones | Offsets | Village +2, farms and roads 0, forest 0, open fields -2, lake -3, Northpoint -6 °C |
| Hours | Mirja's shop; café | 06:00 to 22:00 plus night bell; 06:00 to 20:00 |
| Hours | Mail window; race window | 04:00 to 10:00; 08:30 to 15:30 |
| Delivery | Orders, catalogue, upgrades, lake recovery | 07:00 next morning, or the next farm load after 10 real min |
| Farm | Woodpile | Refills to 6 rounds (24 logs) at 06:00 |
| Farm | Woodlot | 20 trees (forest 30), 3 rounds each, 2 regrow each morning |
| Upgrades | Garage heater, better stove, insulation, sauna stove | 250, 500, 300, 200 D |
| Jobs | Crew bonus | +50% of total per helper, split equally |
| Jobs | Helper counts if | Within 200 studs for half the job, or 20% of actions |
| Jobs | Starter job | 80 D, about 3 min |
| Jobs | Firewood | 150 / 200 / 250, Northpoint 400; 3 a work day (1 when mild) |
| Jobs | Firewood bonuses | +15% within 6 min; +20% below -20 °C; +50% cold snap; -25% after 12 min |
| Jobs | Snow | 100 to 200 D, +50% after a blizzard; 3 a work day |
| Jobs | Mail | 120 + 30 by 10:00; 8 per delivery after 12:00; storm bonus +50 |
| Jobs | Tows; rescues | 80 / 120 / 150, 6 a work day; 80 D, 3 a work day |
| Jobs | Fish | 8 / 15 / 20 / 25 / 300 D; 15 at full price |
| Jobs | Scrap | Steel 1.2, aluminium 3, copper 6 D per kg, battery 15; 500 D at full price |
| Jobs | Mrs Aho; neighbours' cars | 60 to 120 D plus buns, 2 a work day; 200 to 400 D, 2 a work day |
| Jobs | Minimum job times | Mail 150 s, firewood 180 s, snow 150 s, tow 45 s |
| Police | Checks; stop chance; fine cap | 2 a day, 4 sites; 1 in 3; 150 D a work day |
| Economy | Start money; daily favour | 300 D; +100 D |
| Economy | Petrol, diesel, jerry can, bus | 2.5 D/L, 2.2 D/L, 40 D, 10 D |
| Economy | Land tow; lake recovery | 150 D; 350 light, 450 Tuisku (file 01), 20 kick-sled |
| Economy | Bengt's prices (file 01) | Sells at new × (0.35 + 0.35 × condition); buys at new × 0.20 × condition |
| Economy | Village block heater posts | Free |
| Economy | Slate; revive pay | At most 500 D, repaid from 50% of job pay; 15 D, 3 an hour |
| Economy | Real-day soft cap; idle cut-off | 6,000 D then half pay; 120 s |
| Shelf | Slots; needed parts; rare chance | 12; at least 2, then 70%; 25% |
| Shelf | Top-up | 2 items at 07:00, at most 4 a real day |
| Races | Lap, joker | 2,600 studs, +350 |
| Races | Target laps; minimum laps | 50 / 45 / 40 s; 42 / 38 / 34 s |
| Races | Paid races per work day; licence | 3; 3 Stock podiums |
| Races | AI lap targets (section 9.4) | Stock 49.5 to 54 s, Modified 44.5 to 46 s, Open 39 to 39.5 s; Viggo 45, Greta 44.5 s |
| Races | Entry fees | 40 / 80 / 150 weekday; 80 / 150 / 250 weekend |
| Races | Top prizes | 220 / 420 / 600 weekday; 800 / 1,400 / 2,500 weekend |
| Ice | IceCm | Lanes 50 (never break), open ice 25, thin zones 6, river mouth 0 |
| Ice | Thin zone radii | 120 to 190 studs, at least 150 studs from a lane edge (except the Gap leads) |
| Ice | Heat point spacing | Every lane and thin zone within 590 studs |
| Finds | Factory and Northpoint bins | Every 7 in-game days the farm is loaded |
| Events | Moose | 2, crossing every 3 to 5 min each, 15:00 to 09:00 |
| Events | Stuck village cars | 1 per 2 crews, at most 4, next after 4 to 6 min |
| Traffic | Cars per device | 3 within 600 studs (low phones), 6 others |

## 14. Proposed changes to the main plan

All five were accepted on 20 December 2026, and the main plan now follows them.

1. Morning mail times. The main plan's job table (section 7.9) still says "before 09:00" and "5 to 6 min". At 75 s an hour, 06:00 to 09:00 leaves under 4 real minutes. Change it to "04:00 to 10:00", about 6 real minutes (section 6.5 shows the maths).
2. Starter job. "First money in under 15 minutes" fails for players who join after 10:00 or at night, when the mail is closed. Add a one-time 3-minute starter job that works at any hour (section 6.1).
3. Act 1 in a crew. "500 daler saved" should count the cash of all crew members present, because crew members keep their own money.
4. Scrap sources. The main plan's job table (section 7.9) says scrap comes from "abandoned farms", but a full server has no unused plots, and looting them would let one crew strip the next crew's future farm. Unused plots stay locked, and scrap comes from 2 permanent derelict farms, 10 roadside wrecks, the factory and Northpoint.
5. Money sinks after the story. A crew of 3 holds 4,000 to 6,400 D from session 13 on. Add daler farm decorations (50 to 500 D) and price the second project car's parts in daler.
