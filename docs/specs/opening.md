# The opening

Branch `opening`, from `order-1`. Order 6 in `docs/game-design/07_phase_1.md`, and the first minute of the main plan,
section 6.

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

- `ArrivalRules.choose` turns the facts into one of these places. `ArrivalRules.pickNumber` gives each player a
  number of their own, which they keep. It says which bed is theirs and where they stand at the gate, so nobody appears
  inside somebody else.
- `RadioLine.write` makes the radio's words from the air and the hour: "Minus 18 this morning in Frostvik."

- `BigPrompt.write` picks the big words for somebody who never started an engine: one thing to do at a time.

## How it works

- **`ArrivalServerService` gives every player their body,** and nothing else does. `Players.CharacterAutoLoads` is off in
  `default.project.json`. It asks for the facts, waits until the farm stands, loads the land there, and asks once more
  right before it puts the player down, because somebody may have taken the seat meanwhile.
- `_ArrivalSetup` tells it about the farm, its van and its beds. Whether the stove was ever lit is the story's fact
  `stove`, which the farm saves already.
- A body that died while it still loaded, by Reset, counts for nothing, and the player gets another. Roblox makes only one
  body at a time for each player.
- When the farm goes away, such as with "Leave and come back", everybody on it arrives once more.
- `_ArrivalViewSetup` is the player's side: a dark screen until they are there, the way they look, and the radio line for
  9 seconds.
- The farm no longer starts players. Its hidden `FarmGate`, `FirstLook` and `_FirstLookSetup` are gone. One line of
  Coder B's `_FarmSetup` went with them.
- Whoever faints still wakes up beside the stove. That belongs to `HomeSystem`.

## Chosen while the developer slept

- **Waking up in bed means standing at its foot,** with a look into the room. A body that lies down needs an animation.
- **Whoever dies wakes up in bed, also before the stove was lit.** The van may be anywhere by then.
- **A guest never gets the wheel** of somebody else's van at the start. They can still take it later, with the button.
- **When all four beds are taken,** the fifth player shares the first bed and stands one step farther into the room.
- **The radio is text only for now.** A voice would be an upload.
- **The parts of the day:** morning from 4, afternoon from 12, evening from 18, and "tonight" from 22 to 4.

## What was tried

The specs of the rules, the radio and the big words. Played alone on a PC:

- Join: a dark screen, then at the wheel. Snow falls, and the radio says "Minus 13 this morning in Frostvik." PULL CHOKE
  stands there, and after three presses of C it says HOLD TO START.
- Reset, and a fall out of the world: at home after 3 to 4 seconds.
- "Leave and come back" before the stove was lit: back at the wheel. After it: at home.

After that round the review brought in the player numbers and the rule about one body at a time. Those were not played.

Not tried: a second player, a phone, at night, and the whole way to the house. The line under the lights now hides while the
big words show, and that was not looked at in Play.

## Open

- If building a farm fails, its players stay on the dark screen until the owner leaves. The mend belongs in Coder B's
  `_FarmSetup`. No saved farm is known that does it.
- The dark screen stays until the map is built, which took 11 seconds in Studio. The main plan wants the van after 5. Players
  waited for the map before too, only without a screen.
