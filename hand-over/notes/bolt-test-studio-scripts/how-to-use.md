# Scripts that play the bolt test

They were ModuleScripts and Scripts in the Workspace of my own test place, under the same names. None
of them is in the pull request.

- `RunSpecs` (ModuleScript), in Edit: `return require(workspace.RunSpecs:Clone())(nil)` runs all
  specs and gives one line. `("PartSystem")` in place of `(nil)` runs only the files with that word
  in their path.
- `TestHelp` (ModuleScript), in Play on the client: `Help.go("bench1")` stands you at a spot,
  `Help.items()` lists every part, and `Help.measure()` lists every button and ring with its size and
  says which ones overlap, are too small or are off the screen.
- `Solo` (ModuleScript, needs `TestHelp`), in Play on the client. It plays the whole job like a
  player does, with keys and mouse (`Solo.start(false)`) or by touch (`Solo.start(true)`, on a
  simulated phone). It takes 72 seconds. Start it with
  `task.delay(0.5, function() require(workspace.Solo).start(false) end)` in one call, and read
  `Solo.Log` in a second call that waits for `Solo.Done`. The last line says how many things went
  wrong. It wants a fresh Play, because it starts with the wheels on the bench.
- `TwoServer` and `TwoClient` (Scripts, with RunContext Server and Client) play two players on one
  car. They need `TestHelp` too. From Edit, in `task.spawn`:
  `game:GetService("StudioTestService"):ExecuteMultiplayerTestAsync(2, "twoPlayers")`. The answer is
  a list of what happened. It needs about 8 GB of free memory, so every other coder window has to be
  closed.
- `SeatCheck` runs outside Studio, with `lune run SeatCheck.luau <path of PartClientService/init.luau>`.
  It has stand-ins for the player, the screen and the car, plays the moments around a seat, and writes
  "WRONG" beside whatever breaks the rule.
