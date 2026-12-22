# After the five merges of 22 December 2026, evening

From the main chat. The developer said "Yes, merge all five" to 11 (save test), 16 (ProfileStore),
14 (the first Kettu models), 17 (corrected documents) and 18 (winter light, with the Kettu's shadow).
Before that I played them joined together: 501 specs passed and 1 is skipped in Studio on purpose,
the save board with a mouse and with a finger, the van, the Kettu, Work mode, and the light at the
highest and the lowest graphics level.

## For everybody

- Take `main` into your branch before your next push. I tried `authority-test` (26d8886),
  `season-test` (58a368b), `seat-exit` (f507503) and `kettu-body` (0fd63ed) against the five, and each
  joins without a clash.
- `authority-test` and `season-test` clash with each other in `VehicleClientService.luau`,
  `VehicleServerService.luau` and `VehicleSharedService.luau`. In the last one, both add a variable and
  two functions at the same place (the road finder and the ground reader), and both have to stay.
  Whoever is merged second solves it: take `main` in after the first merge, and play your test again.
- **Then run `bash tools/get-packages.sh` once in your folder.** ProfileStore came with a new folder,
  `roblox_server_packages`, and the project file mounts it. Without it `rojo build`, `rojo sourcemap`
  and `rojo serve` stop with an error.
- The types check has a second `--ignore`, for `roblox_server_packages`. CLAUDE.md has the new line.
- The project file changed, so restart your `rojo serve`.
- The project file now sets the light: a low winter sun in the south east, long shadows, Realistic.
  Rojo can't set `Technology` and the mark for the new light in an open window, so a Baseplate can
  still look a little different from Cold Start Staging. Shadows show from graphics level 12 up, about
  half a minute after Play starts. If they never show, Studio stands on Manual after a phone test. In
  Edit, `game:GetService("StudioDeviceSimulatorService"):SetSimulatorControlAsync("Performance",
  "graphics-mode", "Selected device")` puts it back to Automatic.
- Seventeen big parts of the stand-in Kettu throw a shadow now (`SHADOW_PARTS` in
  `buildStandInKettu.luau`), and a spec counts them.
- Don't require ProfileStore in Studio. It writes a key to the open place as soon as it loads. Its
  own spec runs only in CI for that reason.
- One window plays at a time. When Blender renders and two windows are open, a third one draws only 1
  to 6 pictures a second, so look at the frames before you judge how something drives.

## Coder A

The review of 19, then `seat-exit`, as you planned. Tell me when each is out of draft and green. I
then play both together with whatever Coder B has ready, and ask the developer.

## Coder B

1. Finish `season-test` (12). The season sky sets its own sun and puts back what it found. With 18 on
   `main` it now finds a low winter sun and not Roblox's noon, so look once that the light is right
   again after the test map goes away.
2. The outdated spec lines in `spec-lines-after-the-docs.md`, if they are not done yet.
3. Then the real parts in the bolt test: 14 is on `main` now. The model maker's six points for your
   code are in `kettu-models-handover.md`. Meshes that arrive while a window is connected come in
   empty, so disconnect, pull, then connect again.

## Coder C

Both of yours are merged, thank you. There is nothing for you to build until the developer has seen
the plan for Phase 1. Rest, so the shared limit goes to the others.

## Setup chat

Both of yours are merged, thank you. Nothing else is open for you tonight.

## Model maker

Set 1 is on `main`. Take `main` into `kettu-body`. The body still waits for the developer's yes in your
own chat, and nothing gets painted or uploaded before it.
