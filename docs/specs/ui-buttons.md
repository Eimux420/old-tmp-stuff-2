# The button on a thing, Run, Jump and the key hint in the new look

Step 2 of `docs/specs/ui-look.md`. The developer sees tape and marker in the game here for the first time. What the
button does stays as it was in every way: when it shows, what it stands on, taps, holds and keys.

## What it looks like

- The button is a strip of tape with torn ends, a sign and a few words from the marker pen. Each thing has a turn of
  its own, 2 degrees at most, that stays the same.

  | Look | Tape | Sign |
  |---|---|---|
  | Action | cream | the key, or a hand on a touch screen |
  | Fits | cream | a tick |
  | Blocked | grey | a lock |
  | Refused | red | a cross, and a red X on the place |

- A button that is held fills up with the yellow pen from the left.
- A dot is a scrap of tape on a dark one, so that it shows on snow and in the dark.
- The strip comes in from the left with a small tap. When nothing else is in reach, it comes off and falls. With less
  motion on the device it is there or gone at once.
- On a touch screen the strip is 54 units high and what a finger can hit is 70, as before.
- Run is a piece of black tape beside Jump. A ring of the red pen is around it while the player runs.

## Roblox's own jump button and thumbstick

They stay Roblox's, and `_RobloxThumbs` only puts our pictures on them: black tape on the jump button, and a roll
of tape in a ring for the thumbstick. It finds them in `TouchGui` by their names, `JumpButton`, `ThumbstickStart` and
`ThumbstickEnd`. When Roblox
builds them another way one day, they look like Roblox's again and still work.

## What stays in the old look for now

- `KeyHint` draws with the pen only when the screen asks for it, because the other screens still use the white one.
- `UseLooks.Colours` stays for the see-through part on its place, until step 9.
