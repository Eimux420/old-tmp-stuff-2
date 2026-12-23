# Engine models

Phase 1, order 4 (`docs/game-design/07_phase_1.md`, there called `kettu-models-2`). Branch `engine-models`, on
`van-model`. The driver's seat, the engine block, the pistons, the camshaft with its chain and cover, the oil pump, the
oil pan, the head gasket, the cylinder head, and the stand on which the engine is built. Part types, slots and the number
of bolts come from `Shared/Data/Parts.luau` and file 01.

**State:** finished and painted. The pictures are `assets/models/pictures/Set 5, ...`.

## Chosen while the developer slept

| Question | Chosen | Why |
|---|---|---|
| Where is the engine on its stand? | The crankshaft is 2.45 studs above the floor, in an open frame on four small wheels | A player looks down on the cylinder head and can still see under the block. The front, the back and the underside stay free for every part |
| How does the stand hold the engine? | By its two feet and by the lower edge of the rear plate | The three bolts of the block are for the car. On the stand it only rests, so it needs no other bolts |
| How are the pistons turned? | All four at half height | So a player sees all eight bolts equally well from below |
| Which way do the bolts look? | Pistons, oil pump and oil pan: down. Camshaft: to the front. Cylinder head: up. The drain plug: to the right | As on a real engine, and as the zones in the data say |
| Does the passenger get a seat too? | Yes, `seat_front_r` is the mirror image and shares the picture | The slot `seat_p` is in the data. With the driver's seat there, the belt would come from the middle of the car |
| Which slots do the parts of the engine have? | Those in `points.json`, counted from the car. On the stand they lie as far from its point `Engine` as they lie from `engine.in_car` in the car | One set of numbers for both places. The carburettor fits on the stand in the same way |
| Which colours? | Block and chain cover blue like the air filter, cylinder head bare metal, oil pan black, stand workshop green. Bolts inside the engine are yellow | A player tells the parts apart at once, and the blue already belonged to the carburettor |
| How does the seat look? | Brown vinyl like the doors, with a pale checked cloth in the middle, a patch of silver tape, and the belt already fastened | It stands out from the brown cabin, and the belt needs no moving pieces |

## For the chat that puts it into the game

- A part of the engine on the stand: the slot's place in the car, minus `engine.in_car`, plus the point `Engine` of
  `engine_stand`.
- The bar with one bolt at the back of the block is its third holder. In the car it is bolted to the wall behind the
  engine. On the stand it stays free.
- `Crank` (in the block) and `Camshaft` (in the camshaft part) are meshes of their own. Once the oil pan and the cylinder
  head are on, nobody can see them, so the game can hide them to save triangles.
- With the parts of this set the Kettu has 11,644 triangles of the about 12,000 in file 04. Lamps, bumpers, exhaust,
  gearbox and more are still to come, so hiding matters: `Crank`, `Camshaft` and all of `pistons_1300` together are
  900 triangles that nobody sees in a closed engine.
- **Where the work camera has to stand** so that all bolts of a part show at once, worked out on the finished files at
  4.5 studs from the bolts, with only the parts before it on the stand. Heading 0 is straight in front of the engine and
  90 is on its left side. The camera of `_WorkCamera.luau` goes from 18 degrees below level to 70 above it:

  | Slot | Heading | Up |
  |---|---|---|
  | `pistons` | -15 to 15 | -18, its lowest |
  | `oilpump` | -30 to 30 | -18 to 0 |
  | `oilpan` | 0 | -18 to -10. From elsewhere the drain plug or a corner is hidden |
  | `cam` | -75 to 15 | -18 to 45 |
  | `head` | any | 45 to 70 |

  The bolts of the first three look down, so the camera has no side to count from. Give it the front of the engine there.
- The rack's bolts are hard to see once the engine is in the car, and the heater's once both seats are in. Let the
  camera look from close by, or keep the order of the plan: rack and heater first.

## Tried, and not tried

- `check_models.py` says yes to every line. New in it: the engine is built up on its stand in the order of the plan, and
  each part has to touch the one before, stick in nothing, and show its bolts. The carburettor of set 1 is the last step.
- In the car the engine sits on its beam, clears the steering rack and the bonnet, and carries the carburettor. The grey
  engine of the test car is gone.
- The check for flickering faces gave another answer now and then for the van's mirror. It measured from any corner of a
  triangle, and now it measures from its middle.
- A helper who had not seen the parts looked at 13 pictures. Mended after that: the end of the camshaft hung in the air,
  the chain cover reached past the block, two round ends looked like bolts, the bolts of the pistons vanished in grey, the
  pump looked like a plunger with a coffin on top, the pan had a notch, a pale line under the gasket looked like a gap, the
  rods that push the valves were missing, and the belt began nowhere. The helper found nothing rude and no real brand.
- Not tried: Studio, a phone, the upload, and the parts in a player's hands in the game.
