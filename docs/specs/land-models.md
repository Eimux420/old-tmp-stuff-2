# Land models

Branch `land-models`, on top of `farm-models`. Set 9 of the models.

**State:** the shape of the land, six rocks, three far hills and ten pictures of the ground are finished and checked. Nothing is
uploaded, and nothing is in the game yet.

![The road and the far hills](../../assets/models/pictures/Set%209,%20the%20road%20and%20the%20far%20hills.jpg)

## What is there

| File, in `assets/models` | What | Weight |
|---|---|---|
| `upload/land.json` | The new land as numbers: how much higher it lies, the kinds of ground, two frozen streams, and the places of the rocks and the far hills | 81 kB |
| `scripts/land_reader.luau` | Reads `land.json` in the game. Finished and tried | |
| `boulder_1` to `boulder_4` | Boulders of 4, 8, 13 and 20 studs. Meshes `Rock` and `Snow` | 85, 156, 170 and 228 triangles |
| `rock_face_1`, `rock_face_2` | Pieces of rock face, 26 and 43 studs long, 14 and 20 high. They look to minus z. Meshes `Rock` and `Snow` | 356 and 478 triangles |
| `land_rocks.png` | The one sheet for all rocks and their snow | 1024 x 1024 |
| `hills_1` to `hills_3` | Far ridges, 2,000 studs long. One mesh, `Hills`, that shows from the front only | 240 triangles each |
| `hills_winter.png`, `hills_summer.png` | The two pictures for the ridges. Both seasons use the same mesh | 1024 x 512 each |
| `textures/ground/*.png` | Fresh, trodden and packed snow, ice, asphalt, gravel, grass, forest floor, peat, sand | 512 x 512 each |

`upload/land_points.json` has the middle and the size of every mesh.

All 129 rocks on the map have 22,640 triangles, and at most 6,783 of them are in view at once from the road, within 1,500 studs. The 18 far
hills have 4,320. File 04 allows 500,000 on the low phone.

## The shape

- Hills up to 106 studs beside the road, with hollows between them. The grey map had 60 at most.
- Two frozen streams, Koivupuro beside farm 1 and Myllypuro beside the village. They only run down, and no road crosses them.
- From the village and from farm 1 you see the lake. In other places the bank is steep.
- **Up to 40 studs from a road, a plot or the village the height is today's, to the last digit.** From there the hills begin softly.
- From the road the hills hide where the land ends. Only at three places, along the road at 4,900 to 5,100 studs, one narrow look goes past
  them on the lake side.

## For the coder who puts it into the game

### 1. The two files

Copy `land.json` to `MapSystem/SystemPackage/LandShape.json`. Rojo makes a ModuleScript of it. Copy `land_reader.luau` beside it as
`LandReader.luau`.

### 2. `_Ground.luau`

```lua
const Land = LandReader.new(LandShape)
```

In `getHeight`, take out the grey hills: the line `local rise = …` and the `if rise > 0 then … end` after it. The end becomes:

```lua
	if inland < 0 then
		return MapCatalog.Water + (BED - MapCatalog.Water) * smooth(-inland / 90)
	end
	const beach = height + (MapCatalog.Ice + 0.4 - height) * (1 - smooth(inland / 80))
	return Land.getHeight(place.X, place.Y, beach, inland)
```

`HILLS_FROM` and `HILLS_WHOLE` go. `TerrainWriter` stays as it is: it gets its heights from `Ground.read`, like today. Roads, signs, trees
and fences ask `Ground` too, so they follow by themselves.

In `getLand`, lake, shore, roads, lanes and yards stay as they are. Everything after them, from the bog on, becomes:

```lua
	if Land.isStream(place.X, place.Y) then
		return STREAM
	end
	return slotOf(Land.getGround(place.X, place.Y))
```

`check_land.py` makes exactly the change of the height in a copy of the game's own `_Ground.luau`, outside of Studio, and compares it with
the land in the pictures.

### 3. A new kind of ground: `Stream`

The table in file 06, section 12.3 has no frozen stream. It needs a slot of its own, for example 35: in winter ice (colour 168, 204, 224,
surface `Ice`), in summer wet gravel, on a material that Roblox draws smooth. **Until it is there, use the slot `Shore`.** Then the stream is
a small valley with snow.

### 4. The rocks

`rocks` in the file has rows of the model, x, y, z, its turn around up in degrees, and its size.

- Place it with `CFrame.new(x, y, z) * CFrame.Angles(0, math.rad(turn), 0)`, and make size and offset of both meshes bigger by the last
  number. The zero point is on the ground. The rock goes on under it.
- `Rock` can be bumped into, with the collision `Hull`. `Snow` can't. `Snow` gets the season's tag.
- The sheet is not see-through, so a plain `TextureID` is enough. Then Studio stores no texture pack.
- Plant no tree within 22 studs of `rock_face_2`, 13 of `rock_face_1` and 7 of a boulder, each times its size.

### 5. The far hills

`hills` has the same rows, but **the last number is only the height**: the size is `Vector3.new(X, Y * number, Z)`, because no mesh in Roblox can
be longer than 2,048 studs. They stand in a ring around the whole map of file 03, so they can stay when the map grows.

- Anchored, no bumping, no shadow, and always loaded (`ModelStreamingMode` `Persistent`), or streaming takes them away.
- File 06, section 12.4 wants a winter copy and a summer copy. That is the same mesh two times, with one picture each.

### 6. The pictures of the ground

One picture covers so many studs (`StudsPerTile` of a `MaterialVariant`):

| Picture | Studs | For | Picture | Studs | For |
|---|---|---|---|---|---|
| `snow_fresh` | 24 | Fields, forest, bog and shore in winter | `gravel` | 10 | Lanes and yards in summer |
| `snow_trodden` | 12 | Yards and paths | `grass` | 12 | Fields in summer |
| `snow_packed` | 20 | Loop road and lanes in winter | `forest_floor` | 14 | Forest in summer |
| `ice` | 28 | Streams and bare lake ice | `peat` | 14 | Bog and Bog Track in summer |
| `asphalt` | 14 | Loop road in summer, village street | `sand` | 14 | Shore in summer |

A picture on a `MaterialVariant` in Studio is an upload, so this waits for the developer's yes.

## Chosen while nobody was asked

| Question | Chosen | Why |
|---|---|---|
| Heights or changes in the file? | How much higher the land is than today's land without hills | So a road can't move, not even by rounding |
| How is it soft with a point every 32 studs? | A curve through 4 x 4 points | Straight lines between the points would show as folds |
| Streams | A line of points with the height of the ice, beside the sheet | A stream 16 studs wide falls through a sheet with 32 studs |
| Where are the rock faces? | They stand free, 56 to 84 studs beside the road | The land close to the road has to stay flat, so there is no slope to put them in |
| Two meshes for the far hills in winter and summer? | One mesh, two pictures | Half the uploads and half the memory for meshes |

## Tried, and not tried

- `python check_land.py` in `assets/models/scripts` says ALL FINE. It runs the game's own `_Ground.luau` with `lune` at 6,000 places, as it is and with
  the new land. It looks at 6,570 places on roads, plots and the village, asks from the road in all directions whether the edge of the land shows,
  measures every model, looks whether a stone pokes through its snow, and looks for seams in the pictures.
- 99 of 100 places are flatter than 26 degrees. The steepest one, in a stream's bank, has 51.
- The reader took 2.4 seconds for the whole land outside of Roblox, on a busy PC. It comes on top of today's 7 to 8 seconds, in the same small steps.
- **The land is higher, so the terrain has up to 33 layers for each piece instead of 21.** How much longer the server needs for that is not measured.
- Not tried: Studio, a phone, the upload, driving and walking on the hills, and how far a cheap phone draws the far hills.

## Follow-ups

- The spruces in the pictures are only simple ones. The real ones come from `road-models`.
- The land has 5,189 places for trees instead of 5,496, because the hollows are open now.
