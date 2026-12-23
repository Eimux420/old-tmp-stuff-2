# Working on the car, in the new look

Branch `work-on-car`, on top of `day-base-9`. It is step 9 of `docs/specs/ui-look.md`: Work mode, and the buttons
of `PartSystem` for carrying and walking. Only the look changes. What the buttons and bolts do stays as it was.

## What the player sees

- Every fixed button is a piece of tape with a sign or its key, and a few words from the marker pen
  (`_TapeButton`). Grey tape with a lock says what has to come first: "Lift off, loosen first" and "Tighten all,
  fit 3: 0 of 3".
- On a touch screen, Tighten and Loosen are black tape under the left thumb. The red pen is around the picked one.
- A strip at the top says the part and how many of its bolts are tight. The bar and the per cent are gone.
- A loose bolt has a dashed ring. Its dashes join up to a line while it turns. A tight bolt has no ring any more, but a
  stroke of the yellow pen and a tick. Colour is never the only sign.
- A blue board shows the three hand tools (`_ToolBoard`). The one that the player works with hangs there with its name.
  Of the others there is only the painted shape. It takes no taps.
- A press that does nothing gets a red strip with a cross and the reason. News gets a cream one.
- The see-through part on its place is yellow where it fits, as the scraps of tape are, and grey where something else
  comes first.
- The small wrench over waiting work lies on a scrap of tape: cream where bolts are loose, grey where a part is missing.

## Chosen while the developer slept

- The board has no times on it, such as "2.4 s" in the drawing, and no picking of tools. The game has only the wrench so
  far, so there is nothing to pick yet.
- "Undo 9 s" keeps its "s", which the drawing leaves out. Somebody who tested the game did not know what the 9 was.
- The bolt sizes stay on the rings after the first fit. The drawing shows none.

## How it was tried

In Studio on 23 December, in a built file. On the screen of a Samsung Galaxy A06 by touch, and on a PC with keyboard
and mouse: a wheel picked up, fitted and bolted, a press that is refused, and the way switched to Loosen. On the PC also
Tighten all, with the number of fits set by hand. "Undo 9 s" was changed after that and not played.

Not tried: a real phone, a gamepad, and a second player on the same bolts.

## Left for others

- Halvor's card (`_NoteCard`) is step 6.
- `UseLooks.Colours` in `UseSystem` has no user in the game any more, only a spec. The last step can take it out.
