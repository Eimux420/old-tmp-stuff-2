# A small wrench where work waits

Branch `small-wrench`, on top of `halvor-cards`. The third step of `guided-bolting` (file 01, section 5.1).

Within 8 studs a small wrench hangs over each place where work waits:

- yellow over a part whose bolts are not all tight,
- grey over an empty place that takes its part right now. A place that needs another part first has none.

With a part in the hands only the places where it goes are marked. Places closer than 1.5 studs share one mark, so the
engine on its stand and a wheel with its front corner have one. In Work mode, in a seat and while reading there are none.

`_WaitingWork` finds the places and has the specs. `_WorkMarks` draws them on the screen, as the bolt rings and the letter
marks are drawn. A `BillboardGui` did not show in any picture of the running game, so nobody could check one.

## Chosen while the developer slept

- The mark also hangs over empty places, because "work waits" there too, and a new player learns where parts go.

## How it was tried

In Studio on 23 December: grey wrenches over the empty wheels, the seat's place and the engine, a yellow one over a wheel
with two loose nuts, and only one while the seat was in the hands. Beside a place where the button "Fit" or "Work on"
stands, the button covers most of the wrench.
