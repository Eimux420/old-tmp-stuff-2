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
- In a car on the smallest phone the red tape has one line, "You are hungry", in letters as large as before. It stands between
  the choke and Start and touches neither. On foot, and on every larger phone, it has both lines.

The money is there for six seconds after it changes, and at Mirja's counter. The bars are at the top only in a seat and in
Work mode. So the room of both is empty most of the time, and the card takes it.

| Phone, 568 x 320 | The card, by calculation |
|---|---|
| In a seat | Whole, 200 pixels wide, between the bread and the Test button |
| In a seat, for the six seconds of the money | Half as large. It starts beside the bread, and the envelope lies on its right end |
| On foot | Whole, beside Roblox's own buttons at the left. The scrap with the note's sign hangs clear of the bag and the food |
| On foot, at a counter | 173 pixels wide, beside the envelope, with both lines |

Phones of 695 pixels and more have room for everything. There only the scrap hangs a little further in. On a PC nothing
changes.

## How it is built

| File | What |
|---|---|
| `HudClientService/_Top` | `roomFor` gives the card its room. `IsTaken` knows whether something stands in the two places |
| `HudClientService:Fill(place, build, isShown)` | `isShown` is new, for what comes and goes: the bars and the money say when they are there |
| `HudClientService/_GoalNote` | `middleIn` keeps a card that is too wide off the bars. On a phone a new goal grows to the right, away from the bread, and the scrap hangs a little inside the card's corner |
| `HudClientService/_WarningView` | `hasRoomForBoth` says whether the tape has its second line |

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
4. Tap **Test**, then **Hunger 15%**. The red tape touches neither the choke nor Start. It has two lines on this phone.
