# Tape on the van's steering wheel

Branch `van-wheel-tape`, on top of `windscreen-frost`. A small piece from the tester's round of 27 December: the van's
steering wheel turns, but a player who looks at the road hardly notices.

## What was wrong

From the driver's seat only the top edge of the steering wheel is in view, at the bottom of the screen, black in front of
a black dashboard. And a plain ring looks the same however far it is turned.

## What you see now

- **Seven strips of cream tape are wound around the rim of the wheel**, a wide one at the top and six more around it. The
  seats of the van are mended with tape already, so it fits.
- **They go by at the bottom of the screen while you steer.** Whichever way the wheel is turned, at least one of them is
  in view.
- **The wide one at the top says that the wheels stand straight.**

## Chosen while the developer slept

| Question | Chosen | Why |
|---|---|---|
| Lower the driver's eyes, or make the rim easier to see? | The rim, with tape | By the numbers, eyes a tenth of a stud lower show 4% more of the wheel and hide 4% of the road. The ring would still look the same while it turns |
| A bright edge all around, or strips? | Strips | A bright ring shows that there is a wheel, and not that it turns |
| Tape on the plain van too? | No | Its wheel is a block that nobody sees since the finished van is in the game |

## How it works

`tapeWheel` in `buildStandInValko` puts seven short round pieces on the finished wheel, and they are held fast to it. The
motor that turns the wheel takes them along, on every player's device. Nothing new is sent, and no new model is needed.

## Specs

- `FinishedCars`: the tape is held to the wheel, and for every steering angle at least one strip is inside what a driver
  sees who looks straight ahead. The spec takes the eyes from the vehicle's own numbers, so it fails if somebody moves
  the seat view and the tape is gone from it.

## What was tried

Played in Studio on 27 December, by one player.

- **From the driver's seat, looking ahead:** the wide strip is in view right under the dials, by day and at night.
- **D and A:** the strips go by, and the wide one comes back to the top when the key is let go.
- **On a drive of 500 studs at night:** the strips move with every small correction.
- **From above and from the box in the back:** all seven sit tight on the rim, and none covers a spoke or a dial.
- **A small phone (568 x 320):** the strip at the top is in view.
- No script errors.

The other choice, lower eyes, was only worked out and not tried in Studio.

Not tried: a friend's van with a second player, a real phone, and a controller.
