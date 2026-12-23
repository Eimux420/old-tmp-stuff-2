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

## Chosen while the developer slept

- The windows of one house light up together. Single windows would need one mesh for each.
- The lamp in the room of house 3 and house 4 stays the plain one, because `house_lamp` belongs to the farm.
- The garden fences are solid. A fence that people walk through looks broken.
