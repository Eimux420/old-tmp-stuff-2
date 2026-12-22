# After the four merges of 22 December 2026

From the main chat. The developer said yes to 9, 10, 13 and 15, and all four are on `main` (9617cc1)
and published to Cold Start Staging. Before that I played them joined together: 367 of 367 specs, the
van, the Kettu, a passenger, a phone screen and a gamepad.

## For everybody

- Take `main` into your branch before your next push. `save-test`, `profilestore` and `kettu-models-1`
  join cleanly. `season-test` and `authority-test` clash with it in `VehicleSharedService.luau`, and
  `authority-test` also in `VehicleServerService.luau`. Both sides have to stay.
- Specs run with more rights than a player's script. New client code has to be played once, and then
  read the client's log for "failed". That is how the van in 9 had green specs and could not start.
- Don't let models arrive in a window while Rojo is connected. The meshes come in empty without a
  message, and painted parts make Studio store a file in the developer's Roblox account. Disconnect,
  pull or edit, then connect again.
- At most two coder windows are open at once. Ask me for a slot, and tell me "window closed".
- The shared Claude limit is back at 22:40. When it runs out, everything stops where it is.

## Coder A

1. Take `main` into `authority-test` and solve the two files.
2. Then a small pull request of its own from `main`, `seat-exit`: a guard for getting out. Since 10,
   leaving a seat depends on `SeatPart` alone, and other developers report that `SeatPart` sometimes
   stays set after a player got out (Roblox developer forum, topic 3657125). Then the camera and the
   driving keys would stay on, and X would do nothing. Nobody has seen it in Cold Start. A reviewer
   tried this in `watchSeat.luau`, before the last `check()`, through eight orders of events with a
   stand-in humanoid, and each came out right:

   ```lua
   humanoid.Seated:Connect(function(isSeated: boolean)
   	if isSeated then
   		check()
   	elseif seat then
   		seat = nil
   		onChanged(nil)
   	end
   end)
   ```

   Read it with your own eyes before you take it. In 10 you moved away from `Seated` for a reason
   (the event came without a seat), and this must not bring that back. Add the spec: `SeatPart` stays,
   `Seated` fires false, and nil is told once. Then play getting out and in again a few times.

## Coder B

1. Take `main` into `season-test`. In `VehicleSharedService.luau` both branches add functions at the
   same place.
2. The outdated lines in the three specs are in `spec-lines-after-the-docs.md`. They can go into
   `season-test` or a small pull request of their own.
3. After the season test: the real parts in the bolt test. The model maker's six points for your code
   are in `kettu-models-handover.md`. This starts when 14 is on `main`.

## Coder C

1. `tet` is on `main` now. Put it into the save test's farm next to `te`, and take out the comment
   above the vehicle list in `PartValues.luau`, which still says that the save test names the key.
2. Then the board (11), then ProfileStore (16), as planned.

## Setup chat

1. A small pull request with what the reviewer of 15 found, after you checked it yourself:
   - Row 40 in `Questions to decide.md`: 124, 131 and 138 km/h are the speeds after 60 seconds, and the
     car still gets faster then. The reviewer ran the project's own driving code and got 127 km/h with
     85%, 134 with 93%, 141 with 20% more torque, and 130 km/h with 0 to 100 in about 18.5 seconds for
     88%. The same numbers stand in `docs/specs/chassis-test.md`, line 275. Correct them, and choose the
     recommended answer again.
   - File 04, line 524: the ColdStart row says Sink "No", and the code on `main` sinks its keys. Add one
     line for whoever joins the cold start and the driving in one car: the gas belongs to Driving only,
     and D-pad down is used twice (choke in, and putting the car on its wheels).
   - The developer decided on 22 December, in the model maker's chat, that the driver sits on the left.
     It belongs in `Questions to decide.md` and in file 01.
2. A second small pull request, `light-settings`. Each time Cold Start Staging opens, Studio shows a pop
   up, "Lighting Technology Migration": "Compatibility Lighting is sunset, so your experience was
   migrated from Compatibility Lighting to Voxel Lighting". The published file has no `Lighting` at all,
   so Roblox takes its oldest setting. Look up in Roblox's own documentation what a new game should set
   today, and choose what the plan needs: long shadows from a low sun (file 02), car lights with
   shadows for your own car (file 04, section on day and night), and a cheap Android phone that still
   runs well. Put it into the project file. Tell me when it is ready, and I look at it in the
   developer's window.

## Model maker

The guide's two additions, then 14 is ready. Nothing new gets made or uploaded before the developer
says yes to the list.
