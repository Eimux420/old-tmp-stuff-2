# Cold hands turn bolts slower, and no more buttons for tools

Branch `shiver-bolts`, on top of `small-wrench`. The fourth step of `guided-bolting` (file 01, section 5.3).

- While a player shivers, a bolt takes 1.3 times as long, and with frostnip 1.6 times. It counts for tightening,
  loosening and Tighten all.
- In Work mode a line says it once each time they get cold: "Your hands are cold, so bolts turn slower."
- The game tells PartSystem which attribute of the player to read, so the package knows nothing of warmth. Server and
  client read the same one.
- The three buttons for tools, their keys 1, 2 and 3, and the press of the left stick are gone. Everybody has the wrench
  in Phase 1. The server no longer gives a tool to a client that asks for one.
- `PartServerService:SetTool` stays for the socket set and the ratchet that Oskari will sell.

## Chosen while the developer slept

- A bolt that is turning keeps its speed when the stage changes. The next bolt has the new one.
- With the wrench alone, four nuts take 10 seconds. The testers used the ratchet and took 3.

## How it was tried

In Studio on 23 December with the mouse, on two nuts of one wheel: a step took 0.30 s warm and 0.39 s at Warmth 30%, on
the server's own count. The line came once. Frostnip was not tried in Studio.
