# Engine models

Phase 1, order 4 (`docs/game-design/07_phase_1.md`, there called `kettu-models-2`). Branch `engine-models`, on
`van-model`. The driver's seat, the engine block, the pistons, the camshaft with its chain and cover, the oil pump, the
oil pan, the head gasket, the cylinder head, and the stand on which the engine is built. Part types, slots and the number
of bolts come from `Shared/Data/Parts.luau` and file 01.

**State:** the shapes are finished in grey. The paint comes next.

## Chosen while the developer slept

| Question | Chosen | Why |
|---|---|---|
| Where is the engine on its stand? | The crankshaft is 2.45 studs above the floor, in an open frame on four small wheels | A player looks down on the cylinder head and can still see under the block. The front, the back and the underside stay free for every part |
| How does the stand hold the engine? | By its two feet and by the lower edge of the rear plate | The three bolts of the block are for the car. On the stand it only rests, so it needs no other bolts |
| How are the pistons turned? | All four at half height | So a player sees all eight bolts equally well from below |
| Which way do the bolts look? | Pistons, oil pump and oil pan: down. Camshaft: to the front. Cylinder head: up. The drain plug: to the right | As on a real engine, and as the zones in the data say |
| Does the passenger get a seat too? | Yes, `seat_front_r` is the mirror image and shares the picture | The slot `seat_p` is in the data. With the driver's seat there, the belt would come from the middle of the car |
| Which slots do the parts of the engine have? | Those in `points.json`, counted from the car. On the stand they lie as far from its point `Engine` as they lie from `engine.in_car` in the car | One set of numbers for both places. The carburettor fits on the stand in the same way |

## For the chat that puts it into the game

- A part of the engine on the stand: the slot's place in the car, minus `engine.in_car`, plus the point `Engine` of
  `engine_stand`.
- `Crank` (in the block) and `Camshaft` (in the camshaft part) are meshes of their own. Once the oil pan and the cylinder
  head are on, nobody can see them, so the game can hide them to save triangles.
- The rack's bolts are hard to see once the engine is in the car, and the heater's once both seats are in. Let the
  camera look from close by, or keep the order of the plan: rack and heater first.
