# One wrench at a time

Branch `one-wrench`, on top of `day-base-20`. It mends what the developer found on 24 December: "if I spin the tightening
circles I get multiple wrenches at the same time".

## What was wrong

Only one bolt turned at a time, as it should. But the wrench stays on a bolt for 0.6 seconds after its last step, and
every bolt counted these 0.6 seconds for itself. One step takes 0.3 seconds. So after a quick tap on the next ring the
last bolt still showed its wrench, and the new one got another.

## What you see now

- You have one wrench. It is on the bolt that turns.
- When you tap the next ring, the bolt you were on finishes the step it has begun. Then the wrench goes over to the next
  one, and the last one has none.
- When you let go, it stays 0.6 seconds on the last bolt, as before.
- Tighten all moves the one wrench from bolt to bolt.
- A friend who works on the same part has a wrench of their own, as before.

`_OwnTool` says which bolt the player's own tool is on, and has the specs. `_Targets` draws it. The rules for turning
bolts are as they were, on both sides.

## Chosen while the developer slept

- The wrench waits for the step that has begun, up to 0.3 seconds, and doesn't jump to the next ring at once. That is how
  the bolts turn, so the wrench shows the truth.

## Left as it is

- On a friend's screen one player can still have two wrenches for up to 0.3 seconds. The server marks a bolt that waits
  for its turn as this player's too, and says nowhere which one turns.

## How it was tried

In Studio, alone, on the front left wheel of the Kettu. A small script counted the wrenches in every picture the game drew.

| What was done | Most wrenches before | Most wrenches now |
| --- | --- | --- |
| Click from ring to ring, 0.35 seconds apart | 3 | 1 |
| The same, 0.22 and 0.12 seconds apart | 3 | 1 |
| Tighten all | 2 | 1 |
| Right clicks from ring to ring | not tried | 1 |
| Mouse wheel from ring to ring, one step and three steps each | not tried | 1 |
| Finger taps from ring to ring | not tried | 1 |

Back while two bolts turn takes the wrench away at once. Not tried: a second player, a real phone and a gamepad.
