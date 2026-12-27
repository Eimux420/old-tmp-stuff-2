# A broken part says so

Branch `broken-says-so`, on top of `work-mends`. It is piece 3 of the plan for new players (`new-player-hints.md`).

A battery lies in the barn of a new farm, and the goal card asks for one. So a new player fits it, turns its three bolts and
gets three yellow ticks. But it is broken, the card still says 0 of 2, and nobody told them. Later they come home with the new one
and read "This spot is taken".

The plan of the car (file 01, section 2) has the cure: every broken part has a paper tag, on which Halvor wrote why it broke.

## What the player sees

- **Halvor's paper tag.** Who takes a broken part into their hands reads it on his page at the top left, with a red cross beside the
  name: "Broken battery. Left flat in the cold. It froze and cracked. Buy a new one at Mirja's shop." It comes every time, and
  not only until the first fit.
- **The word "broken"** stands wherever the name of such a part stands: "Fit broken battery" and "Work on broken battery" on the
  big button, "Drop broken battery" on the strip, and "Broken battery, all tight" over the bolts. It stood only on "Pick up
  broken battery".
- **On a phone the page is 24 pixels lower**, so it doesn't lie on the small button that opens Halvor's notes. That button hangs
  from the goal's page, and it is there for the other parts, too.
- **A spot with a broken part in it** says "Take the old one out first" to whoever brings a whole one, and the small wrench on
  tape stands over it. "This spot is taken" is for a whole part that sits there.
- **The page of the new one** says where it goes, as for every new part. Before, the broken one had used that page up. A broken
  part doesn't count for Know-how any more.

## Halvor's words

| Broken part | On the tag |
|---|---|
| Battery | Left flat in the cold. It froze and cracked. Buy a new one at Mirja's shop. |
| Head gasket | Blew when the radiator split and the engine cooked. Buy a new one at Mirja's shop. |
| Radiator and hoses | Filled with plain water. It froze and split. Use antifreeze. Not needed yet. |
| Clutch and flywheel | Worn to the rivets. Not needed yet. |
| Starter motor | Seized with rust. Not needed yet. |
| Spark plugs | Worn out. Not needed yet. |
| Exhaust pipe and silencer | Rusted through. Not needed yet. |
| Front corner | The strut leaks and the brake sticks. Put it back, it has to do for now. |
| Everything else | It has to be replaced. |

The first sentences are Halvor's from the plan. The last one is new: what to do. In Phase 1 only the battery and the gasket can
be bought, and none of the others is asked for. The fuel lines, the brake lines and the windscreen are broken too, but they
never come off the car in Phase 1, so nobody would read theirs.

## How

- The device knew already which things are broken (`ItemWorld`). `PartWorld` passes it on for the part in the hands and for
  every slot of a car, and `WaitingWork` gives such a slot its mark.
- The words are the game's, so they stand in `_PartSetup`, beside where each part goes.
- The server leaves a broken part out when it counts a fit. Nothing that is saved changes.

## Chosen while the developer slept

- A broken part can still be fitted, as the plan for new players says. Taking it out again is part of the game.
- "Broken" and not "dead", as in the glossary and on "Pick up broken battery".
- The page comes for everybody and every time. It is the tag that hangs on the part, and no lesson.
- No paper hangs on the model itself yet. That would be a thing of its own for each part.

## How it was tried

Played on 27 December in Studio by one player, on a PC and on a phone (Samsung Galaxy A16, on its side, and once at 568 x 320, the
smallest).

- **The battery from the barn.** The page with the red cross was there each time it was in the hands. "Fit broken battery", "Work on
  broken battery", "Drop broken battery" and "Broken battery, all tight" stood where they should. It didn't count as fitted.
- **A new battery in the hands.** Its page said where it goes. At the car the red tape said "Take the old one out first", and E did
  nothing there. The old one out, the new one in, and that counted as the first fit.
- **The broken front corner.** "Broken front corner, right" is the longest name, and it fits over the bolts on the phone.
- **Two finds, both mended here.** The button for the bolts left the word "broken" out. And on a phone the page lay on the button for
  the notes. That button is free now, on the smallest phone too.

Not tried: two players at once.
