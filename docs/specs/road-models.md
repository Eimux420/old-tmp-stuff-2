# Road and forest models

Branch `road-models`, on top of `farm-models`. Set 8, order 8 of Phase 1.

**State:** all models are made and painted. The look and the upload each wait for the developer's yes.

## What is there

| Model | What | In place of |
|---|---|---|
| `spruce_a`, `spruce_b`, `spruce_c` | A broad spruce, a slim ragged one, and one without its lowest branches | `Spruce` and `Trunk` of a near tree in `Trees.luau` |
| `spruce_a_snow` and so on | The snow on it, as a model of its own | `Snow` of a near spruce |
| `birch_a`, `birch_b` | A bare birch, and one that leans | `Birch` and `Twigs` of a near tree |
| `birch_a_leaves`, `birch_b_leaves` | Its leaves, for summer | `Leaves` |
| `..._far_winter`, `..._far_summer` | Each of the five trees once more for far away, with fewer than 30 triangles. The winter one is painted with snow, the summer one is green | The far cones, the far birches |
| `snow_bank_a`, `snow_bank_b` | Two straight snow banks, 23 long and 5.4 wide | `Snowbank` in `_Roadside.luau` |
| `snow_bank_bend_out`, `snow_bank_bend_in` | A bank that turns 20 degrees away from the road, or toward it | - |
| `snow_bank_end_left`, `snow_bank_end_right` | A bank that runs out, on its left or right for somebody on the road | - |
| `snow_bank_corner` | The mouth of a lane | - |
| `marker_pole` | The orange pole with its pale band | `Pole` and `Band` |
| `signpost_1`, `signpost_2`, `signpost_3` | An empty blue board for one, two or three lines | `Signpost` in `_Signs.luau` |
| `sign_frostvik`, `sign_closed` | FROSTVIK, and ROAD CLOSED / SNOW, painted on | `Shapes.sign` with these words |
| `sign_moose` | A yellow triangle with a moose, for the 8 signed crossings of file 03 | - |
| `snow_wall` | The snow that closes both ends of the road | The three `SnowWall` bars |
| `moose` | The moose, in 13 meshes with 10 joints | - (`road-and-moose` brings the grey one) |

The names on the gates are models of the farm: `name_koivuranta` and `name_granlund`.

## For the chat that puts it into the game

- **Trees.** The zero point is the foot of the trunk, the same as `Tree.Place`. A spruce is 15 wide and 39 high, so its scale is
  `(Width / 15, (Height + 4) / 39, Width / 15)`. A birch is 28 high: `(Width / 15, Height / 35, Width / 15)`. The far spruces take
  the same scale as the near ones, without the 1.3 of the grey cones. Its snow and its leaves take the scale and the place of
  their tree.
- **A far tree is a whole copy for one season,** as the game already moves whole pieces of forest at the turn of the year.
- **Banks.** The zero point is on the ground in the middle, and the front (-z) looks to the road. Every 20 studs, as now. The game's
  widths from 4.4 to 6.4 are a scale of `Width / 5.4` in z. Draw `a` or `b` by dice. The bends of today's loop road are so wide that
  the straight ones do. `bend_out` and `bend_in` are for sharper ones.
- **The mouth of a lane.** The zero point of `snow_bank_corner` is where the middle lines of the two rows of banks cross. One arm goes to
  +x along the road, the other to +z along the lane. Turned by 90 degrees it is the corner on the other side. The middle of the next
  bank is 20 studs from there, on both arms. Today `isFree` leaves about 12 studs open there on each side.
- **Signs.** They stand in the zero point of `Shapes.sign` and look to -z, and the board has the same size and height. **What a
  signpost says stays with the game,** because `Directions` works it out and there will be more farms. So keep the grey board,
  make it clear, and let its writing stand 0.03 studs in front of the model.
- **`GlowBand` of the pole** has no picture. It is for the material Neon.
- **No collisions, as today:** trees, banks and poles have `CanCollide` off. The grey signs and the snow wall stay for bumping, unseen.
- **Shadows** only from near trees, and not from banks and poles, as today.
- **The moose** looks to -z. Its named points in `road_points.json` say around what each mesh turns, all around +x:
  `Neck` turns `Neck`, `Head` turns `Head` with both antlers, `HipFrontLeft` turns `LegFrontLeft`, and `KneeFrontLeft` turns
  `ShinFrontLeft`, and so on for the other three legs. The head hangs on the neck, and a shin on its leg. In a slow step a hip
  swings 20 to 25 degrees each way, and a front leg and the back leg across from it go together. Gunnar has the crooked left antler.
  Lilla is the same model without `AntlerLeft` and `AntlerRight`.

`upload/road_points.json` has the middle and the size of every mesh. MeshParts of one mesh and one sheet are drawn together, so
use the same `SurfaceAppearance` settings for all trees.

## Weight

| Model | Triangles |
|---|---|
| A near spruce, and its snow | 187 + 212, 153 + 148, 152 + 164 |
| A near birch, and its leaves | 357 + 120 |
| A far tree | 25 to 29 |
| A snow bank | 68 to 78 |
| A marker pole | 42 |
| A sign | 92, the moose sign 36 |
| The snow wall | about 200 |
| The moose | about 1,150 |

There are two sheets for all of it: `road` with 1024 x 1024 pixels (trees, banks, poles, snow wall) and `road_things` with 512 x 512
(signs, moose).

**How many trees are in view.** `road_map.py` stands on the loop road every 80 studs, looks both ways as wide as a phone does (70 degrees up
and down), and counts all trees as far as the game loads the land, 1,024 studs. No hill hides any of them there.

| Place | Near trees | Far trees | Triangles |
|---|---|---|---|
| The thickest | 251 | 359 | 95,505 |
| In the middle | about 136 | about 470 | about 59,000 |

The low phone has 500,000 for everything together. So the forest takes a fifth of it at most. 1,000 studs of road have 100 banks and 20 poles,
which is about 8,600 more.

**There is room for a thicker forest.** With one tree every 36 studs the road looks a little empty in the big picture. Every 30 studs
would be about 1.4 times as many trees, up to 135,000 triangles. That is one number in `_Forest.luau` (`SPACING`), for the phone test to
decide.

## Chosen by the model maker

| Question | Chosen | Why |
|---|---|---|
| How does snow lie on a spruce? | A cushion on each branch, with dark green between | A white cone with a green edge looked like a toy |
| Leaves and needles as see-through pictures? | No, all shapes are solid | See-through faces one behind another are what a phone draws slowest, and a forest is full of them |
| Do the signposts have their words painted on? | No, only the signs that never change | `Directions` works the lines out from the map. Painted ones would be wrong as soon as a farm comes in |
| Two moose or one? | One model. The antlers are meshes of their own | The plan has Gunnar with a crooked antler, and Lilla. A cow has no antlers |

## Tried, and not tried

- `check_road.py` measures every file against `wanted_road.json`: names, triangles, sizes, sheets, faces that flicker. It sets up a row
  of banks and the mouth of a lane and looks for gaps, looks whether snow hangs in the air, and whether each joint lies where its two
  meshes meet.
- `road_map.py` has the roads of the grey map in Python and plants as many trees as `_Forest.luau`. The pictures of the long road use it.
- Not tried: Studio, a phone, the upload, and a moose that really walks.
