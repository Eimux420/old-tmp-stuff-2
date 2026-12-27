# One tap to eat

Branch `one-tap-to-eat`, on `day-base-25`. Piece 1 of `new-player-hints.md` (pull request 163).

**State on 27 December, 03:45: only this plan. No code is written yet.**

## What the player gets

- Under 40 % hunger the button Bag turns into the food: its picture, "Eat bread" and "3 slices". One tap or B eats one
  portion, and the yellow pen fills the tape meanwhile.
- It is there in a seat, too, left of Stop. A seat has no bag.
- For six seconds after a bite it stays, if the next portion still fits. So a second tap eats the next slice and doesn't
  open the bag.
- Without food against hunger in the bag, or with the bag open, everything is as before. Coffee doesn't count.

## How to build it

| File | What |
|---|---|
| `BackpackSystem/SystemPackage/FoodButtonRules` (new, with a spec) | Picks the food: what is begun first, then the cheapest. Says when the button is food |
| `FoodCatalog` | The short name ("bread", "pie", "bun") and what is left ("3 slices", "1 left") |
| `_BackpackViewSetup/FoodButton` (new) | The wide tape. The yellow filling comes out of `FoodInBackpack` into a file of its own, for both |
| `_BackpackViewSetup/init` | The screen is on in a seat as well. `KeepOff` with the wider button on foot |
| `DrivingScreen` and `VehicleClientService` | Only tell how wide the row of buttons is now (`AbsoluteContentSize`), so the food stands beside it |

- **Keys:** B everywhere. On a gamepad the D-pad's left on foot, and its right in a seat, because left is the van's lights.
  Right opens the notes only on foot.
- **The server stays as it is.** `BackpackServerService:Eat` works in a seat already.

## Worked out from the code, not looked at yet

- On a large screen the goal card ends 70 pixels from the top, and the row of the driving screen starts at 62. So the food
  hangs 12 units below Roblox's bar there, and 4 on a phone, like the row.
- On foot on phones 640 to 740 pixels wide the scrap N of the goal card reaches to where a wide button would start. There
  the food is at most 110 units wide.
- **Open:** while the engine is being started on a phone, the helper's strips stand left of the row. The food needs
  another place then.

## For the next pieces

- `Needs.forNewPlayer` is also the empty form in `SurvivalClientService.HungerStage`, which sets its own hunger. So 75 %
  there changes nothing on the screen by itself.
- **The goal card on the slice of bread:** a picture of 568 x 320 from `eat-in-the-goal`, which is in `day-base-25`, still
  shows the card over the right end of the slice, by about 12 units. It has to be mended.
