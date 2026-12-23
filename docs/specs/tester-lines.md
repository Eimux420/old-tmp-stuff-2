# Small lines that the testers found

Branch `tester-lines`, on top of `shiver-bolts`. The board of 23 December gave these to coder-b.

- **"Lower the car"** stands at the top as soon as all four wheels are tight and until the car is down, before the next
  goal: "Lower the car. Food and battery 0 of 2". `FarmServerService:IsReadyToLower` knows it.
- **The engine's note counts.** The line was empty after battery and seat, because the story heard nothing from the engine
  stand. Now it says "Engine 1 of 6" and so on.
- **"Undo: 9 s"** instead of "Undo (9)".
- **"Pump, gasket" on the test panel** counts as bought, so the note goes on.
- **Letter marks at the edge.** Of all mailboxes that wait at one edge of the screen, only the nearest has a mark there.
  Taking them says how many letters you have.

## Not done

- On a phone the mark at the right edge is close to the button "View". Where it stands is a matter of taste, so it waits
  for the developer.

## How it was tried

In Studio on 23 December: "Lower the car. Light the stove" came with the fourth tight wheel and went when the car was
down. With the test panel's "Next note" the line showed "Engine 0 of 6", and "Pump, gasket" skipped the note about
them. The letter marks were not looked at in Studio.
