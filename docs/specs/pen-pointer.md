# The pointer: a tape with a pen arrow

Piece 7 of `docs/specs/new-player-hints.md` (pull request 163), on top of `place-marks`. It is the part itself, and its first
two uses for the two worst finds of my play: nobody said that the stove is in the house, and nobody said that the bread in the
bag can be eaten.

## What a new player sees

A strip of cream tape with a few words, a red pen arrow from it to a thing on the screen, and a red ring around that thing.

| When | It points at | The words |
|---|---|---|
| The goal is the stove, they are on foot and not in the house yet | The yellow mark House | **The stove is inside.** This is your house |
| The stove burns, there is food in the bag, and they never ate. Hunger is under 90 % | The button Bag | **Open your bag.** There is food in it |
| The same, and the bag is open | The first food in it, but not coffee | **Eat this.** Click on it (a phone: Tap it, a gamepad: Press A) |

- **Only for new players** (`IsRookie`), and one at a time.
- **Only on foot with empty hands.** It hides in a seat, in Work mode, with a part in the hands, while they read, and for as
  long as a red tape is on the screen.
- **It stops nobody.** Taps go through it. It has no button to click away, and it goes when they did what it says.
- **One goal at a time.** While it shows the bag, the yellow mark for the first wheel waits. Who takes a wheel without eating
  has gone on, and the bag's pointer doesn't come back.
- **It never lies on something else.** It looks for a free side of the thing: left, right, below, above. It keeps off the
  gauges, the goal card, the big button and the bag's button, and without a free place it hides.
- With less motion set on the device it stands there at once.

## The files

| File | What it does |
|---|---|
| `Shared/Look/Pointer` | The part: tape, ring and arrow. The next pointer needs only words and a thing |
| `Shared/Look/PointerPlace` | The rule for its side and the ends of the arrow, with a spec |
| `Shared/Look/PenArrow` | The arrow, drawn from six short strokes. No new picture, so no upload |
| `Shared/Look/ScreenThings` | Three more names: PlaceMark, Bag and Food |
| `StorySystem/SystemPackage/FirstSteps` | The rule: which of the three comes now, with a spec |
| `StorySystem/Implementation/_FirstStepsViewSetup` | Its words, and the thing on the screen that it follows |
| `StorySystem/Implementation/_GoalPlaceSetup` | The server says who has to eat, in the attribute `HasToEat`, beside the place of the yellow mark |
| `BackpackSystem/SystemPackage/BackpackRules` | `firstMeal`: the first food in the bag that is against hunger, until the first bite |
| `_BackpackViewSetup/BackpackButton` and `OpenBackpack` | They say where the button and the first food are on the screen |

## Chosen while the developer slept

| Question | Chosen | Why |
|---|---|---|
| Remember in the save who has eaten? | No, only until they leave the server | A new drawer in the save stays for ever, and that is better decided in the morning. Who comes back within their first 45 minutes sees the bag's pointer again only when every food in the bag is still whole |
| "Eat some bread", as I drew it? | "Eat this" | It can be a pie or a bun as well |
| Does the yellow mark hide while the pointer shows the bag? | Yes, since the card says "Eat some bread" (pull request 180) | Two goals at once are one too many. Nobody has to eat first: whoever takes a wheel goes on |
| Without the first bread (`first-bread`)? | It works the same, but later | Then it comes when they buy their first food at Mirja's shop |

## What was tried

Not tried in Studio yet.
