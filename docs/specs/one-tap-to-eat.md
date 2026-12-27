# One tap to eat

Branch `one-tap-to-eat`, on `day-base-26`. Piece 1 of `new-player-hints.md` (pull request 163).

The red tape says "Eat from your bag", but in a seat there is no bag. The van is where players spend the longest time.

## What the player gets

- Under 40 % hunger the button Bag turns into the food: its picture, "Eat bread" and "3 slices". One tap eats one portion,
  and the yellow pen fills the tape meanwhile.
- It is there in every seat, too, for the driver and for a friend beside them.
- On a PC it is the key B, on foot and in a seat. On a gamepad it is left on the cross on foot, and right in a seat,
  because left switches the van's lights there.
- After a bite the food stays for six seconds, as long as the next portion still fits. So a second tap eats the next slice
  and doesn't open the bag.
- Without food against hunger the button stays the bag's. Coffee doesn't count.
- It is for everybody, not only for new players.

## Where it stands

| Where | Place |
|---|---|
| On foot | In the place of Bag, beside View. It is wider, and the big button of things gives way to it |
| In a seat on a phone | Left of the row with Stop and Lights |
| In a seat on a phone, while the engine is being started | Under that row. The start helper's strips stand at its left, and the handbrake isn't there yet |
| In a seat on a larger screen | Under that row, at the right edge |

## How it is built

| File | What |
|---|---|
| `BackpackSystem/SystemPackage/FoodButtonRules` | Picks the food, and says when the button is food |
| `BackpackSystem/SystemPackage/FoodCatalog` | The short words: "bread", "3 slices", "1 left", "Eating" |
| `_BackpackViewSetup/OneTap` | What one tap eats right now, and the six seconds after a bite |
| `_BackpackViewSetup/FoodButton` | The strip of tape |
| `_BackpackViewSetup/eaten` | The yellow filling, which the open bag had for itself before |
| `DrivingScreen/RowPlace` and `VehicleClientService:GetFreePlace()` | Where a button of another system has room in a seat. The row of buttons tells its size |
| `BackpackTest`, `_BackpackTestSetup` | Two test buttons that put a bread or a bun into the bag |

The server stays as it is: `BackpackServerService:Eat` always worked in a seat.

## Chosen while the developer slept

| Question | Chosen | Why |
|---|---|---|
| Which food comes first? | What is begun, then the one whose portion costs least: a slice of bread (3 D), a bun (6 D), a pie (18 D) | The dear food stays for when somebody wants it. The button always says what it eats |
| Can somebody who is hungry still open the bag? | Not while there is food on the button. After a slice or two it is the bag's again | One button in one place, as the designer drew it |
| What does a second tap do? | It eats the next portion, for six seconds after a bite | Without that a child who taps twice opens the bag |
| Where is it in a seat on a PC? | Under the row of buttons and not beside it | Beside it the goal at the top is in the way in a small window |

## Try it

1. Press Play. Open the test panel (T, or the button Test) and press **Bag: Rye bread**, then **Hunger: Hunger 30%**.
2. Close the panel. The button Bag is now "Eat bread", "4 slices". Press **B**, or tap it.
3. The pen fills the tape, and the slice of bread at the left grows. Press B again: it eats the next one.
4. Wait a few seconds. The button is Bag again.
5. Sit down in the van, set the hunger to 30 % again, and look at the top right. Press **B** while you drive.

## How it was tried

In Studio, alone, on 27 December, in one build with day-base-29 and the four pieces on top of this one: on a PC, and on
phones of 568 x 320, 667 x 375 and 844 x 390.

- On foot at 15 % and 1 % the button says "Eat bread, 4 slices" beside View.
- Held down it gets darker and a little smaller. One click ate one slice: the hunger went from 1 to 13 %, and the red tape and
  the goal changed with it.
- **B** ate the other three. Then the button was the bag's again, and one more **B** opened the empty bag.
- On the smallest phone four taps ate the whole bread. With a meat pie in the bag, too, the button offered the bread first.
- In the van it stands under the row of buttons while the engine is off, and left of Stop while it runs. A tap there ate a
  slice, too.
- On the three phones nothing lay on it, and it lay on nothing.

Not tried: a gamepad, a friend's seat, and a second player.
