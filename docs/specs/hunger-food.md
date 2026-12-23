# Hunger and food

Branch `hunger-food`, on top of `warmth-fixes`. Order 6 of Phase 1 (`docs/game-design/07_phase_1.md`). **In work:** only
the rules of the food and the backpack are there. Nobody gets hungry yet.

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

## Still to do

1. The save's drawer `backpack`, and `BackpackServerService` with the remote `Use`: the food's id, two seconds, one at
   a time.
2. Hunger on in `SurvivalServerService`, with the message `hunger` and what a buff takes off the cold.
3. The food at Mirja's counter. `ShopServerService` puts things on the counter today, so it needs goods that go into the
   backpack, and full hands may buy them.
4. The bowl in the bars, the backpack's button and list, and "Hunger 30%" and "Hunger 15%" on the test panel.

## Chosen while the developer slept

- **An open bread is finished before the next one.** You tap the food and not a place in the backpack.
- **Coffee and pie stay hot in the backpack.** File 02 lets a mug go cold after 60 seconds. That needs the thermos, which
  comes later.
