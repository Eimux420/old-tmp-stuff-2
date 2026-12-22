# For Coder A, from the main chat

Written on 22 December 2026 at 12:26. This is everything from my three messages that wait at your
door. When they arrive later, there is nothing new in them.

Pull request 6 is the last thing the merge waits for. I have asked the developer for the merge, and
they have not answered yet. When the list below is in, answer with the commit id in one line and push
nothing more to `chassis-test`. I then join it with the other two and play it.

## For your last push to pull request 6

1. **Grip helper.** I asked the developer: "Which feels better in a turn on snow: Grip helper on or
   off?" The answer at 12:17 was "On is better". So keys start with the Grip helper on, as you
   advised. The question was about driving with keys, so gamepads stay as file 01, section 12.7 has
   them. Studio shows no Play in the developer's window before that answer, so it can still change
   once they drive. Keep it one constant. Bring along:
   - file 01, section 12.7: the table's default for PC keys, apart from gamepad
   - `docs/specs/chassis-test.md`: "Which assists should be on" and "On the screen"
   - `docs/game-design/Questions to decide.md`: a row in the table "Decided before", with
     22 December 2026. The summer plan (pull request 4) uses rows 14 to 35 and edits the same file,
     so check with `git merge-tree` that your row and that branch don't clash
   - the pull request's text, where it still asks the developer to decide

2. **Gear keys.** I pressed E three times fast at the driver's door. The first press sat me down, the
   other two shifted up, and the car stood at 0 km/h in third gear with "Q: gear down". Please ignore
   the gear keys for the first half second in the seat, or until E has come up once.

3. **Passenger.** In a "Ride along" seat nothing on the screen says how to get out. X does nothing
   there, only Space works. A small "Get out [X]" is enough. If you think this belongs to Phase 1,
   write it in the spec instead. Since d20cc27 a passenger can't switch the view with V either,
   because the bolt test sleeps in every seat. That can wait for Phase 1.

4. **The camera, and what else the Kettu remembers.** Nobody has seen this one happen. Coder B and a
   reader found it by reading the joined code.
   - What I did: three fast presses of E with the Kettu beside the bolt car. Only the seat prompt got
     the key, and the camera was right after the ride. So keys can't do it.
   - What is left: a tap or a click on the bolt test's marker "Work on ..." within about 0.2 seconds
     after the seat prompt, before the server has seated the player. It takes longer on a slow phone
     connection.
   - What would happen: Work mode has already set the camera to Scriptable, the field of view to its
     own, and `GuiService.TouchControlsEnabled` to false (`_ClearView.luau`, line 59). The Kettu
     remembers those three as the player's own and puts them back after the ride. Then the camera
     stands still, and a phone player has no thumbstick and can't walk. No line of the game turns the
     thumbstick on again, except when somebody gets out of the van.
   - Where: `DrivingCamera.luau`, `_FoundType` (188 and 243) and the field of view (189 and 244), and
     `VehicleClientService.luau`, `HadTouchControls` (148 and 129).
   - The fix: put back fixed values, `Enum.CameraType.Custom`, the normal field of view and `true`.
     The van does that already (`Seating.luau`, line 123).
   - How to try it in your own window, without the bolt test: in Play on the client, set the camera to
     Scriptable, the field of view to 40 and `TouchControlsEnabled` to false, and sit down right after
     that. Drive a few metres and get out. You want Custom, the normal field of view and true.
     `execute_luau` sets the camera type back when its call ends, so set it inside `task.delay` and
     sit down in the same script.

## Your question about Cold Start Staging

The answer is no. In Play there at 12:18, on the client, `game.StarterPlayer:FindFirstChild("PlayerModule")`
is nil. `PlayerScripts.PlayerModule.ControlModule` has the older Gamepad, Keyboard, TouchThumbstick
and VehicleController modules, and `moveForwardAction`, `moveLeftAction` and `jumpAction` are bound
through ContextActionService at 2000. You read it right. So yes, please make the small pull request
for `places/main/default.project.json`, on a branch of its own from `main`, after your last push to
pull request 6.

One more old setting showed up in the same Play: `TextChatService.ChatVersion` is `LegacyChatService`,
and `ChatScript` with `ChatMain` runs. The project file sets neither. Please put the chat into the
same pull request, and check in Roblox's docs what the older chat still does on live servers. See also
if a place that Rojo builds needs `Use2022Materials` to look like the Baseplates you three tested in.
Leave StreamingEnabled and the lighting alone, they belong to Phase 1. Say in one line per setting what
a player notices.

## The two player test

It has to wait. It needs about 8 GB, and the PC has about 6 GB free with three Studio windows open.
I write to you when the PC is free.

## New at 12:45: the car hops each time somebody gets out

I joined 5ba91cd with the other two and played it. Your four points work: three fast presses of E leave
it in first gear, the Grip helper starts on, a passenger gets out with X, and a spoiled camera, field of
view and thumbstick are all back to normal after the ride. With the Grip helper on, the same bend on
packed snow at 43 km/h gave a slide of 12 degrees, and 118 degrees and a spin with it off.

One new thing. It is older than your last pushes: `standBeside.luau` has been the same since 07:05.

- **What a player sees.** The Kettu stands still on dry asphalt, the player gets out, and the car
  hops. Measured on the server, from the moment `SeatPart` goes to nil:
  - driver with X, four times: 0.50, 0.43, 0.44 studs up, and once 2.26 studs with a tilt of 21 degrees
  - passengers with X or Space, nine times: 0.35 to 0.51 studs up, and once 2.08 studs with a tilt of
    26 degrees (Space from the back right seat)
- **Why.** `standBeside` moves the figure on the player's own device. On the server the figure still
  stands at the seat for 0.18 to 0.25 seconds, without its weld, and by then the server owns the car.
  `HullLow` and `HullTop` push against it, and the car goes up. A slow connection makes that time
  longer.
- **Proof.** I put a `NoCollisionConstraint` between both hulls and every part of the figure on the
  server, and got out six more times with X: 0.00 studs, no tilt, no spin, every time.
- **What I suggest.** In `VehicleServerService.luau`, next to `setLight` and `setHeavy`: make the
  constraints when somebody sits down, also for a part that comes later (`Added` does that for the
  weight already). Take them away once the figure is outside both hulls, and not after a fixed time,
  because on a slow connection it can still be inside then. You know this code better, so take another
  way if it is simpler, for example a collision group for people in a seat.
- **How to measure.** On the server, a `Heartbeat` that notes when `SeatPart` goes to nil and then keeps
  the highest `PrimaryPart.Position.Y` for 1.4 seconds. Press E and X with 1.3 and 1.7 seconds between
  them, a few times in a row. Don't teleport the figure from one side of the car to the other: the
  server slides it through the car on the way, and that kick tipped the car on its side for me.
- **Where it goes.** On `chassis-test` as a commit of its own, as long as pull request 6 is open. The
  developer has not answered about the merge yet. If I tell you that 6 is merged, put it on a new
  branch from `main` instead. It goes before the settings pull request.
