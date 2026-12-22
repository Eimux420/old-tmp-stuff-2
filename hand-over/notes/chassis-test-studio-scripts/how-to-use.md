# Scripts that play the driving test

- `RideServer` and `RideClient` (Scripts in the Workspace, with RunContext Server and Client) play two
  players in one car, by themselves, in at most 170 seconds. The second player joins late, while the
  first one drives. Then: sitting beside the driver, pressing the driver's keys as a passenger,
  jumping out of a rolling car, both at the driver's door at the same moment, and a driver who leaves
  the game at full gas. The answer is a list of what happened, with every error.
- Start it from Edit with **one** player, because the script adds the second one itself:

  ```lua
  _G.rideAnswer = nil
  task.spawn(function()
  	_G.rideAnswer = game:GetService("StudioTestService"):ExecuteMultiplayerTestAsync(1, "ride")
  end)
  ```

  A second call waits for `_G.rideAnswer` and returns it.
- It needs about 8 GB of commit left. Three Studio windows were open on 22 December, with 4 GB left,
  so nobody has run it with the last version of the code yet.
- `staging_settings` (run it in Edit) sets a new Baseplate like a place that Rojo builds.
