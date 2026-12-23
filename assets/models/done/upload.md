# The upload to Roblox

All models of Phase 1 in few calls. The developer said yes to the look of every model, and on
23 December at 12:43 to the upload of exactly these files: "Yes, upload them".

`upload.sha256` has the fingerprint of each file. Before the first upload, run this in the folder `to-roblox`:
`sha256sum -c --quiet <repo>/assets/models/done/upload.sha256`. It prints nothing when every file is still the same.

## How far it is

**All 55 files are up and approved** (23 December, 13:20). The numbers are in `assets.json`; a ground picture is there as `ground_<name>`.
`ground/snow_trodden.png` was sent twice, because Roblox answered the first time with an error of its own. So a second copy of that one
picture may lie in the account, and nothing uses it.

**All 192 models are put together and saved** in `rbxm/`, one file each, and `check_rbxm.luau` says yes to all of it: 313 new meshes, at
most 0.0002 studs off, and every bolt of the Kettu touches its metal.

What the real upload showed:

- Studio made 4 new texture packs: `body_2`, `body_van`, `farm_things` and `village`. Their numbers are in `assets.json`.
- Studio sends such a pack by itself as soon as a picture is set on a `SurfaceAppearance`, and again after each other change to it. Roblox
  refuses two within two seconds ("Rate limit exceeded for TexturePack uploads"), and the model is then saved without its pack.
  The van and the bed had that. `studio.py` now sets the picture last. Because of the tries, the account may hold a few spare packs.
- A copy of a `SurfaceAppearance` that has its pack brings the pack along and sends nothing.
- **The saved files make no new packs.** In a second window all 18 painted surfaces kept the numbers of their packs, and Studio sent
  nothing. So each new window with the game is fine. Only `studio.py part` makes new ones.
- Played in the game with [pull request 112](https://github.com/Eimux420/cold-start/pull/112): no red line. Roblox writes a yellow line
  "No asset content representation found" for each plain picture, 13 so far, and shows the picture all the same.
- A `.rbxm` file is squeezed, and that can cut a number in two. So `check_rbxm.luau` looks at the text of it.

## In short

- **55 files, 20.6 MB**, in `C:\robloxGames\my roblox car\to-roblox`: 22 packs of models, 23 picture sheets and 10 ground pictures.
- One pack holds all models of one sheet. So it takes 55 uploads, and not 219. The biggest file is 1.2 MB.
- 186 models with 313 meshes are in the packs. Set 1 (wheel, battery, carburettor, two doors, bonnet) is in Roblox already
  and stays out, with its sheets `body`, `engine` and `wheel`. Nothing old is replaced.

## What is in the developer's account afterwards

| | Now | New | Afterwards |
|---|---|---|---|
| Models | 6 | 22 | 28 |
| Meshes. Roblox makes one for each mesh in a model | 9 | 313 | 322 |
| Pictures | 3 | 33 | 36 |
| Texture packs. Studio makes them by itself | 3 | 4 | 7 |
| **Together** | **21** | **372** | **393** |

- Only four sheets are see-through where the paint is, and need a `SurfaceAppearance`: `body_2`, `body_van`, `village`, and `farm_things` for the
  blanket of the bed. Everything else has a plain `TextureID`, which makes no texture pack.
- **4 is the least.** Studio makes a pack again in each new window, as set 1 showed. So do all of `studio.py part` in one window.
- **Nobody has tried what the ground pictures do.** They go on a `MaterialVariant` later. That could make up to 10 more packs.

## What the developer does

1. Say yes to these 55 files. Done.
2. Open Cold Start Staging. In Studio's Assistant, add the folder `C:\robloxGames\my roblox car\to-roblox` to the upload folders. Take only this one.
   `asset:read` and `asset:write` are allowed already, for Cold Start Staging.
3. Leave that Studio window open. Only the upload calls go through it. Everything after that happens in an empty Baseplate.

## The order

**First only number 1, as a test.** It is the smallest pack, it has five models in one file, and its boards have writing. So one sees at
once whether Roblox keeps the models apart, and whether something is mirrored. Upload both files, write their numbers into
`assets.json` (`pack_farm_signs` under `models`, `farm_signs` under `pictures`), `insert_asset` it as `pack_farm_signs`, and run
`studio.py part pack_farm_signs`. It must say five meshes, 0.0001 studs off at most. Then look at a picture of them.
**If that is wrong, stop.** Then only two files are in the account.

After that the rest from top to bottom, always the picture before its pack. The ground pictures come last.

| | Files | What it is | Models | Meshes | Size | Texture packs |
|---|---|---|---|---|---|---|
| 1 | `farm_signs.png`, `pack_farm_signs.glb` | The name boards, the "free farm" sign and the boards on the windows | 5 | 5 | 0.2 MB | - |
| 2 | `body_2.png`, `pack_body_2.glb` | The body of the Kettu | 1 | 2 | 1.0 MB | 1 |
| 3 | `body_van.png`, `pack_body_van.glb` | The outside of the Valko van | 1 | 17 | 0.9 MB | 1 |
| 4 | `cabin.png`, `pack_cabin.glb` | The Kettu's dashboard, heater and windscreen | 3 | 6 | 0.3 MB | - |
| 5 | `chassis.png`, `pack_chassis.glb` | The Kettu's front corners, rear axle, brakes and steering, and the wooden block | 6 | 9 | 0.4 MB | - |
| 6 | `engine_2.png`, `pack_engine_2.glb` | The engine, its stand and the front seats | 10 | 12 | 1.4 MB | - |
| 7 | `engine_3.png`, `pack_engine_3.glb` | What sits around the engine: alternator, starter, wires, lines | 12 | 15 | 0.6 MB | - |
| 8 | `farm_barn.png`, `pack_farm_barn.glb` | The barn, its doors, the gate and their snow | 7 | 9 | 0.8 MB | - |
| 9 | `farm_house.png`, `pack_farm_house.glb` | The house of the farm | 1 | 3 | 0.6 MB | - |
| 10 | `farm_things.png`, `pack_farm_things.glb` | What stands on the farm: workbench, stove, bed, boxes, lamps | 13 | 34 | 1.1 MB | 1 |
| 11 | `fittings.png`, `pack_fittings.glb` | The Kettu's bumpers, lights, cabin things, gearbox, exhaust, tank and tuning parts | 21 | 37 | 1.0 MB | - |
| 12 | `hills_winter.png`, `pack_hills_winter.glb` | The hills far away | 3 | 3 | 0.8 MB | - |
| 13 | `land_rocks.png`, `pack_land_rocks.glb` | Boulders and rock faces with their snow | 6 | 12 | 1.3 MB | - |
| 14 | `mirja.png`, `pack_mirja.glb` | Mirja, who runs the shop | 1 | 15 | 0.4 MB | - |
| 15 | `road.png`, `pack_road.glb` | Trees, snow banks, marker poles and the snow wall | 29 | 30 | 1.0 MB | - |
| 16 | `road_things.png`, `pack_road_things.glb` | The signs and the moose | 7 | 19 | 0.4 MB | - |
| 17 | `shop_food.png`, `pack_shop_food.glb` | The food in the shop | 6 | 6 | 0.3 MB | - |
| 18 | `shop_things.png`, `pack_shop_things.glb` | What stands in the shop, and its signs | 17 | 19 | 1.2 MB | - |
| 19 | `shop_walls.png`, `pack_shop_walls.glb` | The shop with its snow | 2 | 5 | 0.7 MB | - |
| 20 | `van_inside.png`, `pack_van_inside.glb` | The van's cabin and its wheel | 2 | 10 | 0.3 MB | - |
| 21 | `village.png`, `pack_village.glb` | The six houses, the church, lamps, fences and their snow | 25 | 36 | 1.2 MB | 1 |
| 22 | `village_things.png`, `pack_village_things.glb` | The job board, post boxes and other small things in the village | 8 | 9 | 0.9 MB | - |
| 23 | `hills_summer.png` | The hills in summer. The same three models wear it | - | - | 0.7 MB | - |
| 24 | `ground/asphalt.png`, `ground/forest_floor.png`, `ground/grass.png`, `ground/gravel.png`, `ground/ice.png`, `ground/peat.png`, `ground/sand.png`, `ground/snow_fresh.png`, `ground/snow_packed.png`, `ground/snow_trodden.png` | The ground, 10 pictures | - | - | 3.1 MB | not known |

## The steps after the upload

"Getting a model into Roblox" in `Models done.md` says how a call looks. `studio.py` takes the name of a pack and does all
models in it, or the name of one model:

1. `python -X utf8 studio.py part pack_road` prints Luau for `execute_luau`. Copy the mesh numbers from its answer into
   `assets.json`, under the name of the model: `"oilpump": {"Pump": ...}`.
2. `studio.py car` puts the Kettu together.
3. `studio.py pack pack_road`, then `studio.py save <log> pack_road`. The longest answer has about 40,000 characters. When it is cut
   off, name the models one by one.
4. `lune run assets/models/scripts/check_rbxm.luau`. It says NO for each model that is not saved yet.

What the parts are like then:

- Buildings, trees, the shop and the van let everything through, because the grey blocks stay for bumping. Their collision shape is `Box`.
- `Glow...` meshes have the material Neon. `Glass...` meshes are clear.
- What stands in the world has its pivot on its zero point, as `Shared/Models.luau` wants it. A part of the Kettu or the van has its
  place in `Mount`, and its pivot is the middle of its main mesh.
- `mirja` and `moose` have no welds, so that joints can move them. All other models are welded to their main mesh.
- Houses, van and bed have the colours of the pictures. The game sets `Color` for another one.
- The yellow and the lower part of `shocks_rear` move apart. Its bolts 3 and 4 are on `Lower`, but their points are in `Upper`.

## Tried, and not tried

- `pack_upload.py` packs, reads the files again and compares every corner, normal, picture place and triangle with the
  single files: 102,921 corners, all the same. It also noticed a file that was broken on purpose.
- `try_studio.luau` goes the whole way without Roblox: part, car, pack, save and `check_rbxm.luau`, with a stand-in for Studio. All 322
  meshes are at most 0.0001 studs off, all 64 places of the Kettu are filled, and 10,678 checks say yes.
- Not tried: the upload of a big pack. The one that is up has 5 meshes, and the biggest has 37.

To fill the folder again, empty it, and run `python pack_upload.py "C:\robloxGames\my roblox car\to-roblox"` in `scripts`.
