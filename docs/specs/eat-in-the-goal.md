# The goal says that you have to eat

Branch `eat-in-the-goal`, on top of `needs-while-driving`.

At 20% hunger and less, the page at the top says **Eat something** before the goal: "Eat something. Light the stove". It comes
together with the red strip "You are very hungry" and stays after the strip has gone, until the player has eaten above 20%.

- While it stands there, the three steps for the first wheel and "Lower the car" wait. All of it together is too long for the
  page, and food comes first.
- `SurvivalServerService.HungerStageChanged` is new. It says when somebody gets hungry, starves, or has eaten. The story
  listens to it, so the line changes in the same second.
- Everybody gets it, not only new players, because a starving player walks slower and faints soon.
- The smallest phone (568 x 320) has room for one row of words on the page. Of a goal with two sentences only the first shows
  there: "Eat something." or "Lower the car.", and not half of the second one. `_GoalNote.wordsAt` decides it.
  One long sentence, such as the first step for the wheel, is still cut off there after about 20 letters, as before.

## What was tried

In Studio on 27 December:

- At 15% the page says "Eat something. Light the stove" at once. With more than 20%, and after a faint, it says "Light the
  stove" again.
- The whole line fits at 667 x 375, 780 x 360, 844 x 390, 1920 x 1080 and 2554 x 1462. At 568 x 320 the page says "Eat
  something."
- The scrap with the N and its red ring covers no word on the page at 568 x 320, 667 x 375, 780 x 360, 844 x 390 and
  1920 x 1080, not even of the longest line, "Step 1 of 3: Take a wheel from the barn wall". So it stays where it is.

Not tried: a real phone, and two players of whom only one is hungry.
