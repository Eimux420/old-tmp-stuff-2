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
| 3 | `finished-roadside` | Snow banks, poles, signs, closed roads, fences of the yards | |
| 4 | `finished-land` | Rocks, hills and the frozen stream | |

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

## Chosen while nobody was asked

| Question | Chosen | Why |
|---|---|---|
| What happens when one model is missing? | All trees stay plain | Half a forest of each kind looks broken |
| A thicker forest, every 30 studs? | No, 36 as today | A real phone should say yes first. It is `SPACING` in `_Forest.luau` |

## Not tried

A real phone, and the summer trees in the game. Specs with stand-ins look at the summer trees.
