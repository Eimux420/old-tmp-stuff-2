# Hunger and food

Branch `hunger-food`, on top of `warmth-fixes`. Order 6 of Phase 1 (`docs/game-design/07_phase_1.md`).

## What the player gets

- A second bar with a bowl, beside the warmth bar. Full to empty takes 30 minutes.
- Below 40% you get cold a little faster, and below 20% you walk slower. At 0% you faint, and wake up at home with half
  of it back. After a break it stands at 60% or more.
- Food on Mirja's counter. It goes into the backpack, which has eight places. One tap eats it in two seconds, also while
  you walk.

| Food | Price | Hunger | Warmth | And |
|---|---|---|---|---|
| Rye bread, 4 slices | 12 D | +12 a slice | | |
| Meat pie | 18 D | +45 | +20 | 15% less cold for 6 minutes |
| Cinnamon bun | 6 D | +15 | | |
| Coffee | 5 D | | +10 | 50% less cold for 3 minutes |

## How it works

- `SurvivalServerService` moves both bars once a second, and sends hunger with the message `hunger`. `Give` takes a buff
  and its seconds. The same buff again doesn't add up: the longer one counts.
- `BackpackServerService` keeps the food in the drawer `backpack` of the player's record. The remote `Use` carries the
  food's id. A portion leaves the backpack at the end of the two seconds, so nobody loses a pie by fainting or leaving.
- `ShopServerService` sells goods with `Give` straight to the buyer. They take no spot on the counter. When the backpack
  is full, no money goes.
- The food stands on a board above the shelf on Mirja's counter, out of plain shapes.
- On the screen: the bowl beside the snowflake, and the button **Food** (B, or left on the gamepad's cross) beside View
  with the list. The button of `UseSystem` keeps clear of it.

## Chosen while the developer slept

- **Food belongs to who bought it, and not to the farm.** A part that a guest buys stays on the farm they play on,
  because it goes into that farm's Kettu. Food goes into the guest's own backpack, which is in their own save, and only
  they can eat it. So they take it along when they leave.
- **For Halvor's note, what a guest buys counts for the farm they play on**, as with parts. A coffee doesn't count as food.
- **An open bread is finished before the next one.** You tap the food and not a place in the backpack.
- **Coffee and pie stay hot in the backpack.** File 02 lets a mug go cold after 60 seconds. That needs the thermos, which
  comes later.
- **Mirja asks before a second one.** The button stays on the pie after you bought one, so within 20 seconds the next
  press only says "You have the meat pie. Press again for another one."
- **Food needs empty hands too.** With a battery just bought in the hands, the button jumped to the bread above it, and
  the third press on E bought that. Found while playing.
- **The button says Food.** "Backpack" and its key don't fit on a button of this width.
- **The list closes in a seat and in Work mode.** On foot it stands at the side, and you can walk and eat. A hungry player
  eats in a seat with the food button (`one-tap-to-eat.md`).
- **Below 20% a warning says why you are slow.** The bowl pulses from 40% on, or stands still for somebody who asked their
  device for less motion. Since `hunger-warning.md` there are three warnings, and the last one stays until you eat.
- **The buffs of a pie and a coffee aren't in the save.** They last six minutes at most.
- **A break fills hunger up to 60%, and warmth to full**, as `Needs` already had it.

## How it was tested

- Specs cover the rules, the save's drawer, eating, the shop, the bar's messages and the buffs.
- Played in Studio on top of the newest `order-1`, on a wide screen and as a Galaxy A06 in landscape:
  - Three presses on E buy one battery. It is in the hands, and 180 D are left.
  - The pie is bought once, and the second press only asks. Eaten at 15%, it fills the bowl to 60%, and you walk at
    full speed again.
  - Fainting from the cold with a battery in the hands, and from hunger. Afterwards walking and the list work.
  - The marks of the letters stay until the button to post is there. In the van they stay, with "Get out to post it".
- Playing found these, and all are mended:
  - Food could be bought with full hands (see above).
  - The walking keys still worked behind the white screen and while reading, with the older player scripts of a new
    Baseplate. `UseClientService` now rests both kinds.
  - The food's cards hid the food, so the board hangs lower and the cards are flatter.
  - "Get out to post it" was cut off at the edge, and lay on the Battery box on a phone. It now has one place in the
    middle, and in a seat the marks stay behind the gauges.
  - On a phone the open list lay on the big button. The button now goes beside it, and the list is in front of warnings.
- After the merge with `order-1` came two things that only specs have tried: the goal "Food and battery", and that somebody
  who gets a new body while they faint stays where that one is, and isn't carried to the stove.
- **Not tried:** a gamepad (Studio's test keys don't reach the pad's buttons), so whether the stick still walks while a
  food is chosen, and whether A eats without a jump. Also drinking a coffee, and the list in Work mode.
- **A long refusal on a small phone**, such as "Put the battery down first", can be too wide to go beside the open list.
  Then the list is in front of it.
- One review by a helper: two overlaps on small phones and a late warning, all fixed.

## Open question

- **A new player can faint from the cold within ten minutes.** Warmth starts at 55%, and outside it fell from 49% to 46%
  in 18 seconds. So somebody who never goes inside faints after about 6 minutes. Hunger is no danger there: it lasts 30
  minutes. My proposal: nobody faints from the cold in the first ten minutes of their first visit.
