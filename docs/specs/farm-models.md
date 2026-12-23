# Farm models

Branch `farm-models`, on top of `engine-models`. Order 6 of Phase 1.

**State:** all models are made and painted. The shapes, the paint and the upload each wait for the developer's yes.

## What is there

| Model | What | Where it stands |
|---|---|---|
| `barn`, `barn_door_l`, `barn_door_r`, `barn_snow` | The red barn, its two door leaves, the snow on its roof | `FarmLayout.Barn`. A leaf's zero point is its `Leaf.Foot` in `buildBarn` |
| `box_motor`, `box_body`, `box_seats` | The three boxes, each with a lid of its own | `FarmLayout.Boxes`, on the floor |
| `workbench`, `work_lamp`, `barn_lamp` | The workbench with tools, the work lamp, the lamp under the ceiling | Like the grey ones. `barn_lamp` hangs at x -15 and 15, 15 studs up |
| `house`, `house_door`, `house_snow` | The yellow house, its green door, the snow on its roof | `FarmLayout.House`. The door's zero point is `Leaf.Foot` in `buildHouse` |
| `stove`, `woodbox`, `log`, `bed`, `house_lamp`, `home` | What stands in the room. `home` is the curtains and the rug | `FarmLayout`, on the floor. `house_lamp` hangs in the middle, 10 studs up. `home` counts from the house |
| `gate`, `name_koivuranta`, `name_granlund`, `gate_snow` | The gate for the lane of 18 studs, and the two name boards | `buildGate`. A name board's middle is 13 studs up |
| `boards_house`, `boards_barn`, `sign_free_farm` | An empty farm: boards for each window, and the sign | The middle of a window, on the outside of the wall. The sign stands on the ground |

## For the chat that puts it into the game

- **Keep the grey blocks for bumping.** Make them unseen and switch off `CanCollide` on the models. Walls, openings and doors
  are the same to the hundredth of a stud, so nothing changes for the van or for a wheel in your hands.
- `upload/farm_points.json` has the middle and the size of every mesh, and the named points: `LidHinge` on a box, `Aim` on the
  work lamp, `DoorHinge`, `Fire` and `Smoke` on the stove, `Light` on the lamps, `Name` on the gate.
- A mesh whose name starts with `Glow` has no picture. It is for the material Neon. `GlowDoor` and `GlowFire` of the stove are
  shown only while it burns, and `GlowDoor` turns with the stove's door.
- A mesh called `Glass` is clear glass.
- The `Blanket` of a bed is see-through in its picture, so the colour of the part shows: `BLANKETS` in `buildHouse`.
- The walls repeat their picture, so their corners lie outside of 0 to 1 on the sheet. A MeshPart repeats it by itself.
- **The right leaf of the barn goes through the work lamp** from 70 degrees on, when somebody opens it from outside. So it is
  in the grey farm too. The lamp would stand free at (6, 0, -8).
- The gate's name board is a model, so `buildNames` no longer has to write on the gates of farm 1 and 2.

## Chosen while the developer slept

| Question | Chosen | Why |
|---|---|---|
| How do 60 studs of wall stay sharp? | Boards, stones and wallpaper repeat, on two sheets for all buildings | A picture of the whole barn would be a blur, and one sheet for each wall is too heavy for a phone |
| Which colour has the house? | Yellow with a green door. The grey house was red | "Go to the yellow house" is easy to say, and nobody takes it for the barn |
| What is in the room that the blocks did not have? | Curtains, a rug and a kettle on the stove | It should look like a home. Nobody bumps into them |
| Where are the crosses of boards on doors and windows? | None. The barn door has slanting boards, and the window boards lie side by side | The rule for our models |
| How high is the chimney? | 26 studs. The grey one has 19 | It hid behind the snow on the ridge. Now its top and its smoke show from the gate and from the yard. The house has the point `Smoke` |
| Do the lids open? | They can: each lid is a mesh of its own | Opening the boxes comes in a later piece |

## Weight

One farm with everything in it has about 8,200 triangles and four sheets: `farm_barn`, `farm_house` and `farm_things` with
1024 x 1024 pixels, and `farm_signs` with 512 x 512. File 04 allows 500,000 triangles in view on the low phone. The Kettu has 11,644.

## Tried, and not tried

- `check_farm.py` compares the finished files with the numbers of the grey farm. It sends rays through both doors and the gate,
  swings the barn doors, puts everything in its place and looks for faces that would flicker.
- Pictures from outside and inside, with a player of 5 studs, the van and the Kettu.
- A helper who had not seen the farm looked at the pictures. Mended after that: the chimney nobody saw, logs like stones, a saw
  like a cleaver, and repeats that caught the eye.
- Not tried: Studio, a phone, the upload, and the doors in the game.
