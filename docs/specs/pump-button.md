# The pump's button

Branch `pump-button`, on top of `jerrycan-pour`. It mends number 15 of `second-play.md`: "Fill up" lay on the numbers of
the petrol pump, and it said the same with a full tank.

## What a player sees now

| When | The button at the pump |
|---|---|
| The van stands beside the pump | **Fill up**, and in small what a full tank costs, such as "34 L for 85 D" |
| Its tank is full | **Fill up**, and in small "the tank is full" |
| No van is near enough | **Fill up**, and in small "bring the van closer" |
| With a jerrycan in the hands | **Fill the jerrycan**, as before |

- The button hangs under the numbers. So you see the litres and the dalers run up while you stand there.
- A press on a button that can't do it says why in red. That line is shorter now, too: "Bring the van closer".
- What a litre costs still stands on the pump, under its numbers.

## How it works

- `EngineSystem/…/PumpButton` finds the van that the hose reaches, and writes the words. The server and the devices both
  ask it, so the button says what a press does.
- `EngineSystem/…/_PumpViewSetup` changes the small words on each player's device, as `_JerrycanViewSetup` does for the
  can. The server still works out the litres and the price itself.
- The two buttons have a place of their own, 1.4 studs under the middle of the pump.

## Chosen while the developer slept

| Question | Chosen | Why |
|---|---|---|
| Leave the button away with a full tank? | No, it says so | Somebody who has just filled up sees that it worked, and nobody looks for a button that is gone |
| Move the button or the numbers? | The button | The numbers are where a real pump has them, and the finished pump will have them there too |

## Try it

1. Press Play. Press **T**, and tap **Van to the pump** in the group **Engine**.
2. Look at the pump. Under its numbers the button says **Fill up**, and beside it what a full tank costs.
3. Press **E**. The numbers run up, and you can read them. Then the button says "the tank is full".
4. Drive the van away, and walk back to the pump. The button says "bring the van closer".
