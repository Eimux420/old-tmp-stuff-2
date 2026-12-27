# The first bread

Branch `first-bread`, on `one-tap-to-eat`. Piece 2 of `new-player-hints.md` (pull request 163).

A new player had a full stomach and an empty bag, and nothing on the farm can be eaten. So nobody learned to eat before
they were hungry.

## What the player gets

- Whoever plays for the first time has one rye bread in the bag. It has four slices of 12 %.
- They start with 75 % hunger and not with 100 %. After some seconds the slice on the screen has its first bite, and one
  slice of bread makes it whole again.
- Halvor's first note says so: "Light the stove and eat. There is bread in your bag. The Kettu is the orange car in the
  barn."

| At the stove they eat | The red tape at 40 % comes (by calculation) |
|---|---|
| Nothing | Minute 10 |
| One slice | Minute 14 |
| All four slices | Minute 21 |

## How it is built

| File | What |
|---|---|
| `Shared/Sim/Needs` | `forNewPlayer` gives 75 % hunger |
| `BackpackSystem/Implementation/BackpackDrawer` | A blank backpack holds one rye bread. The save system asks for a blank one only when it makes the save of a new player, because every older save has its backpack (`IsAlwaysThere`) |
| `StorySystem/SystemPackage/NoteCatalog` | Halvor's words. The id of the note stays |

Nothing in a save has a new shape. Somebody who played before gets no bread, and their hunger stays as it was.

## Chosen while the developer slept

| Question | Chosen | Why |
|---|---|---|
| Who gets the bread? | Everybody, once, with their first save | Counting played seconds would give a second one to somebody who leaves in the first second |
| Do players with an old farm get one? | No | They know how to eat |
| Do they read Halvor's new words? | Yes, if their stove was never lit | The note is the same for everybody. The bag of such a farm can be empty |

`docs/game-design/` still has Halvor's old words (files 00, 03 and 06) and "starts in the van with full bars" (file 02).

## Try it

1. Press Play. Every test in Studio starts as a new player.
2. Press **B**, or tap **Bag**. A rye bread with four slices is in there.
3. Look at the slice of bread at the left. It has one bite. Click on the bread in the bag: the slice is whole again.
4. Drive to the house and read the note beside the door.

## How it was tried

In Studio, alone, on 27 December, in one build with day-base-29 and my other pieces, on a PC and on a phone of 568 x 320.

- Every fresh start had one rye bread in the bag ("Bag 1 of 8"), 75 % hunger and a slice with one bite.
- One click on the bread: 73 to 85 %. The slice was whole again, three slices were left, and the goal went from "Eat some
  bread" to "1 of 3: Take a wheel".
- Halvor's longer note fits on the paper beside the door, and on the card that opens, on the PC and on the phone.

The spec of the sleeper, which came with day-base-28, counted from 100 % hunger. It counts from 75 % now.

Not tried: a farm that was saved before this, because Studio starts every test as a new player. A second player neither.
