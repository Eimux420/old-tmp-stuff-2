# The goal says where

Branch `goal-says-where`, on `first-bread`. Piece 4 of `new-player-hints.md` (pull request 163).

The card at the top said what to do, but not where. With "Light the stove" on it, a new player looked for the stove in the
barn.

## What the player gets

In the first 45 minutes of all play the card has a second, smaller line. Everybody else keeps the card with one line, also
on the same farm at the same time.

They get a second line only while something comes before the goal: "Eat something" or "Lower the car", and below it "Wheels 0
of 4". Before, both stood in one line, "Eat something. Wheels 0 of 4", and the tester found that odd to read.

| The card of a new player | The second line |
|---|---|
| Light the stove | In a seat: *Drive to the house*. On foot: *It is in the house* |
| Eat some bread | *It is in your bag*. In a seat there is no bag, so the wheel comes first there |
| 1 of 3: Take a wheel | *From the left barn wall* |
| 2 of 3: Put it on | *On the orange car* |
| 3 of 3: Four bolts | *Press Work on wheel* |
| Wheels 1 of 4 | *The same way again* |
| Lower the car | *Hold the button in front* |
| Food and battery 0 of 2 | *Buy them in the village*, and in the village *At Mirja's shop* |
| Deliver the letters | *Take them at the board*, then *6 letters left* and so on. With a battery in the hands: *Load the battery first*. Nothing for a guest who did the letters on another farm, because the board may be empty for them |
| Pump and gasket 0 of 2 | *At Mirja's shop, 185 D*. The price is for what is still missing |
| Battery and seat 0 of 2 | *Home is Koivuranta*, the name of their own farm. At home: *In the barn* |
| Eat something | *It is in your bag*, or where to buy it |

- "Eat some bread" is the only new goal. It comes when the stove burns, and it goes when they eat or take a wheel.
- A new player never sees two goals at once.
- On the smallest phone (568 x 320) the second line isn't there. It would be 9 pixels high, and nobody can read that.

## How it is built

| File | What |
|---|---|
| `StorySystem/SystemPackage/GoalRules` | New: every word of the card, for new players and for everybody else. It asks nothing of the game, so its spec tries every goal |
| `StorySystem/Implementation/_StorySetup` | Collects what the rules need to know, such as the place, the seat, the bag and the letters. It looks when something happens, and once a second |
| `StorySharedService.MoreAttribute` | The second line on its way to the player's device, beside `LineAttribute` |
| `HudClientService:SetGoal(words, more)` | `more` is the second line, for every system that shows a goal |
| `HudClientService/_GoalNote` | Both lines on the same page. The second one stands on the page's printed line |
| `MapSharedService:IsInVillage`, `JobServerService:IsPayDue`, `BackpackRules.hasFood` and `isBegun` | Small questions for the rules |

The page has the size that it had. On a phone a higher one would lie on the buttons while you drive.

On a PC a goal alone stands in larger words now, 29 and not 23 pixels at 1080p. They had one size on every screen, and the
second line would have been larger than the first on a big monitor.

The ids of the notes stay, and nothing in a save changes.

## Chosen while the developer slept

| Question | Chosen | Why |
|---|---|---|
| What if they eat on the first day, leave, and come back? | "Eat some bread" doesn't come again while a bread with a bite is in the bag | The save has no place for "has eaten", and a new one is not worth it |
| One of two things is bought | "Buy it in the village" | "Them" would be wrong |
| All letters are posted, and the pay takes some seconds more | "Your pay comes soon" | Without it the card would send them to the board again |
| "Lower the car", and they drive away | The next goal, until they are on their farm again | They can't do it from there |
| The box MOTOR, the engine and the supper | One line, as today | The plan has no words for them yet |
| "Four nuts" or "four bolts" on the old card | Bolts | Every other place in the game says bolts |

## Try it

1. Press Play. The card says "Light the stove", and below it "Drive to the house".
2. Press **E** to get out. Now it says "It is in the house".
3. Light the stove. The card says "Eat some bread". Press **B** and click on the bread: the first wheel comes.
4. Press **T**. **Next note** goes through all the goals, and **New player on, off** gives you the card with one line.
5. With that card, press **T** and **Hunger 15%**. It says "Eat something", and the goal stands below it in smaller words.

## How it was tried

In Studio, alone, on 27 December, in one build with day-base-29 and my other pieces.

- **Next note** went through all the goals of a new player. Each fits in its two lines.
- In windows of 1280 x 600, 1920 x 1080 and 2554 x 1462 the first line is larger than the second.
- In the seat it said "Drive to the house", and after getting out "It is in the house". "Eat some bread" came on foot. In the
  seat the wheel came first.
- As a player who isn't new: one line for every goal. At 15 % and at 1 % "Eat something" came, with their own goal below it,
  and at 30 % nothing changed.
- Hungry with bread it said "It is in your bag". With an empty bag on the farm it said "Buy it in the village", and the yellow
  mark went to the van.

Not tried: a car on its jack with four wheels. I only set the words "Lower the car" and "Food and battery 0 of 2" to see how
they look, and both are easy to read. A whole letter round and a second player on the farm neither.
