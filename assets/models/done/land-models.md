# Lines for `Models done.md` from `land-models`

## The models

| Model | Set | What |
|---|---|---|
| `boulder_1` to `boulder_4`, `rock_face_1`, `rock_face_2` | 9 | Rocks, each with the meshes `Rock` and `Snow`, on the sheet `land_rocks` |
| `hills_1` to `hills_3` | 9 | Far ridges, one mesh `Hills`, with `hills_winter` or `hills_summer` |

The land itself is no model but the file `upload/land.json`. All about it is in `docs/specs/land-models.md`.

## The texture sheets

| Sheet | Size | Rooms (x, y, width, height in pixels) |
|---|---|---|
| `land_rocks.png` | 1024 x 1024 | `boulder_3` 0, 0, 400, 352. `boulder_4` 400, 0, 624, 352. `boulder_1` 0, 352, 208, 288. `boulder_2` 208, 352, 304, 288. `rock_face_1` 512, 352, 512, 288. `rock_face_2` 0, 640, 1024, 384. It is full |
| `hills_winter.png`, `hills_summer.png` | 1024 x 512 | One strip of 170 pixels for each ridge |

## Building and checking

In `assets/models/scripts`. Only the lines with `blender.sh` need Blender. `python` is the one in `tools\py312`.

```
bash blender.sh -b --factory-startup -P set_09_land.py
python hills_shape.py
python ground_paint.py
python land_file.py
python check_land.py
bash blender.sh -b --factory-startup -P pictures_09_land.py -- <empty folder>
python sheet_land.py <that folder>
```

- `land_today.py` has the sums of the grey map, `land_shape.py` the new hills, `land_places.py` the places of the rocks and the far hills.
- After a change of `land_shape.py` or `land_places.py`, run `land_file.py` again, or the checker says no.
- `check_land.py shape`, `look`, `models` or `pictures` runs only that part. `SMALL=1` in front of the pictures makes quick little ones.
- When `_Ground.luau` in the game changes, `check_land.py` says so. Then `land_today.py` has to follow.

## Found out

- Luau's `math.noise` can be written again in numpy, and the game's own map code runs outside of Studio with `lune`. So the land can be checked
  without a Studio window. `land_truth.luau` shows how.
- A rock is a block with 6 to 15 flat cuts. A cut that would leave a splinter is left out. The same cuts, a little bigger, make its snow.
- No mesh in Roblox can be longer than 2,048 studs, so a far hill may only grow in height.
- Two round tops of the same height beside each other look like something else. A ridge gets one top with a falling shoulder.
