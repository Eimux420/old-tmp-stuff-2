# Phase 1, shared code

Branch `phase-1-shared`, from `main`. The first of two pull requests with the code that every later piece
of Phase 1 builds on. Nothing new shows in the game, except one line in Studio's Output.

## A record for each farm and each player

A record is everything the game has to remember about a farm or a player. It has a drawer for each
system. The money of a player lies in the drawer `money`, and the parts of a farm in `parts`.

A system describes its drawer in one file in its own folder. The file's name ends in `Drawer`, and
`EconomySystem/Implementation/MoneyDrawer.luau` is the example to copy. It says:

- whose record the drawer is in
- what a new farm or player has in it
- what is wrong with it, or nothing. With a mistake, nothing of the whole save is written
- if it wants to, how to make it smaller for the store, and how to put an old one right

The system hands that file over once, in its `Init`:

```luau
SaveServerService:AddDrawer(StoveDrawer)
SaveServerService.FarmOpened:Connect(function(farmId, owner) ... end)
```

After that it asks for its drawer and changes it in place:

```luau
local stove = SaveServerService:FarmDrawer(farmId, StoveDrawer)
```

| Call or signal | What it does |
|---|---|
| `AddDrawer(drawer)` | Gives every farm or player this drawer. In `Init` only |
| `FarmDrawer(farmId, drawer)` | The live drawer, or nil while that farm isn't on this server |
| `PlayerDrawer(player, drawer)` | The same for a player |
| `NewId(farmId)` | An id for a new thing of that farm |
| `FarmOpened(farmId, owner)` | The farm and all its drawers are there. Put out what is yours, and don't wait. Longer work goes in a thread that `FarmClosed` cancels |
| `FarmSaving(farmId)` | Write into your drawer what only the world knows, such as where a loose part lies. Don't wait |
| `FarmClosed(farmId)` | The farm is gone from this server. Take away what is yours |

For everybody who joins, the save code of Phase 0 opens a save. It is in the server's memory only, so a farm
is gone when you press Stop. `live-save` (order 7) puts Roblox's data stores there, in
`SaveSystem/Implementation/_SaveSetup.luau`.

In Studio the Output shows `[Cold Start] Farm opened: <farm>, for <name>`, beside the `Data OK` line that
was there before.

## Where a thing can be

`Shared/Places` is the list. The save code refuses a place that isn't in it. New are:

- `cargo:<vehicle>:1` to `4`, the van's four cargo places
- `ground`, loose on the map outside the farm. `world` is still loose in the farm's own yard. Both need a
  position
- `hands:<user id>`, for messages only. A save with it is refused. A thing in somebody's hands keeps the
  place where it was last in its record, so it is back there when the player leaves. Who holds what is up
  to the carrying system

## Small helpers

| File | What it is for |
|---|---|
| `Utilities/Signal` | How a system says that something happened, so others can listen without touching its folder |
| `Shared/ThingId` | Ids such as `4ldqpds.2z`: the farm, a dot, and a number that farm never used before |
| `Utilities/Permissions` | "May this player use, fit or loosen this?" Yes to everyone, until `crew-join` sets a rule |
| `Utilities/PlayerControls` | Lends out the camera, the thumbstick, the chat, jumping and the seats' buttons. Each goes back to normal after its last borrower |
| `Utilities/Screen` | The size of the screen, how much larger things are drawn on it, and the controls in use |
| `Shared/Theme` | The colours, fonts and smallest sizes of everything on the screen |

## Chosen while the developer slept

- **The shape of a save changed, and the schema is still 1.** A schema only counts up once players have
  saves, and nobody has one yet. `cash` is now in the player's drawer `money`.
- **A drawer that an old save doesn't have** is from before its system existed, so the farm gets a blank
  one. That way a new system needs no new schema. The drawers `ids`, `parts`, `vehicles` and `money` are
  different: a save without one of them is broken, and doesn't open. `live-save` should mark every drawer
  that exists by then in the same way (`IsAlwaysThere`).
- **Parts and vehicles have their drawers in the save system's folder**, because the parts, the
  carrying, the cars and the farm all work with them.
- **An id has the farm in it.** The plan's example was `k3f`, which two farms could both have. The longest
  one has 15 characters, so messages to the server now let 16 through instead of 12. A part that goes over
  to another farm gets a new id there.
- **For `live-save`:** when a system fails to load, its drawer is missing on that server, and new saves
  are written without it. While saves are only in memory that harms nobody. Before they are real, the
  server has to refuse to open any save without all the drawers it should have.
- **Money has a system of its own**, `EconomySystem`, with only its drawer in it. `mirja-shop` goes on from
  there.
- **The old screens keep their own colours and camera code tonight**, because others work in those folders.
  `van-cold-start` and `one-button` move theirs over to the helpers.
- **The fonts are Builder Sans**, as in the driving screen and the cold start. The part system still has
  Gotham.

## How it was tested

- Specs for every helper, for the drawers, and for the service with two made-up systems and two players.
  They run in CI on each push.
- One spec looks through all systems for files that end in `Drawer`, and checks that a new farm with all of
  them can be saved.
