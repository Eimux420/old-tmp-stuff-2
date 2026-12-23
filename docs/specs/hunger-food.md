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

- **An open bread is finished before the next one.** You tap the food and not a place in the backpack.
- **Coffee and pie stay hot in the backpack.** File 02 lets a mug go cold after 60 seconds. That needs the thermos, which
  comes later.
- **Mirja asks before a second one.** The button stays on the pie after you bought one, so within 20 seconds the next
  press only says "You have the meat pie. Press again for another one."
- **Food needs empty hands too.** With a battery just bought in the hands, the button jumped to the bread above it, and
  the third press on E bought that. Found while playing.
- **The button says Food.** "Backpack" and its key don't fit on a button of this width.
- **The list closes in a seat and in Work mode.** On foot it stands at the side, and you can walk and eat.
- **Below 20% a warning says why you are slow.** The bowl pulses from 40% on, or stands still for somebody who asked their
  device for less motion.
- **The buffs of a pie and a coffee aren't in the save.** They last six minutes at most.
- **A break fills hunger up to 60%, and warmth to full**, as `Needs` already had it.

## How it was tested

- Specs cover the rules, the save's drawer, eating, the shop, the bar's messages and the buffs.
- **Not played yet.** No Studio window was allowed. To look at first: the bowl's shape, the food's cards above the shelf,
  the list on a Galaxy A06, and the gamepad: whether the stick still walks while a food is chosen, and whether A eats
  without a jump.
- One review by a helper: two overlaps on small phones and a late warning, all fixed.
