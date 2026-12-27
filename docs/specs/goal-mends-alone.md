# The goal of a new player, three mends

Branch `goal-mends-alone`, on `day-base-38`. Finds 3, 8 and 13 of the second play (`second-play.md`).

Pull request 215 has the same three mends on top of the firewood job (203), and it counts the logs too. That one waits for
the day the firewood job comes in.

## What was wrong

- **7 D short.** After petrol, battery, bread and the letters a new player has 178 D, and the pump and the gasket cost 185 D.
  The card and the yellow mark sent them to the shop, where they could not pay for both. Nothing said how to earn the rest.
  The job board said "Take 6 letters 80 D", and only after a press "No more letters today".
- **The battery and the van.** At home, with the new battery in the hands, the yellow mark said "Van". The note on the farm
  still asked for food, and the mark went by that.
- **The note was one step ahead.** The card said "Eat some bread", and Halvor's note said only "Start with the wheels".

## What the player gets

Whoever lacks money for what the card asks them to buy is sent to work first:

| When | The second line of the card | The yellow mark in the village |
|---|---|---|
| The board has letters for them | *Earn 7 D at the board* | Jobs |
| They have the letters | *Post 6 letters* | The letters have their own |
| The pay is on its way | *Your pay comes soon* | Mirja's shop if they can pay one thing, or none |
| No letters until the morning, and they can pay one of two things | *Buy one of them today* | Mirja's shop |
| No letters until the morning, and they can pay nothing | *New jobs come at 07:00* | None |

- This counts for the battery and the food, for the pump and the gasket, and for food when they starve.
- At home the mark leads to the van as long as there is something to do in the village.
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
| `GoalRules` | `canPay` says whether the money is enough for all that the card asks them to buy, for one thing, or for nothing. `howToEarn` has the words for that |
| `GoalPlaces` | `CanPay` leads to the board or to the shop. `Holds` knows a part of the Kettu, a part of the engine and anything else |
| `JobServerService:GetNextWork` | What the clock shows when the board has letters for a player again, or nil while they have work. Their device hears of it when it changes |
| `UseClientService:Change` | A system changes what a button of the server's says on this device. It is coder-d's, line for line as in pull request 204, so both can come in either order. The board says with it when new jobs come |
| `NoteCatalog` | The words of the second note |

## Chosen while the developer slept

| Question | Chosen | Why |
|---|---|---|
| 178 D is enough for the pump. Shop first or work first? | Work first, and the shop when there is no work | "Earn 7 D" is one clear thing to do, and nobody has to wait with money for a part in the pocket |
| What counts for food? | The cheapest one, a cinnamon bun for 6 D | Whoever can pay that isn't stuck |
| Does the note on the wall change once they ate? | No | It is a paper, and Halvor wrote it before |

## How it was tried

In Studio, alone, on 27 December 2026: on a PC, and the board also on a phone of 568 x 320 with a notch, by touch. The file
had this branch, 212, 216 and 217 in it. The van's **X**, the note's **N** and **E** at the board and at the last mailbox were
real keys. The test panel changed the money and the notes, and a test script moved the player and posted the other five
letters.

At **Pump and gasket 0 of 2**, for a new player:

| Money | Letters | The second line of the card | The yellow mark |
|---|---|---|---|
| 300 D, 200 D | On the board | At Mirja's shop, 185 D | Mirja's shop, at home the van |
| 0 D | On the board | Earn 185 D at the board | At home the van |
| 100 D | On the board | Earn 85 D at the board | Jobs, at home the van |
| 100 D | In the pocket | Post 6 letters | On the mailboxes |
| 100 D | Posted | Your pay comes soon | Mirja's shop |
| 180 D | None until the morning | Buy one of them today | Mirja's shop |
| 0 D | None until the morning | New jobs come at 07:00 | None |

- The empty board says "New jobs come at 07:00" on grey tape. **E** does nothing there, and the words fit the small phone.
- With the new battery in the hands the card says "Load the battery first" in the shop, and "Fit the battery first" at home. The
  mark leads to the barn, and in it to the Kettu.
- Halvor's note says "Eat some bread first. Then start with the wheels." while the card says "Eat some bread".
- Whoever posts all letters within 90 seconds waits for the pay. Until it comes, the board still offers letters, and a press is
  refused, as before.

Not tried in play: a part of the engine or a broken part in the hands, somebody who starves, and a second player. The specs
have the first three.

## Try it

1. Press Play and get out of the van with **X**. Press **T**, and then **Next note** until the card says **Pump and gasket 0 of
   2**. If the card has no small second line, press **New player on, off** once.
2. In the same list, under **Money**, press **Take it all** and then **+ 100 D**. The card says **Earn 85 D at the board**, and
   the yellow mark says **Van**.
3. Press **Village**. Now the mark says **Jobs**. Walk there and take the letters: the card says **Post 6 letters**.
4. Post them: each mailbox has a yellow mark. The 80 D come with the last letter, or a little later if you were fast. You have
   180 D now, and there are no letters until the morning: the card says **Buy one of them today**, and the mark says
   **Mirja's shop**.
5. The job board says **New jobs come at 07:00** on grey tape, and you can't press it.
6. Press **T** and **New letters**. The board has letters again, and the card says **Earn 5 D at the board**.
7. Buy a battery at the counter and drive home with it. Take it out of the van there: the mark leads to the barn, and in it to
   the orange car.
