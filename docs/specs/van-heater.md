# Turning the van's heater up

Branch `van-heater`, on top of `keys-once`. Finding V3 of 24 December: the heater on the dashboard was only painted.
This is a small first step. Frost on the windscreen, which a warm heater clears, comes later.

## What the player can do

- **Heater** at the top of the driving screen, or the key **H**, turns the heater up. The same turns it back to normal. A
  red ring round the button says that it is up.
- The red slider on the dashboard moves to the right and back. Everybody in the van sees it, and hears the fan get louder.
- The heater stays as it was set when the driver gets out, like the headlights. A van that comes into the world has it at
  normal.

Normal is what the heater did before, so nobody who forgets it is colder than before.

## The numbers

| | Normal | Turned up |
|---|---|---|
| The cabin of the van gets to | 20 °C | 24 °C |
| Of the gap to that, every second | 10% | 20% |
| Engine under 60 °C | Outside air + 3 °C | The same |
| The fan | As before | Twice as loud |

An engine under 60 °C gives no more, however high the heater is. That is the plan's rule (file 01, section 12.5), and it
keeps the lesson: warm the engine first.

## Where it is

- `EngineSystem`'s `Heater` keeps the attribute `Heater` on the van, 0 for normal and 1 for high, and has the control
  `heater`. Only the driver can use it, as with the lights.
- `SurvivalSystem`'s cabin reads that attribute, and `CabinRules` holds the numbers above.
- `HeaterSliders` draws the three sliders on the part `HeaterPanel`, which `buildStandInValko` lays over the painted
  heater of the finished van. The plain van has none. No model changed, and nothing was uploaded.
- When the model of the dashboard changes, `HEATER` in `buildStandInValko` has to follow, or the painted sliders show.

## Tried in Studio

On 27 December, alone, with the finished van:

- The key H and a tap on the button both switch it. The ring, the red slider and the louder fan came each time.
- With a warm engine and the heater up, the warmth rose by 28% a minute. At 20 °C the rule gives 15%.
- On a phone of 568 x 320 the five buttons fit in one row, so the button stays there.
- Not tried: two players, a real phone, and a real gamepad.

## Chosen while the developer slept

| Question | Chosen | Why |
|---|---|---|
| Does the heater do more for an engine that isn't warm yet? | No | The plan says 60 °C |
| What does turning it up cost? | Only the noise | Petrol isn't in the game yet. Later it could take a little more |
| Which sign is on the button? | The snowflake | A sign for heat would be a new picture, and that is an upload |
| Does the button come before the engine runs? | No, it comes with Stop | A cold start has enough to look at |
| Which button on a gamepad? | None of its own | The D-pad is full. A gamepad can pick the button on the screen |
