# Models done

The finished models of Cold Start, how to use them in the game, and how to build more.

## Where we are

| Set | Branch | Models | State |
|---|---|---|---|
| 1, first Kettu parts | `kettu-models-1` | wheel, battery, door (left and right), carburettor, bonnet | finished and uploaded, saved in `rbxm`. Not in the game yet |
| 2, the bare body | `kettu-body` | the shell with its rear and side windows | painted. The shape, the paint and the upload each wait for the developer's yes. Not in Roblox yet |
| 3, the parts of the first day | `kettu-models-2b` | front corner (left and right), rear axle, rear brakes, steering rack, heater, dashboard, windscreen, wooden block | painted. The shapes, the paint and the upload each wait for the developer's yes. Not in Roblox yet |
| 4, the Valko van | `van-model` | `van_body`, `van_inside`, `van_wheel` | painted. The shape, the paint and the upload each wait for the developer's yes. Not in Roblox yet |
| 5, the engine and the seats | `engine-models` | block, pistons, camshaft, oil pump, oil pan, head gasket, cylinder head, engine stand, front seat (left and right) | painted. The shapes, the paint and the upload each wait for the developer's yes. Not in Roblox yet |
| 6, the farm | `farm-models` | barn, house, gate, all that stands in them, and what an empty farm has. The list is in `docs/specs/farm-models.md` | painted. The shapes, the paint and the upload each wait for the developer's yes. Not in Roblox yet |

What was decided is in `docs/specs/kettu-models-1.md`, `kettu-body.md`, `kettu-models-2b.md`, `van-model.md`,
`engine-models.md` and `farm-models.md`, and the pictures are in `pictures`.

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
| `kettu_shell` | none, it is the car itself | none | 5.68 x 4.31 x 14.08 | `Shell`, `Glass` | 1,762 | 0 |
| `corner_front_l` | `corner_front` | `corner_fl` | 1.29 x 2.20 x 1.02 | `Strut`, `Hub` | 574 | 5 |
| `corner_front_r` | `corner_front` | `corner_fr` | 1.29 x 2.20 x 1.02 | `Strut`, `Hub` | 574 | 5 |
| `axle_rear` | `axle_rear` | `axle` | 3.91 x 0.74 x 2.61 | `Springs`, `Axle` | 344 | 4 |
| `brakes_rear` | `brakes_rear` | `brakes_r` | 4.69 x 0.90 x 0.90 | `Drums` | 236 | 4 |
| `rack` | `rack` | `rack` | 3.58 x 1.87 x 3.57 | `Rack` | 400 | 4 |
| `heater` | `heater` | `heater` | 1.64 x 0.60 x 0.74 | `Heater` | 176 | 4 |
| `dash` | `dash` | `dash` | 4.57 x 0.77 x 0.96 | `Dash`, `Gauges` | 228 | 2 |
| `windscreen` | `windscreen` | `windscreen` | 4.69 x 1.44 x 0.99 | `Seal`, `Glass`, `Cracks` | 150 | 0 |
| `block_wood` | none, it is no car part | `stand_fl`, `stand_fr`, `stand_rl`, `stand_rr` | 1.20 x 0.62 x 0.90 | `Wood` | 48 | 0 |
| `block_1300` | `block_1300` | `block` | 1.84 x 1.01 x 2.39 | `Block`, `Crank` | 894 | 3 |
| `pistons_1300` | `pistons_1300` | `pistons` | 0.54 x 0.60 x 1.32 | `Pistons` | 496 | 8 |
| `cam_stock` | `cam_stock` | `cam` | 0.69 x 0.80 x 1.77 | `Cover`, `Camshaft` | 472 | 4 |
| `oilpump` | `oilpump` | `oilpump` | 0.33 x 0.35 x 0.68 | `Pump` | 188 | 3 |
| `oilpan` | `oilpan` | `oilpan` | 0.84 x 0.50 x 1.57 | `Pan` | 228 | 7 |
| `headgasket` | `headgasket` | `gasket` | 0.64 x 0.03 x 1.57 | `Gasket` | 194 | 0 |
| `head_1300` | `head_1300` | `head` | 0.66 x 0.58 x 1.58 | `Head` | 620 | 8 |
| `seat_front` | `seat_front` | `seat_d` | 1.61 x 2.65 x 2.25 | `Seat` | 388 | 4 |
| `seat_front_r` | `seat_front` | `seat_p` | 1.61 x 2.65 x 2.25 | `Seat` | 388 | 4 |
| `engine_stand` | none, it is no car part | none | 1.86 x 2.41 x 2.08 | `Stand` | 340 | 0 |

All parts of set 1 together, with four wheels and two doors, are 3,332 triangles, and 5,094 with the body.
With set 3 on it too, the car has 7,776, and with the engine and both seats 11,644. The four blocks and the engine stand are
not counted in that.

## For the coders

Take the finished parts from `rbxm`. Each file is one Model with its pictures, paint, welds and points
in it, so there is nothing to set up. No place has them yet. In `places/main/default.project.json`,
one more line in the block `ReplicatedStorage`, beside `Packages`, brings them in:

```json
"Models": { "$path": "../../assets/models/rbxm" }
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
"Models": {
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

### When the parts of the first day come

- **What moves.** `Hub` steers and goes up and down with its front wheel. `Axle` and the whole of
  `brakes_rear` go up and down with the rear wheels. `Strut` and `Springs` stay on the body. In the Model
  `HubWeld` and `AxleWeld` hold the moving mesh, so the driving car puts a joint in their place. In the file
  all of them are where they are at the car's normal height. The spring and the damper are in `Strut`, so they
  stand still while the wheel moves.
- **What comes off first.** The bolts of `brakes_rear` show only when the rear wheels are off. Those of
  `axle_rear` show only from below. The two lower bolts of a front corner are in the engine bay.
- **Extra points.** `rack` has `Wheel`, the place of the steering wheel, and it looks along the column at the
  driver. `dash` has `Speed`, `Revs`, `Temperature` and `Fuel`, the middles of the gauges, for the needles.
  Temperature and fuel share the small gauge. A needle points straight up in the middle of its scale. `Speed`
  goes from 0 to 160 and `Revs` from 0 to 6 (in thousands), each from 130 degrees left of up to 130 right of
  it. `Temperature` goes from C to H, 60 degrees to each side of up, and its last fifth is red. `Fuel` hangs
  in the lower half, from 0 on the left to 1 on the right, 60 degrees to each side of straight down.
- **Radio.** The dashboard has an empty frame with three wires for `radio`. The radio has to cover it: 0.88 x
  0.19 studs, around x 0 and y 2.57.
- **Windscreen.** `Cracks` is the broken glass. Hide it for a new windscreen.
- **Wooden blocks.** Their places are under `stands` in `points.json`. They carry the frame while no wheel is
  on. When the wheels are on, the car stands on those, so take the blocks away.

### When the body comes

The body will take the place of the block car in `buildStandInKettu.luau`. It is a little different, so
these things change with it:

- **Place.** `Mount` of `kettu_shell` is the car's zero point: on the ground, in the middle between the four
  wheels. All slots in `points.json` count from there.
- **Collisions.** `Shell` and `Glass` have `CanCollide` and `CanQuery` off, because the rough shape that Roblox
  makes of the body is one solid block without a cabin. The car keeps simple blocks of its own for that. The
  model has no `Hold`, because nobody carries it.
- **Paint.** `Shell` gets its colour from its `Color`, like the doors and the bonnet.
- **Seats.** Leave the block car's numbers behind. Its seats end at y 1.35, and the roof is at y 4.80
  inside, so heads would go through it. A seat may end at y 1.10 at the most. A front seat has room from
  x 0.60 to 2.15, so make it 1.5 wide around x 1.38. The rear places are at x 1.0 and z 2.4. In Roblox's
  own sitting pose the arms go through the doors and the legs through the floor, so the car needs a pose
  of its own. All of this counts on a head that ends 3.5 to 3.7 studs above the seat. Nobody has measured
  that yet, so try it with a real player first.
- **Eyes in the back.** Keep them at x 1.15 or further in. From further out, the wall comes nearer than
  0.5 studs at the edge of a wide phone screen. Some phones don't draw what is that near
  (`Camera.NearPlaneZ`), so the player would look out through the wall.
- **Wheels.** `WheelRig.Update` shows a wheel as high as its spring lets it go, also past the bump stop.
  From 0.32 studs up the tyre is in the wheel arch. With `math.min(contacts[index].Compression, 0.08)`
  there, the same 0.08 m as `BumpTravel`, the wheel you see stays out of it, and the car drives as before.
- **Wooden blocks.** On the first day the car stands on four of them. When they lie all the way under the
  sills, the car seems to float. From x 1.6 to 2.8, around z 2.35 and -2.35, a player sees them. So `stands`
  puts them there.
- **Driving camera.** From straight behind and 8 studs up, the tail hides all four wheels. They show from
  15 degrees to the side, or from 4 studs up.
- **Hulls.** The body reaches from z -6.74 to 7.35 and down to y 0.62. `HullLow` reaches from z -7.05 to
  7.05 and down to y 0.80.
- **Shadows.** `Shell`, the doors and the tyres throw the car's shadow. `Glass` and the small parts don't
  (`docs/specs/light-settings.md`).

## Places on the body

Where the parts that still come go on it, in studs from the car's zero point. Of a pair it is the right
one. All of it was measured with plain blocks, so try each finished part again.

| Part | Its room | Its bolts |
|---|---|---|
| `corner_front` | The spring under the tower can be 0.40 thick, around x 1.68, between the arch and the wheel at full lock | On the tower, x 1.86, y 2.62, 0.30 around its middle. The two lower ones on the frame rail at y 0.8 |
| `rack` | x -1.0 to 1.0, y 0.65 to 0.90, z -4.22 to -4.02, behind the beam. Its rods go through the rails, so it needs a rubber boot on each side to hide that | On the beam |
| `axle_rear` | A tube 0.4 thick goes through the slots in the wheel arches and has room for its way up and down. Its middle can be 0.45 around when it stands still, and 0.38 when it moves with the wheels. The springs go at x 1.5, z 3.6 to 6.2 | At both ends of the springs |
| `shocks_rear` | Up to y 1.72 | Under the floor there |
| Engine | 0.70 is free on each side of a block that is 0.64 wide. The deep end of `oilpan` goes behind the beam, z -4.2 to -3.1 | Mounts on the rails, y 1.15, x 1.02 to 1.40, best at z -3.1 or -4.8. The third on the beam, y 0.86 |
| `gearbox_4` | 0.64 wide and up to y 1.30, back to z -1.65. Behind that 0.4 wide and up to y 1.18 | On the engine |
| `driveshaft` | 0.28 thick around y 1.0. It stands still while the axle moves, because its rear end can go up by only 0.05 | On the gearbox and the axle |
| `radiator` | x -0.95 to 0.95, y 1.15 to 2.60, z -6.25 to -5.95. It can stand on the lower ledge, y 1.15 | On the ledge over the grille's window, y 2.46, z -6.42 to -6.30 |
| `master_cyl` | x -1.38 to -0.95, y 2.0 to 2.45 on the wall behind the engine | On that wall |
| `loom` | On the ledges beside the bay, y 2.46, x 1.40 to 2.24 | |
| `heater` | x -0.60 to 0.60, y 1.65 to 2.30, z -2.0 to -1.4, over the tunnel | On the front wall |
| `dash` | 4.6 wide, up to y 2.95 at z -2.0. With its lower edge at y 2.40 the legs have room | On the front wall |
| `handbrake`, gear lever | On the tunnel, y 1.32, 0.88 wide | On the tunnel |
| `seat_rear` | 3.36 wide, on the pan at y 0.95, z 2.47 to 3.45. The tunnel stands out of the pan by 0.37 between x -0.53 and 0.53, so the seat needs a hump there, up to y 1.36. Two players side by side are 4 studs wide, and there is room for that only up to z 2.90, so the back of the seat has to reach that far forward | On the pan |
| `windscreen` | A hole from y 3.22 to 4.68, 4.71 wide below and 4.13 above, in a wall that is 0.13 thick | |
| `wipers` | The strip under the windscreen, y 3.2, z -2.23 to -1.95. The open bonnet doesn't reach it | On the strip |
| `headlights` | Holes of 0.385 around x 1.98, y 2.17, back to z -6.45 | In the corners of a square rim of at most 0.86 |
| `rearlights` | A recess of 0.94 x 0.60 around x 1.93, y 2.25, 0.06 deep | In the recess |
| `bumper_front` with the grille | y 1.02 to 1.36, at most 0.20 out from z -6.74. The grille goes into the recess, y 1.74 to 2.60 | On the flat front |
| `bumper_rear` | y 1.02 to 1.36, at most 0.18 out from z 7.35 | On the flat back |
| `tank_40` | x -0.92 to 1.68, y 0.74 to 1.16, z 5.20 to 6.95 | Under the floor of the boot |
| `exhaust_stock` | The silencer beside the tank, x -1.60 to -1.10. The pipe under the floor, 0.17 thick, which leaves 0.44 to the ground | Under the floor |
| `rollcage` | The hoop at z 2.0, its feet at x 2.0 on the floor, up to y 4.7. The rear feet on the wheel arches, y 2.48 | On the floor and the arches |
| `lightbar` | The roof over the windscreen, 3.4 wide, z -0.6 to -0.2 | On the roof |
| `skidplate`, `arb_front` | Under the rails, y 0.62. The plate from z -5.4 to -2.7, the bar at z -5.3 | On the rails |

No part of the catalog has the pedals, the front indicators or the number plates. The body has flat room
for all of them, so somebody has to decide which part brings them.

## The texture sheets

Models share sheets, so that a phone loads few pictures. Each model has its own room on its sheet,
and the free places are for later models. The next body panels need a sheet of their own. List it in
`SHEETS` in `set_01_kettu.py` and in `sheets` in `wanted.json`. Its name has to start with `body`,
like `body_3`, or the checker says no.

| Sheet | Size | Rooms (x, y, width, height in pixels) |
|---|---|---|
| `wheel.png` | 256 x 256 | `wheel_steel` all of it |
| `engine.png` | 512 x 512 | `battery_std` 0, 0, 216, 232. `carb_single` 216, 0, 296, 312 |
| `body.png` | 512 x 512, see-through | `door_l` and `door_r` 0, 0, 512, 232. `bonnet_steel` 0, 232, 512, 280. It is full |
| `body_2.png` | 1024 x 1024, see-through | `kettu_shell` all of it |
| `chassis.png` | 512 x 512 | `corner_front` 0, 0, 288, 288. `axle_rear` 288, 0, 224, 288. `brakes_rear` 0, 288, 160, 224. `rack` 160, 288, 208, 224. `block_wood` 368, 288, 144, 224. It is full |
| `cabin.png` | 512 x 512 | `dash` 0, 0, 512, 312. `heater` 0, 312, 224, 200. `windscreen` 224, 312, 96, 96. The rest is free |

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

The first line builds every file in `upload` in about a minute. With `-- ../upload body_2` behind it, it builds
only the models on that sheet. A file that differs only in the version of Blender's exporter stays as it is,
because the models in Roblox were made from it. The second measures them against
`wanted.json`, which is typed in from the list the developer checked, fits them onto the Kettu's body,
turns and lifts the wheels as far as the game does, and looks how a player holds them. The others make
the pictures.

With a few Studio windows open the graphics card has no room left, and Blender stands still before its
first picture. Put `DRAW_ON=cpu` in front of the command then, and it draws on the processor.

These two lines show the body with the parts on it. Without `painted` it is grey, straight from its script.
With `day` as well, the second line makes the sheet of the first day:

```
bash blender.sh -b --factory-startup -P look_shell.py -- <empty folder> painted
python sheet_shell.py <that folder> painted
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
     together, and the sets 1 to 3 take 7,776 of its 8,700. The whole Kettu may have about 12,000 (file 04,
     section 13.1).
   - `set` is the number of its set. The pictures show only the newest one.
   - `moves` names the meshes that go with the wheels, `off_first` the parts that hide its bolts, and
     `from_below` says that the player lies under the car for them.
   - `goes_through` has the boxes, from the part's zero point, where a rod may go through metal. Keep them
     small, because the checker doesn't look for faults in there.
4. The grey test car in `test_car.py` is the real body from `part_shell.py`, with simple blocks for the
   parts that have no model yet, such as the engine and the bumpers. Take away the block that stands
   where the new part goes. The place for the part itself has to be in the body.
5. Say in `VIEWS` in `pictures_01_kettu.py` from which three sides its pictures are taken. Give it a
   place in `ROW` there and a name in `NAMES` in `sheet.py`. For a new set, change `SET` there
   and `NUMBER` in `sheet.py`, or its pictures take the place of the old ones.

## Getting a model into Roblox

Since 23 December the models go up in packs, one for each sheet. `done/upload.md` has the files and their order. In the steps below
a pack counts as a model: `studio.py` takes its name.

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

- A star of cracks around a hole looks like a gunshot, and four spokes in a ring like a sign of hate. Two
  helpers saw that in the pictures of set 3. So the windscreen tears from its upper edge, and the heater's
  fan has five spokes.
- A hinge line has to lie on the outermost edge of the panel. The bonnet first turned around a line
  2 cm lower, and its rear edge went into the body.
- An edge that bends a little (a bevel of 0.05) looks far better than a sharp one, because its
  lighter line in the texture meets the light.
- A bolt that no player can reach is useless, so the checker looks at each one from 144 sides. The
  carburettor's bolts had to move outwards for it.
- Both halves of the body share their pixels. So a part that is only on one side, like the petrol cap, must not
  throw its painted shadow on the body, and spots near the middle of the roof make a butterfly. Scratches in
  the middle of the boot lid made a smiling face, so near the middle the photo's marks fade out.
- The front of the nose's inner wall looks to the back like the tail does, and both lay on the same pixels.
  It cut the boot's lock in half. So `carve.py` gives the front and the back of the car their own.
- Text needs about 100 pixels for a stud before it can be read. On the bonnet, with 60, the badge
  gets a bigger scale (`sizes` in `build()`).
- The grain of a photo has to be weak on cast metal. At full strength the manifold looked like
  concrete.
- The rude check found two things that nobody had meant: a bolt that stood upright on a short wedge,
  and round chips in the paint that looked like bullet holes. Flat bolt heads and flakes without an
  even shape are fine.
- Big flat panels need crisp edges. With soft edges up to 35 degrees, as the small parts have them, the
  roof and the sides of the body got dark wedges that follow single triangles. So the body names its
  round surfaces in `soft` (in `build()`), and all its other edges are crisp from 10 degrees on.
- Two lines of the body that nearly meet leave splinters, narrow faces that look like a tear in the metal
  from close by. The foot of the windscreen post had them beside the bare door frame. `carve.py` stops
  now when it finds one, and says where it is.
- The driving camera on a small phone shows a gap of 0.03 studs as a row of dots. The gap around the boot
  lid is 0.06 wide, and it shows as a line.
- A body can look closed and still let light through beside a door, from one single side.
  `check_models.py` measures how deep each gap goes in and says no from 0.7 on.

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
