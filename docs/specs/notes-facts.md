# Halvor's notes see the letters, the battery and the seat

Branch `notes-facts`, from `order-1`. What a review and the tester found in the notes, before the developer's first round.

## What changed

1. **No note is skipped any more that the game can already see.** After the battery is bought comes "Deliver the letters",
   then "Pump and gasket", then "Battery and seat". Only the box MOTOR and the engine are still passed. The old battery from
   the barn doesn't count, because the dashboard stays dark with it. `hasPower` answers that for the notes and the dashboard.
2. **What a guest buys belongs to the farm they play on,** and stays there when they leave. `FarmServerService:GetFarmOf`
   says which farm that is, for the goal, the notes and Mirja's counter.
3. **The goal says "Battery"** and not "Food and battery", because nobody sells food yet.
4. **The card:** N no longer opens it behind the open list of a box. The second tap of a double tap on **Read** doesn't close
   it. E closes it too, as everybody presses the same key again.
5. **At the house door E opens the door.** The paper could be read from 9 studs and the door only opened from 7, so between
   the two there was only "Read". Now both work from 7, and the paper counts as 6 studs farther away. Whoever looks at the
   paper itself still gets "Read". The same holds on the job board, where "Take 6 letters" is what most people want.

## For the other coders

- `hunger-food` puts two lines back in `NoteCatalog`, at the note `shop`: `"You need food and a battery. Mirja's shop, in the
  village."` and the goal `"Food and battery"`. It also adds `NoteCatalog.Food` to `AddFacts` in `_StorySetup` and says when
  food is bought. The spec of `NoteRules` expects "Battery" until then.
- A thing that a player pays for goes to `FarmServerService:GetFarmOf(player)`.

## Chosen while the developer slept

- **A guest who delivers the letters** does it for the farm they play on, as with what they buy.
- **Letters that the owner delivered before their farm stood** count once it stands.

## What was tried

Specs for the wiring (letters, purchases of a guest, the seat, a broken, an empty and a good battery), for whose farm a
player plays on, for the order of the notes, and for the door and the paper from 2 to 9 studs. They run on GitHub.

**Not played:** no Studio window was free. So nobody has looked at the card with E, the double tap or the job board yet.
