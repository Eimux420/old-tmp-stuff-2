# Halvor's notes

Step 6 of `docs/specs/ui-look.md`. The notes, the goals and when they come are the same as before.

- The blue button "Note" is gone. **A tap on the goal opens the note** that it comes from. A scrap of tape at the
  corner of the goal shows it, with the key on a PC. Its red ring says that nobody read the note here yet.
- The keys stay: N, and right on the gamepad's cross.
- A note without a goal, such as the last one, has "Halvor's note" at the top. Otherwise a phone could not open it.
- The note is a page of his notepad, with his writing on its lines and his name at the end. A tap anywhere on it closes
  it, and so do the same keys as before. A scrap with a cross says so.
- In a vehicle and in Work mode the goal takes no tap, as the button did not show there either.
- Halvor's card for a part in the hands is a page as well, with the same words.
- `HudClientService:SetGoalNote` tells the goal what a tap does. `Page.writing` puts words on the lines of a page.
