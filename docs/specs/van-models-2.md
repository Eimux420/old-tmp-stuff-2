# Van models 2

Fixes to finished models after the developer's own play of 24 December, and the wrench that was still missing. Branch
`van-models-2`, cut from `upload-ready`. The findings are on the fix board under P3b and V4a.

## 1. The wrench (finding P3b)

The tool that turns the bolts was five plain blocks with a red handle. Now there is a model for it, `wrench`:

- An adjustable wrench: worn steel, one fixed and one moving jaw, the thumb screw between them, and a red grip with ribs.
- One mesh, 268 triangles, 0.32 wide, 1.21 long and 0.14 thick, in studs. A small sheet of its own, `tools.png`,
  256 x 256. So no sheet that is in Roblox already changes.
- The jaws are 0.108 apart, and a wheel nut is 0.100 wide. They go around the nut and not in front of it, as the blocks did.
- `Mount` is the middle of the bolt's face. Its minus z looks out of the bolt at the player, and the handle goes up along y.
  So it goes on a bolt point as it is: `Mount` on the bolt, then the turn, then the lean of 8 degrees that the game has
  in its code. The model itself is straight.
- `check_tools.py` holds it on all four nuts of the Kettu's wheel in all eight steps of a turn. It never goes into the rim
  or the tyre.

**For the coder:** `Models:Get("wrench")` finds it once `wrench.rbxm` is there, which needs the upload. Nothing else has to change
for it. The main piece is the only mesh, `Wrench`.

## 2. The block in the cab (finding V4a)

**What it was.** The van's own housing over the front wheel, a part of the mesh `Body`: a square box, 1.4 wide, 1.5 high and
painted flat grey. The camera of the developer's picture was found from eleven places in it (the corners of the gauges, the
pedals, the steering wheel, the choke), within 4 pixels. Seen from there, the box's edges lie on the block's edges. The
dashboard's lower edge lies above it, so the dashboard is not the block.

**What it is now.** The front wheel turns inside it, so it can't go away. But it no longer looks like a box:

- It follows the wheel's arch, from the floor up to under the dashboard, in flat sides of 15 degrees, as the arch itself has
  them. So the metal is equally thick everywhere. Its inner edge is round.
- The floor's black rubber mat goes on over it, with the same ribs, a moulded border before the round edge, dirt and salt, and
  a patch that boots have rubbed grey. It has 45 pixels for each stud, and the floor beside it 21.
- The clutch and the brake hang free in front of it now. They were stuck in the box. Their arms go past the housing at
  0.03 studs, and their pads at 0.18. The steering column still ends inside it.
- The other side of the van is its mirror image, so the friend's feet get the same.

**What stayed.** All 17 mesh names of `van_body`, all its points and `Mount`, the housing's inner wall and its height. The wheels
still steer to 40.9 degrees and lift by 0.29 without touching (`check_models.py`). `van_body` has 2,496 of its 2,600 triangles,
and the whole van 5,420 of 5,500. Nothing on the outside changed.

**For the coder:** nothing to do. The housing doesn't collide, as before.

## 3. The painted dials (finding V2, the picture below the game's own dials)

The game draws its own moving dials over the painted ones as soon as a van has loaded. On the branch `van-speed-dial` (pull
request 156, not merged yet) the right one becomes a speedometer. The paint still showed a temperature dial there, so a player
would have seen it jump. The paint has the new face now:

- Left the revs, right KM/H from 0 to 140, and between them a small gauge ENGINE from a blue C to a red H. The three lights
  IGNITION, BATTERY and CHOKE stand below it. All needles rest.
- Every place and size comes from that branch's `dialPanel.luau` (commit 9b92c95), as shares of the panel. A change there has to
  be made here too, in `DIALS` and `LIGHTS` of `paint_van.py`.
- Only the picture `van_inside.png` changed, and on it only the mesh `Gauges`. No place on the sheet moved, so `van_inside.glb`
  is the same file.
- The picture and that branch can come into the game in any order. The game's dials cover the paint, so until both are in, a
  player sees at most another face for a moment.

## 4. The upload

Five files went up on 27 December 2026 with the developer's yes: `tools.png`, `pack_tools.glb`, `body_van.png`,
`pack_body_van.glb` and `van_inside.png`, 1.26 MB together. Then `wrench`, `van_body` and `van_inside` were put together in an empty
Baseplate and saved in `assets/models/rbxm`. The numbers, and what changed, are in `assets/models/done/van-models-2.md`. The game
gets the models when these three files are copied into `ReplicatedStorage/Models`. No code of the game changes for it.

`check_rbxm.luau` and `studio.py` know the lists of points by name, and `tools_points` has to go into `LISTS` in both. Both scripts
are shared, so this branch leaves them as they are.

## Chosen while the developer slept

| Question | Chosen | Why |
|---|---|---|
| Which wrench? | An adjustable one with a red grip | Mirja's price list calls it that, one size fits every bolt, and the red handle is what players know from the blocks |
| Which jaw moves? | The one on the right, as the player sees it | A real one is turned towards its moving jaw, and a bolt gets tight to the right |
| Where does its paint go? | On a new small sheet, not on one that is there | A changed old sheet would have to go up again, with every model on it |
| What is the block? | The housing over the front wheel, and not the dashboard | The developer's own picture says so, see section 2 |
| What becomes of it? | A housing that follows the wheel, under the floor's mat | The wheel needs the room, and a real van has just that at the driver's feet |
| How round is its edge? | 0.20 studs, and the arch below is slanted by 0.12 | A smaller edge can't be seen from the seat, and the metal must stay thick |
| Are the painted lights lit a little? | No, dark as in the game | Else they would jump when the game's own come |
| Does the handle lie flat? | It comes 0.04 studs towards the player behind the head | Flat, it would lie in the tyre |

## Tried, and not tried

- `check_tools.py` and `check_models.py` say yes to every line.
- The van's old and new pictures were laid over each other: outside the cab nothing changed.
- `pack_upload.py` compared every corner of the packed files with the single ones, and `check_rbxm.luau` still says yes to the
  finished models that are in the game now.
- `try_studio.luau` played the way from the packed files to the finished models through on this PC, without Roblox. As the shared
  scripts are now, it stops at the wrench. With `tools_points` in both lists (tried in a copy) it saves all 193 models, and all
  11,516 checks say yes.
- In Studio all 26 meshes of the three models are at most 0.0001 studs off. `check_rbxm.luau` says yes to all 11,534 lines with
  `tools_points` in its list, and one NO without it (`wrench.rbxm is in points.json`).
- Not tried: the game and a phone. That needs the three files in the game's branch.
