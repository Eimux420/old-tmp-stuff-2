# Cold start test: hand-over from Coder C, 22 December 2026

Pull request: https://github.com/Eimux420/cold-start/pull/5 (branch `cold-start-test`).
Rojo server: port 34876, left running. Words for the main chat: "connect the engine".

## The view after getting out (commit `1608ee5`)

This takes the place of `van-puts-back-the-view.patch`: in the joined copy, take my `Seating.luau`
whole. The two rides the main chat played should end the same. What is different:

- The camera also comes nearer again. On foot from behind at 8, V in the van (13), then X: back at 8.
  With the patch it stayed at 13.
- Without the bolt test, a player who walked up in first person by mouse wheel gets that back too.
- In the van's outside view the wheel keeps the limits the player had on foot, so 8 to 16 after the
  bolt test's view from behind.
- Sitting down again within 0.2 seconds of getting out can't leave the nearest zoom stuck.

I replayed 14 rides with a lune script that follows Roblox's own camera rules. The old file got 10
wrong, the patch 6 and this one none. It has not been played in Studio yet. Worth a look there: first
person, V, X, then the mouse wheel; from behind, V, X.

## Another window in front (commit `49d2d3a`)

The van lets go of Start and the gas when the window loses the focus, a gamepad goes away or Roblox's
menu opens. The first two are what Coder A measured. The third is from Roblox's own thumbstick and
camera scripts, which let go there too.

- `letGo` in `_EngineScreenSetup/init.luau` turns the InputContext off and on, and ends what the mouse
  or a thumb holds through `Drag.letGo()`. Off and on alone doesn't reach a binding that a script
  fires. Without `Drag.letGo()`, moving the mouse after coming back would start the starter again.
- With Start set to "tap once", the starter stops too.
- Checked with a lune script on the real files: 12 plays, the old code got 7 wrong, this one none. Not
  played in Studio yet. Worth a look beside F: the mouse held on START while the window changes, then
  come back and only move the mouse.
- Not looked at: F held, `/` for the chat, then F up. I don't know whether that release arrives.

## For the try in Cold Start Staging

I played it on the morning of 22 December in a Baseplate set like a place Rojo builds: deferred
events, streaming off, no light or sky of its own. Keys, mouse, touch and gamepad all work there.

I compared the settings of a built file with a recovery file of my own Baseplate, both read with
lune. A script can't change these, so look at them in Cold Start Staging:

- `Workspace.PlayerScriptsUseInputActionSystem`: Enabled in a new Baseplate, Default in a built place.
  Roblox's docs say Default follows its rollout, and don't say where that stands. Quick check in
  Play: does `StarterPlayer.PlayerModule` exist? If it doesn't, the older walking scripts run. Then
  try A on a gamepad in the van, because those scripts may take that button first.
- `TextChatService.ChatVersion`: TextChatService in a new Baseplate, not set in a built place.
- `MaterialService.Use2022Materials`: on in a new Baseplate, not set in a built place. The snow, the
  metal and the wood can look different.

A line in `default.project.json` could set the first one, so that every place acts the same. That
file is shared, so I left it alone.

## What the next pieces can use

- `Shared/Sim/ColdStart.luau` ends with the catch, the choke rules after it and the stall.
  `EngineRevs` in `EngineSystem/SystemPackage` is only a stand-in for the revs, until
  `Shared/Sim/EngineSim.luau` is there.
- `EngineServerService:Add(model, seat, state, setup)` gives any model an engine. Its state is on
  the model as attributes (`Phase`, `Running`, `Rpm`, `Choke`, `Throttle`, `Charge` and so on).
- Net takes one handler per remote, and `CarControl` has its handler in `EngineServerService`.
  `EngineServerService:RegisterControl(name, control)` adds a control to it.
- All three tests now close the chat window while the player drives or works, each with its own few
  lines: `VehicleClientService`, `_ClearView` and `Seating`. One shared module could hold that later.

## Testing in Studio

- `UserInputService:CreateVirtualInput()` sends touches, clicks and keys from a script on the
  client. Set `virtual.ScreenInsets = gui.ScreenInsets` first. Then `AbsolutePosition` fits, notch
  included.
- Looking around with the mouse: hold the right button and send `SendMouseDelta`. `moveTo` of
  `user_mouse_input` doesn't turn the view.
- `workspace.StreamingEnabled` can be switched from a script in Edit, although the docs say it isn't
  scriptable. `IsPropertyModified("StreamingEnabled")` says false for both values, so it proves
  nothing.
- Gamepad without a gamepad: pick a phone in the device bar, start Play and click the "Virtual
  controller" icon at the right end of that bar. `user_mouse_input` presses its buttons with the
  plugin_gui_id `rplg_sabuiltin_ControlsEmulator.rbxm_ControlsEmulator`. A stick press (R3) needs a
  quick click: a longer one counts as moving the stick.
- A / Cross doesn't throw the driver out while an InputContext with Sink binds it. I also turn the
  Humanoid's Jumping state off.
- Typing in the chat fires no InputAction. I typed F, C, V, W and X there and the van stood still.
- `picture-of-my-studio.ps1` in this folder takes a picture of every window of one process, also
  when it lies behind others: `-ProcessId <id> -Folder "<absolute folder>"`. The 3D view comes out
  black on a simulated phone or laptop screen. Use `screen_capture` for that.
- Studio's start page has no "New" button any more. It is "New Experience" at the top left.

## Good to know

- Roblox's camera and walking scripts are plain files in Studio's folder:
  `%LOCALAPPDATA%\Roblox\Versions\version-...\ExtraContent\scripts\PlayerScripts`. They answer many
  questions without opening Studio.
- Roblox's camera clamps its distance between `CameraMinZoomDistance` and `CameraMaxZoomDistance`
  each time one of them changes. Both on one number for a moment puts the camera exactly there. A
  limit never passes the other one: Roblox stops it there without an error, so mind the order.
- The server's answer to a control takes 0.15 to 0.4 seconds in Studio. A slider that shows the
  server's value jumps back for that long when you let go. Keep showing the player's own value until
  the answer is there.

## Not tried

Two players at once, a real phone, and how it sounds: nobody has listened yet.
