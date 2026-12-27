# Work mends

Branch `work-mends`, from `day-base-28`. Small things that the tester chat found when it played `day-base-27` on 27 December, one
from the ui-designer, and piece 6 of the plan for new players (`new-player-hints.md`).

## What changes

- **Small rooms, seen from behind.** The wall behind you pushes the camera so near that your own head and shoulders hid the
  room. Now you see through your own body there: the nearer the camera, the more. From 6 studs on you are whole, as before.
  Your friends see nothing of it.
- **Tighten all, while it is locked,** said "fit 3: 1 of 3". Now it says "first fit 3 of these", then "first fit 2 more" and
  "first fit 1 more". A press on it says "First fit 2 more of these yourself".
- **Done with the bolts.** When you have tightened the last one, a red ring is drawn around Back. The close view stays, as you may
  want to look at your work or loosen a bolt again. On a phone the ring goes from Tighten to Back, so there is only one.
- **The front doors of houses 3 and 4** don't shine any more. At night the lamp stood in the open door as a big white spot, and
  thin bright lines ran along its panels.
- **The small wrenches over waiting work** hang over their places on a phone with a notch, too. They were beside them by as much
  as the notch takes.

## How

- `_FadingBody` is new, beside `_WalkView`. While the view from behind is on, it looks right after the camera how near that is,
  and sets how see-through the player's own body is. A seat, a bed and Work mode have views of their own and look after the body
  themselves. There it only takes back what it did.
- Roblox gives a mesh a smooth face that mirrors lamps. `Shared/Finished` has a list of the pieces that are matt, by name. The
  only piece of the home door is called `Door`, and so are the Kettu's doors, which are painted metal and should shine. So the
  door gets its matt face where a house hangs it, in `Houses`.
- `_WorkMarks` lies in the same part of the screen as the rings and the big button now.

## Chosen while the developer slept

- The camera stays where it is. Further back it would stand in the wall, and higher up it would look at your crown and the
  ceiling.
- "Of these" and not the name of the part. "First fit 3 wheels" is good, but many parts have no short name for more than one,
  such as the spark plugs, which are a set of 4.
- "Fit" is the word on the big button that puts a part on the car, and bolts are "tightened". So nobody should think of 3
  bolts.
- Everybody sees the ring around Back, and not only new players. It is no lesson. It says that the work is done, as the yellow
  ticks do.
- The sign NIGHT BELL at the shop still has no button. Buying at night is a piece of its own.

## How it was tried

Played on 27 December in Studio by one player, on a PC and on a phone (Samsung Galaxy A16, on its side).

- **The small bedroom from behind.** With a wall at your back your body is clear while the camera is nearer than 2 studs, half clear
  at about 4.5, and whole at 8. A wheel in your hands shows through as well. Your own eyes again, the bed, waking up, a new
  life and Work mode from behind were all as they should be.
- **Tighten all** counted down from "first fit 3 of these" to "first fit 1 more", and after the third fit it opened. F on the lock said
  "First fit 3 of these yourself". All the words fit, on the phone too.
- **The ring** came around Back with the last bolt. On the phone it went there from Tighten. A part that was tight already gets
  none.
- **The doors of houses 3 and 4** are dark and matt at night in the light of the lamp, shut and open.
- **The small wrenches** stand at their places on the A16, an iPhone 13 and an iPhone 16.

Not tried: two players at once.
