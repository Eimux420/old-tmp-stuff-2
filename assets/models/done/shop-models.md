# Lines for `Models done.md` from `shop-models`

## Where we are

Set 11, Mirja and her shop: the shop inside and out, Mirja in 15 parts, and six kinds of food. Painted and checked. Nothing is uploaded.
`docs/specs/shop-models.md` says what each model is and where it stands.

## The texture sheets

| Sheet | Size | Rooms (x, y, width, height in pixels) |
|---|---|---|
| `shop_walls.png` | 1024 x 1024 | Strips that repeat, from `shop_paint.py`: outside walls, inside walls, floor, ceiling, roof, brick, white and blue wood, snow |
| `shop_things.png` | 1024 x 1024 | Sign 0, 0, 1024, 152. Door 0, 152, 240, 296. Boards 240, 152, 784, 296. Shelves 0, 448, 376, 576. Counter 376, 448, 184, 576. Room 560, 448, 464, 576. It is full |
| `mirja.png` | 512 x 512 | `mirja` all of it |
| `shop_food.png` | 512 x 512 | The six kinds of food, all of it |

## Building and checking

```
bash blender.sh -b --factory-startup -P set_11_shop.py
bash blender.sh -b --factory-startup -P check_shop.py
bash blender.sh -b --factory-startup -P pictures_11_shop.py -- <empty folder> [view,view]
bash blender.sh -b --factory-startup -P look_mirja.py -- <that folder>
python sheet_shop.py <that folder>
```

- `-- only=food` builds one part and leaves the rest as it is. The parts are shop, walls, sign, door, counter, boards, shelves, room,
  mirja and food.
- `PLACES` in `set_11_shop.py` says where each thing stands. `wanted_shop.json` has the numbers of the grey shop.

## Found out

- Whoever stands right behind the counter is hidden by the food board on it. So Mirja has a till desk beside it.
- A side that leans out a little at its foot gets the ground's shadow as one dark patch with hard edges. A soft foot by height looks better
  (`crust` in `part_shop_food.py`).
- Old hair or cloth on a round head needs one ring more than you think, or the skull shows through at the nape.
