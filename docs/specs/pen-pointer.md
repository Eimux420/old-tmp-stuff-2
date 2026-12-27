# The pointer: a tape with a pen arrow

Piece 7 of `docs/specs/new-player-hints.md` (pull request 163), on top of `place-marks`. It is the part itself, and its first
two uses for the two worst finds of my play: nobody said that the stove is in the house, and nobody said that the bread in the
bag can be eaten.

## What a new player sees

A strip of cream tape with a few words, a red pen arrow from it to a thing on the screen, and a red ring around that thing.

| When | It points at | The words |
|---|---|---|
| The goal is the stove, they are on foot and not in the house yet. They look away from the house | The yellow mark House, at the edge | **Turn this way.** Your house is there |
| The same, and they see the house | The yellow mark House, over the door | **The stove is inside.** This is your house |
| The stove burns, there is food in the bag, and they never ate. Hunger is under 90 % | The button Bag | **Open your bag.** There is food in it |
| The same, and the bag is open | The first food in it, but not coffee | **Eat this.** Click on it (a phone: Tap it, a gamepad: Press A) |

- **Only for new players** (`IsRookie`), and one at a time.
- **Only on foot with empty hands.** It hides in a seat, in Work mode, with a part in the hands, while they read, and for as
  long as a red tape is on the screen.
- **It stops nobody.** Taps go through it. It has no button to click away, and it goes when they did what it says.
- **One goal at a time.** While it shows the bag, the yellow mark for the first wheel waits. Who takes a wheel without eating
  has gone on, and the bag's pointer doesn't come back.
- **It never lies on something else.** It looks for a free side of the thing: left, right, below, above. Where the middle of
  a side is taken, it slides to one end of it. It keeps off the gauges, the goal card, the yellow mark, the big button, Bag,
  View, Run, Jump and the stick.
- **Without room for the words the ring stays alone.** On the smallest phone, with a big button on the screen, that is
  enough: the card says "Eat some bread. It is in your bag", and the ring is round the bag.
- With less motion set on the device it stands there at once.

## The files

| File | What it does |
|---|---|
| `Shared/Look/Pointer` | The part: tape, ring and arrow. The next pointer needs only words and a thing |
| `Shared/Look/PointerPlace` | The rule for its side, where it lies along it, and the ends of the arrow, with a spec |
| `Shared/Look/PenArrow` | The arrow, drawn from six short strokes. No new picture, so no upload |
| `Shared/Look/ScreenThings` | Two more names: PlaceMark and Food |
| `StorySystem/SystemPackage/FirstSteps` | The rule: which of the three comes now, with a spec |
| `StorySystem/Implementation/_FirstStepsViewSetup` | Its words, and the thing on the screen that it follows |
| `StorySystem/Implementation/_GoalPlaceSetup` | The server says who has to eat, in the attribute `HasToEat`, beside the place of the yellow mark |
| `BackpackSystem/SystemPackage/BackpackRules` | `firstMeal`: the first food in the bag that is against hunger, until the first bite |
| `_BackpackViewSetup/OpenBackpack` | It says where the first food is on the screen (coder-c's) |

## Chosen while the developer slept

| Question | Chosen | Why |
|---|---|---|
| Remember in the save who has eaten? | No, only until they leave the server | A new drawer in the save stays for ever, and that is better decided in the morning. Who comes back within their first 45 minutes sees the bag's pointer again only when every food in the bag is still whole |
| "Eat some bread", as I drew it? | "Eat this" | It can be a pie or a bun as well |
| Does the yellow mark hide while the pointer shows the bag? | Yes, since the card says "Eat some bread" (pull request 180) | Two goals at once are one too many. Nobody has to eat first: whoever takes a wheel goes on |
| Without the first bread (`first-bread`)? | It works the same, but later | Then it comes when they buy their first food at Mirja's shop |

## What was tried

Played in Studio on 27 December, in one file with the pull requests 173, 178, 182, 187 and 188: on a PC (1869 x 926), on a
phone with a notch (844 x 390) and on the smallest one (568 x 320, with a notch).

| What | Seen |
|---|---|
| House, from outside its view and in front of it | On all three. The arrow goes to the mark, and Run and Jump stay free |
| Bag | On the PC and the larger phone with its words. On the smallest phone beside the stove, the ring alone |
| Food in the open bag | On all three. The number of the slices and the words "Bag 1 of 8" can be read |
| A bite of the bread, and a wheel in the hands | Both end it, and the goal goes on to the wheel |

The first play showed five things that are mended here: the words said "This is your house" while the player looked away from
it, the tape lay on Run and Jump, on the smallest phone nothing at all showed beside the stove, and the ring of the food went
through the number of its slices, then through the title of the bag.

Two red rings can be on the screen at once: this one, and the one round the sign of Halvor's note. They are in different
places, and the note's ring goes away once the note is read.
