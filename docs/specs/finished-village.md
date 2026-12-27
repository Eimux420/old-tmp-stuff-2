# The finished village and shop in the game

The finished houses, the church, the things on the street and Mirja's shop take the place of the grey ones by themselves,
as soon as their files are in `ReplicatedStorage.Models`. Without the files everything looks as before. It works like the
finished cars, see `finished-cars.md`.

## Step 1: stand-ins for the tests

`tools/stand-ins.py` also reads `village_points.json` and `shop_points.json`, and writes `World.json`.

## Step 2: outside

- The plain blocks stay and still collide. `FinishedBody.cover` takes them out of sight with a mesh of no size. They are not
  transparent, because Roblox's camera looks through transparent walls and would show the outside from the room.
- A house has a `Look` with the name of its model. The colour of its boards still comes from `HOUSES`.
- `GlowWindows` has the tag `LitWindow`. All windows of a house are one mesh now, so they light up together. The two lights of
  the plain front are one light.
- The glass of a street lamp has the tag and the light of the plain lamp's head.
- The names, the numbers of the mailboxes, the doors and the board are as before.
- Garden fences are new. They stand only when their files are there, and each step has one unseen block to bump into.
- The finished doors of house 3 and house 4 are stretched to the plain leaf, which fills the doorway (`shop-door-fits.md`).

## Step 3: the shop

- `_ShopRoom.luau` has the list of what stands in the shop and where, from `shop_points.json`. What has no plain block gets
  one unseen block.
- The plain counter stays under the finished one, with its point `Counter`. So prices, stock and buttons are as before.
- The plain lamps are out of sight and still give the light.
- The finished door is stretched to the plain leaf too, with its glass (`shop-door-fits.md`).
- `FoodSamples` gives the finished food when it is there, with the button on it. `counter_shelf` takes the place of the shelf
  and the food board. The price cards and the samples of the parts stay the game's own.
- A spec knows the prices that are painted on the board. It fails when a price changes, so the board gets painted again.

## Chosen while the developer slept

- The windows of one house light up together. Single windows would need one mesh for each.
- The lamp in the room of house 3 and house 4 stays the plain one, because `house_lamp` belongs to the farm.
- `weather_board` stays out. The game has no weather yet, and a board with only a title looks unfinished.
- Mirja stands still. The points for her joints are in the file, so somebody can make her move later.
- The night bell on the sign is only to look at. It has no button yet.
- The garden fences are solid. A fence that people walk through looks broken.

## Tried in Studio

One player, on 23 December, with the stand-ins and no real file:

- The street: houses, church, lamps, mailboxes and board stand where the plain ones stood. All 36 steps of the garden fences
  stand on the ground, and the way to each door is free.
- At half past six in the evening all windows of the village were lit, and all twelve lamps. By day all were dark.
- The shop: the door opened with its button, turned the finished leaf with it, and shut by itself. The player walked in,
  bumped into the counter, and walked round the till desk to the wall. A battery cost 120 and came into the hands.
- The camera stopped at the hidden wall and did not go outside.

Not tried: the real shapes, a phone, a second player, buying food, the inside of house 3 and house 4, summer without snow,
and how fast the village draws. The game without any files was not played again. The specs for the plain blocks pass.

## For the look with the real files

- Do `GlowAttic` and `GlowWindows` shine enough, now that all windows of a house go on together?
- Does the plain lamp in house 3 and house 4 fit the finished room?
- Do the food cards and samples fit `counter_shelf`, and does food in a glass or cup stand flat?
- Triangles and draw calls from 750 studs away, on a small phone. The plain blocks out of sight still count as parts.
