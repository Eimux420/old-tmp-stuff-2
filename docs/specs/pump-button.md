# The pump's button

Branch `pump-button`, on top of `jerrycan-pour`. It mends number 15 of `second-play.md`: "Fill up" lay on the numbers of
the petrol pump, and it said the same with a full tank.

## What a player sees now

| When | The button at the pump |
|---|---|
| The van stands beside the pump | **Fill up**, and in small what a full tank costs, such as "34 L for 85 D" |
| Its tank is full | None. So nothing lies on the numbers while they run up |
| No van is near enough | **Fill up**, and in small "bring the van closer" |
| With a jerrycan in the hands | **Fill the jerrycan**, as before |

- The button hangs under the numbers now.
- A press without a van says why in red. That line is shorter now, too: "Bring the van closer".
- What a litre costs still stands on the pump, under its numbers.

## How it works

- `EngineSystem/…/PumpButton` finds the van that the hose reaches, and writes the words. The server and the devices both
  ask it, so the button says what a press does.
- `EngineSystem/…/_PumpViewSetup` changes the small words on each player's device, as `_JerrycanViewSetup` does for the
  can. The server still works out the litres and the price itself.
- The two buttons have a place of their own, 1.4 studs under the middle of the pump.
- I worked out what that does for somebody who looks right at the numbers. On a PC and on a phone of 844 x 390 the button
  no longer hides the dalers. On the smallest phone, 568 x 320, it still does: it is 70 pixels high there, and it has to stay
  over the button for jumping. That is one more reason to leave it away once the tank is full.

## Tried

The five checks pass, and the specs cover the van beside the pump and the words. Nobody has seen the button in Studio yet.
Where it stands on the screen is worked out, not looked at.

## Chosen while the developer slept

| Question | Chosen | Why |
|---|---|---|
| Leave the button away with a full tank? | Yes | You see the numbers run up on every screen, and a line at the top says what you got |
| And with a full jerrycan? | No, it says "it is full" | Without it the pump would ask you to put the can down, with a red cross |
| Move the button or the numbers? | The button | The numbers are where a real pump has them, and the finished pump will have them there too |

## Try it

1. Press Play. Press **T**, and tap **Van to the pump** in the group **Engine**.
2. Look at the pump. Under its numbers the button says **Fill up**, and beside it what a full tank costs.
3. Press **E**. The button goes away, and the numbers run up.
4. Drive the van away, and walk back to the pump. The button says "bring the van closer".
