---
status: the main plan and summer are decided, and rows 36 to 50 wait for your answer
updated: 2026-12-23
---
# Questions to decide

Your answers to the questions in the plan files. Every chat treats them as settled. Where an
answer here differs from a plan file, this file wins. The one exception is section 17 of file 06,
which settles the answers that clashed.

## Decided on 21 December 2026

| # | Question | Answer |
|---|---|---|
| 1 | Is Cold Start a good name? | yes, keep it. No Roblox experience uses it; a small indie game on PC, Switch and Android does |
| 2 | Winter only, or summer from the start? | summer too, from the start. The year turns on every server: all players on a server share one season |
| 3 | When is summer planned? | now, beside Phase 0, because Phase 0 tests the risky parts and they are the same in summer. A separate design chat writes the summer plan (file 06), and you check it before Phase 1 starts |
| 4 | How many hours a week can you play and test? | more than 10, so up to 3 coder chats work at once |
| 5 | Hardcore mode at launch? | no, two weeks after launch, as the main plan says |
| 6 | 8 players per server? | yes |
| 7 | Do you want to change one of the big decisions (main plan, section 1)? | only the camera, number 6. The answer is the next row |
| 8 | Which camera? | first person by default, with third person one tap away. In cars, the driver's-seat view by default. Work mode keeps its close camera |
| 9 | What happens to the template's wash bay demo (dirt and spray)? | take it out, so the project starts empty (changed on 22 December 2026; before that, keep it for now). It came from an older game of yours, Night Shift Car Wash, and `roblox-game-template` still has it. Row 19 says how dirt and washing come back as a small feature |
| 10 | Should Studio print a line that the game's data loaded? | yes, in Studio only, never on live servers |
| 11 | A test of the season change in Phase 0? | yes, in week 2: a test map changes season with 8 players on the cheap phone. Row 33 says what counts as a pass |
| 12 | Which data goes into the setup pull request? | the winter parts, prices and jobs from files 01 to 03. Summer ones come later in a small pull request. Numbers only one Phase 0 test uses (grip, the engine, the cold start, tool speeds) stay with that test |
| 13 | Who asks the season details? | the summer design chat. Its questions are rows 14 to 35 |

## Summer, decided on 21 and 22 December 2026

You answered rows 14 to 19 on 21 December and the rest on 22 December, with yes to every one. File
06 is the plan made from them. Some answers clashed when they were worked out in numbers. Section 17
of file 06 lists those 17 points and what the plan does about each. You said yes to all 17 on 22
December, so there section 17 wins. Everywhere else this file wins.

| # | Question | Answer |
|---|---|---|
| 14 | How long does a season last? | 7 in-game days each, about 3 real hours. Every server has its own calendar, and a new server starts on Monday of winter |
| 15 | What is summer for? | it is the easy, busy season, for getting ready for winter. Jobs pay the same. Its own troubles are rain and mud, thunderstorms and hot days |
| 16 | What happens to the lake? | it is open water: you can swim (a long swim chills you), fish from jetties and the shore, and jump in after the sauna. There is no Ice Road, so cars reach Northpoint by the Radar Road. Each lakeside farm and Eino's camp has a free rowboat. Motorboats wait for an update |
| 17 | How do we race in summer? | on a gravel track on land near Greta's hut, with the same race types, classes, fees and prizes, and a weekend cup, the Gravel Cup, with the prizes of the Ice Cup weekend. The Ice Cup is winter only |
| 18 | What are summer nights like? | light: a low gold sun at midnight, and it never gets dark. No northern lights, and headlights barely matter. The night clock still runs fast |
| 19 | Do dirt and spray fit summer (row 9)? | yes, as a small feature built a cheaper way. Each body panel is clean, dusty or muddy, and dirty headlights shine 30% less. You wash the car with the hose at the farm in summer, or at Oskari's in any season for 10 D. The template's demo is already out (row 9) |
| 20 | How does the year turn? | at midnight between Sunday and Monday, for everyone at once, behind a 3-second fade with a card. The radio warns from Saturday. On the last Sunday of winter the ice goes soft at 18:00, after the finals, with a 2-minute warning, and cars can break through even on the lanes. At the turn, people on the lake go to the nearest shore, cars on the lake go home free, and things on the ice go to Lost and Found. Summer starts with rain and winter with snow. A farm takes the season of its server, and nothing in a car can freeze for the first 5 real minutes |
| 21 | Does the story go on in summer? | yes. Everything up to the final counts in either season, also podiums on gravel and the Viggo race. The story final is only on the ice, so a crew that is ready in summer waits, at most about 3 real hours |
| 22 | Which tyres are allowed? | summer tyres (60 D; the Kettu's old barn tyres are these) are best in summer and not allowed in winter. Winter tyres (75 D) are allowed all year, with a bit less grip and 1.5 times the wear in summer. Studded tyres (150 D) are best on ice and not allowed in summer. The Road Check and Nyberg follow the season. Wrong tyres cost 30 D, with only a warning the first time each week. Oskari swaps all four for 40 D, or you do it at the workbench |
| 23 | What is the weather like? | days of about 15 to 24 °C and nights of 7 to 12 °C, with sun, cloud, rain and morning fog. About once every 4 in-game days a thunderstorm: a 2-minute warning, then 3 to 5 minutes of hard rain, wind and lightning that never hits anyone. There are no races, farms can lose power, and a fallen tree blocks the Radar Road until Pekka clears it. On one day in most summers a heatwave, up to 29 °C |
| 24 | What does summer do to your body? | you lose warmth only when you are wet and cool, and a full bar lasts about 20 minutes in the lake. On hot days, or in winter clothes on a warm day, you are "Hot" and get thirsty 1.5 times as fast. Shade, a swim, a cold drink or an ice cream fixes it, and heat alone never knocks you out. After the sauna, farms away from the lake use a bucket of cold water. Nothing freezes in the house, the stove is only for cooking, and mosquitoes are only a sound. No new bar on the screen |
| 25 | What goes wrong with cars? | rain turns farm lanes, side roads, the Radar Road and the bog to mud. It works like road snow, and sun dries it. The main loop is asphalt and never muddy. Engines run hotter on hot days, and a bad radiator or a grille cover left on can overheat them. Starting is easy and plain water is fine, but Halvor warns you on the last day of summer |
| 26 | Which jobs are there? | each winter job has a summer version with the same pay: grass cutting for snow clearing, lake fishing for ice fishing, and Mrs Aho's garden for her roof. Firewood, mail, towing and scrap stay the same. No extra summer job at launch |
| 27 | What do things cost? | clothes and tyres for the other season are 25% cheaper. Everything else costs the same all year. New: summer tyres 60 D, a raincoat that keeps you dry 60 D, and ice cream 4 D |
| 28 | What does a new player get in summer? | the same first hour on a light summer evening: the van's battery is weak after the winter, and it still starts within three tries. Everyone sees the season and the days left on the loading screen, the map and the notebook. A small push sends more new players to winter servers. Roblox can't promise it, because joining friends counts for more |
| 29 | What about private servers? | they remember their season, day and time, and go on where they stopped. The owner gets a button, "Turn the year tonight". Public servers always start in winter |
| 30 | How do you get around without a car? | the kick-sled gets four little wheels, 14 km/h on roads, and Mrs Aho rides hers too. The rowboat has two seats, goes as fast as walking, can't sink, and returns to its jetty when you leave it for 5 minutes |
| 31 | Is there a goal for summer? | Halvor's winter list, which you can skip: antifreeze in your cars, winter tyres in the barn, 40 logs in the woodshed and a warm jacket. Finished before the snow, it gives the farm 100 D, and the first time also the badge "Ready for winter" |
| 32 | When do we build summer? | Phase 1 is winter only, but all the code already asks which season it is. Phase 2 brings how summer looks, weather, mud, tyres, swimming, the rowboat and the summer jobs. Phase 3 brings the gravel track and the Gravel Cup, then dirt and washing last. Both phases get longer, by how much we know after the season test. If time gets short, dirt and washing move to an update first, then the heatwave and the winter list |
| 33 | What counts as a pass for the season test (row 11)? | the eight lines in file 06, section 13.2, all true after 6 turns in a row. It runs in two parts: 8 players in Studio on your PC, then your phone in the online test place with 7 robot players. You had no cheap phone yet on 22 December, so the first six lines are judged on the PC and the last two wait for a phone |
| 34 | What if the cheap phone can't do it? | first a loading screen of up to 10 seconds instead of the 3-second fade. If that still fails, each server keeps one season and never turns. The chat asks you before it uses the second one |
| 35 | And the nine small things? | Eino moves his huts to the beach by the harbour. The grandstand moves to the gravel track overnight, with the tape and the helmet hidden in it. Tuisku's snow blade and the snow blower become mowers. Fish prices stay the same, zander replace burbot at night, and Big Mauno bites at dawn in a heatwave. Eino's lost auger and Nyberg's lost thermos are winter only. A car driven into the lake comes home the next morning for 350 D. You can chop up the fallen tree yourself or wait for Pekka. Greta's races run until 19:30. Food never spoils in any season |

## Decided before

| Date | Question | Answer |
|---|---|---|
| 20 December 2026 | How does the game look? | low-poly models with real photo textures, kept small for phones (main plan, section 10) |
| 21 December 2026 | Where does the code live? | in the GitHub repository `old-tmp-stuff-2`, public since 27 December 2026, copied from your `roblox-game-template` with a fresh history |
| 21 December 2026 | Keep Windows Smart App Control on, though it blocks `pesde`? | yes. `bash tools/get-packages.sh` copies in the packages CI installed instead (`CLAUDE.md`) |
| 22 December 2026 | On which side does the driver sit? | on the left, and cars drive on the right side of the road, as in Finland, Norway and Sweden (file 01, sections 2 and 13) |
| 22 December 2026 | Which feels better in a turn on snow, the grip helper on or off? | on. So driving with keys starts with it on (file 01, section 12.7). A gamepad still starts with every assist off, and touch with all of them on |
| 22 December 2026 | How do the driving, the bolts and the cold engine feel? | "All three feel good". So the three tests have passed on the PC. The phone is still open, because you have no cheap one yet (file 05, section 8) |

## Still open

No question about the main plan or summer is open. The three tests of Phase 0 left rows 36 to 42, the plan for
Phase 1 brought rows 43 to 50, and the season test row 51. Say yes to the recommended answer, or say what you want
instead. One yes to all of them clears the list.

On 23 December 2026 you told the main chat to start Phase 1 and to ask nothing that night. So the chats build with
the recommended answers for now. That is not your yes yet, and each of them can still change. The reasons for
rows 43 to 50 are in file 07.

| # | Question | Recommended answer |
|---|---|---|
| 36 | Should there be a Loosen all, like Tighten all? Taking a wheel off is four bolts by hand every time | yes, with the same rule: once you have fitted that part 3 times |
| 37 | Should quick taps in the rhythm of the clicks turn a bolt faster than holding it? | no. You said the bolts feel good, so holding stays the way to do it. If it gets dull on a whole car, we try the taps |
| 38 | Should the buttons in Work mode be as big as Roblox's jump button on a small phone too (file 04, section 10.3)? They are 60 pixels high there, and the jump button is 70 | no. Four of them stand above each other at each side, and four of 70 don't fit. A real phone shows whether 60 is enough |
| 39 | How early should players get the socket set? All 200 bolts take 8 minutes with the wrench, and under 5 with the socket set | as planned: a player alone buys it in the third session, about an hour in, before the engine work starts (file 03, section 8.3) |
| 40 | Should the Kettu be quicker? It takes 19.5 seconds from 0 to 100 km/h and gets no faster than 127 km/h. The plan says 16 seconds and 130 km/h | not now. You said the driving feels good, so the car stays as it is, and file 01 gets these two numbers. If it feels slow on the real map in Phase 1, one number makes it quicker: with 97% of the engine's power at the wheels instead of 85% (file 01, section 8.2), it takes 16 seconds and reaches 138 km/h |
| 41 | Do the van's starter, its catch and its idle sound like one engine to you? They are different recordings, and the chats can't hear them | keep them for now, and make one set of sounds from one old engine with the engine sounds in Phase 2. If one sounds wrong to you now, say which, and it goes first |
| 42 | Should the phone buzz for a moment when the engine catches? | yes, a short buzz, like the one for each click of a bolt. You feel it on a real phone before it stays |
| 43 | Does the Kettu drive at the end of Phase 1? | no. She stands on her own four wheels with a glowing dashboard, and her engine is built up to the cylinder head on the stand. You drive the van |
| 44 | Where do the pistons, the oil pump and the head gasket come from in Phase 1? Oskari's garage opens in Phase 2 | good pistons lie in the box MOTOR, Mirja sells the pump (140 D) and the gasket (45 D) until Oskari opens, and the letters come back once every day in the game |
| 45 | What stays out of Phase 1? | the list in file 07, question 3: farms 3 to 8, the sauna, thirst and tiredness, the paper map, the settings page and more. If time runs short, the moose goes next. Sleep stood here too. On 27 December 2026 you asked for "sleeping in a bed", so it is in Phase 1 now |
| 46 | When do you get a cheap Android phone? | before order 4, bought or borrowed: a Moto G05, an Oppo A18 or another one with 2 to 4 GB of memory. Phase 1 can't end without one |
| 47 | What happens to your farm when you press Stop in Studio? | it is gone, always. Your real farm lives in the published test place in the Roblox app, from order 7 on |
| 48 | Who moves a car, the device of its driver or the server? | the driver's device, as the authority test advises. The server still puts a cheating car back |
| 49 | What does a new player start with? | gears that change by themselves, also with keys and a gamepad, and a warmth bar that is about half full |
| 50 | May a friend ride in the back of the van? | yes, on a box in the cargo bay, and nobody gets a fine for it |
| 51 | Should the snow on the ground get a real pattern, with grains and small hollows? Now it is one plain colour. For a pattern, Studio stores a small picture file in your Roblox account | yes, but only when the real map is made, from Roblox's own snow pictures. For the season test the plain colour is enough, and no more files are stored before you say yes (`docs/specs/season-test.md`) |

An answered row keeps its number and moves up to the decided ones. A new question goes in the table
here with the next number: the question, and your idea for an answer. Two technical ones wait in
`docs/specs/setup.md`, under "For you to decide later".
