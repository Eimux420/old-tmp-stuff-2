# Engine running

Branch `engine-running`, a small change to shared code. It comes on its own before `van-cold-start`,
because a change to a shared file goes in its own small pull request (file 05, section 4).

## What it does

`Shared/Sim/EngineSim.luau` works out what an engine does to the driven wheels. Until now its engine
always ran. Now it is told whether the engine runs: `EngineSim.Input` has the new field `IsRunning`.

| | The engine runs | The engine is off |
|---|---|---|
| Gas | Drives the wheels, as before | Does nothing |
| Gas let go at speed | The engine holds the car back, as before | The car rolls on. Only the road and the air slow it |
| Revs | As before | Run down to 0, by 2,000 rpm a second |
| Gears | As before | Still change |

**Nothing changes in the game yet.** `VehicleSim` always says that the engine runs. In `van-cold-start`
the cold engine gives the answer.

## Chosen while the developer slept

| Question | Chosen | Why |
|---|---|---|
| Does an engine that is off slow the car down? | No, the car rolls out | The plan for `van-cold-start` says "the van rolls out" |
| Can the rolling wheels start the engine? | No | The plan files have no push start. A later branch can add one here |
| Must every caller say whether the engine runs? | Yes, the field has no default | Then a car whose engine nobody asked about is an error in the type check, and not an engine that runs by itself |

## How it was tested

- Specs first: five of the first six failed before the change. The sixth held already: the engine drives
  again once it runs again. Two more came with the review. All 509 specs pass in Studio.
- Played in the test Kettu with real keys, and with a switch that I took out again. At full gas I
  turned the engine off at 43 km/h. The Kettu rolled on and had 35 km/h left after 7 seconds. I turned
  the engine on again, and it pulled away at once.

One review by the Roblox reviewer: nothing to change for a running engine. It asked for tighter specs,
which are in, and found three things for `van-cold-start`.

## For van-cold-start

None of this can happen while every car says that its engine runs.

- **The foot brake must stay a brake.** With automatic gears, holding the brake at a standstill changes
  into reverse, and the pedal becomes the gas (`DrivingAssists`). With the engine off nothing would
  brake, and the car would roll down a hill. Only the handbrake would hold it.
- **A start with the gas held jolts the car.** The full pull comes at once, while the revs still climb
  from 0. The clutch should stay open until the engine idles.
- **The dial says "gear down"** in any gear above the first while the revs are 0.

## Not tried

A phone and a gamepad. This change has no controls.
