# The goal of a new player, three mends

Branch `goal-mends`, on `firewood-job` (pull request 203). Finds 3, 8 and 13 of the second play (`second-play.md`).

## What was wrong

- **7 D short.** After petrol, battery, bread and the letters a new player has 178 D, and the pump and the gasket cost 185 D.
  The card and the yellow mark sent them to the shop, where they could not pay. Nothing said how to earn the rest. The job
  board said "Take 6 letters 80 D", and only after a press "No more letters today".
- **The battery and the van.** At home, with the new battery in the hands, the yellow mark said "Van". The note on the farm
  still asked for food, and the mark went by that.
- **The note was one step ahead.** The card said "Eat some bread", and Halvor's note said only "Start with the wheels".

## What the player gets

Whoever lacks money for what the card asks them to buy is sent to work first:

| When | The second line of the card | The yellow mark in the village |
|---|---|---|
| The board has letters or logs for them | *Earn 7 D at the board* | Jobs |
| They have the letters | *Post 6 letters* | The letters have their own |
| They do the logs job | *Bring 5 logs* | The logs have their own |
| The pay is on its way | *Your pay comes soon* | None |
| The board has nothing until the morning | *New jobs come at 07:00* | None |

- This counts for the battery and the food, for the pump and the gasket, and for food when they starve.
- At home the mark leads to the van as long as there is work in the village.
- An empty job board says "New jobs come at 07:00" on grey tape, before anybody presses it.
- On the farm, a part in the hands shows the way: to the barn, and in it to the Kettu. A part of the engine leads to the barn
  only, because the engine stands beside the car. A broken part leads nowhere.
- With the new battery in the hands the card says *Fit the battery first* at home, as it says *Load the battery first* in the
  village.
- Halvor's note in the barn says "Eat some bread first. Then start with the wheels."

As before, only a new player has the second line and the mark. The grey tape on the board is for everybody.

## How it is built

| File | What |
|---|---|
| `GoalRules` | `lacks` says how much money is missing for what the card asks them to buy. `howToEarn` has the words for that |
| `GoalPlaces` | `IsShort` leads to the board. `Holds` knows a part of the Kettu, a part of the engine and anything else |
| `LogsServerService:GetNextWork` | What the clock shows when a player finds work again, or nil while there is some |
| `UseClientService:Change` | A system changes what a button of the server's says on this device. It is coder-d's, line for line as in pull request 204, so both can come in either order. The board says with it when new jobs come |
| `NoteCatalog` | The words of the second note |

## Chosen while the developer slept

| Question | Chosen | Why |
|---|---|---|
| 178 D is enough for the pump. Shop first or work first? | Work first | It ends with both parts either way, and "Earn 7 D" is one clear thing to do |
| What counts for food? | The cheapest one, a cinnamon bun for 6 D | Whoever can pay that isn't stuck |
| Does the note on the wall change once they ate? | No | It is a paper, and Halvor wrote it before |
| Two jobs come back at different hours | The board says the sooner one | That is when there is something to do |

## Try it

1. Press Play and get out of the van with **X**. Press **T**, and then **Next note** until the card says **Pump and gasket 0 of
   2**. If the card has no small second line, press **New player on, off** once.
2. In the same list, under **Money**, press **Take it all** and then **+ 100 D**. The card says **Earn 85 D at the board**, and
   the yellow mark says **Van**.
3. Press **Village**. Now the mark says **Jobs**. Walk there and take the letters: the card says **Post 6 letters**.
4. Press **T** and **Letters done**. That pays 80 D, and the card says **Earn 5 D at the board**: the board has logs now.
5. Press **+ 100 D**. The card says **At Mirja's shop, 185 D**, and the mark says **Shop**.
6. Buy a battery and drive home with it. Take it out of the van there: the mark leads to the barn, and in it to the orange car.
7. Once you did the letters and brought all 8 logs, the board says **New jobs come at 07:00**, and you can't press it.
