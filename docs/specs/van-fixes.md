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

The five checks of `CLAUDE.md` pass. Played in Studio, alone:

- **Uninvited sitter:** they sat for a moment and were thrown out. From then on `GetNetworkOwnershipAuto()` of the
  `MassBlock` was false and `GetNetworkOwner()` nil, for the two seconds that I looked.
- **Dead battery:** 25% stayed for a developer. For somebody else it was 100%, with 50% as the least and the real air. A
  running engine went on running. There was no second player: the server was told for a moment that I am no developer.
- **The key right after sitting down:** a second press after 0.4 s did nothing. One after 3.5 s lifted the car 2.4 studs, as
  it should. This was a test car. A farm's van only listens to the key while it is stuck. It was tried with E and R, because
  Studio's simulated gamepad button did nothing.
- **First look:** the farm was in the picture. The main chat's tester looks at the other four starts and at a reset.

Not tried: the test posts with somebody who is no developer, a real gamepad, and a second player.
