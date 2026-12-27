# House rooms

The player's house gets rooms, furniture and a reason for its four beds. The developer played it on 24 December and
wrote: "why does the room look so empty and with no soul ... no room ... why 4 beds, there is no story that I have
something, and only a stove".

## Steps

| Step | Branch | What | State |
|---|---|---|---|
| 1 | `house-rooms` | Inner walls with wallpaper, two bedrooms, the beds in them, a lamp in each room | built |
| 2 | `house-things` | Furniture, coats, a mat, two papers from Halvor. Stand-ins for what has no model yet | built |
| 3 | `house-models` (the furniture-maker) | The models of the list below, and their upload after the developer's yes | open |

## The rooms

Seen from above, with the front door at the bottom. So left and right are those of somebody who comes in. All numbers
are studs from the middle of the house, as in `FarmLayout`: `x` grows to the LEFT in this drawing, `z` grows to the top.
The floor is at 0.2 and the ceiling at 10.

```
 x 19.2                   6.25                    0                            -19.2
  +------------------------+--------------------------------------------------+  z 14.2
  | [ bed 4  ]             | [book-       [sideboard]    [woodbox]    [STOVE] |
  |  bedside               |  shelf]        window                            |
  | [ bed 3  ]          friends'                              (you wake up    |
  |  bedside             doorway                               here)   shelf  |
  w [ bed 2  ]             | paper                                            |
  |           [wardrobe]   | photo  [sofa]     rug                   [bench]  w  z 0
  +------------------------+                                         [bench]  |
  | [ bed 1  ]           owner's                                     [fridge] |
  |  bedside             doorway                                              |
  | [wardrobe]             |                          [ table with ] [dresser]|
  |        [desk]          | calendar                 [ 4 chairs   ]          |
  +--------window----------+----------- DOOR ---[four coats]---window---------+  z -14.2
           x 12                          x 0                   x -12
```

| Room | From x | From z | What it is for |
|---|---|---|---|
| Kitchen and living room | -19.2 to 6.05 | -14.2 to 14.2 | The stove, food, the table, the sofa. You come in here, and you wake up here after fainting |
| The owner's room | 6.45 to 19.2 | -14.2 to -3.6 | One bed, for the first player |
| The friends' room | 6.45 to 19.2 | -3.2 to 14.2 | Three beds, for the friends of the crew |

- The long inner wall stands at x 6.25, the short one at z -3.4. Both are 0.4 thick and go up to the ceiling.
- Two doorways without a door, 4.4 wide and 7.6 high as the front door: the owner's at z -6.4, the friends' at z 5.7.
- Beds, seen from their middle: x 15.5 and z -6.4, 0, 5.7, 11.4. Their heads stand at the right-hand wall of the house
  (x 19.2), so whoever wakes up stands at the foot and looks into the room, or out through the doorway.
- The stove, the woodbox, the front door, the windows, the curtains and the big rug stay where they are.

## How the inner walls are made

- `FarmLayout.InnerWalls` says where they stand and where their doorways are, `buildRooms` builds them. Both farms have
  them, the free one too, because it is the same house.
- They are plain, solid parts and never see-through. Roblox's camera behind a player stops at them, as at the outer walls.
- With the finished house they get its wallpaper: a `Texture` on both sides, out of the same picture as the walls around the
  room. Without it they are plain, as the grey house is.
- The house stays one room for the weather and for the warmth: one stove warms all of it.
- `FarmLayout.HouseLamps` has three lamps now, and only the big one throws shadows. The shade of a finished lamp throws none,
  because the ceiling lay in it and looked dark blue.
- A lamp without shadows shines through the walls. So the light of the two small ones ends at the walls of the house. With
  more of it, a bright patch lay on the snow outside at night.
- A save can have a thing in a place where a bed or a piece of furniture stands now. `bringHome` lays it beside the barn
  door, where everything goes that was away from the farm. What lies on top of a bed or a table stays there.

## How the furniture is made

- `FarmLayout.Furniture` says what stands where, `buildFurniture` puts it there. It is the same list as below, with the
  coats, the mat, a cup and a thermos, which have finished models already.
- Each solid piece is one plain block, and players bump into that block, with its finished model and without it. So nothing
  about walking changes on the day a model comes. The block of a table, a desk and a sofa ends where one stands on it, so
  nobody floats over it, and things that somebody drops there lie on it.
- A piece without a model has a stand-in out of a few coloured boxes (`FurnitureStandIns`). As soon as the model lies in
  `ReplicatedStorage/Models`, it takes the place by itself. When all are there, that file can go.
- The kitchen table borrows two tables of Mirja's café until its own model is there: together they have four chairs too.
- The finished pieces add about 2,100 triangles to a house: two lamps 552, the coats 532, two café tables 600, the
  thermos 256, the cup 172, the mat 12. The whole farm had about 8,200 before, and Roblox's limit in view is 500,000.
- `buildPapers` hangs two papers of Halvor. They hang there for good and belong to no goal, so they are not in the story's
  list of notes, and no save knows about them.

| Paper | Where | What it says |
|---|---|---|
| Crew | In the living room over the sofa, beside the doorway to the friends' room | "Four beds. In 1979 my whole race crew slept here. The Kettu needs a crew again. Halvor" |
| Owner | Over the head of the owner's bed | "The quiet room is yours. Halvor" |

## FURNITURE FOR THE FURNITURE-MAKER

One model for each line, in this order of importance: whoever stops early has made the ones that matter most. Each one
shows up in the game by itself, as soon as a file with its name lies in `ReplicatedStorage/Models`. Until then the game
shows a plain stand-in with the same name, size and place.

- **Size** is width (x), height (y) and depth (z) in studs. Nothing may stick out of it, because the game puts one plain,
  solid block of this size there, and players bump into that block.
- **Zero point** (`Mount`): what stands, has it on the floor in its middle. What hangs on a wall (W in the table) has it in
  the middle of its back, on the wall. What stands on another thing (T) has it in the middle of its foot.
- **Front** looks to -z, as with every model.
- **Turn** is how the game turns it, in degrees around y. At 0 it looks to the front door's wall, at 180 to the back wall, at
  90 to the kitchen (-x), at -90 to the bedrooms (+x).
- **Height under a window: 2.7 at the most.** The curtains hang down to 2.75 above the floor and reach 0.26 out of the wall.
- **The table, the desk and the sofa**: their block ends at the top of the table, at the top of the desk and at the seat of
  the sofa (1.5). Their chairs and the back of the sofa may be higher, as in the table below.
- **Triangles**: all lines together at most 2,900. One farm has about 8,200 today, and the Kettu 11,644.
- **Mesh names**: never `House`, `Barn`, `Stove`, `Woodbox`, `Bed`, `Log`, `Lamp`, `DoorLeaf`, `EngineStand` or `WorkLamp`,
  because the game looks for its own things by these names. No other point than `Mount` is needed.

| No. | Model | Size x, y, z | Kind | What it is | Where: x, z (and y above the floor) | Turn | Triangles |
|---|---|---|---|---|---|---|---|
| 1 | `kitchen_bench` | 8, 2.7, 2 | floor | Kitchen bench with cupboards, a wooden top, and in its middle an enamel sink with a tap | -18.15, 0. Back at the wall, right under the window | -90 | 220 |
| 2 | `kitchen_table` | 5, 3.4, 6.4 | floor | A kitchen table 5 x 3, its top at 2.6, with FOUR chairs, two on each long side. Four is the story: one for each of the crew | -12, -9.8. At the front window | 0 | 460 |
| 3 | `sofa` | 6.4, 3, 2.8 | floor | A soft old sofa with two cushions and a knitted blanket in the four colours of the beds | 4.55, -0.35. Its back at the inner wall, on the edge of the big rug | 90 | 200 |
| 4 | `fridge` | 2.4, 5.4, 2.3 | floor | A round old fridge, cream white, with a bright handle and two magnets | -17.95, -5.4. Beside the bench | -90 | 100 |
| 5 | `dresser` | 4.2, 6.6, 1.5 | floor | A kitchen dresser: doors below, open shelves above with plates, jars and four mugs in the colours of the beds | -18.4, -9.4 | -90 | 260 |
| 6 | `wardrobe` | 3.8, 6.6, 1.6 | floor | A painted wooden wardrobe with two doors. It stands in the house two times | 18.35, -12.1 and 9.3, -2.4 | 90 and 180 | 110 |
| 7 | `sideboard` | 5, 2.7, 1.5 | floor | A low cupboard with drawers. The radio stands on it. You see it first when you open the front door | 0, 13.4. Under the back window | 0 | 110 |
| 8 | `house_radio` | 1.7, 1.2, 0.8 | T | A wooden table radio with cloth in front, one dial and two knobs. Bigger than the Kettu's `radio` | -0.6, 13.3, on the sideboard (2.7) | 0 | 100 |
| 9 | `bedside` | 1.4, 1.7, 1.3 | floor | A small bedside table with one drawer. It stands in the house three times | 18.45 and -9.2, 2.85, 8.55 | 90 | 50 |
| 10 | `photo_crew` | 3, 2.2, 0.12 | W | A framed photo, a little faded: Halvor and his crew of 1979, four people in warm clothes beside the orange Kettu on the ice | On the inner wall over the sofa: 6.05, -2. Its middle at 5.7 | 90 | 14 |
| 11 | `photo_kettu` | 2.4, 1.8, 0.12 | W | A framed photo: the Kettu with a start number in the snow, 1979 | In the friends' room, opposite bed 2: 6.45, 0. Its middle at 5.4 | -90 | 14 |
| 12 | `ice_cup_pennant` | 2.8, 1.5, 0.1 | W | A three-cornered pennant: ICE CUP FROSTVIK 1979 | In the friends' room, opposite bed 4: 6.45, 11.4. Its middle at 5.6 | -90 | 14 |
| 13 | `calendar_1995` | 1.4, 2, 0.1 | W | A wall calendar of 1995 with a small picture of the village | Beside the front door: 6.05, -11.6. Its middle at 5 | 90 | 14 |
| 14 | `bookshelf` | 4.4, 5.6, 1.2 | floor | A bookshelf with car books, a small model car and one EMPTY shelf in the middle | 5.4, 11.1. In the living room | 90 | 240 |
| 15 | `writing_desk` | 4.4, 3.4, 3.2 | floor | A desk 4.4 x 1.8, its top at 2.7, with a chair before it, papers and a pencil | 12, -12.5. Under the window of the owner's room | 180 | 260 |
| 16 | `kitchen_shelf` | 3.6, 2, 0.8 | W | A wall shelf with two pans and two ladles on hooks | Between the window and the stove: -19.2, 6. Its middle at 5.6 | -90 | 180 |
| 17 | `small_rug` | 5.6, 0.06, 3.4 | floor | A small woven rug, a cousin of the big one. It stands in the house two times | 9.25, -8.8 and 9.2, 8.55 | 0 and 90 | 12 |
| 18 | `boots` | 5, 1.1, 1.1 | floor | Four pairs of winter boots on a low tray, in the four colours of the beds | -6, -13.4. Under the four coats | 180 | 200 |
| 19 | `house_phone` | 1, 1.6, 0.6 | W | A phone on the wall, with a dial | On the front wall beside the door: 4.3, -14.2. Its middle at 4.6 | 180 | 90 |

- **The four colours of the beds**, for whatever comes in fours: red `#8E342C`, blue `#34547C`, green `#566E46`, yellow
  `#B0843E`. The four coats of the finished model `jackets` have them already.
- **The house's own colours**: panels sage green, wallpaper cream with orange and green leaves, curtains `#C9683A`, floor and
  beds warm brown wood. White boards around doors and windows.
- **No trophy.** Halvor still has his cup of 1979. The player gets it at the end of the story (main plan, Act 4). That is why
  the bookshelf has an empty shelf.
- **Nothing that looks as if one could eat it or take it**: no bread, no pie, no tools lying about.
- **An inner door frame** is not on the list. The game builds plain white boards. If they look poor in Studio, it comes on the
  list as number 20.
- Used as they are, no new model needed: `bed`, `stove`, `woodbox`, `home` (curtains and rug), `house_lamp`, `jackets`,
  `shop_mat`, and until `kitchen_table` is there also `cafe_table` with `coffee_cup` and `thermos`.

## Chosen while the developer slept

| Question | Chosen | Why |
|---|---|---|
| What is the "old house layout"? | Rooms as an old farmhouse has them: a kitchen with a stove where everybody lives, and bedrooms beside it | Every older version of the game had the same one room. The plan's own list for the house (file 03, 4.1) is a home with a kitchen, beds, a wardrobe, a phone and a radio |
| Why four beds? | They stay, and Halvor says why on a paper: his race crew slept here | A crew of up to four plays together, and each of them wakes up in a bed |
| Who gets which room? | The first bed is the owner's, alone in the quiet room. The friends share the other one | The owner is player 1 in most games. Nobody appears in somebody else's bed |
| Doors between the rooms? | None, only open doorways | A door on a phone is one more button, and the camera has more room |
| What do the two papers say? | The words in the table above | They are the tester chat's draft. Whoever wants others changes them in `buildPapers` |
| A pantry shelf out of Mirja's shop? | No, a dresser with plates and mugs | The shop's shelf is 8.6 wide and 9.2 high. It would fill the kitchen up to the ceiling and show food that nobody can take |
| Where do the coats hang? | On their rail beside the front door, with four pairs of boots under them | Four coats, four pairs of boots, four mugs, four chairs: the house waits for a crew |
| One door for the owner's room at the same height as the bed? | Yes | The fifth player shares the first bed and stands 2.5 studs farther out. There the doorway gives them room |

## How it is tested

Specs build the house and measure in it (`buildHouse.spec`): everybody has room to stand where they wake up, also the fifth
to the eighth player who share a bed. The place beside the stove, where one wakes up after fainting, is free. The front door
swings to the end. A player fits through both doorways. No bedroom looks into the other. Each room has a lamp, and the light
of the small ones stays off the snow. `bringHome.spec` has a wheel inside a bed and a battery on top of it.

The same specs look at the furniture: no piece stands in a wall or in another one, everything that hangs has a wall behind
all four corners, a stand-in is no bigger than its place, and the house is as hard with finished models as without them. One
measures the real files: a model that sticks out of its place fails. `FarmLayout.spec` knows what is inside a solid piece.

Played in Studio on 27 December 2026, both steps together:

- In through the front door, through both doorways, to all four beds, along the kitchen and to the stove, in first person
  with the W key. Nowhere stuck.
- At 23:00 each room is bright, and the snow around the house stays dark.
- With the camera behind the player in each room. It stops at every wall, and in the small rooms it is never nearer than 3
  studs.
- Waking up at the owner's bed with "Leave and come back", and beside the stove after fainting.
- As a phone of 568 x 320: the door opens with a tap, "View" switches the camera, and the paper over the sofa can be read.
  A script did the walking there, because the testing tool can't push the touch stick.
- A battery inside bed 3 and a wheel inside the coats were beside the barn door after "Leave and come back". A wheel on top
  of bed 2 was still there.

Not tried: friends in the other beds (a script only stood at their places), and a real phone.

## A question for the plan

`docs/game-design/07_phase_1.md`, line 200, says "The house has one room with a lamp, a stove, a woodbox with 10 logs, and
beds for four", and line 345 speaks of "the house with its room, lamp, stove, woodbox and beds". Both are one-room words.
The tester chat changes that file. Proposed: "The house has a kitchen and living room with a stove and a woodbox with 10
logs, a small room for the owner and a bigger one for up to three friends."
