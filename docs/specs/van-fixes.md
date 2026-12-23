# Van fixes

Five small faults that the readers and the tester found in the joined game.

| What was wrong | What happens now |
| --- | --- |
| Somebody who sits down uninvited is thrown out, but their device kept the car's physics | The server takes the car back in the same step |
| Every player could bring out the 14 test cars and clear them away again | The two posts of the test yard listen to developers only |
| "Dead battery" from the test panel stayed in the van for everybody | When somebody who is no developer sits down at the wheel, the engine is a usual one again. A running one goes on running |
| The first look at the farm showed a fence post | The camera turns the way the new body looks, also after a reset |
| A second quick X on a gamepad lifted the car right after sitting down | The key that puts a car upright waits after sitting down, as long as it waits after each use |

## Chosen while the developer slept

- **The server writes the way to look on the player** (`FirstLook`), and the device reads it there. The place where
  players start may not have reached the device when the body comes.
- **The camera is turned for five frames**, and not longer. After that the player's own hand decides.

## What was tried

The five checks of `CLAUDE.md` pass. **Nothing was played yet.** There was no free Studio window, and at 04:50 the tool
refused to open one, because an empty `.crdownload` file from 00:19 lies in Studio's folder.

No spec covers the sitter, the engine or the gamepad, because nobody can sit down while no game runs. In Play they need:

1. After an uninvited sitter is thrown out, `GetNetworkOwnershipAuto()` of the `MassBlock` is false and
   `GetNetworkOwner()` is nil.
2. Press Play five times. The farm is in the picture each time, and after a reset too.
3. X twice, quickly, at the van's door on a gamepad. The van stays where it is.
4. "Dead battery" on the panel, then somebody who is no developer sits down. The battery is full.
