# House models

Branch `house-models`, cut from `upload-ready`. Set 13: the furniture of the house on the farm.

**State:** all 19 models are made, painted and checked. The developer said yes to the upload of the home furniture and its sheet on
27 December 2026, and both are in Roblox since that night. The 19 finished files are in `assets/models/rbxm`. They are not in the game yet.

The list is the house-builder's: `docs/specs/house-rooms.md` on the branch `house-things`
([pull request 161](https://github.com/Eimux420/old-tmp-stuff-2/pull/161)). Its names, sizes and places are the truth. This page says what
was made from it.

## What is there

Sizes are right, up and back in studs, measured in the finished files. A place counts from the house's zero point: right, up, back, and how
far the thing is turned around up. The floor is at 0.2.

| Model | What | Size | Triangles | Place |
|---|---|---|---|---|
| `kitchen_bench` | Cupboards, drawers and a wooden top. In the middle an enamel sink with a tap, and under it a piece of the window's curtain | 8 x 2.69 x 2 | 240 | -18.15, 0.2, 0, turned -90 |
| `kitchen_table` | A table with a striped cloth and the newspaper, and four chairs | 5 x 3.38 x 6.07 | 496 | -12, 0.2, -9.8 |
| `fridge` | Round and cream white. Two magnets hold a shopping list and a child's picture of the car | 2.4 x 5.4 x 2.3 | 120 | -17.95, 0.2, -5.4, turned -90 |
| `dresser` | Painted doors, and over them shelves with plates, three tins and four mugs | 4.2 x 6.6 x 1.5 | 272 | -18.4, 0.2, -9.4, turned -90 |
| `kitchen_shelf` | A shelf on the wall with three tins and a bowl. Two pans and two ladles hang under it | 3.6 x 1.96 x 0.8 | 224 | -19.2, 5.8, 6, turned -90 |
| `boots` | Four pairs of boots on a low tray | 5 x 1.1 x 1.1 | 172 | -6, 0.2, -13.4, turned 180 |
| `house_phone` | A black phone with a dial, on the wall | 1 x 1.55 x 0.58 | 100 | 4.3, 4.8, -14.2, turned 180 |
| `calendar_1995` | A calendar from Mirja's shop, with the church and all twelve months | 1.4 x 2 x 0.1 | 24 | 6.05, 5.2, -11.6, turned 90 |
| `sofa` | A soft old sofa with a crocheted blanket and two cushions | 6.4 x 2.99 x 2.8 | 208 | 4.55, 0.2, -0.35, turned 90 |
| `photo_crew` | Halvor and his crew of 1979 beside the Kettu on the ice | 3 x 2.2 x 0.12 | 20 | 6.05, 5.9, -2, turned 90 |
| `bookshelf` | Car books, a small model of the Kettu, and one empty shelf | 4.4 x 5.6 x 1.2 | 200 | 5.4, 0.2, 11.1, turned 90 |
| `sideboard` | A low cupboard with two doors, three drawers and a cloth on it | 5 x 2.7 x 1.5 | 92 | 0, 0.2, 13.4 |
| `house_radio` | A wooden radio with a lit dial, on the sideboard | 1.7 x 1.2 x 0.8 | 92 | -0.6, 2.9, 13.3 |
| `wardrobe` | An old painted wardrobe with flowers and the year 1894. Two times | 3.8 x 6.6 x 1.6 | 76 | 18.35, 0.2, -12.1, turned 90. And 9.3, 0.2, -2.4, turned 180 |
| `bedside` | A small table with a drawer, a crocheted cloth and a book. Three times | 1.4 x 1.7 x 1.3 | 64 | 18.45, 0.2 and -9.2, 2.85 and 8.55, turned 90 |
| `writing_desk` | A desk with a green top, a drawing of the Kettu and a letter, and one more chair | 4.4 x 3.38 x 3.19 | 188 | 12, 0.2, -12.5, turned 180 |
| `small_rug` | A woven rug, a cousin of the big one. Two times | 5.6 x 0.06 x 3.4 | 12 | 9.25, 0.2, -8.8. And 9.2, 0.2, 8.55, turned 90 |
| `photo_kettu` | Halvor's Kettu with the start number 7 | 2.4 x 1.8 x 0.12 | 20 | 6.45, 5.6, 0, turned -90 |
| `ice_cup_pennant` | The pennant of the Ice Cup of 1979 | 2.8 x 1.5 x 0.1 | 20 | 6.45, 5.8, 11.4, turned -90 |

`upload/home_points.json` has all of this for the code: `places`, and in `models` the middle and size of each mesh and the point `Mount`.

## What it tells

The developer asked why there are four beds, and missed a story. So the things tell one, also to somebody who reads no paper:

- **Four of everything.** The cushions of the chairs, the mugs, the boots and the squares of the blanket have the colours of the four beds.
  Each pair of boots stands under the coat of its colour.
- **The crew.** On the photo over the sofa stand Halvor and his three friends in the same four colours, and he holds up the cup. Beside it
  hangs his paper: "Four beds. In 1979 my whole race crew slept here."
- **The empty shelf.** A clean ring in the dust of the bookshelf shows where the cup stood. At the end of the story Halvor gives it to the
  player, and it can stand there again.
- **Why you are here.** The newspaper on the table has the words of the loading screen: FREE FARM, must take the car.
- **What comes next.** The shopping list on the fridge has MATCHES and MITTENS crossed out. COFFEE and FAN BELT are still to buy. Mirja sells
  all four.

## For the chat that puts it into the game

- **Copy the 19 files.** Each model of the table above has one `.rbxm` file of its name in `assets/models/rbxm`. It goes into
  `places/main/src/ReplicatedStorage/Models`.
- **The game's code needs nothing new.** `buildFurniture` puts a model in the place of its stand-in as soon as its file is there, and
  players go on bumping into the same plain blocks.
- **Mesh names:** `Home`, which `Finished.luau` keeps rough. `Fridge` and `Phone` are not on its list, so they shine a little.
  `GlowDial` in `house_radio` is for the material Neon.
- **Nobody can take any of it.** The cup and the thermos on the table are models of the shop.
- **When Mirja sells other things,** change the shopping list in `part_fridge.py`, or it sends players to buy what she doesn't have.
- **For the last act:** the ring is on the third shelf from below. Its middle is at 0, 2.5, -0.04 from the zero point of `bookshelf`, it is 0.7 wide,
  and a cup up to 1.4 high fits there. The cup itself has no model yet.

## Chosen while the developer slept

| Question | Chosen | Why |
|---|---|---|
| Where does the paint lie? | On one new sheet, `farm_home`, 1024 x 1024 | A changed old sheet would have to go up again, with every model on it |
| How many triangles may a farm have? | 12,000 instead of 9,000, with the furniture | The farm has 8,262 and the furniture 2,856, together 11,118. Nothing says no today: `check_farm.py` counts only the farm's own set (`FARM_MOST`), and this branch doesn't change it. The coats, the mat, the thermos, the cup and two more lamps are 1,524 on top, so whoever counts those too needs 13,000. File 04 allows 500,000 in view on the low phone |
| May a piece have more triangles than its line on the list? | Yes, a few, as long as all of them stay under 2,900 | Chairs and pans need more. The wardrobe and the desk look good with fewer |
| How new does it look? | Worn, but cared for | Somebody loved this house, and it waits for a crew. A ruin would be sad |
| Which things shine? | Only the fridge and the phone | Enamel and black plastic do. Wood and cloth would look wet under the lamps |
| What glows? | Only a thin strip over the numbers of the radio | It draws the eye in the evening, and it costs no light |
| Where is Halvor's cup? | On the photo, and as a ring in the dust | He keeps it until the end of the story |
| Which start number had his Kettu? | 7 | It is easy to read, also on the small model in the bookshelf |
| Which month does the calendar show? | All twelve, and a red ring around one day in March | The seasons turn on every server, so one month would soon be wrong |
| What stands on the table? | Only the cloth and the newspaper | A painted mug looked like the cup of coffee that one can drink |
| In which order stand the boots? | Yellow, green, blue, red, as one sees them | So hang the coats of `jackets` over them |

## Weight

All pieces, each as often as it stands there: 2,856 triangles in 24 meshes, with one sheet of 1024 x 1024 pixels. A stud has 40 to 42
pixels, and the pictures on the walls have 81. No mesh is see-through, so Studio stored no texture pack.

## Tried, and not tried

- `check_home.py` compares the finished files with the house-builder's numbers. It looks for faces that would flicker, and for things that
  stand in a wall, in each other, in a doorway, under a curtain or where somebody wakes up. 212 lines, all yes.
- `check_farm.py` and `check_models.py` still say yes to every line.
- `pack_upload.py` compared every corner of the packed files with the single ones.
- In an empty Baseplate in Studio the 19 models came together from the uploaded pack: 20 meshes, at most 0.0001 studs off. All of them show the
  uploaded picture, as `Set 13, in Studio.jpg` proves.
- `check_rbxm.luau` read the finished files back: all 12,222 lines say yes. Beside the branch of the wrench, in a copy, there are 12,258, all yes.
- `try_studio.luau` went the whole way from the packed files to 211 finished models once more, with the shared scripts as they are now, on this PC
  and without Roblox. All 12,204 lines say yes.
- Pictures of all rooms by day and in the evening, at the height of a player's head and in the shape of a phone's screen, with the inner walls, the beds, the
  coats and Halvor's papers of the branch `house-things`.
- Not tried: the game and a phone.
