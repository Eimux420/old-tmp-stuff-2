# How to play pull requests 19 and 20 by script

For a coder chat with its own Studio window. The scripts go through the Studio MCP's `execute_luau`.
Their first line says whether they run on the Server or on the Client.

## Before Play

1. Open your own window with a new empty Baseplate (`open_place` with place id 95206881, Roblox's own
   template). Only one window on the PC plays at a time.
2. In your folder of the branch, run `bash tools/get-packages.sh` once, then `rojo serve
   places/main/default.project.json --port <your port>`.
3. **Only for way A of pull request 19**, put the patch into the module loader, from the folder's root:

   ```
   git apply --directory="roblox_packages/.pesde/crusherfire_module-loader@4.0.1/module-loader" docs/specs/authority-test-loader.patch
   ```

   Git ignores that folder, so a new PC, a new folder and each run of `get-packages.sh` start without
   the patch. Without it nothing loads in way A. Way B doesn't need it.
4. Copy `Measuring.luau` into `roblox_packages/` of the folder. Rojo brings it to
   `ReplicatedStorage.Packages.Measuring`. Git ignores it there. Take it out again at the end, before
   anybody connects the developer's window to that folder.
5. Connect Rojo. By script: the port field is
   `PluginGuiService["Rojo 7.7.1"]:FindFirstChild("NotConnectedPage", true).AddressEntry.Content.Port`,
   and its `Text` can be set. Then click **Connect** and **Accept** with `user_mouse_input` and the
   plugin window's id. Look with `capture_plugin_gui` where the buttons are: the picture is twice as
   big as the positions that a click takes, and the buttons move with the size of the window.
6. The way: `workspace.AuthorityMode = Enum.AuthorityMode.Server` in Edit is way A, `Automatic` is way
   B. Put it back to `Automatic` at the end.

`_G` stays between two calls during one Play, on each side by itself. `require` in the MCP has its own
copy of a module, not the game's.

## Pull request 19, way B (`CarGuard`)

First `server-setup.luau` on the Server. It waits for the car, sits the player in it, and makes `_G.car`,
`_G.M` (Measuring) and `_G.readHolds()`, which says each time the guard put the car back.

| Test | Scripts | What came out |
| --- | --- | --- |
| Cheat, 200 studs at 1,000 studs/s, 10 times | `cheat-ten-times-client`, then `cheat-ten-times` | Back after 0.28 s at the latest, at most 68 studs further |
| Moves 400 studs and gets out at once, 40 times | `jump-out-client`, then `jump-out-server` | 38 back, 2 stood 79 and 87 studs away |
| Lost connection of 1 to 2.9 s | `lost-connection-client`, then `_G.readHolds()` on the Server | None put back |
| Falls from 42 m, tilted | `falls` | 1 of 18 put back, it spun for 0.3 s |
| A hanging connection with a car on the rope | the post, then `rope-1-server`, `rope-2-client`, `rope-3-server` | None put back. The towed car can be driven when the tow car is gone |

- Before each test run `_G.M.sit(CFrame.new(230, 4.05, 300))` and then `_G.readHolds()` on the Server. The
  first puts the player at the wheel, and the second empties the list, so the next answer is about that
  test alone. To start with the rope, run `_G.M = require(game.ReplicatedStorage.Packages.Measuring)` on the
  Client first, because `server-setup` sets it on the Server only.
- The post for the rope: `_G.M.stand(Vector3.new(219, 8, 17))` on the Server, then
  `_G.M.press("A car on a rope")` on the Client. For the other cars stand at (219, 8, -11) and press
  `"14 other cars"`. A post answers only when the player is near.
- **Put the network back after each test**: `_G.M.network("Off")` on the Client. The six values belong
  to the whole PC and stay after Studio is closed. The other presets are `"Floor"`, `"Wifi"`, `"4G"` and
  `"3G"`.
- The server can't move a driven car with `PivotTo`: the guard puts it back. `_G.M.sit` gets the player
  out first and waits.
- What both ways have in numbers (`feel`, `jumps`, `crashes`, `tow`, `profile`, `load`) is in
  `Measuring.luau`, with a comment for each.
- Way A: a key has to be down for 0.15 s, or the server never hears it. `_BoltTest` doesn't start there.

`CarBumper.luau` and `limit-and-box-not-committed.patch` are a try against thrown cars that isn't in the
branch. `loader-original` is the module loader without the patch.

## Pull request 20 (`seat-exit`)

The main chat ran `seat-exit-client`, `seat-exit-server` and `seat-exit-real-keys-client` on 23 December
2026, with 19 and 20 joined. All came out as written here, and `wrong` was 0 in 12,252 frames.
`Measuring.luau` isn't needed.

1. Run `seat-exit-client` on the Client, then `seat-exit-server` on the Server. It takes about a minute.
2. Read the result on the Client. The first line of `seat-exit-client` says how.
3. What should come out:
   - Each `after X` line: Sit false, keys false, camera Custom, about 4.7 studs from a front seat and 5.4 from a rear one, and the
     car moved 0.00 studs aside and up.
   - `fault 1` to `3`: keys false. `same seat after fault`: keys true, and X works.
   - `wrong` 0, or only the one frame in which the player gets out.
   - `player moved as Sit turns false` 1 to 3 is no test of the branch. It does what commit `1774642`
     would have done. The car moved 6.32 studs aside and 0.62 up there, three times out of three, so the
     comment in `watchSeat.luau` is right and stays.
4. `seat-exit-real-keys-client` presses E and X like a player. With `e9f3629` it was 5 of 5 in and
   out without delay and with 4G, at most 0.26 s after X. With 19 and 20 joined it was 5 of 5 again, at
   most 0.12 s after X.
5. `seat-exit-phone-count-client` counts what a Galaxy A06 draws, for the page of the driving test. Run
   `StopSimulationAsync()` in Edit afterwards. Use a folder at commit `5089de7`, without 19 in it. With 19
   `CarGuard` puts the car back from the first place, and the count is of the wrong view.
