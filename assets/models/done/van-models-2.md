# Lines for `Models done.md` from `van-models-2`

## Where we are

Set 12, the tools: so far one, the adjustable wrench (`wrench`). Painted and checked. Not in Roblox yet.

Set 4, the van: `van_body` has new housings over the front wheels (`housing()` in `part_van_body.py`, painted by `paint_mat`).
`van_inside` has new painted dials (`paint_gauges` in `paint_van.py`), with KM/H on the right. Only its picture changed.
Painted and checked. The ones in Roblox are still the old ones.

## The upload

Five files, 1.26 MB together, in `to-roblox-2\model-maker\` next to the repo's folder. The
developer said yes to them on 27 December 2026, and the tester chat uploads them. Nothing is uploaded yet.

| File | Bytes | What it is | In Roblox today |
|---|---|---|---|
| `body_van.png` | 804,650 | The paint of the van's body, doors and glass | An older picture (`body_van`), and a texture pack made from it |
| `pack_body_van.glb` | 146,764 | All 17 meshes of `van_body` | An older pack (`pack_body_van`) |
| `van_inside.png` | 233,304 | The paint of the van's inside, with the new dials | An older picture (`van_inside`) |
| `tools.png` | 61,066 | The wrench's paint | Nothing, it is new |
| `pack_tools.glb` | 15,428 | The wrench, one mesh | Nothing, it is new |

The other 52 files that `pack_upload.py` makes are the same, byte for byte, as those of 23 December.

What changes in the finished models after that:

- `van_body`: all 17 meshes get new numbers, because a new shape moves everything on the sheet. The 12 that wear the sheet get
  its new picture and texture pack. Its mesh names, points and size stay.
- `van_inside`: its 8 meshes keep their numbers and get the new picture. `van_wheel` stays as it is.
- `wrench`: new, one mesh.

`packs.json` knows the wrench now. Packing also wanted to give the band of `marker_pole` another white (`FAF6DC`), which stands in
`pack_upload.py`. The finished pole was saved with `FFE9C4`, so its line stays as it was.

## The texture sheets

| Sheet | Size | Rooms (x, y, width, height in pixels) |
|---|---|---|
| `tools.png` | 256 x 256 | `wrench` all of it. A second tool needs a sheet of its own, or this one goes up again |

## Building and checking

```
bash blender.sh -b --factory-startup -P set_12_tools.py
bash blender.sh -b --factory-startup -P check_tools.py
bash blender.sh -b --factory-startup -P pictures_12_tools.py -- <empty folder> [view,view]
python sheet_tools.py <that folder>
```

The cab's housings and its dials, before and now:

```
bash blender.sh -b --factory-startup -P pictures_04_cab.py -- <empty folder> [view,view]
python sheet_cab.py <folder with the old pictures> <folder with the new ones>
```

- The view `feet` stands exactly where the developer's picture of 24 December was taken. For the old pictures, put the old
  `van_body.glb` and `body_van.png` into a copy of `upload/`, with copies of `scripts/` and `textures/` beside it.
- The dials lie where the game draws its own (`dialPanel.luau`, so far on the branch `van-speed-dial`), with the same shares of
  the panel. Whoever moves one there moves it in `DIALS` or `LIGHTS` too.
- `mat` is a surface of its own, so it has its own size on the sheet. At 1.2 it still costs the other surfaces nothing.
- A bend of just 30 degrees is an edge for the painter on some sides and none on others. So the round edge bends by 28, 33 and 28.
- Each takes less than 20 seconds. The numbers for the checker are in `wanted_tools.json`: the wheel nut, and how the game holds a tool.
- `tools_points.json` gives `Mount` an `out`, like a bolt point: minus z looks out of the bolt at the player.
- `studio.py` and `check_rbxm.luau` know the points lists by name. Before the wrench can be put together in Studio, `tools_points`
  has to go into both lists (`LISTS` in `studio.py`, and the table at the top of `check_rbxm.luau`). `try_studio.luau` stops at
  the wrench without that, and goes through with it: 193 models, all 11,516 checks say yes.
