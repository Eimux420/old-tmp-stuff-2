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

![A laptop, tightening the third bolt of a wheel](https://github.com/Eimux420/cold-start/blob/039c6374c718f2006a46524726059d4ca7a13d6e/docs/specs/bolt-test-laptop.jpg?raw=true)

![A small phone, with a finger on a ring](https://github.com/Eimux420/cold-start/blob/039c6374c718f2006a46524726059d4ca7a13d6e/docs/specs/bolt-test-phone.jpg?raw=true)

![The green shape at the car, while you carry the wheel](https://github.com/Eimux420/cold-start/blob/039c6374c718f2006a46524726059d4ca7a13d6e/docs/specs/bolt-test-ghost.jpg?raw=true)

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

## Try it in Studio with mouse and keyboard

1. Open your place **Cold Start Staging** in Studio. If Studio asks about a recovery file, click **Ignore**.
2. Write "connect the bolts" to the main chat, and wait until it says ready.
3. Click the blue triangle at the top left to play (or press F5). You stand on grey ground.
4. Look around with the mouse and walk with W, A, S and D. Turn left at the sign BOLT TEST and go to the orange car. The bench with the loose parts stands to the left of it.
5. Look at a wheel on the bench and press E. Now you carry it.
6. Carry it to the front of the car. A green wheel shows where it goes. Press E.
7. The camera moves close. Hold the left mouse button on a ring until all its pieces are green. Do all four.
8. Press 3 for the ratchet. Hold the right mouse button on a ring to loosen that bolt, then tighten it again. Do the same with 1 (wrench) and 2 (socket set), and feel the difference.
9. Press Q to step back. On the other side of the car the front corner goes on first, and then the second wheel. Bring the wheel first and its shape is orange.
10. Take a wheel off again: loosen its four bolts and press E for Lift off. In the first 10 seconds after you fit a part there is a red Undo button too. Z puts the part back in your hands.
11. Fit it again and make it tight. That is your third wheel, so the screen says that Tighten all works now. Loosen its bolts, then hold F for one second. All four turn by themselves.
12. Press Q to step back if you are still at the bolts. Then press V to see yourself from behind, and V again to go back.
13. Click the red square at the top left to stop. If Studio asks you to save, choose **Don't Save**.

## Try it again as a phone

Stay in the same window. If you closed it, do steps 1 and 2 above again first.

1. Look right above the 3D view and click the small phone at the left. Click the phone's name beside it, scroll down to **Entry level** and pick **Samsung Galaxy A06**.
2. Click the blue triangle to play. The mouse is your thumb now, and you have only one.
3. Drag on the sky to the left until you see the orange car and the bench beside it. Then drag the round stick at the bottom left upwards, and hold it there until you stand at the bench.
4. Tap **Pick up wheel**, go to the front of the car, and tap **Fit wheel**.
5. Press on a ring and hold it. It jumps up, so your thumb doesn't hide it.
6. Tap **Loosen** at the left and hold a ring to turn the other way. Drag beside the rings to look at the wheel from another side.
7. Click the red square to stop. Then click the small laptop beside the phone's name to get your normal screen back.
8. If Studio asks you to save, choose **Don't Save**. Nothing gets lost, because the test is in Git.

If there is no such bar above the 3D view, click **File**, **Beta Features**, tick **New Device Simulator**, and start Studio again.

## What I would like to hear

- Is holding a bolt fun, fine or dull? Is that different with the ratchet?
- Could you always see which ring belongs to which bolt?
- As a phone, did you hit the ring you wanted?

If both work and it feels good to you, merge this pull request. If something looks or feels wrong, write what, and don't merge yet.

## Still needs a real phone

The simulator shows the size of the screen and takes touches. It does not show these:

- How much memory the test takes on a cheap phone, and whether it runs smoothly.
- The light buzz with each click.
- Real thumbs. Are 54 pixels enough, and does the ring jump far enough?
- The clicks through a phone's small speaker.

🤖 Generated with [Claude Code](https://claude.com/claude-code)

