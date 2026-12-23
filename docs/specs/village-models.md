# Village models

Branch `village-models`, on top of `farm-models`. Set 10 of the models. The shop and Mirja are in `shop-models`.

**State:** all models are made and painted. The developer said yes to the look on 23 December 2026. The upload to Roblox still waits for a yes of its own.

## What is there

| Model | What | Where it stands |
|---|---|---|
| `house_1` to `house_6` | The six houses, with the sizes of `HOUSES` | `beside(place)` of each house in `_Village.luau` |
| `home_door` | The door leaf of house 3 and house 4 | Like `DoorLeaf` in `Rooms.luau`: its zero point is its middle, and it has the point `Hinge` |
| `church` | The long house, and the tower with its spire | `beside(CHURCH)`, not turned |
| `street_lamp` | The street lamp | `buildLamps`, with its arm to the front |
| `mailbox`, `mailbox_number_1` to `_6` | One red mailbox for all, and a number plate for each house | `buildMailbox`. A plate has the zero point of its mailbox |
| `job_board` | The board JOBS. `Notes` is a mesh of its own | `beside(JOB_BOARD)` |
| `fence_garden`, `fence_garden_post` | One step of a garden fence, 10 studs long, and the post at the end of a row | New, see below |
| `fence_yard` | One step of the farm's fence, 20 studs long | `buildFence` in `_Yards.luau`, from one post to the next |
| Each of these with `_snow` behind its name, except the door and the plates | The snow on it. A house's snow also lies on its sills and along its walls | The same place as the thing under it |

The three kinds of houses:

| Kind | Houses | Walls | Roof | Over the door |
|---|---|---|---|---|
| Cottage | 1 red, 5 green | Upright boards | Slate | A small slanting roof |
| Villa | 2 cream, 4 yellow | Lying boards, upright ones above | Slate | A flat roof |
| Croft | 3 blue, 6 brown | Lying boards, upright ones in the gable | Red tin | A small gable |

## For the chat that puts it into the game

- **Keep the grey blocks for bumping.** Make them unseen, and switch off `CanCollide` on the models.
- **The colour of a house comes from the part.** `village.png` is see-through where the boards are, so it has to be the `ColorMap` of a
  `SurfaceAppearance` with `AlphaMode` `Overlay`. Give `House` the `Colour` from `HOUSES`, and `Church` and `Tower` the grey church's white. All six houses use one picture.
- **`GlowWindows` is for Neon in the evening**, in the grey panes' colour. By day, or when nobody is at home, make it `SmoothPlastic` in a
  dark blue-grey such as (43, 52, 58). Curtains and window bars lie before it.
- `upload/village_points.json` has the middle and the size of every mesh, and the named points: `Doorway`, `Smoke` and `PorchLight` on a
  house, `Light` on the lamp (where the SpotLight belongs), `Bell` in the tower, `Hinge` on the door, `Number` on the mailbox, `Next` on a fence.
- House 3 and house 4 have a mesh `Room`: the inside of the walls, the floor and the ceiling. **The lamp in the room is the farm's
  `house_lamp`**, hung from the ceiling.
- The walls repeat their picture, so their corners lie outside of 0 to 1 on the sheet. A MeshPart repeats it by itself.
- **Garden fences are new, so they bump into nobody yet.** In the pictures they stand 26 studs from the middle of the street, three steps on each side of the way
  to a door, from 7 studs off its middle. The mailboxes and the lamps stay free. That makes 36 steps and 12 posts for the whole village.

## Chosen without asking

| Question | Chosen | Why |
|---|---|---|
| How do six houses share one picture? | The boards are see-through in it, and the part gives the colour | One sheet instead of six. A new colour is one number |
| How do players tell the houses apart? | Three kinds, six colours, and the number on the mailbox | "The yellow house" is easy to say |
| Do the church's windows stand where the grey ones are? | Yes, but they are taller, and there are more between them | A wall of 60 studs with two small windows looks like a barn |
| Does the tower have a clock? | No | It would show another time than the game's clock |
| What is on the spire? | A golden ball, like the grey one | So the church is no real one |
| How do the farm's fences fit a slope? | `fence_yard` is as long as a full step. Turn it like the grey rail, and make it a little shorter where a side needs it | The grey fence does the same |

## Weight

| What | Triangles | Its snow |
|---|---|---|
| A house | 870 to 1,028. Most of them have under 930 | 314 to 326 |
| The church | about 2,550 | about 780 |
| A street lamp | 122 | 36 |
| A mailbox with its number | 108 | 18 |
| The board JOBS | 212 | under 40 |
| A step of garden fence | 98 | 36 |

**The whole village has about 19,100 triangles with all its snow**, 12 lamps, 6 mailboxes and 36 steps of garden fence. The low phone may have
500,000 in view. It uses two sheets with 1024 x 1024 pixels, `village` and `village_things`. If a phone needs it lighter, leave out the garden fences first: they
are about a quarter of it.

## Tried, and not tried

- `check_village.py` compares the finished files with the numbers of the grey village in `wanted_village.json`. Rays from outside meet the walls, the ridge, the
  chimney and all four windows of each house at their grey places. The doorways of house 3 and 4 are free, 5 x 7.6 studs. The door swings 90 degrees both ways and touches
  nothing. No faces flicker.
- **The game opens the doors to 95 degrees.** On the last 5 degrees the leaf goes a few hundredths of a stud into its frame, and so does the grey one.
- Pictures of the street by day and at dusk, with the van and a player of 5 studs, and of the houses without snow.
- Not tried: Studio, a phone, the upload, and the doors in the game. In the pictures the street is straight and the ground is flat.
