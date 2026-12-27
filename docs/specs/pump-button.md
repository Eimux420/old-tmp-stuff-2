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
| With anything else in the hands | None, as before. You put it down first |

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

## Tried in Studio

On 27 December, alone, by keys on the PC and by touch on a pretend phone of 568 x 320 with a notch:

- On the PC the button hangs free under the numbers, from 3, from 5 and from 7 studs away.
- "Fill up, 24 L for 60 D": after the press the button went away, the numbers ran up to 24.0 and 60, and the tank was full.
- With 10 D the pump asked first and sold 4 litres at the second press. Its question stands between the numbers and the
  button.
- With the van 40 studs away it said "bring the van closer", and a press said the same in red.
- With an empty can in the hands it said "Fill the jerrycan, 10 L for 25 D", and after that "it is full".
- On the phone the button still lies on the dalers until you press it, as worked out above. With a full tank it is gone,
  and all the numbers can be read.
- Not tried: two players, a real phone, and a gamepad.

## Chosen while the developer slept

| Question | Chosen | Why |
|---|---|---|
| Leave the button away with a full tank? | Yes | You see the numbers run up on every screen, and a line says what you got |
| And with a full jerrycan? | No, it says "it is full" | Without it the pump would ask you to put the can down, with a red cross |
| Move the button or the numbers? | The button | The numbers are where a real pump has them, and the finished pump will have them there too |

## Try it

1. Press Play. Press **T**, and tap **Van to the pump** in the group **Engine**.
2. Look at the pump. Under its numbers the button says **Fill up**, and beside it what a full tank costs.
3. Press **E**. The button goes away, and the numbers run up.
4. Drive the van away, and walk back to the pump. The button says "bring the van closer".
