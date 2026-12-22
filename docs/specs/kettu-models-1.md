# The first Kettu models

Branch `kettu-models-1`. The model maker's first set: a wheel, the battery, a door, the carburettor
and the bonnet of the 1978 Nordia Kettu 1300. It is order 2 of Phase 0 (file 05, section 8), and it
tests the way models are made before the other 46 parts follow. No game code changes.

## What the developer decided

All on 22 December 2026.

| Question | Answer |
|---|---|
| Which body shape, of three rough ones? | shape A, "the box": upright glass, a long flat roof, a straight shoulder and square ends |
| Which body panel is in the first set? | the bonnet |
| New or used? | used: faded paint, thin scratches, dirt in the corners, a little rust on the edges. One look for each part |
| Our own brand on the parts? | yes, small: "NORDIA 12 V" on the battery and a NORDIA badge on the bonnet |
| Which photos may the textures come from? | seven free ones from Poly Haven (CC0) |
| Which tyre is on the first wheel? | the old summer tyre from the barn |
| On which side does the driver sit? | on the left |
| Where is the bonnet's hinge? | at the windscreen, so it opens at the front |
| Is the list below right? | yes |
| Is the wheel's style right for all parts? | yes, like this |
| Are the finished parts right, from the pictures? | yes, all good |
| Upload the six models and three texture sheets to Roblox? | yes, all 9 |

## The models

Sizes are in studs, and 1 stud is 28 cm (file 04). They go right, up and back along the car.

| Model | Size | In cm | Triangles, at most | Bolts | Texture sheet |
|---|---|---|---|---|---|
| `wheel_steel` | 0.58 x 2.07 x 2.07 | 16 x 58 x 58 | 450 | 4 | `wheel`, 256 |
| `battery_std` | 0.76 x 0.70 x 0.64 | 21 x 20 x 18 | 150 | 3 | `engine`, 512 |
| `carb_single` | 1.15 x 0.92 x 1.50 | 32 x 26 x 42 | 450 | 4 | `engine`, 512 |
| `door_l` and `door_r`, part type `door` | 0.98 x 3.70 x 4.12 | 27 x 104 x 115 | 450 each | 4 | `body`, 512 |
| `bonnet_steel` | 5.00 x 0.55 x 4.30 | 140 x 15 x 120 | 200 | 4 | `body`, 512 |

These are the sizes the developer agreed to. The finished parts are a little off, and
`assets/models/Models done.md` has their measured sizes.

Where they sit on the Kettu, counted from the ground in the middle between the four wheels:

| Slot | Mount point | Right | Up | Back |
|---|---|---|---|---|
| `wheel_fl`, `wheel_fr` | the hub | -2.357, 2.357 | 1.036 | -4.286 |
| `wheel_rl`, `wheel_rr` | the hub | -2.357, 2.357 | 1.036 | 4.286 |
| `battery` | the middle of its tray, front right | 1.75 | 1.95 | -5.80 |
| `carb` | the right side of the cylinder head | 0.34 | 2.10 | -4.00 |
| `door_l`, `door_r` | the hinge line, at the door's front edge | -2.80, 2.80 | 2.00 | -1.97 |
| `bonnet` | the hinge line, in front of the windscreen | 0 | 3.22 | -2.26 |

Four wheels, two doors and one of each other part make at most 3,500 of the Kettu's 12,000
triangles.

- The carburettor comes with its intake manifold and the air filter, because the catalog has no
  other part for them.
- The door has its window, handle, mirror, hinges and inner panel. The rim and the tyre are two
  meshes, so another tyre can go on the same rim later.
- The paint shop can give the door and the bonnet any colour.
- There are no broken versions yet.
- Studio stored two more small files in the developer's account by itself while the doors and the
  bonnet were painted there, the texture packs. They weren't on the list of 9. `Models done.md` has
  their numbers.

The list the developer saw said 0.35 for the bonnet's height. That was the panel alone. It also
slopes down to the front, and that makes 0.55.

## What has to be true

- Each model's zero point is its mount point, and it is turned the way it sits on the car. A left
  wheel is the same model turned half around.
- Each model fits a grey test Kettu without touching it, and the doors and the bonnet open.
- A player can see every bolt while the doors and the bonnet are open.
- No file has open edges, faces that look the wrong way, or faces that flicker.
- The same scripts give the same files again, byte for byte.
- Fresh helpers find nothing rude, no weapon and no real brand in the pictures.
- The developer says yes to the pictures before anything goes to Roblox.
- In Roblox each mesh has the size of its file, and each part fits its slot. The finished parts are
  saved as `.rbxm` files in `assets/models/rbxm`.
