# Shop models

Branch `shop-models`, on top of `farm-models`. Set 11: Mirja, her shop and her food.

**State:** all models are made and painted, and every line of the checker says yes. The shapes, the paint and the upload each wait for
the developer's yes. Nothing is in Roblox.

## What is there

A place is counted from the middle of the shop, on the ground: right, up, back. The street is in front, at minus z.

| Model | What | Place |
|---|---|---|
| `shop` | The house with its porch, step, chimney, room and glass | 0, 0, 0 |
| `shop_snow` | The snow on it | 0, 0, 0 |
| `shop_sign` | The board MIRJA'S SHOP, painted by hand, and the night bell. Point `NightBell` | 0, 0, 0 |
| `shop_door` | The blue door. Its zero point is the foot of its hinge | 2.4, 0.7, -19.5 |
| `counter`, `counter_shelf` | The counter, and on it the shelf with the food board. Point `Counter` | 0, 0.6, 6 and 0, 3.8, 6 |
| `till_desk` | A low desk with the till, at the end of the counter. **New** | 10.1, 0.6, 6.3 |
| `mirja` | Mirja, 15 parts | 9.6, 0.6, 8.6, turned 12 degrees |
| `price_board` | The prices on the back wall | 0, 12, 18.95 |
| `weather_board` | A chalk board in the shop window. Point `Weather` | -17.2, 3.36, -18.2 |
| `shelf_food`, `shelf_car`, `shelf_food_2` | Three full shelves on the back wall. **New** | 8.8, 0 and -8.8, all at 0.6, 18.2 |
| `shelf_low` | A low shelf, two times. **New** | 15.5 and -15.5, 0.6, -4, turned 90 and -90 |
| `cafe_table`, `jackets` | A table with two chairs, and jackets on hooks. **New** | -22, 0.6, 9 and 26, 0.6, 2, turned 90 |
| `window_sledge`, `window_weather` | What lies in the two shop windows. **New** | 18.6 and -18.6, 0.6, -18.2 |
| `shop_lamp`, `shop_mat` | A lamp, two times, with the point `Light`, and the door mat | 15 and -15, 14.6, 0. The mat: 0, 0.6, -16.8 |
| `rye_bread`, `meat_pie`, `cinnamon_bun`, `coffee_pack`, `coffee_cup`, `thermos` | The food, each with the point `Hold` for the hand | In a hand, or on the shelf of the counter |

`upload/shop_points.json` has all of this for the code: `places`, and in `models` the middle and size of each mesh and the points.

## For the chat that puts it into the game

- **Keep the grey blocks for bumping.** Make them unseen and switch off `CanCollide` on the models. Floor, walls, step, doorway and
  counter have the same numbers, so nobody walks another way than today.
- **The new things have no grey block.** The till desk, all shelves, the café table, the jackets and the window shelves need one simple
  unseen box each. Take the middle and size from `shop_points.json`.
- **The door:** the grey hinge is in the middle of the door's height. The model's zero point is 3.7 studs lower, at the foot.
- **Mirja stands beside the counter's shelf, behind the till desk.** Right behind the counter the food board hides her.
- **Mirja's parts** have the names of an R15 figure. A joint is a point such as `LeftElbowRigAttachment`. It belongs into both parts that
  meet there. She stands with hanging arms, and her zero point is between her feet.
- **The price board is painted.** Battery 120, oil pump 140, head gasket 45, rye bread 12, meat pie 18, cinnamon bun 6, cup of coffee 5.
  When a price changes, change `PRICES` in `part_shop_boards.py` and paint it again.
- **The weather board has only its title.** The game writes at `Weather`, on 2.9 x 1.45 studs, towards minus z.
- The price cards and the samples on the counter stay the game's own. The food here can take the place of the grey food.
- `GlowAttic` and `GlowBulb` have no picture. They are for the material Neon. A mesh called `Glass` is clear glass.
- The walls repeat their picture, so their corners lie outside of 0 to 1 on `shop_walls`. A MeshPart repeats it by itself.
- In summer, leave out `shop_snow`.

## Chosen while the developer slept

| Question | Chosen | Why |
|---|---|---|
| How high is the sign? | 3 studs. The grey one has 4 | The grey sign goes into the roof |
| How high is the chimney? | 31.4 studs | It hid behind the snow on the ridge. Its smoke starts at `Smoke` |
| How wide are the shop windows? | 9 x 6.2, with the same middles as the grey ones | A shop should show what it has |
| Which roof has the porch? | One that slopes to the street | Rain and snow run off, and it looks like a real porch |
| Where does Mirja stand? | At a till desk of her own | There every camera sees her face |
| What is new in the room? | Shelves, café table, jackets, window shelves, lamps | A room of 60 x 40 studs with one counter looks empty |

## Weight

The shop with everything in it and Mirja has 9,850 triangles in 42 meshes. The food in a hand comes on top: 40 to 256 triangles each.
Mirja alone has about 2,360. There are four sheets: `shop_walls` and `shop_things` with 1024 x 1024 pixels, `mirja` and `shop_food` with
512 x 512. File 04 allows 500,000 triangles in view on the low phone.

## Tried, and not tried

- `check_shop.py` compares the finished files with the numbers of the grey shop, looks for faces that would flicker, for things that
  stand in each other, and whether each joint of Mirja lies in its parts. 232 lines, all yes.
- Pictures from the street, at dusk, in summer, from behind and inside, with a player of 5 studs, and Mirja from all sides and waving.
- Not tried: Studio, a phone, the upload, `rude_check.py`, and Mirja with an animation of Roblox.
