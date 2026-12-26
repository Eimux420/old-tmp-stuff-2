# The goal says that you have to eat

Branch `eat-in-the-goal`, on top of `needs-while-driving`.

At 20% hunger and less, the page at the top says **Eat something** before the goal: "Eat something. Light the stove". It comes
together with the red strip "You are very hungry" and stays after the strip has gone, until the player has eaten above 20%.

- While it stands there, the three steps for the first wheel and "Lower the car" wait. All of it together is too long for the
  page, and food comes first.
- `SurvivalServerService.HungerStageChanged` is new. It says when somebody gets hungry, starves, or has eaten. The story
  listens to it, so the line changes in the same second.
- Everybody gets it, not only new players, because a starving player walks slower and faints soon.
