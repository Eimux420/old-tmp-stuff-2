# Van model

Phase 1, order 2 (`docs/game-design/07_phase_1.md`). Branch `van-model`, on `kettu-models-2b`. The Valko van in
Blender, grey first and then painted, to the sizes of file 01, section 13, and the points of
`docs/specs/van-body.md`, "What the finished model needs".

**State:** the shape is finished and painted.

## Chosen while the developer slept

| Question | Chosen | Why |
|---|---|---|
| What does the van look like? | A boxy van with a short nose, two round lamps in a black front, and a side without windows behind the doors | It comes from no real van. Round lamps can use the part `headlights`, like the Kettu's |
| Where are the gauges? | High up on a hood of their own, tilted towards the eyes, with the key and the choke beside them | On a level look a player sees only 37 degrees down. Everything that the cold start needs lies in there, and the road stays free over it |
| Do the doors open? | Not yet, but all four are pieces of their own with the line of their hinges | The game can open them later without a new upload |
| Which wheels? | The Kettu's steel wheel, a little larger | It costs no new picture. File 01 gives both the same kind of wheel |
| Which colour? | Pale blue with a cream band, rust along the lower edges, plate VRE-265 | It stands out from the snow and from the orange Kettu |

## For the chat that puts it into the game

- `van_body` and `van_inside` share the van's own zero point: the middle, on the ground, nose towards -z.
  `upload/points.json` has their points and the four wheel places (`van_slots`).
- Pieces that can move are meshes of their own: `DoorL`, `DoorR`, `BackDoorL`, `BackDoorR`, `Fan`, `WiperL`, `WiperR`,
  `SteeringWheel`, `ChokeKnob`, `Key` and `GasPedal`. Each one's point gives where it turns or slides, and which way.
- The choke knob comes out by 0.38 studs along its point, not by the 0.75 of the block van. The rod is no longer.
- The gauges are painted at rest. For moving ones, put a flat part of about 1.72 x 0.52 at the point `Gauges`, facing
  along it, with the game's own dials on it. A SurfaceGui on the tilted mesh would lie on the mesh's box instead.
- `body_van.png` is see-through paint, so the colour comes from the part (`#7FA3AD` in the pictures).

## Tried, and not tried

- `check_models.py` says yes to every line: 5,240 triangles with the wheels, the seats, cargo places, lamps and wheels
  where the block van has them, wheels that steer without touching, doors that open, and gauges, key and choke in view
  on a level look.
- Not tried: Studio, a phone, and the upload. `studio.py` was changed for the van's glass and its
  colour, but has not run since.
- A helper who had not seen the van looked at all 17 pictures. Mended after that: a slit of light over the windscreen,
  the key (now a round head with a ring and a blue tag), a temperature gauge that looked like a speedometer, corner
  marks in the cargo bay that made a cross, hinges across the glass, a horn sign that hinted at a real badge, the
  yellow fan, hard streaks of dirt, and brown seats that melted into the wood.
- Known and left: the left and the right side share their picture, so they have the same scratches.
