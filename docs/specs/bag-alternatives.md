# Another shape for the bag

The developer played on 24 December and wrote: "the bag, idk, it's kind of a weird idea, I want something else, doesn't
fit the game, or maybe fits, idk, for now I am the only tester."

Nothing of this is built. There are three drawings in `C:\robloxGames\my roblox car\morning\ui-designer\`. One word is
enough as an answer:

| Say | The drawing | In one line |
|---|---|---|
| **pockets** | `13 The bag, coat pockets.jpg` | Your food is in the pockets of your warm coat. It is always with you |
| **box** | `14 The bag, lunch box.jpg` | Your food lies in a lunch box. You carry it, and it stands in the van or on a table |
| **drawer** | `15 The bag, toolbox drawer.jpg` | Your food lies in a drawer of the red toolbox in the van |
| **bag** | none | It stays as it is |

**I recommend pockets.**

## What changes for the player

| | Pockets | Box | Drawer | Bag, as today |
|---|---|---|---|---|
| Where the food is | On you, always | Where the box stands | In the van | On you, always |
| Places | 8, and you see which are free | 6, and a thermos | 8 for the whole crew | 8 |
| To eat | Open, eat. When you are hungry, one tap | Walk there, open, eat | Walk there, open, eat | Open, eat |
| In a seat | Yes. The driver stops first, or uses the one tap | Yes, when the box stands in the van | Yes, in the van only | No |
| Friends | Each has their own food | Everybody eats from it | Everybody eats from it | Each has their own food |
| Somebody visits another farm | Their food comes along | It stays at home | It stays at home | Their food comes along |
| The danger | None that is new | Forgotten at home, and you faint on the road | In the barn or the forest you have nothing | None that is new |
| Later: bulbs, spark plugs, tapes | In a pocket | Not in there | In the other drawers | In the bag |

## What it costs

| | Pockets | Box | Drawer |
|---|---|---|---|
| Uploads, each needs a yes from the developer | 1: our sheet with the coat, one pocket and one icon more | 2: a model and the sheet | 2: a model and the sheet |
| Words that change | 4 places | About 12 | About 10 |
| Steps for a coder | 1 small one | 3 or 4: the box as a thing to carry and put down, the open box, the save, the hands | 2 or 3: the toolbox in the van, the open drawer, the save |
| The save | Stays as it is | A new drawer in the farm's record. `backpack` is emptied into it once and stays | The same |

## Why pockets

1. **Food stays with you.** You fainted because nothing told you to eat. With a box or a drawer somebody faints because
   their food is far away, and that feels worse.
2. **It fits the place.** Somebody who mends cars in the snow in 1995 wears a thick work coat. The house gets four coats
   beside its door (`house-rooms.md`), each in the colour of one bed. The lining of your coat has that colour, too.
3. **You see what is free.** Today four kinds of food lie side by side, and a number says how full the bag is. With
   pockets each of the eight places is a pocket, and an empty one has its button closed.
4. **It costs least,** and it grows with the plan. The pass with four more places can be a longer coat, and drinks freeze
   more slowly in a coat, as file 02 wants it for the backpack.

## For the coder, if the answer is "pockets"

- **Pictures.** Three more on the sheet of `Shared/Look/Sheet`: `Coat` (380 x 236 units, with the lining in white, so that
  `ImageColor3` gives it a colour), `Pocket` (the front of one pocket, over the food) and the icon `Pockets`. The drawings
  are in `ui-design/bagshapes.js`. A changed sheet is a new upload, so it waits for the developer's yes.
- **`BackpackSystem/Implementation/_BackpackViewSetup`.** `OpenBackpack` draws the coat and one pocket for each place, where
  it draws one cell for each kind today. `BackpackButton` gets the new icon and the word "Pockets". `BackpackLayout` gets a
  fixed size.
- **The smallest phone** (568 x 320 units) has no room for a coat of 236 units above Run and Jump. There the strips with the
  names go, because the food shows what it is, and the coat gets 300 x 170.
- **Words.** The button ("Pockets"), the head of the open coat, "Your pockets are full. Eat something first."
  (`BackpackRules`), and the first hunger warning ("Eat from your pockets", `HungerWarnings`). `GLOSSARY.md` and
  `ui-bag.md` change with them. Code goes on saying backpack.
- **Coffee.** A cup would spill in a pocket. The model `thermos` is there already, and `ModelPicture` can show it.
- **In a seat.** The server lets you eat there already. Only the button is missing (see `new-player-hints.md`).
- **The save** keeps the drawer `backpack` with its places. Nobody loses food.

## Chosen while the developer slept

| Question | Chosen | Why |
|---|---|---|
| How many shapes to draw? | Three, and "leave it" as the fourth answer | The developer isn't sure that the bag is wrong |
| Does the box or the drawer replace the food on you, or come on top? | It replaces it | Two places for food are one too many for a new player |
| How do pockets show four slices of one bread? | One pocket, with "×4" on tape | A place in the save is one bread, too |
| Is there code for this tonight? | No | The developer decides first |

Not tried: none of the three was seen in the game. The drawings have the sizes of a phone with 844 x 390 units.
