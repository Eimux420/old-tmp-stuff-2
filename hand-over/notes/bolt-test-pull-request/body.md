## Summary

The first test you can play for fitting and bolting a part. West of the spawn stand an orange car without its front wheels and a bench with loose parts.

```text
bench: pick up a wheel
└── car, green ghost: fit it
    └── Work mode: the camera moves close, with a ring for each bolt
        ├── hold a ring        8 steps with a click each, grey, yellow, then green
        ├── Loosen             the other way round, a quarter faster
        ├── 1, 2, 3            wrench 2.4 s, socket set 1.4 s, ratchet 0.8 s for a bolt
        ├── Undo               for 10 seconds, puts the part back in your hands
        ├── Lift off           when all its bolts are loose
        └── Tighten all        after 3 fits
    orange ghost: the front corner goes on first
    red X: the part doesn't belong there, or the slot is taken
```

The server times every bolt. The player's own device shows the turn at once, by the same rules, and the server's answer wins.

```mermaid
sequenceDiagram
    participant P as Player
    participant S as Server
    participant O as Other players
    P->>P: the ring starts to fill, first click
    P->>S: Bolt: car, slot, bolt 2, tighten
    S->>S: near enough? part on? bolt free? which tool?
    S-->>P: bolt 2 is at step 3 of 8
    S-->>O: the same, and whose hands are on it
    P->>S: Bolt: car, slot, bolt 2, stop after 5 steps
    S->>S: never more steps than its own clock allows
```

```text
places/main/src/ServerScriptService/Modules/
├── Shared/Sim/Bolting.luau          # how a bolt turns, the same on both sides
└── Systems/Gameplay/PartSystem/
    ├── SystemPackage/               # any car's parts: the rules, the server, the player's side
    │   ├── PartServerService/       # who carries what, what is fitted, how far each bolt is
    │   └── PartClientService/       # the camera, the rings, the buttons, the sounds
    └── Implementation/              # this test: the car, the bench and the signs
```

`docs/specs/bolt-test.md` has the answer to the test's question, every choice and why, and the sound ids.

## Evidence

**Before:** `main` has no parts. Play gives you an empty Baseplate.

**After:** a laptop screen while a bolt turns, a small phone with a finger on a ring, and the green shape that shows where the wheel goes.

![A laptop, tightening the third bolt of a wheel](LAPTOP)

![A small phone, with a finger on a ring](PHONE)

![The green shape at the car, while you carry the wheel](GHOST)

I played it in Studio by script, which pressed the keys, the mouse and the touch screen like a player does:

| What | Result |
|---|---|
| The whole job with mouse and keyboard: pick up, fit, tighten, loosen, Lift off, Undo, Tighten all | Works. Every step did what the spec says, and there is no error in the log |
| The whole job by touch on a simulated Galaxy A06 | Works with one thumb, also the walk from the spawn to the car |
| Rings on the Galaxy A06 | 54 pixels wide, and no two overlap |
| Buttons on the Galaxy A06 | 60 pixels high, all on the screen, none over Roblox's jump button |
| Other screens: iPhone 7, iPad, and a PC window of 639 by 479 pixels | Everything fits, and it changes by itself when the screen changes |
| A finger that slides onto a ring or a button | Presses nothing |
| Dying in the middle of a bolt | The bolt keeps its steps, and the camera goes back to the player |
| The whole job with Studio's Controller Emulator | Works |
| Two players at one car | They turned bolts side by side and saw each other's names on the rings. One left in the middle of a bolt, and the other finished it. Played before the last fixes |
| Two players press the same bolt at the same moment | The slower one's ring lets go and says "Someone else has that bolt". Tried with a script in place of the second player |
| All three tests in one game, in your place Cold Start Staging | Played by the main chat. Four bolts went green, with no errors. This test stayed awake in the driver's seat: its View button lay over the car's "Get out", and Work mode could open while you drove. Now it sleeps while you sit in a car, and you can't sit down with a part in your hands or in the middle of a bolt |

- All 183 specs pass in Studio, 89 of them new.
- I can't hear or feel. I chose the sounds by their names and their waves, so your ears decide.
- The rule for seats is new. The main chat played it in one game with the two cars: three quick presses of E at the driver's door only sat the player down, and the camera was right after the drive. As a passenger you can't switch the view for now.
- Not tried: two real players since the last fixes, a real controller, and the setting for less motion.

## Merge Danger

**Door:** two-way. Nothing is saved, and everything is in new files. Only `GLOSSARY.md` was there before, and it gets five new words.

**Blast Radius:** small.

Merging publishes the car and the bench to Cold Start Staging, 60 studs to the left of the spawn. Anybody there can use them.

STEPS
