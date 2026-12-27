# A place for the van's petrol in the save

Branch `petrol-in-the-save`, from `day-base-26`. A small step before `van-petrol`, because it changes a shared file.

The farm's record keeps a list of its vehicles, each with a few numbers of its own. The van's petrol is one of them now:

| Key | Meaning | Unit | Range | Saved? |
|---|---|---|---|---|
| `fuel` | Petrol | L | 0 to 50 | Yes |

Nothing in the game writes or reads it yet. `van-petrol` does.

- File 04, section 6 already says that a vehicle's record holds "the van's and Tuisku's fluids".
- The Kettu's petrol has the same key, but in the record of its tank, which is a part (file 01, section 14.2).
- A farm saved before this has no `fuel`. Its van gets the petrol of a new one.
- A build from before this takes the number out of a farm that has it, and the rest of the farm stays.

## For `docs/game-design/`

File 01, section 14.2, the table "Values for each vehicle" needs the row above.

## Chosen while the developer slept

| Question | Chosen | Why |
|---|---|---|
| Does the farm keep how much petrol is in the van? | Yes | Otherwise leaving and coming back would fill the tank for free |
