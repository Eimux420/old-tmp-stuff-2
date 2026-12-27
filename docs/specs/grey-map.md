# Grey map

The first real land of Frostvik: the village street, the loop road west, and the farms 1 and 2, in
plain shapes at the places of file 03. A script builds it from tables when the game starts, so the
map lives in Git.

![The village, the lane to farm 1, and a signpost](grey-map.jpg)

## What it has

- **The village.** Mirja's shop with the job board beside its door, the church with its tower of 90
  studs, six houses with numbered mailboxes, and 12 street lamps along 700 studs of street. A test
  car waits there.
- **The road west.** 6,264 studs of loop road from the middle of the village, with snowbanks and
  poles on both sides. After 4,600 studs a lane goes to farm 1, and after 5,900 one goes to farm 2,
  as in file 03, section 2.4.
- **Two empty yards.** Koivuranta (farm 1) lies by the lake and Granlund (farm 2) in the forest. Each
  plot is 300 x 260 studs, flat and fenced, with its name on the gate and a cleared yard.
- **Signs.** Before each lane, where each lane meets the road, in the village, twice on the way, and at the gates. What they say is worked out from the road tables (`Directions`), so a
  sign can't point the wrong way.
- **Two walls of snow** with a sign close the ends of the road. Invisible walls stand around the land.
- **The way to the old test grounds.** A board beside the start takes you there, and a board there
  brings you back.

## How it is built

`MapSystem/SystemPackage`:

| File | What it does |
|---|---|
| `MapCatalog` | The tables: roads with their points and pieces, plots, village, lake, bog, fields |
| `RoadCurve`, `Roads` | The smooth curve of each road, and the road at a place |
| `MapSharedService` | What other systems ask, on both sides (below) |
| `Directions` | The lines on the signs |
| `Shapes`, `Houses`, `Trees`, `Ice`, `TerrainWriter` | The plain builders. They come from the season test, which uses them from here now |
| `bringPlayerAsync`, `newRest` | Moves a player once their device has loaded the place. Lets a long build rest |

`MapSystem/Implementation/_MapSetup` builds the map with them, on the server only. The 12 pieces of
land around the village are there before the first player comes. The rest follows in small steps.

### For the other systems

```lua
MapSharedService:FindRoad(position)  -- { Id, Name, Surface, Way, Off } or nil
MapSharedService:GetWay(position)    -- the Way alone, as SetRoadFinder wants it
MapSharedService:GetPlots()          -- Koivuranta and Granlund: middle, size, yard, height, lane
MapSharedService:FindPlot(position)
MapSharedService.StreetLampTag       -- on each lamp's head, with a SpotLight that is off
```

Mailboxes are models `Mailbox1` to `Mailbox6` in `Workspace.Map.Village`, with the house's number in
the attribute `House`. The job board is `JobBoard` there, and the shop `Shop`.

## How it was tried

In Studio, alone, on 23 December 2026:

| What | What came out |
|---|---|
| The map builds | 7 to 8 seconds after the start: 149 pieces of land, 5,496 trees, 10,195 things |
| From the middle of the village to the yard of farm 1 | 99 seconds at 60 km/h. The lane begins after 82 |
| From lane to lane | 24 seconds |
| From the snow wall back into the village | 111 seconds |
| Flat out | On packed snow the car leaves the road in the first bends from 70 km/h on |

A small test driver steered these drives through the same inputs as a thumb on the screen, and
stayed on its side of the road. The turn in front of the snow wall was made with keys.

On a simulated iPhone 13: a tap on Drive gets you in, the touch buttons come up, and the car drives through the village. The gas went through the touch input from a script, not from a finger on the button. Only the village was tried this way, not the whole road.

The whole season test, with this map left out of the turn: lines 1, 2, 4 and 5 are green: 6, 72, 82 and 12 checks right. Line 3 needs two players, so it was skipped. Longest frame 0.22 s.

## Chosen while the developer slept

1. **Where it lies.** The village is 2,900 studs north of the old start, so the test grounds stay
   where they are. The start is in the village now, and the test grounds keep the flat baseplate.
2. **Houses without snow, with a snow cap of their own.** File 06, section 12.4 asks for both.
3. **It is always winter on this map.** Phase 1 has no summer. When the season test turns the year, the
   trees, the snow and the ice here stay, and only the ground changes its colours. With them in the
   turn, the server took about 320 ms and not 170, and in one turn a player's device answered too late.
   `keepWinter` in `_MapSetup` takes the season tags off. It goes when this map gets its summer.
4. **The village street is as wide as the loop road** (30 studs), because it is the loop road.
5. **Gentle land.** The road goes up and down by a few studs only. The hills begin 80 studs beside it.
6. **Snowbanks and poles are soft.** In the first drive the car climbed a hard bank and hung on it
   with two wheels in the air, and a player would have been stuck. Now it drives through them into
   the fresh snow beside the road.
7. **The arrows on the signs are drawn** out of small bars, because the font has no arrows.

## Still open

- Summer on this map: green trees, open water, and people on the ice at the turn.
- **The strong steering assist does not know these roads yet.** `_DrivingTestSetup` gives it the roads
  of the driving test only. It has to ask `MapSharedService:GetWay` as well. The vehicle folder is
  coder A's, so that is theirs to add.
- **Streaming is off** in the place, so a device loads the whole map at once. File 04, section 8.1
  turns it on. Do not judge the speed on a phone before that.
- Fresh snow on each piece of road (file 03, section 2.3) comes with the weather.
