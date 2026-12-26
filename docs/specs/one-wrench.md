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
