# The goal card on a narrow screen

Branch `small-goal-card`, from `day-base-38`. Find 11 of the second play (`second-play.md`).

## What was wrong

In the van on a small phone "Food and battery 0 of 2" ended after "of", and "Pump and gasket 1 of 2" too.

The card is as wide as the room that is left beside the bread. On a phone of 568 x 320 that is 200 pixels, and then the card is
whole. But a phone with a notch keeps about 45 pixels free on both sides, and there only 112 are left. The money takes as
much for six seconds. The card shrank as a whole then: it was half as high, too, and its second row had no room.

## What the player gets

A narrow card is as high as it has to be for two rows that can be read:

```
| [ ] Food and battery |
|     0 of 2           |
```

- It is 46 pixels high, and a whole one 56. The driver's buttons begin at 62.
- Nothing is cut off, whatever the goal is. The words are not smaller than before, and a count such as "0 of 2" stays in
  one row.
- The steps for the first wheel had three rows, so their words are shorter: "1 of 3: Take a wheel in the barn", "2 of 3: Put
  it on the Kettu" and "3 of 3: Work on its four bolts". A new player has shorter ones already.
- A narrow card still has no second line, such as "Buy it in the village". The yellow mark shows the way.
- A phone with room for a whole card, and a PC, look as before.

It is all in `HudClientService/_GoalNote`: `heightIn` says how high the page is, and `inRows` keeps a count together. The
words for the first wheel are in `GoalRules`.

## Chosen while the developer slept

| Question | Chosen | Why |
|---|---|---|
| Shorter words, such as "Food, battery 0 of 2"? | No | That mends one goal, and the next long one is cut again |
| A new picture of a narrow page? | No, the old one drawn narrower | A new picture is an upload, and it looks right |

## Try it

The words were cut only on phones smaller than those in Studio's list. So there you see only that the card stays readable.

1. In Studio, look right above the 3D view and click the small phone at the left. Click the phone's name beside it, and pick
   **iPhone 7**.
2. Press Play. You sit in the van. Tap **Test**, then **Next note** until the card says **Food and battery 0 of 2**.
3. Tap **Test**, then **+ 100 D** under **Money**. For six seconds the envelope takes room from the card. The card gets
   narrower, and you can still read all of it.
