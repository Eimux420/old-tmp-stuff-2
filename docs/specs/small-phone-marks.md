# Yellow marks and four small overlaps on the smallest phone

Branch `small-phone-marks`, on top of `day-base-38`. It mends finds 12 and 16 of the second play
(`docs/specs/second-play.md`). Both were seen on the smallest phone, 568 x 320 with a notch.

## What a player sees now

| Where | Before | Now |
|---|---|---|
| On foot with a part, while its page is open | At one spot in five, a yellow mark stood behind the page, the bread or a button | It stands under the page or beside it, and you can read all of it |
| At the Kettu or the van | "Kettu" stood behind the bread, and "Van" behind the page and the button View | The mark is gone as soon as the big button is on that car. The marks of the letters do the same at a mailbox |
| At the Kettu with a wheel | The page "Wheel" lay over the place where the wheel goes | On a phone the page goes away as soon as the button says "Fit wheel". Three steps back, and it is there again |
| At the stove with the bag open | The bag covered the left half of "Add a log" | The button stands under the bag, between the thumbs |
| Halvor's note, in the test builds | The button Test lay over the X | The X lies over Test, and all of the X closes the note |

Where a mark had room before, it stands in the same place as before. So on a PC and on larger phones the marks don't
change. The page of a part gives way on all phones. On a PC it is in a corner and stays.

**In the van** the marks still need pull request 197 (`van-screen-mends-2`). It tells them where HANDBRAKE and the buttons
at the top are. The two branches join without a clash. One thing stays on this phone: with the engine on, a mark at the
right edge has no free place, so its lower end lies on HANDBRAKE. Between HANDBRAKE and the buttons above it are only 32
pixels, and the mark of a letter is 48 high. You can still see the envelope on it.

## How it works

- **How far a mark goes out of the way.** It was a quarter of the screen's width in every direction, or it would lead to
  another place. That is still so to the side. Up and down it goes as far as it has to, because right under or over its
  place it leads to the same spot. On a small phone the page of a part is higher than the old limit.
- **The mark of a car** asks where the big button is. When that is within 8 studs of the mark, over the ground, the button is
  on the car: on a hub, a seat, the cargo bay or the nose.
- **The page of a part** gives way while the part fits here. When something else comes first, the page stays, because it says
  what that is. The tag on a broken part always stays.
- **The button under the bag** had 68 pixels there and needs 70. It takes the two from the edge of the screen now. With
  something in the hands the strip "Drop" is in that place, so then the button stays where it was.

## The numbers

Counted with the game's own rules, for a mark at 2496 spots of the smallest phone. It is the share of spots where the mark
found no free place and stayed behind something.

| | Van | Kettu | Village | Mirja's shop | A letter |
|---|---|---|---|---|---|
| On foot with a part, its page open, before | 17 % | 18 % | 20 % | 22 % | 18 % |
| The same, now | 0 % | 0 % | 0 % | 0 % | 0 % |
| In the van with the engine on, with 197 alone | 14 % | 17 % | 20 % | 23 % | 14 % |
| The same, with 197 and this branch | 14 % | 16 % | 20 % | 22 % | 13 % |

In the van those spots are all at the right, near HANDBRAKE, and this branch changes little there.

## The files

| File | What changed | Whose it is tonight |
|---|---|---|
| `Shared/Look/MarkPlace` | The limit counts only to the side | ui-designer |
| `Shared/Look/ScreenThings` | One name more, `Drop` | ui-designer |
| `StorySystem/…/GoalPlaces`, `_GoalPlaceViewSetup` | The mark of a car goes at the car | ui-designer |
| `StorySystem/Implementation/_StoryViewSetup` | The X is a button of its own | coder-c |
| `UseSystem/…/UseClientService/init` | One question more, `GetButtonPlace`: where the thing is that has the button | coder-b |
| `UseSystem/…/UseClientService/_Button`, `_ButtonPlace` | The button uses the edge under the open bag | coder-b |
| `PartSystem/…/PartClientService/_NoteCard`, `_HudState`, `_Hud`, `init` | The page gives way, and "Drop" says where it is | coder-b |
| `DevToolsSystem/…/_DevToolsViewSetup/panel` | One number: Test lies under the note | tester chat |

## Chosen while the developer slept

| Question | Chosen | Why |
|---|---|---|
| Should a mark without a free place hide? | No, it goes farther up or down | A mark that comes and goes makes a new player look for it |
| Should the page of a part be smaller on this phone? | No | Its letters are 12 pixels high already |
| When does the page go away on a phone? | When the button says "Fit", and not after some seconds | Not everybody reads fast, and on the way there it lies over nothing that you need |
| Hide the button Test while a note is open? | No, it only lies under it | You may want it there on a larger screen, where nothing covers it |

## What was tried

The five checks pass.

**Played in the van** on 27 December, together with 197, on 568 x 320 with a notch. There were six letters to bring, and the
van was turned through 24 directions, which gave 80 marks each time:

- **Engine off:** no mark lay on a button, a light, the choke, Start or a dial. Some marks lay on each other.
- **Engine on, by touch:** 26 marks touched HANDBRAKE with 11 to 16 of their 48 pixels. 5 touched "Get out" and 3 touched
  View, by up to 5 pixels.

**Not played yet:** Halvor's note, the button under the open bag, the marks beside the open page of a part, and the page of
a wheel at the Kettu. These are steps 2 to 5 below.

## Try it

1. In Studio open the **Test** tab, turn on the **Device** emulator and pick a small phone with a notch, such as 568 x 320.
   Press Play.
2. Tap **Read** at Halvor's note and then the X, also at its upper edge. The note closes, and the test panel stays shut.
3. Go to the stove and open the bag. "Add a log" stands under the bag, and a tap on it works.
4. Take a wheel in the barn. The page "Wheel" opens. Look around: you can always read all of the yellow "Kettu".
5. Walk up to the Kettu. Once "Fit wheel" is there, the page and the yellow mark are gone, and you see where the wheel goes.
   Go three steps back, and both are there again.
