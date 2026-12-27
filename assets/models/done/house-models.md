# Lines for `Models done.md` from `house-models`

## Where we are

Set 13, the furniture of the house: 19 models, from the kitchen bench to the pennant of the Ice Cup. Painted and checked. Not in Roblox yet.
`docs/specs/house-models.md` says what each model is and where it stands.

## The upload

Two files, 1.13 MB together, in `to-roblox-2\furniture-maker\` next to the repo's folder. The developer said yes to the home furniture and its
sheet on 27 December 2026, and the tester chat uploads them. Nothing is uploaded yet.

| File | Bytes | What it is | In Roblox today |
|---|---|---|---|
| `farm_home.png` | 937,296 | The paint of all 19 models | Nothing, it is new |
| `pack_farm_home.glb` | 192,836 | 19 models, 20 meshes | Nothing, it is new |

Afterwards the account has one picture, one model and 20 meshes more, and no new texture pack. Nothing old is replaced.

The steps, the picture always before its pack:

1. Upload both files. Their numbers go into `assets.json`: `farm_home` under `pictures`, `pack_farm_home` under `models`.
2. Add `"home_points"` to `LISTS` in `studio.py` (line 30) and in `check_rbxm.luau` (line 25). `pack_upload.py` has the same list. It works without
   the word, so there it is only for good order.
3. `python pack_upload.py <new empty folder>` writes the 19 lines of the furniture into `packs.json`, in 2 seconds. It also gives the band of
   `marker_pole` another white (`FAF6DC`). The finished pole was saved with `FFE9C4`, so put that one line back.
4. Go on as in "Getting a model into Roblox", with `studio.py part pack_farm_home`. It must say 20 meshes, at most 0.0002 studs off.
5. The word, the lines, the numbers and the 19 `.rbxm` files go into one commit. `check_rbxm.luau` says NO to a list without its files.
6. A copy of each `.rbxm` goes into `places/main/src/ReplicatedStorage/Models`. There it takes the place of its stand-in by itself.

## The texture sheets

| Sheet | Size | Rooms (x, y, width, height in pixels) |
|---|---|---|
| `farm_home.png` | 1024 x 1024 | Sofa 0, 0, 640, 160. Table and writing desk 0, 160, 640, 256. Fridge 0, 416, 640, 96. Bookshelf 0, 512, 640, 144. Wardrobe and bedside table 640, 0, 384, 208. Boots and small rug 640, 208, 384, 160. Dresser 640, 368, 384, 288. Kitchen bench 0, 656, 288, 368. Sideboard and radio 288, 656, 192, 368. Wall shelf and phone 480, 656, 192, 320. Photos, pennant and calendar 672, 656, 352, 368. Only 480, 976, 192, 48 is free |

All paint comes from numbers (`home_paint.py`) and from the photos that lie in `textures/photos` already. The two photos on the walls and the
church of the calendar are pictures of our own models. `photos_home.py` takes them, and they lie in `textures/home`.

## Building and checking

```
bash blender.sh -b --factory-startup -P set_13_home.py
bash blender.sh -b --factory-startup -P check_home.py
bash blender.sh -b --factory-startup -P pictures_13_home.py -- <empty folder> all
bash blender.sh -b --factory-startup -P pictures_13_home.py -- <that folder> one=all
python sheet_home.py <that folder>
```

- Building takes 27 seconds, checking 4, and a picture about 3.
- `-- only=sofa` builds one part and leaves the rest as it is. The parts are kitchen, table, sofa, fridge, dresser, wardrobe, sideboard, pictures,
  bookshelf, shelf and boots.
- `bash blender.sh -b --factory-startup -P photos_home.py` takes the photos again, for example when the Kettu gets another look. Build after it.
- `wanted_home.json` has the numbers of `docs/specs/house-rooms.md` and of `FarmLayout.luau`: sizes, places, walls, doorways, and what stands in the
  house already. When the house-builder moves something, change it there and in `PLACES` of `set_13_home.py`.
- The words on the things are in the scripts: the shopping list in `part_fridge.py`, the newspaper in `part_kitchen_table.py`, the names under the
  photos in `part_wall_pictures.py`.

## Found out

- Models of one script all have the same zero point, so they would stand in each other's shadow while they are painted. `set_13_home.py` puts
  them 30 studs apart for that.
- Writing needs about 80 pixels for a stud, and wood is fine with 40. So the four pictures on the walls have twice the sharpness of everything else,
  and take an eighth of the sheet.
- Handles, legs and the edges of shelves eat a sheet. Things that look the same share one place on it, and what nobody sees gets a size of 0.03.
- A painted mug on the table looked like the cup of coffee that one can drink. So nothing stands there that belongs to this set.
- In a picture from inside a room with three lamps Blender says "Shadow buffer full", and shadows go missing. `shadow_pool_size` 1024 helps.
- Seen from the front, plus x is on the left. So numbers in a circle, as on the phone, run the other way round.
- `Finished.luau` keeps a mesh rough by its name. A new name on a model of the house shines, unless it is meant to.
