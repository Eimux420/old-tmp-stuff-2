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
- Each text comes once. The first can come again after hunger was over 60 %, and the second after it was over 40 %
  (`hungry-once.md`).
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
| Where do the long texts go on a small phone? | On foot above Run and the jump button. In the van and in Work mode they stay where every warning is | There is no free place there. They take no taps, so a button under them still works |

## What was tried

In Studio on 27 December. The test panel set the hunger.

- In the van at 30%, 15% and 1%: the first two stay for 12 seconds. The last one takes over at once and stays until the
  faint, 19 seconds later. At home no text is left.
- On foot with the cold at the same time: "You are freezing" for 8 seconds, then the text about hunger for its full 12. One
  that the cold cuts off in the middle starts again and stays for its full 12 seconds, too.
- Somebody who isn't new reads nothing at 30%, and the text at 15%.
- Rye bread from the bag ends the last text at once.
- "Your farm is not being saved" makes room for 12 seconds and comes back.
- On foot with a small phone (568 x 320), every text ends above Run and the jump button. The bag opens in front of the last
  text, and a tap on the bread eats it.
- In the van with the same phone, the two long texts lie over half of the handbrake button and the edge of the choke. A tap
  on the covered half still pulls the handbrake, and the choke still moves.
- In Work mode with the same phone, they lie over half of Tighten and Loosen. A script set Work mode here, without a part.

Not tried: a real phone, a gamepad, two players at once, and hunger that falls by itself from 40% to a faint.
