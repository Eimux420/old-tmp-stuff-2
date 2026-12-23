# Set 7: the rest of the Kettu

Lines for `Models done.md`. Branch `kettu-models-3`, spec `docs/specs/kettu-models-3.md`.

## For "Where we are"

Set 7 is made: 33 parts. Every slot of the Kettu in `Data/Parts.luau` has a model now. Nothing of it is in Roblox yet.

## For the table "The models"

| Model | Part id | Slot | Size | Meshes | Triangles, at most | Bolts |
|---|---|---|---|---|---|---|
| `bumper_front` | `bumper_front` | `bumper_f` | 5.64 x 1.60 x 0.52 | `Bumper` | 350 | 3 |
| `bumper_rear` | `bumper_rear` | `bumper_r` | 5.64 x 0.78 x 0.52 | `Bumper` | 240 | 2 |
| `headlights` | `headlights` | `headlights` | 4.79 x 1.14 x 0.42 | `Lamps`, `Lens`, `AmberLeft`, `AmberRight` | 580 | 4 |
| `rearlights` | `rearlights` | `rearlights` | 4.77 x 0.57 x 0.12 | `Lamps`, `Red`, `White`, `AmberLeft`, `AmberRight` | 180 | 4 |
| `wipers` | `wipers` | `wipers` | 3.93 x 0.36 x 0.45 | `Base`, `WiperLeft`, `WiperRight` | 230 | 2 |
| `wheel_steer` | `wheel_steer` | `wheel_steer` | 1.28 x 1.17 x 0.61 | `Wheel` | 320 | 1 |
| `radio` | `radio` | `radio` | 0.85 x 0.31 x 0.50 | `Radio`, `Case` | 140 | 2 |
| `seat_rear` | `seat_rear` | `seat_r` | 3.26 x 1.94 x 1.40 | `Seat` | 210 | 2 |
| `handbrake` | `handbrake` | `handbrake` | 0.34 x 0.46 x 1.14 | `Base`, `Lever` | 150 | 3 |
| `arb_front` | `arb_front` | `arb` | 3.16 x 0.15 x 0.47 | `Bar` | 320 | 4 |
| `skidplate` | `skidplate` | `skidplate` | 2.68 x 0.14 x 2.00 | `Plate` | 150 | 4 |
| `lightbar` | `lightbar` | `lightbar` | 3.40 x 0.55 x 0.38 | `Bar`, `Lens` | 820 | 4 |
| `rollcage` | `rollcage` | `seat_r`, in place of `seat_rear` | 4.38 x 3.95 x 1.70 | `Cage` | 620 | 12 |
| `brakelines` | `brakelines` | `brakelines` | 2.21 x 1.43 x 7.59 | `Lines` | 390 | 6 |
| `fuellines` | `fuellines` | `fuellines` | 0.39 x 1.37 x 9.65 | `Lines` | 300 | 4 |
| `fuelpump` | `fuelpump` | `fuelpump` | 0.30 x 0.18 x 0.33 | `Pump` | 240 | 2 |
| `alternator` | `alternator` | `alternator` | 1.11 x 0.75 x 0.46 | `Alternator`, `Belt` | 440 | 2 |
| `starter` | `starter` | `starter` | 0.36 x 0.48 x 0.57 | `Starter` | 220 | 2 |
| `clutch_stock` | `clutch_stock` | `clutch` | 0.55 x 0.55 x 0.18 | `Clutch` | 360 | 6 |
| `dist_stock` | `dist_stock` | `dist` | 1.70 x 1.27 x 2.14 | `Distributor`, `Wires` | 690 | 3 |
| `plugs` | `plugs` | `plugs` | 0.15 x 0.08 x 1.15 | `Plugs` | 290 | 4 |
| `exmani_stock` | `exmani_stock` | `exmani` | 0.45 x 1.25 x 1.85 | `Manifold` | 380 | 4 |
| `valvecover` | `valvecover` | `valvecover` | 0.36 x 0.34 x 1.53 | `Cover` | 180 | 4 |
| `waterpump` | `waterpump` | `waterpump` | 0.79 x 0.83 x 0.48 | `Pump`, `Fan` | 490 | 4 |
| `thermostat` | `thermostat` | `thermostat` | 0.42 x 0.24 x 0.29 | `Thermostat` | 140 | 2 |
| `loom` | `loom` | `loom` | 4.11 x 0.35 x 3.98 | `Loom` | 580 | 0 |
| `master_cyl` | `master_cyl` | `master` | 0.46 x 0.65 x 0.49 | `Cylinder` | 220 | 2 |
| `radiator` | `radiator` | `radiator` | 1.72 x 1.36 x 1.49 | `Radiator`, `Hoses` | 560 | 6 |
| `shocks_rear` | `shocks_rear` | `shocks_r` | 2.28 x 0.78 x 0.58 | `Upper`, `Lower` | 430 | 4 |
| `tank_40` | `tank_40` | `tank` | 2.37 x 0.45 x 1.68 | `Tank` | 340 | 4 |
| `exhaust_stock` | `exhaust_stock` | `exhaust` | 0.83 x 0.75 x 10.57 | `Exhaust` | 450 | 4 |
| `driveshaft` | `driveshaft` | `driveshaft` | 0.28 x 0.31 x 4.72 | `Shaft` | 310 | 4 |
| `gearbox_4` | `gearbox_4` | `gearbox` | 1.08 x 1.47 x 2.77 | `Gearbox`, `Lever`, `Boot` | 550 | 6 |

The car with every part on it, tuning parts too, has 22,780 triangles, and 23,194 with the roll cage in place of the rear seat.

## For "The texture sheets"

| Sheet | Size | Rooms (x, y, width, height in pixels) |
|---|---|---|
| `fittings.png` | 1024 x 1024 | `bumper_front` 0, 0, 512, 256. `bumper_rear` 512, 0, 256, 160. `headlights` 768, 0, 256, 256. `rearlights` 512, 160, 256, 96. `wipers` 768, 256, 256, 128. `wheel_steer` 320, 256, 256, 256. `radio` 576, 256, 192, 128. `seat_rear` 0, 256, 320, 256. `handbrake` 576, 384, 192, 128. `arb_front` 832, 768, 192, 128. `skidplate` 640, 896, 192, 128. `lightbar` 640, 768, 192, 128. `rollcage` 384, 768, 256, 256. `thermostat` 832, 896, 192, 128. `master_cyl` 768, 384, 256, 128. `radiator` 288, 512, 288, 256. `shocks_rear` 0, 896, 192, 128. `tank_40` 576, 512, 224, 256. `exhaust_stock` 800, 512, 224, 256. `driveshaft` 0, 768, 192, 128. `gearbox_4` 0, 512, 288, 256. |
| `engine_3.png` | 1024 x 1024 | `brakelines` 256, 512, 256, 192. `fuellines` 0, 512, 256, 192. `fuelpump` 768, 256, 160, 192. `alternator` 256, 0, 256, 256. `starter` 320, 256, 224, 192. `clutch_stock` 544, 256, 224, 256. `dist_stock` 512, 0, 256, 256. `plugs` 928, 256, 96, 192. `exmani_stock` 0, 256, 320, 256. `valvecover` 768, 0, 256, 256. `waterpump` 0, 0, 256, 256. `loom` 512, 512, 256, 256. The lower quarter and more is free, for the tuning parts of the engine |

## For "Places on the body"

No part of that table is missing any more. The front indicators came with `headlights`, and the number plates (KTU-327) with the two
bumpers. The pedals still belong to no part.

## For "Building and checking"

- `fitting.py` has what these parts share. Draw a part where it sits on the car, in the car's own places. `at_home` moves it to its slot.
- The zero point `"in its place"` in `wanted.json` means that: the slot decides, and the checker only looks at the fit.
- `python pictures_01_kettu.py` has two new kinds: `whole` (the finished car from the front, from behind and open) and `near` (the
  engine bay, the cabin and the car from below).
- `FREE_VIEWS` is 0.08 now. It was 0.10. The spec says why.

## For "Found out"

- Two faces that look the same way need 0.015 studs between them. A plate on a plate is safest when one is wider by 0.02 on each side.
- When a player can't see a bolt, count which part hides it before moving it. With the distributor it was its own body, so the bolt
  went to the front side.
- A belt or a wire that turns a little at each bar looks smoother, and flickers less, when bars that are nearly straight become one.

## The upload list for the whole Kettu

**59 files: 53 models and 6 picture sheets, 4.6 MB together.** All are in `assets/models/upload`. The developer said yes to the shape and the
paint of the whole car (23 December, 12:15, pictures 34 and 35). **The upload still needs a yes of its own.**

- **Nothing old is replaced.** The nine files of set 1 are in Roblox already and stay as they are: `wheel_steel`, `battery_std`, `carb_single`,
  `door_l`, `door_r` and `bonnet_steel`, with the sheets `wheel`, `engine` and `body`. The Kettu needs them too, so they are not sent again.
- Roblox makes a mesh of its own for each mesh in a model. That is 81 more things in the account. Studio also makes about one texture
  pack for each sheet, by itself.
- An upload stays in the account until the developer deletes it.
- Two of the 53 are no car parts: `block_wood` and `engine_stand`. Four are for tuning and can wait: `rollcage`, `lightbar`, `skidplate` and
  `arb_front`. They share their sheet with other parts, so the sheet goes up anyway.
- The van and the farm are not in this list.

### Picture sheets

| File | What it is | Replaces |
|---|---|---|
| `body_2.png` | The picture for the body | nothing |
| `chassis.png` | For suspension, rear axle, brakes, steering and the wooden block | nothing |
| `cabin.png` | For dashboard, heater and windscreen | nothing |
| `engine_2.png` | For the engine and the front seats | nothing |
| `fittings.png` | For the outside, the cabin and what is under the car | nothing |
| `engine_3.png` | For what sits around the engine | nothing |

### Models: the body (1)

| File | What it is | Replaces |
|---|---|---|
| `kettu_shell.glb` | The body with its rear and side windows | nothing |

### Models: the parts of the first day (9)

| File | What it is | Replaces |
|---|---|---|
| `corner_front_r.glb` | Front suspension and brake, right | nothing |
| `corner_front_l.glb` | Front suspension and brake, left | nothing |
| `axle_rear.glb` | Rear axle with its springs | nothing |
| `brakes_rear.glb` | Rear brakes | nothing |
| `rack.glb` | Steering rack with the steering column | nothing |
| `heater.glb` | Heater | nothing |
| `dash.glb` | Dashboard with the dials | nothing |
| `windscreen.glb` | Windscreen, with its cracks | nothing |
| `block_wood.glb` | The wooden block the car stands on. No car part | nothing |

### Models: the engine and the front seats (10)

| File | What it is | Replaces |
|---|---|---|
| `block_1300.glb` | Engine block with the crankshaft | nothing |
| `pistons_1300.glb` | The four pistons | nothing |
| `cam_stock.glb` | Camshaft and the cover of its chain | nothing |
| `oilpump.glb` | Oil pump | nothing |
| `oilpan.glb` | Oil pan | nothing |
| `headgasket.glb` | Head gasket | nothing |
| `head_1300.glb` | Cylinder head | nothing |
| `seat_front.glb` | Front seat, left | nothing |
| `seat_front_r.glb` | Front seat, right | nothing |
| `engine_stand.glb` | The stand for building the engine. No car part | nothing |

### Models: the rest of the car (33)

| File | What it is | Replaces |
|---|---|---|
| `bumper_front.glb` | Front bumper with the grille and the number plate | nothing |
| `bumper_rear.glb` | Rear bumper with the number plate | nothing |
| `headlights.glb` | Headlights and front indicators | nothing |
| `rearlights.glb` | Rear lights | nothing |
| `wipers.glb` | Wipers | nothing |
| `wheel_steer.glb` | Steering wheel | nothing |
| `radio.glb` | Radio | nothing |
| `seat_rear.glb` | Rear seat | nothing |
| `handbrake.glb` | Handbrake | nothing |
| `arb_front.glb` | Front anti-roll bar (tuning) | nothing |
| `skidplate.glb` | Skid plate under the engine (tuning) | nothing |
| `lightbar.glb` | Four lamps for the roof (tuning) | nothing |
| `rollcage.glb` | Roll cage (tuning) | nothing |
| `brakelines.glb` | Brake lines | nothing |
| `fuellines.glb` | Fuel lines | nothing |
| `fuelpump.glb` | Fuel pump | nothing |
| `alternator.glb` | Alternator with its belt | nothing |
| `starter.glb` | Starter motor | nothing |
| `clutch_stock.glb` | Clutch | nothing |
| `dist_stock.glb` | Distributor with the wires and the coil | nothing |
| `plugs.glb` | The four spark plugs | nothing |
| `exmani_stock.glb` | Exhaust manifold | nothing |
| `valvecover.glb` | Red valve cover | nothing |
| `waterpump.glb` | Water pump with the yellow fan | nothing |
| `thermostat.glb` | Thermostat | nothing |
| `loom.glb` | Wiring loom with the fuse box | nothing |
| `master_cyl.glb` | Brake master cylinder | nothing |
| `radiator.glb` | Radiator with its hoses | nothing |
| `shocks_rear.glb` | Rear shocks | nothing |
| `tank_40.glb` | Fuel tank | nothing |
| `exhaust_stock.glb` | Exhaust | nothing |
| `driveshaft.glb` | Drive shaft | nothing |
| `gearbox_4.glb` | Gearbox with the gear lever | nothing |

### What the developer has to do

1. Say yes to this list in the chat, or name the files that wait.
2. Have Studio open and be signed in, with a place open that was published before. The place does not change.
3. Studio's Assistant needs two permissions, `asset:read` and `asset:write` (uploading and updating assets), and one upload folder, the
   `upload` folder of this branch. Only the developer can give them. **The notes do not say which buttons that takes**, so the chat
   that uploads looks first and then names them. The upload of set 1 worked on 22 December, so the two permissions may
   still be on. The list of folders in `get_permissions` never showed ours, though all nine uploads worked, so nobody needs
   to click more because of that list.

Send one small file first, such as `oilpump.glb`. If it works, send the rest. The steps are in `Models done.md` under "Getting a model into Roblox".
