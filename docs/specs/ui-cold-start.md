# The cold start in the new look

Step 8 of `ui-look.md`. How an engine starts stays as it was in every way: the same keys, the same places under the thumbs, the same rules for the choke,
the battery and the fuel. Only what is drawn is new.

## What it looks like

- **The choke** is a strip of black tape at the bottom left with a slot, a round knob and three marks. OUT stands at the top, CHOKE at the bottom. The knob
  goes where the thumb or the mouse drags it. A tap on the slot moves it there, too.
- **START** is black tape beside the gas, with a sign and, on a PC, the key and "hold". The red pen draws a ring around it while it is held. Where the same
  button stops an engine, it is red and says STOP.
- **Three strips of cream tape** hang over the dials: Battery, Choke and Fuel. Each has a sign, one word and a green tick when all is well. For the choke a red arrow
  points up for more and down for less. The others have a red "!" or a cross.
- **One line** under them says what the engine does, for players who can't hear it.
- **The big words** for somebody who never started an engine take the place of that line: red tape while the choke is wrong, cream tape after that.

The strips and the words end at 0.6 of the screen's height, so the dials below them stay free on every screen.

## Where it is

| File | What |
|---|---|
| `EngineSystem/Implementation/_EngineScreenSetup/Controls` | the choke, START, the strips and the words |
| `VehicleSystem/SystemPackage/thumbTape` | the black tape that gives in, shared with the driving |

## Chosen while nobody was asked

| Question | Chosen | Why |
|---|---|---|
| Whether the strips show numbers | One word each | So it stays quick to read, and the needles are in the car |
| The big prompt's arrow | It points left, at the lever | It says where to go. The strip above it says which way to pull |
| The three marks beside the slot | In, half and out | They are only for the eye. The right place depends on the cold |

## Not tried

A real phone, a thumb that drags the knob (Studio only sends taps to a phone), a gamepad, and the red STOP.
