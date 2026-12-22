# Bolt test: hand-over from Coder B, 22 December 2026

Branch `bolt-test`, pull request https://github.com/Eimux420/cold-start/pull/7
Rojo server: port 34875, left running. Words for the main chat: "connect the bolts".
The scripts I played it with are in `bolt-test-studio-scripts`, with a page on how to use them.

## Sitting in a car (commit `d20cc27`)

This takes the place of `bolt-test-sleeps-in-a-seat.patch`: in the joined copy, take my four files
from `PartClientService` whole (`init`, `_Hud`, `_HudState`, `_Inputs`). The rule is the same as in
the patch. What is different:

- The check for the seat is in `bodyOfPlayer`, so a press asks it too. With the patch, a second E up
  to 0.1 seconds after sitting down still picked up a wheel or opened Work mode in the seat.
- When Work mode closes because the player got seated, the prompts stay off. With the patch they came
  on for the whole drive, because closing Work mode went through "OnFoot".
- The mode is called "Away" and is also for a dead player. The whole screen of the test is switched
  off then, not only its View button.

I checked it with `SeatCheck` in `bolt-test-studio-scripts`, outside Studio: the old file gets 9
things wrong, the patch 4 and this one none. The main chat has played it in the joined game since,
with quick presses of E at the driver's door beside the bolt car.

Somebody who uses a seat and presses "Work on" before the server seats them (about 0.2 seconds) sits
down with Work mode's camera on. The Kettu used to remember that camera and put it back after the
drive. Since `5ba91cd` it puts back fixed values, so the camera follows the player again. The real
game should still let the server ask what a player is doing before it seats them.

## What the next pieces can use

- `Shared/Sim/Bolting.luau` turns bolts: pure, no Roblox parts, the same code on both sides. A
  part's bolts are one digit from 0 to 8 each, as in the save (`b`). `score` is the bolt score.
- `PartServerService:AddCar(carUid, model, builtIn)` takes any car model whose PrimaryPart has one
  attachment for each slot id. `builtIn` lists the slots that count as filled from the start.
- `PartServerService:AddPart(record, model)` takes any part model. Its PrimaryPart needs an
  attachment `Mount` that goes on the slot, and `Bolt1`, `Bolt2` and so on that look out of each
  bolt's head, as many as `Parts.luau` gives that part. The model may have an attribute `Hold`
  (CFrame) for how it sits in the hands.
- Every part has the tag `CarPart` and the attributes `Uid`, `PartType`, `At` (`world`,
  `hands:<user id>` or `car:<car>:<slot>`), `Bolts`, and `Turn1`, `Turn2` for whose hands are on a
  bolt. A player has `Tool`, `CrewNumber` and `Fits_<part type>`.
- `PickUp`, `Drop`, `FitPart`, `RemovePart` and `Bolt` have their one handler in
  `PartServerService`. Somebody who needs another item in the hands has to add it there.
- Work mode on the client is `PartClientService/_WorkMode` with `_WorkCamera` and `_BoltRing`.
  `_ClearView` hides the character, Roblox's thumbstick and the chat, and puts them back.

## Testing in Studio

- Real input from a script in Play, on the client: `UserInputService:CreateVirtualInput()`, then
  `ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets`. Positions are then the same as
  `AbsolutePosition`. It has `SendTouch`, `SendKey`, `SendMousePosition` and `SendMouseButton`.
- It refuses the keys One and Tab ("permanently bound to a CoreGUI core action"). The tool
  `user_keyboard_input` can press them. It has no mouse wheel either: `user_mouse_input` has.
- An error inside `task.spawn` shows only in the output, so a press that never arrived looks like a
  bug in the game. Use `pcall` and read the text. "hits CoreGUI" means that Roblox's own screen
  lies over that place, for example the chat or the backpack.
- `execute_luau` puts the camera type back when the call ends. A script that opens Work mode, sits
  down or gets out has to start with `task.delay(0.5, ...)`, and a second call reads the result.
- Two players without a second person: from Edit, in `task.spawn`,
  `game:GetService("StudioTestService"):ExecuteMultiplayerTestAsync(2, "anything")`. Scripts in the
  place see the text with `StudioTestService:GetTestArgs()` and end it with `EndTest(result)`. It
  opens three windows for about a minute, about 8 GB together, and closes them by itself. Close every
  other coder window first.
- A gamepad without a gamepad: Studio's Controller Emulator. Open it with the tool `open_plugin`
  (data_model `Standalone`, plugin_type `Feature`, plugin_id `ControlsEmulator`, item_id `Toggle`,
  open `true`). While it is open the keyboard is the gamepad, also for keys from `VirtualInput`:
  9 = A, 0 = B, 8 = X, 7 = Y, P = RT, E = LT, O = RB, R = LB, F = left stick press, H = right stick
  press, W A S D = left stick, I J K L = right stick, 1 2 3 4 = D-pad up, left, down, right, Q =
  Select. U opens Roblox's own menu. Normal keys do nothing meanwhile, and it stays on after Stop, so
  close it (open `false`) before you test keys.
- While something on the screen is chosen with a gamepad (`GuiService.SelectedObject`), Roblox keeps
  the right stick's press and D-pad left, right and down for itself. Not even an input context with a
  high priority hears them. The left stick's press still works.
- Set `GuiService.SelectedObject` only once that thing is on the screen: visible, and its `ScreenGui`
  switched on. Roblox turns it down otherwise and writes "Setting GuiService.SelectedObject to
  invalid GuiObject" in the log. When the chosen thing is hidden later, Roblox goes to the nearest
  one that shows by itself.
- A finger that slides onto a button also sends that button `InputBegan`. The input's
  `UserInputState` is `Change` then, and `Begin` for a real press.
- In first person the mouse is locked in the middle of the screen, so nothing on the screen can be
  clicked while walking. Every button there needs a key.
- Studio's own questions (recovery file, save) are windows that the Studio tools can see:
  `list_plugin_guis` lists them, `capture_plugin_gui` shows them, and `user_mouse_input` with that
  `plugin_gui_id` clicks in them without the developer's mouse. I answered "Ignore" that way. The save
  question came up white, because my window was behind others. One of its buttons saves to Roblox, so
  I did not guess. I stopped my own Studio by its process id. That leaves a file
  `Template_95206881_AutoRecovery_<number>.rbxl` in `%LOCALAPPDATA%\Roblox\RobloxStudio\AutoSaves`,
  which Studio offers at its next start. I checked that it was from my place and removed it. The file
  from 14 December there is the developer's.

## Good to know

- A loose part has to belong to the server from the start (`SetNetworkOwner(nil)`), or its first
  drop hangs in the air for seconds. A part put down without any speed can stay asleep in the air.
- `Net` lets 10 messages a second through for one remote. A lost "stop" would leave something
  running, so the server ends a turn by itself as well.
- Two messages don't always take the same time. A rule like "the next thing cuts the one before it
  short" breaks when the second one comes a tenth of a second too soon. Let the first one run to its
  end and start the next one after it.
- What I could not try: two real players with the last version of the code (it needs about 8 GB), a
  real gamepad, sound, the buzz, and less motion.

## Where I stopped, 22 December 2026 at 13:05

- Pull request 7 is at `d20cc27`. Everything is pushed and my folder is clean. The five checks are
  clean, and GitHub ran all 183 specs with no failures. My Studio window is closed.
- Not done: the two player test with the newest code. At 13:04 the developer's own window was in Play,
  and the notes of Coders A and C said that the PC goes off, so I opened nothing. It needs about 8 GB
  free beside my own window, every other coder window closed and nobody playing. `TwoServer`,
  `TwoClient` and `TestHelp` in `bolt-test-studio-scripts` are ready for it.
- Not started: the points for Coder B in `after-the-merges.md`.
- After a restart of the PC, my sync server has to start again: `rojo serve
  places/main/default.project.json --port 34875` in `cold-start-bolt-test`.
- The pull request's text is in `bolt-test-pull-request` here. Its steps come from the spec. Change
  `body.md`, then run this in `cold-start-bolt-test`, with that folder's full path in place of
  `<folder>`: `python "<folder>/build.py" "<folder>" 039c6374c718f2006a46524726059d4ca7a13d6e`, and
  `gh pr edit 7 --body-file "<folder>/final.md"`. The long number is the commit with the pictures.
