# The finished road

The finished trees, snow banks, poles, signs and fences take the place of the plain shapes along the roads. The models and how they are
set up are on the pages `road-models.md` and `land-models.md` of the branch `all-models`.

## How it works

The forest has 5,482 trees. So a model isn't put up one by one. `Finished.copier` makes a model ready once, and after that only its parts are
copied. It gives nothing while the model's file isn't in the game, and then the plain shapes stand there as before.

## Steps

| Step | Branch | What | State |
|---|---|---|---|
| 1 | `finished-many` | `Finished.copier`, for models that stand in the world hundreds of times | done |
| 2 | `finished-trees` | Trees near and far, with their snow | done |
| 3 | `finished-roadside` | Snow banks, poles, signs, closed roads, fences of the yards | done |
| 4 | `finished-land` | Hills, frozen streams, rocks and the far hills | done |
| 5 | `road-is-solid` | Trunks that stop a car again, and the words on the back of the closed roads' signs | done |

## The trees

`FinishedTrees.luau` says which models a tree is put together from, and how big. A spruce has three models and a birch two. The place of a tree
decides which, so it is the same each time. All trees stand where they stood.

- A near spruce is the tree and its snow, a near birch in winter only the tree. All others are one mesh with fewer than 30 triangles.
- Near means up to 130 studs from a road, as before.
- Only near trees throw a shadow. Their snow doesn't, because it lies on the branches.

### How heavy it is

Measured in Studio on the PC, from the driver's height over the loop road, at 11:00 in the game. Both forests stood in the same running game, in
turns, because Roblox chooses the picture quality by itself. The first number is the plain forest, the second one the finished one.

| Place on the loop road | Triangles | Draw calls | Parts loaded |
|---|---|---|---|
| 6300, to the west. The thickest forest | 250,000 → 213,000 | 364 → 369 | 3,064 → 2,505 |
| 5200, to the east | 314,000 → 241,000 | 303 → 290 | 4,786 → 4,114 |
| 1100, to the east, near the village | 190,000 → 155,000 | 311 → 323 | 2,754 → 2,378 |

That is everything in the picture and not only the trees, at the highest quality (21). At the lowest quality, which Roblox takes on a weak device, the
first two places had 69,000 → 76,000 and 73,000 → 68,000 triangles, and 78 → 88 and 72 → 80 draw calls. File 04 allows 500,000 triangles on the
low phone. So nothing had to become simpler.

The server plants the finished forest in 0.71 seconds. The plain one took 0.64.

## The roadside

- **Snow banks.** `_FinishedBanks.luau` lays one every 20 studs, as before, and it leans with the ground now. Where a row ends, the bank runs out. At the
  mouth of a lane a corner goes around on each side, and the next bank lies 20 studs from it on both arms.
- **Poles, signposts, FROSTVIK, ROAD CLOSED.** `buildSign.luau` puts the finished sign over the plain board. What a signpost says is still written by the
  game, in front of the finished one.
- **Closed roads.** The heap of snow is the big wall from the end of the road, made smaller.
- **Fences of the yards.** One finished piece for each step of 20 studs, with its snow. A clear board as long as the piece stops cars and players.

Cars still drive through banks and poles, and bump into signs, walls and fences. Tried with the van at 40 studs a second: the fence stops it and it stays on
its wheels, and it drives through a bank.

### How heavy it is

Measured as above, plain roadside against finished one, both with the finished forest, all at quality 21.

| Place on the loop road | Triangles | Draw calls | Parts loaded |
|---|---|---|---|
| 6300, to the west | 292,000 → 284,000 | 426 → 441 | 3,637 → 3,659 |
| 5200, to the east | 244,000 → 235,000 | 292 → 307 | 4,036 → 4,058 |
| 1100, to the east | 155,000 → 150,000 | 321 → 324 | 2,384 → 2,387 |

## The land

`LandShape.json` and `LandReader.luau` come from the model maker as they are. `_Ground.luau` asks them how high the land lies and what grows there. Up
to 40 studs from a road or a plot, nothing changed. The two streams run down their valleys. `_Rocks.luau` puts up 129 rocks and the 18 far hills, and no tree grows
in a rock.

- The stone stops cars and players. The snow on it doesn't.
- The far hills are always loaded. At a high quality they stand around the map on a clear day. At the lowest quality Roblox doesn't draw them.
- The server needed 10.1 seconds for the whole map. The van, pushed at 28 studs a second, went 138 studs off the road and 22 up a hill, and stayed on its wheels.

### How heavy it is

The land can't be changed in a running game, so these are two windows, both at quality 21 the whole time.

| Place on the loop road | Triangles | Draw calls | Parts loaded |
|---|---|---|---|
| 6300, to the west | 284,000 → 276,000 | 441 → 461 | 3,659 → 3,671 |
| 5200, to the east | 235,000 → 242,000 | 307 → 342 | 4,058 → 4,046 |
| 1100, to the east | 150,000 → 151,000 | 324 → 347 | 2,387 → 2,243 |

At the lowest quality, 6300 and 5200 had at most 74,000 triangles and 101 draw calls.

## What is solid

A finished model stops nobody by itself. What stopped or carried a car or a player before does it afterwards too, at the same place.

| Thing | What stops a car or a player |
|---|---|
| A near spruce | A clear post, 6 high and 1.3 wide, as the plain trunk was |
| A birch, near or far | A clear post as high as the plain stem, 0.9 wide |
| A spruce far from the roads | Nothing, as before |
| Signs, and the snow walls at the road's ends and in the closed side roads | The plain shape, unseen |
| Yard fences | Clear blocks |
| Snow banks and marker poles | Nothing, as before |
| Rocks (new) | The stone, with the box around it. The snow on it doesn't |
| Hills and streams | The terrain, as all land. The road, the yards and 40 studs beside them are as high as before |
| The ice of the lake | The same plates as before, at the same height |
| The far hills | Nothing. They stand outside the land |

The page of the road's models says that trees have no collisions "as today". That was wrong for the trunks.

Tried in the game: the van at 50 km/h stops with its nose at a spruce, a birch and a rock, and stays upright. A player walks 29 studs up a hill, and from the shore
on to the ice. The van stands on the ice. The 1,616 clear posts aren't drawn, and the server built the map in 11.8 seconds.

## Chosen while nobody was asked

| Question | Chosen | Why |
|---|---|---|
| What happens when one model is missing? | All trees stay plain | Half a forest of each kind looks broken |
| A thicker forest, every 30 studs? | No, 36 as today | A real phone should say yes first. It is `SPACING` in `_Forest.luau` |
| The banks that bend | Not used yet | The sharpest bend turns 4.6 degrees in 20 studs, and those models turn 20 |
| The lane of Granlund leaves the road at 113 degrees, and the corner is made for 90 | Both arms share what is wrong | It shows as a small step in the snow |
| Can somebody crawl between the rails of a fence? | No, one board stops everything | It is one part instead of three for each step |
| The ground of a frozen stream | Snow, the ground `Shore` | A slot of its own, with ice, belongs to the ground pictures |
| The far hills in summer | Only the winter picture | The first version stays in winter |

## Open

- The files of the rocks have the collision `Box`, and the page of the model maker wants `Hull`. So a car bumps into the corner of a box a little before the stone.
  A script can't change that. It has to be set in the files.

## Not tried

A real phone, walking and driving down into a stream, and the summer trees in the game. Specs with stand-ins look at the summer trees.
