# Season test: hand-over for the next coder

From Coder B, in the night to 23 December 2026. Branch `season-test`, pull request 12.

- `docs/specs/season-test.md` on the branch is complete: the answer, the pass list, how a turn works,
  all numbers, and the developer's steps. Read it first. This note has what the spec leaves out.
- `joining-12-and-19.md` says how 12 joins with 19.
- `season-test-scripts/` has the scripts I played with.

## What is open

1. **What pull request 12 says is missing**, before it can leave the draft:
   - A review of the code. The first helper read far too much and got stuck, and there was no time for
     the second. Give a new one only `SeasonSystem/SystemPackage`, the changes in `VehicleSystem`,
     `_SeasonTest/init.luau` and `SeasonReport.luau`. That is about 2,300 lines.
   - A car that drives on land at midnight jumps 3.3 studs when it is let go. The server saw all of it
     between 0.1 and 0.3 seconds after, with no speed left. My guess: the driver's device had the car
     further on than the server when it was anchored, and gets its own place through when it owns the
     car again. Then the cure is to give the car its place again in `LetGoOfCars`, or in `HoldCars`. Not
     tried. The cars from the lake don't jump, because the turn moves them. The whole run doesn't see
     it for the same reason.
2. **12 and 19 clash** in three files of the driving system, and in one point that no merge shows:
   `CarGuard` puts back a car that a turn moves. The five steps are in `joining-12-and-19.md`, and Coder A
   has read them. Whoever is merged second makes them and plays the whole run again. 12 and 20 join
   without a clash.
3. **Lines 1 to 5 with 2, 4 and 8 players.** Line 3 needs it. With two or more players in Studio the
   test does it by itself: in turns 3 and 4 it lets one player leave and brings a new one. More Studio
   windows were too much for the laptop. `bolt-test-studio-scripts/how-to-use.md` says how to start a
   test with two players by script (`ExecuteMultiplayerTestAsync`).
4. **The cheap phone:** lines 7 and 8, and lines 1, 2, 5 and 6 once more. Before that, streaming has to be
   switched on in `places/main/default.project.json`, in a small pull request of its own.
5. **Far models** (SLIM) of the forests and houses. Roblox bakes them only for a place that is saved
   online with Team Create.
6. **The plan files.** File 06, sections 12.2, 12.3 and 13.4, and file 04, sections 8.1 and 8.4. The spec
   lists what to change. 12.3 matters most, because its way to turn the ground crashes Roblox.
7. **Row 43 in `Questions to decide.md`:** may the snow get a real pattern? It waits for the developer.
8. **A report to Roblox about the crash**, if the developer wants one. The script for it is
   `season-test-scripts/crash-by-slot-material.luau`. It takes Studio down in a few seconds, so run it
   only in an empty window of your own.
9. The server moves the things of a season in one go, about 100 ms. The real lake has 8,500 sheets of ice
   and not 1,800, so the real game has to spread that work.

## Studio stores files when a material gets pictures

I did this by mistake, and nobody had said yes to it. The developer knows. I put Roblox's own snow
pictures into a `MaterialVariant` (`ColorMap`, `NormalMap`, `RoughnessMap`). For each new set of
pictures, Studio bakes a texture pack and stores it in the account that is signed in. It gives no
message, also not in an unsaved Baseplate, and it makes no difference whether the variant comes through
Rojo or a script. It is the same thing that the model maker met with `SurfaceAppearance`.

- Studio's log shows 8 tries of mine that Roblox refused ("Rate limit exceeded for TexturePack
  uploads"). A try that works leaves no line, so I don't know the exact number. My estimate is up to 3
  small files, all made from Roblox's own pictures. Nothing uses them.
- The pictures were in `season-test` from 3ca3b05 to a08296d. **Don't open those two commits, or one
  between them, in Studio.** From f8b8610 on they are gone. No spec can watch over it, because a game
  script may not read a variant's pictures.
- So a variant gets pictures only with the developer's yes. To see whether a window did it, search its
  log in `%LOCALAPPDATA%\Roblox\logs` for `TexturePack`.

A variant without pictures draws one plain colour, and that is what the snow does now.

## Things that a running game can't do

- Change what a terrain slot is made of. It can crash every device that draws terrain, and it took
  Studio 0.751 down four times. A slot keeps one base material all year, and a season changes its
  colour and its variant.
- Write `Terrain.Decoration` (the blades of grass) or `MaterialVariant.BaseMaterial`. Both throw an
  error in Play. The first one works in CI, because CI has more rights, so a green CI proves nothing
  here.
- Load a variant early with `ContentProvider:PreloadAsync`. A spare terrain slot that holds the variant
  does it.
- Stop a car by anchoring it alone. An anchored part keeps its speed and gets it back when it is let go,
  on the server and on the driver's device. Both have to set it to zero. This matters for tows, ferries
  and trailers too.

## How to play the test by script

The numbers are the names in `season-test-scripts/`. Each `.luau` file there goes into `execute_luau` of
the Roblox Studio tools as it is, with the side that its first line names.

1. Look at the list of Studio windows in a call of its own. Go on only when no window is in Play. I once
   sent the list and the start together, and my window played beside the developer's for 40 seconds.
2. Start a new Studio window, open a new Baseplate in it (place id 95206881), connect Rojo to your own
   port, and run `1-set-the-window` in Edit. Cold Start Staging has streaming off and no `Sky`, and the
   script sets both.
3. Start Play. Run `2-walk-to-the-board` on the server and `3-look-at-the-board` on the client, then
   press E with `user_keyboard_input`. After about 9 seconds you stand at the lake.
4. Press a button with `user_mouse_input` and its `instance_path`:
   `LocalPlayer.PlayerGui.SeasonTestScreen.TopLeft.Buttons.TurnYear`. The others are `DayNight`, `Weather`,
   `Run` and `Leave`. On a small screen press `SeasonTestScreen.TopLeft.Toggle` first. The list is
   `SeasonTestScreen.Results`, and its `Headline` opens and closes it.
5. `Run` starts the whole test. It takes about 6 minutes 20 seconds, and you must not touch the window.
   Run `wait-for-the-run.sh` in the background meanwhile. It prints the numbers of each turn and the
   five lines when the test is done. All lines of the test start with `[Season test]` in Studio's log.
   They have the player's name in them, so leave it out of notes and pull requests.
6. Stop Play and close the window without saving.

More of them:

- `4-read-the-light` before you go to the lake and after "Back to the start". Both answers have to be the
  same, or the season left something behind.
- `5-held-car-client` and `5-held-car-server` measure how far a car moves after a real turn has let go
  of it. Today it is 3.3 studs (point 1 above), and it should be close to 0.
- `map-plan/` draws the map as a picture without Studio, and tests whether each ride of the car lies on
  one kind of ground.
- `read-a-crash-dump.py` says in which thread and at which address Studio crashed. The dumps are in
  `%LOCALAPPDATA%\Roblox\logs\crashes`.

To see the full list without a run, write the results into the workspace's attribute `SeasonTestResults`
on the server, as JSON. `SeasonTest.Results` is its type.

## Good to know about Studio

- For a phone: `StudioDeviceSimulatorService:SetDeviceAsync("samsung_galaxy_a06")` in Edit, then Play. Its
  screen has room for 705 x 280 pixels of buttons, less than its 800 x 360 make you think. End with
  `StopSimulationAsync()` before you close the window.
- Studio draws only about 10 pictures a second while its window is in the background. For pictures, set
  `settings().Rendering.QualityLevel` to `Level21`, and back to `Level01` after.
- `get_console_output` returns far too much. Search the log file of your window for `[Season test]`.
  The name of the log has the start time in UTC.
- After a crash Studio offers a recovery file. Choose Ignore.
- CI runs all specs on each push to an open pull request, also a draft, in about 1.5 minutes. That is
  quicker than Studio.
