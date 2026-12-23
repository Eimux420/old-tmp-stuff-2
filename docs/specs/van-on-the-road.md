# The van on the road

Branch `van-on-the-road`, on top of `farm-yard-2`. Order 4 in `docs/game-design/07_phase_1.md`.

What a stranger needs on a winter road: get out of a ditch by yourself, see at night, and never walk seven minutes
because the van is somewhere else.

## What you can do

| Where | Button | What happens |
|---|---|---|
| In the van, stuck | Unstuck (R) | The van stands on its wheels again, on the road if there is one within 25 studs. Then the button counts down 60 seconds |
| In the van, not stuck | Unstuck, dim | Nothing |
| In the van | Lights (L) | Two headlights that reach far |
| Beside the van | Drive, Ride along, Sit on the box | You sit down. These are uses of the one button now, and no longer Roblox's own prompts |
| At the gate, when the van is away | Bring the van home | The van stands at the gate, with its load. Not while somebody sits in it |

## When a van is stuck

The server decides, never the driver's device (01, section 9.2). One of these is enough:

- It has leaned over more than 45 degrees for 1 second.
- No wheel has touched the ground for 3 seconds, by the server's own rays.
- It has not come 6 studs further in 10 seconds of full gas. Letting go of the gas stops that clock, and doesn't set it
  back.

The server puts the answer on the van as an attribute, and the button reads it. So a device asks only when it will
work, and the limit of one message in 60 seconds is never wasted.

## The engine

- It feels the air of `ClockSharedService`. A van that stood for an hour is as cold as the air, and one that you switched
  off a minute ago needs less choke. A morning from the test panel keeps its own air until you tap another one.
- The battery never falls under 50%, and the petrol never under 5 litres.
