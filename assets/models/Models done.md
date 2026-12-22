# Models done

The finished models of Cold Start, how to use them in the game, and how to build more.

## Where we are

| Set | Branch | Models | State |
|---|---|---|---|
| 1, first Kettu parts | `kettu-models-1` | wheel, battery, door (left and right), carburettor, bonnet | finished and uploaded, saved in `rbxm`. Not in the game yet |
| 2, the bare body | `kettu-body` | the shell with its rear and side windows | the shape in grey, waits for the developer's yes. No paint yet |

What the developer decided for set 1 is in `docs/specs/kettu-models-1.md`, and the pictures are in
`pictures`.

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

Take the finished parts from `rbxm`. Each file is one Model with its pictures, paint, welds and points
in it, so there is nothing to set up. No place has them yet. In `places/main/default.project.json`,
one more line in the block `ReplicatedStorage`, beside `Packages`, brings them in:

```json
"KettuParts": { "$path": "../../assets/models/rbxm" }
```

In ServerStorage the players' devices couldn't see them. The ghost of a part is made on the player's
own device, and for a door it may need the model of the other door.

`rojo build` carries the parts whole. `rojo serve` does too, but only when Studio connects after the
line and the files are there (tried with Rojo 7.7.1). So there are two rules before the line goes in:

1. **Disconnect Rojo in Studio first, then pull, then connect again.** Do the same when you merge
   `main` into your branch or switch branches, because the line can arrive that way too. On 22 December
   2026 it arrived while Rojo was connected. Every mesh was empty, so the parts showed as boxes, and no
   message said so. Disconnect and Connect made them whole. The doors and the bonnet had also lost the
   number of their texture pack, so Studio stored a new one by itself in the account that is signed
   in, and tried more until Roblox stopped it. All our windows are signed in to the developer's
   account, so each of them could do that.
2. **Ask the developer before a window connects with the doors and the bonnet in it.** It is open
   whether Studio stores a texture pack on a fresh connection too ("Found out" says why nobody knows).
   Each try can leave one more file in the developer's account. The wheel, the battery and the
   carburettor have no texture pack. A line for each file brings in only those three:

```json
"KettuParts": {
  "$className": "Folder",
  "wheel_steel": { "$path": "../../assets/models/rbxm/wheel_steel.rbxm" },
  "battery_std": { "$path": "../../assets/models/rbxm/battery_std.rbxm" },
  "carb_single": { "$path": "../../assets/models/rbxm/carb_single.rbxm" }
}
```

How the parts work:

- **On the car.** The model's `PrimaryPart` has an attachment `Mount` that goes on the slot:
  `model:PivotTo(slot.WorldCFrame * mount.CFrame:Inverse())`. Always use `Mount`. The PrimaryPart's
  own axes look the wrong way, because Roblox turns every mesh half around when it comes in.
- **Slots.** `upload/points.json` has the places of the nine slots that these parts go into, counted
  from the ground in the middle between the four wheels. x is right, y is up and z is back, so the
  front of the car is at minus z. A slot is turned like the car itself. Only the slots of the two left
  wheels are turned half around (180 degrees around up), because left and right wheels are the same
  model.
- **Wheels that roll.** That half turn is right for a wheel that is welded on. On the driving car each
  wheel hangs on a `Motor6D`, and `WheelRig.luau` rolls all four the same way. With the half turn in
  `C0` the two left wheels roll backwards while the car drives forwards. So leave `C0` as
  `buildStandInKettu.luau` has it, the slot's place without the turn, and put the turn into `C1`:
  `mount.CFrame` for the right wheels, `mount.CFrame * CFrame.Angles(0, math.pi, 0)` for the left
  ones. `Part1` is the wheel's PrimaryPart. Then all four roll forwards, steer the same way and show
  their bolts outside (worked out with the finished wheel).
- **Bolts.** `Bolt1`, `Bolt2` and so on are attachments in the `PrimaryPart` too. Each one looks out of
  its bolt's head, for the ring in Work mode. On the battery, `Bolt1` is the plus terminal, `Bolt2` the
  minus terminal and `Bolt3` the clamp that holds it down.
- **In the hands.** The model's attribute `Hold` is the place of the PrimaryPart, counted from the
  player's HumanoidRootPart. Small parts sit low in front of the player, the doors and the bonnet
  under the right arm, so the view ahead stays free. It is a first try, from standing figures.
- **Doors and bonnet** turn around the line through their mount point: up for the doors, right for
  the bonnet. The line lies on the outermost edge, so nothing turns into the body. The left door
  opens to -65 degrees, the right one to 65, the bonnet to 55. These angles were tried on the test
  car, together with the other parts.
- **Hidden bolts.** The bolts of the doors and the bonnet can be seen only while the panel is open.
  Those of the battery and the carburettor can be seen only while the bonnet is open or off. So Work
  mode has to open them first.
- **First views in Work mode.** `_WorkCamera.luau` always opens 16 degrees to the side and 12 degrees
  up. From there you see all bolts of a wheel, and all of the bonnet's once it is open 25 degrees. You
  see none of a door or the carburettor, and those of the battery only when the player comes from the
  left side of the car. So these need a first view of their own. In degrees, as the camera counts them:

  | Slot | What has to be open | First view: `Sideways`, `Up` | All bolts show in these ranges |
  |---|---|---|---|
  | `door_l` | the door, all the way (65) | -50, 15 | -75 to -45, 5 to 20 |
  | `door_r` | the door, all the way (65) | 50, 15 | 45 to 75, 5 to 20 |
  | `battery` | the bonnet, 25 or more | 0, 65 from the front of the car | -60 to 60, 60 to 70 |
  | `carb` | the bonnet, all the way (55) | 75, 65 | 70 to 85, 64 to 67 |

  - The battery's bolts look straight up, so the camera has no side to count from and takes the one
    the player comes from. Give `WorkCamera.new` the car's `LookVector` as `out` there, and it counts
    from the front of the car.
  - The carburettor starts at the camera's limit of 75 (`MOST_SIDEWAYS`). Raise the limit to 85, and
    the player can use the whole range.
  - For a door the camera stands inside the cabin. It starts 5.3 studs away, and from more than 5.75
    a bolt gets hidden.
  - The numbers count for a small phone too, where the camera moves up the most (`Lower`). They come
    from sums on the grey test car, which has no seats and no dashboard, so look at them again when
    the Kettu gets those. Nobody has played them yet.
- **Two door models.** Roblox can't mirror a mesh, so the part type `door` has two models, `door_l`
  and `door_r`. A door on the car and its ghost take the one with the name of the slot. A loose door
  has no side: its record doesn't say one, and any door fits both slots (file 01, section 5.7). So
  either model will do for it, and it has to change when it goes on the other side. `door_l` in the
  slot `door_r` sits inside out and 0.275 studs too far out.
- **A door that changes sides** has to keep its Model, with the tag and the attributes. A part has one
  Model for its whole life, and the player's device waits for `At` to change on that one (`fit` in
  `PartClientService`). With a new Model the door goes on, but the player gets no sound and no Undo,
  and Work mode doesn't open. So change what is inside the Model, in `PutInSlot` of `_CarPart.luau`,
  between `breakJoint` and `setSolid`:
  1. Put in copies of the other model's pieces with their points, and destroy the old ones. Make the
     new `Door` the `PrimaryPart` and give it the old one's `Color`. Turn `CanTouch` off on the new
     pieces, as `CarPart.new` does. Give the Model the other one's name, so the code can tell which
     one it has.
  2. Set `Root`, `Mount`, `Hold` and `Solids` again from the new pieces. With the old `Solids` the
     fitted door would still collide.

  `show` is the last line of `PutInSlot`, so `At` changes after all of that. `Spare` and `Home` can
  stay: a lost door comes back loose, and a loose door may be either model.

  This comes from reading the code in `main` (9617cc1). Nobody has tried it, so try it in Play, and
  with streaming on too. Roblox promises only that the pieces a model starts with arrive together. New
  ones may reach the player after `At`, and then `fit` finds no door. `MeshPart:ApplyMesh` may get
  round that, because it changes the mesh and keeps the piece (not tried either).
- **Paint.** The meshes `Door` and `Bonnet` get their colour from their `Color`. They come in fox
  orange, the factory colour, `#D9641E`. The rust, the scratches and everything that isn't painted
  stay as they are in any colour (tried with blue).
- **A ghost** has to lose its pictures: clear `TextureID` and destroy the `SurfaceAppearance`. If it
  keeps them, the battery, the carburettor and the wheel show nothing of the ghost's own colour, and
  the doors and the bonnet only in their paint (tried).
- **Collisions.** Each mesh collides as its hull, a rough shape without holes. Dropped parts stay in
  one piece and come to rest on the ground (tried in Play). The rest is as Roblox makes it: not
  anchored, and `CanCollide`, `CanTouch`, `CanQuery` and `CastShadow` are on. File 04 wants most of
  that off while a part is fitted, which is up to the server.
- **Two meshes.** `Tyre` is welded to `Rim`, and `Glass` to `Door`, so another tyre can go on the same
  rim. The steel ring that you see from behind belongs to `Tyre`. Every new tyre needs it too, and a
  tyre that is shown without a rim needs a black hole instead.
- **Private files.** Asset privacy is on in the developer's account, so other people can't use these
  meshes and pictures in their games. Roblox's guide says that the owner's own games always can. They
  load in the owner's Studio, but no second player has seen them yet. If a part ever shows without its
  picture, or not at all, open the game in the Creator Dashboard, then **Configurations** and
  **Permissions**, and add the numbers under `meshes`, `pictures` and `texture_packs` in
  `assets.json`. Press **Add**, then **Save Changes**. The game keeps this permission for good.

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
picture. A new model on an old sheet needs a new upload of the sheet, and that gets a new number. The
saved parts keep the old picture, so every model of that sheet has to be put together again (steps 3
to 7 of "Getting a model into Roblox").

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
`wanted.json`, which is typed in from the list the developer checked, fits them onto the Kettu's body,
turns and lifts the wheels as far as the game does, and looks how a player holds them. The others make
the pictures.

With a few Studio windows open the graphics card has no room left, and Blender stands still before its
first picture. Put `DRAW_ON=cpu` in front of the command then, and it draws on the processor.

The bare body is not a finished model yet. These two lines show it in grey, with set 1 on it:

```
bash blender.sh -b --factory-startup -P look_shell.py -- <empty folder>
python sheet_shell.py <that folder>
```

To make a new part:

1. Write `part_<name>.py` with `build()` and `SURFACES`, like `part_battery.py`, and give it a room in
   `set_01_kettu.py`. The lines of the body are in `kettu_shape.py`, and every panel has to follow
   them. The first mesh in `build()` that isn't `Tyre` or `Glass` becomes the PrimaryPart and gets the
   points, so put the mesh with the bolts first.
2. Look at it while you work: `bash blender.sh -b --factory-startup -P look.py -- <model> <folder>`.
   For both doors, `<model>` is `door`.
3. Type its size, zero point, meshes, triangles, bolts, sheet and room into `wanted.json`.
   - `zero_point` is one of the five kinds in `zero_point()` in `check_models.py`. A new kind goes in
     there first.
   - A new slot goes into `wanted.json` and into `SLOTS` in `kettu_shape.py`. A second version of a
     part shares the slot that is there: give it a line like `"try_in": "battery"`, and it is tried on
     the car too.
   - `held` says how a player holds it: where its middle is, and where its own right and up look. It
     counts from the HumanoidRootPart, 3 studs above the ground: x is the player's right, y is up and
     z is behind them. The checker wants the part straight, in front of the player or beside them, at
     most 2.5 studs away, above the ground, and out of the view ahead.
   - Raise `triangles_at_most` under `car` by the limit of the new part. It is the limit for all parts
     together, and set 1 takes 3,332 of its 3,500. The whole Kettu may have about 12,000 (file 04,
     section 13.1).
4. The grey test car in `test_car.py` is the real body from `part_shell.py`, with simple blocks for the
   parts that have no model yet, such as the engine and the bumpers. Take away the block that stands
   where the new part goes. The place for the part itself has to be in the body.
5. Say in `VIEWS` in `pictures_01_kettu.py` from which three sides its pictures are taken. Give it a
   place in `ROW` there and a name in `NAMES` in `sheet.py`. For a new set, change `SET` in `sheet.py`
   too, or its pictures take the place of the old ones.

## Getting a model into Roblox

1. Show the developer the pictures, name every file, and wait for their yes. An upload stays in their
   account until they delete it, and Roblox makes a separate mesh there for each mesh in a model.
2. Upload with the Studio MCP's `open_cloud_invoke`, never with an API key. Studio's Assistant needs
   the permissions `asset:read` and `asset:write` and the upload folder for it, and only the
   developer gives those. The list of upload folders in `get_permissions` never showed ours, though
   all nine uploads worked, so don't ask the developer for more clicks because of it. Call it through a
   window with a published place open, because Roblox says no from an unsaved Baseplate. The place
   itself doesn't change.
   - POST `/assets/v1/assets`, one file for each call, with this `body` and
     `files: [{ "name": "fileContent", "path": "<the full path>" }]`:
     ```json
     { "request": { "assetType": "Image", "displayName": "...", "description": "...",
       "creationContext": { "creator": { "userId": "<the developer's>" } } } }
     ```
     A `.glb` has the type `Model`.
   - GET `/assets/v1/operations/<id>` with the id from the answer. It gives the number of the asset
     for `assets.json`.
   - GET `/assets/v1/assets/<number>` shows whether Roblox has approved it. Our pictures took 10 to 25
     seconds, and the models none.
3. Open a new empty Baseplate in a Studio window of your own. Put the uploaded models into a folder
   `Imports` in Workspace with `insert_asset`, each under the name of its file. After a new upload of a
   sheet, take all models of that sheet (their numbers are under `models` in `assets.json`).
4. In `scripts`, `python -X utf8 studio.py part <model> <model>` prints a piece of Luau. Run it in
   Studio with `execute_luau`. It puts each part together in `Workspace.Parts` and compares every mesh
   with its file. Copy the mesh numbers from its answer into `assets.json`. Do this once for each
   upload, and not to look at finished parts, because Studio stores a texture pack each time (see
   "Found out").
5. Do the same with `studio.py car`. It puts every part into its slot, a second version of a part too,
   and measures how far its corners are from their place on the car. A slot whose part isn't in
   `Workspace.Parts` says EMPTY. That is fine for the parts of older sets.
6. Do the same with `studio.py pack <model> <model>`. Then `studio.py save <file> <model> <model>`
   writes the parts into `rbxm`, out of any file that holds the answer, such as the chat's own log. It
   takes the newest answer for each part, and writes nothing when one is missing or was cut off. Then
   pack those parts again, fewer at a time.
7. From the top of the repo, run `lune run assets/models/scripts/check_rbxm.luau`. It compares the
   saved files with `points.json`, `assets.json` and `wanted.json`. If it says NO about a number that
   `assets.json` doesn't know, look at its other lines. When one of them names a mesh or a picture,
   the number from step 2 or 4 is missing or wrong in `assets.json`. Without such a line, the number is
   a texture pack: add it under `texture_packs`. A sheet whose old pack is still used by other saved
   parts keeps both, as a list: `"body": [<old>, <new>]`.
8. Close Studio without saving the place.

## Found out

About Roblox, from 22 December 2026:

- A `.glb` comes in at its right size, with one metre in the file as one stud, and it keeps every
  triangle. All nine meshes were off by 0.0001 studs at most.
- Roblox turns each mesh half around (180 degrees around up) on the way in. `studio.py` turns it
  back. On a part with two equal sides nobody would notice, so the script compares corners that have
  no twin on the other side.
- An uploaded model comes in as a Model with a Model `<mesh>_Node` for each mesh, and the MeshPart in
  that. It is grey and has no picture, because the pictures are files of their own.
- The textures look like the pictures from Blender. NORDIA can be read on the bonnet and the battery,
  and the glass is clear. In daylight the colours are a little lighter than in Blender, and the pale
  rims the most, so rust and dirt on light metal can be a bit stronger next time.
- Setting `CollisionFidelity` on a copy that isn't in the world yet does nothing, and no error says
  so. `AssetService:CreateMeshPartAsync` takes it as an option, and that works.
- A plain `TextureID` shows a see-through picture as if it were solid, so paint can't be recoloured
  that way. The picture has to be the `ColorMap` of a `SurfaceAppearance` with `AlphaMode` set to
  `Overlay`.
- When a script gives a part a `SurfaceAppearance`, Studio stores one more file by itself, a texture
  pack, in the account that is signed in. Its number goes into the saved part. `studio.py part` ran in
  two windows, and Studio made a new pack in each, though the picture was the same. Another one came
  when the parts arrived through a connected Rojo. So the account has at least three: 74444159709243,
  which the saved doors and bonnet use, and 86604848725678 and 115879335852258, which nothing uses.
- Studio's log doesn't say when it stores a texture pack. It has a line only when Roblox refuses one:
  "Rate limit exceeded for TexturePack uploads". So the logs can't tell how many there are, or whether
  a fresh connection with Rojo makes one. The only fresh connection with the doors and the bonnet was
  in the window that had stored their first pack, and a window takes its own pack again.
- Behind Roblox's own `Glass` material everything see-through vanishes, as the driving test found
  out. So our `Glass` is `SmoothPlastic` with `Transparency` 0.65.
- Roblox shows a face only from its front. A face that is wound the wrong way round is a hole. The
  painter and `check_models.py` stop at one, and the pictures show the hole too.
- Two faces on the same plane flicker, so the checker wants 0.015 studs between them.

About Rojo 7.7.1, from the code of its Studio plugin and the answers of its server:

- The server sends the same parts both ways, with the meshes and the number of the texture pack. The
  plugin can't fill in either by hand. So it builds every part without them first, then asks for whole
  copies and swaps them in. All copies come in one request, and if that fails, the parts stay as they
  are, without a message.
- When the line itself is new, that request also asks for `ReplicatedStorage`. That is most likely why
  it failed. On a fresh connection it asks only for the parts.
- So on a fresh connection the paint is without its number only for a moment, until the swap. Whether
  Studio stores a texture pack in that moment is what nobody has tried.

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
- The solver `EXACT` for cutting shapes lost the whole body at the rear wheel arch, without a message.
  `MANIFOLD` did all of it. `carve.py` looks after every cut whether the skin is still closed.
- Split a side into triangles before a cut only when its corners don't lie on one plane. The diagonals
  of flat sides left a face that was there twice.
- Blender's Python doesn't know Git Bash paths such as `/c/Users`. Give it `C:/Users`.
- Blender writes into a file that all its faces have two sides, unless the material hides their backs
  (`use_backface_culling`). The scripts do that.

## Not the same as in the design files

- File 01, section 14.1, says that the model of `door` is mirrored for the other side. Roblox can't
  do that, so there are two models. The front corners (`corner_front`) will need two as well.
- File 04, section 2, puts templates in ServerStorage. For the parts ReplicatedStorage is the better
  place, because the player's own device makes the ghosts ("For the coders" says how).
- The driver sits on the left. The design files don't say it, so it belongs in
  `Questions to decide.md`.
