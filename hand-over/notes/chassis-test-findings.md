# Findings from chassis-test (Coder A), 22 December 2026

- **Space does not throw the driver out**: an InputContext with Sink on, that binds Space to its own
  action, is enough. Tested in Play with jumping still allowed. Roblox's own contexts go up to
  priority 300 (character 150, vehicle 200), so the plan's 1000 is enough. Not tested: the A / Cross
  button and the touch jump button. I also turn the Jumping state off and set
  GuiService.TouchControlsEnabled to false while driving.
- **Anchoring a part clears its network owner.** Call SetNetworkOwner again after unanchoring, or the
  nearest player gets it.
- **Terrain stands 2 studs above the top of the block that fills it**, and Ice terrain is bumpy (up
  to 0.55 studs). Use a flat part for ice.
- **Taps in the device simulator** land 47 pixels too far left on a Galaxy A06 (user_mouse_input),
  because of the notch. Add that to x.
- **Whatever is see-through vanishes behind the Glass material**, such as the text on a sign. Use
  SmoothPlastic with Transparency for a window you look through.
- **The chat window** covers the top left of a PC screen, from (8, 12) to (483, 224), and takes the
  clicks there. `StarterGui:SetCore("ChatActive", false)` closes it. I close it while driving. Found
  by Coder B.
- **`screen_capture` leaves out** billboards that are always on top, and Roblox's own menus. They
  are there all the same. **`execute_luau` puts the camera type back** when the call ends, so a
  script that sits down or gets out has to start with `task.delay`.
- **The developer's Studio panels can make the game's view narrow** (644 by 504 in my window). Look
  at your screen in the simulated device `vga` too: 639 by 479, with mouse and keyboard.
- **`Player:Kick()` in a test** leaves a dialog open in Studio, and with one open the Controller
  Emulator takes no clicks. Do it last.
- **Walking on a phone**: the camera turns with you there. Someone who holds the stick to the right
  runs in circles. So the steps for the developer have to say it like this: drag on the sky until you
  see the thing, then drag the stick upwards. A finger that moves to the right turns the view to the
  right, by about 1 degree for each pixel on the Galaxy A06.
- **The simulated phone stays on after you stop Play.** Run
  `game:GetService("StudioDeviceSimulatorService"):StopSimulationAsync()` in Edit when you are done.
- **The driving test was pull request 6**, and it is merged.
- **A test with two players ("Clients and Servers") opens three more Studio windows**, 2.4 to 2.8 GB
  each, about 8 GB together. On 22 December at 08:24 it ran beside two coder windows, and only 1.0 GB
  of commit was left on the whole PC. So close every other coder window first. Before you open your
  own window, look for a window called "Server - Roblox Studio".

## Gamepad, keys and the emulator (noon)

Commit `5ba91cd` on `chassis-test`. The joined copy needs it, because R2 can be dead there. It has all
four points of `for-coder-a.md`. The last commit of pull request 6 is `8d19f29`, see the end.

- **R2 clicks like a mouse.** Roblox's own walking scripts call
  `ContextActionService:BindActivate(Gamepad1, ButtonR2)`. The right trigger then clicks whatever lies
  under the pointer. An open panel there takes the press, and no InputAction hears it, whatever its
  priority. My car got no gas while the Setup list was open. Cure: `UnbindActivate` with the same two
  values while the action is on, and `BindActivate` again after. L2 has no such click. To see who takes
  an input, look at the second argument of `UserInputService.InputChanged`.
- **The older walking scripts take the left stick and A for themselves**, through
  ContextActionService, which comes before every InputContext (tried up to priority 3000). A place
  runs them when `StarterPlayer.PlayerModule` is missing in Play, and Cold Start Staging does. Then a
  gamepad can't steer the car, and R2's click comes back each time the player goes from keys to
  gamepad. W, A, S, D and touch are fine there. A new Baseplate runs the newer ones. The cure is one
  line in
  `places/main/default.project.json`: `"PlayerScriptsUseInputActionSystem": "Enabled"`. Rojo builds it,
  but no script and no sync can set it in an open place.
- **Keys that stay down.** A key that comes up after the window lost the focus never reaches an
  InputAction, and neither does a button of a gamepad that goes away. The car drove on by itself.
  Setting `InputContext.Enabled` to false and back to true lets go of everything.
- **Triggers work on Direction1D actions**, half pulls too, which file 04, section 10.2 left open. The
  first tenth of the way does nothing: 0.21 gives 0.13, 0.63 gives 0.59, 0.90 gives 0.89.
- **Select (View, Create) belongs to Roblox.** It picks a button on the screen, the left stick moves
  the pick and A presses it. So a gamepad reaches a panel without any code, and no action of ours can
  use that button.
- **The Controller Emulator**: open it only after Play has started, and close it before Stop. Opened in
  Edit it leaves a dead gamepad behind, the emulator becomes number 2, and InputContexts don't hear
  that one. `UserInputService:GetConnectedGamepads()` shows it.
- It can also be a PS4, PS5 or Xbox controller, and `GetStringForKeyCode` then gives the right names
  (`ButtonCross`). Click the list at the top left with `user_mouse_input`, and look with
  `capture_plugin_gui` before you pick: the list changes its order. It stays for the next Play, so set
  it back to Generic Gamepad. The bars above a trigger press it part of the way.
- While Roblox's own menu is open (`U`), `VirtualInput:SendKey` throws an error, and `user_keyboard_input`
  still works. I found no key that closes that menu again.
- **AutomaticSize** kept the old size of a TextLabel after its text changed. I work the size out myself.
- **A player who joins late in a test**: `StudioTestService:AddPlayers(1)` on the server, and
  `LeaveTest()` on a client that should leave. My scripts for it are in `chassis-test-studio-scripts`.
- **The developer has a PlayStation 5 controller**, paired with this PC by Bluetooth.

## Where I stopped, 22 December 2026 at 13:02 (the developer turned the PC off)

**Old. Points 1 to 4 under "Left to do" are done.** Pull requests 6, 8 and 10 are merged, and the cause of
point 1 is under "Solved" below. Only point 5, the ride with two players, is still open.

**Saved and pushed**

- Pull request 6, `chassis-test`, last commit `8d19f29`: the car no longer hops when somebody gets
  out. 166 of 166 specs in Studio, and the five checks are clean. Nobody has played it joined with the
  other two tests yet. I did not look at CI on this commit.
- `place-settings`, commit `76aa817`: walking scripts, chat and materials in
  `places/main/default.project.json`, with `docs/specs/place-settings.md`. The five checks are clean.
  **It has no pull request yet.**

**The hop.** `SeatedBody.luau` makes a NoCollisionConstraint between each hull and each part of the
body when somebody sits down. The server takes them away once the body is outside both hulls for 0.5 to
1 second. The player's own device drops them at once, so the car is solid there straight away.

| Who gets out | Without the fix | With the fix |
| --- | --- | --- |
| Driver, nobody left at the wheel | 0.45 to 0.62 studs, once 2.71 with a tilt of 22 degrees | 0.00, four times |
| Passenger, nobody at the wheel | 0.39 and 0.40 studs | 0.00, six times, all three seats, X and jump |
| Passenger (a dummy that stays inside for 0.5 s), a player at the wheel, car stands | 1.98 studs, tilt 24 degrees | 0.00 |
| The same at 31 km/h | no run that counts | 0.00 |

**Seen once, cause unknown.** After a run without the fix that threw the car 10 studs up and 85 degrees
over, the player sat in the driver's seat, but the driving was off on their device: `Driving` and
`Seated` disabled, normal camera, and the car glided on with its last force. So the runs after it in
that series don't count. A second series with a log of the seat events kept the driving on all the
time. I don't know whether a car that rolls over for another reason can do the same. To try: throw the
car over with a driver in it, and look whether `ReplicatedStorage.Driving.Enabled` stays true.

**Left to do**

1. Look into that one, on `chassis-test` while pull request 6 is open.
2. Pull request 6's text: it still says 161 specs and doesn't name the hop. Its source is
   `chassis-test-pull-request-text.md` in this folder.
3. Open the settings pull request. Its steps for the developer: close Cold Start Staging without
   saving, merge, wait until "Publish to staging" is green, open the place again.
4. Start the sync servers again, they stop with the PC. Mine: `rojo serve
   places/main/default.project.json --port 34874` in `cold-start-chassis-test`.
5. The ride with two players still waits for a free PC.

## Solved: the driving that stayed off (22 December 2026, evening)

It was not the thrown car. 20 throws onto both sides, the roof and the nose left the driving on.

Roblox's `Humanoid.Seated` can come a frame before the seat itself on the player's device. It then
says `Seated(true, nil)`, and it doesn't come again. It happens when a lot comes into the world in the
same moment, such as the body of a player who joins: 21 of 24 sits with four new bodies in that frame.
`Humanoid.SeatPart` and `Seat.Occupant` change only when the seat is there, so go by one of those. The
Kettu now uses `SeatPart` (`watchSeat.luau`, branch `thrown-car`). The van uses `Occupant` already.

