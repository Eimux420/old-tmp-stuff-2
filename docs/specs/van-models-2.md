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

## Chosen while the developer slept

| Question | Chosen | Why |
|---|---|---|
| Which wrench? | An adjustable one with a red grip | Mirja's price list calls it that, one size fits every bolt, and the red handle is what players know from the blocks |
| Which jaw moves? | The one on the right, as the player sees it | A real one is turned towards its moving jaw, and a bolt gets tight to the right |
| Where does its paint go? | On a new small sheet, not on one that is there | A changed old sheet would have to go up again, with every model on it |
| Does the handle lie flat? | It comes 0.04 studs towards the player behind the head | Flat, it would lie in the tyre |

## Tried, and not tried

- `check_tools.py` and `check_models.py` say yes to every line.
- Not tried: Studio, the game and a phone. That needs the upload, and the upload needs the developer's yes.
