# The goal beside the slice of bread

Branch `goal-beside-the-bread`, on `goal-says-where`.

On the smallest phone (568 x 320) the card with the goal lay on the slice of bread while you drive. The ui-designer saw it
while playing. Between the bread and the money there are 73 pixels, and the smallest card was 100 wide.

## What the player gets

- The card never lies on the thermometer or on the bread.
- On a small phone it is a whole card now, with both lines, in a seat and on foot. Before, it was half as large and cut the
  end off "Food and battery 0 of 2".

The money is there for six seconds after it changes, and at Mirja's counter. The bars are at the top only in a seat and in
Work mode. So the room of both is empty most of the time, and the card takes it.

| Phone, 568 x 320 | The card, by calculation |
|---|---|
| In a seat | Whole, 200 pixels wide, between the bread and the Test button |
| In a seat, for the six seconds of the money | Half as large. It starts beside the bread, and the envelope lies on its right end |
| On foot | Whole |
| On foot, at a counter | 173 pixels wide, beside the envelope, with both lines |

Phones of 695 pixels and more have room for everything, and there nothing changes. Nor does it on a PC.

## How it is built

| File | What |
|---|---|
| `HudClientService/_Top` | `roomFor` gives the card its room. `IsTaken` knows whether something stands in the two places |
| `HudClientService:Fill(place, build, isShown)` | `isShown` is new, for what comes and goes: the bars and the money say when they are there |
| `HudClientService/_GoalNote` | `middleIn` keeps a card that is too wide off the bars. On a phone a new goal grows to the right, away from the bread |

## Chosen while the developer slept

| Question | Chosen | Why |
|---|---|---|
| A smaller card, or more room for it? | More room | At half the size a child can hardly read it |
| What gives way for the money? | The card, for six seconds | The amount is new and the goal isn't |

An idea for later: the place of the Test button is kept free for every player, and only the developer has that button. Without
it the money could stand at the right end, and the card would have 78 pixels more on every phone.

## Try it

1. In Studio open **Test > Device**, and choose a phone of 568 x 320.
2. Press Play. You sit in the van. The card stands beside the slice of bread and touches nothing.
3. Tap **Test**, then a button under **Money**. The envelope comes, and the card makes room for it.
