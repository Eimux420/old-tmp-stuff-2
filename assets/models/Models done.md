# Models done

The finished models of Cold Start, how to use them in the game, and how to build more.

## Where we are

| Set | Branch | Models | State |
|---|---|---|---|
| 1, first Kettu parts | `kettu-models-1` | wheel, battery, door (left and right), carburettor, bonnet | built and checked in Blender. Not in Roblox yet |

What the developer decided for set 1 is in `docs/specs/kettu-models-1.md`.

## The models

Sizes are measured in the finished files, in studs: right, up, back.

| Model | Part type | Slots | Size | Meshes | Triangles | Bolts |
|---|---|---|---|---|---|---|
| `wheel_steel` | `wheel_steel` | `wheel_fl`, `wheel_fr`, `wheel_rl`, `wheel_rr` | 0.58 x 2.07 x 2.07 | `Rim`, `Tyre` | 424 | 4 |
| `battery_std` | `battery_std` | `battery` | 0.76 x 0.67 x 0.64 | `Battery` | 144 | 3 |
| `carb_single` | `carb_single` | `carb` | 1.13 x 0.91 x 1.50 | `Carburettor` | 448 | 4 |
| `door_l` | `door` | `door_l` | 1.01 x 3.69 x 4.14 | `Door`, `Glass` | 424 | 4 |
| `door_r` | `door` | `door_r` | 1.01 x 3.69 x 4.14 | `Door`, `Glass` | 424 | 4 |
| `bonnet_steel` | `bonnet_steel` | `bonnet` | 5.00 x 0.54 x 4.29 | `Bonnet` | 196 | 4 |

All parts of the set together, with four wheels and two doors, are 3,332 triangles.

## For the coders

- **Zero point.** The zero point of a model is its mount point, and the model is turned the way it
  sits on the car. So the `Mount` attachment and the slot's attachment have no turn of their own.
  Only the slots of the two left wheels are turned half around (180 degrees around up), because
  left and right wheels are the same model.
- **`points.json`.** Roblox forgets a file's zero point and puts each mesh around its own middle.
  `upload/points.json` has what you need to find it again: the middle and the size of each mesh, the
  `Mount` and `Bolt1` to `Bolt4` points, and the place of each slot on the Kettu. The meshes and the
  points count from the model's zero point. The slots count from the Kettu's: on the ground, in the
  middle between the four wheels. x is right, y is up and z is back, so the front of the car is at
  minus z. The place of a point inside its MeshPart is `at` minus the mesh's `middle`. `out` is the
  way a bolt looks, for the ring in Work mode. The part system of the bolt test looks for the points
  on the model's `PrimaryPart`, and each bolt's point has to look out of its head:
  `CFrame.lookAlong(place, out)`.
- **Size.** One unit in the files is one stud. After the upload, the size of each MeshPart has to be
  its `size` in `points.json`.
- **Two meshes.** `Mount` and the bolts belong in `Rim` and in `Door`. Weld `Tyre` or `Glass` to it,
  moved by the difference between the two middles. The steel ring that you see from behind belongs to
  `Tyre`. Every new tyre needs it too, and a tyre that is shown without a rim needs a black hole
  instead.
- **The battery's bolts.** `Bolt1` is the plus terminal, `Bolt2` the minus terminal and `Bolt3` the
  clamp that holds the battery down.
- **Doors and bonnet** turn around the line through their mount point: up for the doors, right for
  the bonnet. The line lies on the outermost edge, so nothing turns into the body. The left door
  opens to -65 degrees, the right one to 65, the bonnet to 55. These angles were tried on the test
  car, together with the other parts.
- **Hidden bolts.** The bolts of the doors and the bonnet can be seen only while they stand open, from
  about 25 degrees on. The bolts of the battery and the carburettor need the bonnet fully open (55
  degrees) or off. So Work mode has to open them.
- **Two door models.** Roblox can't mirror a mesh, so the part type `door` has two models, `door_l`
  and `door_r`. Take the one with the name of the slot.
- **Paint.** The door and the bonnet get their colour from the MeshPart's `Color`. Their texture is
  see-through wherever the paint shows. It holds the rust, the scratches and the dirt, and everything
  that isn't painted: chrome, rubber, the inner panel and the badge.
  It has to be the `ColorMap` of a `SurfaceAppearance` with `AlphaMode` set to `Overlay`. A plain
  `TextureID` ignores the see-through part (tried in Studio on 22 December 2026). Fox orange, the
  factory colour, is `#D9641E`.
- **Everything else** has a plain texture (`TextureID`) and a white `Color`.
- **`Glass`** has no texture. Give it `Color` `#9FB6C2` and `Transparency` 0.65, as in the pictures, and
  the material `SmoothPlastic`. Behind Roblox's own `Glass` material everything see-through vanishes,
  as the driving test found out.

## The texture sheets

Models share sheets, so that a phone loads few pictures. Each model has its own room on its sheet,
and the free places are for later models. The next body panels need a sheet of their own. List it in
`SHEETS` in `set_01_kettu.py` and in `sheets` in `wanted.json`. Its name has to start with `body`,
like `body_2`, or the checker says no.

| Sheet | Size | Rooms (x, y, width, height in pixels) |
|---|---|---|
| `wheel.png` | 256 x 256 | `wheel_steel` all of it |
| `engine.png` | 512 x 512 | `battery_std` 0, 0, 216, 232. `carb_single` 216, 0, 296, 312 |
| `body.png` | 512 x 512, see-through | `door_l` and `door_r` 0, 0, 512, 232. `bonnet_steel` 0, 232, 512, 280. It is full |

A room can't move any more once its model is in Roblox, or the uploaded model shows the wrong
picture. A new model on an old sheet needs a new upload of the sheet, and all its models then take
the new picture.

The colours come from seven photos, all free for everybody (CC0), from polyhaven.com. They are in
`textures/photos`, unchanged:

| File | Page | Used for |
|---|---|---|
| `old_tyre_diff_1k.jpg` | polyhaven.com/a/old_tyre | tyre. Only the clean parts, because the photo shows sizes and maker's words too |
| `green_metal_rust_diff_1k.jpg` | polyhaven.com/a/green_metal_rust | stains and scratches in the paint, never its green |
| `rust_coarse_01_diff_1k.jpg` | polyhaven.com/a/rust_coarse_01 | rust |
| `granular_concrete_diff_1k.jpg` | polyhaven.com/a/granular_concrete | the grain of cast and bare metal |
| `rubber_tiles_diff_1k.jpg` | polyhaven.com/a/rubber_tiles | the battery's hard rubber case |
| `brown_leather_albedo_1k.jpg` | polyhaven.com/a/brown_leather | the vinyl inside the doors |
| `winter_lake_01_1k.hdr` | polyhaven.com/a/winter_lake_01 | the glass of the door mirror, and the light in the pictures |

## Building and checking

Blender 5.2 and Python with Pillow. Run all of it in `assets/models/scripts`, in Git Bash.
`blender.sh` lets only one Blender run at a time, because each needs about 1.5 GB of memory.

```
bash blender.sh -b --factory-startup -P set_01_kettu.py
bash blender.sh -b --factory-startup -P check_models.py
bash blender.sh -b --factory-startup -P pictures_01_kettu.py -- <empty folder>
python sheet.py <that folder>
python rude_check.py <that folder> <another empty folder>
```

The first line builds every file in `upload` in about 15 seconds. The second measures them against
`wanted.json`, which is typed in from the list the developer checked, and fits them onto a grey test
Kettu. The others make the pictures.

To make a new part:

1. Write `part_<name>.py` with `build()` and `SURFACES`, like `part_battery.py`, and give it a room in
   `set_01_kettu.py`. The lines of the body are in `kettu_shape.py`, and every panel has to follow
   them.
2. Look at it while you work: `bash blender.sh -b --factory-startup -P look.py -- <model> <folder>`.
   For both doors, `<model>` is `door`.
3. Type its size, zero point, meshes, triangles, bolts, sheet and room into `wanted.json`. A new slot
   goes into `wanted.json` and into `SLOTS` in `kettu_shape.py`. A second version of a part shares
   the slot that is there: give it a line like `"try_in": "battery"`, and it is tried on the car too.
4. Say in `VIEWS` in `pictures_01_kettu.py` from which three sides its pictures are taken. Give it a
   place in `ROW` there and a name in `NAMES` in `sheet.py`.

## Found out

About Roblox:

- A plain `TextureID` shows a see-through picture as if it were solid, so paint can't be recoloured
  that way. A `SurfaceAppearance` with `Overlay` can.
- Roblox shows a face only from its front. A face that is wound the wrong way round is a hole. The
  painter and `check_models.py` stop at one, and the pictures show the hole too.
- Two faces on the same plane flicker, so the checker wants 0.015 studs between them.

About the parts:

- A hinge line has to lie on the outermost edge of the panel. The bonnet first turned around a line
  2 cm lower, and its rear edge went into the body.
- An edge that bends a little (a bevel of 0.05) looks far better than a sharp one, because its
  lighter line in the texture meets the light.
- A bolt that no player can reach is useless, so the checker looks at each one from 144 sides. The
  carburettor's bolts had to move outwards for it.
- Text needs about 100 pixels for a stud before it can be read. On the bonnet, with 60, the badge
  gets a bigger scale (`sizes` in `build()`).
- The grain of a photo has to be weak on cast metal. At full strength the manifold looked like
  concrete.
- The rude check found two things that nobody had meant: a bolt that stood upright on a short wedge,
  and round chips in the paint that looked like bullet holes. Flat bolt heads and flakes without an
  even shape are fine.

About Blender:

- Cutting a hole goes wrong when two faces lie exactly on each other. Let the cutter stick out.
- Blender's Python doesn't know Git Bash paths such as `/c/Users`. Give it `C:/Users`.
- Blender writes into a file that all its faces have two sides, unless the material hides their backs
  (`use_backface_culling`). The scripts do that.

## Not the same as in the design files

- File 01, section 14.1, says that the model of `door` is mirrored for the other side. Roblox can't
  do that, so there are two models. The front corners (`corner_front`) will need two as well.
- The driver sits on the left. The design files don't say it, so it belongs in
  `Questions to decide.md`.
