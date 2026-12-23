# Lines for `Models done.md` from `village-models` (set 10)

## The models

Set 10, the village: `house_1` to `house_6`, `home_door`, `church`, `street_lamp`, `mailbox` with `mailbox_number_1` to `_6`, `job_board`,
`fence_garden`, `fence_garden_post`, `fence_yard`, and the snow on them. `docs/specs/village-models.md` says where each one stands.

## The texture sheets

| Sheet | Size | Rooms |
|---|---|---|
| `village.png` | 1024 x 1024, see-through | Strips that repeat, for the outside of all buildings, the lamps, the fences and all snow. `strips_village.py` has the list |
| `village_things.png` | 1024 x 1024 | On top the strips of the rooms (384 pixels high), below them the mailbox, its numbers and the board JOBS |

## Building and checking

```
bash blender.sh -b --factory-startup -P set_10_village.py
bash blender.sh -b --factory-startup -P check_village.py
bash blender.sh -b --factory-startup -P pictures_10_village.py -- <empty folder>
python sheet_village.py <that folder>
```

With `-- shapes` behind it, the first line leaves both sheets as they are. `wanted_village.json` has the numbers of the grey village.

## Found out

- A strip that is see-through where the paint is lets one sheet serve six houses in six colours (`tinted` in `strips_village.py`).
- A wall that ends just at the edge of a strip leaves a sliver without any height, and Blender stops there. `clean` in `set_10_village.py`
  takes slivers out.
- Curtains and window bars before a glowing pane look like a home. A bare glowing pane looks like a white hole.
- A door leaf of 4.8 studs in a doorway of 5 has 0.1 studs left. So it may be at most 0.2 thick at its hinge, or it cuts into its frame.
- Git Bash turns a lonely `/` in a command into a folder of Windows.
