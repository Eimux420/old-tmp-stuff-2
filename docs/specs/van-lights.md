# The lamps at the back of the van

Branch `van-lights`, cut from `day-base-20`. Finding V6 of 24 December: "why do the lights not show red, and when you
stop it does not show".

The finished van has its lamps at the back painted on: amber at the top, red in the middle, white at the bottom. They
never shone.

## What the player sees now

| When | At the back |
|---|---|
| The headlights are on | Red |
| The driver brakes, or the van stands with somebody at the wheel | Bright red, with the headlights on or off |
| The van backs up | White, and the red stays as the headlights have it |
| Nobody is at the wheel | Red while the headlights are on, and nothing else |

Everybody sees it, because the server sets it. The driver sees it in the view from behind (V).

## How it works

- **Four thin plates lie over the painted glass**, a red and a white one on each side: `RearRed` and `RearWhite`. The
  paint is one mesh for both sides and all colours, so none of it can change by itself. While a plate is off it can't be
  seen, and the painted lamp is there as before.
- **The plates shine by themselves and light up nothing.** Roblox's own lights come too late at speed
  (`lamps-at-speed.md`).
- **The driver's device says what the van does**, with the CarControl message `rear`: 0 for nothing, 1 for braking, 2
  for backing up. It says so when that changes, and again every second, because a message can get lost. The server takes
  only these three numbers, and only from the driver. No shared file changed.
- `RearLamps` finds the plates by their names in any car. So the Kettu gets the same lamps as soon as it has parts with
  these names.

## Tried in Studio

On 27 December, alone, with the finished van:

- Standing, driving off, braking, backing up and getting out each showed their own light at once.
- The first two reds looked almost the same from 20 studs. The tail light is darker now. I tried the new reds on the
  standing van, one on each side, and they can be told apart from 20 and from 60 studs.
- By day, with everything off, the van looks as before.
- Not tried: two players, and a real phone.

## Chosen while the developer slept

- **A van that stands with its driver is bright red.** The game holds the brake by itself there, so nobody has to press
  S at a stop.
- **Braking wins over backing up.** A van that rolls back while its driver brakes is red and not white.
- **The amber lamps at the top don't blink.** The game has no indicators.
- **The Kettu has no lamps at the back yet.** Nobody can drive the farm's Kettu in Phase 1.
