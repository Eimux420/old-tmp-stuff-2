# The goal beside the slice of bread

Branch `goal-beside-the-bread`, on `goal-says-where`.

On the smallest phone (568 x 320) two things in the van lay on others:

- The card with the goal lay on the slice of bread. The ui-designer saw it while playing. Between the bread and the money there
  are 73 pixels, and the smallest card was 100 wide.
- The red tape "You are hungry" lay on the choke and on Start, just when a new player has to start the engine. The tester saw
  that.

## What the player gets

- The card never lies on the thermometer or on the bread.
- On a small phone it is a whole card now, with both lines, in a seat and on foot. Before, it was half as large and cut the
  end off "Food and battery 0 of 2".
- In a car on a phone the red tape about hunger has one line, "You are hungry", in letters as large as before. It stands
  between the choke, Start and the handbrake and touches none of them. Its second line lay on the handbrake of every phone,
  and the card says there what to do. The other warnings lose their second line only on the smallest phone. On foot and on a
  PC all of them have both.

The money is there for six seconds after it changes, and at Mirja's counter. The bars are at the top only in a seat and in
Work mode. So the room of both is empty most of the time, and the card takes it.

| Phone, 568 x 320 | The card, by calculation |
|---|---|
| In a seat | Whole, 200 pixels wide, between the bread and the Test button |
| In a seat, for the six seconds of the money | Half as large. It starts beside the bread, and the envelope lies on its right end |
| On foot | Whole, beside Roblox's own buttons at the left. The scrap with the note's sign hangs at the card's left end, clear of the bag and the food |
| On foot, at a counter | 173 pixels wide, beside the envelope, with both lines |

Phones of 695 pixels and more have room for everything. There only the scrap changes its end. On a PC nothing changes.

## How it is built

| File | What |
|---|---|
| `HudClientService/_Top` | `roomFor` gives the card its room. `IsTaken` knows whether something stands in the two places |
| `HudClientService:Fill(place, build, isShown)` | `isShown` is new, for what comes and goes: the bars and the money say when they are there |
| `HudClientService/_GoalNote` | `middleIn` keeps a card that is too wide off the bars. On a phone a new goal grows to the right, away from the bread, and the scrap hangs at the left end |
| `HudClientService/_WarningView` | `hasRoomForBoth` says whether the tape has its second line. With one line it stands 24 pixels left of the middle, off the handbrake |

## Chosen while the developer slept

| Question | Chosen | Why |
|---|---|---|
| A smaller card, or more room for it? | More room | At half the size a child can hardly read it |
| What gives way for the money? | The card, for six seconds | The amount is new and the goal isn't |
| A shorter red tape, or one further down? | Shorter | Further down are the dials, the pedals and the handbrake |
| What about news, such as "Their farm and van go in two minutes"? | It keeps both lines | Nothing else in the game says it |

An idea for later: the place of the Test button is kept free for every player, and only the developer has that button. Without
it the money could stand at the right end, and the card would have 78 pixels more on every phone.

## Try it

Studio's list has no phone as small as 568 x 320. The iPhone 7 is the smallest one there, and it shows the same thing.

1. In Studio, look right above the 3D view and click the small phone at the left. Click the phone's name beside it, and pick
   **iPhone 7**.
2. Press Play. You sit in the van. The card stands beside the slice of bread and touches nothing.
3. Tap **Test**, then **+ 100 D** under **Money**. The envelope comes, and the card makes room for it.
4. Tap **Test**, then **Hunger 15%**. The red tape says "You are very hungry" and touches neither the choke nor Start.
5. Start the engine and do step 4 again. The tape stands beside the handbrake.

## How it was tried

In Studio, alone, on 27 December, in one build with day-base-29 and my other pieces, with a program that reads the places of
everything on the screen. Counted in pixels from the left, on 568 x 320:

| Where | The card | Beside it |
|---|---|---|
| In a seat | 274 to 474 | The bread ends at 264, the Test button begins at 485 |
| In a seat, with the money | 274 to 374 | The envelope begins at 356 and lies on the card's right end |
| On foot | 174 to 374, the note's sign 181 to 230 | Bag begins at 383. The food button is wider and stands 12 pixels below the card |
| On foot and at Mirja's counter, with the money | 174 to 349 | The envelope begins at 355 |
| On foot, with a notch | The note's sign 181 to 234 | Bag begins at 289 |

- The longest tape, "You are about to faint", stood from 125 to 395 in the seat. The choke ends at 108, the handbrake begins
  at 395, and Start is lower down. On 667 x 375 and 844 x 390 it was free, too.
- In a seat a finger on Lights and View reaches them, although the card's place for a finger hangs over them. It is switched
  off there.
- On foot a tap on the card opened the note.

Not tried: a real phone.
