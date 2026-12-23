# Lines for `Models done.md` from `road-models`

## Where we are

Set 8, the road and the forest: 37 models, painted and checked. Nothing is uploaded. `docs/specs/road-models.md` says what each one
replaces and how to place it.

## The texture sheets

| Sheet | Size | Rooms |
|---|---|---|
| `road.png` | 1024 x 1024 | Strips that repeat, from `strips_road.py`: branches, bark, twigs, leaves, snow, the snow bank, the pole. 144 pixels at the bottom are free |
| `road_things.png` | 512 x 512 | `signs` 0, 0, 512, 250. `moose` 0, 250, 512, 262. It is full |

## Building and checking

```
bash blender.sh -b --factory-startup -P set_08_road.py
bash blender.sh -b --factory-startup -P check_road.py
bash blender.sh -b --factory-startup -P pictures_08_road.py -- <empty folder> [view,view]
python sheet_road.py <that folder> <folder for the .jpg>
python road_map.py
```

`set_08_road.py` takes `shapes`, `paint` or `things` to build only a part. `road_map.py` counts the trees in view.

## Found out

- A branch of a spruce needs only two triangles when all branches of a row hang from one point on the trunk. The row above hides that point.
- Snow as a cushion on each branch looks like a real tree. Snow as a white skirt around the whole row looks like a toy.
- Rings of a neck or a leg that lean another way than the ring before give bent faces, and the painter says no. `pieces()` in
  `part_moose.py` cuts them into flat ones.
- A picture with 700 trees is quick when all trees of a kind share one mesh in Blender too (`Many` in `pictures_08_road.py`).
