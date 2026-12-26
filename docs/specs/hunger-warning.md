# Words before you faint from hunger

Branch `hunger-warning`, from `day-base-20`. The developer played on 24 December and wrote: "I died from hunger, there was
nothing telling me to eat."

## What was wrong

- One text came, for 8 seconds, about 6 minutes before fainting: "Hunger makes you slow. Mirja sells food".
- A warning that matters more could cover it, and then nobody ever read it.
- From 40% on only the slice of bread pulsed, and a new player doesn't know what that means.

## What a player reads now

| Hunger | Who | Words | How long |
|---|---|---|---|
| 40% and less, about 12 minutes left | New players | You are hungry. Eat from your bag, or buy bread at Mirja's shop in the village. | 12 seconds |
| 20% and less, about 6 minutes left | Everybody | You are very hungry. You walk slower. Eat something, or buy food at Mirja's shop. | 12 seconds |
| 7% and less, about 2 minutes left | Everybody | You are about to faint. Eat something now! | Until they eat or faint |

- They are on red tape with the bowl, like the old one, and each makes the sound of a warning.
- Each text comes once. After the player has eaten enough to be above its line, it can come again.
- A text that something else covers, such as "You are freezing", starts again once that is gone.
- **New** is who has played for less than 45 minutes in all. It is the same time in which the cold takes less from them.
- On foot with a phone, every warning now ends just above Run and the jump button. The new texts are long, and on a small
  phone (568 x 320) they lay over half of Run.

## Where it is

- `SurvivalSystem/SystemPackage/HungerWarnings` knows the words and when each is due. It only gets numbers, so specs can
  try it.
- `_WarmthViewSetup` asks it twice a second and hands the words to `HudClientService:Warn`.
- `HudClientService:IsShowing(id)` is new. It says whether a warning is really on the screen.
- `SurvivalServerService` writes on every player whether they are new: the attribute `IsRookie`, true or false. The name and
  the 45 minutes are in `SurvivalSharedService` (`RookieAttribute`, `RookieSeconds`). Nothing in the save changes.
- The test panel has one more button in the group Hunger: **New player on, off**.

## Chosen while the developer slept

| Question | Chosen | Why |
|---|---|---|
| Does everybody get the first text? | Only new players | The developer asked for help "only for new" |
| What goes first, hunger or "Your farm is not being saved"? | Hunger, the other way round from `live-save.md` | The line about saving can stand there all day and would hide every word about hunger. It comes back after them |
| What goes first, the cold or hunger? | The cold, as before | It is quicker, and its text is over after 8 seconds |
| "Bag" or "backpack"? | Bag | The button on the screen says Bag |
| Does the last text go away by itself? | No | It is two minutes at most, and it is the last chance |
