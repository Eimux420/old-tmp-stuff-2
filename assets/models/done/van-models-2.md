# Lines for `Models done.md` from `van-models-2`

## Where we are

Set 12, the tools: so far one, the adjustable wrench (`wrench`). Painted and checked. Not in Roblox yet.

## The texture sheets

| Sheet | Size | Rooms (x, y, width, height in pixels) |
|---|---|---|
| `tools.png` | 256 x 256 | `wrench` all of it. A second tool needs a sheet of its own, or this one goes up again |

## Building and checking

```
bash blender.sh -b --factory-startup -P set_12_tools.py
bash blender.sh -b --factory-startup -P check_tools.py
bash blender.sh -b --factory-startup -P pictures_12_tools.py -- <empty folder> [view,view]
python sheet_tools.py <that folder>
```

- Each takes less than 20 seconds. The numbers for the checker are in `wanted_tools.json`: the wheel nut, and how the game holds a tool.
- `tools_points.json` gives `Mount` an `out`, like a bolt point: minus z looks out of the bolt at the player.
- `studio.py` and `check_rbxm.luau` know the points lists by name. Before the wrench can be put together in Studio, `tools_points`
  has to go into both lists (`LISTS` in `studio.py`, and the table at the top of `check_rbxm.luau`).
