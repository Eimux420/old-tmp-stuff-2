# Driving in the new look

Step 7 of `ui-look.md`. What the driver can do stays as it was in every way: the same keys, the same places under the thumbs, the same pedals that
go down as far as the thumb is up on them. Only what is drawn is new.

## What it looks like

- **At the top right** hang pieces of cream tape: Stop, Lights, View and Get out. Each has a sign, a word and, on a PC or with a gamepad, the
  key that does the same. The red pen draws a ring around Lights while they are on.
- **Unstuck** is grey with a lock while it can't help, and says how many seconds are left. On a phone it only comes when it helps, as before.
- **Under the thumbs** lies black tape: two arrows, HANDBRAKE, BRAKE and GAS, and GEAR - and GEAR + with the gearbox by hand. A pedal has five lines.
  The lines up to the thumb are bright, so the driver sees how far the pedal is down.
- **The speed** stands on a small display that somebody has taped under the dials, with the gear and a line for how fast the engine turns.
  Since `van-speed-dial` it comes only in the view from behind, because the van's dials say the same.
- **The keys** stand on a piece of cream tape at the bottom right on a PC. Since `keys-once` only those that no button
  shows, and only for a new driver.
- **A passenger** has View and Get out in the same look.
- **The thermometer and the bread** stay large at the top left on a PC, and small in the top row on a phone
  (`needs-while-driving.md`).

## Where it is

| File in `VehicleSystem/SystemPackage/DrivingScreen` | What |
|---|---|
| `tapeTab` | a piece of tape at the top |
| `../thumbTape` | the tape under a thumb, which gives in. START uses it, too, so it lies where other systems can reach it |
| `touchControls` | steering, pedals, handbrake and gears |
| `speedometer` | the display |

Another system that adds a button to the row gives its sign, its keys and whether it is on (`StarterButton`), and no longer writes the key into its words.

## Chosen while nobody was asked

| Question | Chosen | Why |
|---|---|---|
| Where the speed stands | At the bottom, over the lower edge of the dashboard | So it is in the developer's picture, and the thermometer gets the top left |
| The line for the engine's speed | It stays, thin, in the display | From outside the car nobody sees the dials |
| The words for the last stop and for shifting | Cream tape over the display | Only with the test tools or the gearbox by hand |
| The setup and the four wheels for testing | As they were | Players never see them |
| The strip that phones keep free at the bottom | The display lies in it | It is only there to read, and stays off the dials |

## Not tried

A real phone, and two thumbs at once on the new tape. The pads that follow the thumbs are the same as before.
