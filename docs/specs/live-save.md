# Real saves

`live-save`, order 7 of Phase 1. It comes in small steps, each with a pull request of its own.

## Step 1: the shape of a save is settled

Nobody has a real save yet, so this was the last cheap moment to change its shape.

- **Ten drawers are in every save from now on:** money, needs, backpack, know-how, jobs and engine for the player, and ids,
  parts, vehicles and story for the farm. A save that lacks one is broken. It doesn't open, and what is stored stays as it
  is. Before, the player would have got an empty drawer, and lost what was in it.
- **The place of a loose thing may have a fourth number:** how far it is turned. Nobody writes it yet. Older servers refuse
  a save with it, so it would have cost a new schema later.
- **The example save in the tests is a farm of today**, with every drawer, all 55 parts, the van, and each kind of place.
  From the first real save on it stays as it is, and every later version of the game has to open it.

### For the other coders

- A new drawer is still free: older saves get a blank one. Leave `IsAlwaysThere` away for it.
- Another shape or meaning of what is in a save needs a new schema. `SaveSchema.luau` says how.
- coder-b: `ItemServerService` may write the turn of a loose thing as the fourth number of `p`, and has to read a save without
  it.

### How it was tested

Specs at GitHub. Nothing of it shows in the game.
