# Season test

Phase 0 (`docs/game-design/05_ai_team_workflow.md`, section 8). Branch `season-test`. A piece of
Frostvik, 2,400 x 2,400 studs, that one button turns from winter to summer and back. What counts as
a pass stands in `docs/game-design/06_summer.md`, section 13.

![The farm at the lake in winter, in summer and in a white night](season-test-seasons.jpg)

## The question

**Can a server with 8 players turn the year without anyone losing the picture, a car or a warm
body?** On the laptop yes, with one player and 7 robots. Six turns in a row were clean. More real
players and a cheap phone are still open.

The pass list after six turns in a row, on the developer's laptop in the night to 23 December 2026,
with one player and 7 robots:

| # | Passes when | Result |
|---|---|---|
| 1 | Everybody sees the new season when the fade ends | Green. All 6 checks were right |
| 2 | Everybody who was on the lake is safe on the shore | Green. All 72 checks were right |
| 3 | Somebody who joins during or after a turn sees the right season | Not tried yet. It needs a test with 2 players |
| 4 | The wheels feel the right ground | Green. All 82 checks were right |
| 5 | Nothing of the other season is left, and there are no red errors | Green. All 12 checks were right |
| 6 | You say "that is summer" and "that is winter" | Yours to say |
| 7 | The picture never hangs for more than 1 second, and is back at 30 fps within 10 seconds | Still needs a real phone. On the laptop: 0.17 s at most, and 30 fps again after 3.6 s at most |
| 8 | After turn 6 at most 5% more memory than after turn 2 | Still needs a real phone. On the laptop: 1.8% more |

Robots have no screen, so line 1 counts one player so far. Lines 1 to 5 run again with 2, 4 and then
8 players when a PC has room for the extra Studio windows.

## What it is

- **The board** "SEASON TEST" stands near the old start. The board "TEST GROUNDS" in the village takes
  you there. Go to it and press E, or tap the button. The first time it builds the map, which takes a
  few seconds, and then you stand on the shore.
- **The map** lies 2,400 studs west of the start. From there you only see its edge on the horizon.
  The west half is Lake Valkea with 1,800 sheets of ice, a ramp, a jetty and a rowboat. The east
  half has 1,500 studs of loop road, 600 of farm lane, 300 of Bog Track, a village street with 12
  houses, a farm yard with two cars, fields, a bog, a gravel track and 2,683 trees.
- **Winter has** ice, snowbanks, snow caps, bare birches, a low sun and blue nights with stars.
  **Summer has** water, green fields, leaves, straw bales, reeds and white nights. The grandstand
  moves from the shore to the gravel track and back.
- **The buttons** at the top left turn the year, switch between day and night, let it snow or rain,
  run the whole test, and take you back to the start. On a phone one button opens them, and a
  touch on the headline opens the list. Only one of the two is open at a time. While you sit in a
  car on a phone both are gone, because the driving buttons need the room. On a PC the buttons
  stand lower then, below the speed box.
- **The whole test** ("Start season test") takes about 7 minutes for six turns. Before each one it
  puts three people on the lake: in winter far out on the ice, on the ice and in a car, in summer
  far out in the water, in the water and in the rowboat. After each turn a car rolls over every kind
  of ground. The list at the top right shows lines 1 to 5 in green and red.
- **Robots** fill up the 8 places. They walk, swim and ride like a player, and the turn treats them
  like one.

Houses, trees, the grandstand and the rowboat are stand-ins made of plain parts.

## How the turn works

| Time | What happens |
|---|---|
| Midnight, less 10 s | The server picks a spot on the shore for everybody on the lake, and asks Roblox to load it on their device |
| Midnight | Every screen goes dark within 1 s. The server stops every car and holds it |
| +1 s | People from the lake stand on the shore, and cars from the lake stand in the farm yard. The land changes, and the first weather of the new season is there |
| +2 s | Each device looks whether its ground, ice, trees and sky are right, and whether it has ground under its feet. Then its picture comes back within 1 s |
| +3 s | The server lets go of the cars, and they stand still |

The button gives you 3 seconds before midnight, so it skips the first row.

- **The season is one attribute of the workspace**, and so are the turn, midnight, the weather, the
  hour and the mud. The server writes them. A player who joins later reads the same answers.
- **The land turns by its slots.** Each of the 12 kinds of ground in `GroundCatalog` has a terrain
  slot of its own. The terrain is painted once, and a turn gives the 12 slots another colour and
  another pattern. That takes the server about 0.1 ms.
- **Things of one season** carry a tag. Ice, snowbanks, straw and reeds leave the world. The forests
  stand on the map twice, in 62 pieces each. The copy that is not needed moves 30,000 studs away
  with the snow caps, because Roblox makes far models only of things that stay in the world.
- **What wheels feel** comes from the ground, the season and the mud. The ray's material can't tell
  two slots apart, so the wheel reads the slot's number 3 studs under the place that its ray hit.
- **A device's picture waits until everything is right**, and at most 5 s.
- **The season has its own sky**, the same in every place, and puts back what it found when you
  leave the map. I compared every light setting before and after, in a place with a sky and in one
  without.

The code is `Modules/Systems/Gameplay/SeasonSystem`. `SystemPackage` holds what the game needs, and
`Implementation` holds this test. Take `_SeasonTest` and `_SeasonTestSetup` out and the rest still
works.

## What I found out

### A terrain slot keeps its material all year

`Terrain:SetMaterialSlot` gives a slot a base material, a variant and a colour. File 06, section
12.3 changes the base material at each turn, for example from Glacier to Asphalt. **That can crash
Roblox.** Studio 0.751 went down four times while I tried it, each time at the same place in its own
code:

| What changed on 12 slots | Crash |
|---|---|
| The colour, in every frame for 5 s | No |
| The colour and the variant, in every frame, while new ground was painted | No |
| The base material, 6 times with 2.5 s between | No |
| The base material, 16 times with 0.5 s between, while new ground was painted | No |
| The base material, in every frame | Yes |
| The base material once, and right after it a lot of new ground | Yes, within about a second |
| The first turn of this test in Play, with new base materials | Yes |
| Empty slots got their first material and a variant with pictures, in Play | Yes, after 4 s |

So each ground keeps one base material, and winter and summer differ in colour and variant only. The
slots get their material when the server starts, before anybody is there. The code refuses a slot
that is made of something else. Since then I have played 16 turns in Play without a crash.

The base material also decides how high the ground stands. Asphalt, Grass, Ground, LeafyGrass, Mud,
Sand and Snow are smooth. Concrete, Brick and WoodPlanks stand in blocks of 4 studs, and Rock,
Slate, Cobblestone and Ice are rough by up to 1 stud. So the factory road is made of Asphalt too.

### Pictures for the snow store files in your account

Roblox's own patterns can't be snow on a slot that is made of Grass. A `MaterialVariant` can: with
Roblox's own snow pictures it looks like real snow. But for each new set of pictures Studio stores a
small file, a texture pack, in the account that is signed in. It does that without a message, also
in a new, unsaved place.

I found this out by doing it, on the evening of 22 December, and nobody had said yes to it. Roblox
refused 8 of the tries, and a try that works leaves no trace in Studio's log. My estimate is up to 3
small files in your account, all made from Roblox's own pictures. Nothing uses them.

The snow is now a variant without pictures, which draws one plain colour and stores nothing. Whether
it gets a real pattern is row 51 of `docs/game-design/Questions to decide.md`.

### A car that is held keeps its speed

A turn stops every car by anchoring it. In the first whole run the test's car rolled away after each
of the six turns and didn't come home. Roblox keeps the speed of an anchored part and gives it back
when the part is let go. I measured it in Play with a car at 13 studs a second:

| Who clears the speed | How far the car rolled after it was let go |
|---|---|
| Nobody, and the server owns the car | 5.7 studs |
| Nobody, and a player drives it | 12 to 25 studs |
| The server, and a player drives it | It still rolled, because the driver's device keeps a speed of its own |
| The driver's device while the car is held, and the server as it lets go | 0.004 studs, in 5 of 5 tries |

The place needs the same care. The driver's device drives on until it hears of the hold, so it has the
car up to 3.3 studs further on than the server. Once the car was let go, it jumped there. Setting the
car to its own place first, `car:PivotTo(car:GetPivot())`, sends the device to the server's place. In a
real turn the car then moved 0.02 studs.

So both of them clear it now. Every later system that holds a car, such as a tow or a ferry, needs
the same two lines. They are in `VehicleServerService` and `VehicleClientService`.

### The other answers

| Question (file 06, section 13.6) | Answer |
|---|---|
| Does `SetMaterialSlot` on one device change only that device? | Yes, and the next change on the server overwrites it. So the server paints the slots, once for everybody |
| Does somebody who joins later need it again? | No. The server paints them when it starts, and a player who joins after that has all 12 |
| What does a ray return after a slot has changed? | The base material, as before. Half a second after a new base material it still returned the old one |
| Does Studio let a new player join after one has left? | Waits for the test with 2 players |
| Do blades of grass show on a slot made of Grass? | Yes, and in winter they stand there in white. No game script may switch them off (`Terrain.Decoration`), so they are off all year |
| Can the sun stay low from 23:00 to 03:00, without a moon or stars? | Yes. `SeasonLook.getClockAndLatitude` works out both numbers for any place of the sun. Roblox draws its stars by day too, so the season's sky has them on winter nights only. In the direction of +Z the sun never stands lower than 23.5 degrees, so the low winter sun stands in the south east |
| Do SLIM models stay light after `PivotTo`? | Not tried. Roblox bakes them only for a place that is saved online with Team Create |
| How long do 1,800 sheets of ice take? | 11 to 24 ms out of the world and 4 to 6 ms back in, as one folder |
| How much memory do both seasons' textures need on the phone? | Still needs a real phone |

- A game script can't load a variant ahead of time. `ContentProvider:PreloadAsync` doesn't take
  variants, and a new one with pictures shows after about a second. One that a spare slot holds
  shows at once. Roblox's own patterns show at once anyway, so this test needs no spare slots.
- Terrain stands 2 studs higher than the last full cell.
- Water reaches exactly to the top of its cells.
- Two `Vector2` with the same numbers are two keys in a table, and two `Vector3` are one.

## What I picked, and why

| Choice | Why |
|---|---|
| The server paints the slots, not each device | A device's own change is lost with the server's next one |
| The map is built by a script, when the first player asks for it | The other tests start as quickly as before. For far models it has to be saved in the place instead |
| One turn follows the last after about 70 seconds, and not after two and a half minutes | Nothing has to load ahead, because all patterns are Roblox's own |
| The button is on every tester's screen, not in a server window | A server window has no buttons. In Studio everybody is a tester, and online only the owner of the game |
| The muddy part of the farm lane has a slot of its own | The mud can lie there without the rest of the lane |
| The car rolls over each ground at 18 studs a second, for one second | Long enough for every wheel to feel it, and six turns stay short |
| Robots are plain people without a face or hair | They stand in for bodies that walk and swim, and cost little |
| "Winter comes to Frostvik" shows as the picture comes back | So you know that the dark screen was the turn |
| On the map the mouse is free also when you look through your own eyes | Otherwise nobody could click the buttons. Hold the right mouse button to look around |

## Numbers

The run from 00:09 to 00:15 on 23 December, in Studio. Streaming was off and the place had no sky,
as in Cold Start Staging. "People and cars", "Things" and "Ground" are the server's work at
midnight.

| Turn | To | People and cars | Things | Ground | Longest hang | 30 fps again after | Memory |
|---|---|---|---|---|---|---|---|
| 1 | Summer | 1.17 ms | 107.7 ms | 0.08 ms | 0.12 s | 3.56 s | 5,555 MB |
| 2 | Winter | 0.45 ms | 90.1 ms | 0.09 ms | 0.16 s | 0 s | 5,603 MB |
| 3 | Summer | 0.50 ms | 100.1 ms | 0.07 ms | 0.10 s | 0 s | 5,610 MB |
| 4 | Winter | 0.33 ms | 102.5 ms | 0.09 ms | 0.17 s | 1.78 s | 5,609 MB |
| 5 | Summer | 0.46 ms | 101.4 ms | 0.07 ms | 0.14 s | 0 s | 5,597 MB |
| 6 | Winter | 0.50 ms | 90.5 ms | 0.09 ms | 0.14 s | 0 s | 5,704 MB |

- The picture never came late. The device was ready in all six turns before the dark second was
  over.
- The things take the server about 100 ms in one go, while the screens are dark. The real lake has
  8,500 sheets of ice and not 1,800, so the real game has to spread this work over some seconds.
- The run before it, with streaming on, had nearly the same numbers: 95 to 134 ms for the things,
  0.25 s for the longest hang, and 1.1% more memory after turn 6. Only line 4 was red there, because
  the held car rolled away.
- The map takes 1.2 to 1.5 s to build. It has 9,908 parts, and 2,683 trees for each season.
- Studio draws only about 10 pictures a second while its window is in the background. A turn that
  was below 30 fps before the fade doesn't count for the 30 fps in the list. Here that was turn 4.

## Still open

- The yard has 4 places for cars from the lake. A fifth car stays on the ice, with a warning in the
  log. The real map needs more places.
- A test with a slow connection, for the players who need longer to stand up out of a car.
- Lines 1 to 5 with 2, 4 and 8 players, and with them line 3. File 06, section 13.4 also wants the
  free memory of the PC for each.
- Everything about a cheap phone: lines 7 and 8, and lines 1, 2, 5 and 6 once more.
- Far models of the forests, the houses and their snow caps. They need the test place online.
- Streaming is off in Cold Start Staging. Before the phone test it has to be switched on there, with
  a small pull request of its own. The test runs with it and without it.
- Textures as big as in the real game. The map has only Roblox's own.
- Roblox doesn't know about the crash yet. A short script that shows it is with the notes of this
  test (`season-test-scripts/crash-by-slot-material.luau`).

## Joined with the pull requests 19 and 20

The guard of 19 puts a driven car back when it jumps, and a turn of the year moves cars. So the guard
looks away while the server holds a car, and starts again at the car's new place. Line 4 of the whole
test shows it, because the server moves the driven car before each of its 11 rides.

A review by a fresh helper found these too, and they are done: an error in a turn left every car held
for good. With all places on the shore taken, somebody could stay on the lake. A slow device could
take its car along to the shore. A car on a tow rope was moved without the other one, so now its rope
comes off. A towed car rolled away after the hold, and a car that came during a hold wasn't held.

## Chosen while the developer slept

- A car that the turn moves off the lake loses its tow rope. The other car can stand far away.
- When the shore has no free place left, two people share one.

## What should change in the plan files

- File 06, section 12.3: the server paints the slots, a slot keeps its base material, and the table
  needs one material for each ground (`GroundCatalog` has them). The blades of grass can't come and
  go.
- File 06, section 12.2: nothing to load ahead, unless the ground gets variants with pictures.
- File 06, section 13.4: a run takes 7 minutes, and the button is on the player's screen.
- File 04, section 8.1: `ModelStreamingBehavior` doesn't exist in Studio 0.751.
- File 04, section 8.4: where +Z is south, the winter sun can't stand low in the south.

## Trying it in Studio

1. Open your place Cold Start Staging in Studio.
2. Write "connect the seasons" to the main chat, and wait until it says ready.
3. Press Play (F5).
4. You start in the village. Turn right to the blue board "TEST GROUNDS" and press E there. Then look
   around for the blue board "SEASON TEST". Go there and press E. After a few seconds you stand at the
   lake.
5. Click "Turn to summer" at the top left and watch. After 3 seconds the screen goes dark, and then
   it is summer. Hold the right mouse button to look around.
6. Walk to the jetty and get into the rowboat with E. Then click "Turn to winter". You stand on the
   shore again, and the lake is frozen.
7. Try "Show the night" in both seasons, and "Let it snow".
8. Get into an orange car in the farm yard and drive over the ice.
9. Get out, click "Start season test" and touch nothing for 7 minutes. At the end lines 1, 2, 4 and
   5 are green, and line 3 is orange because you are alone.
10. Tell us: is that summer, and is that winter?
11. Press Stop. If Studio asks you to save, choose Don't save.
