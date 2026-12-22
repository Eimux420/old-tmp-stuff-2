# Checks for the bare body of the Kettu

The checks of 22 December 2026. They need Blender once, to write the body as a file. After that they only need
Python with numpy and Pillow, and Node.js. The whole run takes about 5 minutes.

1. Copy this folder to your own scratch folder, because the checks write files next to themselves.
2. `bash prepare.sh "<folder of the repo>"`. Do this again after each change of the body.
3. `bash run.sh`. For some of the checks only, name them: `bash run.sh h5/t3 tools/c5`.
4. Compare `logs/` with `expected/`, which holds the answers for the body of commit f0b8a76. The seconds and the
   order of some lines differ each time.

| Script | What it asks | A good answer |
| --- | --- | --- |
| `tools/c5` | Can somebody on one of the four seats see through a hole? | `back 0` and `escape not windscreen 0`, four times |
| `tools/c7` | Which faces lie so close together that they flicker? | one line, the beam under the engine bay |
| `tools/c8` | Do flat panels get soft dark shades? | `paint` at most 0.64 over 8 degrees |
| `tools/thin`, `h5/t6` | How thick are the walls? | under 0.03 only where two slopes meet at an edge |
| `h5/t1` | Is each of the 17 blocks closed? | `open edges 0 multi 0`, `degenerate 0 dup 0` on every line |
| `h5/t1b` | Does the skin cross itself? | nothing under `SAME WAY`, and `self crossings of the skin 0` |
| `h5/t2`, `h5/t2b` | Are there holes when you look from outside? | `none hit 0`. The backs that `t2` counts are eyes that landed inside a part. The 70 or so of `t2b` are a fold of 0.04 studs at the foot of the door mirrors, too small to see |
| `h5/t2c` | What shows through the gaps of door and bonnet? | no `cabin` and no `seal` behind the door gap |
| `h5/t3` | Do the doors and the bonnet touch anything while they open? It takes 5 minutes | no line with `BODY` or `PAIR` |
| `h5/t4` | Do the wheels and the axle touch the body? | free at `up 0.286` and lower. They touch from 0.35, and the game's wheels don't go that high |
| `h5/t5`, `h5/t9`, `h5/t12`, `mine/places`, `mine/strut` | How much room do later parts, heads and the front spring have? | the same numbers as in `expected/` |
| `h5/t8` | Are the slots unchanged? | `True` for each slot. The first line may change when the body gets its own entry in `points.json` |
| `h5/t9b` | What is nearest to the eye at the edge of a wide phone screen? | not under 0.5, because Roblox may cut that away |
| `h5/t10` | Does daylight come past the shut doors? | `0 of 338800`, four times |
| `mine/slivers` | Which triangles are very thin? | 7, the thinnest 0.0082 |

`mine/blocks.txt` lists the later parts as plain blocks. `h5/t11` is only a sum: how far a wheel goes up after a
jump.

Pictures from any place: `bash frozen/assets/models/scripts/blender.sh -b --factory-startup -P view.py -- <views.json>
<folder for the pictures>`. The first lines of `view.py` explain the list. The lists in `mine/` and `h5/` have the
places where something was wrong once, so look there again after a change.

`brief-for-a-helper.md` is the text that a fresh helper gets. Put your folder in place of `$KIT`.
