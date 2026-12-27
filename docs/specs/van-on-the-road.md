# The van on the road

Branch `van-on-the-road`, on top of `farm-yard-2`. Order 4 in `docs/game-design/07_phase_1.md`.

What a stranger needs on a winter road: get out of a ditch by yourself, see at night, and never walk seven minutes
because the van is somewhere else.

## What you can do

| Where | Button | What happens |
|---|---|---|
| In the van, stuck | Unstuck (R) | The van stands on its wheels again, on the nearest road. Then the button counts down 60 seconds |
| In the van, not stuck | Unstuck, dim | Nothing |
| In the van | Lights (L) | Two headlights that reach far, and red lights at the back (`van-lights.md`) |
| Beside the van | Drive, Ride along, Sit on the box | You sit down. These are uses of the one button now, and no longer Roblox's own prompts |
| At the van post by the gate, when the van is away | Bring the van home | The van stands at the gate, with its load. Not while somebody sits in it: then the screen says so |

## When a van is stuck

The server decides, never the driver's device (01, section 9.2). One of these is enough:

- It has leaned over more than 45 degrees for 1 second.
- No wheel has touched the ground for 3 seconds, by the server's own rays.
- It has not come 6 studs further in 10 seconds of full gas. Letting go of the gas stops that clock, and doesn't set it
  back.

The server puts the answer on the van as an attribute, and the button reads it, so a device asks only when it will
work. A press still counts for 2 seconds after the van came free, because a van that rocks is stuck and free by turns.
The 60 seconds count for the van and for the driver: whoever gets into a second van waits there too.

For half a second after the help the server keeps the van. If late news from the driver's device takes it back to the
ditch in that time, the server sets it on the road again.

A van from the ditch comes to the nearest place on the road, along the road and at least 7 studs from its edge. If
something stands there it goes 20 studs further on, or back. No road is too far (see `lamps-at-speed.md`). It is set
upright where it is when it is on a road already, or when ice lies between it and every road around.

## The headlights

A light of Roblox reaches 60 studs, and file 01 wants 143. So two invisible lights hang over the road ahead of a van
with its lights on, 48 and 92 studs before it, and go along. Each player's device makes them for the vans it sees.
One behind a wall or a hill stays dark. **This is old:** `lamps-at-speed.md` says how they shine now.

## The engine

- It feels the air of `ClockSharedService`, in half degrees. A van that stood for an hour is as cold as the air, and one
  that you switched off a minute ago needs less choke. A morning from the test panel keeps its own air, until you tap
  "Warm engine" or "Cold engine".
- The battery never falls under 50%.

## For the other systems

```luau
VehicleServerService:Find(uid) -- the model of a van that stands in the world
VehicleServerService:Help(player, uid) -- what the remote Unstuck does
```

- A seat says its button in the attributes `SeatAction` and `SeatThing`, and `VehicleServerService` makes a use of it.
  A finished van model has to have them on its seats, and its lamps on the points `headlight_l` and `headlight_r`.
- The van still comes from `buildStandInValko`. Its finished model, with wheels, lamps and dials, comes in a pull
  request of its own.

## Chosen while the developer slept

| Question | Chosen | Why |
|---|---|---|
| Who can press Unstuck? | Whoever sits at the wheel | The plan says any crew member. Anybody of the crew can sit down there, also in a van on its side |
| What if it isn't stuck? | The button is dim and does nothing | Otherwise it is a free ride to the road |
| When is the van "away"? | More than 260 studs from the van post | The whole yard is nearer, so the button isn't there when the van stands in the barn |
| Petrol? | Nothing uses petrol yet, so the 5 litres are not built | There is no tank and no pump in Phase 1 so far. The rule belongs in the piece that brings them |
| Do the headlights empty the battery? | No | It would only go down to 50%, which starts every time |

## What was tried

In Studio, on a Galaxy A06 screen, with keys:

- The button "Drive" on the seat, and its place on the list again after I got out.
- The van on its side beside the lane, 24 studs from its middle. Unstuck was ready after a second and set it on the
  road, along the lane. The button counted down from 60.
- Full gas against a wall. After ten seconds the van counted as stuck, and the button still counted down.
- The headlights at 23:00, with and without the far ones.
- The van far away, and "Bring the van home" at the gate. A van that fell out of the world stood at the gate again.
- Specs: the three rules for a stuck van, and the place on the road with ice, with a rock and with no road near.

- With a slow connection (a quarter of a second each way) and a finger on the button: the van stayed on the road.
- The choke that the engine wants, read from its rules in the running game: 55% at -13 °C, 10% at 8 °C and none at 68 °C.

Not tried: a real phone, a second player, a drive to the village and back by the signs, and a start by hand with the
half warm engine.

## For the main chat

- `UseServerService:Add` connects to `Destroying` each time and `Remove` doesn't let go of it. Seats and the van post go
  on and off the list often now, so these connections pile up slowly. It is a small fix in coder D's `UseSystem`.
- 01, section 9.2, says that Unstuck doesn't work in races, police stops or water. None of them is there yet.
