# The opening

Branch `opening`, from `order-1`. Order 6 in `docs/game-design/07_phase_1.md`, and the first minute of the main plan,
section 6.

**So far there are only the rules and their specs.** Nothing in the game uses them yet, so playing it shows no change.

## What a player gets

A stranger opens their eyes at the wheel of the van, at the gate of their farm. Snow falls, the radio reads out the
temperature, and two big prompts say PULL CHOKE and HOLD TO START.

| Who comes | Where they appear |
| --- | --- |
| The owner, while the farm's stove was never lit | At the wheel of the van |
| A guest, while it was never lit and the van still waits at the gate | Beside the driver |
| Anybody, when the seat meant for them is taken and no other is free | On their feet at the gate |
| Anybody, once the stove was lit on any day | In their bed |
| Anybody, before the stove was lit, when the van has left the gate | In their bed |
| Anybody who died, by Reset or by a fall out of the world | In their bed |
| Anybody whose farm is not ready | Nowhere yet. They wait behind a dark screen with a line of text |

## The rules

- `ArrivalRules.choose` turns the facts into one of these places. `ArrivalRules.pickBed` gives each player a bed of their
  own, and they keep it.
- `RadioLine.write` makes the radio's words from the air and the hour: "Minus 18 this morning in Frostvik."

Both are in the new `Core/ArrivalSystem`.

## What comes next, in small steps

1. **One place decides.** `ArrivalServerService` loads every body, from `ArrivalRules`. `Players.CharacterAutoLoads` goes
   off in `default.project.json` in the same commit, because alone it leaves everybody outside the world. The gate's
   `SpawnLocation`, `startPlayersAt` in the farm's `Arrival` and `_FirstLookSetup` go away then.
2. **The facts.** The farm says when it is ready (`FarmServerService.Ready`). The story knows whether the stove was ever
   lit (`GetStory(farmId).facts.stove`), and that is already saved. The van says who sits where.
3. **Into the seat.** The server lets the player in and seats them (`VehicleServerService:LetIn`), and the device looks out
   of the windscreen. Whoever faints still wakes up beside the stove, as now.
4. **The radio line and the two prompts.** The line stands as text in a fixed place of the HUD. The prompts are the choke
   and Start that the van has, only bigger, until the engine runs for the first time.
5. **The wait.** A dark screen with one line until the farm and the ground around the player are there.

## Chosen while the developer slept

- **Whoever dies wakes up in bed, also before the stove was lit.** The van may be anywhere by then.
- **A guest never gets the wheel** of somebody else's van at the start. They can still take it later, with the button.
- **When all four beds are taken,** the next one shares the first bed.
- **The radio is text only for now.** A voice would be an upload.
- **The parts of the day:** morning from 4, afternoon from 12, evening from 18, and "tonight" from 22 to 4.

## What was tried

Only the specs of the rules.
