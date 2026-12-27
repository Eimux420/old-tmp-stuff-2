# Cold Start: Phase 1, the first 30 minutes

Version 1, 23 December 2026. This file says who builds what in Phase 1, in which order, and what Phase 1 does
differently from files 00 to 03. The way of working is in file 05.

Orders 1 to 6 follow the player's own first half hour along the real road in plain blocks, because you judge by playing. Ten minutes can be played after order 4, and all thirty after order 6. The test panel, the day on the phone, a drawer for each system in the save and models that show up by their name come early, because they are cheap now and expensive later. The Kettu doesn't drive yet, because no player drives it before Phase 2. Real saves come in order 7 and not in order 1, because until then a farm can change its shape for free. Two farms and crews follow, because they stand on those saves. The looks, the sounds, the phone and the testers come last, because only the walk-through shows what is worth polishing. The main plan gives Phase 1 six weeks. That means two orders a week, the walk-through at the start of week 4, and about one pull request a day for you.

On 23 December 2026 you told the main chat to start. So order 1 runs already. Each piece is on a branch of its
own, on top of the branch it needs, and nothing goes into `main` before your yes to it. The questions at the end
still wait for you. Until you answer them, the chats build with the recommended answers and keep what hangs on
one easy to change.

## The table

| Order | Branch | Who | Size | After |
|---|---|---|---|---|
| 0 | `phase-1-plan` | Main chat | S | `docs-corrections` |
| 0 | `kettu-body` | Model maker | L | `kettu-models-1` |
| 1 | `van-body` | Coder A | M | `phase-1-plan`, `authority-test`, `seat-exit`, `season-test` |
| 1 | `grey-map` | Coder B | L | `phase-1-plan`, `season-test` |
| 1 | `phase-1-shared` | Coder C | L | `phase-1-plan`, `profilestore`, `light-settings` |
| 1 | `trial-place` | Main chat | S | `phase-1-plan` |
| 2 | `van-cold-start` | Coder A | M | `van-body`, `grey-map`, `phase-1-shared` |
| 2 | `one-button` | Coder B | M | `grey-map`, `phase-1-shared` |
| 2 | `clock-and-panel` | Coder C | M | `grey-map`, `phase-1-shared` |
| 2 | `van-model` | Model maker | L | `kettu-body`, `van-body` |
| 3 | `farm-yard` | Coder A | L | `grey-map`, `phase-1-shared`, `van-cold-start`, `one-button`, `clock-and-panel` |
| 3 | `hands-cargo` | Coder B | M | `van-body`, `phase-1-shared`, `one-button` |
| 3 | `mirja-shop` | Coder C | M | `grey-map`, `phase-1-shared`, `one-button` |
| 4 | `van-on-the-road` | Coder A | L | `farm-yard`, `clock-and-panel`, `one-button` |
| 4 | `kettu-on-blocks` | Coder B | L | `farm-yard`, `hands-cargo` |
| 4 | `warmth-stove` | Coder C | L | `clock-and-panel`, `farm-yard`, `mirja-shop`, `hands-cargo` |
| 4 | `phone-day` | Developer | S | `van-cold-start`, `clock-and-panel`, `farm-yard`, `mirja-shop` |
| 4 | `kettu-models-2` | Model maker | L | `van-model` |
| 5 | `halvors-notes` | Coder A | M | `farm-yard`, `mirja-shop`, `kettu-on-blocks`, `warmth-stove` |
| 5 | `seat-and-battery` | Coder B | M | `hands-cargo`, `mirja-shop`, `kettu-on-blocks` |
| 5 | `starter-job` | Coder C | M | `grey-map`, `one-button`, `mirja-shop` |
| 6 | `opening` | Coder A | L | `van-on-the-road`, `clock-and-panel`, `farm-yard`, `warmth-stove`, `halvors-notes` |
| 6 | `engine-stand` | Coder B | M | `seat-and-battery` |
| 6 | `hunger-food` | Coder C | M | `one-button`, `mirja-shop`, `warmth-stove` |
| 6 | `farm-models` | Model maker | L | `farm-yard`, `kettu-models-2` |
| 6 | `find-testers` | Developer | S | nothing |
| 7 | `walk-through` | Developer | S | `opening`, `engine-stand`, `hunger-food`, `starter-job` |
| 7 | `friends-see-you` | Coder A | M | `opening` |
| 7 | `guided-bolting` | Coder B | M | `engine-stand`, `warmth-stove` |
| 7 | `live-save` | Coder C | L | `opening`, `engine-stand`, `starter-job`, `hunger-food` |
| 8 | `road-and-moose` | Coder A | M | `walk-through`, `friends-see-you` |
| 8 | `sounds` | Coder B | M | `walk-through`, `guided-bolting` |
| 8 | `two-farms` | Coder C | L | `walk-through`, `live-save` |
| 8 | `road-models` | Model maker | M | `grey-map`, `farm-models` |
| 9 | `phone-pass` | Coder A | L | `road-and-moose`, `two-farms`, `road-models` |
| 9 | `start-and-end` | Coder B | M | `opening`, `engine-stand`, `live-save`, `road-and-moose` |
| 9 | `crew-join` | Coder C | L | `two-farms`, `friends-see-you` |
| 9 | `village-models` | Model maker | L | `grey-map`, `road-models` |
| 10 | `first-testers` | Developer | M | `find-testers`, `sounds`, `phone-pass`, `start-and-end`, `crew-join` |
| 11 | `fixes-road` | Coder A | M | `first-testers` |
| 11 | `fixes-bolts` | Coder B | M | `first-testers` |
| 11 | `fixes-farm` | Coder C | M | `first-testers` |
| 12 | `testers` | Developer | L | `fixes-road`, `fixes-bolts`, `fixes-farm`, `village-models` |

S is half a day, M a day and L two days for one chat.

## What Phase 1 does differently

Files 00 to 03 describe the whole game. In these points Phase 1 does something else, so that the first 30 minutes
work without the rest. Where a coder finds both, this list wins until Phase 1 ends.

| Topic | In the plan files | In Phase 1 |
|---|---|---|
| Season | Winter and summer take turns (06) | Always winter. All code still asks which season it is |
| Weather and road snow | Weather changes, and roads get snowed in (02, section 3; 01, section 12.2) | It snows a little all the time, at -15 to -7 °C, and the snow on the roads stays the same |
| The van's battery | A battery at 45% that can run down (01, section 13) | The battery never falls below 50% |
| The van's petrol | Village pumps, and Bengt's tow for a van that is stuck (03, section 8.1) | The tank can run empty, and then the engine stops and does not start. You asked on 24 December for "a gauge so the fuel runs out", and it is in since 27 December 2026. One pump beside Mirja's shop fills up, and the post at the gate gives 5 litres. A jerrycan with 10 litres from Mirja is coming |
| Sleep | Fills the energy bar, and there are naps (02, section 4.5) | Only the night in a bed, from 18:00 to 06:00. No energy bar and no naps |
| Gears | Automatic gears only with touch (01, section 12.7) | Gears that change by themselves for everybody. By hand in the small Setup list |
| Riding in the back | A fine for each rider outside a seat (03, section 7) | A box in the van's cargo bay is a fourth seat, and there is no fine for it |
| Warmth at the start | A full bar | About half a bar, so that the cold is felt in the first minutes |
| An empty bar | A knock-out, a revive or the Health Centre with its bill (02, section 8) | The screen fades, and you wake up at home. No bill |
| Matches | Needed for a stove (02, section 6.3) | Nobody needs any |
| Mirja's shop | Open from 06:00 to 22:00, with a night bell (03, section 3.1) | Never closes. She also sells the café's pie, bun and coffee |
| The starter job | Once, in one of two kinds (03, section 6.1) | Only the letters. They come back once every day in the game |
| Pistons, oil pump, head gasket | Cracked, missing and blown. Oskari sells new ones (01, "The 55 parts") | Good pistons lie in the box MOTOR. Mirja sells the pump (140 D) and the gasket (45 D) until Oskari opens |
| Carrying things | Small parts such as the head gasket ride in the backpack (01, "The 55 parts") | You carry the gasket in your hands. The backpack has eight places, for food, and the van has four for big things |
| Which farm you get | You pick a free one on the paper map (03, section 4.3) | The nearest free one. There are two farms |
| Halvor's notes | A new one appears in the barn at 05:00 (03, section 10.1) | The next one is there at once. Notes 6 to 9 wait for Phase 2, and note 11 has words of its own |
| The end of the first hour | Sauna, sleep and a note for tomorrow (00, section 6) | A warm stove, supper and a card that says thank you |

What moves to Phase 2 as a whole stands in question 3 at the end of this file.

## The pieces

### Order 0

#### `phase-1-plan` (Main chat, half a day)

This table goes into file 05, and your answers to the decisions below go into Questions to decide.md. Pieces with the same order number run at the same time, as in Phase 0. The plan files also get one list of everything that Phase 1 does differently, so no coder has to guess. The weather and the snow on the roads stay the same. The van's battery never falls below 50%, but its petrol can run out. An empty bar takes you home without a bill. The letters come back once every day in the game. Mirja never closes, and she also sells the café's pie, bun and coffee. You get the nearest free farm instead of picking one. Halvor's next note is there at once and not only in the morning, and notes 6 to 9 wait for Phase 2. The pistons in the box are good, Mirja sells the oil pump and the gasket, and you carry the gasket in your hands. The backpack has eight places and the van has four. Nobody needs matches. A thank you card takes the place of the note for tomorrow. What moved to Phase 2 stands there too. The phone test that Phase 0 still owes becomes phone-day, so Phase 0 can end without a phone. File 05 gets one new rule: each order has at most one small pull request for shared files. It is made while the order before runs, the main chat checks it, and you only press Merge.

- **The player can:** Nothing to play. It keeps three coders from asking you the same thing.
- **Merged first:** `docs-corrections`
- **Owns:** `docs/game-design`
- **Shared files:** none
- **How the developer tries it:** Nothing to try in Studio. Read the table once in the pull request, and ask about every line that is not clear. Merge it first, because the coders read these files.

#### `kettu-body` (Model maker, two days)

The Kettu's orange body in the shape you chose, "the box". The model maker has already started it. It looks as on the day you arrive, by the list in file 01. On the car are both front corners, the rear axle, the heater, the dashboard, the left door and a cracked windscreen. Missing are the bonnet, the right door, both bumpers, the lights, the wipers, the seats, the steering wheel and the radio. The grille belongs to the front bumper, so its four chrome bars come off the body again. The engine bay is empty, the dashboard can glow, and the car stands on four wooden blocks. The doors and the bonnet of the first set still fit. The points for all 55 part places, the wheels and the seats sit on one fixed piece, so parts can come off one by one in Phase 2. Nothing is uploaded before your yes. Coder B puts the body into the game in kettu-on-blocks.

- **The player can:** Stand in front of a real orange Kettu instead of plain blocks.
- **Merged first:** `kettu-models-1`
- **Owns:** `assets/models`
- **Shared files:** none
- **How the developer tries it:** 1. Look at the pictures and say yes, or what to change. 2. Say yes to the upload. 3. The main chat puts the body beside the test car in your window. Press Play, walk round it and look into the engine bay and the cabin. 4. Does she look worth the work? 5. Once kettu-on-blocks is merged, she stands in your barn.

### Order 1

#### `van-body` (Coder A, a day)

The authority test says that the driver's own device should move a car, and not the server. So with your yes to the decision below, the code for the other way goes out first. Then the Valko van becomes the second car that drives, on the same driving code as the Kettu. It has its own numbers from file 01, sections 13 and 14.4: 1,250 kg, 68 hp, at most 120 km/h and three seats. Its body is plain grey blocks in the real size, with named points for the seats, four cargo places, the wheels and the headlights. If you say yes to it below, a box in the back is a fourth seat. The finished model later takes the blocks' place by those names. Its engine simply runs for now.

- **The player can:** Drive a heavy van on snow and ice with your friends in it. Until now there was only the test Kettu.
- **Merged first:** `phase-1-plan`, `authority-test`, `seat-exit`, `season-test`
- **Owns:** `Modules/Systems/Gameplay/VehicleSystem`
- **Shared files:** none
- **How the developer tries it:** 1. Open Cold Start Staging in Studio, write "connect van-body" to the main chat, wait for "ready" and press Play (F5). Every piece is tried this way, and the main chat has played it before you. 2. The van stands beside the test Kettu. Press E at its left front door. 3. Drive over snow and ice, brake hard and turn. 4. Do the same in the Kettu. The van should feel bigger and lazier, and still easy to drive. 5. Press X to get out.

#### `grey-map` (Coder B, two days)

The real land between the village and farms 1 and 2, in plain grey shapes at the places of file 03. It has the village street with the shop, the job board, six houses with mailboxes, the church tower and street lamps, the road west, both farm lanes and two empty yards. A script builds it from tables, with the ground and the plain builders that Coder B made for the season test. So the map lives in Git, and no publish can lose it. Phase 1 has no paper map, and in falling snow you see only about 140 metres far. So signs show the way. Where each lane meets the road, a signpost names the village and the farms. The names Koivuranta and Granlund stand at the gates. A wall of snow with a sign closes both ends of the built road. Every piece of road knows its name, its surface and which way it goes. Each kind of ground is kept apart from the start, and buildings carry no snow, so summer fits later. The street lamps carry a mark, so the clock can light them. The old test grounds lie far away, and a sign in the village takes you there and back.

- **The player can:** Walk through Frostvik and drive the real road to the farm.
- **Merged first:** `phase-1-plan`, `season-test`
- **Owns:** `Modules/Systems/Gameplay/MapSystem (new)`, `Modules/Systems/Gameplay/SeasonSystem`, `places/main/src/Workspace`
- **Shared files:** none
- **How the developer tries it:** 1. The main chat connects your window. Press Play. 2. You start in the village street. Find the shop, the job board, the mailboxes and the church tower. 3. Get into the test car that waits there and follow the signs west. After about a minute and a half a lane leads to the yard of farm 1. 4. Drive half a minute further to farm 2, and on until the wall of snow. 5. Drive back to the village by the signs alone. 6. Say what is too far, too empty or hard to find.

#### `phase-1-shared` (Coder C, two days)

What everybody builds on next, in two pull requests. It begins without a Studio window. Coder A and Coder B can start order 2 after the first one, and Coder C makes the second one before clock-and-panel. In the first one a farm and a player get one record each. That is the list of everything the game has to remember about them. Each record has a drawer for every system, and each system says from its own folder what may lie in its drawer. The save code of Phase 0 opens such a record in memory for everyone who joins. One list names every place where a thing can be, now also the van's cargo places and a spot on the ground, because the save code refuses a place it doesn't know. Small helpers follow: messages between systems, an id for each thing that no other farm uses, and screen sizes and colours. One helper answers the question "may this player do this?" for using, fitting and loosening, and at first it says yes to everyone. Another one lends out the camera, the thumbstick, the chat, jumping and the seats' buttons, and puts them back afterwards. The second pull request hands out finished models by name, and plain blocks while a model is missing. It also makes the game load only what is near you, which Roblox calls streaming, and takes the template's example system out. CLAUDE.md gets three rules. A system keeps its things by farm. It can take one farm away again. And it shows what happens, such as "stove lit", "bought" or "door opened", so others can listen without touching its folder.

- **The player can:** Nothing new. Every later piece reads and changes the same farm, so real saves fit in later and nothing gets built twice.
- **Merged first:** `phase-1-plan`, `profilestore`, `light-settings`
- **Owns:** `Modules/Shared`, `Modules/Utilities`, `Modules/Systems/Core/SaveSystem`, `Modules/Systems/Gameplay/ExampleSystem`, `places/main/default.project.json`, `CLAUDE.md`
- **Shared files:** This piece is the shared change: Shared/Types.luau, new files in Utilities, default.project.json and CLAUDE.md.
- **How the developer tries it:** 1. The main chat connects your window. Press Play. 2. The Output window shows one line with "Data OK" and one with "Farm opened", and nothing red. 3. Turn a bolt and start the cold engine. Both feel as before. 4. Streaming shows only in a published place. So for the second pull request open the trial place, or Cold Start Staging after the merge. Drive the test Kettu to the end of the lanes and back. The game never stops to load, and nothing is missing.

#### `trial-place` (Main chat, half a day)

Some things show only in a published place: real saves, streaming and a real phone. Today a branch is published only after you have merged it. So the script that publishes Cold Start Staging learns to put one branch into our third Roblox place, where today only the automatic tests run. That is the trial place. Its saves are its own, so a test there can't harm a farm in Cold Start Staging. The main chat first checks that your account may join it. Nobody has tried this yet. If it doesn't work, those things are tried right after the merge, as today.

- **The player can:** Nothing new. But you can try real saves and a phone before you merge.
- **Merged first:** `phase-1-plan`
- **Owns:** `tools/ci`, `.github/workflows`
- **Shared files:** none
- **How the developer tries it:** 1. The main chat puts a branch there and sends you the link. 2. Open the link in the Roblox app on the PC and join. 3. Drive a car, turn a bolt and start the cold engine. All is as in Cold Start Staging.

### Order 2

#### `van-cold-start` (Coder A, a day)

The cold engine moves out of the half test van into the van that drives, and its folder goes over from Coder C to Coder A, so one chat joins the two. Engine off means no drive. There is one set of keys, one camera and one screen: choke and Start while the engine is off, pedals while you drive. The gas belongs to the driving alone. One gamepad button does two things today, as file 04 says, and now it gets one job. Key, choke knob, fan, smoke, sound and headlights move with the van. Cars also ask the real road which way it goes, and not only the old test lanes, so the steering help for phones works there too. A new player's first cold start works within three tries. If you say yes to both below, gears change by themselves for everyone, and a phone buzzes once when the engine catches. The small Setup list of the driving test stays until there is a settings page. The half van goes.

- **The player can:** Pull the choke, hold Start, hear the engine catch and drive off. That is the heart of the first minute.
- **Merged first:** `van-body`, `grey-map`, `phase-1-shared`
- **Owns:** `Modules/Systems/Gameplay/VehicleSystem`, `Modules/Systems/Gameplay/EngineSystem`
- **Shared files:** Yes, in the small pull request of order 2: Shared/Sim/EngineSim.luau learns whether the engine is running. Coder A makes it at the end of order 1.
- **How the developer tries it:** 1. The main chat connects your window. Press Play. 2. Sit down in the van and press W. Nothing moves. 3. Press C until the choke is out, then hold F until the engine catches. 4. Drive off, and push the choke in with Shift + C. 5. Switch it off with F while you roll. The van rolls out. 6. Once as a Galaxy A06, the small phone that Studio can show you. Choke, Start and pedals never cover each other. Let go of the steering on the road west, and the van stays on the road.

#### `one-button` (Coder B, a day)

One list of everything you can use where you stand, and one button for the best choice: E, X on a gamepad, or a tap. One place, on the server and on each device, knows whether you walk, carry, bolt, sit or read, and says which keys work. It borrows the camera, the thumbstick and the chat from the helper in phase-1-shared, and so do the bolts from now on. Parts and seats come onto the list first, then the doors of the shop and of two houses. How fast you walk is set in one place too: 12 studs a second, 18 when you run and 10 on ice. A stud is Roblox's own unit, 28 cm. With a big part in both hands you are slower and can't run. A run button comes for keys, gamepad and touch, and other systems can ask this place to slow you down. The seats keep their own button underneath until van-on-the-road, so this piece stays out of Coder A's folder.

- **The player can:** Open doors, run, and always see one button that does what it says, also with a wheel in your hands. Today a seat and a part can both show E, and only the seat hears it.
- **Merged first:** `grey-map`, `phase-1-shared`
- **Owns:** `Modules/Systems/Core/UseSystem (new)`, `Modules/Systems/Gameplay/PartSystem`, `Modules/Systems/Gameplay/MapSystem`
- **Shared files:** none
- **How the developer tries it:** 1. The main chat connects your window. Press Play. 2. Open the shop door with E, walk in and out. 3. Hold Shift and run along the street. 4. Take the sign to the bolt test, pick up a wheel and walk once round the car. The button says Fit where the wheel fits, and never Sit. You are slower and can't run. 5. Put the wheel down beside a seat. Only one button shows at a time, and it does what it says. 6. Once as a Galaxy A06.

#### `clock-and-panel` (Coder C, a day)

The clock of the server, on top of the sky that the season test already draws. Its rules are built first, without a Studio window. A new server starts at 07:30, an hour takes 75 seconds, and the night runs twice as fast and is blue, never black. Street lamps go on at dusk, snow falls, and the air has -15 to -7 °C. The weather stays the same all through Phase 1, and the season always says winter. With it comes a test panel that only you and the chats can open. It takes you to a place and sets the hour. It shows how many pictures a second you get and how much memory the game uses, and it can fill the world with test boxes for phone-day. Each later system adds its own buttons from its own folder, and each coder moves their Phase 0 test board behind the panel in their next piece.

- **The player can:** See morning, dusk and a blue night over Frostvik. You yourself reach what you want to try with one tap instead of a long drive.
- **Merged first:** `grey-map`, `phase-1-shared`
- **Owns:** `Modules/Systems/Gameplay/ClockSystem (new)`, `Modules/Systems/Gameplay/SeasonSystem`, `Modules/Systems/Tooling/DevToolsSystem`
- **Shared files:** none (its message to the server, Dev, is already in the list)
- **How the developer tries it:** 1. The main chat connects your window. Press Play. 2. Open the panel with the button at the top right. 3. Tap Dawn, Day, Dusk and Night, and walk through the village in each. 4. Tap Farm 1 and Village. You stand there. 5. Say if the night is too dark to drive in, and if the snow is too thick.

#### `van-model` (Model maker, two days)

The van in Blender to the sizes of file 01: a boxy van of 1987 with doors, windows and headlights. Inside are a dashboard with choke knob, key, dials and start lights, three seats and the cargo bay. The wheels sit on hubs, so they can turn and steer. It has the same named points as the block van. First come the pictures for your yes, then the upload. Coder A puts it into the game in van-on-the-road.

- **The player can:** Sit in a van that looks like one, from the first second of the game.
- **Merged first:** `kettu-body`, `van-body`
- **Owns:** `assets/models`
- **Shared files:** none
- **How the developer tries it:** 1. Look at the pictures and say yes, or what to change. 2. Say yes to the upload. 3. The main chat puts the van into your window. Press Play, walk round it and look in at the driver's door. 4. Can you read every dial from the seat? 5. You drive it once van-on-the-road is merged.

### Order 3

#### `farm-yard` (Coder A, two days)

Your farm in plain blocks in the yard of farm 1, built from the record that phase-1-shared keeps in memory, in two pull requests. The first one is the farm itself. The house has a kitchen and living room with a stove, a woodbox with 10 logs and a table with chairs, a bedroom for the owner with one bed, and a friends' room with three beds. Each room has a lamp. Two papers from Halvor hang there. By the friends' doorway: "Four beds. In 1979 my whole race crew slept here. The Kettu needs a crew again." Over the owner's bed: "The quiet room is yours." In the barn a work lamp shines on the Kettu on its four blocks, so you can still work when it is dark. The Kettu has only what the list in kettu-body names, so no bonnet, no right door, no bumpers and no lights. Beside it are the engine block on its stand, three boxes marked MOTOR, BODY and SEATS, four wheels at the wall and the cracked battery. What lies where is a list of its own here, so Shared/Data/Parts stays as it is. Your van waits at the gate. The second pull request makes one place on the server that builds the farm and both cars, always in the same order, takes them away and builds them again. It says when a farm is ready, and it can bring the van home to the gate with its load. Until two-farms, the first player's record builds farm 1. Everyone else is a guest who starts at the gate and may use everything. The test board of the cold start moves behind the new panel here, with a button "Warm engine".

- **The player can:** Come home: drive up your lane, open your house and your barn, and find the Kettu.
- **Merged first:** `grey-map`, `phase-1-shared`, `van-cold-start`, `one-button`, `clock-and-panel`
- **Owns:** `Modules/Systems/Gameplay/FarmSystem (new)`, `Modules/Systems/Gameplay/VehicleSystem`, `Modules/Systems/Gameplay/EngineSystem`
- **Shared files:** none
- **How the developer tries it:** 1. The main chat connects your window. Press Play. You start at the gate of farm 1. 2. Start the van and drive to the house. 3. Go in and find the stove, the woodbox and the beds. 4. Open the big barn door, walk round the Kettu and read the three boxes. 5. Tap Night on the panel. You still see every box and every wheel. 6. With the second pull request, tap "Leave and come back". The farm goes, and then all is as it was. 7. Say if the way from the gate to the barn is clear without a word.

#### `hands-cargo` (Coder B, a day)

One pair of hands for everything you can carry. A small pull request brings four calls that others need: put a new thing into the world, list where everything is, put it all back, and take away everything of one farm. They still use today's code, so farm-yard and mirja-shop need not wait. Then picking up, putting down, storing and taking out move from the part code into a system of their own. The van gets its four cargo places. What you load is held fast and changes nothing about how the van drives. A thing stays where you put it, however far you drive, and comes back if it falls out of the world. The list also says where on the ground a thing lies. What somebody holds gets a place at the farm just before a save is written, because a save can't keep a thing that is in a hand.

- **The player can:** Load a wheel and a battery into the van, drive home and take them out. Today a loose part jumps back once it is 90 studs away.
- **Merged first:** `van-body`, `phase-1-shared`, `one-button`
- **Owns:** `Modules/Systems/Gameplay/ItemSystem (new)`, `Modules/Systems/Gameplay/PartSystem`
- **Shared files:** Yes, in the small pull request of order 3: the four calls of the new ItemSystem, so Coder A and Coder C can use them from the first day. Coder B makes it at the end of order 2. The messages PickUp, Drop, Store and Take are already in the list.
- **How the developer tries it:** 1. The main chat connects your window. Press Play. 2. A wheel and a battery lie beside the van in the village. Put both into the back. 3. Drive to farm 1 and brake hard twice on the way. Both stay. 4. Take the battery out and put it down in the yard. 5. Drive to the village and back. It still lies there.

#### `mirja-shop` (Coder C, a day)

Money and Mirja's shop. The rules for money and prices are built first, without a Studio window. You have 300 D. The counter sells a battery for 120 D, an oil pump for 140 D and a head gasket for 45 D. What you buy stands on it as a real part that you carry out. The server checks money, price and distance. What Mirja sells in Phase 1 is the shop's own list, and the shop never closes. The screen gets its fixed places for the bars, the goal, one warning at a time and your money, which shows when it changes. Your money is sent only to your own screen.

- **The player can:** Buy a battery and watch your money go from 300 to 180 D.
- **Merged first:** `grey-map`, `phase-1-shared`, `one-button`
- **Owns:** `Modules/Systems/Gameplay/EconomySystem (new)`, `Modules/Systems/Core/HudSystem (new)`, `Modules/Systems/Core/SaveSystem`
- **Shared files:** none
- **How the developer tries it:** 1. The main chat connects your window. Press Play. 2. Walk into the shop and buy the battery at the counter. You have 180 D left. 3. Buy the oil pump. You have 40 D left. 4. Try to buy the head gasket for 45 D. The shop says no, and why. 5. Carry the battery out of the door.

### Order 4

#### `van-on-the-road` (Coder A, two days)

What a stranger needs on a winter road. Unstuck sets a stuck van upright or back on the road, with the code that the authority test already has for it. The server checks it, and the button shows its 60 seconds. A switch turns on two headlights that reach far. The engine feels the real air, so a half warm van needs less choke. The battery never falls under 50%. The van has a 50-litre tank and burns 0.12 litres a minute and 1.1 litres more for each km. The dial TANK shows it, and its lamp lights up at 6 litres. With an empty tank the engine stops and will not start: "Out of petrol". A button at the gate says "Bring the van home", for whoever comes back without it, and gives an empty van 5 litres. It is free for now, and later Bengt does it with his tow truck. A van that falls out of the world comes home too. The seats' own buttons go, because one-button does their work now. Coder A also puts the finished van in, with its wheels, lamps and dials.

- **The player can:** Drive through the night with lights, get out of a ditch by yourself, and never walk seven minutes because the van is somewhere else.
- **Merged first:** `farm-yard`, `clock-and-panel`, `one-button`
- **Owns:** `Modules/Systems/Gameplay/VehicleSystem`, `Modules/Systems/Gameplay/EngineSystem`
- **Shared files:** none (its message to the server, Unstuck, is already in the list)
- **How the developer tries it:** 1. The main chat connects your window. Press Play. 2. Drive into a ditch until the wheels only spin, and press Unstuck. The van stands on the road, and the button counts down. 3. Drive for two minutes, switch off, and start again with half the choke. 4. Tap Night on the panel and switch the lights on (L). Drive to the village and home again by the signs alone. Say if you see enough. 5. Leave the van in the village, tap Farm 1 on the panel and press the button at the gate. The van is there. 6. Press V, drive, and watch the finished wheels from behind.

#### `kettu-on-blocks` (Coder B, two days)

The bolt test moves into your barn, onto the Kettu that stands there, and the old test car goes. A part's place is found by its name anywhere on the car, so the engine stand later fits without new code. Coder B puts in the finished orange body, the left door and the finished wheels. The four wheels from the wall go on with 16 nuts, and after three wheels Tighten all does the fourth. This count of what your hands have learned is called Know-how, and it goes into the player's record from the first day. Then you hold "Lower the car" for three seconds, and the Kettu stands on its own wheels. It stays parked there for all of Phase 1. The part code also learns to take one farm's car and parts away and to forget them, because later farms come and go.

- **The player can:** Put the wheels on your own Kettu in your own barn.
- **Merged first:** `farm-yard`, `hands-cargo`
- **Owns:** `Modules/Systems/Gameplay/PartSystem`, `Modules/Systems/Gameplay/FarmSystem`
- **Shared files:** Yes, in the small pull request of order 4: Shared/Data/PartValues.luau gets a value for a car that stands on its blocks. Coder B makes it at the end of order 3.
- **How the developer tries it:** 1. The main chat connects your window. Press Play. Go to the barn. 2. Take a wheel from the wall, fit it and tighten its four nuts. 3. Tap Night on the panel and do the next two by the light of the work lamp. 4. On the fourth, hold F for Tighten all. 5. Hold "Lower the car". 6. Tap "Leave and come back". The Kettu still stands on all four wheels. 7. The wheels should take two to three minutes. Say if it got dull, and at which wheel.

#### `warmth-stove` (Coder C, two days)

Warmth by the rules of file 02: the air outside, in the house, in the barn and in the van. The rules are built first, without a Studio window. The van is hardly warmer than outside until its engine has 60 °C, after about a minute and a half of driving. Coder C works that out from the engine temperature that the van already shows. Frost creeps in from the edges of the screen below 50%, and you shiver below 35%. One tap lights the stove with a log from the woodbox, and the room is warm after about a minute. A log burns for two minutes, so the woodbox has 10 logs again each morning and each time the farm loads. When you come back another day your bar is full, but the house has 8 °C and the stove is out. When the bar is empty the screen fades to white, and you wake up at home beside the stove, with no bill. What you held lies beside you. The van stands at the gate again with its load, unless a friend sits in it. Guests may come in and warm up. If you say yes to it below, a new player starts with about half of the bar.

- **The player can:** Get cold, light the stove and watch the frost melt.
- **Merged first:** `clock-and-panel`, `farm-yard`, `mirja-shop`, `hands-cargo`
- **Owns:** `Modules/Systems/Gameplay/SurvivalSystem (new)`, `Modules/Systems/Gameplay/HomeSystem (new)`, `Modules/Systems/Core/HudSystem`
- **Shared files:** Yes, in the small pull request of order 4: the new file Shared/Sim/Needs.luau with the rules for the bars. It goes in together with the change for kettu-on-blocks.
- **How the developer tries it:** 1. The main chat connects your window. Press Play. 2. Tap Warmth 52% on the panel and stand outside. Frost comes in from the edges. 3. Go in and light the stove. The bar climbs and the frost melts. 4. Tap "Warm engine" and sit in the van. You get warm there too. 5. Drive to the village and tap Warmth 1%. You wake up at home, and the van stands at the gate.

#### `phone-day` (Developer, half a day)

Not a branch. This is the phone test that Phase 0 still owes. You play the published test place for 15 minutes on a cheap Android phone, your own or a borrowed one. The main chat writes down the pictures a second and the memory after 1, 5 and 15 minutes, once with each of Roblox's two light styles. A game can't change its style while it runs, so the main chat publishes the test place a second time with the other one. Then you press "Fill the world" on the panel until the game closes. 70% of that number is the limit for the whole game. What the game uses today comes off it, and the rest is what houses, sounds and people may weigh together. After this, 15 minutes on the phone once a week are enough. If there is no phone yet, everybody works on, and the models keep to the numbers in file 04.

- **The player can:** Nothing new. The model maker and the coders know what a cheap phone can take before farm, road and village get finished models.
- **Merged first:** `van-cold-start`, `clock-and-panel`, `farm-yard`, `mirja-shop`
- **Shared files:** none
- **How the developer tries it:** 1. Install Roblox on the phone, sign in and open Cold Start Staging. 2. Start the van, drive to the village, buy something and drive home. 3. Send the main chat a screenshot of the numbers on the panel, one for each light style. 4. Press "Fill the world" until the game closes, and tell the main chat the last number you saw. 5. Say which buttons your thumbs missed.

#### `kettu-models-2` (Model maker, two days)

The other parts of Phase 1: the driver's seat, the pistons, the oil pump, the oil pan, the camshaft, the head gasket and the cylinder head, and the engine block with its stand. The wheel and the battery are there since Phase 0. Every part sits on its named point and has as many bolt points as the data says, so it takes the place of its block by itself. Coder B puts them into the game in engine-stand.

- **The player can:** Hold real engine parts, and watch the engine grow piece by piece.
- **Merged first:** `van-model`
- **Owns:** `assets/models`
- **Shared files:** none
- **How the developer tries it:** 1. Look at the pictures and say yes, or what to change. 2. Say yes to the upload. 3. The main chat puts the parts into your window, on the stand and in the cabin. Press Play and walk round them. Nothing may float or stick through. 4. You build the engine with them once engine-stand is merged.

### Order 5

#### `halvors-notes` (Coder A, a day)

Halvor's notes 1 to 5, 10, 11 and 12 and a last one, on the house door, the barn wall and the job board. The next note comes as soon as its goal is done, and lies where you look next. Note 11 gets new words for Phase 1 and comes right after the letters, while you are still in the village: "The engine lacks an oil pump and a gasket. Mirja has both." So you buy them before you drive home. Notes 5 and 12 get one more line each, for the seat and the camshaft. A card on the screen names the goal and counts along, such as "Wheels 2 of 4" or "Pump and gasket 1 of 2", and its second line says where. One button shows the last note again. The goal belongs to the farm, so later a friend sees the same one. The first wheel comes with a short lesson in three steps. The panel can skip a goal that is not built yet.

- **The player can:** Play on without anyone telling you what to do.
- **Merged first:** `farm-yard`, `mirja-shop`, `kettu-on-blocks`, `warmth-stove`
- **Owns:** `Modules/Systems/Gameplay/StorySystem (new)`
- **Shared files:** none
- **How the developer tries it:** 1. The main chat connects your window. Press Play. In Studio every Play starts a new farm. 2. Read the note on the house door. 3. Do only what the notes say: stove, wheels, shop. 4. Stop at the first place where you don't know what to do, and tell the main chat.

#### `seat-and-battery` (Coder B, a day)

Boxes open now. A list shows what is inside, and one tap puts it in your hands. In MOTOR lie good pistons, the camshaft, the oil pan and the cylinder head. In SEATS lies the driver's seat. BODY stays nailed shut, with a word from Halvor on its lid. Work mode, the close view for bolts, gets two more places: the cabin and the engine bay. For the cabin it opens the left door, because the bolts hide behind it. The engine bay is open anyway, because the bonnet is missing. The driver's seat goes in with four bolts, and Mirja's battery with three. Once the battery is tight, the gauges and warning lamps glow. With the seat in, you can sit down in front of them.

- **The player can:** See the Kettu's dashboard light up in the dark barn.
- **Merged first:** `hands-cargo`, `mirja-shop`, `kettu-on-blocks`
- **Owns:** `Modules/Systems/Gameplay/PartSystem`, `Modules/Systems/Gameplay/ItemSystem`
- **Shared files:** none
- **How the developer tries it:** 1. The main chat connects your window. Press Play. 2. Take the driver's seat out of the box SEATS, fit it and tighten its four bolts. 3. Buy a battery, fit it in the engine bay and tighten its three bolts. The dashboard glows. 4. Tap Night on the panel, sit down in the Kettu and look at it. The work lamp must not drown the glow. 5. The whole evening leads up to this moment, so say if it feels like one.

#### `starter-job` (Coder C, a day)

The board at the shop gives you the starter job: six letters for six mailboxes in the village, on foot or by van. The rules are built first, without a Studio window. A mark stands over each box that still waits, so nobody needs a map. The last letter pays 80 D. The server checks that you stood at each box and that it took at least 90 seconds. After the first time the letters come back once every day in the game, so nobody gets stuck without money.

- **The player can:** Earn your first 80 D.
- **Merged first:** `grey-map`, `one-button`, `mirja-shop`
- **Owns:** `Modules/Systems/Gameplay/JobSystem (new)`
- **Shared files:** Yes, in the small pull request of order 5: Shared/Data/Jobs.luau says that the letters come back once every day in the game, and that each share is rounded down to whole daler. Coder C makes it at the end of order 4.
- **How the developer tries it:** 1. The main chat connects your window. Press Play. 2. Take the letters at the board beside the shop door. 3. Follow the marks to the six mailboxes, first on foot, then by van. 4. After the last one you have 80 D more. 5. It should take two to four minutes. Say if it was a nice walk or a chore.

### Order 6

#### `opening` (Coder A, two days)

The first minute as a stranger gets it. You open your eyes in the driver's seat of the van at the gate of your farm, in first person. Snow falls, and a radio line names the real temperature, also as text. Two big prompts say PULL CHOKE and HOLD TO START. You get this start until you have lit the stove once. After that you wake up in your bed at home. One new place on the server decides where a player appears, and nobody appears before their farm is ready. Whenever your figure dies, by Reset in Roblox's menu or by a fall out of the world, you appear at home again. A guest who comes while the van still waits at the gate sits down beside the driver.

- **The player can:** Start the game the way every new player will.
- **Merged first:** `van-on-the-road`, `clock-and-panel`, `farm-yard`, `warmth-stove`, `halvors-notes`
- **Owns:** `Modules/Systems/Core/ArrivalSystem (new)`, `Modules/Systems/Gameplay/VehicleSystem`, `Modules/Systems/Gameplay/EngineSystem`, `Modules/Systems/Gameplay/StorySystem`
- **Shared files:** Yes: default.project.json, so that Roblox no longer puts a player into the world by itself. It goes in together with this piece and not before it, because alone it would leave every player outside the world.
- **How the developer tries it:** 1. The main chat connects your window. Press Play. Touch nothing for three seconds. You sit in the van, snow falls and the radio line shows. 2. Follow the two prompts and drive to the house. 3. Take the time. The van should roll in under a minute. 4. Light the stove and tap "Leave and come back" on the panel. You wake up in your bed. 5. Press Esc and choose Reset. You are at home again. 6. Once at night, and once as a Galaxy A06.

#### `engine-stand` (Coder B, a day)

The engine on its stand takes parts as a car does: pistons, oil pump, oil pan, camshaft, head gasket and cylinder head, with 30 bolts in all. When you bring a part too early, its shape turns orange and a line says what goes on first. The gasket has no bolts and is done once it is fitted. The pump and the gasket come from Mirja, and the rest lies in the box MOTOR. Coder B also puts in the finished engine parts and the finished seat.

- **The player can:** Build the engine up to its cylinder head, the last goal of the first half hour.
- **Merged first:** `seat-and-battery`
- **Owns:** `Modules/Systems/Gameplay/PartSystem`, `Modules/Systems/Gameplay/FarmSystem`
- **Shared files:** none
- **How the developer tries it:** 1. The main chat connects your window. Press Play. Tap Barn on the panel. 2. Open the box MOTOR and bring the cylinder head to the stand. Its shape is orange, and a line says what is missing. 3. Build the engine in the right order. The panel gives you a pump and a gasket. 4. It should take five to six minutes. Say where it drags.

#### `hunger-food` (Coder C, a day)

The hunger bar, which lasts about 30 minutes, and food at Mirja's counter. The rules are built first, without a Studio window. Rye bread costs 12 D, a hot meat pie 18 D, a cinnamon bun 6 D and a cup of coffee 5 D. The last three move to the café once it opens. Below 40% you get cold a little faster, and below 20% you walk slower. When the bar is empty you faint as from the cold, and wake up at home with half of it back. When you come back another day, it stands at 60% or more. Food goes into a backpack with eight places, which is only a list and costs a phone nothing. One tap eats it in two seconds, also while you walk, and coffee warms you a little. A new player starts with one rye bread and 75% hunger. Thirst and tiredness wait for Phase 2.

- **The player can:** Buy a hot pie and eat it on the way home.
- **Merged first:** `one-button`, `mirja-shop`, `warmth-stove`
- **Owns:** `Modules/Systems/Gameplay/BackpackSystem (new)`, `Modules/Systems/Gameplay/SurvivalSystem`, `Modules/Systems/Gameplay/EconomySystem`, `Modules/Systems/Core/HudSystem`
- **Shared files:** none
- **How the developer tries it:** 1. The main chat connects your window. Press Play. 2. Tap Hunger 30% on the panel. The icon pulses. Tap Hunger 15%. You walk slower. 3. Buy a pie and a coffee. 4. Open the backpack and eat the pie. The bar goes up. 5. Drink the coffee outside. The warmth bar goes up a little. 6. Once as a Galaxy A06, while you walk.

#### `farm-models` (Model maker, two days)

The house with its three rooms, a lamp in each, the stove, the woodbox, the beds and the furniture, and the barn with its big door, its work lamp and the boxes MOTOR, BODY and SEATS. The gate belongs to them, and window boards with the FREE FARM sign for an empty farm. They have the same doors and named points as the blocks. They are made without snow, and the snow on the roofs is a model of its own, so that summer fits later. The numbers from phone-day say what they may weigh. Without a phone, the numbers in file 04 count. The shed and the woodshed wait for Phase 2, because nothing in Phase 1 uses them. Coder C puts the farm into the game in two-farms.

- **The player can:** Live on a farm that looks like a home.
- **Merged first:** `farm-yard`, `kettu-models-2`
- **Owns:** `assets/models`
- **Shared files:** none
- **How the developer tries it:** 1. Look at the pictures and say yes, or what to change. 2. Say yes to the upload. 3. The main chat puts the farm into your window. Press Play, and walk from the gate to the stove and on to the barn. 4. The gate and the doors are as wide as the grey ones, so the van and a wheel in your hands fit through. 5. You live there once two-farms is merged.

#### `find-testers` (Developer, half a day)

Not a branch. You ask 10 to 20 people to play in orders 10 and 12. Some should be people you don't know, at least five should have a cheap phone, and at least two pairs should be friends who play together. You also answer Roblox's questions about the game's content and do the age check for your account, because both can take days. The main chat first reads that month's rules for test places.

- **The player can:** Nothing. It makes sure that the testers are there when the game is.
- **Shared files:** none
- **How the developer tries it:** 1. Make a list with name, device and free evenings. 2. The main chat shows you the pages in the Creator Dashboard, and you fill them in. 3. It is done when ten people have said yes.

### Order 7

#### `walk-through` (Developer, half a day)

Not a branch. You play the whole first half hour once, alone, without the panel and with a clock beside you: van, stove, wheels, shop, letters, seat, battery, engine. The main chat writes down where you waited, searched or smiled, and in which minute the dashboard glows and the engine is done. Then it gives each coder their lines for order 8.

- **The player can:** For the first time the first 30 minutes can be played from start to end, rough but whole.
- **Merged first:** `opening`, `engine-stand`, `hunger-food`, `starter-job`
- **Shared files:** none
- **How the developer tries it:** 1. Open Cold Start Staging after the last merge is green, and press Play. 2. Play like a stranger, and don't explain anything to yourself. 3. Write one word with the time whenever you wait, search or laugh. 4. Answer one question at the end: would you play the next half hour?

#### `friends-see-you` (Coder A, a day)

What a second player sees and hears of your van: wheels that turn and steer, lights, smoke, and an engine that sounds as fast as it really turns. It is settled whose device moves the car when somebody sits down, gets out, leaves the game or turns a bolt on it. Only the engines near you run on your device, so a phone can keep up. The authority test could not try a crash between the cars of two players, so this piece does, at 50 km/h. If it looks bad, Coder A shows you the choices before anything is built on it.

- **The player can:** Watch and hear a friend drive past, and ride along.
- **Merged first:** `opening`
- **Owns:** `Modules/Systems/Gameplay/VehicleSystem`, `Modules/Systems/Gameplay/EngineSystem`
- **Shared files:** none (its message to the server, CarReport, is already in the list)
- **How the developer tries it:** A test with two players. The main chat closes the coder windows and starts it for you. 1. Drive past in one window and watch in the other. The wheels turn, the lights are on, and the sound fits the speed. 2. Get in on the other side and ride along. 3. On the old test ground, let two driven cars crash at 50 km/h. Neither flies away. 4. Close the driver's window while the van drives. It stops, and the other player can get out and drive.

#### `guided-bolting` (Coder B, a day)

Help where it is needed the first time: a card from Halvor for each new kind of part, and a small wrench over every place where work waits. If you say yes to it below, Loosen all works like Tighten all, once you have fitted that kind of part three times. When you shiver, a bolt takes 1.3 times as long. The buttons for changing tools go, because in Phase 1 you only own the wrench.

- **The player can:** Fit a part you have never seen without asking anybody.
- **Merged first:** `engine-stand`, `warmth-stove`
- **Owns:** `Modules/Systems/Gameplay/PartSystem`, `Modules/Systems/Gameplay/ItemSystem`
- **Shared files:** none
- **How the developer tries it:** 1. The main chat connects your window. Press Play. Go to the barn. 2. Fit three wheels and one engine part with only the cards to help you. 3. Take one wheel off again with Loosen all. 4. Tap Warmth 30% on the panel and turn a bolt. It is slower. 5. Say which card you did not read to the end.

#### `live-save` (Coder C, two days)

Real saves. The rules are built first, without a Studio window. In the published place every farm now goes through ProfileStore, the free save library that Phase 0 has built in and tested. It saves once a minute, when you leave and when a server closes. Money, Know-how, notes, backpack, logs and every part with every bolt come back. The van stands in the yard with its load. What you left away from the farm, or held in your hands, lies beside the barn door the next time. If a save can't load, you are asked to rejoin and never get an empty farm. If a save can't be written, a line on the screen says so. Live settings come with it. They are numbers that we can change while the game runs, and one switch that stops all writing if something ever goes wrong. In Studio a farm stays in memory, so no test can harm a real one.

- **The player can:** Stop, come back tomorrow and find the farm as you left it.
- **Merged first:** `opening`, `engine-stand`, `starter-job`, `hunger-food`
- **Owns:** `Modules/Systems/Core/SaveSystem`, `Modules/Systems/Core/LiveConfigSystem (new)`, `Modules/Systems/Core/ArrivalSystem`, `Modules/Systems/Core/HudSystem`, `Modules/Systems/Gameplay/FarmSystem`
- **Shared files:** Yes, in the small pull request of order 7: Shared/Types.luau gets its last changes before the first real save. Coder C makes it at the end of order 6.
- **How the developer tries it:** 1. The main chat connects your window. Press Play. Fit two wheels, leave one bolt half done, put a battery into the van and take a wheel in your hands. 2. Tap "Leave and come back" on the panel. All is as before, and the wheel lies beside the barn door. 3. Before the merge do the same in the trial place in the Roblox app. Close the game and join again. 4. Join with the same account on a second device while the first one still plays. The farm moves over, and nothing is lost. 5. The main chat shuts the server down while you play. Join again. The bolt is still half done, and your money is right.

### Order 8

#### `road-and-moose` (Coder A, a day)

First come Coder A's lines from the walk-through. Then the drive gets its look and its first surprise. There are snow banks and marker poles along the road, spruce forest, side roads closed by snow, and lit windows in the village. One slow moose crosses on your first drive to the shop. All of these are plain shapes for now. Driving into the moose stops the van like a wall and hurts nobody. The moose can be left out without touching anything else.

- **The player can:** Meet the moose, and find the village in the dark by its lights.
- **Merged first:** `walk-through`, `friends-see-you`
- **Owns:** `Modules/Systems/Gameplay/MapSystem`, `Modules/Systems/Gameplay/VehicleSystem`, `Modules/Systems/Gameplay/EngineSystem`, `Modules/Systems/Gameplay/StorySystem`
- **Shared files:** none
- **How the developer tries it:** 1. The main chat connects your window. Press Play. Tap "First drive" on the panel. You sit in the van at your gate. 2. Drive to the village. The moose crosses once. Brake for it, and on a second try don't. 3. Do it once at dusk. Lamps and windows lead you in. 4. Say where it is still empty, and whether your lines from the walk-through are gone.

#### `sounds` (Coder B, a day)

First come Coder B's lines from the walk-through. Then come the sounds that are still missing: steps in the snow, doors, the stove, wind outside and quiet inside, the shop's bell, Mirja's mumble, and a short tune when a goal is done. One place plays them all from one list, so a phone never plays too many at once. It only listens to what the other systems show, such as "stove lit" or "bought", so it changes nothing in their folders.

- **The player can:** Hear the cold outside, and the quiet when the door closes behind you.
- **Merged first:** `walk-through`, `guided-bolting`
- **Owns:** `Modules/Systems/Core/AudioSystem (new)`, `Modules/Systems/Core/UseSystem`, `Modules/Systems/Gameplay/PartSystem`, `Modules/Systems/Gameplay/ItemSystem`
- **Shared files:** none
- **How the developer tries it:** Use headphones, because no chat can hear. 1. The main chat connects your window. Press Play. 2. Walk from the yard into the house and light the stove. 3. Open the shop door and buy something. 4. Finish one goal. 5. Say which sound is wrong, too loud or missing.

#### `two-farms` (Coder C, two days)

First come Coder C's lines from the walk-through, as a small pull request of their own. Then farms 1 and 2 both work. The rules are built first, without a Studio window. Whoever joins gets the nearest free one, built from their save a little at a time, so the game doesn't stand still. A free farm stands dark and boarded up with a FREE FARM sign. When its owner leaves, a farm is saved at once and goes dark two minutes later. Every part, box and van belongs to one farm, which its id from phase-1-shared already says. A third player is a guest until crew-join. Coder C also puts the finished house and barn in.

- **The player can:** Live next to another player on the same server, on a farm that looks like a home.
- **Merged first:** `walk-through`, `live-save`
- **Owns:** `Modules/Systems/Gameplay/PlotSystem (new)`, `Modules/Systems/Core/ArrivalSystem`, `Modules/Systems/Core/LiveConfigSystem`, `Modules/Systems/Core/SaveSystem`, `Modules/Systems/Core/HudSystem`, `Modules/Systems/Gameplay/FarmSystem`, `Modules/Systems/Gameplay/HomeSystem`, `Modules/Systems/Gameplay/EconomySystem`, `Modules/Systems/Gameplay/SurvivalSystem`, `Modules/Systems/Gameplay/BackpackSystem`, `Modules/Systems/Gameplay/JobSystem`, `Modules/Systems/Gameplay/ClockSystem`
- **Shared files:** none
- **How the developer tries it:** A test with two players. The main chat closes the coder windows and starts it for you. 1. Each player gets a farm of their own. 2. Light the stove on one farm. The other one stays cold. 3. Close one window. After two minutes that farm is dark and boarded up. 4. Alone again, walk through the finished house and barn by day and by night. Every door opens, and the van passes the gate without touching it.

#### `road-models` (Model maker, a day)

What stands along the road: spruces, snow banks, marker poles, road signs and the moose, light enough to stand there by the hundred. They take the place of the plain shapes by name. They come before the village, because they decide how heavy the road is for a phone. Coder A puts them into the game in phone-pass.

- **The player can:** Drive through a real winter forest.
- **Merged first:** `grey-map`, `farm-models`
- **Owns:** `assets/models`
- **Shared files:** none
- **How the developer tries it:** 1. Look at the pictures and say yes, or what to change. 2. Say yes to the upload. 3. The main chat puts a piece of the road into your window. Press Play and walk along it, by day and at night. 4. You drive through the forest once phone-pass is merged.

### Order 9

#### `phone-pass` (Coder A, two days)

First the finished trees, snow banks and signs go in, because there are more of them than of anything else. Then the game has to run on a cheap phone, with 30 pictures a second in the village, in the barn and while driving. From pressing Play to the van's seat it may take no more than 20 seconds. And after 15 minutes its memory must still fit. The game picks one of three levels of effects by itself, far things get simpler, and the photos on the models are no bigger than they have to be. The driving screen gets its last look by thumb, and what your thumbs missed on phone-day comes first. If there is still no phone, this is merged after the check on the PC. The first testers then play on PCs and on their own phones, and only the end of Phase 1 waits for the phone.

- **The player can:** Play smoothly on a cheap phone, through a real winter forest.
- **Merged first:** `road-and-moose`, `two-farms`, `road-models`
- **Owns:** `Modules/Systems/Core/QualitySystem (new)`, `Modules/Systems/Gameplay/MapSystem`, `Modules/Systems/Gameplay/SeasonSystem`, `Modules/Systems/Gameplay/VehicleSystem`, `Modules/Systems/Gameplay/EngineSystem`
- **Shared files:** none
- **How the developer tries it:** 1. The main chat connects your window. Press Play. Drive to the village. The forest is finished, and nothing jerks. 2. Before the merge, open the trial place on the phone. Take the time from Play to the van's seat, and drive from the farm to the village and back. 3. The number on the panel stays around 30, also at night with snow. 4. Play for 15 minutes and send the main chat the memory. 5. Say if the phone gets hot or a pedal is out of reach.

#### `start-and-end` (Coder B, a day)

The two ends of the first half hour, and what we learn from it. The loading picture is the newspaper ad, and it stays until your farm is really ready, also when a save takes most of a minute. The thank you comes early enough for most players to see it. When the dashboard has glowed and you get out again, a card says thank you, says that the farm is saved, and asks two questions. The engine is the next goal for whoever plays on, and a short last note comes after the cylinder head. The game counts how far each player gets, in eleven steps: joined, van started, farm reached, stove lit, barn opened, wheels on, first drive to the village, first purchase, first job, battery fitted, cylinder head on. With them it notes the kind of device, the size of the crew, the season, money earned and spent, and why somebody fainted. It keeps nothing personal. The notes go over from Coder A to Coder B here.

- **The player can:** See the ad that started it all, and get a thank you at the best moment of the evening.
- **Merged first:** `opening`, `engine-stand`, `live-save`, `road-and-moose`
- **Owns:** `places/main/src/ReplicatedFirst (new)`, `Modules/Systems/Gameplay/StorySystem`, `Modules/Systems/Core/AnalyticsSystem (new)`
- **Shared files:** Yes, in the small pull request of order 9: default.project.json gets the folder ReplicatedFirst, and Shared/Remotes.luau, the list of messages between a device and the server, gets one for the two answers. Coder B makes it at the end of order 8.
- **How the developer tries it:** 1. The main chat connects your window. Press Play. Read the ad. It goes away by itself, and the van is there at once. 2. Tap "Dashboard glows" on the panel, get out of the Kettu, read the card and answer the two questions. 3. Tap "Last note" and read it. 4. The panel lists the eleven steps, and those you did are ticked.

#### `crew-join` (Coder C, two days)

Crews of up to four. The rules are built first, without a Studio window. Whoever joins a friend is asked "My farm or my friend's farm?" before a farm is given, and friends who join together land on one farm. When both farms are taken, a newcomer can join a crew or try another server. You can leave a crew again. Everyone in the crew may use the farm and its van, fit parts and tighten bolts. Only the owner may loosen bolts and take parts off, but whoever fitted a part can undo it for ten seconds. Strangers may come in to warm up, and nothing else. A friend who comes later appears beside the crew's van and reads a line of welcome and the crew's goal. Each of the four has a bed to wake up in. A small card shows each friend's name, warmth, distance and direction. Two signs, "Here" and "Help", work without chat. When the owner leaves, the others are offered the free farm or another server. A job done together pays half as much again for each helper, split equally.

- **The player can:** Build the same Kettu with your friends.
- **Merged first:** `two-farms`, `friends-see-you`
- **Owns:** `Modules/Systems/Gameplay/CrewSystem (new)`, `Modules/Systems/Gameplay/PlotSystem`, `Modules/Systems/Core/ArrivalSystem`, `Modules/Systems/Core/HudSystem`, `Modules/Systems/Gameplay/FarmSystem`, `Modules/Systems/Gameplay/JobSystem`
- **Shared files:** none, because the helper from phase-1-shared that answers "may this player do this?" already leaves a place for the crews. Until then it says yes to everyone.
- **How the developer tries it:** A test with two players. The main chat closes the coder windows and starts it for you. 1. Player 2 picks the farm of player 1 and appears beside the van. 2. Both turn bolts on the same wheel, then one drives and the other rides. Player 2 can't loosen a bolt. 3. Deliver the letters together. Both get paid. 4. Leave player 1 out in the cold. The card of player 2 shows it, and where to go. 5. Press "Help" in one window. The other one shows the sign. 6. Close player 1's window. After two minutes player 2 is offered the free farm. 7. In a second round, player 2 leaves the crew and can't open the boxes in the barn any more.

#### `village-models` (Model maker, two days)

The village from near: Mirja behind her counter, the shop inside and out with the food she sells, three kinds of houses, the church tower, street lamps, mailboxes and the job board. They have the same doors and named points as the grey shapes. They are made without snow, with snow caps of their own. Coder A puts the village into the game in fixes-road.

- **The player can:** Arrive in a village that looks like 1995, and meet Mirja.
- **Merged first:** `grey-map`, `road-models`
- **Owns:** `assets/models`
- **Shared files:** none
- **How the developer tries it:** 1. Look at the pictures and say yes, or what to change. 2. Say yes to the upload. 3. The main chat puts the village into your window. Press Play, walk into the shop and past all six mailboxes. 4. Say which house you would like to live in, and which one looks wrong. 5. You arrive there at dusk once fixes-road is merged.

### Order 10

#### `first-testers` (Developer, a day)

Not a branch. Two people who have never seen the game play it alone in the published test place while you watch and stay silent, one of them on an Android phone if you can. There are only two farms. So on these evenings you set the place to two players a server, and everyone gets a farm. The main chat shows you where. Then it goes back to eight, and you and three friends play the half hour as one crew. This PC can't run a test with four players, so that is the first time a full crew plays. The main chat sorts what went wrong by coder.

- **The player can:** The first people from outside have played it.
- **Merged first:** `find-testers`, `sounds`, `phone-pass`, `start-and-end`, `crew-join`
- **Shared files:** none
- **How the developer tries it:** 1. The main chat tells you how to let them in. 2. Don't help. Write down the minute when somebody gets stuck or stops. 3. Ask each one what the game is about, and what they wanted to do next. 4. On the evening with the crew, let one friend join ten minutes later than the others. 5. Give the list to the main chat.

### Order 11

#### `fixes-road` (Coder A, a day)

Coder A's lines from the first testers, the worst first: the first minute, driving, the cold start, the road and the speed on a phone. Each fault first gets a test that shows it, so it can't come back unseen. Nothing new comes in, except that the finished village takes the place of the grey one.

- **The player can:** Get through the places where the first testers got stuck, and arrive in the finished village.
- **Merged first:** `first-testers`
- **Owns:** `Modules/Systems/Gameplay/VehicleSystem`, `Modules/Systems/Gameplay/EngineSystem`, `Modules/Systems/Gameplay/MapSystem`, `Modules/Systems/Gameplay/SeasonSystem`, `Modules/Systems/Core/QualitySystem`
- **Shared files:** none
- **How the developer tries it:** 1. The pull request lists each line with the place where you can see it. 2. The main chat connects your window. Press Play and try the first three. 3. Play the first two minutes once from the start. 4. Drive into the village at dusk, walk into the shop and past the mailboxes. The numbers on the panel stay as they were.

#### `fixes-bolts` (Coder B, a day)

Coder B's lines from the first testers, the worst first: hands, boxes, bolts, buttons, notes, sounds, and the two ends of the half hour. Each fault first gets a test that shows it, so it can't come back unseen. Nothing new comes in.

- **The player can:** Fit all 12 parts without the trouble the first testers had.
- **Merged first:** `first-testers`
- **Owns:** `Modules/Systems/Gameplay/PartSystem`, `Modules/Systems/Gameplay/ItemSystem`, `Modules/Systems/Core/UseSystem`, `Modules/Systems/Core/AudioSystem`, `Modules/Systems/Gameplay/StorySystem`, `Modules/Systems/Core/AnalyticsSystem`, `places/main/src/ReplicatedFirst`
- **Shared files:** none
- **How the developer tries it:** 1. The pull request lists each line with the place where you can see it. 2. The main chat connects your window. Press Play and try the first three. 3. Then fit one wheel and one engine part as a Galaxy A06.

#### `fixes-farm` (Coder C, a day)

Coder C's lines from the first testers, the worst first: saves, farms, crews, warmth, hunger, money and the letters. A fault in a save always goes before everything else. Every change of what a save holds comes with a step that brings old saves along, so testers keep their farms. Each fault first gets a test that shows it, without a Studio window.

- **The player can:** Trust the farm: everything is there again, for you and for your crew.
- **Merged first:** `first-testers`
- **Owns:** `Modules/Systems/Core/SaveSystem`, `Modules/Systems/Core/LiveConfigSystem`, `Modules/Systems/Core/ArrivalSystem`, `Modules/Systems/Core/HudSystem`, `Modules/Systems/Gameplay/FarmSystem`, `Modules/Systems/Gameplay/PlotSystem`, `Modules/Systems/Gameplay/HomeSystem`, `Modules/Systems/Gameplay/CrewSystem`, `Modules/Systems/Gameplay/SurvivalSystem`, `Modules/Systems/Gameplay/EconomySystem`, `Modules/Systems/Gameplay/BackpackSystem`, `Modules/Systems/Gameplay/JobSystem`, `Modules/Systems/Gameplay/ClockSystem`, `Modules/Systems/Tooling/DevToolsSystem`
- **Shared files:** none
- **How the developer tries it:** 1. The pull request lists each line with the place where you can see it. 2. The main chat connects your window. Press Play and try the first three. 3. After the merge, join in the Roblox app with the farm you had before. Everything is there.

### Order 12

#### `testers` (Developer, two days)

Not a branch. The rest of your list plays, alone and in crews, on phones and PCs, until 10 to 20 people have tried it. People who play alone come two at a time, because there are two farms. With the main chat you look at the eleven steps: where do people stop? Fewer than one in five should leave in the first minute, and a visit should last 20 minutes or more. A fault that stops somebody is fixed the same day, and everything else goes on the list for Phase 2. The last evening has eight people in two crews on one server. The two owners join first, and their friends follow them. Phase 1 is done when four things are true. No farm was lost. The cheap phone shows 30 pictures a second. It takes less than 20 seconds from Play to the van's seat. And the phone's memory still fits after 15 minutes. Then you tag main as phase-1, which makes a saved point in Git that you can always go back to.

- **The player can:** 10 to 20 people from outside have played the first 30 minutes, which is what Phase 1 asks for.
- **Merged first:** `fixes-road`, `fixes-bolts`, `fixes-farm`, `village-models`
- **Shared files:** none
- **How the developer tries it:** 1. Let people in, two who play alone or one crew at a time. 2. After each evening, look at the steps and at the answers to the two questions. 3. On the last evening all eight leave and join again, the two owners first. Both farms are as they were. 4. Play 15 minutes on the cheap phone and write down the numbers. 5. The main chat shows you how to set the tag.

## Questions for you

The same questions stand in [Questions to decide](Questions%20to%20decide.md) as rows 43 to 50, and the ninth one is
about rows 36 to 42. That file holds your answers. Here is the reason behind each recommended one.

1. **Does the Kettu drive at the end of Phase 1?**

   Recommended: No. It stands on its own four wheels with a glowing dashboard, and its engine is built up to the cylinder head on the stand. You drive the van.

   Why: The 12 parts leave out the gearbox, the fuel tank, the starter, the carburettor and the steering wheel. If it has to drive, about three more pieces go in before the walk-through, and everything after order 6 moves back.

2. **Where do the pistons, the oil pump and the head gasket come from? In the plan the pistons in the barn are cracked, the gasket is blown and the pump is missing. Oskari sells new ones for 605 D together, but his garage is Phase 2.**

   Recommended: Good pistons lie in the box MOTOR, Mirja sells the pump (140 D) and the gasket (45 D) until Oskari opens, and the letters come back once every day in the game.

   Why: 300 D plus 80 D for the letters, minus the battery (120 D) and about 35 D of food, leaves 225 D. That pays for both parts with 40 D over, so the job pays for something you fit the same evening. With Oskari's garage instead, mirja-shop becomes two pieces. With no answer at all, only the camshaft fits on the stand.

3. **What stays out of Phase 1?**

   Recommended: On the map: farms 3 to 8, the shed, the woodshed, the sauna and the northern lights. For your body: thirst and tiredness. In the van: the scraper. (Sleep in a bed, your arms while you carry, bolt and drive, and frost on the windscreen stood here too. They are in Phase 1 since 27 December 2026.) On the screen: the paper map, and the settings page with bigger text and a tap instead of a hold. For money: the second starter job with firewood, buying firewood, and the extra 100 D for the first job of each real day. In the barn: the tags on broken parts, and Halvor's notebook with the list of all 55 parts. With friends: giving them food, the owner's switch that lets them take parts off, and three of the five signs, so only "Here" and "Help" come. If time runs short, the moose goes next.

   Why: A new player can finish the first 30 minutes without them. There is one road with signs, the mailboxes carry marks, and two farms are enough for two crews. Some testers will miss bigger text and a tap instead of a hold, so these two come first in Phase 2. The sauna at minute 25 becomes a warm stove and supper. Each thing you want back is one more piece. That is about a day for a coder and one more round for you.

4. **When do you get a cheap Android phone?**

   Recommended: Before order 4, bought or borrowed: a Moto G05, an Oppo A18 or another one with 2 to 4 GB of memory.

   Why: From order 6 on, the farm, the road and the village get finished models, and only a real phone shows what they may weigh. Without one the work goes on, but some models may have to be made twice. And Phase 1 can't end, because it ends with 30 pictures a second on such a phone.

5. **What happens to your farm when you press Stop in Studio?**

   Recommended: It is gone, always. In Studio every Play starts a new farm. Your real farm lives in the published test place in the Roblox app, from live-save in order 7 on.

   Why: No test can then harm a real save, and every test starts the same way. Until the first real save, the coders can also change what a farm holds without bringing old ones along. Coder C found that the save library writes to the open place as soon as Studio loads it, and advises the same. If you want to keep your farm earlier, live-save moves up, and the whole half hour can be played one order later.

6. **Who moves a car, the device of its driver or the server?**

   Recommended: The driver's device, as the authority test advises.

   Why: The wheel then answers at once on every network, the game sends half as much data, and the server still puts a cheating car back. With the server in charge the wheel comes up to a third of a second late on a slow network, and carrying parts needs new code. Two things are still open, a cheap phone and a crash between two players. phone-day and friends-see-you try them. With your yes, the code for the other way goes out at the start of van-body.

7. **What does a new player start with?**

   Recommended: Gears that change by themselves, also with keys and a gamepad, and a warmth bar that is about half full.

   Why: File 01 gives automatic gears only to touch, so with keys or a gamepad a stranger would have to shift by hand on ice. File 02 starts with a full bar, so nobody would feel the cold in the first minutes. Your answers of 22 December say that a gamepad starts with every help off, so a yes changes that line for the gears. Gears by hand stay in the small Setup list. Coder A needs the answer in order 2, and Coder C in order 4.

8. **May a friend ride in the back of the van?**

   Recommended: Yes, on a box in the cargo bay.

   Why: A crew has four people, and the van has three seats. If you say no, the fourth friend walks seven minutes to the village. In file 03 the policeman fines people who ride in the back. With your yes that rule changes, so nobody gets a fine for it in Phase 2.

9. **Rows 36 to 42 in Questions to decide.md still wait for you. Which of them does Phase 1 need?**

   Recommended: Two of them. Yes to Loosen all after three fits (row 36), and yes to one short buzz of the phone when the engine catches (row 42). For the other five take the advice that stands in the table.

   Why: guided-bolting builds Loosen all, and van-cold-start builds the buzz. The other rows change nothing that Phase 1 builds, so one yes to all of them clears the list.

## What can make it late

- Your queue. 41 pull requests wait until you have played and merged them, one at a time, with "Publish to staging" green in between and your Studio place closed. Six small ones for shared files come on top, and there you only press Merge. In six weeks that is about one a day. When three pieces wait for you, the coders help to finish those and start nothing new.
- The PC and the shared Claude limit. The PC holds your Studio window and two coder windows. A window goes to a piece for as long as it needs one, and not to a coder. So in every order Coder C's piece begins with rules and automatic tests, and gets a window when another coder is done with theirs. The main chat keeps the list. The tests with two players (friends-see-you, two-farms, crew-join) need all coder windows closed. At full power the 5-hour limit lasts about an hour and a half, and then every piece stops at once.
- Three moves of code that already works: van-cold-start, one-button and hands-cargo. Each can take two days instead of one, and everything behind it waits. They come early so that trouble shows early.
- The open ends of Phase 0. On 23 December authority-test (19), seat-exit (20) and season-test (12) are built, and they wait
  for your yes. 19 and 12 change the same three car files, so season-test takes the other two in first, and the order
  of the merges is 19, 20, 12. van-body and grey-map stand on season-test meanwhile. If one of the three changes, they have
  to follow. After the three merges you can tag main as phase-0, which is a saved point in Git.
- Real saves come in order 7. That stays cheap only if every piece keeps its things in its own drawer of the record from its first day, by farm, and can take one farm away again. The main chat checks this in every pull request, and taps "Leave and come back" on the panel from order 3 on.
- Two players meet late, in orders 7 to 9. So the main chat tries the pieces from order 3 on with two players whenever the coder windows are closed, above all hands, boxes and bolts. A crew of four can't be tried on this PC at all, so it comes together for the first time in order 10.
- The cheap phone. Nobody knows yet what the cars, the snow and the light cost on one. If phone-day comes late or brings bad numbers, phone-pass needs more time, and finished models may have to be made again.
- One model maker. Five of the six sets take about two days, and each one waits for your yes twice, for the pictures and for the upload. Only phone-pass waits for a set, because it has to weigh the finished road. If any other set is late, its coder goes ahead with blocks and puts it in with their next piece. The first testers will still see a grey village. Models that arrive while a Studio window is connected come in empty, as on 22 December. So the main chat disconnects first, then pulls, then connects again.
- The testers. Finding 10 to 20 people and answering Roblox's questions takes days that no coder can shorten, so find-testers starts in order 6. With only two farms, people who play alone come two at a time.
- The trial place. Nobody has tried yet to publish a branch there. If it doesn't work, real saves, streaming and the phone are tried after the merge, and a fault there costs one more pull request or a click on Revert.
