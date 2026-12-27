# Lines for `Models done.md` from `house-models`

## Where we are

Set 13, the furniture of the house: 19 models, from the kitchen bench to the pennant of the Ice Cup. Painted, checked, and in Roblox.
The 19 finished files are in `assets/models/rbxm`, and they are not in the game yet.
`docs/specs/house-models.md` says what each model is and where it stands.

## In Roblox

The developer said yes to the home furniture and its sheet on 27 December 2026. The tester chat uploaded both files the same night, from
`to-roblox-2\furniture-maker\` next to the repo's folder.

| File | Bytes | What it is | Number |
|---|---|---|---|
| `farm_home.png` | 937,296 | The paint of all 19 models | 132775909316615 |
| `pack_farm_home.glb` | 192,836 | 19 models, 20 meshes | 125726711097392 |

The account has one picture, one model and 20 meshes more, and no new texture pack. Nothing old was replaced. `assets.json` has all numbers.

- In an empty Baseplate all 20 meshes came out right, at most 0.0001 studs off.
- `check_rbxm.luau` says yes to all 12,258 lines when the branch of the wrench (`van-models-2`) lies beside this one. That was tried in a copy.
- On this branch alone, `check_rbxm.luau` and `studio.py` stop. They look for `tools_points.json`, and that file comes with the wrench. Without
  that one word, this branch has 12,222 lines, all yes.

What is left: a copy of each of the 19 `.rbxm` files goes into `places/main/src/ReplicatedStorage/Models`. There it takes the place of its
stand-in by itself.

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
- `pack_upload.py` writes `packs.json` anew, and gives the band of `marker_pole` another white (`FAF6DC`). The finished pole was saved with
  `FFE9C4`, so put that one line back before you commit.
- Nobody has to type the code that `studio.py part` prints. Lune can put it into a ModuleScript in an `.rbxm` file. `import_rbxm` brings that into
  Studio, `require` runs it once, and `export_rbxm` saves each model straight into its file. The window was open for three minutes.
- Studio draws a pale box around the model under the mouse pointer, also in pictures. `Locked` parts get none.
- `Finished.luau` keeps a mesh rough by its name. A new name on a model of the house shines, unless it is meant to.
